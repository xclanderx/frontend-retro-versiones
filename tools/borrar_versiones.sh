#!/bin/sh
# Deja en un repositorio de GitHub solo las últimas versiones publicadas (las etiquetas y el código no se tocan).
# Uso: sh borrar_versiones.sh <dueño/repositorio> [cuántas, 3 si no se dice]
set -eu
repo="$1"
keep="${2:-3}"
case "$keep" in ''|*[!0-9]*|0) echo "Número de versiones no válido: $keep" >&2; exit 1;; esac
# Por número de versión: en el repositorio público todas llevan la misma fecha.
page=1
all=""
while :; do
    part="$(gh api "repos/$repo/releases?per_page=100&page=$page" --jq '.[] | select(.draft | not) | "\(.tag_name) \(.id)"')"
    [ -n "$part" ] || break
    all="$all$part
"
    page=$((page + 1))
done
printf '%s' "$all" | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+ ' | sort -V -r | tail -n "+$((keep + 1))" | while read -r tag id; do
    if [ "${PROBAR:-}" ]; then echo "Se borraría $tag ($id)"; continue; fi
    gh api -X DELETE "repos/$repo/releases/$id" && echo "Borrada $tag"
done
