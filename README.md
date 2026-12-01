# cri_etti_001

Mediul de lucru si materialele de studiu pentru anul 1 ETTI: Linux/Bash (LPIC),
retele (Network+), algebra liniara, C, si un proiect personal cu drone FPV.

| Folder | Ce e | Incepe cu |
|---|---|---|
| [`etti-an1/`](etti-an1/) | Mediul Docker: Ubuntu 24.04 cu toate uneltele, Jupyter Lab, varianta FPV cu toolchain ARM | `cd etti-an1 && docker compose build && docker compose run --rm shell` |
| [`bash-lessons/`](bash-lessons/) | 12 lectii de bash si Linux, cu teste automate. Apar in container la `~/lessons` | `cat ~/lessons/README.md` |
| [`users-lessons/`](users-lessons/) | 10 lectii despre utilizatori si securitate: sudo vs su, visudo, PAM, hash-uri de parole, ACL, RBAC/IAM, SSH. Apar in container la `~/users-lessons` | `cat ~/users-lessons/README.md` |
| [`protocol-lessons/`](protocol-lessons/) | Cursul PROTOCOL in 3 sedinte: de la HTTP in jos prin TCP/UDP, IP, Ethernet, pana la cadrele CRSF din radioul dronei. Python + C++, cu capturi Wireshark. Apar in container la `~/protocol-lessons` | `cat ~/protocol-lessons/README.md` |
| [`fpv-analytics/`](fpv-analytics/) | Loguri de zbor (Liftoff, Betaflight, EdgeTX) -> metrici in Docker -> feedback de la Claude | [`fpv-analytics/README.md`](fpv-analytics/README.md) |

## Prima data, pe Windows

1. Instaleaza Docker Desktop (cu WSL2) si Git for Windows.
2. In Git Bash:
   ```bash
   git clone https://github.com/radmar2002/cri_etti_001.git
   cd cri_etti_001/etti-an1
   docker compose build          # 5-15 minute prima data
   docker compose run --rm shell
   ```
3. In container: `ls ~/lessons`, apoi `cat ~/lessons/00-orientare/README.md`.

Fisierul `.gitattributes` forteaza terminatori de linie LF, ca scripturile sa
mearga si cand sunt editate pe Windows. Daca totusi apare `bad interpreter:
/bin/bash^M`, ruleaza `dos2unix fisier.sh` in container.

## Ordinea recomandata

1. `etti-an1`: porneste containerul, convinge-te ca `man`, `sudo`, `python3` merg.
2. `bash-lessons` 00-05 (o saptamana, 30-60 min pe zi).
3. `fpv-analytics`: configureaza Liftoff, inregistreaza un zbor, ruleaza analiza
   cu `--dry-run` si lipeste promptul in claude.ai. Motivatia vine de aici.
4. `bash-lessons` 06-11, in paralel cu zborurile.
5. `users-lessons` 00-09, dupa `bash-lessons` 07 (folosesc `grep`/`sed`/`awk`).
   Cer `docker compose build` o data, pentru `sshd` si `pamtester`.
6. `protocol-lessons` 00-08, in 3 sedinte de circa 1h45. Cer doar `bash-lessons`
   00-01 (terminal, rulat scripturi). Nu cer rebuild.
7. Jupyter (`docker compose up jupyter`) pentru algebra, cand incep temele.

## Ce nu intra in git

Logurile de zbor (`fpv-analytics/logs/`, `etti-an1/work/fpv/logs/`), cheile API
(`.env`), capturile de trafic (`*.pcap`). Vezi fisierele `.gitignore`.
