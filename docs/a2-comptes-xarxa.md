# A2 · Comptes, serveis i xarxa

<!-- carpeta: usuaris -->

> **RA2.** Configura el programari de base, atenent les necessitats d'explotació del sistema informàtic.

!!! tip "Teoria general"
    La teoria completa, amb els títols del currículum, és a [2. Administració de programari de base](teoria/2-programari-base.md).

!!! abstract "A2 · Comptes, serveis i xarxa (16 h, setmanes 6–9)"
    - **Pt2** Sis comptes creats a mà i des d'un CSV, política de contrasenyes i bloqueig comprovats, i equips amb adreça fixa.
    - **Q2** Qüestionari i prova **Pe1** (setmana 9, RA1 i RA2).

Arriben sis persones a l'empresa. La llista és a `usuaris.csv`:

<!-- exemple: usuaris.csv -->
```text title="usuaris.csv"
usuari,nom,cognoms,departament
aroca,Aina,Roca Puig,direccio
bserra,Bilal,Serra Amrani,vendes
cvidal,Carla,Vidal Font,vendes
dlopez,Dídac,López Mas,taller
eferrer,Elna,Ferrer Coll,taller
fortiz,Farida,Ortiz Benali,informatica
```

## 1. Comptes a mà

Fes la primera alta a mà, i mira què canvia a cada fitxer.

```bash title="srv01"
$ sudo groupadd direccio
$ sudo useradd --create-home --shell /bin/bash --comment 'Aina Roca Puig' --groups direccio aroca
$ sudo passwd aroca
$ getent passwd aroca && id aroca
$ sudo ls -la /home/aroca && ls -la /etc/skel
```

```powershell title="pc01, com a administrador"
New-LocalGroup direccio
New-LocalUser aroca -FullName 'Aina Roca Puig' -Password (Read-Host -AsSecureString)
Add-LocalGroupMember -Group direccio -Member aroca
Get-LocalUser aroca | Format-List Name, SID, Enabled, PasswordLastSet
```

Entra amb la usuària nova als dos sistemes i prova tres coses que **no** ha de poder fer: instal·lar un programa, llegir el directori d'un altre usuari i aturar un servei.

Ara, a `srv01`, comprova el parany més clàssic en un compte de prova:

```bash
$ sudo useradd -m prova && sudo usermod -aG sudo prova && id prova
$ sudo usermod -G direccio prova && id prova
$ sudo userdel -r prova
```

Què ha passat amb el grup `sudo`?

## 2. Comptes des d'un CSV

Sis altes a mà són pesades. Seixanta, impossibles. Llegeix el guió sencer abans d'executar-lo:

<!-- exemple: alta-usuaris.sh -->
```bash title="alta-usuaris.sh"
#!/usr/bin/env bash
# Dona d'alta comptes locals a partir d'un CSV: usuari,nom,cognoms,departament
# Ús: sudo ./alta-usuaris.sh usuaris.csv /root/contrasenyes.txt
set -euo pipefail

csv=${1:?falta el fitxer CSV}
sortida=${2:?falta el fitxer on desar les contrasenyes inicials}

[[ $EUID -eq 0 ]] || { echo "Cal executar-lo com a root." >&2; exit 1; }
umask 077                                     # les contrasenyes, només per a root
: > "$sortida"

while IFS=, read -r usuari nom cognoms departament; do
    [[ $usuari =~ ^[a-z][a-z0-9_-]{1,30}$ ]] || { echo "Nom no vàlid: «$usuari»" >&2; continue; }
    if getent passwd "$usuari" > /dev/null; then
        echo "Ja existeix: $usuari"
        continue
    fi
    getent group "$departament" > /dev/null || groupadd "$departament"
    useradd --create-home --shell /bin/bash --comment "$nom $cognoms" --groups "$departament" "$usuari"
    contrasenya=$(openssl rand -base64 12)
    echo "$usuari:$contrasenya" | chpasswd
    chage --lastday 0 "$usuari"               # l'ha de canviar el primer cop que entri
    echo "$usuari $contrasenya" >> "$sortida"
    echo "Creat: $usuari ($departament)"
done < <(tail -n +2 "$csv" | tr -d '\r')
```

```bash
$ sudo ./alta-usuaris.sh usuaris.csv /root/contrasenyes.txt
Ja existeix: aroca
Creat: bserra (vendes)
…
$ sudo ./alta-usuaris.sh usuaris.csv /root/altres.txt     # i si el tornes a passar?
```

1. Per a què serveix `umask 077`, i què passaria sense?
2. Què evita la comprovació del nom amb una expressió regular?
3. Per què la contrasenya va per l'entrada estàndard de `chpasswd` i no com a argument d'una ordre?
4. Què fa `chage --lastday 0`? Entra amb un dels comptes i comprova-ho.

A Windows, `Alta-Usuaris.ps1` fa el mateix. Executa'l amb `-WhatIf` primer: diu què faria, sense fer-ho.

```powershell
.\Alta-Usuaris.ps1 -Csv .\usuaris.csv -WhatIf
.\Alta-Usuaris.ps1 -Csv .\usuaris.csv -Verbose
```

!!! danger "🔒 El fitxer de contrasenyes"
    Es dona a cada persona **la seva**, per un canal segur, i s'esborra el mateix dia: `sudo shred -u /root/contrasenyes.txt`. No s'envia per correu ni es deixa «per si de cas».

## 3. Administrar sense ser administrador

La Farida (`fortiz`) ha de poder reiniciar el servei `cron`, i res més:

```bash
$ echo 'fortiz ALL=(root) /usr/bin/systemctl restart cron' | sudo tee /etc/sudoers.d/fortiz
$ sudo chmod 440 /etc/sudoers.d/fortiz && sudo visudo --check
$ sudo -l -U fortiz
```

Prova, com a `fortiz`, l'ordre permesa i una altra que no ho sigui. Per què s'ha de posar la ruta sencera?

## 4. Contrasenyes i bloqueig

=== "Ubuntu"

    ```bash
    $ sudo apt install libpam-pwquality cracklib-runtime
    $ sudo mkdir -p /etc/security/pwquality.conf.d
    $ sudo cp 50-empresa.conf /etc/security/pwquality.conf.d/
    $ sudo cp faillock.conf /etc/security/
    $ sudo cp pam-faillock-avis /usr/share/pam-configs/faillock-avis
    $ sudo cp pam-faillock-error /usr/share/pam-configs/faillock-error
    $ sudo pam-auth-update --package
    ```

    **Abans de l'última ordre, obre una segona sessió com a `root`** i no la tanquis fins que hagis comprovat que pots entrar.

=== "Windows"

    ```powershell
    net accounts /minpwlen:14 /maxpwage:unlimited /uniquepw:24
    net accounts /lockoutthreshold:10 /lockoutduration:15 /lockoutwindow:15
    net accounts
    ```

    El mateix, amb finestres, a `secpol.msc → Directives de compte`.

<!-- exemple: 50-empresa.conf -->
```ini title="50-empresa.conf"
# /etc/security/pwquality.conf.d/50-empresa.conf
# Longitud abans que barreja de símbols (criteri de NIST SP 800-63B-4).
minlen = 15
dictcheck = 1
usercheck = 1
enforce_for_root
```

### Demostrar que funciona

Una política que no s'ha provat no existeix:

```bash
$ sudo passwd bserra                      # prova'n una de curta
BAD PASSWORD: The password is shorter than 15 characters
$ for i in $(seq 10); do echo dolenta | su bserra -c id; done     # com a usuari normal
$ su bserra                               # ara, amb la bona
The account is locked due to 10 failed logins.
(15 minutes left to unlock)
$ sudo faillock --user bserra             # els intents, amb hora i origen
$ sudo faillock --user bserra --reset
```

Repeteix-ho a `pc01`. Com es desbloqueja un compte local de Windows?

## 5. Perfils

1. Posa un fitxer `benvinguda.txt` a `/etc/skel` i crea un usuari nou. I els que ja existien?
2. A `pc01`, mira `C:\Users` abans i després del primer inici de sessió d'un usuari.
3. Localitza el teu `NTUSER.DAT`. Per què no el pots copiar mentre tens la sessió oberta?
4. Esborra **bé** un perfil: *Propietats del sistema → Avançades → Perfils d'usuari*.

## 6. Serveis i processos

```bash title="srv01"
$ systemctl list-units --type=service --state=running
$ ss -ltnup                               # qui escolta a la xarxa?
$ systemctl status cron
$ sudo systemctl stop cron && systemctl is-active cron; systemctl is-enabled cron
```

`cron` és aturat però continua **habilitat**. Què passarà en reiniciar?

```powershell title="pc01"
Get-Service | Where-Object Status -eq Running | Measure-Object
Get-NetTCPConnection -State Listen | Select-Object LocalAddress, LocalPort, @{n='Proces';e={(Get-Process -Id $_.OwningProcess).Name}}
Get-Service Spooler | Set-Service -StartupType Disabled -PassThru | Stop-Service
```

Tria **un** servei de cada màquina que no calgui, justifica per què, atura'l i comprova que res no se'n ressent.

### Un procés que s'ho menja tot

```bash
$ yes > /dev/null &
$ top                                     # qui és? quina prioritat té?
$ renice 19 -p $! && kill $!
```

I si fos un servei, es pot limitar. `sudo systemctl edit cron` obre un fitxer on posar:

```ini
[Service]
CPUQuota=20%
MemoryMax=200M
```

## 7. Xarxa

Primer, apunta el que tens: `ip address`, `ip route`, `resolvectl status`; `ipconfig /all` a Windows.

=== "srv01"

    ```yaml title="/etc/netplan/10-empresa.yaml"
    network:
      version: 2
      ethernets:
        enp0s3:                       # el nom que surt a «ip link»
          dhcp4: false
          addresses: [10.10.10.11/24]
          routes:
            - to: default
              via: 10.10.10.1
          nameservers:
            addresses: [9.9.9.9]
            search: [empresa.lab]
    ```

    ```bash
    $ sudo chmod 600 /etc/netplan/10-empresa.yaml
    $ sudo netplan try
    ```

    Desactiva el fitxer que va crear l'instal·lador (`50-cloud-init.yaml`): si no, es combinen tots dos.

=== "pc01"

    ```powershell
    New-NetIPAddress -InterfaceAlias Ethernet -IPAddress 10.10.10.101 -PrefixLength 24 -DefaultGateway 10.10.10.1
    Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 9.9.9.9
    Get-NetIPConfiguration
    ```

### Noms

Encara no hi ha DNS propi. Posa els noms al fitxer `hosts` de les dues màquines:

```text
10.10.10.10   dc01.empresa.lab   dc01
10.10.10.11   srv01.empresa.lab  srv01
10.10.10.101  pc01.empresa.lab   pc01
```

```bash
$ getent hosts srv01
$ resolvectl query srv01.empresa.lab
```

`pc01` no respon al `ping`. És una avaria? Mira el tallafoc de Windows i obre **només** el que cal:

```powershell
Enable-NetFirewallRule -Name FPS-ICMP4-ERQ-In
```

### Diagnosticar

El professorat ha preparat màquines amb una avaria de xarxa cada una. Segueix sempre el mateix ordre i apunta **a quin pas falla**:

| Pas | Ordre |
| --- | --- |
| 1. Enllaç | `ip link` |
| 2. Adreça i màscara | `ip address` |
| 3. Passarel·la | `ping -c2 10.10.10.1` |
| 4. Internet | `ping -c2 9.9.9.9` |
| 5. Noms | `resolvectl query ubuntu.com` |
| 6. Servei | `nc -vz srv01 22` |

## 8. Portàtils

Suposa que `pc01` és el portàtil d'una comercial. Decideix i justifica: pla d'energia, què fa en tancar la tapa, xifratge i on es guarda la clau de recuperació, perfil de xarxa a un hotel.

```powershell
powercfg /list
powercfg /requests
Get-NetConnectionProfile
manage-bde -status
```

Els **fitxers sense connexió** es practiquen a l'A5, quan hi hagi un servidor de fitxers del domini.

## 9. Lliurament

**Pt2:** els sis comptes als dos sistemes; resposta a les quatre preguntes del guió; regla de `sudo` amb la prova del que **no** permet; captura d'una contrasenya rebutjada i d'un compte bloquejat a cada sistema; serveis desactivats, justificats; configuració
de xarxa; una avaria de xarxa, amb el pas on fallava; i registre de canvis.

## Autoavaluació

??? question "El guió s'ha executat dues vegades. S'han canviat les contrasenyes dels usuaris?"
    No: si el compte ja existeix, se'l salta. Un guió que es pot repetir sense fer mal és **idempotent**.

??? question "Un usuari diu que el seu compte està bloquejat cada dilluns al matí. Què busques?"
    Un equip o un mòbil que prova la contrasenya antiga. `faillock` i el registre diuen l'origen.

??? question "Has editat `/etc/resolv.conf` i l'endemà el canvi no hi és. Per què?"
    Perquè el genera `systemd-resolved`. El DNS es posa a Netplan.

??? question "Per què `sudo` és millor que donar la contrasenya de `root` a tres persones?"
    Perquè cada acció queda a nom de qui l'ha feta, es pot limitar a unes ordres i treure-ho a una persona no obliga a canviar res a les altres.

## Criteris d'avaluació treballats

| Criteri | Apartat |
| --- | --- |
| 2a Planifica, crea i configura comptes d'usuari, grups, perfils i polítiques de contrasenyes locals. | 1, 2, 4, 5 |
| 2b Assegura l'accés al sistema mitjançant l'ús de directives de compte i directives de contrasenyes. | 3, 4 |
| 2c Actua sobre els serveis i processos en funció de les necessitats del sistema. | 6 |
| 2d Instal·la, configura i verifica protocols de xarxa. | 7 |
| 2e Analitza i configura els diferents mètodes de resolucions de noms. | 7 |
| 2f Optimitza l'ús dels sistemes operatius per a sistemes portàtils. | 8 |
| 2g Utilitza màquines virtuals per realitzar tasques de configuració de sistemes operatius i analitzar-ne els resultats. | 4, 7 |
| 2h Documenta les tasques de configuració del programari de base. | 9 |
