# Atelier PowerShell – Administration Active Directory

> Atelier pratique réalisé dans le cadre de la formation Administrateur d'Infrastructures Sécurisées (AIS).  
> Environnement de laboratoire : domaine Active Directory **Techsecure.local**.

## Objectifs

Cet atelier met en pratique l'administration d'un domaine Active Directory depuis PowerShell. Il couvre la découverte de l'environnement, la structuration des groupes, l'automatisation de la création des comptes, la gestion des dossiers et des permissions, la préparation des partages et lecteurs réseau, puis un contrôle de sécurité des comptes.

## Compétences mises en œuvre

- Interroger un domaine et récupérer des informations Active Directory.
- Créer et contrôler des groupes de sécurité.
- Automatiser la création des utilisateurs à partir d'un fichier CSV.
- Rendre le traitement réexécutable et contrôler les comptes déjà présents.
- Créer des dossiers personnels et appliquer des permissions NTFS.
- Préparer des partages de services et leurs autorisations.
- Exploiter un script d'ouverture de session avec journalisation.
- Vérifier le montage des lecteurs réseau depuis un poste client Windows.
- Réaliser un audit de comptes et appliquer une remédiation contrôlée.

## Déroulement de l'atelier

### 1. Reconnaissance et structuration de l'annuaire

La première phase consiste à interroger le domaine afin d'identifier ses informations principales, puis à créer les groupes correspondant aux différents services.

![Reconnaissance du domaine](screenshots/01-reconnaissance-active-directory.png)

![Création des groupes de services](screenshots/02-groupes-services-active-directory.png)

### 2. Automatisation des comptes utilisateurs

Les comptes sont créés à partir d'un fichier CSV au moyen d'un script PowerShell. La capture montre également une nouvelle exécution : les comptes déjà existants sont détectés au lieu d'être recréés. Ce contrôle rend le traitement plus sûr lors d'une relance.

![Création et contrôle des comptes](screenshots/03-creation-comptes-powershell.png)

### 3. Dossiers personnels et permissions NTFS

Les dossiers personnels sont créés puis les autorisations sont appliquées. Une seconde capture permet de contrôler les ACL obtenues avec `icacls`.

![Création des dossiers et attribution des droits](screenshots/04-dossiers-personnels-permissions.png)

![Vérification des permissions NTFS](screenshots/04-dossiers-personnels-permissions-verif.png)

### 4. Partages de services

Mise en place des répertoires partagés et configuration des autorisations associées aux groupes de services. L'objectif est de distinguer les accès selon les besoins des utilisateurs.

![Partages de services et permissions](screenshots/05-partages-services-permissions.png)

### 5. Script d'ouverture de session et lecteurs réseau

Un script d'ouverture de session automatise les opérations prévues pour l'utilisateur et intègre une journalisation. Le résultat est ensuite vérifié depuis le poste client Windows : les lecteurs réseau attendus sont visibles dans l'explorateur.

![Script d'ouverture de session](screenshots/06-script-ouverture-session.png)

![Vérification des lecteurs réseau sur le poste client](screenshots/07-lecteurs-reseau-poste-client.png)

### 6. Audit et remédiation des comptes

Des comptes de test sont créés pour vérifier les contrôles d'audit. L'audit identifie les comptes répondant aux critères définis. Une correction est ensuite appliquée et un nouvel audit permet de contrôler le résultat.

La démarche privilégie une vérification avant modification : le mode `WhatIf` permet de simuler l'action sans appliquer immédiatement le changement.

![Création des comptes de test pour l'audit](screenshots/08-comptes-test-audit-ad.png)

![Script d'audit Active Directory](screenshots/10-audit-script.png)

![Audit initial, remédiation et contrôle après correction](screenshots/09-audit-remediation-active-directory-corrige.png)

## Arborescence

```text
active-directory/
├── README.md
└── screenshots/
    ├── 01-reconnaissance-active-directory.png
    ├── 02-groupes-services-active-directory.png
    ├── 03-creation-comptes-powershell.png
    ├── 04-dossiers-personnels-permissions.png
    ├── 04-dossiers-personnels-permissions-verif.png
    ├── 05-partages-services-permissions.png
    ├── 06-script-ouverture-session.png
    ├── 07-lecteurs-reseau-poste-client.png
    ├── 08-comptes-test-audit-ad.png
    ├── 09-audit-remediation-active-directory-corrige.png
    └── 10-audit-script.png
```

## Périmètre et précautions

- Atelier réalisé en environnement de test ; les noms de domaine, comptes et chemins sont propres au laboratoire.
- Les permissions NTFS et les droits de partage doivent être évalués ensemble : une autorisation trop large à l'un des deux niveaux peut exposer des données.
- Les opérations de remédiation doivent être précédées d'un contrôle et d'une simulation lorsque c'est possible.
- Les captures documentent les manipulations et leurs résultats. Les fichiers sources des scripts ne sont pas inclus dans l'archive de captures utilisée pour cette documentation.

---
*Documentation de travaux pratiques – formation AIS.*
