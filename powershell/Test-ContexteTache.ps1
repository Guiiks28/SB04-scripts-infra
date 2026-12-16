#Requires -Version 5.1
<#
.SYNOPSIS
    Affiche le contexte d'exécution réel d'une tâche planifiée.
.DESCRIPTION
    Enregistre l'identité, le profil utilisateur, le répertoire courant
    et la politique d'exécution dans un fichier texte.
.PARAMETER DossierSortie
    Dossier dans lequel créer le fichier contexte-tache.txt.
.EXAMPLE
    .\Test-ContexteTache.ps1 -DossierSortie 'C:\Inventaires'
#>

param(
    [string]$DossierSortie = "$env:USERPROFILE\Inventaires"
)

if ([string]::IsNullOrWhiteSpace($DossierSortie)) {
    Write-Error "Le dossier de sortie ne peut pas être vide."
    exit 1
}

try {
    if (-not (Test-Path -LiteralPath $DossierSortie)) {
        New-Item -Path $DossierSortie -ItemType Directory -Force -ErrorAction Stop | Out-Null
    }

    $lignes = @(
        "Identite    : $([Security.Principal.WindowsIdentity]::GetCurrent().Name)"
        "USERPROFILE : $env:USERPROFILE"
        "Repertoire  : $($PWD.Path)"
        "Politique   : $(Get-ExecutionPolicy)"
    )

    $fichierSortie = Join-Path -Path $DossierSortie -ChildPath 'contexte-tache.txt'
    $lignes | Set-Content -LiteralPath $fichierSortie -Encoding UTF8 -ErrorAction Stop
    Write-Output "Contexte enregistré dans : $fichierSortie"
}
catch {
    Write-Error "Impossible d'enregistrer le contexte dans '$DossierSortie' : $($_.Exception.Message)"
    exit 2
}
