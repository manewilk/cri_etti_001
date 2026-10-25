#!/usr/bin/env python3
"""Receptor UDP pentru telemetria Liftoff -> CSV.

Liftoff (Steam) nu scrie fisiere de log. In schimb, daca exista fisierul
TelemetryConfiguration.json in folderul lui de date, trimite cadre binare UDP
la EndPoint, cu campurile din StreamFormat, in ordinea data. Fiecare valoare e
float32 little-endian; MotorRPM are un byte cu numarul de motoare urmat de un
float per motor. Sursa: ghidul oficial LuGus Studios de pe Steam Community
(id 3160488434).

Variabile de mediu:
  LISTEN_HOST     implicit 0.0.0.0
  LISTEN_PORT     implicit 9001
  STREAM_FORMAT   lista separata prin virgula; trebuie sa fie identica cu cea din JSON
  OUT_DIR         implicit /logs
  SPLIT_ON_RESET  "1" -> fisier nou de fiecare data cand Timestamp sare inapoi (reset drona)
"""
from __future__ import annotations

import csv
import os
import signal
import socket
import struct
import sys
import time
from datetime import datetime

# Camp -> (numar de float32, nume coloane). MotorRPM e tratat separat.
FIELDS: dict[str, list[str]] = {
    "Timestamp": ["t_sim"],
    "Position": ["pos_x", "pos_y", "pos_z"],
    "PositionX": ["pos_x"], "PositionY": ["pos_y"], "PositionZ": ["pos_z"],
    "Attitude": ["att_x", "att_y", "att_z", "att_w"],
    "AttitudeX": ["att_x"], "AttitudeY": ["att_y"], "AttitudeZ": ["att_z"], "AttitudeW": ["att_w"],
    "Velocity": ["vel_x", "vel_y", "vel_z"],
    "SpeedX": ["vel_x"], "SpeedY": ["vel_y"], "SpeedZ": ["vel_z"],
    "Gyro": ["gyro_pitch", "gyro_roll", "gyro_yaw"],
    "GyroPitch": ["gyro_pitch"], "GyroRoll": ["gyro_roll"], "GyroYaw": ["gyro_yaw"],
    "Input": ["in_throttle", "in_yaw", "in_pitch", "in_roll"],
    "InputThrottle": ["in_throttle"], "InputYaw": ["in_yaw"],
    "InputPitch": ["in_pitch"], "InputRoll": ["in_roll"],
    "Battery": ["bat_v", "bat_pct"],
    "BatteryVoltage": ["bat_v"], "BatteryPercentage": ["bat_pct"],
}
MAX_MOTORS = 8


def parse_format(spec: str) -> list[str]:
    fields = [f.strip() for f in spec.split(",") if f.strip()]
    for f in fields:
        if f != "MotorRPM" and f not in FIELDS:
            sys.exit(f"camp necunoscut in STREAM_FORMAT: {f}")
    return fields


def columns_for(fields: list[str]) -> list[str]:
    cols = ["t_recv"]
    for f in fields:
        if f == "MotorRPM":
            cols += [f"rpm_{i}" for i in range(MAX_MOTORS)]
        else:
            cols += FIELDS[f]
    return cols


def decode(frame: bytes, fields: list[str]) -> list[float | str] | None:
    """Decodeaza un cadru in lista de valori (ordinea din columns_for, fara t_recv)."""
    out: list[float | str] = []
    pos = 0
    for f in fields:
        if f == "MotorRPM":
            if pos + 1 > len(frame):
                return None
            n = frame[pos]
            pos += 1
            if pos + 4 * n > len(frame):
                return None
            rpm = list(struct.unpack_from(f"<{n}f", frame, pos))
            pos += 4 * n
            rpm = rpm[:MAX_MOTORS] + [""] * (MAX_MOTORS - min(n, MAX_MOTORS))
            out += rpm
        else:
            k = len(FIELDS[f])
            if pos + 4 * k > len(frame):
                return None
            out += list(struct.unpack_from(f"<{k}f", frame, pos))
            pos += 4 * k
    return out


class Recorder:
    def __init__(self, out_dir: str, cols: list[str], split_on_reset: bool):
        self.out_dir = out_dir
        self.cols = cols
        self.split_on_reset = split_on_reset
        self.fh = None
        self.writer = None
        self.path = ""
        self.rows = 0
        self.last_t_sim = None
        self.t0 = None

    def _open(self) -> None:
        self.close()
        os.makedirs(self.out_dir, exist_ok=True)
        stamp = datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
        self.path = os.path.join(self.out_dir, f"liftoff_{stamp}.csv")
        self.fh = open(self.path, "w", newline="")
        self.writer = csv.writer(self.fh)
        self.writer.writerow(self.cols)
        self.rows = 0
        self.t0 = time.monotonic()
        print(f"[recorder] fisier nou: {self.path}", flush=True)

    def write(self, values: list[float | str]) -> None:
        if self.fh is None:
            self._open()
        if self.split_on_reset and "t_sim" in self.cols:
            t_sim = values[self.cols.index("t_sim") - 1]
            if self.last_t_sim is not None and isinstance(t_sim, float) and t_sim < self.last_t_sim - 0.5 and self.rows > 50:
                print(f"[recorder] reset detectat (t_sim {self.last_t_sim:.1f} -> {t_sim:.1f})", flush=True)
                self._open()
            self.last_t_sim = t_sim if isinstance(t_sim, float) else self.last_t_sim
        t_recv = time.monotonic() - self.t0
        self.writer.writerow([f"{t_recv:.4f}"] + [f"{v:.5g}" if isinstance(v, float) else v for v in values])
        self.rows += 1
        if self.rows % 500 == 0:
            self.fh.flush()
            print(f"[recorder] {self.rows} cadre, {self.rows / t_recv:.0f} Hz, {self.path}", flush=True)

    def close(self) -> None:
        if self.fh is not None:
            self.fh.flush()
            self.fh.close()
            print(f"[recorder] inchis {self.path} ({self.rows} cadre)", flush=True)
            self.fh = None


def main() -> None:
    host = os.environ.get("LISTEN_HOST", "0.0.0.0")
    port = int(os.environ.get("LISTEN_PORT", "9001"))
    fields = parse_format(os.environ.get(
        "STREAM_FORMAT", "Timestamp,Position,Attitude,Velocity,Gyro,Input,Battery,MotorRPM"))
    out_dir = os.environ.get("OUT_DIR", "/logs")
    split = os.environ.get("SPLIT_ON_RESET", "0") == "1"
    cols = columns_for(fields)

    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.bind((host, port))
    sock.settimeout(1.0)
    rec = Recorder(out_dir, cols, split)
    running = True

    def stop(*_):
        nonlocal running
        running = False

    signal.signal(signal.SIGINT, stop)
    signal.signal(signal.SIGTERM, stop)

    print(f"[recorder] ascult UDP pe {host}:{port}; campuri: {', '.join(fields)}", flush=True)
    print("[recorder] in Liftoff: zboara (telemetria porneste cand drona e simulata). Ctrl+C opreste.", flush=True)
    bad = 0
    while running:
        try:
            frame, _addr = sock.recvfrom(4096)
        except socket.timeout:
            continue
        values = decode(frame, fields)
        if values is None:
            bad += 1
            if bad in (1, 10, 100):
                print(f"[recorder] cadru de {len(frame)} bytes nu se potriveste cu STREAM_FORMAT "
                      f"(verifica ca JSON-ul si STREAM_FORMAT sunt identice)", flush=True)
            continue
        rec.write(values)
    rec.close()


if __name__ == "__main__":
    main()
