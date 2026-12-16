# Planification de purge-logs.sh

## Ligne de crontab

Exemple en **mode simulation** :

```cron
30 2 * * * /chemin/vers/scripts-infra/bash/purge-logs.sh /tmp/faux-logs 30 >> /tmp/purge-cron.log 2>&1
```

Cette commande s'exécute tous les jours à 2h30. Sans l'option `--delete`, le script liste les fichiers correspondant au critère, mais ne les supprime pas.

## Lecture des cinq champs

| Champ | Valeur | Signification |
|---|---|---|
| minute | `30` | à la 30e minute |
| heure | `2` | de la 2e heure |
| jour du mois | `*` | tous les jours du mois |
| mois | `*` | tous les mois |
| jour de la semaine | `*` | tous les jours de la semaine |

La sortie standard et les erreurs sont redirigées vers `/tmp/purge-cron.log` afin de conserver une trace des exécutions.

## Simulation et suppression réelle

Le script fonctionne désormais en simulation par défaut. Il affiche les fichiers `.log` plus anciens que le seuil indiqué et consigne qu'aucune suppression n'a été effectuée.

Pour activer une suppression réelle, l'option `--delete` doit être ajoutée explicitement :

```bash
/chemin/vers/scripts-infra/bash/purge-logs.sh --delete /tmp/faux-logs 30
```

Avant toute planification avec `--delete`, vérifier manuellement le chemin ciblé et la liste des fichiers concernés. Utiliser un dossier de test dédié, contenant uniquement des fichiers fictifs.

## À propos des anciennes traces

Les anciennes sorties de journal qui mentionnaient des suppressions ou des paramètres vides correspondent à une version antérieure du script. Elles ne constituent pas une preuve du comportement de la version actuelle et ont été écartées de cette documentation.

Pour valider le TP, effectuer plusieurs exécutions en mode simulation, puis vérifier que les mêmes fichiers sont détectés tant qu'ils restent présents. Cela démontre le caractère non destructif de la simulation ; cela ne doit pas être présenté comme une preuve de suppression idempotente.
