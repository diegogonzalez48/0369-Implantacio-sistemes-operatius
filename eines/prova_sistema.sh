#!/usr/bin/env bash
# Prova de debò els exemples de Linux de la guia: comptes, bloqueig, RAID, LVM, quotes, còpies, permisos, Samba, NFS,
# alertes, auditoria i domini de Samba.
# DESTRUEIX la configuració: només en una màquina d'un sol ús (runner de GitHub o MV de proves) amb Ubuntu 26.04.
# Ús: sudo PROVES_DESTRUCTIVES=si eines/prova_sistema.sh
set -uo pipefail

[[ $EUID -eq 0 && ${PROVES_DESTRUCTIVES:-} == si ]] || { echo "Llegeix la capçalera abans d'executar-lo." >&2; exit 2; }
cd "$(dirname "$0")/../exemples" || exit 2
export LC_ALL=C.UTF-8 DEBIAN_FRONTEND=noninteractive
dolents=0; n=0
C='Primavera-2026-x'

va()    { n=$((n + 1)); if "${@:2}" > /tmp/sortida 2>&1; then echo "bé        $1"; else dolents=$((dolents + 1)); echo "MALAMENT  $1"; tail -n 15 /tmp/sortida; fi; }
falla() { n=$((n + 1)); if "${@:2}" > /tmp/sortida 2>&1; then dolents=$((dolents + 1)); echo "MALAMENT  $1 (havia de fallar)"; else echo "bé        $1"; fi; }
com()   { runuser -u "$1" -- bash -c "$2"; }
entra() { com fortiz "echo '$2' | su $1 -c true"; }

echo "== Comptes"
va "alta des del CSV" ./usuaris/alta-usuaris.sh usuaris/usuaris.csv /root/c.txt
va "es pot repetir" bash -c './usuaris/alta-usuaris.sh usuaris/usuaris.csv /root/c2.txt | grep -c "Ja existeix" | grep -qx 6'
va "contrasenyes només per a root" test "$(stat -c %a /root/c.txt)" = 600
va "s'ha de canviar en entrar" bash -c 'chage -l bserra | grep -q "must be changed"'
mkdir -p /etc/security/pwquality.conf.d
cp usuaris/50-empresa.conf /etc/security/pwquality.conf.d/
cp usuaris/faillock.conf /etc/security/
cp usuaris/pam-faillock-avis /usr/share/pam-configs/faillock-avis
cp usuaris/pam-faillock-error /usr/share/pam-configs/faillock-error
pam-auth-update --package < /dev/null > /dev/null 2>&1
falla "contrasenya curta" bash -c 'echo bserra:curta | chpasswd'
for u in aroca bserra cvidal dlopez eferrer fortiz; do echo "$u:$C" | chpasswd; chage -d "$(date +%F)" "$u"; done
va "contrasenya bona" entra bserra "$C"
for _ in $(seq 10); do entra bserra dolenta > /dev/null 2>&1; done
falla "bloquejat després de 10 errors" entra bserra "$C"
faillock --user bserra --reset
va "desbloquejat" entra bserra "$C"

echo "== Discos"
va "RAID 5 trencat i recuperat" bash -c './discos/raid-simulat.sh | tee /tmp/raid | grep -c "Les dades són iguals" | grep -qx 2 && grep -q degraded /tmp/raid'
truncate -s 1G /var/tmp/a.img /var/tmp/b.img
A=$(losetup -f --show /var/tmp/a.img); B=$(losetup -f --show /var/tmp/b.img)
va "LVM sobre dos discos" bash -c "pvcreate -y $A $B && vgcreate vg_dades $A $B && lvcreate -y -L 1200M -n lv_dades vg_dades && mkfs.ext4 -q -O quota,project /dev/vg_dades/lv_dades"
mkdir -p /srv/dades /copies
va "muntatge amb quotes" mount -o nosuid,nodev,usrquota,grpquota,prjquota /dev/vg_dades/lv_dades /srv/dades
va "ampliació en calent" lvextend --size +500M --resizefs vg_dades/lv_dades
install -d -o bserra /srv/dades/quota
setquota -u bserra 20M 30M 0 0 /srv/dades
va "passa del límit tou" com bserra 'head -c 25M /dev/zero > /srv/dades/quota/a'
falla "no passa del dur" com bserra 'head -c 25M /dev/zero > /srv/dades/quota/b'
rm -r /srv/dades/quota

echo "== Permisos"
va "permisos.sh" ./recursos/permisos.sh
for u in aroca bserra cvidal dlopez eferrer fortiz; do usermod -aG empresa "$u"; done
va "vendes hi crea" com bserra 'umask 022; echo oferta > /srv/dades/vendes/oferta.txt'
va "un company hi escriu" com cvidal 'echo canvi >> /srv/dades/vendes/oferta.txt'
va "direcció llegeix" com aroca 'cat /srv/dades/vendes/oferta.txt'
falla "direcció no escriu" com aroca 'echo x >> /srv/dades/vendes/oferta.txt'
falla "taller no llegeix" com dlopez 'cat /srv/dades/vendes/oferta.txt'
com bserra 'echo a > /srv/dades/comu/a'
falla "a comu, cadascú el seu" com dlopez 'rm -f /srv/dades/comu/a'

echo "== Còpies"
falla "sense el disc muntat" ./copies/copia.sh
mount -t tmpfs tmpfs /copies
va "completa" ./copies/copia.sh
echo nou > /srv/dades/vendes/nou.txt; rm /srv/dades/comu/a; sleep 1
va "incremental" bash -c './copies/copia.sh | grep -q incremental'
va "restaurada i igual, també l'esborrat" bash -c './copies/restaura.sh /copies/20* /var/tmp/restaurat && diff -r /srv/dades /var/tmp/restaurat'
va "conserva les ACL" bash -c 'getfacl -p /var/tmp/restaurat/vendes | grep -q "^group:direccio:r-x"'
falla "no restaura a sobre" bash -c './copies/restaura.sh /copies/20* /var/tmp/restaurat'
install -m 750 copies/copia.sh /usr/local/sbin/; install -m 755 rendiment/vigila.sh /usr/local/sbin/
cp copies/copia.{service,timer} rendiment/vigila.{service,timer} /etc/systemd/system/
systemctl daemon-reload
va "unitats correctes" systemd-analyze verify copia.service copia.timer vigila.service vigila.timer
va "la còpia va com a servei" systemctl start copia.service

echo "== Recursos"
cp recursos/empresa.conf /etc/samba/
grep -q samba/empresa.conf /etc/samba/smb.conf || echo 'include = /etc/samba/empresa.conf' >> /etc/samba/smb.conf
va "smb.conf" testparm -s
for u in aroca bserra dlopez; do printf '%s\n%s\n' "$C" "$C" | smbpasswd -s -a "$u" > /dev/null; done
systemctl restart smbd
smb() { smbclient //localhost/vendes -U "$1%$C" -c "$2" 2>&1 | tee /tmp/smb; ! grep -q NT_STATUS /tmp/smb; }
va "Samba: vendes escriu" smb bserra 'put /etc/hostname n.txt; rename n.txt m.txt; del m.txt'
va "Samba: direcció llegeix" smb aroca 'get oferta.txt /tmp/oferta'
falla "Samba: direcció no escriu" smb aroca 'put /etc/hostname x.txt'
falla "Samba: taller no entra" smb dlopez ls
va "Samba: registre" bash -c 'journalctl -t smbd_audit | grep -q "bserra|.*unlinkat|ok"'
mkdir -p /etc/exports.d /mnt/comu
sed -E 's/10\.10\.10\.(0\/24|102)/127.0.0.1/' recursos/empresa.exports > /etc/exports.d/empresa.exports
systemctl restart nfs-server
va "NFS: muntatge" bash -c 'exportfs -ra && mount -t nfs4 127.0.0.1:/srv/dades/comu /mnt/comu'
falla "NFS: root no hi mana" touch /mnt/comu/arrel
umount /mnt/comu

echo "== Alertes"
va "vigila.sh avisa" bash -c 'DISC_MAX=1 ./rendiment/vigila.sh | grep -q "ALERTA: disc"'
falla "vigila.sh torna 1" env DISC_MAX=1 ./rendiment/vigila.sh

echo "== Auditoria"
cp auditoria/50-empresa.rules /etc/audit/rules.d/
systemctl restart auditd || true
sleep 5                                   # en reiniciar, les regles es treuen i es tornen a posar en segon pla
va "regles carregades" bash -c 'augenrules --load; test "$(auditctl -l | grep -c key=)" -ge 8'
# L'auid es fixa en iniciar la sessió: es posa a mà, com fa pam_loginuid.
sessio() { bash -c "echo $(id -u "$1") > /proc/self/loginuid && exec runuser -u $1 -- bash -c \"$2\""; }
sessio dlopez 'cat /srv/dades/vendes/oferta.txt' > /dev/null 2>&1
sessio aroca 'echo x >> /srv/dades/vendes/oferta.txt' > /dev/null 2>&1
sessio bserra 'rm /srv/dades/vendes/nou.txt' > /dev/null 2>&1
sleep 2
va "denegat a la carpeta" bash -c 'ausearch --input-logs -k denegat --format text | grep -q "dlopez unsuccessfully.*oferta.txt"'
va "denegat al fitxer" bash -c 'ausearch --input-logs -k denegat --format text | grep -q "aroca unsuccessfully.*oferta.txt"'
va "esborrat" bash -c 'ausearch --input-logs -k esborrat --format text | grep -q "bserra.*nou.txt"'

echo "== Domini amb Samba"
systemctl stop smbd nmbd winbind 2> /dev/null
mv /var/lib/samba /var/lib/samba.vell && mkdir -p /var/lib/samba/{private,sysvol} && chmod 700 /var/lib/samba/private
if systemctl is-active --quiet systemd-resolved; then              # el port 53 és per al domini
    mkdir -p /etc/systemd/resolved.conf.d
    printf '[Resolve]\nDNSStubListener=no\n' > /etc/systemd/resolved.conf.d/domini.conf
    ln -sf ../run/systemd/resolve/resolv.conf /etc/resolv.conf
    systemctl restart systemd-resolved
fi
va "provisió i comptes" ./domini/samba-ad.sh usuaris/usuaris.csv
# Algunes màquines de GitHub ja tenen un DNS propi a 127.0.0.100:53, i Samba no pot ocupar el port 53 a totes les adreces:
# el servei diu «actiu», però sense DNS. Aquí escolta només a les seves interfícies.
sed -i "/^\[global\]/a interfaces = lo $(ip -o route show default | awk '{print $5; exit}')\nbind interfaces only = yes" /etc/samba/smb.conf
systemctl restart samba-ad-dc
sleep 10
va "el servei és actiu" systemctl is-active samba-ad-dc
echo "ALTRE-DNS: $(ss -H -lnup "sport = :53" | grep -c dns-resolver)"
va "registre SRV" bash -c 'for i in {1..10}; do r=$(host -t SRV _ldap._tcp.empresa.lab 127.0.0.1 2>&1); [[ $r == *" 389 "* ]] && exit 0; sleep 2; done
    echo "$r" | tail -n 1; ss -H -lnup "sport = :53"; grep -ih "failed to bind" /var/log/samba/log.samba | tail -n 3; exit 1'
va "AGDLP" bash -c 'samba-tool group listmembers DL_vendes_RW | grep -qx G_vendes'
samba-tool user setpassword bserra --newpassword="$C-y" > /dev/null 2>&1
ad() { smbclient -L localhost -U "bserra%$1"; }
va "un usuari del domini entra" ad "$C-y"
for _ in $(seq 10); do ad dolenta > /dev/null 2>&1; done
falla "bloquejat" ad "$C-y"
samba-tool user unlock bserra > /dev/null 2>&1
va "desbloquejat al domini" ad "$C-y"

echo
echo "$n proves, $dolents errors"
exit $((dolents > 0))
