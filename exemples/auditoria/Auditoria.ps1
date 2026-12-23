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
