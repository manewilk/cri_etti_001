#!/usr/bin/env python3
"""CLI: analizeaza unul sau mai multe loguri de zbor.

Exemple (in container, prin compose):
  docker compose run --rm analyze /logs/liftoff_2026-10-25_18-00-00.csv
  docker compose run --rm analyze /logs/zbor.csv --dry-run      # promptul pentru claude.ai
  docker compose run --rm analyze /logs/zbor.csv --ai           # apel API (cere .env)
  docker compose run --rm analyze samples/liftoff_sample.csv    # exemplul inclus
"""
from __future__ import annotations

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fpv_metrics import compute_metrics, load_flight, summary_table  # noqa: E402


def main() -> int:
    p = argparse.ArgumentParser(description="Metrici dintr-un log de zbor FPV (+ optional feedback de la Claude)")
    p.add_argument("files", nargs="+", help="CSV: liftoff (recorder), betaflight (export CSV), edgetx (SD log) sau generic")
    p.add_argument("--format", default="auto", choices=["auto", "liftoff", "betaflight", "edgetx", "generic"])
    p.add_argument("--out", default=None, help="folder pentru JSON (implicit: langa fisier, in out/)")
    p.add_argument("--json", action="store_true", help="afiseaza JSON-ul complet in loc de tabel")
    p.add_argument("--dry-run", action="store_true", help="afiseaza promptul pentru Claude, fara apel API")
    p.add_argument("--ai", action="store_true", help="trimite metricile la Claude (ANTHROPIC_API_KEY)")
    p.add_argument("--profil", default=None, help="profilul tau de pilot, intra in prompt (sau PILOT_PROFIL)")
    p.add_argument("--model", default=None, help="model Claude (implicit CLAUDE_MODEL sau claude-opus-5-5)")
    a = p.parse_args()

    cod = 0
    for path in a.files:
        print(f"== {path}")
        try:
            flight = load_flight(path, a.format)
        except (OSError, ValueError) as e:
            print(f"eroare: {e}", file=sys.stderr)
            cod = 2
            continue
        m = compute_metrics(flight)

        out_dir = a.out or os.path.join(os.path.dirname(os.path.abspath(path)), "out")
        try:
            os.makedirs(out_dir, exist_ok=True)
            base = os.path.splitext(os.path.basename(path))[0]
            out_path = os.path.join(out_dir, f"{base}.metrics.json")
            with open(out_path, "w", encoding="utf-8") as fh:
                json.dump(m, fh, ensure_ascii=False, indent=2)
        except OSError as e:
            print(f"nu pot scrie JSON-ul: {e}", file=sys.stderr)
            out_path = None

        if a.json:
            print(json.dumps(m, ensure_ascii=False, indent=2))
        else:
            print(summary_table(m))
        if out_path:
            print(f"json: {out_path}")

        if a.dry_run or a.ai:
            from coach import ask_claude, build_prompt
            prompt = build_prompt(m, a.profil)
            if a.dry_run:
                print("\n----- prompt (lipeste-l in claude.ai) -----\n")
                print(prompt)
            if a.ai:
                print("\n----- Claude -----\n")
                ask_claude(prompt, a.model)
        print()
    return cod


if __name__ == "__main__":
    sys.exit(main())
