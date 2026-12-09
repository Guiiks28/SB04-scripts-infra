# scripts-infra

Mes scripts d'administration système, écrits pendant la saison Scripting.
Un dossier par langage, un script par tâche.

## Contenu

| Script | Rôle |
|---|---|
| `bash/purge-logs.sh` | Liste les fichiers de log de plus de N jours |
| `powershell/info-systeme.ps1` | Affiche les informations de base du poste |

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

## Avertissement

La suppression est commentée dans `purge-logs.sh`. Relisez le script avant de la réactiver.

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
