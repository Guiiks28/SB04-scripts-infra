# ------------------------------------------------------------
# info-systeme.ps1
# Objet    : affiche les informations de base du poste
# Usage    : .\info-systeme.ps1
# Prérequis: Windows avec PowerShell 5.1 ou supérieur
# ------------------------------------------------------------

Get-ComputerInfo -Property CsName, OsName, OsVersion, CsTotalPhysicalMemory
