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
