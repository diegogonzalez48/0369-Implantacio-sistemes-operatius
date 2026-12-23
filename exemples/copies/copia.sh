#!/usr/bin/env bash
# Còpia setmanal completa i diària incremental, amb resums i retenció.
# Ús: sudo ./copia.sh        (origen i destí es poden canviar amb ORIGEN i DESTI)
set -euo pipefail

ORIGEN=${ORIGEN:-/srv/dades}
DESTI=${DESTI:-/copies}
SETMANES=${SETMANES:-4}

# Si el disc de còpies no està muntat, no s'ha d'omplir el disc del sistema.
if [[ ${EXIGEIX_MUNTATGE:-si} == si ]] && ! mountpoint -q "$DESTI"; then
    echo "ERROR: $DESTI no està muntat." >&2
    exit 1
fi
exec 9> "$DESTI/.bloqueig"
flock -n 9 || { echo "ERROR: ja hi ha una còpia en marxa." >&2; exit 1; }
umask 077

joc="$DESTI/$(date +%G-S%V)"                  # un joc per setmana: 2026-S52
mkdir -p "$joc"
if [[ ! -e $joc/estat.snar ]]; then tipus=completa; else tipus=incremental; fi
fitxer="$joc/$(date +%Y%m%d-%H%M%S)-$tipus.tar.gz"

# tar torna 1 si un fitxer ha canviat mentre es llegia: és un avís, no un error.
tar --create --gzip --file="$fitxer.parcial" --listed-incremental="$joc/estat.snar" \
    --acls --xattrs --directory="$ORIGEN" . || [[ $? -eq 1 ]]
gzip --test "$fitxer.parcial"
mv "$fitxer.parcial" "$fitxer"
(cd "$joc" && sha256sum "$(basename "$fitxer")" >> SHA256SUMS)

# Retenció: es conserven els últims jocs sencers.
find "$DESTI" -mindepth 1 -maxdepth 1 -type d -name '????-S??' | sort | head -n -"$SETMANES" |
    while read -r vell; do rm -rf -- "${vell:?}"; echo "Esborrat: $(basename "$vell")"; done

echo "Còpia $tipus: $(basename "$joc")/$(basename "$fitxer") ($(du -h "$fitxer" | cut -f1))"
