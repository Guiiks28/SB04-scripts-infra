#!/bin/bash
# ------------------------------------------------------------
# generer-faux-logs.sh
# Objet    : Ajout de fichier log de test dans /tmp/faux-logs  
# Auteur   : prenom.nom@exemple.fr
# Usage    : ./generer-faux-logs.sh 
# Prérequis: droit d'écriture sur le dossier cible, testé sur Debian 12
# 
# ------------------------------------------------------------
mkdir -p /tmp/faux-logs
cd /tmp/faux-logs || exit 1

touch -d "60 days ago" tres-vieux.log
touch -d "40 days ago" vieux1.log
touch -d "40 days ago" vieux2.log
touch -d "40 days ago" "rapport de mars.log"
touch -d "10 days ago" moyen.log
touch -d "2 days ago"  recent.log
touch -d "40 days ago" archive-fevrier.gz

ls -l --time-style=long-iso

