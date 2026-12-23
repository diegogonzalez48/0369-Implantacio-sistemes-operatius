# A5 · Accés a recursos i directives

<!-- carpeta: recursos -->

> **RA5.** Administra l'accés a dominis analitzant i respectant requeriments de seguretat.

!!! tip "Teoria general"
    La teoria completa, amb els títols del currículum, és a [5. Administració de l'accés al domini](teoria/5-acces-domini.md).

!!! abstract "A5 · Accés a recursos i directives (16 h, setmanes 21–24)"
    - **Pt5** Matriu de permisos aplicada a Windows i a Linux, provada cel·la per cel·la, una delegació i quatre directives.
    - **Q5** Qüestionari. La prova **Pe3** (setmana 27) també avalua el RA5.

Vendes ha d'escriure les ofertes. Direcció les ha de llegir. Taller no ha de saber ni que hi són.

## 1. Unir `pc01` al domini

```powershell title="pc01"
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 10.10.10.10
Resolve-DnsName empresa.lab
Add-Computer -DomainName empresa.lab -OUPath 'OU=Equips,OU=Empresa,DC=empresa,DC=lab' -Credential EMPRESA\Administrador -Restart
```

I a `dc01`, tanca una porta que ve oberta: que qualsevol usuari pugui unir equips.

```powershell
Set-ADDomain empresa.lab -Replace @{ 'ms-DS-MachineAccountQuota' = 0 }
Get-ADComputer pc01 | Format-List DistinguishedName, Enabled
```

Provoca'n l'error clàssic: posa a `pc01` el DNS `9.9.9.9` i intenta entrar amb un usuari que no hi hagi entrat mai. I amb un que sí? Per què hi pot entrar?

## 2. La matriu, abans de res

| Carpeta | `vendes` | `direccio` | `taller` | `informatica` |
| --- | --- | --- | --- | --- |
| `vendes` | Escriure | Llegir | — | — |
| `direccio` | — | Escriure | — | — |
| `comu` | Escriure, esborrar només el que és seu | Ídem | Ídem | Ídem |

Són dotze cel·les. Cadascuna s'haurà de **provar**, i les buides més que cap.

## 3. Recursos a Windows

<!-- exemple: Recursos.ps1 -->
```powershell title="Recursos.ps1"
#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Crea i comparteix les carpetes dels departaments, amb permisos NTFS per a grups del domini.
#>
[CmdletBinding()]
param(
    [string]$Arrel = 'D:\Dades',
    [string]$NetBios = 'EMPRESA',
    [string[]]$Departaments = @('direccio', 'vendes', 'taller', 'informatica')
)
$ErrorActionPreference = 'Stop'

# SID en lloc de noms: funcionen sigui quin sigui l'idioma de Windows.
$sistema = '*S-1-5-18'
$admins = '*S-1-5-32-544'

foreach ($d in $Departaments) {
    $cami = Join-Path $Arrel $d
    New-Item -ItemType Directory -Path $cami -Force | Out-Null
    # Es talla l'herència i es diu exactament qui hi entra. (OI)(CI): fitxers i subcarpetes.
    icacls.exe $cami /inheritance:r /grant "${sistema}:(OI)(CI)F" "${admins}:(OI)(CI)F" "$NetBios\DL_${d}_RW:(OI)(CI)M" | Out-Null
    if ($LASTEXITCODE) { throw "icacls ha fallat a $cami" }

    if (-not (Get-SmbShare -Name $d -ErrorAction SilentlyContinue)) {
        $tots = (New-Object System.Security.Principal.SecurityIdentifier 'S-1-5-11').Translate([System.Security.Principal.NTAccount]).Value
        New-SmbShare -Name $d -Path $cami -ChangeAccess $tots -FolderEnumerationMode AccessBased -EncryptData $true | Out-Null
    }
}
Get-SmbShare -Special $false | Format-Table Name, Path, EncryptData, FolderEnumerationMode
```

El guió dona `RW` a cada departament. Falta que **direcció llegeixi vendes**. Fes-ho com cal: un grup local de domini nou (`DL_vendes_R`), amb `G_direccio` a dins, i el permís al grup.

```powershell
New-ADGroup DL_vendes_R -GroupScope DomainLocal -Path 'OU=Grups,OU=Empresa,DC=empresa,DC=lab'
Add-ADGroupMember DL_vendes_R -Members G_direccio
icacls D:\Dades\vendes /grant 'EMPRESA\DL_vendes_R:(OI)(CI)RX'
icacls D:\Dades\vendes
```

Entendre la sortida d'`icacls`: `(OI)` els fitxers hereten, `(CI)` les subcarpetes hereten, `(IO)` no s'aplica a la carpeta mateixa, `(I)` és heretat; `F` tot, `M` modificar, `RX` llegir i executar.

### Provar

Des de `pc01`, entra amb un usuari de cada departament i omple la matriu amb el que passa **de debò**. Després, compara-ho amb *Accés efectiu*. Coincideixen?

Dos experiments:

1. Afegeix un usuari a un grup amb la sessió oberta. Quan ho nota? (`whoami /groups`)
2. Crea un fitxer a `D:\Dades` i **mou-lo** a `vendes` des del mateix servidor. Té els permisos de la carpeta nova? I si el **copies**?

## 4. Recursos a Linux

### Permisos i ACL

<!-- exemple: permisos.sh -->
```bash title="permisos.sh"
#!/usr/bin/env bash
# Directoris compartits per departament: vendes hi escriu, direcció hi llegeix, ningú més hi entra.
# Ús: sudo ./permisos.sh        (l'arrel es pot canviar amb ARREL)
set -euo pipefail

ARREL=${ARREL:-/srv/dades}
for grup in direccio vendes taller informatica empresa; do
    getent group "$grup" > /dev/null || groupadd "$grup"
done

install -d -m 755 "$ARREL"
install -d -o root -g vendes -m 2770 "$ARREL/vendes"      # 2: els fitxers nous són del grup vendes
install -d -o root -g empresa -m 3770 "$ARREL/comu"       # 3: a més, cadascú només esborra el seu

setfacl -m g:direccio:rx "$ARREL/vendes"                  # el que hi ha ara
setfacl -m d:g:vendes:rwx,d:g:direccio:rx,d:o::--- "$ARREL/vendes"    # el que s'hi crearà
setfacl -m d:g:empresa:rwx,d:o::--- "$ARREL/comu"
getfacl --absolute-names "$ARREL/vendes"
```

```bash
$ sudo ./permisos.sh
$ for u in aroca bserra cvidal dlopez eferrer fortiz; do sudo usermod -aG empresa "$u"; done
$ sudo -u bserra sh -c 'echo oferta > /srv/dades/vendes/oferta.txt'
$ ls -l /srv/dades/vendes
-rw-rw----+ 1 bserra vendes 7 Dec 23 20:38 oferta.txt
```

En Bilal l'ha creat, i el fitxer és del **grup** `vendes` i la Carla hi pot escriure, tot i la `umask`. Quin bit i quina llista ho han fet possible?

```bash
$ sudo -u aroca cat /srv/dades/vendes/oferta.txt              # direcció llegeix
$ sudo -u aroca sh -c 'echo x >> /srv/dades/vendes/oferta.txt'    # però no escriu
sh: 1: cannot create /srv/dades/vendes/oferta.txt: Permission denied
$ sudo -u dlopez ls /srv/dades/vendes                         # taller, res
$ sudo -u bserra sh -c 'echo a > /srv/dades/comu/a'; sudo -u dlopez rm -f /srv/dades/comu/a
rm: cannot remove '/srv/dades/comu/a': Operation not permitted
```

### Samba

<!-- exemple: empresa.conf -->
```ini title="/etc/samba/empresa.conf"
# Recursos de srv01. S'afegeix al final de /etc/samba/smb.conf amb: include = /etc/samba/empresa.conf
[global]
    server min protocol = SMB3
    server signing = mandatory
    map to guest = Never

[vendes]
    path = /srv/dades/vendes
    valid users = @vendes @direccio
    write list = @vendes
    read only = yes
    inherit acls = yes
    vfs objects = full_audit
    full_audit:success = unlinkat renameat
    full_audit:failure = connect
    full_audit:prefix = %u|%I|%S

[comu]
    path = /srv/dades/comu
    valid users = @empresa
    read only = no
    inherit acls = yes
```

```bash
$ sudo apt install samba smbclient
$ sudo cp empresa.conf /etc/samba/ && echo 'include = /etc/samba/empresa.conf' | sudo tee -a /etc/samba/smb.conf
$ testparm -s
$ sudo smbpasswd -a bserra && sudo smbpasswd -a aroca && sudo smbpasswd -a dlopez
$ sudo systemctl restart smbd
```

```bash title="Provar-ho, també el que ha de fallar"
$ smbclient //srv01/vendes -U bserra -c 'ls; put oferta2.txt'
$ smbclient //srv01/vendes -U aroca -c 'get oferta.txt; put intrus.txt'
NT_STATUS_ACCESS_DENIED opening remote file \intrus.txt
$ smbclient //srv01/vendes -U dlopez -c ls
tree connect failed: NT_STATUS_ACCESS_DENIED
$ journalctl -t smbd_audit -n 5 --no-pager
```

L'Aina entra i no pot escriure; en Dídac ni entra. L'últim registre diu qui ha canviat o esborrat fitxers: el farem servir a l'A7.

En aquest curs `srv01` té comptes propis. Que faci servir els del domini (SSSD, Winbind) és de 0374, a segon.

### NFS

<!-- exemple: empresa.exports -->
```text title="/etc/exports.d/empresa.exports"
# /etc/exports.d/empresa.exports
/srv/dades/comu   10.10.10.0/24(rw,sync,no_subtree_check,root_squash)
/srv/dades/vendes 10.10.10.102(ro,sync,no_subtree_check,all_squash)
```

```bash
$ sudo apt install nfs-kernel-server
$ sudo mkdir -p /etc/exports.d && sudo cp empresa.exports /etc/exports.d/
$ sudo exportfs -ra && sudo exportfs -v
```

Munta `/srv/dades/comu` des de `pc02` o una altra màquina Linux i intenta crear-hi un fitxer **com a `root`**. No pots: és `root_squash`. Després crea-hi un usuari amb el mateix **UID** que en Bilal i un altre nom. Què veu? Per què això és greu?

## 5. Delegar

L'Elna (`eferrer`) és l'encarregada de taller i ha de poder restablir les contrasenyes **del seu departament**.

1. Grup `DEL_contrasenyes_taller`, amb l'Elna a dins.
2. *Usuaris i equips d'Active Directory* → OU `taller` → *Delega el control* → *Restablir contrasenyes*.
3. Instal·la les eines remotes a `pc01` i entra-hi com a `eferrer`:

```powershell
Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0
Set-ADAccountPassword dlopez -Reset      # ha de funcionar
Set-ADAccountPassword bserra -Reset      # ha de fallar
```

## 6. Directives

Quatre GPO, cadascuna amb un nom que digui què fa:

| Nom | Enllaçada a | Configuració |
| --- | --- | --- |
| `Equips - Seguretat bàsica` | OU `Equips` | Avís legal en iniciar sessió; bloqueig als 10 min; tallafoc actiu als tres perfils |
| `Usuaris - Unitats de xarxa` | OU `Usuaris` | Preferències: `V:` → `\\dc01\vendes`, amb selecció d'element pel grup `G_vendes` |
| `Taller - Escriptori restringit` | OU `taller` | Sense accés al Tauler de control |
| `Equips - Carpetes sense connexió` | OU `Equips` | Activar fitxers sense connexió, i prohibir-los per a `direccio` |

```powershell title="Crear i enllaçar des de la consola"
New-GPO 'Taller - Escriptori restringit' |
    New-GPLink -Target 'OU=taller,OU=Usuaris,OU=Empresa,DC=empresa,DC=lab'
Set-GPRegistryValue 'Taller - Escriptori restringit' -Key 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer' `
    -ValueName NoControlPanel -Type DWord -Value 1
```

Comprova-ho sempre **des del client**:

```powershell title="pc01"
gpupdate /force
gpresult /r
gpresult /h informe.html
```

### Àmbit

1. Fes una GPO al **domini** que tregui el Tauler de control a tothom i una altra a l'OU `informatica` que el torni a donar. Qui guanya?
2. Marca la del domini com a *Forçada*. I ara?
3. Desfes-ho tot. Per què ha estat mala idea començar pel domini?

Treballa **fora de línia**: obre `V:`, marca un fitxer com a sempre disponible, desconnecta la xarxa de `pc01`, modifica'l, i canvia'l també des de `dc01`. Torna a connectar. Què et pregunta?

Finalment, `Backup-GPO -All -Path D:\Copies\GPO`. I afegeix-ho al pla de còpies de l'A3.

## 7. «No puc entrar a la carpeta»

Màquines amb una avaria cadascuna. Segueix l'ordre i apunta on era:

| Pregunta | Com es comprova |
| --- | --- |
| Hi arriba? | `Test-NetConnection dc01 -Port 445` |
| Amb quin usuari hi ha entrat? | `whoami`, `net use`, `klist` |
| És al grup, i ha tornat a entrar? | `whoami /groups` |
| Permís de compartició | `Get-SmbShareAccess vendes` |
| Permís NTFS, i denegacions | `icacls`, *Accés efectiu* |
| Una directiva? | `gpresult /r` |

## 8. Lliurament

**Pt5:** matriu de permisos **amb el resultat de cada prova** a Windows i a Samba; explicació dels dos experiments; delegació amb la prova del que no permet; informe de `gpresult` de dos usuaris diferents, comentat; una avaria resolta; i registre de canvis.

## Autoavaluació

??? question "A Samba, en Bilal pot escriure a `vendes` però els fitxers surten amb el grup `bserra`. Què falta?"
    El bit *setgid* al directori (`chmod g+s`), que fa que els fitxers nous siguin del grup de la carpeta.

??? question "Una directiva d'equip nova no s'aplica a `pc01`. `gpresult` no l'esmenta. Primera sospita?"
    Que `pc01` no és a l'OU on està enllaçada: potser encara és al contenidor `Computers`.

??? question "Per què `Recursos.ps1` talla l'herència?"
    Perquè `D:\` dona accés de lectura a tots els usuaris, i les carpetes l'heretarien.

??? question "Has posat `browseable = no` a la carpeta de nòmines. Està protegida?"
    No. Només no surt a la llista. Qui en sàpiga el nom hi arriba, si els permisos ho deixen.

## Criteris d'avaluació treballats

| Criteri | Apartat |
| --- | --- |
| 5a Incorpora equips al domini. | 1 |
| 5b Preveu bloquejos d'accessos no autoritzats al domini. | 1, 6 |
| 5c* Administra l'accés a recursos locals i recursos en xarxa, donant els permisos a grups i amb mínim privilegi. | 2, 3, 4 |
| 5d Atén als requeriments de seguretat. | 4, 5, 6 |
| 5e Implementa i verifica directives de grup. | 6 |
| 5f Assigna directives de grup. | 6 |
| 5g Documenta les tasques i les incidències. | 7, 8 |
