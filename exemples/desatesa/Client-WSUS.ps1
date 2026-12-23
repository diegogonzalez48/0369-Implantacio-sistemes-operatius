#Requires -Modules GroupPolicy
<#
.SYNOPSIS
    Crea la directiva que envia els equips de l'OU Equips al servidor WSUS de dc01.
#>
[CmdletBinding()]
param(
    [string]$Servidor = 'https://dc01.empresa.lab:8531',
    [string]$Ou = 'OU=Equips,OU=Empresa,DC=empresa,DC=lab'
)
$ErrorActionPreference = 'Stop'
$nom = 'Equips - Actualitzacions (WSUS)'
$wu = 'HKLM\Software\Policies\Microsoft\Windows\WindowsUpdate'

if (-not (Get-GPO -Name $nom -ErrorAction SilentlyContinue)) {
    New-GPO -Name $nom -Comment 'Actualitzacions aprovades a WSUS, cada dia a les 12 h' | Out-Null
    New-GPLink -Name $nom -Target $Ou | Out-Null
}
$text = @{ WUServer = $Servidor; WUStatusServer = $Servidor; TargetGroup = 'Pilot' }
foreach ($v in $text.Keys) {
    Set-GPRegistryValue -Name $nom -Key $wu -ValueName $v -Type String -Value $text[$v] | Out-Null
}
Set-GPRegistryValue -Name $nom -Key $wu -ValueName TargetGroupEnabled -Type DWord -Value 1 | Out-Null
$au = @{ UseWUServer = 1; NoAutoUpdate = 0; AUOptions = 4; ScheduledInstallDay = 0; ScheduledInstallTime = 12 }
foreach ($v in $au.Keys) {
    Set-GPRegistryValue -Name $nom -Key "$wu\AU" -ValueName $v -Type DWord -Value $au[$v] | Out-Null
}
Get-GPOReport -Name $nom -ReportType Xml | Out-File "$env:TEMP\wsus.xml"
