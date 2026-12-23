#!/usr/bin/env bash
# Restaura un joc de còpies en un directori nou: primer comprova, després extreu en ordre.
# Ús: sudo ./restaura.sh /copies/2026-S52 /var/tmp/restaurat
set -euo pipefail

joc=${1:?falta el joc de còpies}
desti=${2:?falta el directori de destí}

[[ ! -e $desti ]] || { echo "ERROR: $desti ja existeix. Restaura sempre en un lloc nou." >&2; exit 1; }
(cd "$joc" && sha256sum --check --strict SHA256SUMS)
mkdir -p "$desti"
for fitxer in "$joc"/*.tar.gz; do             # la data del nom dona l'ordre
    tar --extract --gzip --file="$fitxer" --listed-incremental=/dev/null \
        --acls --xattrs --directory="$desti"
done
echo "Restaurat a $desti: $(find "$desti" -type f | wc -l) fitxers"
