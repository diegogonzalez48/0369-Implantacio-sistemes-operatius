#!/usr/bin/env bash
# Avisa quan un recurs passa d'un llindar. Torna 0 si tot va bé i 1 si hi ha alguna alerta.
# Ús: ./vigila.sh        (llindars: DISC_MAX, MEM_MIN, CARREGA_MAX)
set -euo pipefail

DISC_MAX=${DISC_MAX:-85}          # % ocupat de cada sistema de fitxers
INODES_MAX=${INODES_MAX:-85}      # % d'inodes ocupats
MEM_MIN=${MEM_MIN:-10}            # % de memòria disponible
CARREGA_MAX=${CARREGA_MAX:-150}   # % de càrrega de 5 minuts respecte al nombre de CPU
alertes=0

alerta() {
    alertes=$((alertes + 1))
    echo "ALERTA: $*"
    logger --tag vigila --priority daemon.warning -- "$*" 2> /dev/null || true
}

while read -r us punt; do
    (( ${us%\%} < DISC_MAX )) || alerta "disc: $punt al $us"
done < <(df --local --output=pcent,target -x tmpfs -x devtmpfs -x efivarfs -x squashfs -x overlay | tail -n +2)

while read -r us punt; do
    [[ $us == - ]] || (( ${us%\%} < INODES_MAX )) || alerta "inodes: $punt al $us"
done < <(df --local --output=ipcent,target -x tmpfs -x devtmpfs -x efivarfs -x squashfs -x overlay | tail -n +2)

mem=$(awk '/^MemTotal/ {t=$2} /^MemAvailable/ {d=$2} END {printf "%d", 100*d/t}' /proc/meminfo)
(( mem > MEM_MIN )) || alerta "memòria: només queda el $mem % disponible"

carrega=$(awk -v n="$(nproc)" '{printf "%d", 100*$2/n}' /proc/loadavg)
(( carrega < CARREGA_MAX )) || alerta "càrrega: $carrega % de les CPU"

fallits=$(systemctl list-units --failed --plain --no-legend 2> /dev/null | awk '{print $1}' | xargs)
[[ -z $fallits ]] || alerta "serveis caiguts: $fallits"

(( alertes == 0 )) && echo "Tot dins dels llindars." || exit 1
