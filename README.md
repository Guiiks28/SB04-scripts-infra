# Scripts d'administration système

Dépôt de scripts et de travaux pratiques réalisés pendant la formation **Administrateur d'Infrastructures Sécurisées (AIS)**.

L'objectif est de documenter des tâches courantes d'administration Linux et Windows : automatisation, collecte d'informations, gestion de fichiers, journalisation et administration Active Directory.

> Les scripts sont des supports d'apprentissage et de laboratoire. Ils doivent être relus, testés dans un environnement isolé et adaptés avant toute utilisation en production.

## Sommaire

- [Bash – Gestion des fichiers de logs](#bash--gestion-des-fichiers-de-logs)
- [PowerShell – Administration Windows](#powershell--administration-windows)
- [PowerShell – Active Directory](#powershell--active-directory)
- [Documentation](#documentation)
- [Environnements et prérequis](#environnements-et-prérequis)
- [Précautions](#précautions)

## Bash – Gestion des fichiers de logs

| Script | Fonction | Documentation |
|---|---|---|
| [purge-logs.sh](bash/purge-logs.sh) | Recherche les fichiers *.log* dépassant un âge défini ; suppression uniquement avec `--delete`. | [Planification avec cron](docs/cron.md) |
| [generer-faux-logs.sh](bash/generer-faux-logs.sh) | Génère un jeu de fichiers de test avec des dates de modification différentes. | — |

### Exemple d'utilisation

```bash
# Générer des fichiers de test
./bash/generer-faux-logs.sh

# Exécuter la purge sur le dossier de test
./bash/purge-logs.sh /tmp/faux-logs 30  # simulation
```

**Sécurité :** `purge-logs.sh` fonctionne en simulation par défaut. L'option `--delete` est nécessaire pour déclencher une suppression réelle. Vérifier systématiquement la liste des fichiers et le chemin ciblé avant de l'utiliser.

## PowerShell – Administration Windows

| Script | Fonction | Documentation |
|---|---|---|
| [info-systeme.ps1](powershell/info-systeme.ps1) | Affiche le nom du poste, le système d'exploitation, sa version et la mémoire physique installée. | — |
| [Get-InventaireMachine.ps1](powershell/Get-InventaireMachine.ps1) | Collecte des informations système, volumes, services et comptes locaux, puis export CSV horodaté avec journalisation. | [Planification d'une tâche](docs/planification.md) |
| [Test-ContexteTache.ps1](powershell/Test-ContexteTache.ps1) | Affiche l'identité et le contexte d'exécution d'une tâche planifiée. | — |

### Exemples d'utilisation

```powershell
# Afficher les informations de base du poste
.\powershell\info-systeme.ps1

# Générer un inventaire complet
.\powershell\Get-InventaireMachine.ps1 -DossierSortie 'C:\Inventaires'
```

Les scripts PowerShell nécessitent Windows avec PowerShell 5.1 ou supérieur. Certaines commandes et informations collectées dépendent de la version de Windows et des droits du compte d'exécution.

## PowerShell – Active Directory

[**Consulter l'atelier PowerShell – Administration Active Directory**](powershell/active-directory/README.md)

Atelier réalisé en laboratoire autour de :
- la découverte du domaine et la création de groupes ;
- l'automatisation de comptes utilisateurs depuis un fichier CSV ;
- la création de dossiers personnels et la gestion des permissions NTFS ;
- la préparation de partages et de lecteurs réseau ;
- les scripts d'ouverture de session ;
- l'audit et la remédiation contrôlée de comptes.

Les captures et les explications sont disponibles dans le [dossier de l'atelier](powershell/active-directory/).

## Documentation

- [Planification de la purge Bash avec cron](docs/cron.md)
- [Planification de l'inventaire PowerShell](docs/planification.md)
- [Gabarit de conception de prompts pour les scripts](docs/gabarit-prompt.md)

## Environnements et prérequis

| Domaine | Environnement / prérequis |
|---|---|
| Bash | Debian 12 ; Bash et utilitaires GNU usuels (`find`, `touch`, `date`) |
| PowerShell | Windows avec PowerShell 5.1 ou supérieur |
| Active Directory | Domaine de laboratoire Windows et module PowerShell `ActiveDirectory` |
| Planification | cron sous Linux ; Planificateur de tâches sous Windows |

## Précautions

- Vérifier les chemins et les paramètres avant d'exécuter un script qui modifie ou supprime des données.
- Tester les opérations destructrices uniquement sur des données jetables.
- Ne jamais versionner de mots de passe, clés privées, jetons ou fichiers contenant des données sensibles.
- Adapter les permissions, les comptes et les chemins à l'environnement cible.
- Les exemples et captures correspondent à des environnements de laboratoire ; ils ne constituent pas une procédure de déploiement prête pour la production.

---
*Travaux pratiques et scripts d'administration – formation AIS.*
