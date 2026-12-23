#!/usr/bin/env bash
# Munta un RAID 5 amb quatre fitxers, hi trenca un «disc» i el recupera. No toca cap disc real.
# Ús: sudo ./raid-simulat.sh
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Cal executar-lo com a root." >&2; exit 1; }
dir=$(mktemp -d /var/tmp/raid.XXXXXX)
md=/dev/md/prova
bucles=()

neteja() {
    umount "$dir/punt" 2> /dev/null || true
    mdadm --stop "$md" &> /dev/null || true
    for b in "${bucles[@]}"; do losetup -d "$b" || true; done
    rm -rf -- "${dir:?}"
}
trap neteja EXIT

pas() { printf '\n== %s\n' "$*"; }
estat() { mdadm --detail "$md" | grep -E 'State :|Active Devices|Failed Devices|Spare Devices'; }

for i in 1 2 3 4; do
    truncate -s 200M "$dir/disc$i"
    bucles+=("$(losetup --find --show "$dir/disc$i")")
done

pas "RAID 5 amb tres discos i un de reserva"
mdadm --create "$md" --run --level=5 --raid-devices=3 --spare-devices=1 "${bucles[@]}" &> /dev/null
mdadm --wait "$md" || true
estat

pas "Sistema de fitxers i dades"
mkfs.ext4 -q "$md"
mkdir "$dir/punt" && mount "$md" "$dir/punt"
head -c 50M /dev/urandom > "$dir/punt/dades"
abans=$(sha256sum < "$dir/punt/dades")
df -h --output=size,used,avail "$dir/punt"

pas "Falla el primer disc: la reserva entra sola"
mdadm "$md" --fail "${bucles[0]}" 2> /dev/null
sleep 1; mdadm --wait "$md" || true
estat

pas "En falla un altre: queda degradat, però funciona"
mdadm "$md" --fail "${bucles[1]}" 2> /dev/null
sleep 1
estat
[[ $(sha256sum < "$dir/punt/dades") == "$abans" ]] && echo "Les dades són iguals."

pas "Es canvia un disc dolent i es reconstrueix"
mdadm "$md" --remove "${bucles[0]}" 2> /dev/null
mdadm --zero-superblock "${bucles[0]}"
mdadm "$md" --add "${bucles[0]}" 2> /dev/null
sleep 1; mdadm --wait "$md" || true
estat
[[ $(sha256sum < "$dir/punt/dades") == "$abans" ]] && echo "Les dades són iguals."
