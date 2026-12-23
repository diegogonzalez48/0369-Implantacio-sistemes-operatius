#!/usr/bin/env bash
# Dona d'alta comptes locals a partir d'un CSV: usuari,nom,cognoms,departament
# Ús: sudo ./alta-usuaris.sh usuaris.csv /root/contrasenyes.txt
set -euo pipefail

csv=${1:?falta el fitxer CSV}
sortida=${2:?falta el fitxer on desar les contrasenyes inicials}

[[ $EUID -eq 0 ]] || { echo "Cal executar-lo com a root." >&2; exit 1; }
umask 077                                     # les contrasenyes, només per a root
: > "$sortida"

while IFS=, read -r usuari nom cognoms departament; do
    [[ $usuari =~ ^[a-z][a-z0-9_-]{1,30}$ ]] || { echo "Nom no vàlid: «$usuari»" >&2; continue; }
    if getent passwd "$usuari" > /dev/null; then
        echo "Ja existeix: $usuari"
        continue
    fi
    getent group "$departament" > /dev/null || groupadd "$departament"
    useradd --create-home --shell /bin/bash --comment "$nom $cognoms" --groups "$departament" "$usuari"
    contrasenya=$(openssl rand -base64 12)
    echo "$usuari:$contrasenya" | chpasswd
    chage --lastday 0 "$usuari"               # l'ha de canviar el primer cop que entri
    echo "$usuari $contrasenya" >> "$sortida"
    echo "Creat: $usuari ($departament)"
done < <(tail -n +2 "$csv" | tr -d '\r')
