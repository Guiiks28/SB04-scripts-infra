# Planification de Get-InventaireMachine.ps1

## Définition de la tâche

Exemple de configuration utilisée pendant le TP :

| Élément | Valeur |
|---|---|
| Nom | `INV-Inventaire` |
| Programme | `powershell.exe` |
| Arguments | `-NoProfile -File "C:\Scripts\Get-InventaireMachine.ps1" -DossierSortie "C:\Inventaires"` |
| Déclencheur | Tous les jours à 3h00 |
| Compte d'exécution observé | Compte utilisateur du laboratoire |

**Important :** le journal d'exécution conservé pendant le TP indique une identité utilisateur et non `SYSTEM`. La configuration doit donc être décrite à partir du compte réellement sélectionné dans les propriétés de la tâche. Ne choisissez pas `SYSTEM` dans la documentation si ce n'est pas le compte configuré.

## Pourquoi ces choix

`-NoProfile` : le profil PowerShell n'est pas chargé. L'exécution dépend donc moins des personnalisations propres à une session utilisateur.

Chemin absolu et `-DossierSortie` explicite : une tâche planifiée peut démarrer dans un répertoire différent de celui de l'utilisateur. Définir un chemin de sortie évite de dépendre du répertoire courant ou du profil du compte d'exécution.

Le compte choisi doit disposer des droits nécessaires pour lire les informations inventoriées et écrire dans le dossier de sortie. Pour un déploiement réel, appliquer le principe du moindre privilège et tester les permissions avec ce compte.

## Preuve d'exécution

Le journal du script confirme que l'inventaire s'est terminé avec le code de retour `0` et que les quatre rapports ont été générés.

Extrait anonymisé :

```text
[date] === Démarrage sur POSTE-LAB, identité DOMAINE-LAB\CompteTP, sortie C:\Inventaires ===
[date] Rapport écrit : C:\Inventaires\inventaire-comptes-POSTE-LAB-[horodatage].csv
[date] Rapport écrit : C:\Inventaires\inventaire-services-POSTE-LAB-[horodatage].csv
[date] Rapport écrit : C:\Inventaires\inventaire-volumes-POSTE-LAB-[horodatage].csv
[date] Rapport écrit : C:\Inventaires\inventaire-machine-POSTE-LAB-[horodatage].csv
[date] === Fin de l'inventaire, code de retour 0 ===
```

Le journal du Planificateur de tâches montre également une mise à jour de la tâche par le compte utilisateur du laboratoire. Ces éléments démontrent l'exécution et la génération des rapports, mais ne suffisent pas à prouver que la tâche fonctionne sous `SYSTEM`.
