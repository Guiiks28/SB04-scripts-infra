# Gabarit à utiliser pour mes prompt de script d'administration 

## Contexte

## Tâche

## Format de sortie

## Contraintes non négociables

- idempotent : relançable trois fois de suite sans effet supplémentaire
- aucune valeur en dur : chemins et seuils en paramètres avec valeurs par défaut
- aucun identifiant ni mot de passe dans le code
- toute erreur est journalisée et n'interrompt pas le traitement des autres éléments
- codes de sortie distincts et documentés

## Données d'exemple (anonymisées)

## Ce que j'attends de toi


## Prompt de continuation

### Relire
Quels cas particuliers ce script ne gère-t-il pas ? Liste seulement, ne corrige pas.

### Comprendre
Explique-moi ce script ligne par ligne, en français, sans le modifier.

### Tester
Propose trois façons de tester ce script sur une VM jetable,
dont une qui provoque volontairement une erreur.

### Vérifier l'idempotence
Qu'est-ce qui casse ou se duplique si ce script est lancé deux fois de suite ?
