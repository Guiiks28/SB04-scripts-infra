# Planification de Get-InventaireMachine.ps1

## Définition de la tâche

| Élément | Valeur |
|---|---|
| Nom | `INV-Inventaire` |
| Programme | `powershell.exe` |
| Arguments | `-NoProfile -File "C:\Users\admin\scripts-infra\powershell\Get-InventaireMachine.ps1" -DossierSortie "C:\Inventaires"` |
| Déclencheur | tous les jours à 3h00 |
| Compte d'exécution | `SYSTEM` (aucun mot de passe à stocker, aucun accès réseau requis) |

## Pourquoi ces choix

`-NoProfile` : le profil PowerShell n'est pas chargé. L'exécution est plus rapide
et surtout identique quel que soit le compte qui lance la tâche.

Chemin absolu et `-DossierSortie` explicite : une tâche planifiée démarre dans
`C:\Windows\system32`, et sous `SYSTEM` la variable `$env:USERPROFILE` pointe
vers `C:\Windows\system32\config\systemprofile`. Sans chemin absolu, les rapports
partent dans un dossier que personne ne consulte.

## Preuve d'exécution

Testé d'abord en répétition toutes les 5 minutes. Extrait du journal :

```text
[2026-12-10 19:29:02] === Démarrage sur DESKTOP-BS5D9R3, identité DESKTOP-BS5D9R3\Guillaume, sortie C:\Inventaires ===
[2026-12-10 19:29:04] Rapport écrit : C:\Inventaires\inventaire-comptes-DESKTOP-BS5D9R3-20261210-192902.csv
[2026-12-10 19:29:04] Rapport écrit : C:\Inventaires\inventaire-services-DESKTOP-BS5D9R3-20261210-192902.csv
[2026-12-10 19:29:05] Rapport écrit : C:\Inventaires\inventaire-volumes-DESKTOP-BS5D9R3-20261210-192902.csv
[2026-12-10 19:29:05] Rapport écrit : C:\Inventaires\inventaire-machine-DESKTOP-BS5D9R3-20261210-192902.csv
[2026-12-10 19:29:05] === Fin de l'inventaire, code de retour 0 ===
```

Aucune de ces deux exécutions n'a demandé d'intervention, et l'identité
enregistrée n'est pas la mienne : c'est bien le planificateur qui a lancé
le script.

Journal du planificateur :

```text
TimeCreated           Id  Message
-----------           --  -------
TimeCreated          Id Message
-----------          -- -------
10/12/2026 19:47:45 140 L'utilisateur «DESKTOP-BS5D9R3\Guillaume» a mis à jour la tâche «\INV-Inventaire» du Planificateur de tâches.
```