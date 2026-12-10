#Requires -Version 5.1
<#
.SYNOPSIS
    Affiche le contexte d'exécution réel d'une tâche planifiée.
#>

$lignes = @(
    "Identite    : $([Security.Principal.WindowsIdentity]::GetCurrent().Name)"
    "USERPROFILE : $env:USERPROFILE"
    "Repertoire  : $($PWD.Path)"
    "Politique   : $(Get-ExecutionPolicy)"
)

$lignes | Set-Content -Path 'C:\Inventaires\contexte-tache.txt' -Encoding UTF8