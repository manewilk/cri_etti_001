# 01 - Conturi: creare, modificare, stergere

Scop: sa creezi, sa modifici si sa stergi conturi si grupuri fara sa te uiti in
manual, si sa stii capcana clasica cu `usermod -G`. 45 de minute. **Doar in container.**

## Concept

```bash
sudo useradd -m -s /bin/bash -c "Ana Pop" -G piloti ana
#            |  |             |            +-- grupuri suplimentare
#            |  |             +-- comentariu (nume real)
#            |  +-- shell de login (implicit ar fi /bin/sh)
#            +-- creeaza /home/ana si copiaza in el /etc/skel
sudo passwd ana                 # seteaza parola (contul nou e blocat pana atunci)
sudo usermod -aG mecanici ana   # ADAUGA un grup suplimentar
sudo usermod -s /usr/sbin/nologin ana    # schimba shell-ul
sudo usermod -L ana; sudo usermod -U ana # blocheaza / deblocheaza parola
sudo userdel -r ana             # sterge contul si home-ul (-r)
sudo groupadd piloti; sudo groupdel piloti
sudo gpasswd -d ana piloti      # scoate pe ana din grupul piloti
```

**Capcana**: `usermod -G mecanici ana` (fara `-a`) **inlocuieste** toate
grupurile suplimentare. Daca ana era in `sudo`, nu mai e. Scrie mereu `-aG`.

**Grupurile noi se vad abia la urmatorul login.** Un proces isi primeste lista
de grupuri la pornire. Dupa `usermod -aG`, `id ana` arata grupul nou, dar un
shell deja deschis al anei nu il are (verifica acolo cu `id` fara argument).

**Conturi de serviciu**: pentru un program, nu pentru un om.

```bash
sudo useradd -r -s /usr/sbin/nologin telemetrie
#            +-- cont de sistem: UID sub 1000, fara home creat, fara expirare
```

Un serviciu compromis care ruleaza ca `telemetrie` poate strica doar ce detine
`telemetrie`. Daca rula ca root, strica tot. Acesta e principiul privilegiului
minim, aplicat prima oara.

Fisiere care decid valorile implicite:
- `/etc/login.defs` - `UID_MIN`, `PASS_MAX_DAYS`, `USERGROUPS_ENAB` (fiecare om primeste un grup cu numele lui);
- `/etc/skel/` - sablonul pentru home-urile noi (`.bashrc`, `.profile`);
- `/etc/default/useradd` - shell si home implicite (`useradd -D`).

`adduser` (Debian/Ubuntu) e un script interactiv prietenos peste `useradd`.
In scripturi foloseste `useradd`: e la fel pe toate distributiile.

## Fa, nu citi

```bash
cd ~/users-lessons/01-conturi
bash demo/ciclu_de_viata.sh          # creeaza, modifica, blocheaza, sterge un cont
bash demo/capcana_G.sh               # vezi cu ochii tai ce pierde -G fara -a
ls -la /etc/skel; grep -E '^(UID_MIN|UID_MAX|SYS_UID|USERGROUPS)' /etc/login.defs
useradd -D
sudo useradd -m test1; getent passwd test1; ls -la /home/test1; sudo userdel -r test1
```

Intrebari:
- Ce shell a primit `test1` cand nu ai dat `-s`? De ce conteaza?
- Dupa `userdel ana` fara `-r`, ce se intampla cu fisierele din `/home/ana`?
  Cine le detine acum (`ls -ln`)? Ce se intampla daca noul angajat primeste acelasi UID?
- De ce un script de creare de conturi trebuie sa fie **idempotent** (sa poata
  fi rulat de doua ori fara eroare)?

## Sarcini (verificate de ./test.sh)

Testul creeaza si sterge conturi cu prefixul `t01_`; nu se atinge de altele.

1. `creeaza.sh USER GRUP` - creeaza grupul GRUP daca lipseste, apoi contul USER
   cu home, shell `/bin/bash`, comentariul `student ETTI` si GRUP ca grup
   suplimentar. Daca USER exista deja, doar il adauga in GRUP **fara sa piarda**
   celelalte grupuri. Cod de iesire 0 in ambele cazuri.
2. `serviciu.sh NUME` - creeaza un cont de serviciu: UID sub 1000, shell
   `/usr/sbin/nologin`, fara folder home creat. Idempotent.
3. `sterge.sh USER` - sterge contul impreuna cu home-ul si afiseaza `sters: USER`.
   Daca nu exista, afiseaza `nu exista: USER` si iese tot cu 0.

Verifica: `./test.sh`.
