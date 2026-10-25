#!/usr/bin/env python3
"""Genereaza samples/liftoff_sample.csv: 60 s de zbor sintetic la 100 Hz, in formatul
scris de liftoff_recorder.py, cu putin pompaj pe gaz si hunting pe roll, ca sa poti
rula analyze.py fara sa ai inca un log real.

Ruleaza din folderul fpv-analytics: python3 tools/make_sample.py
"""
import math
import os
import random

random.seed(42)
HZ = 100
DUR = 60
out = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "samples", "liftoff_sample.csv")
cols = ["t_recv", "t_sim", "pos_x", "pos_y", "pos_z", "att_x", "att_y", "att_z", "att_w",
        "vel_x", "vel_y", "vel_z", "gyro_pitch", "gyro_roll", "gyro_yaw",
        "in_throttle", "in_yaw", "in_pitch", "in_roll", "bat_v", "bat_pct"] + [f"rpm_{i}" for i in range(8)]
rows = [",".join(cols)]
x = z = 0.0
y = 1.5
for i in range(DUR * HZ):
    t = i / HZ
    thr = 0.5 + 0.2 * math.sin(2 * math.pi * t / 8) + 0.08 * math.sin(2 * math.pi * t * 2.2) + random.gauss(0, 0.005)
    thr = min(1.0, max(0.0, thr))
    roll = 0.5 * math.sin(2 * math.pi * t / 3) + 0.06 * random.uniform(-1, 1)
    pitch = 0.35 * math.sin(2 * math.pi * t / 5 + 1)
    yaw = 0.15 * math.sin(2 * math.pi * t / 9)
    # gyro reactioneaza cu ~60 ms intarziere, rate ~ 700 deg/s la stick plin
    def lag(fn, d=0.06):
        return fn(t - d)
    g_roll = 700 * lag(lambda tt: 0.5 * math.sin(2 * math.pi * tt / 3)) + random.gauss(0, 8)
    g_pitch = 700 * lag(lambda tt: 0.35 * math.sin(2 * math.pi * tt / 5 + 1)) + random.gauss(0, 8)
    g_yaw = 400 * lag(lambda tt: 0.15 * math.sin(2 * math.pi * tt / 9)) + random.gauss(0, 5)
    speed = 12 + 8 * math.sin(2 * math.pi * t / 11)
    vx, vz = speed * math.cos(t / 4), speed * math.sin(t / 4)
    vy = 2.5 * (thr - 0.5)
    x += vx / HZ; z += vz / HZ; y = max(0.2, y + vy / HZ)
    bat = 16.6 - 1.8 * t / DUR
    rpm = [18000 * thr + random.gauss(0, 200) for _ in range(4)] + [""] * 4
    vals = [f"{t:.4f}", f"{t:.4f}", f"{x:.3f}", f"{y:.3f}", f"{z:.3f}", "0", "0", "0", "1",
            f"{vx:.3f}", f"{vy:.3f}", f"{vz:.3f}", f"{g_pitch:.2f}", f"{g_roll:.2f}", f"{g_yaw:.2f}",
            f"{thr:.4f}", f"{yaw:.4f}", f"{pitch:.4f}", f"{roll:.4f}", f"{bat:.2f}", f"{100 * (1 - t / DUR):.1f}"]
    vals += [f"{r:.0f}" if r != "" else "" for r in rpm]
    rows.append(",".join(vals))
with open(out, "w") as fh:
    fh.write("\n".join(rows) + "\n")
print(f"scris {out} ({len(rows) - 1} cadre)")
