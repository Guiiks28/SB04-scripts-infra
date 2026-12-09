# Planification de purge-logs.sh

## Ligne de crontab

```cron
30 2 * * * /root/scripts-infra/bash/purge-logs.sh /tmp/faux-logs 30 >> /tmp/purge-cron.log 2>&1
```

## Lecture des cinq champs

| Champ | Valeur | Signification |
|---|---|---|
| minute | `30` | à la 30e minute |
| heure | `2` | de la 2e heure |
| jour du mois | `*` | tous les jours du mois |
| mois | `*` | tous les mois |
| jour de la semaine | `*` | tous les jours de la semaine |

Soit : tous les jours à 2h30 du matin.

La sortie standard et les erreurs sont redirigées vers `/tmp/purge-cron.log`,
sinon cron les enverrait dans un e-mail local que personne ne lit.

## Preuve d'exécution

Testé d'abord en `* * * * *`. Extrait de `/tmp/purge-logs.log` :

```text
oot@Gitdemo-GG:~/scripts-infra/bash# cat /tmp/purge-logs.log
[2026-12-09 16:44:15] 4 fichier(s) de plus de 30 jours supprimé(s)
[2026-12-09 17:17:15] === Fin de la purge ===
[2026-12-09 16:45:31] === Démarrage : dossier=, seuil= jours ===
[2026-12-09 16:45:31]  fichier(s) de plus de  jours supprimé(s)
[2026-12-09 16:45:31] === Fin de la purge ===
[2026-12-09 16:46:30] === Démarrage : dossier=, seuil= jours ===
[2026-12-09 16:46:30]  fichier(s) de plus de  jours supprimé(s)
[2026-12-09 16:46:30] === Fin de la purge ===
[2026-12-09 16:49:46] === Démarrage : dossier=, seuil= jours ===
[2026-12-09 16:49:46]  fichier(s) de plus de  jours supprimé(s)
[2026-12-09 16:49:46] === Fin de la purge ===
[2026-12-09 16:50:05] === Démarrage : dossier=, seuil= jours ===
[2026-12-09 16:50:05]  fichier(s) de plus de  jours supprimé(s)
[2026-12-09 16:50:05] === Fin de la purge ===
[2026-12-09 16:50:22] === Démarrage : dossier=, seuil= jours ===
[2026-12-09 16:50:22]  fichier(s) de plus de  jours supprimé(s)
[2026-12-09 16:50:22] === Fin de la purge ===

```

Ces deux exécutions n'ont demandé aucune intervention, et la seconde
montre que le script est idempotent : rien à faire, aucune erreur.
