#!/usr/bin/env bash
# Directoris compartits per departament: vendes hi escriu, direcció hi llegeix, ningú més hi entra.
# Ús: sudo ./permisos.sh        (l'arrel es pot canviar amb ARREL)
set -euo pipefail

ARREL=${ARREL:-/srv/dades}
for grup in direccio vendes taller informatica empresa; do
    getent group "$grup" > /dev/null || groupadd "$grup"
done

install -d -m 755 "$ARREL"
install -d -o root -g vendes -m 2770 "$ARREL/vendes"      # 2: els fitxers nous són del grup vendes
install -d -o root -g empresa -m 3770 "$ARREL/comu"       # 3: a més, cadascú només esborra el seu

setfacl -m g:direccio:rx "$ARREL/vendes"                  # el que hi ha ara
setfacl -m d:g:vendes:rwx,d:g:direccio:rx,d:o::--- "$ARREL/vendes"    # el que s'hi crearà
setfacl -m d:g:empresa:rwx,d:o::--- "$ARREL/comu"
getfacl --absolute-names "$ARREL/vendes"
