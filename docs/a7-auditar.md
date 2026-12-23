# A7 · Auditar els accessos

<!-- carpeta: auditoria -->

> **RA7.** Audita la utilització i l'accés a recursos, identificant i respectant les necessitats de seguretat del sistema.

!!! tip "Teoria general"
    La teoria completa, amb els títols del currículum, és a [7. Directives de seguretat i auditories](teoria/7-auditories.md).

!!! abstract "A7 · Auditar els accessos (12 h, setmanes 28–30)"
    - **Pt7** Pla d'auditoria, auditoria activada i provada als dos sistemes, i informe d'un incident amb accions correctives.
    - **Q7** Qüestionari. La prova **Pe4** (setmana 33) també avalua el RA7.

Direcció vol saber qui ha intentat obrir la carpeta de nòmines. Avui no li podries respondre.

## 1. El pla

En grups de tres, **abans d'activar res**:

| Punt | Decisió |
| --- | --- |
| Objectiu, en una frase | |
| Què s'audita, i què **no** | |
| Correctes, erronis o tots dos | |
| Quant de temps es guarda, i on | |
| Qui ho mira, i cada quan | |
| Com s'informa el personal | |

L'última fila no és opcional: a la feina, el control s'ha de comunicar abans. El marc legal complet es treballa a 0378.

## 2. Drets d'usuari

```powershell title="pc01, amb un usuari normal i amb un administrador"
whoami /priv
whoami /groups
```

Compara les dues llistes. Després, amb una GPO (`Servidors - Drets`), decideix qui pot **iniciar sessió localment** a `dc01` i **per escriptori remot**, i prova amb algú que no.

Exporta la configuració de seguretat, abans i després, i compara-la:

```powershell
secedit /export /cfg C:\abans.inf
Compare-Object (Get-Content C:\abans.inf) (Get-Content C:\despres.inf)
```

Els comptes hi surten com a `*S-1-5-32-544`. Quin grup és?

## 3. Windows

<!-- exemple: Auditoria.ps1 -->
```powershell title="Auditoria.ps1"
#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Activa la directiva d'auditoria avançada i audita els accessos a una carpeta.
.EXAMPLE
    .\Auditoria.ps1 -Carpeta D:\Dades\direccio
#>
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Carpeta)
$ErrorActionPreference = 'Stop'

# Per GUID: els noms de les subcategories depenen de l'idioma de Windows.
$subcategories = [ordered]@{
    '{0CCE9215-69AE-11D9-BED3-505054503030}' = 'success', 'failure'   # Inici de sessió
    '{0CCE9217-69AE-11D9-BED3-505054503030}' = 'success', 'failure'   # Bloqueig de comptes
    '{0CCE9235-69AE-11D9-BED3-505054503030}' = 'success', 'failure'   # Administració de comptes d'usuari
    '{0CCE9237-69AE-11D9-BED3-505054503030}' = 'success', 'failure'   # Administració de grups de seguretat
    '{0CCE921D-69AE-11D9-BED3-505054503030}' = @('failure')           # Sistema de fitxers
    '{0CCE922F-69AE-11D9-BED3-505054503030}' = 'success', 'failure'   # Canvi de la directiva d'auditoria
}
foreach ($guid in $subcategories.Keys) {
    # @(...): amb una sola opció, sense això seria un text i @opcions el passaria lletra per lletra.
    $opcions = @($subcategories[$guid] | ForEach-Object { "/${_}:enable" })
    auditpol.exe /set /subcategory:$guid @opcions | Out-Null
    if ($LASTEXITCODE) { throw "auditpol ha fallat amb $guid" }
}

# La directiva sola no registra res: cada carpeta ha de dir què s'hi audita (la seva SACL).
$tothom = New-Object System.Security.Principal.SecurityIdentifier 'S-1-1-0'
$regla = New-Object System.Security.AccessControl.FileSystemAuditRule(
    $tothom, 'ReadData, WriteData, Delete', 'ContainerInherit, ObjectInherit', 'None', 'Failure')
$acl = Get-Acl -Path $Carpeta -Audit
$acl.AddAuditRule($regla)
Set-Acl -Path $Carpeta -AclObject $acl

wevtutil.exe set-log Security /maxsize:209715200     # 200 MB
auditpol.exe /get /category:*
```

Calen **dues** peces, i el guió posa totes dues. Troba on és cadascuna. En un domini, la primera s'hauria de fer amb una GPO: per què?

```powershell title="dc01"
.\Auditoria.ps1 -Carpeta D:\Dades\direccio
```

Provoca-ho: entra a `pc01` com a `bserra` i intenta obrir `\\dc01\direccio`. Falla també tres vegades la contrasenya. Ara, busca:

```powershell
# Accessos denegats a fitxers
Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=4656,5145 } -MaxEvents 200 |
    Where-Object { $_.KeywordsDisplayNames -match 'error|failure' } |
    Select-Object -First 5 TimeCreated, Message

# Inicis de sessió erronis, com a taula
Get-WinEvent -FilterHashtable @{ LogName='Security'; Id=4625; StartTime=(Get-Date).AddHours(-2) } | ForEach-Object {
    $x = ([xml]$_.ToXml()).Event.EventData.Data
    [pscustomobject]@{
        Hora   = $_.TimeCreated
        Usuari = ($x | Where-Object Name -eq TargetUserName).'#text'
        Origen = ($x | Where-Object Name -eq IpAddress).'#text'
        Tipus  = ($x | Where-Object Name -eq LogonType).'#text'
    }
} | Format-Table
```

!!! warning "Potser no surt on t'esperes"
    Si és el permís de **compartició** el que frena en Bilal, no arriba a tocar la carpeta i la SACL no registra res. Per veure-ho cal la subcategoria *Recurs compartit de fitxers detallat* (esdeveniment 5145), que genera **molts** successos. Activa-la
    una estona, compta'ls i decideix si val la pena.

    I els errors d'inici de sessió amb un compte del domini surten al controlador com a **4771** o **4776**, no sempre com a 4625.

## 4. Linux

<!-- exemple: 50-empresa.rules -->
```text title="/etc/audit/rules.d/50-empresa.rules"
## /etc/audit/rules.d/50-empresa.rules
## Comptes i privilegis
-a always,exit -F arch=b64 -F path=/etc/passwd -F perm=wa -F key=comptes
-a always,exit -F arch=b64 -F path=/etc/shadow -F perm=wa -F key=comptes
-a always,exit -F arch=b64 -F path=/etc/group -F perm=wa -F key=comptes
-a always,exit -F arch=b64 -F path=/etc/sudoers -F perm=wa -F key=privilegis
-a always,exit -F arch=b64 -F dir=/etc/sudoers.d -F perm=wa -F key=privilegis

## Accessos denegats a usuaris. Sense «-F dir=/srv/dades»: si l'aturen a la carpeta, el nucli no arriba
## a saber quin fitxer volia, i una regla amb directori no registraria res.
## statx: el «cat» d'Ubuntu 26.04 (escrit en Rust) pregunta pel fitxer abans d'obrir-lo, i ja falla aquí.
-a always,exit -F arch=b64 -S open,openat,openat2,statx,truncate,unlinkat -F exit=-EACCES -F auid>=1000 -F auid!=unset -F key=denegat
-a always,exit -F arch=b64 -S open,openat,openat2,statx,truncate,unlinkat -F exit=-EPERM -F auid>=1000 -F auid!=unset -F key=denegat

## Fitxers esborrats o reanomenats
-a always,exit -F arch=b64 -S unlink,unlinkat,rename,renameat,renameat2 -F dir=/srv/dades -F auid>=1000 -F auid!=unset -F key=esborrat
```

```bash title="srv01"
$ sudo apt install auditd
$ sudo cp 50-empresa.rules /etc/audit/rules.d/
$ sudo augenrules --load
$ sudo auditctl -l | wc -l
```

Entra per **SSH** com a `dlopez` i prova d'obrir les ofertes de vendes. Després:

```bash
$ sudo ausearch --input-logs -k denegat --format text
At 20:44:28 12/23/26 dlopez unsuccessfully checked-metadata-of /srv/dades/vendes/oferta.txt using /usr/lib/cargo/bin/coreutils/cat
At 20:44:28 12/23/26 dlopez unsuccessfully opened-file /srv/dades/vendes using /usr/lib/cargo/bin/coreutils/ls
$ sudo aureport --auth --summary -i
$ sudo aureport --key --summary -i
```

Llegeix-ho com una frase: qui, què, amb quin resultat i amb quin programa.

### Tres coses que hem après provant-ho

Aquestes regles no van funcionar a la primera. Val la pena saber per què:

1. **Una regla limitada a `/srv/dades` no registrava en Dídac.** El nucli l'atura a la carpeta `vendes` i no arriba a saber quin fitxer volia. La regla no pot portar `-F dir=`; el filtre es fa **en buscar**.
2. **Auditar només `open` tampoc no n'hi havia prou.** El `cat` d'Ubuntu 26.04 pregunta primer per les dades del fitxer (`statx`), i ja falla allà: no arriba mai a obrir-lo. El `cat` de GNU, sí.
3. **`ausearch` dins d'un guió es queda penjat** si no se li diu `--input-logs`: es pensa que ha de llegir de l'entrada estàndard.

La lliçó és la de sempre: una auditoria que no s'ha provat no se sap si audita.

### I els accessos per Samba?

Els fa el procés `smbd`, no la sessió d'en Dídac: l'`auid` és buit i les regles se'ls salten. Per això Samba té el seu propi registre, `full_audit`, que vas activar a l'A5:

```bash
$ journalctl -t smbd_audit --since today --no-pager
… bserra|10.10.10.101|vendes|renameat|ok|/srv/dades/vendes/nou.txt|/srv/dades/vendes/nou2.txt
… bserra|10.10.10.101|vendes|unlinkat|ok|/srv/dades/vendes/nou2.txt
```

## 5. El preu

Mesura-ho amb el que vas aprendre a l'A6. Copia 5.000 fitxers petits a `/srv/dades/comu` tres vegades amb les regles i tres sense (`sudo auditctl -D` les treu; `augenrules --load` les torna a posar):

| | Sense auditoria | Amb auditoria |
| --- | --- | --- |
| Segons (mitjana de 3) | | |
| Línies de registre | | |
| MB de registre | | |

### Conservar

Mira què fa cada sistema quan el registre s'omple:

```bash
$ sudo grep -E '^(max_log_file|num_logs|max_log_file_action)' /etc/audit/auditd.conf
max_log_file = 8
num_logs = 5
max_log_file_action = ROTATE
```

Cinc fitxers de 8 MB: **40 MB** en total. Amb el que acabes de mesurar, quants dies són? Ajusta-ho al pla i fes el mateix a `dc01` (`wevtutil get-log Security`).

Les còpies dels registres han d'anar a un lloc on qui administra `srv01` no les pugui tocar. Proposa'n un amb el que ja tens.

## 6. L'incident

El professorat et dona els registres d'una setmana. Hi ha passat alguna cosa. En parelles:

1. Quants comptes i quins orígens hi ha als errors?
2. Hi ha algun **encert** després de molts errors?
3. Què ha fet aquell compte a partir d'aleshores?
4. Quin permís li ha permès arribar-hi, i li calia?
5. Fes una **cronologia** amb hora, compte, equip i fet.

```bash title="Punts de partida"
$ grep 'Failed password' auth.log | grep -oE 'from [0-9.]+' | sort | uniq -c | sort -rn
$ grep 'Accepted' auth.log
$ grep -E 'sudo|useradd|usermod' auth.log
```

### L'informe

Una pàgina de resum per a direcció, sense cap terme que no entenguin, i les troballes amb: **fet, evidència, risc, causa i recomanació**, amb responsable i data. Separa el que saps del que suposes.

## 7. Lliurament

**Pt7:** pla d'auditoria; comparació de drets; regles i directiva actives, amb la prova d'un accés correcte i d'un de denegat a cada sistema; taula del preu i càlcul dels dies de conservació; i informe de l'incident amb la cronologia.

## Autoavaluació

??? question "`auditpol` diu que *Sistema de fitxers* està activada i no hi ha cap 4656. Què comproves?"
    Que la carpeta tingui una SACL, i que l'accés arribi a la carpeta i no l'hagi aturat abans la compartició.

??? question "Un registre d'`auditd` diu `uid=root` i `auid=fortiz`. Qui ha estat?"
    La Farida, amb `sudo`. L'`auid` es fixa en iniciar la sessió i no canvia.

??? question "Per què les subcategories es posen per GUID al guió?"
    Perquè els noms canvien amb l'idioma de Windows, i un guió amb noms en anglès fallaria en un servidor en català o castellà.

??? question "Una administradora proposa auditar tots els accessos correctes «per si de cas». Què li dius?"
    Que mesuri primer el volum. Amb milers de successos per hora no els mirarà ningú, i els que importen quedaran amagats o sobreescrits.

## Criteris d'avaluació treballats

| Criteri | Apartat |
| --- | --- |
| 7a Administra drets d'usuari i directives de seguretat. | 2 |
| 7b Identifica els successos i esdeveniments auditables. | 1, 3, 4 |
| 7c Elabora un pla d'auditories. | 1 |
| 7d Identifica les repercussions de les auditories en el rendiment del sistema. | 5 |
| 7e Audita successos correctes i erronis. | 3, 4 |
| 7f Audita els intents d'accés i els accessos a recursos del sistema. | 3, 4, 6 |
| 7g* Gestiona els registres d'auditoria, protegint-los i fixant-ne la conservació. | 5 |
| 7h Documenta el procés d'auditoria i els seus resultats. | 6, 7 |
