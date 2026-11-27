# 07 - RBAC: de la grupuri Linux la IAM in cloud

Scop: sa intelegi modelul pe care il vei intalni in prima saptamana la orice
job (AWS IAM, Azure/Entra, Kubernetes, GitLab): **utilizator -> rol -> permisiune**.
Linux e cel mai ieftin loc in care sa-l exersezi. 60 de minute.

## Concept

### Vocabular (IAM = Identity and Access Management)

| Termen | Intrebarea | In Linux |
|---|---|---|
| Identitate | Cine esti? | cont, UID |
| Autentificare (AuthN) | Dovedeste. | parola, cheie SSH, PAM |
| Autorizare (AuthZ) | Ce ai voie? | permisiuni, grupuri, sudoers, ACL |
| Audit (Accounting) | Ce ai facut? | jurnalul sudo, `last`, auth.log |

### RBAC (Role-Based Access Control)

Nu dai permisiuni oamenilor. Dai permisiuni **rolurilor**, si pui oamenii in roluri.

```
   ana ----+
           +--> rol: pilot ----> loguri:citeste, zbor:inregistreaza
   mara ---+
     \
      +------> rol: instructor -> loguri:citeste, elevi:noteaza
```

De ce: 50 de oameni x 200 de permisiuni = 10 000 de decizii individuale pe care
nimeni nu le mai poate verifica. 50 de oameni in 6 roluri = o foaie A4.
Cand vine un coleg nou, intrebarea nu e "ce ii trebuie?", ci "ce rol are?".

In Linux: **rol = grup**. Permisiunile rolului = fisierele grupului (lectia 06)
plus regulile `%grup` din sudoers (lectia 04).

### Aceeasi idee, patru sisteme

| Concept | Linux | AWS IAM | Kubernetes | Azure (Entra ID) |
|---|---|---|---|---|
| Om | user (UID) | IAM user / identitate SSO | User (din certificat/OIDC) | User |
| Program | cont de serviciu (`useradd -r`) | IAM role asumat de serviciu | ServiceAccount | Managed identity / service principal |
| Grupare de oameni | group | IAM group | Group | Group |
| Set de permisiuni | bitii `rwx`, linia din sudoers | Policy (JSON) | Role / ClusterRole | Role definition |
| Legatura om-permisiuni | apartenenta la grup | atasarea policy-ului | RoleBinding | Role assignment |
| Ridicare temporara de drepturi | `sudo` | `sts:AssumeRole` | impersonare | PIM |
| Jurnal | auth.log, sudo log | CloudTrail | audit log | Activity log |
| Implicit | refuzat | refuzat | refuzat | refuzat |

Aceeasi regula, "mecanicii pot reporni telemetria", in trei dialecte:

```
# Linux, /etc/sudoers.d/mecanici
%mecanici ALL=(root) NOPASSWD: /usr/bin/systemctl restart telemetrie
```

```json
{ "Version": "2012-10-17",
  "Statement": [{ "Effect": "Allow",
                  "Action": "ecs:UpdateService",
                  "Resource": "arn:aws:ecs:eu-central-1:123456789012:service/drone/telemetrie" }] }
```

```yaml
# Kubernetes: Role + RoleBinding
kind: Role
metadata: { name: restart-telemetrie, namespace: drone }
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    resourceNames: ["telemetrie"]
    verbs: ["get", "patch"]
---
kind: RoleBinding
metadata: { name: mecanici-restart, namespace: drone }
subjects: [{ kind: Group, name: mecanici }]
roleRef: { kind: Role, name: restart-telemetrie, apiGroup: rbac.authorization.k8s.io }
```

De fiecare data: **cine** (grup), **ce actiune** (comanda / Action / verb), **pe ce** (resursa exacta).

### Principiile pe care le vei auzi la onboarding

1. **Privilegiu minim** (least privilege): exact cat iti trebuie pentru treaba ta, nu "ca sa fie".
2. **Refuz implicit** (default deny): ce nu e permis explicit e interzis.
3. **Separarea atributiilor** (separation of duties): cine scrie firmware-ul nu
   il si aproba. Un singur om nu poate face singur o actiune critica de la cap la coada.
4. **Fara conturi comune**: daca trei oameni stiu parola lui `admin`, jurnalul nu mai spune cine.
5. **Oameni si programe separat**: serviciile au conturi de serviciu, cu chei care se rotesc.
6. **Joiner / Mover / Leaver**: accesul se da la angajare, se **schimba** (nu se
   aduna) la mutare, se retrage in ziua plecarii.
7. **Revizuire periodica** (access review): o data pe trimestru cineva se uita pe
   lista si intreaba "mai are nevoie?".
8. **MFA** pentru oameni, mai ales pentru conturile privilegiate.
9. **Break-glass**: un cont de urgenta, sigilat, cu alarma cand e folosit.

Ce vei primi probabil in prima zi: un cont nominal, MFA, apartenenta la 2-3
grupuri, un rol read-only in productie. Daca primesti admin peste tot din prima
zi, nu e un compliment, e o problema a firmei.

## Fa, nu citi

```bash
cd ~/users-lessons/07-rbac
cat date/utilizatori.csv date/roluri.csv
bash demo/matrice.sh                 # cine ce poate, ca tabel
bash demo/linux_rbac.sh              # rol = grup + sudoers; joiner, mover, leaver pe viu (in container)
id; sudo -l                          # rolurile si permisiunile TALE in container
getent group | awk -F: '$4 != ""'    # grupurile care au membri
```

Intrebari:
- In `date/`, `ion` are doua roluri. Ce principiu incalca asta combinatia lor?
- "Mara s-a mutat de la piloti la instructori." Ce doua operatii faci, si care
  dintre ele se uita de obicei? (Asa ajung oamenii cu 10 ani vechime sa aiba acces la tot.)
- De ce "refuz implicit" e mai sigur decat "permis implicit, cu o lista de interdictii"?

## Sarcini (verificate de ./test.sh)

Un mini-motor RBAC in bash, peste doua fisiere CSV (cu antet):
`utilizatori.csv` (`user,rol`; un om poate aparea pe mai multe linii) si
`roluri.csv` (`rol,permisiune`). Merg si in afara containerului.

1. `permisiuni.sh USER UTILIZATORI ROLURI` - afiseaza, sortat si fara duplicate,
   permisiunile lui USER, adunate din toate rolurile lui.
2. `poate.sh USER PERMISIUNE UTILIZATORI ROLURI` - afiseaza `PERMIS` (cod 0)
   sau `REFUZAT` (cod 1). Un utilizator necunoscut e refuzat (refuz implicit).
3. `conflicte.sh UTILIZATORI ROLURI PERM_A PERM_B` - revizuire de acces:
   afiseaza, sortat, utilizatorii care au **ambele** permisiuni (separarea atributiilor).
4. `genereaza_sudoers.sh COMENZI` - din `date/comenzi.csv` (`rol,comanda`)
   genereaza pe stdout un fragment sudoers, cate o linie per rol, sortate:
   `%rol ALL=(root) NOPASSWD: cmd1, cmd2` (comenzile in ordinea din fisier).
   Testul il trece prin `visudo -cf`.

Verifica: `./test.sh`.
