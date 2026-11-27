# Mediu de lucru ETTI - anul 1

Mediu Docker pentru studiu: **Bash / LPIC**, **Network+**, **algebra liniara** (Python + Jupyter)
si **programare C/C++**, plus o varianta optionala pentru **drone FPV**.

## Cerinte

- Docker Desktop (pe Windows cu WSL2) sau Docker Engine pe Linux
- Git (pe Windows: Git for Windows, care aduce si Git Bash)
- Optional: VS Code cu extensia "Dev Containers"

## Pornire

```bash
# Prima data (sau dupa modificari in Dockerfile). Dureaza 5-15 minute.
docker compose build

# Terminal bash - LPIC, C, Network+, lectiile de bash
docker compose run --rm shell

# Jupyter Lab - algebra liniara
docker compose up jupyter
# apoi deschide linkul cu 127.0.0.1:8888/lab?token=... afisat in terminal

# Terminal pentru drone FPV (imagine separata, mai mare)
docker compose --profile fpv build
docker compose --profile fpv run --rm fpv
```

Tot ce salvezi in `work/` ramane pe calculatorul tau. Lectiile de bash din
`../bash-lessons` apar in container la `~/lessons`, iar cele despre utilizatori,
sudo, PAM si RBAC din `../users-lessons` la `~/users-lessons`.

## Primele 2 minute in container

```bash
whoami            # ubuntu
pwd               # /home/ubuntu/work
ls ~/lessons      # lectiile de bash
man ls            # paginile man exista (imaginea a fost "unminimized")
sudo apt-get update   # sudo merge fara parola
```

## Structura

```
.
|-- Dockerfile        # doua variante: base si fpv
|-- compose.yaml      # comenzile scurte de mai sus
`-- work/             # munca ta (montata in container la ~/work)
    |-- algebra/      # notebook-uri Jupyter
    |-- bash/         # scripturile tale (lectiile sunt in ~/lessons)
    |-- c/            # programe C/C++
    |-- retea/        # exercitii Network+
    `-- fpv/          # firmware, loguri blackbox (logs/ nu intra in git)
```

## Ce contine

| Domeniu | Unelte |
|---|---|
| Bash / LPIC | `man`, `info`, `grep`, `sed`, `awk`, `find`, `tmux`, `sudo`, `htop`, `lsof`, `cron`, `shellcheck`, `jq`, `bc` |
| Utilizatori / securitate | `useradd`, `visudo`, `chage`, `mkpasswd`, `setfacl`, `pamtester`, `sshd`, `ssh-keygen` |
| Network+ | `tcpdump`, `tshark`, `nmap`, `traceroute`, `mtr`, `nc`, `iperf3`, `ipcalc`, `scapy` |
| Algebra liniara | Jupyter Lab, `numpy`, `sympy`, `scipy`, `matplotlib` |
| C/C++ | `gcc`, `make`, `cmake`, `gdb`, `valgrind` |
| FPV (optional) | `arm-none-eabi-gcc`, PlatformIO, `pyserial`, `pandas` |

## Exercitiu de retea

Deschide doua terminale si ruleaza in fiecare `docker compose run --rm shell`.
Containerele sunt in aceeasi retea (`lab`):

```bash
# terminal 1: afla-ti adresa si asculta pe un port
ip -br addr
nc -l 1234

# terminal 2: urmareste traficul si conecteaza-te
sudo tcpdump -i eth0 -n &
nc <adresa-din-terminalul-1> 1234
```

Foloseste `nmap` doar pe containerele si retelele tale.

## Note pentru Windows

- **Terminatori de linie.** Fisierul `.gitattributes` din radacina repo-ului
  forteaza LF. Daca totusi un script da eroarea `bad interpreter: /bin/bash^M`,
  ruleaza in container `dos2unix script.sh`.
- **Unde clonezi repo-ul.** Merge si pe `C:\...`, dar fisierele montate de pe
  discul Windows sunt mai lente. Pentru viteza, cloneaza in sistemul de fisiere
  WSL2 (ex. `\\wsl$\Ubuntu\home\<user>\`) si deschide VS Code de acolo.
- **Permisiuni.** Pe un volum montat de pe Windows, `chmod` poate parea ca nu
  are efect. Exercitiile despre permisiuni fa-le pe fisiere create in container,
  in afara volumului (ex. in `/tmp`), exact asa cum cer lectiile.

## Limitari

Nu merg in Docker si au nevoie de o masina virtuala sau de alte unelte:

- **LPIC**: `systemd`, partitionare, GRUB, `cron` ca serviciu (demonul nu
  porneste in container; sintaxa crontab se poate exersa). Foloseste o VM cu
  Ubuntu Server.
- **LPIC, pachete RPM**: `docker run -it --rm rockylinux:9`.
- **Network+, switch-uri si routere**: Cisco Packet Tracer sau GNS3.
- **MATLAB, Wireshark cu interfata, Betaflight Configurator, Liftoff**: instalate
  direct pe calculator.
