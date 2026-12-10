#Requires -Version 5.1
<#
.SYNOPSIS
    Inventaire d'un poste Windows : machine, services et comptes.
.DESCRIPTION
    Collecte les informations de la machine, l'état d'une liste de services
    et les comptes locaux (ou Active Directory), puis exporte le tout
    en rapports CSV horodatés dans un dossier de sortie paramétrable.
.PARAMETER DossierSortie
    Dossier de destination des rapports CSV et du journal.
.PARAMETER Services
    Liste des services dont on veut l'état.
.PARAMETER AvecAD
    Ajoute l'inventaire des comptes et groupes Active Directory.
.EXAMPLE
    .\Get-InventaireMachine.ps1 -DossierSortie 'C:\Inventaires'
.NOTES
    Auteur : prenom.nom@exemple.fr
    Retour : 0 = OK / 1 = usage incorrect / 2 = dossier de sortie inaccessible
             3 = au moins un service introuvable
#>

param(
    [string]$DossierSortie = "$env:USERPROFILE\Inventaires",
    [string[]]$Services = @('Spooler', 'W32Time', 'WinRM')
    )

function Write-Journal {
    param(
        [string]$Fichier,
        [string]$Message
    )
    $ligne = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    Add-Content -Path $Fichier -Value $ligne -Encoding UTF8
}

$horodatage = Get-Date -Format 'yyyyMMdd-HHmmss'
$machine = $env:COMPUTERNAME
$identite = [Security.Principal.WindowsIdentity]::GetCurrent().Name

if ([string]::IsNullOrWhiteSpace($DossierSortie) -or $Services.Count -eq 0) {
    Write-Warning 'Usage : .\Get-InventaireMachine.ps1 [-DossierSortie <chemin>] [-Services <liste>] [-AvecAD]'
    exit 1
}

try {
    if (-not (Test-Path -Path $DossierSortie)) {
        New-Item -Path $DossierSortie -ItemType Directory -Force -ErrorAction Stop | Out-Null
    }
    $cheminJournal = Join-Path -Path $DossierSortie -ChildPath 'journal-inventaire.log'
    Write-Journal -Fichier $cheminJournal -Message "=== Démarrage sur $machine, identité $identite, sortie $DossierSortie ==="
}
catch {
    Write-Warning "Dossier de sortie inaccessible : $DossierSortie"
    Write-Warning $_.Exception.Message
    exit 2
}

Write-Output "Inventaire de $machine, lancé par $identite"
Write-Output "Sortie : $DossierSortie"
Write-Output "Services surveillés : $($Services -join ', ')"

$os = Get-CimInstance -ClassName Win32_OperatingSystem
$cs = Get-CimInstance -ClassName Win32_ComputerSystem

$infosMachine = [PSCustomObject]@{
    Horodatage       = $horodatage
    Machine          = $machine
    SystemeExploit   = $os.Caption
    Version          = $os.Version
    RamTotaleGo      = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
    RamLibreGo       = [math]::Round($os.FreePhysicalMemory / 1MB, 1)
    DernierDemarrage = $os.LastBootUpTime
    UptimeJours      = [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalDays, 1)
}

$infosVolumes = Get-Volume |
    Where-Object { $_.DriveLetter -and $_.Size -gt 0 } |
    ForEach-Object {
        [PSCustomObject]@{
            Horodatage    = $horodatage
            Machine       = $machine
            Lecteur       = $_.DriveLetter
            Etiquette     = $_.FileSystemLabel
            TailleGo      = [math]::Round($_.Size / 1GB, 1)
            LibreGo       = [math]::Round($_.SizeRemaining / 1GB, 1)
            PourcentLibre = [math]::Round(($_.SizeRemaining / $_.Size) * 100, 1)
        }
    }

$infosMachine | Format-List
$infosVolumes | Format-Table -AutoSize

$codeSortie = 0

$infosServices = foreach ($nomService in $Services) {
    try {
        $service = Get-Service -Name $nomService -ErrorAction Stop
        [PSCustomObject]@{
            Horodatage = $horodatage
            Machine    = $machine
            Service    = $service.Name
            NomAffiche = $service.DisplayName
            Statut     = $service.Status
            Demarrage  = $service.StartType
        }
    }
    catch {
        Write-Warning "Service introuvable : $nomService"
        $codeSortie = 3
        Write-Journal -Fichier $cheminJournal -Message "Service introuvable : $nomService"
        [PSCustomObject]@{
            Horodatage = $horodatage
            Machine    = $machine
            Service    = $nomService
            NomAffiche = 'INTROUVABLE'
            Statut     = 'INTROUVABLE'
            Demarrage  = 'INTROUVABLE'
        }
    }
}

$infosServices | Format-Table -AutoSize
$servicesEnDefaut = Get-Service |
    Where-Object { $_.StartType -eq 'Automatic' -and $_.Status -ne 'Running' } |
    ForEach-Object {
        [PSCustomObject]@{
            Horodatage = $horodatage
            Machine    = $machine
            Service    = $_.Name
            NomAffiche = $_.DisplayName
            Statut     = $_.Status
            Demarrage  = $_.StartType
        }
    }

$servicesEnDefaut | Format-Table -AutoSize
$infosComptes = @(
    Get-LocalUser | ForEach-Object {
        [PSCustomObject]@{
            Horodatage        = $horodatage
            Machine           = $machine
            Type              = 'UtilisateurLocal'
            Nom               = $_.Name
            Actif             = $_.Enabled
            DerniereConnexion = $_.LastLogon
            Details           = $_.Description
        }
    }
)

$infosComptes += Get-LocalGroup | ForEach-Object {
    [PSCustomObject]@{
        Horodatage        = $horodatage
        Machine           = $machine
        Type              = 'GroupeLocal'
        Nom               = $_.Name
        Actif             = ''
        DerniereConnexion = ''
        Details           = $_.Description
    }
}

$infosComptes | Format-Table -AutoSize
$rapports = @{
    'machine'  = $infosMachine
    'volumes'  = $infosVolumes
    'services' = $infosServices
    'comptes'  = $infosComptes
}

foreach ($nom in $rapports.Keys) {
    $fichier = Join-Path -Path $DossierSortie -ChildPath "inventaire-$nom-$machine-$horodatage.csv"
    $rapports[$nom] | Export-Csv -Path $fichier -NoTypeInformation -Encoding UTF8 -Delimiter ';'
    Write-Output "Rapport écrit : $fichier"
    Write-Journal -Fichier $cheminJournal -Message "Rapport écrit : $fichier"
}

Write-Journal -Fichier $cheminJournal -Message "=== Fin de l'inventaire, code de retour $codeSortie ==="
exit $codeSortie
