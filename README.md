# scripts-infra

Mes scripts d'administration système, écrits pendant la saison Scripting.
Un dossier par langage, un script par tâche.

## Contenu

| Script / atelier | Rôle |
|---|---|
| `bash/purge-logs.sh` | Purge contrôlée de fichiers de logs anciens |
| `powershell/info-systeme.ps1` | Affiche les informations de base du poste |
| [Atelier PowerShell – Active Directory](powershell/active-directory/README.md) | Automatisation de comptes, groupes, dossiers, partages, lecteurs réseau et audit AD |

## Utilisation

```bash
./bash/purge-logs.sh /var/log 30
```

```powershell
.\powershell\info-systeme.ps1
```

## Prérequis

- Bash, testé sur Debian 12
- PowerShell 5.1 ou supérieur pour les scripts `.ps1`
- Droits de lecture sur les dossiers analysés
- Pour l'atelier Active Directory : environnement Windows avec le module PowerShell ActiveDirectory et des droits d'administration adaptés

## Avertissement

La suppression est commentée dans `purge-logs.sh`. Relisez le script avant de la réactiver.

Les ateliers Active Directory sont réalisés en environnement de laboratoire. Les commandes de création, de modification des comptes et des permissions doivent être adaptées et testées avant toute utilisation sur un environnement réel.

## bash/purge-logs.sh

Supprime les fichiers `*.log` de plus de N jours dans un dossier donné.
Idempotent : relançable autant de fois que nécessaire, sans effet de bord.

### Usage

```bash
./bash/purge-logs.sh <dossier> [jours]
./bash/purge-logs.sh /tmp/faux-logs 30
```

| Paramètre | Obligatoire | Défaut | Description |
|---|---|---|---|
| `<dossier>` | oui | - | dossier à purger |
| `[jours]` | non | `30` | âge minimum des fichiers supprimés |

| Code retour | Signification |
|---|---|
| 0 | purge effectuée (ou rien à faire) |
| 1 | usage incorrect |
| 2 | dossier introuvable |
| 3 | droits insuffisants |

Journalise dans `/tmp/purge-logs.log`. Planification : voir `docs/cron.md`.

⚠️ À tester exclusivement sur un dossier jetable, jamais sur `/var/log`.
