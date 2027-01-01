# A4 · El domini

<!-- carpeta: domini -->

> **RA4.** Centralitza la informació en servidors administrant estructures de dominis i analitzant-ne els avantatges.

!!! tip "Teoria general"
    La teoria completa, amb els títols del currículum, és a [4. Administració de dominis](teoria/4-dominis.md).

!!! abstract "A4 · El domini (20 h, setmanes 16–20)"
    - **Pt4** Domini `empresa.lab` amb unitats organitzatives, grups AGDLP, comptes, plantilla, carpetes personals i un perfil mòbil.
    - **Q4** Qüestionari i prova **Pe2** (setmana 20, RA3 i RA4).

## 1. Per què

Amb els comptes de l'A2: quants canvis has de fer si en Bilal vol canviar la contrasenya a `pc01`, `srv01` i `dc01`? I si fossin vint equips? Compta-ho, i escriu el número a l'informe.

## 2. Preparar `dc01`

| Requisit | Comprovació |
| --- | --- |
| Nom definitiu | `hostname` |
| Adreça fixa | `Get-NetIPInterface -AddressFamily IPv4 | ft InterfaceAlias, Dhcp` |
| Hora i zona | `Get-Date`, `Get-TimeZone` |
| Actualitzat | `sconfig`, opció 6 |
| Instantània | `abans-A4` |

!!! note "Sobre el nom `empresa.lab`"
    `.lab` no és un domini reservat: aquí no surt mai del laboratori. En una empresa de debò, el domini ha de ser un subdomini d'un nom **que sigui seu**, com `ad.empresa.cat`.

<!-- exemple: Crea-Domini.ps1 -->
```powershell title="Crea-Domini.ps1"
#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Converteix aquest servidor en el primer controlador del domini empresa.lab. Reinicia el servidor.
.NOTES
    Abans: nom definitiu (dc01), adreça fixa i una instantània de la màquina.
#>
[CmdletBinding()]
param(
    [string]$Domini = 'empresa.lab',
    [string]$NetBios = 'EMPRESA'
)
$ErrorActionPreference = 'Stop'

$dhcp = Get-NetIPInterface -AddressFamily IPv4 -ConnectionState Connected |
    Where-Object { $_.InterfaceAlias -notlike 'Loopback*' -and $_.Dhcp -eq 'Enabled' }
if ($dhcp) { throw "Encara hi ha una interfície amb DHCP: $($dhcp.InterfaceAlias). Posa-hi una adreça fixa." }

Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

$parametres = @{
    DomainName                    = $Domini
    DomainNetbiosName             = $NetBios
    InstallDns                    = $true
    SafeModeAdministratorPassword = Read-Host -AsSecureString 'Contrasenya del mode de restauració (DSRM)'
}
Test-ADDSForestInstallation @parametres
Install-ADDSForest @parametres -Force
```

Què fa `Test-ADDSForestInstallation` i per què va abans? On guardaràs la contrasenya de DSRM, i quan la necessitaràs?

Després de reiniciar:

```powershell
Get-ADDomain | Format-List DNSRoot, DomainMode, PDCEmulator
Get-ADDomainController | Format-List HostName, IsGlobalCatalog, OperationMasterRoles
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.empresa.lab
dcdiag /q
Get-SmbShare SYSVOL, NETLOGON
```

Les advertències de `dcdiag` just després d'instal·lar solen desaparèixer al cap d'una estona. Torna-ho a passar abans de preocupar-te.

Configura el reenviador del DNS perquè el domini resolgui també internet, i l'hora:

```powershell
Set-DnsServerForwarder -IPAddress 9.9.9.9
w32tm /config /manualpeerlist:"0.es.pool.ntp.org 1.es.pool.ntp.org" /syncfromflags:manual /reliable:yes /update
```

## 3. Llegir l'arbre

[![El domini empresa.lab amb les unitats Usuaris, Grups i Equips, i el nom complet d'un compte](assets/images/arbre-domini.svg){ width="800" loading=lazy }](assets/images/arbre-domini.svg)

Obre `ldp.exe`, connecta't a `dc01` i identifica-t'hi. O des de `srv01`:

```bash
$ sudo apt install ldap-utils krb5-user libsasl2-modules-gssapi-mit
$ kinit Administrador@EMPRESA.LAB
$ ldapsearch -LLL -Y GSSAPI -H ldap://dc01.empresa.lab -b 'dc=empresa,dc=lab' '(objectClass=user)' sAMAccountName
```

`srv01` ha de fer servir `10.10.10.10` com a DNS i tenir l'hora correcta: Kerberos no perdona. I prova una identificació simple, sense xifrar:

```bash
$ ldapsearch -x -H ldap://dc01.empresa.lab -D 'EMPRESA\Administrador' -W -b 'dc=empresa,dc=lab' -s base
```

Un domini nou de Windows Server 2025 l'ha de rebutjar. Quin perill evita?

## 4. Dissenyar abans de crear

En grups de tres, dibuixeu les unitats organitzatives i ompliu:

| Grup global (persones) | Grup local de domini (permís) | Recurs |
| --- | --- | --- |
| `G_vendes` | `DL_vendes_RW` | `D:\Dades\vendes` |
| … | … | … |

Dues preguntes que han de quedar resoltes: què passa quan arribi una segona oficina? I on van els equips?

## 5. Usuaris

Tres maneres, per ordre:

**A mà**, un compte, al *Centre d'administració d'Active Directory*. Obre l'historial de PowerShell, a sota: és l'ordre que ha executat per tu.

**Amb plantilla.** Crea `_plantilla_vendes`, **desactivada**, amb el departament, l'horari, el grup `G_vendes` i la carpeta personal `\\dc01\personals$\%username%`. Copia-la des d'*Usuaris i equips d'Active Directory*. Què s'ha copiat i què no?

**Des del CSV** de l'A2, amb tota l'estructura:

<!-- exemple: Estructura.ps1 -->
```powershell title="Estructura.ps1"
#Requires -Modules ActiveDirectory
<#
.SYNOPSIS
    Crea les unitats organitzatives, els grups i els usuaris del domini a partir d'un CSV.
.DESCRIPTION
    Es pot tornar a executar: el que ja existeix no es toca.
.EXAMPLE
    .\Estructura.ps1 -Csv ..\usuaris\usuaris.csv
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Csv,
    [string]$Servidor = 'dc01'
)
$ErrorActionPreference = 'Stop'

$dn = (Get-ADDomain).DistinguishedName
$sufix = (Get-ADDomain).DNSRoot
$arrel = "OU=Empresa,$dn"

function Confirm-OU([string]$Nom, [string]$Cami) {
    if (-not (Get-ADOrganizationalUnit -Filter "Name -eq '$Nom'" -SearchBase $Cami -SearchScope OneLevel)) {
        New-ADOrganizationalUnit -Name $Nom -Path $Cami -ProtectedFromAccidentalDeletion $true
    }
}
function Confirm-Grup([string]$Nom, [string]$Ambit) {
    if (-not (Get-ADGroup -Filter "Name -eq '$Nom'")) {
        New-ADGroup -Name $Nom -GroupScope $Ambit -GroupCategory Security -Path "OU=Grups,$arrel"
    }
}

Confirm-OU 'Empresa' $dn
'Usuaris', 'Equips', 'Grups' | ForEach-Object { Confirm-OU $_ $arrel }

$files = Import-Csv -Path $Csv -Encoding utf8
foreach ($departament in $files.departament | Sort-Object -Unique) {
    Confirm-OU $departament "OU=Usuaris,$arrel"
    Confirm-Grup "G_$departament" Global               # persones
    Confirm-Grup "DL_${departament}_RW" DomainLocal    # permisos sobre el recurs
    Add-ADGroupMember "DL_${departament}_RW" -Members "G_$departament"
}

$inicial = Read-Host -AsSecureString 'Contrasenya inicial (l''hauran de canviar)'
foreach ($f in $files) {
    if (Get-ADUser -Filter "SamAccountName -eq '$($f.usuari)'") { continue }
    $nou = @{
        Name                  = "$($f.nom) $($f.cognoms)"
        GivenName             = $f.nom
        Surname               = $f.cognoms
        SamAccountName        = $f.usuari
        UserPrincipalName     = "$($f.usuari)@$sufix"
        Department            = $f.departament
        Path                  = "OU=$($f.departament),OU=Usuaris,$arrel"
        AccountPassword       = $inicial
        ChangePasswordAtLogon = $true
        Enabled               = $true
        HomeDrive             = 'H:'
        HomeDirectory         = "\\$Servidor\personals$\$($f.usuari)"
    }
    New-ADUser @nou
    Add-ADGroupMember "G_$($f.departament)" -Members $f.usuari
    Write-Output "Creat: $($f.usuari)"
}
```

```powershell
Get-ADUser -Filter * -SearchBase 'OU=Empresa,DC=empresa,DC=lab' -Properties Department |
    Format-Table SamAccountName, Department, Enabled
Get-ADGroupMember DL_vendes_RW -Recursive | Select-Object SamAccountName
```

La segona ordre respon a «qui pot escriure a vendes?» mirant un sol grup. Això és AGDLP.

## 6. Contrasenyes i bloqueig

```powershell
Set-ADDefaultDomainPasswordPolicy -Identity empresa.lab -MinPasswordLength 14 -MaxPasswordAge 0 `
    -LockoutThreshold 10 -LockoutDuration 00:15 -LockoutObservationWindow 00:15

New-ADFineGrainedPasswordPolicy -Name Administradors -Precedence 10 -MinPasswordLength 20 -ComplexityEnabled $true `
    -LockoutThreshold 5 -LockoutDuration 00:30 -LockoutObservationWindow 00:30
Add-ADFineGrainedPasswordPolicySubject Administradors -Subjects 'Domain Admins'     # el nom depèn de l'idioma de Windows
Get-ADUserResultantPasswordPolicy Administrador
```

La directiva clàssica no deixa passar de **14** caràcters; l'específica, sí.

Bloqueja `bserra` des de `pc01` amb deu errors i segueix tot el camí: `Search-ADAccount -LockedOut`, l'esdeveniment 4740 a `dc01` (quin equip diu?) i `Unlock-ADAccount bserra`.

## 7. Carpetes personals

```powershell title="dc01: l'arrel on viuran totes"
$arrel = 'D:\Personals'
New-Item $arrel -ItemType Directory
icacls $arrel /inheritance:r /grant '*S-1-5-18:(OI)(CI)F' '*S-1-5-32-544:(OI)(CI)F' '*S-1-3-0:(OI)(CI)(IO)F' '*S-1-5-11:(RD,X,RA,RC)'
New-SmbShare 'personals$' -Path $arrel -FullAccess 'EMPRESA\Domain Users' -FolderEnumerationMode AccessBased     # «Domain Users» canvia amb l'idioma

foreach ($u in Get-ADUser -Filter "HomeDirectory -like '*'" -Properties HomeDirectory) {
    $c = Join-Path $arrel $u.SamAccountName
    New-Item $c -ItemType Directory -Force | Out-Null
    icacls $c /grant "EMPRESA\$($u.SamAccountName):(OI)(CI)M" | Out-Null
}
```

`S-1-3-0` és el *propietari creador* i `S-1-5-11`, els usuaris autenticats: per SID funcionen en qualsevol idioma. `New-ADUser` només apunta la ruta al compte; la carpeta, l'hem de crear nosaltres.

Uneix `pc01` al domini (apartat 1 de l'[A5](a5-recursos-directives.md)) i comprova:

1. `bserra` veu la unitat `H:` i hi desa un document.
2. `bserra` **no** pot obrir `\\dc01\personals$\aroca`.
3. El document és a `D:\Personals\bserra`.

## 8. Perfil mòbil i obligatori

```powershell
Set-ADUser cvidal -ProfilePath '\\dc01\perfils$\cvidal'
```

Crea abans el recurs `perfils$`, amb els mateixos permisos que l'anterior. Entra com a `cvidal` a `pc01`, canvia el fons, desa un fitxer de 200 MB a l'escriptori i tanca la sessió. **Cronometra** l'inici de sessió següent. Mira el nom de la carpeta al servidor: d'on surt
el `.V6`?

Ara converteix una còpia del perfil en **obligatori**: `NTUSER.DAT` → `NTUSER.MAN`. A quin lloc de l'empresa té sentit?

## 9. El mateix domini amb programari lliure

`samba-ad.sh` crea un controlador de domini compatible amb Active Directory. **Només** en una màquina nova o en una instantània que puguis llençar, i en una xarxa **a part**: dos dominis amb el mateix nom a la mateixa xarxa es fan nosa.

```bash
$ sudo apt install samba samba-ad-dc samba-ad-provision krb5-user ldb-tools
$ sudo mkdir -p /etc/systemd/resolved.conf.d
$ printf '[Resolve]\nDNSStubListener=no\n' | sudo tee /etc/systemd/resolved.conf.d/domini.conf
$ sudo ln -sf ../run/systemd/resolve/resolv.conf /etc/resolv.conf && sudo systemctl restart systemd-resolved
$ sudo ./samba-ad.sh ../usuaris/usuaris.csv
$ sudo samba-tool domain passwordsettings show
$ sudo samba-tool group listmembers DL_vendes_RW
$ sudo samba-tool ou list
$ host -t SRV _ldap._tcp.empresa.lab 127.0.0.1
_ldap._tcp.empresa.lab has SRV record 0 100 389 dc1.empresa.lab.
```

Les tres línies de `resolved` deixen lliure el **port 53**: el resoledor d'Ubuntu l'ocupa i el DNS del domini no podria arrencar.

El bloqueig també funciona. Després de deu errors amb `smbclient`:

```bash
$ smbclient -L localhost -U bserra
session setup failed: NT_STATUS_ACCOUNT_LOCKED_OUT
$ sudo samba-tool user unlock bserra
```

Compara: temps de muntar-lo, eines, nivell funcional (`samba-tool domain level show`), cost de llicències per a 30 persones i què no saps fer. Quan el proposaries?

## 10. Lliurament

**Pt4:** taula de requisits comprovats; dibuix de les OU i taula de grups; sortida de les ordres que demostren l'estructura; plantilla, amb la llista de què es copia i què no; compte bloquejat i l'equip d'origen; prova de les carpetes personals, també la
que **ha de fallar**; temps d'inici amb perfil mòbil; i comparació amb Samba en mitja pàgina.

## Autoavaluació

??? question "Has enllaçat una GPO amb contrasenyes de 20 caràcters a l'OU `informatica` i els usuaris continuen amb 14. Per què?"
    La política de contrasenyes dels comptes del domini només es llegeix a l'arrel. Per a un grup, cal una directiva específica.

??? question "`dc01` té com a únic DNS `9.9.9.9`. Què deixa de funcionar?"
    Tot el que és del domini: aquest servidor no coneix `empresa.lab`. S'ha de fer servir el DNS de `dc01`, amb un reenviador cap a fora.

??? question "Per què la plantilla està desactivada?"
    Perquè ningú no hi pugui entrar: és un compte real, amb grups reals.

??? question "Qui té més poder sobre `D:\Dades\vendes`: en Bilal, que és a `G_vendes`, o `G_vendes`?"
    Cap dels dos no hi té res directament. El permís és de `DL_vendes_RW`, i hi arriben per pertinença.

## Criteris d'avaluació treballats

| Criteri | Apartat |
| --- | --- |
| 4a Implementa dominis. | 1, 2, 9 |
| 4b Administra comptes d'usuari i comptes d'equip. | 5, 6 |
| 4c Centralitza la informació personal dels usuaris del domini mitjançant l'ús de perfils mòbils i carpetes personals. | 7, 8 |
| 4d Crea i administra grups de seguretat. | 4, 5 |
| 4e Crea plantilles que facilitin l'administració d'usuaris amb característiques similars. | 5 |
| 4f Organitza els objectes del domini per facilitar-ne l'administració. | 4, 5 |
| 4g Utilitza màquines virtuals per administrar dominis i verificar-ne el funcionament. | 2, 7, 9 |
| 4h Documenta l'estructura del domini i les tasques realitzades. | 4, 10 |
