#!/usr/bin/env bash
# ------------------------------------------------------------
# purge-logs.sh
# Objet    : repère les fichiers .log plus anciens qu'un seuil
#            et peut les supprimer sur demande explicite.
# Usage    : ./purge-logs.sh [--delete] <dossier> [jours]
# Défaut   : simulation (aucun fichier n'est supprimé).
# Prérequis: Bash, find, realpath, mktemp
# ------------------------------------------------------------

set -o nounset

FICHIER_LOG="/tmp/purge-logs.log"
MODE_SUPPRESSION=false
POSITIONNELS=()

log() {
    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$1" >> "$FICHIER_LOG"
}

usage() {
    cat <<EOF
Usage : $0 [--delete] <dossier> [jours]

Options :
  --delete   Active réellement la suppression (sans cette option : simulation).
  -h, --help Affiche cette aide.

Exemples :
  $0 /tmp/faux-logs 30
  $0 --delete /tmp/faux-logs 30
EOF
}

while (($#)); do
    case "$1" in
        --delete) MODE_SUPPRESSION=true ;;
        -h|--help) usage; exit 0 ;;
        --*) echo "Erreur : option inconnue '$1'." >&2; usage >&2; exit 1 ;;
        *) POSITIONNELS+=("$1") ;;
    esac
    shift
done

if (("${#POSITIONNELS[@]}" < 1 || "${#POSITIONNELS[@]}" > 2)); then
    usage >&2
    exit 1
fi

DOSSIER="${POSITIONNELS[0]}"
JOURS="${POSITIONNELS[1]:-30}"

if [[ ! "$JOURS" =~ ^[0-9]+$ ]]; then
    echo "Erreur : '$JOURS' doit être un entier positif ou nul." >&2
    exit 1
fi

if [[ ! -d "$DOSSIER" ]]; then
    echo "Erreur : le dossier '$DOSSIER' est introuvable." >&2
    exit 2
fi

if ! DOSSIER_REEL="$(realpath -e -- "$DOSSIER")"; then
    echo "Erreur : impossible de résoudre le chemin '$DOSSIER'." >&2
    exit 2
fi

case "$DOSSIER_REEL" in
    /|/var|/var/log|/home|/root)
        echo "Erreur : le chemin '$DOSSIER_REEL' est protégé." >&2
        echo "Choisissez un sous-dossier dédié, par exemple /tmp/faux-logs." >&2
        exit 1
        ;;
esac

log "=== Démarrage : dossier=$DOSSIER_REEL, seuil=$JOURS jours, suppression=$MODE_SUPPRESSION ==="
echo "Dossier : $DOSSIER_REEL"
echo "Seuil   : fichiers .log de plus de $JOURS jours"

if [[ "$MODE_SUPPRESSION" == true && ! -w "$DOSSIER_REEL" ]]; then
    echo "Erreur : pas de droit d'écriture sur '$DOSSIER_REEL'." >&2
    log "ERREUR : droits insuffisants sur $DOSSIER_REEL"
    exit 3
fi

# Stocke la liste des candidats dans un fichier temporaire afin de
# récupérer aussi le code de retour de find (contrairement à process substitution).
if ! FICHIER_CANDIDATS="$(mktemp)"; then
    echo "Erreur : impossible de créer le fichier temporaire de travail." >&2
    log "ERREUR : création du fichier temporaire impossible"
    exit 3
fi
trap 'rm -f -- "$FICHIER_CANDIDATS"' EXIT

if ! find "$DOSSIER_REEL" -type f -name '*.log' -mtime +"$JOURS" -print0 > "$FICHIER_CANDIDATS"; then
    echo "Erreur : l'analyse du dossier a échoué ; aucune suppression effectuée." >&2
    log "ERREUR : échec de find pendant l'inventaire de $DOSSIER_REEL"
    exit 4
fi

FICHIERS=()
while IFS= read -r -d '' fichier; do
    FICHIERS+=("$fichier")
done < "$FICHIER_CANDIDATS"

NB="${#FICHIERS[@]}"

if ((NB == 0)); then
    echo "Aucun fichier correspondant. Rien à faire."
    log "Aucun fichier correspondant"
    log "=== Fin ==="
    exit 0
fi

echo "$NB fichier(s) correspondant(s) :"
printf '  %s\n' "${FICHIERS[@]}"

if [[ "$MODE_SUPPRESSION" == false ]]; then
    echo
    echo "SIMULATION : aucun fichier n'a été supprimé."
    echo "Pour confirmer la suppression, relancez avec --delete."
    log "Simulation : $NB fichier(s) détecté(s), aucune suppression"
    log "=== Fin ==="
    exit 0
fi

echo
echo "Suppression demandée avec --delete."
NB_SUPPRIMES=0
ERREUR_SUPPRESSION=false

# Supprime uniquement les chemins recensés, après un dernier contrôle
# de leur existence, de leur type et de leur ancienneté.
for fichier in "${FICHIERS[@]}"; do
    if [[ ! -f "$fichier" || -L "$fichier" ]]; then
        echo "Ignoré (fichier absent ou modifié) : $fichier"
        continue
    fi

    if ! find "$fichier" -maxdepth 0 -type f -name '*.log' -mtime +"$JOURS" -delete; then
        echo "Erreur pendant la suppression : $fichier" >&2
        ERREUR_SUPPRESSION=true
        continue
    fi

    if [[ ! -e "$fichier" ]]; then
        ((NB_SUPPRIMES += 1))
    fi
done

echo "$NB_SUPPRIMES fichier(s) supprimé(s) sur $NB candidat(s)."
log "$NB_SUPPRIMES fichier(s) supprimé(s) sur $NB candidat(s) dans $DOSSIER_REEL"

if [[ "$ERREUR_SUPPRESSION" == true ]]; then
    log "ERREUR : au moins une suppression a échoué"
    log "=== Fin avec erreurs ==="
    exit 5
fi

log "=== Fin ==="
exit 0
