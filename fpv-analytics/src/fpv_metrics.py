"""Incarcare loguri de zbor FPV in format comun + calcul de metrici.

Formate acceptate (detectate automat dupa coloane):
  liftoff     CSV scris de liftoff_recorder.py (t_recv, in_throttle, gyro_roll, ...)
  betaflight  CSV exportat din Blackbox Explorer sau blackbox_decode
              (loopIteration, time (us), rcCommand[0..3], gyroADC[0..2], setpoint[0..3])
  edgetx      log de pe cardul SD al radioului EdgeTX (Date, Time, ..., Rud, Ele, Thr, Ail)
  generic     CSV simplu: t, throttle, roll, pitch, yaw [, gyro_roll ...] (lectia 11 din bash-lessons)

Toate ajung la acelasi DataFrame "normalizat":
  t          secunde, monoton crescator, incepe de la 0
  throttle   0..1
  roll, pitch, yaw     -1..1 (pozitia stick-ului)
  gyro_roll, gyro_pitch, gyro_yaw     grade/s (daca exista)
  sp_roll, sp_pitch, sp_yaw           setpoint in grade/s (doar Betaflight)
  speed (m/s), alt (m), bat_v (V)     doar Liftoff

Metricile sunt gandite pentru a fi citite de un om sau de un LLM, nu pentru
a inlocui Blackbox Explorer. Pragurile din THRESHOLDS sunt puncte de plecare:
calibreaza-le pe zborurile tale.
"""
from __future__ import annotations

import math
from dataclasses import dataclass, field

import numpy as np
import pandas as pd

AXES = ("roll", "pitch", "yaw")

# Praguri initiale pentru semnalarea problemelor. Ajusteaza dupa ce ai cateva zboruri.
THRESHOLDS = {
    "throttle_reversals_per_s_pumping": 3.0,   # peste: "pompezi" gazul
    "stick_reversals_per_s_hunting": 4.0,      # peste: micro-corectii nervoase
    "throttle_pct_zero_high": 25.0,            # peste: mult timp cu gazul la zero (cazi/plutesti?)
    "tracking_error_degs_high": 40.0,          # Betaflight: eroare medie setpoint vs gyro mare
    "stick_gyro_lag_ms_high": 120.0,           # Liftoff: intarziere mare intre stick si reactie
}
DEADBAND = 0.01   # schimbari mai mici decat atat sunt zgomot, nu inversari


@dataclass
class Flight:
    df: pd.DataFrame
    fmt: str
    source: str
    notes: list[str] = field(default_factory=list)


# ----------------------------------------------------------------------------
# Incarcare
# ----------------------------------------------------------------------------
def _read_csv(path: str) -> pd.DataFrame:
    df = pd.read_csv(path, skipinitialspace=True, low_memory=False)
    df.columns = [str(c).strip() for c in df.columns]
    return df


def detect_format(df: pd.DataFrame) -> str:
    cols = set(df.columns)
    if "loopIteration" in cols or "time (us)" in cols:
        return "betaflight"
    if "in_throttle" in cols or "t_sim" in cols:
        return "liftoff"
    if {"Date", "Time", "Thr"} <= cols:
        return "edgetx"
    if {"t", "throttle"} <= cols:
        return "generic"
    raise ValueError(f"nu recunosc formatul; coloane: {sorted(cols)[:12]} ...")


def _monotonic_time(t: np.ndarray) -> np.ndarray:
    """Timp continuu chiar daca sursa a sarit inapoi (reset drona in Liftoff)."""
    d = np.diff(t, prepend=t[0])
    d[d < 0] = 0.0
    return np.cumsum(d)


def _scale_input(x: pd.Series, notes: list[str], name: str) -> pd.Series:
    """Liftoff nu documenteaza intervalul input-urilor. Deducem din date."""
    lo, hi = float(x.min()), float(x.max())
    notes.append(f"{name}: interval observat [{lo:.2f}, {hi:.2f}]")
    if name == "throttle":
        if lo < -0.05:        # pare -1..1 -> 0..1
            return (x + 1.0) / 2.0
        return x.clip(0, 1)
    return x.clip(-1, 1)


def load_liftoff(df: pd.DataFrame, notes: list[str]) -> pd.DataFrame:
    out = pd.DataFrame()
    if "t_recv" in df:
        out["t"] = df["t_recv"].astype(float) - float(df["t_recv"].iloc[0])
    elif "t_sim" in df:
        out["t"] = _monotonic_time(df["t_sim"].astype(float).to_numpy())
    else:
        raise ValueError("liftoff: lipseste t_recv sau t_sim")
    for src, dst in (("in_throttle", "throttle"), ("in_roll", "roll"), ("in_pitch", "pitch"), ("in_yaw", "yaw")):
        if src in df:
            out[dst] = _scale_input(df[src].astype(float), notes, dst)
    for ax in AXES:
        if f"gyro_{ax}" in df:
            out[f"gyro_{ax}"] = df[f"gyro_{ax}"].astype(float)
    if {"vel_x", "vel_y", "vel_z"} <= set(df.columns):
        out["speed"] = np.sqrt(df["vel_x"] ** 2 + df["vel_y"] ** 2 + df["vel_z"] ** 2)
    if "pos_y" in df:
        out["alt"] = df["pos_y"].astype(float)          # Liftoff: Y e in sus
    if {"pos_x", "pos_z"} <= set(df.columns):
        out["pos_x"] = df["pos_x"].astype(float)
        out["pos_z"] = df["pos_z"].astype(float)
    if "bat_v" in df:
        out["bat_v"] = df["bat_v"].astype(float)
    return out


def load_betaflight(df: pd.DataFrame, notes: list[str]) -> pd.DataFrame:
    out = pd.DataFrame()
    if "time (us)" in df:
        t = df["time (us)"].astype(float).to_numpy() / 1e6
    else:
        notes.append("betaflight: lipseste 'time (us)', presupun 1 kHz")
        t = np.arange(len(df)) / 1000.0
    out["t"] = t - t[0]
    # rcCommand: roll/pitch/yaw -500..500, throttle 1000..2000
    if "rcCommand[3]" in df:
        out["throttle"] = ((df["rcCommand[3]"].astype(float) - 1000.0) / 1000.0).clip(0, 1)
    for i, ax in enumerate(AXES):
        if f"rcCommand[{i}]" in df:
            out[ax] = (df[f"rcCommand[{i}]"].astype(float) / 500.0).clip(-1, 1)
        if f"gyroADC[{i}]" in df:
            out[f"gyro_{ax}"] = df[f"gyroADC[{i}]"].astype(float)
        if f"setpoint[{i}]" in df:
            out[f"sp_{ax}"] = df[f"setpoint[{i}]"].astype(float)
    if "vbatLatest (V)" in df:
        out["bat_v"] = df["vbatLatest (V)"].astype(float)
    elif "vbatLatest" in df:
        out["bat_v"] = df["vbatLatest"].astype(float) / 100.0
    notes.append("betaflight: rcCommand scalat (-500..500 -> -1..1; 1000..2000 -> 0..1)")
    return out


def load_edgetx(df: pd.DataFrame, notes: list[str]) -> pd.DataFrame:
    out = pd.DataFrame()
    ts = pd.to_datetime(df["Date"].astype(str) + " " + df["Time"].astype(str), errors="coerce")
    t = (ts - ts.iloc[0]).dt.total_seconds().to_numpy()
    out["t"] = _monotonic_time(np.nan_to_num(t))
    # Mode 2: Thr = gaz, Ail = roll, Ele = pitch, Rud = yaw; valori -1024..1024
    out["throttle"] = ((df["Thr"].astype(float) + 1024.0) / 2048.0).clip(0, 1)
    for src, dst in (("Ail", "roll"), ("Ele", "pitch"), ("Rud", "yaw")):
        if src in df:
            out[dst] = (df[src].astype(float) / 1024.0).clip(-1, 1)
    for src, dst in (("RxBt(V)", "bat_v"), ("Alt(m)", "alt"), ("GSpd(kmh)", "speed")):
        if src in df:
            out[dst] = pd.to_numeric(df[src], errors="coerce")
    if "speed" in out:
        out["speed"] = out["speed"] / 3.6
    notes.append("edgetx: Mode 2 presupus (Thr=gaz, Ail=roll, Ele=pitch, Rud=yaw); -1024..1024 scalat")
    notes.append("edgetx: logarea pe SD se opreste cand USB e conectat, deci logurile sunt de la drona reala")
    return out


def load_generic(df: pd.DataFrame, notes: list[str]) -> pd.DataFrame:
    out = pd.DataFrame()
    t = df["t"].astype(float).to_numpy()
    out["t"] = t - t[0]
    out["throttle"] = df["throttle"].astype(float).clip(0, 1)
    for ax in AXES:
        if ax in df:
            out[ax] = df[ax].astype(float).clip(-1, 1)
        if f"gyro_{ax}" in df:
            out[f"gyro_{ax}"] = df[f"gyro_{ax}"].astype(float)
    return out


LOADERS = {"liftoff": load_liftoff, "betaflight": load_betaflight, "edgetx": load_edgetx, "generic": load_generic}


def load_flight(path: str, fmt: str = "auto") -> Flight:
    raw = _read_csv(path)
    if fmt == "auto":
        fmt = detect_format(raw)
    if fmt not in LOADERS:
        raise ValueError(f"format necunoscut: {fmt}")
    notes: list[str] = []
    df = LOADERS[fmt](raw, notes)
    df = df.dropna(subset=["t"]).reset_index(drop=True)
    if len(df) < 10:
        raise ValueError(f"prea putine esantioane ({len(df)})")
    return Flight(df=df, fmt=fmt, source=path, notes=notes)


# ----------------------------------------------------------------------------
# Metrici
# ----------------------------------------------------------------------------
def _reversals_per_s(x: np.ndarray, duration: float, deadband: float = DEADBAND) -> float:
    """Cate schimbari de directie pe secunda are semnalul, ignorand zgomotul."""
    d = np.diff(x)
    d = d[np.abs(d) >= deadband]
    if len(d) < 2 or duration <= 0:
        return 0.0
    signs = np.sign(d)
    return float(np.sum(signs[1:] * signs[:-1] < 0) / duration)


def _mean_abs_rate(x: np.ndarray, t: np.ndarray) -> float:
    """Viteza medie de miscare a stick-ului, in "unitati pline pe secunda"."""
    dt = np.diff(t)
    ok = dt > 0
    if not ok.any():
        return 0.0
    return float(np.mean(np.abs(np.diff(x)[ok]) / dt[ok]))


def _resample(t: np.ndarray, x: np.ndarray, hz: float = 100.0) -> tuple[np.ndarray, np.ndarray]:
    tt = np.arange(t[0], t[-1], 1.0 / hz)
    return tt, np.interp(tt, t, x)


def _lag_ms(t: np.ndarray, stick: np.ndarray, gyro: np.ndarray, max_lag_ms: float = 400.0) -> tuple[float, float]:
    """Intarzierea (ms) la care corelatia stick->gyro e maxima, si corelatia la acel lag."""
    hz = 100.0
    _, a = _resample(t, stick, hz)
    _, b = _resample(t, gyro, hz)
    if len(a) < 50 or np.std(a) < 1e-6 or np.std(b) < 1e-6:
        return float("nan"), float("nan")
    a = (a - a.mean()) / a.std()
    b = (b - b.mean()) / b.std()
    max_lag = int(max_lag_ms / 1000.0 * hz)
    best_lag, best_c = 0, -2.0
    for lag in range(0, max_lag + 1):
        c = float(np.mean(a[: len(a) - lag] * b[lag:])) if lag else float(np.mean(a * b))
        if c > best_c:
            best_c, best_lag = c, lag
    return best_lag * 1000.0 / hz, best_c


def _r(x: float, nd: int = 3) -> float | None:
    if x is None or (isinstance(x, float) and (math.isnan(x) or math.isinf(x))):
        return None
    return round(float(x), nd)


def compute_metrics(flight: Flight) -> dict:
    df = flight.df
    t = df["t"].to_numpy()
    duration = float(t[-1] - t[0])
    n = len(df)
    m: dict = {
        "format": flight.fmt,
        "source": flight.source,
        "samples": n,
        "duration_s": _r(duration, 2),
        "sample_rate_hz": _r(n / duration if duration > 0 else 0, 1),
    }

    if "throttle" in df:
        thr = df["throttle"].to_numpy()
        m["throttle"] = {
            "mean": _r(thr.mean()),
            "std": _r(thr.std()),
            "max": _r(thr.max()),
            "pct_time_zero": _r(100 * np.mean(thr < 0.05), 1),
            "pct_time_above_90": _r(100 * np.mean(thr > 0.90), 1),
            "reversals_per_s": _r(_reversals_per_s(thr, duration), 2),
            "mean_abs_rate_per_s": _r(_mean_abs_rate(thr, t), 2),
        }

    sticks: dict = {}
    for ax in AXES:
        if ax in df:
            x = df[ax].to_numpy()
            sticks[ax] = {
                "mean_abs": _r(np.mean(np.abs(x))),
                "max_abs": _r(np.max(np.abs(x))),
                "pct_time_centered": _r(100 * np.mean(np.abs(x) < 0.05), 1),
                "reversals_per_s": _r(_reversals_per_s(x, duration), 2),
                "mean_abs_rate_per_s": _r(_mean_abs_rate(x, t), 2),
            }
    if sticks:
        m["sticks"] = sticks

    gyro: dict = {}
    for ax in AXES:
        g = f"gyro_{ax}"
        if g in df:
            x = df[g].to_numpy()
            gyro[ax] = {"max_abs_degs": _r(np.max(np.abs(x)), 1), "mean_abs_degs": _r(np.mean(np.abs(x)), 1)}
            if f"sp_{ax}" in df:
                gyro[ax]["tracking_error_degs"] = _r(np.mean(np.abs(df[f"sp_{ax}"].to_numpy() - x)), 1)
            if ax in df:
                lag, corr = _lag_ms(t, df[ax].to_numpy(), x)
                gyro[ax]["stick_to_gyro_lag_ms"] = _r(lag, 0)
                gyro[ax]["stick_gyro_correlation"] = _r(corr, 2)
    if gyro:
        m["gyro"] = gyro

    extra: dict = {}
    if "speed" in df:
        sp = df["speed"].dropna().to_numpy()
        if len(sp):
            extra["speed_max_mps"] = _r(sp.max(), 1)
            extra["speed_mean_mps"] = _r(sp.mean(), 1)
    if "alt" in df:
        al = df["alt"].dropna().to_numpy()
        if len(al):
            extra["alt_min_m"] = _r(al.min(), 1)
            extra["alt_max_m"] = _r(al.max(), 1)
    if {"pos_x", "pos_z"} <= set(df.columns):
        seg = np.sqrt(np.diff(df["pos_x"]) ** 2 + np.diff(df["pos_z"]) ** 2)
        extra["ground_distance_m"] = _r(np.nansum(seg), 0)
    if "bat_v" in df:
        bv = df["bat_v"].dropna()
        if len(bv) and bv.max() > 0:
            extra["battery_v_min"] = _r(bv.min(), 2)
            extra["battery_v_max"] = _r(bv.max(), 2)
    if extra:
        m["flight"] = extra

    m["flags"] = flags_for(m)
    m["notes"] = flight.notes
    m["thresholds"] = THRESHOLDS
    return m


def flags_for(m: dict) -> list[str]:
    """Semnale simple, in cuvinte, derivate din praguri. Un punct de plecare pentru discutie."""
    f: list[str] = []
    th = m.get("throttle") or {}
    if (th.get("reversals_per_s") or 0) > THRESHOLDS["throttle_reversals_per_s_pumping"]:
        f.append(f"throttle_pumping: {th['reversals_per_s']} inversari/s pe gaz")
    if (th.get("pct_time_zero") or 0) > THRESHOLDS["throttle_pct_zero_high"]:
        f.append(f"throttle_zero_often: {th['pct_time_zero']}% din timp cu gazul sub 5%")
    for ax, s in (m.get("sticks") or {}).items():
        if (s.get("reversals_per_s") or 0) > THRESHOLDS["stick_reversals_per_s_hunting"]:
            f.append(f"stick_hunting_{ax}: {s['reversals_per_s']} inversari/s")
    for ax, g in (m.get("gyro") or {}).items():
        te = g.get("tracking_error_degs")
        if te is not None and te > THRESHOLDS["tracking_error_degs_high"]:
            f.append(f"tracking_error_{ax}: {te} deg/s eroare medie setpoint vs gyro")
        lag = g.get("stick_to_gyro_lag_ms")
        if lag is not None and lag > THRESHOLDS["stick_gyro_lag_ms_high"]:
            f.append(f"slow_response_{ax}: {lag:.0f} ms intre stick si gyro")
    return f


def summary_table(m: dict) -> str:
    """Rezumat text, aliniat, pentru terminal."""
    rows: list[tuple[str, str]] = [
        ("format", m["format"]),
        ("durata", f"{m['duration_s']} s la {m['sample_rate_hz']} Hz ({m['samples']} esantioane)"),
    ]
    th = m.get("throttle")
    if th:
        rows.append(("throttle", f"mediu {th['mean']}  max {th['max']}  zero {th['pct_time_zero']}%  >90% {th['pct_time_above_90']}%"))
        rows.append(("  pompaj", f"{th['reversals_per_s']} inversari/s  (prag {THRESHOLDS['throttle_reversals_per_s_pumping']})"))
    for ax, s in (m.get("sticks") or {}).items():
        rows.append((f"stick {ax}", f"|medie| {s['mean_abs']}  centrat {s['pct_time_centered']}%  inversari/s {s['reversals_per_s']}  viteza {s['mean_abs_rate_per_s']}/s"))
    for ax, g in (m.get("gyro") or {}).items():
        extra = ""
        if g.get("tracking_error_degs") is not None:
            extra += f"  eroare urmarire {g['tracking_error_degs']} deg/s"
        if g.get("stick_to_gyro_lag_ms") is not None:
            extra += f"  lag stick->gyro {g['stick_to_gyro_lag_ms']:.0f} ms (corr {g['stick_gyro_correlation']})"
        rows.append((f"gyro {ax}", f"max {g['max_abs_degs']} deg/s  mediu {g['mean_abs_degs']} deg/s{extra}"))
    for k, v in (m.get("flight") or {}).items():
        rows.append((k, str(v)))
    rows.append(("semnale", "; ".join(m["flags"]) if m["flags"] else "nimic peste praguri"))
    w = max(len(k) for k, _ in rows)
    return "\n".join(f"{k.ljust(w)}  {v}" for k, v in rows)
