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
