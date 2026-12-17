# Scripts d'administration système

Dépôt de scripts et de travaux pratiques réalisés pendant la formation **Administrateur d'Infrastructures Sécurisées (AIS)**.

L'objectif est de documenter des tâches d'administration Linux et Windows : automatisation, collecte d'informations, gestion de fichiers, journalisation, administration Active Directory et déploiement d'infrastructures.

> Les scripts et configurations sont des supports d'apprentissage et de laboratoire. Ils doivent être relus, testés dans un environnement isolé et adaptés avant toute utilisation en production.

## Sommaire

- [Bash – Gestion des fichiers de logs](#bash--gestion-des-fichiers-de-logs)
- [PowerShell – Administration Windows](#powershell--administration-windows)
- [PowerShell – Active Directory](#powershell--active-directory)
- [Infrastructure as Code – Terraform et Ansible](#infrastructure-as-code--terraform-et-ansible)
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
./bash/generer-faux-logs.sh
./bash/purge-logs.sh /tmp/faux-logs 30
```

**Sécurité :** `purge-logs.sh` fonctionne en simulation par défaut. L'option `--delete` est nécessaire pour déclencher une suppression réelle.

## PowerShell – Administration Windows

| Script | Fonction | Documentation |
|---|---|---|
| [info-systeme.ps1](powershell/info-systeme.ps1) | Affiche le nom du poste, le système d'exploitation, sa version et la mémoire physique installée. | — |
| [Get-InventaireMachine.ps1](powershell/Get-InventaireMachine.ps1) | Collecte des informations système, volumes, services et comptes locaux, puis export CSV horodaté avec journalisation. | [Planification d'une tâche](docs/planification.md) |
| [Test-ContexteTache.ps1](powershell/Test-ContexteTache.ps1) | Affiche l'identité et le contexte d'exécution d'une tâche planifiée. | — |

Les scripts PowerShell nécessitent Windows avec PowerShell 5.1 ou supérieur. Certaines commandes et informations collectées dépendent de la version de Windows et des droits du compte d'exécution.

## PowerShell – Active Directory

[**Consulter l'atelier PowerShell – Administration Active Directory**](powershell/active-directory/README.md)

Atelier réalisé en laboratoire autour de la découverte du domaine, de l'automatisation des comptes, des groupes, des permissions NTFS, des partages réseau, des lecteurs et de l'audit/remédiation de comptes.

## Infrastructure as Code – Terraform et Ansible

[**Consulter l'atelier Infrastructure as Code – Terraform, Ansible et Nginx**](iac/README.md)

Provisionnement de conteneurs LXC sur Proxmox avec Terraform, configuration des serveurs avec Ansible et déploiement d'un répartiteur Nginx dont les serveurs backend sont générés dynamiquement avec Jinja2.

**Architecture du laboratoire :** un proxy Nginx (`10.0.0.20`) distribue les requêtes vers deux serveurs Web (`10.0.0.21` et `10.0.0.22`). Les pages de démonstration affichent le nom du serveur ayant répondu, ce qui permet de vérifier le fonctionnement de la répartition.

## Documentation

- [Atelier Infrastructure as Code – Terraform et Ansible](iac/README.md)
- [Atelier PowerShell – Active Directory](powershell/active-directory/README.md)
- [Planification de la purge Bash avec cron](docs/cron.md)
- [Planification de l'inventaire PowerShell](docs/planification.md)
- [Gabarit de conception de prompts pour les scripts](docs/gabarit-prompt.md)

## Environnements et prérequis

| Domaine | Environnement / prérequis |
|---|---|
| Bash | Debian 12 ; Bash et utilitaires GNU usuels |
| PowerShell | Windows avec PowerShell 5.1 ou supérieur |
| Active Directory | Domaine de laboratoire Windows et module PowerShell `ActiveDirectory` |
| Infrastructure as Code | Proxmox VE, Terraform, Ansible, SSH et Nginx |
| Planification | cron sous Linux ; Planificateur de tâches sous Windows |

## Précautions

- Vérifier les chemins et les paramètres avant d'exécuter un script qui modifie ou supprime des données.
- Tester les opérations destructrices uniquement sur des données de laboratoire.
- Ne jamais versionner de mots de passe, clés privées, jetons API, états Terraform ou fichiers contenant des données sensibles.
- Le fichier `terraform.tfvars.exemple` est un exemple pédagogique ; créer un fichier local adapté à son environnement et ne jamais y publier de secrets.
- Adapter les permissions, les comptes et les chemins à l'environnement cible.
- Les exemples et captures correspondent à des environnements de laboratoire ; ils ne constituent pas une procédure de déploiement prête pour la production.

---
*Travaux pratiques et scripts d'administration – formation AIS.*
