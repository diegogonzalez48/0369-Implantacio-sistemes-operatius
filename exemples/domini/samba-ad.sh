#!/usr/bin/env bash
# El mateix domini amb programari lliure: Samba com a controlador de domini.
# NOMÉS en una màquina de proves acabada d'instal·lar: substitueix la configuració de Samba.
# Abans: sudo apt install samba samba-ad-dc samba-ad-provision krb5-user ldb-tools
# Ús: sudo ./samba-ad.sh ../usuaris/usuaris.csv
set -euo pipefail

csv=${1:?falta el fitxer CSV}
[[ $EUID -eq 0 ]] || { echo "Cal executar-lo com a root." >&2; exit 1; }
[[ ! -e /var/lib/samba/private/sam.ldb ]] || { echo "Aquí ja hi ha un domini." >&2; exit 1; }

systemctl disable --now smbd nmbd winbind 2> /dev/null || true
net cache flush          # si ja feia de servidor de fitxers, recorda identitats que al domini no valen
[[ ! -e /etc/samba/smb.conf ]] || mv /etc/samba/smb.conf /etc/samba/smb.conf.original
samba-tool domain provision --realm=EMPRESA.LAB --domain=EMPRESA --server-role=dc \
    --dns-backend=SAMBA_INTERNAL --adminpass="Aa1$(openssl rand -hex 12)" > /root/provisio.log 2>&1 ||
    { tail -n 3 /root/provisio.log >&2; exit 1; }

samba-tool domain passwordsettings set --min-pwd-length=14 --complexity=off \
    --account-lockout-threshold=10 --account-lockout-duration=15 --reset-account-lockout-after=15 > /dev/null

arrel="OU=Empresa,DC=empresa,DC=lab"
samba-tool ou add "$arrel"
for ou in Usuaris Equips Grups; do samba-tool ou add "OU=$ou,$arrel"; done

tail -n +2 "$csv" | cut -d, -f4 | sort -u | while read -r dep; do
    samba-tool ou add "OU=$dep,OU=Usuaris,$arrel"
    samba-tool group add "G_$dep" --group-scope=Global --groupou="OU=Grups,OU=Empresa"
    samba-tool group add "DL_${dep}_RW" --group-scope=Domain --groupou="OU=Grups,OU=Empresa"
    samba-tool group addmembers "DL_${dep}_RW" "G_$dep"
done
tail -n +2 "$csv" | while IFS=, read -r usuari nom cognoms dep; do
    samba-tool user create "$usuari" --random-password --must-change-at-next-login \
        --given-name="$nom" --surname="$cognoms" --department="$dep" \
        --userou="OU=$dep,OU=Usuaris,OU=Empresa"
    samba-tool group addmembers "G_$dep" "$usuari"
done
systemctl unmask samba-ad-dc 2> /dev/null || true
systemctl enable --now samba-ad-dc
