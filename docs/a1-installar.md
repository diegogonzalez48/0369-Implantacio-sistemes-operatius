# A1 · Instal·lar i arrencar

> **RA1.** Instal·la sistemes operatius, analitzant-ne les característiques i interpretant-ne la documentació tècnica.

!!! tip "Teoria general"
    La teoria completa, amb els títols del currículum, és a [1. Instal·lació de programari lliure i propietari](teoria/1-installacio.md).

!!! abstract "A1 · Instal·lar i arrencar (20 h, setmanes 1–5)"
    - **Pt1** `pc01` i `srv01` instal·lats des d'imatges verificades, actualitzats, inventariats i rescatats d'una avaria.
    - **Q1** Qüestionari. La prova **Pe1** (setmana 9) també avalua el RA1.

`empresa.lab` renova els equips. Has de decidir què s'hi instal·la, fer-ho i saber què fer el dia que un no arrenqui.

## 1. Què fa el sistema ara mateix

Abans d'instal·lar res, mira el que tens. A Windows, obre l'Administrador de tasques (`Ctrl+Maj+Esc`), pestanya *Detalls*. Quants processos hi ha, si només has obert un navegador?

A qualsevol Linux es pot veure com un programa parla amb el nucli:

```bash
$ strace -c ls /etc > /dev/null
$ strace -e trace=openat cat /etc/hostname
```

La primera ordre compta les **crides al sistema** d'un simple `ls`: desenes. La segona ensenya quins fitxers obre `cat` abans d'arribar al que li has demanat. Quins són, i per a què els vol?

## 2. Triar

En grups de tres, omple la taula **amb l'enllaç d'on surt cada dada**, a la documentació del fabricant (en anglès):

| Lloc de treball | Sistema i edició | Requisits | Llicència | Fi de suport | Per què |
| --- | --- | --- | --- | --- | --- |
| Recepció: navegador i ofimàtica | | | | | |
| Disseny: un programa que només va amb Windows | | | | | |
| Servidor de fitxers per a 15 persones | | | | | |

Windows 11 Home no es pot unir a un domini. Quants equips del centre comercial de la cantonada no servirien per a l'empresa?

## 3. Baixar i verificar

Baixa les imatges **només** de `ubuntu.com` i de `microsoft.com`. Després, comprova-les:

```bash title="Ubuntu: resum i signatura"
$ wget https://releases.ubuntu.com/26.04/SHA256SUMS https://releases.ubuntu.com/26.04/SHA256SUMS.gpg
$ gpg --keyid-format long --verify SHA256SUMS.gpg SHA256SUMS
$ sha256sum --check --ignore-missing SHA256SUMS
```

El primer cop, `gpg` diu que no té la clau i n'ensenya l'identificador. Es baixa amb `gpg --keyserver hkps://keyserver.ubuntu.com --recv-keys` i es compara l'empremta amb la que publica Ubuntu.

```powershell title="Windows: el resum es compara amb el de la web de Microsoft"
Get-FileHash .\Win11.iso -Algorithm SHA256
```

Ara canvia un sol byte d'una **còpia** d'un fitxer petit i torna'n a calcular el resum. Quant ha canviat?

## 4. Crear les màquines

| Opció | `pc01` | `srv01` |
| --- | --- | --- |
| Firmware | EFI, **Secure Boot i TPM 2.0** | EFI |
| CPU i RAM | 2 i 4 GB | 2 i 2 GB |
| Disc | 64 GB | 25 GB |
| Xarxa | Xarxa NAT `empresa` | Ídem |

Si l'instal·lador de Windows 11 diu que l'equip no compleix els requisits, falta el TPM o Secure Boot a la configuració de la màquina. A internet trobaràs trucs per saltar-se la comprovació: funcionen, però deixen un equip **sense suport**. No es fan servir.

## 5. Instal·lar

### Windows 11

1. Idioma, edició **Pro Education** i «No tinc clau de producte» (al laboratori no cal activar-lo).
2. Instal·lació **personalitzada** sobre l'espai sense assignar. Mira quines particions crea.
3. Nom de l'equip: `pc01`.
4. Compte: per a un equip d'empresa, tria l'opció d'unir-se a un domini més endavant, que permet un compte local.

### Ubuntu Server

1. Teclat i idioma. La instal·lació «minimized» no porta ni editor de text: tria la normal.
2. Disc sencer, **amb LVM**. Mira la pantalla de resum: per defecte no fa servir tot l'espai. Per què pot ser útil?
3. Nom `srv01`, i un usuari teu.
4. Marca **OpenSSH**. Cap altre afegit.

```bash title="Primer inici"
$ sudo apt update && sudo apt upgrade
$ timedatectl
$ sudo timedatectl set-timezone Europe/Madrid
$ lsblk -f
```

Des d'ara, treballa per SSH des del teu equip o des de `pc01`: `ssh usuari@10.10.10.x`. Copiar i enganxar ordres d'aquí ja val la pena.

!!! info "Ubuntu 26.04 ha canviat peces per sota"
    `sudo` ara és **sudo-rs** i moltes ordres bàsiques (`ls`, `cat`…) són **uutils**, totes dues escrites en Rust. Per a l'ús normal no es nota, però algun missatge és diferent del que surt als tutorials. Les de GNU encara hi són, amb el prefix `gnu`:
    `gnuls`. A més, `/tmp` és a la **memòria**: el que hi deixes desapareix en reiniciar.

## 6. Primeres ordres

| Vull… | Ordre |
| --- | --- |
| Saber on soc i què hi ha | `pwd`, `ls -la` |
| Moure'm | `cd /etc`, `cd ..`, `cd` |
| Llegir | `cat`, `less` (surt amb `q`) |
| Copiar, moure, esborrar | `cp`, `mv`, `rm` (**no hi ha paperera**) |
| Crear un directori | `mkdir -p` |
| Editar | `nano`, `vim` |
| Ajuda | `man ls`, `ls --help` |
| Repetir | Fletxa amunt; `Ctrl+R` busca a l'historial |

El **tabulador** completa noms. Si no completa, és que el nom no és el que et penses.

```bash title="Practica-ho"
$ mkdir -p ~/prova/dades && cd ~/prova
$ cp /etc/services dades/ && wc -l dades/services
$ grep -w 443 dades/services
$ chmod 600 dades/services && ls -l dades
```

## 7. Programari i el seu origen

```bash title="srv01"
$ apt policy openssh-server                 # versió i repositori
$ dpkg -S "$(readlink -f /usr/bin/ls)"      # de quin paquet és
$ apt-mark showmanual | wc -l
$ dpkg --verify                             # fitxers canviats respecte al paquet
$ systemctl status unattended-upgrades --no-pager
$ ls /var/run/reboot-required 2>/dev/null && echo 'Cal reiniciar'
```

```powershell title="pc01"
winget install --id Mozilla.Firefox --exact
winget list
Get-AuthenticodeSignature 'C:\Program Files\Mozilla Firefox\firefox.exe' | Format-List Status, SignerCertificate
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 5
winget export -o programari.json
```

L'últim fitxer és un **inventari** i, alhora, una manera de tornar-ho a instal·lar tot: `winget import`. A Ubuntu, l'equivalent és la llista d'`apt-mark showmanual`.

Instal·la i desinstal·la un programa a cada sistema, i busca **què n'ha quedat**: `/etc` i `dpkg -l | grep ^rc` a Ubuntu; `C:\ProgramData` i `AppData` a Windows. Quina diferència hi ha entre `apt remove` i `apt purge`?

### Controladors

```bash
$ lspci -k | head -20         # dispositius i mòdul que els porta
$ modinfo virtio_net | head -5
```

```powershell
Get-PnpDevice -PresentOnly | Where-Object Status -ne 'OK'
pnputil /enum-drivers | Select-Object -First 12
```

Instal·la les **Guest Additions** a `pc01`: són controladors. Què funciona ara que abans no?

## 8. Com arrenca

```bash title="srv01"
$ efibootmgr                                 # entrades del firmware
$ mokutil --sb-state                         # Secure Boot
$ systemd-analyze && systemd-analyze blame | head -5
$ systemctl get-default
$ cat /proc/cmdline
```

```powershell title="pc01, com a administrador"
bcdedit
Confirm-SecureBootUEFI
Get-CimInstance Win32_StartupCommand | Format-Table Name, Command
```

Edita `/etc/default/grub` perquè el menú surti 5 segons (`GRUB_TIMEOUT_STYLE=menu` i `GRUB_TIMEOUT=5`) i aplica-ho amb `sudo update-grub`. Reinicia i explora les opcions avançades: el dia que falli el nucli nou, l'anterior és aquí.

### El Registre de Windows

```powershell
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' | Select-Object ProductName, DisplayVersion, CurrentBuild
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run'
reg export 'HKCU\Control Panel\Desktop' escriptori.reg
```

`ProductName` pot dir «Windows 10» en un Windows 11. És un residu conegut: fes servir `CurrentBuild` (de la 22000 endavant és Windows 11).

## 9. No arrenca

**Instantània abans de començar.** En parelles: un provoca l'avaria, l'altre la resol a partir del símptoma.

### Linux: una línia dolenta a `fstab`

Afegeix `UUID=0000-0000 /dades ext4 defaults 0 2` a `/etc/fstab` i reinicia. Passat un minut i mig, entra en **mode d'emergència**.

1. Al menú de GRUB, *Opcions avançades → recovery mode → root*. O a l'indicador d'emergència, si tens contrasenya de `root`.
2. `journalctl -xb | grep -i dependency` diu quin muntatge falla.
3. `mount -o remount,rw /`, comenta la línia i `findmnt --verify`.
4. `reboot`. Què hauria passat amb l'opció `nofail`?

### Linux: contrasenya oblidada

Al menú de GRUB, prem `e`, afegeix `init=/bin/bash` al final de la línia `linux` i arrenca amb `Ctrl+X`. Després, `mount -o remount,rw /` i `passwd usuari`.

Ha estat massa fàcil. Quines dues mesures ho impedeixen?

### Windows: l'entorn de recuperació

Mantén `Maj` mentre prems *Reinicia* → *Solucionar problemes → Opcions avançades*. Localitza la reparació d'inici, el mode segur, els punts de restauració i la consola. A la consola:

```batch
diskpart
list volume
exit
sfc /scannow /offbootdir=C:\ /offwindir=C:\Windows
```

Comprova amb `list volume` **quina lletra** té Windows aquí dins abans d'executar `sfc`: pot no ser `C:`.

## 10. Lliurament

**Pt1:** taula de tria amb enllaços; captura de la verificació de les imatges, i del que surt si no coincideixen; particions de les dues màquines, explicades; inventari de programari amb l'origen; una avaria resolta, pas a pas i amb el registre; registre
de canvis; i un resum en anglès dels requisits de [Windows 11](https://learn.microsoft.com/en-us/windows/whats-new/windows-11-requirements).

## Autoavaluació

??? question "`sha256sum` diu que coincideix, però `gpg` diu *BAD signature*. Instal·les?"
    No. El fitxer de resums no és el que va signar Ubuntu: poden haver canviat els resums i la imatge alhora.

??? question "Què guanyes instal·lant un programa amb `apt` en lloc de baixar-lo d'un web?"
    Origen signat, dependències, actualitzacions amb la resta del sistema i desinstal·lació neta.

??? question "`apt upgrade` ha posat un nucli nou, però `uname -r` ensenya el vell. Per què?"
    Perquè encara no s'ha reiniciat. El nucli en marxa és el que es va carregar en arrencar.

??? question "Per què una contrasenya de Linux es pot canviar des de GRUB i què ho evita?"
    Perquè qui controla l'arrencada controla el sistema. Ho eviten una contrasenya a GRUB i al firmware i, sobretot, el xifratge del disc.

## Criteris d'avaluació treballats

| Criteri | Apartat |
| --- | --- |
| 1a Identifica els elements funcionals d'un sistema informàtic. | 1, 7 |
| 1b Identifica les característiques, funcions i arquitectura d'un sistema operatiu. | 1 |
| 1c Compara diferents sistemes operatius, les seves versions i llicències d'ús. | 2 |
| 1d* Realitza instal·lacions de diferents sistemes operatius, comprovant abans la integritat de les imatges. | 3, 4, 5 |
| 1e Preveu i aplica tècniques d'actualització i rescat del sistema. | 5, 7, 9 |
| 1f Soluciona incidències del sistema i procés d'inici. | 8, 9 |
| 1g Utilitza eines per conèixer el programari instal·lat en el sistema i el seu origen. | 7 |
| 1h Elabora documentació de suport relativa a les instal·lacions i les incidències. | 10 |
| 1i* Interpreta documentació professional en llengua anglesa. | 2, 10 |
