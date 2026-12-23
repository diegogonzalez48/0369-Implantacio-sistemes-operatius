#!/usr/bin/env bash
# Crea l'arbre de fitxers de la biblioteca inventada que fan servir els exemples de la teoria.
set -euo pipefail
umask 022
mkdir -p biblio/{cataleg,socis,imatges}
printf 'ISBN,titol,any\n978-0-00-000001-1,El primer sistema,1998\n978-0-00-000002-8,Discos i miralls,2011\n' > biblio/cataleg/llibres.csv
printf 'num,nom\n1,Aina\n2,Bilal\n' > biblio/socis/socis.csv
printf 'idioma=ca\nprestec_dies=21\n' > biblio/biblio.conf
head -c 3000000 /dev/zero > biblio/imatges/portada.raw
touch -d '2026-01-15 10:00' biblio/cataleg/llibres.csv
touch -d '2026-11-02 09:30' biblio/biblio.conf biblio/socis/socis.csv
