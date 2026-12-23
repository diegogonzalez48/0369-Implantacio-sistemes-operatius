#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Crea un conjunt de recopiladors que desa una mostra cada 15 segons, per tenir una línia de base.
.EXAMPLE
    .\Linia-Base.ps1; logman start LiniaBase; logman stop LiniaBase
#>
[CmdletBinding()]
param([string]$Desti = 'C:\PerfLogs\LiniaBase')
$ErrorActionPreference = 'Stop'

# Els comptadors canvien de nom amb l'idioma de Windows. Aquests són els noms en anglès.
$comptadors = @(
    '\Processor Information(_Total)\% Processor Time'
    '\System\Processor Queue Length'
    '\Memory\Available MBytes'
    '\Memory\Pages/sec'
    '\PhysicalDisk(_Total)\Avg. Disk sec/Transfer'
    '\PhysicalDisk(_Total)\Current Disk Queue Length'
    '\Network Interface(*)\Bytes Total/sec'
)
$llista = Join-Path $env:TEMP 'comptadors.txt'
Set-Content -Path $llista -Value $comptadors
logman.exe create counter LiniaBase -cf $llista -si 15 -f bincirc -max 100 -o $Desti
if ($LASTEXITCODE) { throw 'logman no ha pogut crear el conjunt.' }
