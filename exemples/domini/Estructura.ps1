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
