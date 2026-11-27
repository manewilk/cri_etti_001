# Mediu de lucru ETTI - anul 1
# Doua variante (targets) in acelasi fisier:
#   base -> Bash/LPIC, Network+, algebra liniara (Python + Jupyter), C/C++
#   fpv  -> base + toolchain ARM si PlatformIO pentru firmware de drone

# =====================================================================
# Stage 1: base
# =====================================================================
FROM ubuntu:24.04 AS base

# ARG, nu ENV: DEBIAN_FRONTEND=noninteractive trebuie sa fie activ doar la
# build. Daca ramane ENV, apt-get din containerul pornit nu mai pune intrebari
# si poate face alegeri gresite in locul tau.
ARG DEBIAN_FRONTEND=noninteractive
ENV TZ=Europe/Bucharest \
    LANG=C.UTF-8

# Imaginea Ubuntu pentru Docker e "minimizata" (fara pagini man).
# Pentru LPIC ai nevoie de `man`, asa ca le restauram.
RUN apt-get update && apt-get install -y --no-install-recommends unminimize \
    && yes | unminimize \
    && rm -rf /var/lib/apt/lists/*

RUN apt-get update && apt-get install -y --no-install-recommends \
    # --- Bash si documentatie (LPIC) ---
    bash-completion man-db manpages manpages-dev info less nano vim tmux tree file \
    # --- Text si fisiere: grep, sed, awk, find, arhive (LPIC 103) ---
    gawk sed grep findutils coreutils util-linux acl bc jq dos2unix \
    tar gzip bzip2 xz-utils zip unzip \
    # --- Verificare scripturi bash (folosit in lectii) ---
    shellcheck \
    # --- Procese, utilizatori, sistem (LPIC 103/107) ---
    sudo procps psmisc htop lsof cron strace \
    # --- Retea (LPIC 109) ---
    iproute2 iputils-ping dnsutils net-tools openssh-client curl wget ca-certificates \
    # --- Network+: analiza trafic, diagnostic, scanare, subnetting ---
    tcpdump tshark nmap traceroute mtr-tiny netcat-openbsd socat telnet \
    iperf3 ethtool arping whois openssl ipcalc sipcalc \
    # --- Programare C/C++ ---
    build-essential gdb valgrind cmake git \
    # --- Python (bibliotecile se instaleaza mai jos, in venv) ---
    python3 python3-venv \
    && rm -rf /var/lib/apt/lists/*

# Algebra liniara + notebook-uri: numpy (matrice), sympy (calcul exact/simbolic),
# scipy (descompuneri), matplotlib (grafice), Jupyter + IPython, scapy (pachete)
RUN python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir \
       jupyterlab ipython numpy scipy sympy matplotlib scapy \
    && chown -R ubuntu:ubuntu /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# sudo fara parola, ca sa poti exersa administrare (useradd, chmod, chown etc.)
# secure_path include venv-ul, ca `sudo scapy` / `sudo python3` sa gaseasca bibliotecile.
RUN echo "ubuntu ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ubuntu \
    && echo 'Defaults secure_path="/opt/venv/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"' >> /etc/sudoers.d/ubuntu \
    && chmod 440 /etc/sudoers.d/ubuntu

# Pentru lectiile din users-lessons (conturi, PAM, SSH):
#   openssh-server    -> sshd, ca sa exersezi chei si sshd_config (nu porneste singur)
#   pamtester         -> testeaza o stiva PAM din linia de comanda
#   libpam-pwquality  -> modulul de complexitate a parolelor + /etc/security/pwquality.conf
#   cracklib-runtime  -> dictionarul folosit de pwquality (fara el, fiecare schimbare de parola da o eroare)
# Strat separat, la sfarsit: adaugarea lui nu reconstruieste straturile mari de mai sus.
RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-server pamtester libpam-pwquality cracklib-runtime \
    && rm -rf /var/lib/apt/lists/*

USER ubuntu
WORKDIR /home/ubuntu/work
EXPOSE 8888

CMD ["bash"]

# =====================================================================
# Stage 2: fpv (optional)
# =====================================================================
FROM base AS fpv

USER root
ARG DEBIAN_FRONTEND=noninteractive

# Compilator pentru microcontrolere ARM Cortex-M (STM32 din controlerele de zbor)
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc-arm-none-eabi binutils-arm-none-eabi libnewlib-arm-none-eabi \
    libstdc++-arm-none-eabi-newlib \
    && rm -rf /var/lib/apt/lists/*

# PlatformIO (ExpressLRS, proiecte ESP32/Arduino), pyserial (comunicare cu
# placa), pandas (analiza loguri blackbox exportate in CSV)
RUN /opt/venv/bin/pip install --no-cache-dir platformio pyserial pandas \
    && chown -R ubuntu:ubuntu /opt/venv

USER ubuntu
