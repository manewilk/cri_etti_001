"""Trimite rezumatul zborului la Claude si afiseaza recomandarile.

Doua moduri:
  build_prompt(...)  -> textul pe care il poti lipi si in claude.ai (gratuit, fara cheie)
  ask_claude(...)    -> apel la API (cere ANTHROPIC_API_KEY in mediu / .env)

Nu trimitem logul brut (sute de mii de linii = tokeni irositi), ci doar
metricile agregate din fpv_metrics.compute_metrics().
"""
from __future__ import annotations

import json
import os
import sys

SYSTEM = (
    "Esti un instructor de zbor FPV (freestyle si racing) cu experienta in tuning "
    "Betaflight si in antrenarea pilotilor in simulatoare. Primesti metrici agregate "
    "dintr-un zbor, nu date brute. Raspunzi in romana, concret, fara introduceri. "
    "Spui clar cand o metrica nu permite o concluzie si ce ar trebui masurat in plus. "
    "Nu inventa valori care nu sunt in date."
)


def build_prompt(metrics: dict, profil: str | None = None) -> str:
    profil = profil or os.environ.get("PILOT_PROFIL") or "incepator, freestyle, simulator Liftoff"
    compact = {k: v for k, v in metrics.items() if k not in ("thresholds", "source")}
    return f"""Sunt pilot FPV: {profil}.

Metrici din ultimul zbor (JSON; unitati: throttle 0..1, stick-uri -1..1, gyro in grade/s;
"reversals_per_s" = schimbari de directie pe secunda; "pct_time_*" in procente):

```json
{json.dumps(compact, ensure_ascii=False, indent=1)}
```

Pragurile folosite pentru "flags" sunt orientative: {json.dumps(metrics.get("thresholds", {}))}

Te rog:
1. Spune in 3-5 propozitii ce arata datele despre controlul meu pe gaz (pompaj, timp la zero)
   si pe stick-uri (hunting, viteza de miscare, cat stau centrat).
2. Daca exista gyro/setpoint: comenteaza raspunsul dronei (urmarire, lag) si daca pare
   o problema de pilot sau de tuning/rate-uri.
3. Da-mi 3 exercitii concrete pentru urmatoarea sesiune in simulator (cu criteriu de reusita
   masurabil prin aceleasi metrici: de ex. "pompaj sub 2/s timp de 2 minute").
4. O singura schimbare de rate/expo pe care sa o incerc, cu motivul, sau spune explicit
   ca nu recomanzi nicio schimbare acum.
Raspunde structurat, maximum 350 de cuvinte."""


def ask_claude(prompt: str, model: str | None = None) -> str:
    try:
        import anthropic
    except ImportError:
        sys.exit("lipseste pachetul anthropic (pip install anthropic)")

    model = model or os.environ.get("CLAUDE_MODEL", "claude-opus-5-5")
    client = anthropic.Anthropic()   # citeste ANTHROPIC_API_KEY din mediu
    kwargs: dict = dict(
        model=model,
        max_tokens=8000,
        system=SYSTEM,
        messages=[{"role": "user", "content": prompt}],
        output_config={"effort": "medium"},
    )
    # Fallback server-side: daca modelul refuza din motive de siguranta, API-ul
    # reia cererea pe alt model in acelasi apel. Se poate opri cu CLAUDE_FALLBACKS=0.
    use_fallback = os.environ.get("CLAUDE_FALLBACKS", "1") != "0"

    def run(with_fallback: bool) -> str:
        extra = dict(betas=["server-side-fallback-2026-07-01"], fallbacks="default") if with_fallback else {}
        chunks: list[str] = []
        with client.beta.messages.stream(**kwargs, **extra) as stream:
            for text in stream.text_stream:
                chunks.append(text)
                print(text, end="", flush=True)
            final = stream.get_final_message()
        print()
        if final.stop_reason == "refusal":
            cat = getattr(getattr(final, "stop_details", None), "category", None)
            return "".join(chunks) + f"\n[Claude a refuzat sa raspunda; categorie: {cat}]"
        if final.stop_reason == "max_tokens":
            return "".join(chunks) + "\n[raspuns trunchiat: max_tokens]"
        return "".join(chunks)

    try:
        return run(use_fallback)
    except anthropic.BadRequestError as e:
        # SDK/API mai vechi care nu stie parametrul fallbacks: reincearca fara el
        if use_fallback and "fallback" in str(e).lower():
            print("[coach] parametrul fallbacks nu e acceptat, reincerc fara el", file=sys.stderr)
            return run(False)
        raise
    except anthropic.AuthenticationError:
        sys.exit("cheie API lipsa sau gresita: pune ANTHROPIC_API_KEY in .env (vezi .env.example)")
    except anthropic.RateLimitError:
        sys.exit("limita de rata atinsa; asteapta un minut si reincearca")
    except anthropic.APIConnectionError as e:
        sys.exit(f"nu ma pot conecta la API: {e}")
