#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Dona d'alta comptes locals de Windows a partir d'un CSV: usuari,nom,cognoms,departament
.EXAMPLE
    .\Alta-Usuaris.ps1 -Csv usuaris.csv -Verbose
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][string]$Csv
)
$ErrorActionPreference = 'Stop'

$inicial = Read-Host -AsSecureString 'Contrasenya inicial (l''hauran de canviar)'

foreach ($fila in Import-Csv -Path $Csv -Encoding utf8) {
    if (Get-LocalUser -Name $fila.usuari -ErrorAction SilentlyContinue) {
        Write-Verbose "Ja existeix: $($fila.usuari)"
        continue
    }
    if (-not $PSCmdlet.ShouldProcess($fila.usuari, 'Crear el compte')) { continue }

    if (-not (Get-LocalGroup -Name $fila.departament -ErrorAction SilentlyContinue)) {
        New-LocalGroup -Name $fila.departament | Out-Null
    }
    New-LocalUser -Name $fila.usuari -FullName "$($fila.nom) $($fila.cognoms)" -Password $inicial | Out-Null
    Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $fila.usuari     # el grup «Usuaris», en qualsevol idioma
    Add-LocalGroupMember -Group $fila.departament -Member $fila.usuari
    # New-LocalUser no té cap paràmetre per obligar a canviar la contrasenya: ho fa net user.
    net.exe user $fila.usuari /logonpasswordchg:yes | Out-Null
    Write-Output "Creat: $($fila.usuari) ($($fila.departament))"
}
