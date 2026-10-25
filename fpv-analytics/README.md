# fpv-analytics: logurile de zbor FPV -> metrici in Docker -> feedback de la Claude

Ideea: in loc sa trimiti un log brut (un zbor de 3 minute la 1 kHz are 180.000
de linii) unui LLM, calculezi **in Docker** cateva zeci de metrici agregate
(pompaj pe gaz, hunting pe stick-uri, lag stick->gyro, eroare de urmarire) si
trimiti doar rezumatul. Primesti inapoi exercitii concrete pentru simulator.

```
[Liftoff pe Steam] --UDP 9001--> [recorder in Docker] --> logs/liftoff_*.csv
[drona reala: Betaflight Blackbox]  --export CSV-->      logs/zbor.csv
[radio EdgeTX: card SD]             --copiere-->          logs/model-2026-10-25.csv
                                                              |
                                                     [analyze in Docker]
                                                     pandas/numpy -> metrici JSON
                                                              |
                                              --dry-run: prompt de lipit in claude.ai
                                              --ai:      apel API Claude (cheie in .env)
```

## Ce e corectat fata de ideea initiala

| Ideea initiala | Realitatea (verificata) | Ce facem |
|---|---|---|
| "Liftoff salveaza loguri .csv in folderul jocului" | Liftoff **nu scrie fisiere**. Trimite cadre binare UDP (float32 little-endian) daca exista `TelemetryConfiguration.json`. Sursa: ghidul oficial LuGus pe Steam Community (id 3160488434). | `src/liftoff_recorder.py` asculta UDP si scrie CSV |
| "Salvezi telemetria EdgeTX din radio in timpul simulatorului" | Logarea pe SD in EdgeTX **se opreste cand USB e conectat** (`logs.cpp`: `!usbPlugged()`), iar radioul e pe USB in simulator. | Logurile EdgeTX se folosesc doar pentru drona reala |
| `roll_tracking_error = rcCommand - gyroADC` | Unitati diferite (rcCommand e -500..500, gyro e grade/s). | Folosim `setpoint[i]` (grade/s) vs `gyroADC[i]` |
| `flight_duration = len(df)/1000` | Presupune 1 kHz; Betaflight logheaza la 1-8 kHz, Liftoff la rata jocului. | Durata din coloana de timp; rata e raportata |
| `model="claude-3-5-sonnet-20241022"` | Model vechi. | `claude-opus-5-5` (configurabil prin `CLAUDE_MODEL`) |
| cheia API in linia de comanda | ramane in istoricul shell-ului | `.env` (in `.gitignore`), `--dry-run` merge si fara cheie |

## Simulatorul si radioul

**Liftoff e alegerea buna, nu cumpara altceva.** E singurul simulator FPV
mainstream cu un flux de telemetrie documentat oficial (pozitie, atitudine,
viteza, gyro, input-uri, baterie, RPM motoare). VelociDrone are fizica mai
apreciata pentru racing, dar nu are un export de date la fel de accesibil.

**RadioMaster Pocket (ELRS, LBT, Mode 2)** ruleaza EdgeTX. Pentru simulator se
conecteaza prin USB-C si alegi modul **Joystick (HID)** cand te intreaba radioul
(sau in `Radio Setup -> USB mode`). Windows il vede ca gamepad; in Liftoff faci
calibrarea o singura data. Mode 2 inseamna gaz pe stick-ul stang. Varianta LBT
e cea legala in UE si nu conteaza pentru simulator.

## Pornire rapida (Windows + Docker Desktop)

1. Copiaza `liftoff/TelemetryConfiguration.json` in
   `C:\Users\<tu>\AppData\LocalLow\LuGus Studios\Liftoff\`
   (lipeste `%USERPROFILE%\AppData\LocalLow\LuGus Studios\Liftoff` in bara din
   Explorer). Liftoff reciteste fisierul la fiecare reset al dronei, nu trebuie
   repornit. Daca e o greseala in JSON, Liftoff afiseaza un popup dupa reset.
2. In Git Bash sau PowerShell, in folderul `fpv-analytics`:
   ```bash
   docker compose build
   docker compose up recorder          # asculta pe UDP 9001, scrie in logs/
   ```
3. Zboara in Liftoff 2-5 minute. In terminal vezi `[recorder] 500 cadre, ... Hz`.
   Daca nu apare nimic: verifica JSON-ul, ca portul e `9001`, si ca Liftoff
   simuleaza drona ta (telemetria nu merge in replay sau spectator).
4. `Ctrl+C` opreste recorder-ul. Apoi:
   ```bash
   ls logs/
   docker compose run --rm analyze /logs/liftoff_2026-10-25_18-00-00.csv
   docker compose run --rm analyze /logs/liftoff_2026-10-25_18-00-00.csv --dry-run
   ```
   `--dry-run` afiseaza promptul complet: il lipesti in claude.ai si primesti
   feedback **fara cheie API**. Perfect pentru inceput.
5. Cand vrei automatizare: `cp .env.example .env`, pune cheia de la
   console.anthropic.com, apoi `docker compose run --rm analyze /logs/<fisier> --ai`.

Fara Liftoff la indemana, incearca exemplele incluse:
```bash
docker compose run --rm analyze samples/liftoff_sample.csv
docker compose run --rm analyze samples/generic_sample.csv --dry-run
```

## Drona reala

- **Betaflight**: in Blackbox Explorer deschizi `.bbl`/`.bfl`, `Export -> CSV`,
  pui fisierul in `logs/`. Alternativ `blackbox_decode zbor.bbl` din
  betaflight/blackbox-tools. Analiza detecteaza automat formatul (coloanele
  `rcCommand[...]`, `gyroADC[...]`, `setpoint[...]`).
- **EdgeTX**: pe radio, `Model -> Special Functions`: un switch (sau `ON`), functia
  `SD Logs`, interval `0.1s`. Fisierele ajung in `/LOGS/` pe cardul SD; le copiezi
  cand radioul nu e in modul joystick (USB Storage sau scoti cardul). Contin
  stick-urile (Rud/Ele/Thr/Ail) si telemetria ELRS (RxBt, 1RSS, RQly...).

## Ce masoara analyze.py

| Metrica | Ce inseamna pentru pilotaj |
|---|---|
| `throttle.reversals_per_s` | schimbari de directie pe gaz pe secunda. Peste ~3/s = "pompezi" gazul in loc sa-l tii. |
| `throttle.pct_time_zero` | cat timp stai cu gazul sub 5%. Mult = cazi/plutesti sau esti dupa crash. |
| `sticks.<axa>.reversals_per_s` | micro-corectii nervoase ("hunting"). Linie fluida = putine inversari. |
| `sticks.<axa>.pct_time_centered` | cat timp stick-ul e in centru. In freestyle nu e rau; in racing mult centru = nu folosesti rate-urile. |
| `sticks.<axa>.mean_abs_rate_per_s` | cat de repede misti stick-ul (unitati pline/s). |
| `gyro.<axa>.stick_to_gyro_lag_ms` | (Liftoff) intarzierea la care miscarea stick-ului se vede in gyro. Mare = reactionezi tarziu sau rate-uri prea mici. |
| `gyro.<axa>.tracking_error_degs` | (Betaflight) cat de departe e drona de ce i-ai cerut. Mare = tuning/filtre sau zbor prea agresiv pentru setup. |
| `flight.speed_max_mps`, `alt_max_m`, `ground_distance_m` | (Liftoff) context: cat de "mare" a fost zborul. |

Pragurile din `THRESHOLDS` (in `src/fpv_metrics.py`) sunt puncte de plecare,
nu adevaruri. Dupa 5-10 zboruri, ajusteaza-le la nivelul tau: un prag bun e
cel pe care il depasesti in zborurile proaste si nu in cele bune.

## Structura

```
fpv-analytics/
|-- Dockerfile                  python:3.12-slim + pandas numpy anthropic, user fara root
|-- compose.yaml                servicii: recorder (UDP 9001) si analyze (one-shot)
|-- .env.example                ANTHROPIC_API_KEY, CLAUDE_MODEL, PILOT_PROFIL
|-- liftoff/TelemetryConfiguration.json   de copiat in folderul Liftoff
|-- src/liftoff_recorder.py     UDP -> CSV
|-- src/fpv_metrics.py          loaders (liftoff/betaflight/edgetx/generic) + metrici
|-- src/coach.py                promptul + apelul la Claude (streaming, fallback la refuz)
|-- src/analyze.py              CLI
|-- samples/                    exemple sintetice, ca sa poti rula imediat
|-- tools/make_sample.py        genereaza samples/liftoff_sample.csv
|-- tests/smoke.sh              test de fum: analyze, loaders, recorder prin UDP
`-- logs/                       logurile tale (nu intra in git)
```

## Idei de continuat (cu ce inveti in bash-lessons si etti-an1)

- un script bash care, dupa fiecare sesiune, ruleaza `analyze` pe cel mai nou
  fisier din `logs/` si adauga o linie intr-un `jurnal.csv` (lectiile 05, 07, 11);
- un grafic cu `matplotlib` in Jupyter (`etti-an1`) cu `in_roll` si `gyro_roll`
  suprapuse, ca sa vezi lag-ul cu ochii tai;
- compara 10 zboruri: care metrici se imbunatatesc saptamana de saptamana?
