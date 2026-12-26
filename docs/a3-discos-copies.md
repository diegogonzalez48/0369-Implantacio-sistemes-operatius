# A3 · Discos, RAID i còpies

> **RA3.** Assegura la informació del sistema, descrivint els procediments i utilitzant còpies de seguretat i sistemes tolerants a errors.

!!! tip "Teoria general"
    La teoria completa, amb els títols del currículum, és a [3. Administració i assegurament de la informació](teoria/3-informacio.md).

!!! abstract "A3 · Discos, RAID i còpies (24 h, setmanes 10–15)"
    - **Pt3** Un volum ampliat en calent, un disc de RAID substituït sense perdre dades, quotes, i un pla de còpies amb la restauració comprovada.
    - **Q3** Qüestionari. La prova **Pe2** (setmana 20) també avalua el RA3.

Un disc que es trenca i un fitxer esborrat no són mala sort: són qüestió de temps. En aquesta activitat els provoques tu.

## 1. Preparar

1. Instal·la `dc01`: Windows Server 2025 Standard, **experiència d'escriptori** (o Server Core, si vas just de RAM). Nom `dc01` i adreça fixa `10.10.10.10`. Encara no és controlador de domini.
2. Afegeix quatre discos d'1 GB a `srv01` i tres de 10 GB a `dc01`.
3. Instantània de totes dues.

```bash title="Al teu equip, per a cada disc"
$ VBoxManage createmedium disk --filename srv01-d1.vdi --size 1024
$ VBoxManage storageattach srv01 --storagectl SATA --port 1 --device 0 --type hdd --medium srv01-d1.vdi
```

## 2. On és cada cosa

Troba, a `srv01` i a `dc01`, i apunta la ruta:

| Què | `srv01` | `dc01` |
| --- | --- | --- |
| Fitxer de configuració de l'SSH | | |
| Registres del sistema | | |
| Una biblioteca compartida qualsevol | | |
| El fitxer hosts | | |
| Temporals | | |

I fes aquestes cerques als dos sistemes:

```bash title="srv01"
$ sudo find /etc -type f -mtime -7                    # configuració tocada aquesta setmana
$ sudo find / -xdev -type f -size +50M -printf '%s %p\n' | sort -rn | head
$ sudo du -xh --max-depth=1 /var | sort -h
$ sudo find / -xdev -perm -4000 -type f               # programes setuid: quins són i per què?
```

```powershell title="dc01"
Get-ChildItem C:\Windows\System32 -File | Sort-Object Length -Descending | Select-Object -First 5 Name, @{n='MB';e={[int]($_.Length/1MB)}}
Get-ChildItem C:\ -Directory -Force | Select-Object Name, LinkType, Target
```

Quins directoris de `C:\` són en realitat enllaços? Crea'n un de cada tipus (dur, simbòlic, unió) i esborra l'original.

## 3. Particions i muntatge

Mira **sempre** abans què és cada disc:

```bash
$ lsblk -o NAME,SIZE,TYPE,FSTYPE,MODEL,MOUNTPOINTS
$ sudo parted -s /dev/sdb mklabel gpt mkpart dades 1MiB 100%
$ lsblk /dev/sdb
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sdb      8:16   0    1G  0 disk
└─sdb1   8:17   0 1022M  0 part
```

A Proxmox els discos es poden dir `/dev/vdb`. Fes servir els **teus** noms.

## 4. LVM: ampliar sense aturar res

```bash
$ sudo pvcreate /dev/sdb1 /dev/sdc
$ sudo vgcreate vg_dades /dev/sdb1 /dev/sdc
$ sudo lvcreate --size 1200M --name lv_dades vg_dades
$ sudo mkfs.ext4 -O quota,project /dev/vg_dades/lv_dades
$ sudo mkdir -p /srv/dades
$ sudo blkid -s UUID -o value /dev/vg_dades/lv_dades
```

El volum fa 1,2 GB i cada disc només 1 GB: `sudo lvs -o +devices` ensenya que ocupa tots dos. Munta'l de manera permanent, amb el teu UUID:

```text title="/etc/fstab"
UUID=el-teu-uuid  /srv/dades  ext4  defaults,nofail,nosuid,nodev,usrquota,grpquota,prjquota  0  2
```

```bash
$ sudo findmnt --verify && sudo systemctl daemon-reload && sudo mount -a
$ df -h /srv/dades
```

Ara, amb un fitxer obert dins del volum, fes-lo créixer:

```bash
$ sudo lvextend --size +500M --resizefs vg_dades/lv_dades
$ df -h /srv/dades
Filesystem                     Size  Used Avail Use% Mounted on
/dev/mapper/vg_dades-lv_dades  1.6G  348K  1.6G   1% /srv/dades
```

Cap interrupció. Què passaria, però, si es trenqués `sdc`?

### El mateix a Windows

```powershell title="dc01"
New-StoragePool -FriendlyName dades -StorageSubSystemFriendlyName '*' -PhysicalDisks (Get-PhysicalDisk -CanPool $true)
New-VirtualDisk -StoragePoolFriendlyName dades -FriendlyName mirall -ResiliencySettingName Mirror -Size 5GB -ProvisioningType Thin
Get-VirtualDisk mirall | Get-Disk | Initialize-Disk -PartitionStyle GPT -PassThru |
    New-Partition -DriveLetter D -UseMaximumSize | Format-Volume -FileSystem NTFS -NewFileSystemLabel Dades
```

Amplia'l després amb `Resize-VirtualDisk` i `Resize-Partition`. Apaga `dc01`, treu-li un dels discos i torna'l a engegar: es veu `D:`? Què diu `Get-VirtualDisk`?

## 5. RAID: trencar un disc

Primer, sense risc: aquest guió munta un RAID 5 amb quatre **fitxers**, en trenca dos i el recupera.

```bash
$ sudo apt install mdadm
$ sudo ./discos/raid-simulat.sh
== RAID 5 amb tres discos i un de reserva
             State : clean
    Active Devices : 3
    Failed Devices : 0
     Spare Devices : 1
…
== En falla un altre: queda degradat, però funciona
             State : clean, degraded
    Active Devices : 2
    Failed Devices : 2
     Spare Devices : 0
Les dades són iguals.
```

Tres discos de 200 MB donen un volum de 355 MB. D'on surt aquest número?

Ara, amb els dos discos que queden a `srv01`, un **RAID 1**, a mà:

```bash
$ sudo mdadm --create /dev/md/mirall --level=1 --raid-devices=2 /dev/sdd /dev/sde
$ cat /proc/mdstat
$ sudo mkfs.xfs /dev/md/mirall && sudo mkdir -p /copies
$ sudo mdadm --detail --scan | sudo tee -a /etc/mdadm/mdadm.conf && sudo update-initramfs -u
```

!!! info "`update-initramfs` i Dracut"
    Ubuntu 26.04 genera l'*initramfs* amb **Dracut**. L'ordre de sempre continua funcionant; si no, `sudo dracut --force` fa el mateix.

Copia-hi dades, calcula'n el resum i **trenca un disc**: `mdadm --fail` primer i, després, de veritat, traient-lo amb la màquina apagada. Segueix aquest guió i cronometra:

| Pas | Ordre |
| --- | --- |
| Adonar-se'n | `cat /proc/mdstat` (`[U_]`), `mdadm --detail` |
| Treure el dolent | `mdadm /dev/md/mirall --remove /dev/sde` |
| Posar el nou | `mdadm /dev/md/mirall --add /dev/sdf` |
| Esperar | `watch cat /proc/mdstat` |
| Comprovar | `sha256sum -c` |

I la pregunta important: si no haguessis mirat, **qui t'hauria avisat**? Configura `MAILADDR` a `mdadm.conf` i prova `sudo mdadm --monitor --scan --oneshot --test`.

Per acabar, esborra un fitxer del RAID. És a l'altre disc?

## 6. Quotes

```bash title="srv01"
$ sudo apt install quota
$ sudo setquota -u bserra 20M 30M 0 0 /srv/dades      # tou, dur, i sense límit de fitxers
$ sudo setquota -t 604800 604800 /srv/dades           # 7 dies de gràcia
```

Amb un directori on en Bilal pugui escriure, passa primer del límit tou i després del dur:

```bash title="Com a bserra"
$ head -c 25M /dev/zero > a
$ head -c 25M /dev/zero > b
head: error writing 'standard output': Disk quota exceeded (os error 122)
```

```bash
$ sudo repquota -s /srv/dades
bserra    +-  30720K  20480K  30720K  7days       2     0     0
```

El `+` vol dir que és per sobre del límit tou. Els 5 MB que sí que han cabut de `b` són un **fitxer a mitges**: una aplicació que no comprova errors el donaria per bo.

A `dc01`, instal·la l'administrador de recursos del servidor de fitxers i posa la quota **a una carpeta**:

```powershell
Install-WindowsFeature FS-Resource-Manager -IncludeManagementTools
New-Item D:\Dades\vendes -ItemType Directory -Force
$avis = New-FsrmQuotaThreshold -Percentage 85 -Action (New-FsrmAction -Type Event -EventType Warning -Body 'Vendes és al 85 % de la quota.')
New-FsrmQuota -Path D:\Dades\vendes -Size 100MB -Threshold $avis
fsutil file createnew D:\Dades\vendes\gran.bin 90000000
```

Troba l'avís al registre *Aplicació*.

## 7. El pla de còpies

En grups de tres, **abans de tocar cap ordre**, contesteu per a `empresa.lab`:

| Pregunta | Resposta |
| --- | --- |
| Quines dades hi ha i qui en respon? | |
| RPO: quanta feina es pot perdre? | |
| RTO: quant de temps es pot estar aturat? | |
| Tipus, dia i hora | |
| On va la còpia, i on va la de fora? | |
| Quant de temps es guarda? | |
| Qui comprova cada dia que s'ha fet? | |
| Quan es prova la restauració? | |

La política general (3-2-1, xifratge) és de 0378. Aquí es posa en marxa.

## 8. Còpia automàtica i restauració

El RAID 1, muntat a `/copies`, fa de disc de còpies.

<!-- carpeta: copies -->
<!-- exemple: copia.sh -->
```bash title="copia.sh"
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
```

Llegeix-lo i contesta:

1. Què passaria, sense la primera comprovació, si el disc de còpies no estigués muntat?
2. Per què escriu en un fitxer `.parcial` i després li canvia el nom?
3. Quan fa una còpia completa?

```bash
$ sudo install -m 750 copies/copia.sh copies/restaura.sh /usr/local/sbin/
$ sudo copia.sh
Còpia completa: 2026-S52/20261223-203951-completa.tar.gz (4.0K)
```

Afegeix un fitxer, **esborra'n un altre** i torna-hi: ara és incremental. Després, el temporitzador:

<!-- exemple: copia.timer -->
```ini title="copia.timer"
# /etc/systemd/system/copia.timer
[Unit]
Description=Cada nit, la còpia de /srv/dades

[Timer]
OnCalendar=*-*-* 02:30
RandomizedDelaySec=10min
Persistent=true

[Install]
WantedBy=timers.target
```

```bash
$ sudo cp copies/copia.{service,timer} /etc/systemd/system/
$ sudo systemctl daemon-reload
$ sudo systemctl enable --now copia.timer
$ systemctl list-timers copia.timer
$ sudo systemctl start copia.service && journalctl -u copia -n 5 --no-pager
```

### Restaurar

Una còpia que no s'ha restaurat és una esperança. Sempre **en un lloc nou**, mai a sobre:

```bash
$ sudo restaura.sh /copies/2026-S52 /var/tmp/restaurat
20261223-203951-completa.tar.gz: OK
20261223-203955-incremental.tar.gz: OK
Restaurat a /var/tmp/restaurat: 2 fitxers
$ sudo diff -r /srv/dades /var/tmp/restaurat && echo 'Són iguals'
$ sudo getfacl -R /var/tmp/restaurat | head
```

Hi ha tornat a sortir el fitxer que havies esborrat? Els permisos són els mateixos? Ara desmunta `/copies` i executa `copia.sh`: ha de **fallar**.

### Windows Server

```powershell title="dc01"
Install-WindowsFeature Windows-Server-Backup
wbadmin start backup -backupTarget:E: -include:D: -vssFull -quiet
wbadmin get versions
wbadmin start recovery -version:12/23/2026-10:30 -itemType:File -items:D:\Dades\vendes -recoveryTarget:D:\Restaurat -recursive -quiet
```

`E:` ha de ser un altre disc. La versió s'escriu **exactament** com surt a `get versions`.

## 9. Recuperar una màquina sencera

En parelles, un simulacre amb `srv01`:

1. Fes una **imatge** amb Clonezilla, amb el disc de còpies com a destí.
2. Destrueix el disc del sistema: `sudo wipefs --all /dev/sda` i reinicia.
3. Restaura la imatge. Cronometra des de l'avaria fins que el servei torna.
4. Restaura les dades posteriors a la imatge amb `restaura.sh`.

I a `pc01`: crea un punt de restauració (`Checkpoint-Computer -Description prova`), instal·la un programa, crea un document i restaura des de WinRE. Què ha desaparegut i què no?

El temps que has mesurat és el teu **RTO de debò**. És el que havíeu escrit al pla?

!!! tip "Per aprofundir: Còpies segures"
    La guia [Còpies segures](https://diegogonzalez48.github.io/Copies-Segures/) continua des d'aquí: com ordenar la recuperació de diversos sistemes ([L1](https://diegogonzalez48.github.io/Copies-Segures/l01-pla/)) i com guardar les còpies on el servidor copiat no les pugui esborrar ([L3](https://diegogonzalez48.github.io/Copies-Segures/l03-servidor/)). És opcional: no cal per al lliurament.

## 10. Lliurament

**Pt3:** taula de rutes; volum ampliat (abans i després); procediment de substitució d'un disc, escrit perquè el pugui seguir una altra persona, amb els temps; quota superada a cada sistema; pla de còpies; sortida de la restauració amb la comparació; i
informe del simulacre: què ha fallat i què canviaries.

## Autoavaluació

??? question "`mdadm` diu `clean, degraded`. Estan en perill les dades?"
    Hi són totes, però si falla un altre disc d'un RAID 5 es perden. S'ha de substituir de seguida.

??? question "Has fet `lvextend` sense `--resizefs` i `df` no canvia. Què falta?"
    Fer créixer el sistema de fitxers: `resize2fs` en ext4, `xfs_growfs` en XFS.

??? question "La còpia de cada nit diu «correcte» i al disc de còpies no hi ha res. Què pot haver passat?"
    Que el disc no estigués muntat i s'escrivís al directori buit del disc del sistema. Per això el guió ho comprova.

??? question "Per què `wbadmin` i `VSS` van junts?"
    VSS congela el volum un instant, de manera que els fitxers oberts i les bases de dades es copien en un estat coherent.

## Criteris d'avaluació treballats

| Criteri | Apartat |
| --- | --- |
| 3a Compara diversos sistemes de fitxers i analitza les diferències i avantatges d'implementació. | 4, 5 |
| 3b Descriu l'estructura de directoris del sistema operatiu. | 2 |
| 3c Identifica els directoris contenidors dels fitxers de configuració del sistema (binaris, ordres i llibreries). | 2 |
| 3d Utilitza eines d'administració de discos per crear particions, unitats lògiques, volums simples i volums distribuïts. | 3, 4 |
| 3e* Implanta sistemes d'emmagatzematge redundant (RAID), i en prova la recuperació. | 4, 5 |
| 3f* Implanta i automatitza plans de còpies de seguretat, amb restauració comprovada. | 7, 8 |
| 3g Administra quotes de disc. | 6 |
| 3h Documenta les operacions realitzades i els mètodes a seguir per la recuperació davant de desastres. | 9, 10 |
