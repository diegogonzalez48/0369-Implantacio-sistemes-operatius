# 3. Administració i assegurament de la informació

<!-- carpeta: biblioteca -->

!!! abstract "Resultat d'aprenentatge"
    **RA3.** Assegura la informació del sistema, descrivint els procediments i utilitzant còpies de seguretat i sistemes tolerants a errors.

    A la pràctica: [Guia del laboratori · A3](../a3-discos-copies.md).

Els exemples de terminal treballen sobre una biblioteca inventada, que es crea amb un guió:

<!-- prova -->
```bash
$ ./crea.sh
$ cd biblio && find . -type f | sort
./biblio.conf
./cataleg/llibres.csv
./imatges/portada.raw
./socis/socis.csv
```

## 3.1 Sistemes de fitxers

Un disc només sap llegir i escriure **blocs** numerats. El **sistema de fitxers** és el que en fa noms, directoris, permisos i dates.

| Peça | Què guarda |
| --- | --- |
| **Superbloc** | Dades generals: mida, blocs lliures, estat |
| **Inode** (o registre de la MFT a NTFS) | Tot el que se sap d'un fitxer **menys el nom**: propietari, permisos, dates i on són els blocs |
| **Directori** | Una llista de noms i números d'inode |
| **Blocs de dades** | El contingut |
| **Diari** (*journal*) | Els canvis a punt de fer, per no quedar a mitges si se'n va la llum |

| Sistema | On s'usa | Mida màxima de fitxer | Diari | Punts forts | Límits |
| --- | --- | --- | --- | --- | --- |
| **NTFS** | Windows | 8 PB | Sí | Permisos, quotes, xifratge, compressió, còpies ombra | Poc habitual fora de Windows |
| **ReFS** | Windows Server | 35 PB | Còpia en escriure | Detecta i repara corrupció, volums enormes | No serveix com a disc de sistema habitual |
| **ext4** | Linux | 16 TB | Sí | Madur i ràpid, es pot reduir | Sense instantànies |
| **XFS** | Linux (per defecte a RHEL) | 8 EB | Sí | Fitxers i volums grans | **No es pot reduir** |
| **Btrfs** | Linux | 16 EB | Còpia en escriure | Instantànies, resums de dades, compressió | El seu RAID 5/6 no és recomanable |
| **ZFS** | FreeBSD, Linux | 16 EB | Còpia en escriure | Instantànies, resums i RAID propi | Demana memòria i planificar |
| **FAT32** | Partició EFI, dispositius | **4 GB** | No | El llegeix tothom | Sense permisos |
| **exFAT** | Targetes i llapis | 128 PB | No | El llegeix gairebé tothom | Sense permisos |

**Com es tria.** Disc de sistema: el que proposa l'instal·lador. Llapis entre Windows, macOS i Linux: exFAT. Moltes instantànies o detecció de corrupció: ZFS, Btrfs o ReFS. Si dubtes a Linux: ext4.

## 3.2 Gestió de sistemes de fitxers mitjançant comandes i entorns gràfics

| Tasca | Linux | Windows |
| --- | --- | --- |
| Veure discos i particions | `lsblk -f` | *Administració de discos* (`diskmgmt.msc`), `Get-Disk`, `Get-Partition` |
| Particionar | `parted`, `fdisk`, GNOME Discos | Ídem, `New-Partition`, `diskpart` |
| Donar format | `mkfs.ext4 /dev/sdb1` | `Format-Volume -DriveLetter D -FileSystem NTFS` |
| Espai lliure | `df -h` | `Get-Volume` |
| Qui ocupa l'espai | `du -sh *`, `ncdu` | Configuració → Emmagatzematge |
| Informació del sistema | `tune2fs -l`, `xfs_info` | `fsutil fsinfo ntfsinfo C:` |

!!! danger "Tres segons per llegir el nom del disc"
    `mkfs` i `Format-Volume` no pregunten si hi havia res important. Abans, `lsblk` i comprovar **mida i model**: `/dev/sdb` avui pot ser `/dev/sdc` demà.

`df` i `du` poden no coincidir. Si un programa té obert un fitxer que s'ha esborrat, l'espai continua ocupat fins que el tanca: `lsof +L1` els troba.

També es pot quedar **sense inodes** amb espai lliure de sobres, si hi ha milions de fitxers petits: ho diu `df -i`.

## 3.3 Gestió d'enllaços

Un **enllaç** és una altra manera d'arribar al mateix fitxer.

| | Enllaç dur | Enllaç simbòlic | Unió (*junction*) | Drecera `.lnk` |
| --- | --- | --- | --- | --- |
| Què és | Un altre nom per al mateix inode | Un fitxer que diu «ves allà» | Com el simbòlic, per a directoris NTFS | Un fitxer que obre l'Explorador |
| Si s'esborra l'original | Continua funcionant | Queda trencat | Queda trencada | Trencada |
| Altres discos | No | Sí | Volums locals | Sí |
| Directoris | No | Sí | Només directoris | Sí |
| Linux | `ln` | `ln -s` | — | — |
| Windows | `mklink /H` | `mklink`, `mklink /D` | `mklink /J` | Explorador |

<!-- prova -->
```bash
$ cd biblio && ln cataleg/llibres.csv dur.csv && ln -s cataleg/llibres.csv simbolic.csv
$ cd biblio && stat -c '%h noms, tipus: %F, %n' cataleg/llibres.csv simbolic.csv
2 noms, tipus: regular file, cataleg/llibres.csv
1 noms, tipus: symbolic link, simbolic.csv
$ cd biblio && mv cataleg/llibres.csv cataleg/nou.csv && wc -l < dur.csv
3
```

Després de canviar el nom de l'original, el dur funciona i el simbòlic no:

<!-- prova: falla -->
```bash
$ cd biblio && cat simbolic.csv
cat: simbolic.csv: No such file or directory
```

<!-- prova -->
```bash
$ cd biblio && mv cataleg/nou.csv cataleg/llibres.csv && rm dur.csv simbolic.csv
```

Per això esborrar un fitxer es diu *unlink*: es treu un nom. Les dades s'alliberen quan no en queda cap.

## 3.4 Estructura de directoris de sistemes operatius lliures i propietaris

Linux té **un sol arbre** que comença a `/`, i els discos s'hi pengen. Windows en té **un per volum**, amb una lletra.

| Contingut | Linux (FHS) | Windows |
| --- | --- | --- |
| Arrel | `/` | `C:\` |
| Ordres | `/usr/bin`; d'administració, `/usr/sbin` | `C:\Windows\System32` |
| Biblioteques | `/usr/lib` (`.so`) | `System32` (`.dll`), i `SysWOW64` per a les de 32 bits |
| **Configuració** | `/etc` | Registre i `C:\ProgramData` |
| Programes afegits | `/opt`, `/usr/local` | `C:\Program Files`, `C:\Program Files (x86)` |
| Dades variables i registres | `/var`, `/var/log` | `C:\ProgramData`, `C:\Windows\System32\winevt\Logs` |
| Persones | `/home`, i `/root` | `C:\Users` |
| Dades que se serveixen | `/srv` | El volum que es decideixi |
| Temporals | `/tmp` (a la memòria a Ubuntu 26.04), `/var/tmp` | `C:\Windows\Temp`, `%TEMP%` |
| Dispositius | `/dev` | `\\.\PhysicalDrive0` (no es veu com a fitxers) |
| Nucli i processos | `/proc`, `/sys` (virtuals) | — |
| Arrencada | `/boot` | Partició EFI |
| Discos externs | `/media`, `/mnt` | Una altra lletra |

Diferències que fan ensopegar:

- Linux distingeix majúscules (`Foto.jpg` i `foto.jpg` són dos fitxers); Windows, normalment, no.
- El separador és `/` a Linux i `\` a Windows.
- A Linux, un fitxer és ocult si el nom comença per punt; a Windows, és un atribut.
- A Linux, `/bin`, `/sbin` i `/lib` avui són enllaços cap a `/usr`.

## 3.5 Cerca d'informació del sistema mitjançant comandes i eines gràfiques

### Buscar fitxers

`find` recorre l'arbre i filtra per nom, mida, data, propietari o permisos.

<!-- prova -->
```bash
$ find biblio -name '*.csv' | sort
biblio/cataleg/llibres.csv
biblio/socis/socis.csv
$ find biblio -type f -size +1M
biblio/imatges/portada.raw
$ find biblio -type f -newermt 2026-10-01 ! -newermt 2026-11-30 | sort
biblio/biblio.conf
biblio/socis/socis.csv
```

| Objectiu | Linux | Windows (PowerShell) |
| --- | --- | --- |
| Per nom | `find /srv -name '*.pdf'` | `Get-ChildItem D:\ -Recurse -Filter *.pdf` |
| Modificats avui | `find /srv -mtime 0` | `… | Where-Object LastWriteTime -gt (Get-Date).Date` |
| Més grans de 100 MB | `find / -xdev -size +100M` | `… | Where-Object Length -gt 100MB` |
| Dins del text | `grep -rn 'prestec' /etc` | `Select-String -Path *.conf -Pattern prestec` |
| Quin programa s'executa | `command -v ls` | `Get-Command notepad` |

<!-- prova -->
```bash
$ grep -rn prestec biblio
biblio/biblio.conf:2:prestec_dies=21
```

### Buscar informació de l'equip

| Què | Linux | Windows |
| --- | --- | --- |
| Sistema i versió | `cat /etc/os-release`, `uname -r` | `winver`, `Get-ComputerInfo` |
| Maquinari | `lscpu`, `lspci`, `lsusb`, `dmidecode` | `msinfo32`, `Get-CimInstance Win32_ComputerSystem` |
| Temps en marxa | `uptime` | `(Get-Date) - (gcim Win32_OperatingSystem).LastBootUpTime` |

L'ordre `wmic`, que surt a molts manuals, s'està retirant de Windows: el substitut és `Get-CimInstance`.

## 3.6 Identificació del programari instal·lat mitjançant comandes i eines gràfiques

La pregunta no és només **què** hi ha, sinó **d'on ve**.

| Què vull saber | Ubuntu | Windows |
| --- | --- | --- |
| Tot el que hi ha | `dpkg -l`, `apt list --installed` | *Aplicacions instal·lades*, `winget list` |
| Què he instal·lat jo | `apt-mark showmanual` | — |
| De quin repositori ve | `apt policy nginx` | `winget show`, editor del programa |
| De quin paquet és aquest fitxer | `dpkg -S /usr/bin/ls` | *Propietats → Detalls* |
| Qui l'ha signat | La clau del repositori | `Get-AuthenticodeSignature programa.exe` |
| S'ha modificat? | `dpkg --verify` | `sfc /verifyonly` (només el sistema) |
| Snap i Flatpak | `snap list`, `flatpak list` | — |

Un programa que ningú no sap d'on ha sortit és un incident fins que es demostri el contrari. L'**inventari** serveix per a tres coses: saber què s'ha d'actualitzar, complir les llicències i detectar el que no hi hauria de ser.

## 3.7 Gestió de la informació del sistema. Rendiment. Estadístiques

De l'emmagatzematge interessen tres mesures:

| Mesura | Què és | Importa a |
| --- | --- | --- |
| **Cabal** (MB/s) | Quantes dades per segon | Còpies, vídeo |
| **Operacions per segon** (IOPS) | Quantes lectures i escriptures petites | Bases de dades, màquines virtuals |
| **Latència** (ms) | Quant triga cada una | Tot. És el que nota l'usuari |

| | Linux | Windows |
| --- | --- | --- |
| Ara mateix | `iostat -x 2` | *Monitor de recursos* |
| Qui escriu | `iotop` | Ídem, pestanya *Disc* |
| Historial | `sar -d` | *Monitor de rendiment* |
| Salut del disc | `smartctl -a /dev/sda` | `Get-PhysicalDisk | Get-StorageReliabilityCounter` |

**SMART** és l'autodiagnosi del disc. Si creixen els sectors reassignats o pendents, el disc s'ha de canviar **ara**, encara que funcioni. Però molts discos fallen sense avisar: no substitueix ni el RAID ni la còpia.

L'espai també s'ha de seguir en el temps. Un volum que creix 5 GB al mes i en té 30 de lliures té mig any de vida, i això és un avís que es pot donar amb temps.

El rendiment del sistema sencer és el tema del [bloc 6](6-rendiment.md).

## 3.8 Muntatge i desmuntatge de dispositius en sistemes operatius. Automatització

**Muntar** és penjar un sistema de fitxers d'un directori (Linux) o donar-li una lletra o una ruta (Windows).

```bash
$ sudo mount /dev/sdb1 /srv/dades
$ findmnt /srv/dades
$ sudo umount /srv/dades
```

Desmuntar **escriu el que quedava pendent**. Treure un llapis sense fer-ho pot deixar fitxers a mitges. Si diu `target is busy`, algun procés hi té un fitxer obert: `lsof +f -- /srv/dades` diu quin.

### `/etc/fstab`

```text title="Una línia per a cada volum"
UUID=3f1c…-9a2e  /srv/dades  ext4  defaults,nofail,noexec  0  2
│                │           │     │                       │  └ ordre de revisió (0: no)
│                │           │     │                       └ dump (obsolet)
│                │           │     └ opcions
│                │           └ tipus
│                └ punt de muntatge
└ dispositiu, per UUID
```

| Opció | Efecte |
| --- | --- |
| `ro` | Només lectura |
| `noexec`, `nosuid`, `nodev` | No s'hi executen programes, no hi valen els permisos especials, no s'hi reconeixen dispositius. Per a dades i temporals |
| `nofail` | Si el disc no hi és, arrenca igualment |
| `x-systemd.automount` | Es munta sol el primer cop que algú hi entra |

Es fa servir l'**UUID** i no `/dev/sdb1` perquè el nom pot canviar. Després d'editar-lo, `sudo findmnt --verify` i `sudo mount -a`: si hi ha un error, es descobreix **abans** de reiniciar.

A Windows, la lletra es canvia amb *Administració de discos* o `Set-Partition -NewDriveLetter`, i un volum també es pot muntar en una carpeta buida d'un altre volum NTFS.

## 3.9 Eines d'administració de discos. Particions i volums. Desfragmentació i revisió

### Discos i volums

[![Discos, grup de volums, volums lògics, sistema de fitxers i carpeta, un damunt de l'altre](../assets/images/capes-disc.svg){ width="800" loading=lazy }](../assets/images/capes-disc.svg)

| | Bàsic / particions | Gestor de volums |
| --- | --- | --- |
| Linux | Particions GPT | **LVM** |
| Windows | Disc bàsic | **Espais d'emmagatzematge** (*Storage Spaces*). Els *discos dinàmics* són l'antecessor, obsolet |
| Mida | Fixa, contigua | Es pot ampliar en calent |
| Diversos discos | No | Sí |

**LVM** té tres capes:

```text
  sistemes de fitxers      ext4 a /srv/dades      xfs a /var/log
  volums lògics (LV)       lv_dades (200 GB)      lv_logs (50 GB)      [lliure]
  grup de volums (VG)      ────────────────  vg_dades (1 TB) ────────────────
  volums físics (PV)       /dev/sdb1 (500 GB)     /dev/sdc1 (500 GB)
```

Als **espais d'emmagatzematge**, l'equivalent és: discos físics → *grup* (pool) → *disc virtual*, amb resistència simple, mirall o paritat → volum.

### Revisió

| | Linux | Windows |
| --- | --- | --- |
| Ordre | `fsck` (ext4), `xfs_repair` (XFS) | `chkdsk D: /f`, `Repair-Volume -Scan` |
| Condició | **Desmuntat** | Si és el de sistema, en reiniciar |
| Automàtic | A l'arrencada, si no es va tancar bé | Tasca de manteniment |

Passar `fsck` a un volum muntat pot destrossar-lo.

### Desfragmentació

En un **disc dur**, un fitxer partit en trossos obliga el capçal a moure's. Desfragmentar ajunta els trossos. En un **SSD** no hi ha capçal: desfragmentar no millora res i gasta el disc. El que sí que necessita és **TRIM**, que li diu quins blocs ja no es fan servir: `fstrim.timer` a Linux i *Optimitzar unitats* a Windows, que ja sap triar segons el tipus de disc.

ext4 i XFS es fragmenten poc i no s'acostumen a desfragmentar.

## 3.10 Extensió d'un volum. Volums distribuïts. RAID0 per programari

### Estendre

| Pas | LVM | Windows |
| --- | --- | --- |
| Afegir un disc | `vgextend vg_dades /dev/sdd1` | `Add-PhysicalDisk` |
| Fer créixer el volum | `lvextend -L +100G -r vg_dades/lv_dades` | `Resize-VirtualDisk` i `Resize-Partition` |

L'opció `-r` fa créixer també el sistema de fitxers. Sense, el volum és més gran però `df` diu el mateix.

**Encongir** és una altra història: ext4, només desmuntat; XFS, impossible; NTFS, sí, amb límits. Sempre amb còpia.

### Distribuït i seccionat

| | Volum distribuït (*spanned*, lineal) | RAID 0 (*striped*) |
| --- | --- | --- |
| Com escriu | Omple un disc i continua al següent | Reparteix cada fitxer entre tots |
| Capacitat | La suma | N × el més petit |
| Velocitat | La d'un disc | Gairebé N vegades |
| Si falla **un** disc | Es perd el volum | Es perd **tot** |

Cap dels dos no protegeix: al contrari. Si un disc té un 3 % de probabilitat de fallar en un any, quatre discos en RAID 0 en tenen:

```text
1 − 0,97⁴ = 0,115  →  11,5 %
```

RAID 0 només és per a dades que es poden tornar a generar: memòria cau, edició de vídeo amb l'original en un altre lloc.

## 3.11 Tolerància a fallades de maquinari. RAID1 i RAID5 per programari

**RAID** combina discos perquè la fallada d'un no aturi el servei.

| Nivell | Discos mínims | Capacitat útil | Pot fallar | Lectura | Escriptura | Per a |
| --- | --- | --- | --- | --- | --- | --- |
| **0** | 2 | N | Cap | Molt bona | Molt bona | Dades temporals |
| **1** (mirall) | 2 | 1 disc | Tots menys un | Bona | Normal | Sistema |
| **5** (paritat) | 3 | N − 1 | 1 | Bona | **Lenta** si és petita | Fitxers que es llegeixen més que s'escriuen |
| **6** (doble paritat) | 4 | N − 2 | 2 | Bona | Més lenta | Discos grans |
| **10** (miralls seccionats) | 4 | N / 2 | 1 per mirall | Molt bona | Bona | Bases de dades, màquines virtuals |

**Exemple.** Amb quatre discos de 4 TB: RAID 0, 16 TB; RAID 5, 12 TB; RAID 6 i RAID 10, 8 TB; RAID 1, 4 TB.

### Com funciona la paritat

La paritat és un **XOR**: val 1 si el nombre d'uns és senar. Si falta una dada, es pot calcular amb les altres.

```text
disc A   1 0 1 1
disc B   0 0 1 0
paritat  1 0 0 1      A xor B

es trenca A:   B xor paritat = 1 0 1 1    →  és A
```

Escriure un bloc petit en RAID 5 costa **quatre operacions**: llegir la dada i la paritat velles i escriure les noves.

### Estats d'un RAID

| Estat | Què vol dir | Què s'ha de fer |
| --- | --- | --- |
| **Net** (*clean*) | Tot bé | Res |
| **Degradat** | Falta un disc, però funciona | Canviar-lo **avui** |
| **Reconstruint** | S'està omplint el disc nou | Vigilar. Va lent, i si en falla un altre es pot perdre tot |
| **Fallat** | Falten massa discos | Còpia de seguretat |

Un disc **de reserva** (*hot spare*) entra tot sol quan en falla un.

La reconstrucció d'un disc de 20 TB pot durar més d'un dia, i durant aquest temps un RAID 5 no té cap protecció. Per això, amb discos grans, es prefereix RAID 6 o RAID 10.

| | Per programari | Per controladora |
| --- | --- | --- |
| Cost | Cap | Targeta amb bateria |
| Canviar d'equip | Fàcil: el RAID és als discos | Cal una controladora compatible |
| Eines | `mdadm`, Storage Spaces | Les del fabricant |

!!! danger "RAID no és una còpia de seguretat"
    Si algú esborra un fitxer, s'esborra a tots els discos alhora. Protegeix d'**un disc trencat** i de res més.

## 3.12 Tolerància a fallades de programari de les dades

També es poden perdre dades amb els discos perfectes: un tall de llum, un error de programa o un bit que canvia.

| Problema | Mecanisme | On |
| --- | --- | --- |
| Tall a mitja escriptura | **Diari** (*journaling*) o **còpia en escriure** | ext4, XFS, NTFS / Btrfs, ZFS, ReFS |
| Corrupció silenciosa | **Resum** de cada bloc, i revisió periòdica (*scrub*) | ZFS, Btrfs, ReFS amb integritat |
| Error humà recent | **Instantànies** | LVM, Btrfs, ZFS, còpies ombra (VSS) |
| Canvi a mitges d'una aplicació | **Transaccions** | Bases de dades |
| Canvi volgut però equivocat | **Versions** | Historial de fitxers, control de versions |

El **diari** apunta l'operació abans de fer-la. Després d'un tall, es repeteix o es descarta, i el sistema de fitxers queda coherent. Atenció: garanteix l'**estructura**, no que l'últim que s'escrivia s'hagi desat.

Els **resums** permeten comprovar que un fitxer no ha canviat:

<!-- prova -->
```bash
$ cd biblio && sha256sum cataleg/llibres.csv socis/socis.csv > SHA256SUMS && sha256sum -c SHA256SUMS
cataleg/llibres.csv: OK
socis/socis.csv: OK
$ cd biblio && printf '3,Carla\n' >> socis/socis.csv
```

<!-- prova: falla -->
```bash
$ cd biblio && sha256sum -c SHA256SUMS 2>&1
cataleg/llibres.csv: OK
socis/socis.csv: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
```

## 3.13 Tipus de còpies de seguretat

| Tipus | Què copia | Còpia | Restauració | Espai |
| --- | --- | --- | --- | --- |
| **Completa** | Tot | Lenta | Una sola còpia | Molt |
| **Diferencial** | El que ha canviat des de l'última **completa** | Cada dia més lenta | Completa + **última** diferencial | Mitjà |
| **Incremental** | El que ha canviat des de l'última còpia, del tipus que sigui | Ràpida | Completa + **totes** les incrementals, en ordre | Poc |
| **Sintètica** | El servidor de còpies fabrica una completa amb les incrementals | Ràpida per al client | Una sola | Mitjà |

**Exemple.** 200 GB, amb un 2 % de canvis al dia (4 GB, sempre fitxers diferents). Completa el diumenge i sis dies de còpies:

```text
completa cada dia    7 × 200                       = 1.400 GB
diferencial          200 + 4+8+12+16+20+24         =   284 GB     restaurar dissabte: 2 còpies
incremental          200 + 6 × 4                   =   224 GB     restaurar dissabte: 7 còpies
```

Amb `tar`, la incremental funciona amb un fitxer que recorda l'estat anterior:

<!-- prova -->
```bash
$ tar --create --file=diumenge.tar --listed-incremental=estat.snar biblio
$ printf '4,Dídac\n' >> biblio/socis/socis.csv && rm biblio/SHA256SUMS
$ tar --create --file=dilluns.tar --listed-incremental=estat.snar biblio
$ tar --list --file=dilluns.tar | grep -v '/$'
biblio/socis/socis.csv
$ stat -c '%n %s' diumenge.tar dilluns.tar
diumenge.tar 3010560
dilluns.tar 10240
```

I en restaurar en ordre, també desapareix el que s'havia esborrat:

<!-- prova -->
```bash
$ mkdir restaurat && for c in diumenge dilluns; do tar --extract --file=$c.tar --listed-incremental=/dev/null -C restaurat; done
$ diff -r biblio restaurat/biblio && echo 'Són iguals'
Són iguals
```

També es classifiquen per **què** es copia (fitxers, imatge del disc, aplicació), per **com** (en calent, amb una instantània, o en fred, amb el servei aturat) i per **on** (local, a la xarxa, fora).

## 3.14 Plans de còpies de seguretat. Programació de còpies de seguretat

### Dues preguntes abans de res

| | Pregunta | Exemple |
| --- | --- | --- |
| **RPO** (punt de recuperació) | Quanta feina ens podem permetre perdre? | 24 h → una còpia al dia. 1 h → cada hora |
| **RTO** (temps de recuperació) | Quant de temps podem estar aturats? | 4 h → la restauració sencera n'ha de trigar menys |

Les ha de contestar **l'organització**, no l'informàtic, perquè tenen un preu.

### La regla 3-2-1-1-0

**3** còpies de les dades, en **2** suports diferents, **1** fora de l'edifici, **1** desconnectada o que no es pugui modificar i **0** errors a l'última restauració de prova. Les dues últimes xifres responen al programari de segrest, que busca les còpies i les xifra també.

### Rotació

L'esquema més conegut és **avi-pare-fill**: es conserven, per exemple, 7 diàries, 4 setmanals i 12 mensuals. Dona marge per descobrir tard un problema sense guardar-ho tot.

### Què ha de dir un pla

| Punt | Exemple |
| --- | --- |
| Què es copia i què **no** | `/srv/dades` i bases de dades. Les memòries cau, no |
| Tipus i freqüència | Completa el diumenge, incremental cada nit |
| Hora i durada | 02:30, 40 minuts |
| On, i com s'hi arriba | Servidor de còpies, i un altre edifici |
| Quant de temps | 7 diàries, 4 setmanals, 12 mensuals |
| Xifratge i clau | Sí. La clau, **fora** de la còpia |
| Qui ho mira i com avisa | Correu cada matí si falla **o si no arriba** |
| Prova de restauració | El primer dilluns de mes |

Una còpia que falla en silenci és pitjor que no tenir-ne, perquè ens fa confiar. El sistema ha d'avisar també quan **no** es fa.

### Programar-la

| | Linux | Windows |
| --- | --- | --- |
| Rellotge | `cron` o temporitzadors de `systemd` | *Programador de tasques* |
| Recupera la tasca si estava apagat | `Persistent=true` | *Executar al més aviat possible* |
| Eines | `tar`, `rsync`, Borg, restic | Còpies de seguretat de Windows Server, `robocopy` |

## 3.15 Recuperació en cas de fallada del sistema

```text
 1. Aturar-se            què ha passat? s'hi està escrivint encara?
 2. Aïllar               si és un atac, desconnectar de la xarxa
 3. Decidir              reparar o restaurar? què diu el RTO?
 4. Recuperar            de menys a més: servei → sistema → màquina sencera
 5. Comprovar            amb qui ho fa servir, no només «ja engega»
 6. Escriure             causa, temps, què canviem perquè no torni a passar
```

| Avaria | Primera opció | Si no funciona |
| --- | --- | --- |
| Fitxer esborrat | Paperera, versions, instantània | Còpia de seguretat |
| Actualització dolenta | Desinstal·lar-la, nucli anterior | Instantània o punt de restauració |
| Arrencada trencada | Reparar-la des de la consola | Imatge del sistema |
| Disc trencat | RAID | Còpia sobre un disc nou |
| Programari de segrest | **Reinstal·lar** i restaurar dades d'abans de l'atac | — |
| Incendi, robatori | Còpia de fora i un altre equip | — |

L'ordre importa entre servidors: primer la xarxa i el DNS, després el domini, després l'emmagatzematge i les bases de dades, i al final les aplicacions. Aquest ordre ha d'estar **escrit i imprès**, perquè el dia que cal, la documentació del servidor no es pot llegir.

## 3.16 Discos d'arrencada. Discos de recuperació

| Suport | Per a què | Com es fa |
| --- | --- | --- |
| **D'instal·lació** | Instal·lar i també reparar | Imatge ISO + Rufus, `dd` o eina del fabricant |
| **Unitat de recuperació** de Windows | Obrir WinRE en un equip que no arrenca | *Crear una unitat de recuperació* (`RecoveryDrive.exe`) |
| **Sistema en viu** (*live*) | Arrencar un Linux sencer sense tocar el disc | Ubuntu Desktop, SystemRescue |
| **D'imatges** | Copiar i restaurar discos sencers | Clonezilla, Rescuezilla |

S'han de preparar **abans**, provar que arrenquen en els equips que tenim i etiquetar amb la data. Amb BitLocker, un disc de recuperació no serveix de res sense la **clau de recuperació** de 48 xifres.

## 3.17 Còpies de seguretat del sistema. Recuperació mitjançant consola. Punts de recuperació

### Punts de recuperació

| | Punt de restauració de Windows | Instantània de sistema |
| --- | --- | --- |
| Què guarda | Registre, controladors i fitxers de sistema | Tot el volum |
| Documents de l'usuari | **No** els toca | Sí, també tornen enrere |
| Qui el fa | Automàtic abans d'instal·lar certes coses, o `Checkpoint-Computer` | LVM, Btrfs, ZFS, l'hipervisor |
| On és | Al mateix disc | Al mateix disc |

Tots dos desfan canvis. Cap dels dos no sobreviu a un disc trencat.

### Recuperació per consola

**Linux**, des d'un suport en viu:

```bash
$ sudo mount /dev/sda2 /mnt && sudo mount /dev/sda1 /mnt/boot/efi
$ for d in dev proc sys run; do sudo mount --rbind /$d /mnt/$d; done
$ sudo chroot /mnt
# grub-install && update-grub
```

**Windows**, des de *Solucionar problemes → Símbol del sistema* de WinRE:

```batch
diskpart                         rem  list volume: quina lletra té Windows aquí?
sfc /scannow /offbootdir=C:\ /offwindir=C:\Windows
chkdsk C: /f
bcdboot C:\Windows /s S: /f UEFI
wbadmin get versions -backupTarget:E:
```

Dins de WinRE les **lletres canvien**: el Windows que a l'equip és `C:` aquí pot ser `D:`. Comprovar-ho és el primer pas.

### Estat del sistema

En un controlador de domini es copia l'**estat del sistema** (`wbadmin start systemstatebackup`): registre, arrencada, Active Directory i SYSVOL. Restaurar-lo té un mode propi, el de **restauració de serveis de directori** (DSRM), amb la seva contrasenya.

## 3.18 Creació i recuperació d'imatges de servidors

Una **imatge** és una còpia del disc sencer: sistema, programes, configuració i dades.

| | Imatge | Còpia de fitxers |
| --- | --- | --- |
| Restaurar la màquina sencera | Ràpid | Reinstal·lar i configurar abans |
| Recuperar un fitxer | Possible, menys còmode | Fàcil |
| Mida | Gran | Petita |
| Freqüència | Setmanal, o abans d'un canvi gros | Diària |

| Entorn | Eina |
| --- | --- |
| Físic | Clonezilla, *Còpies de seguretat de Windows Server* (recuperació completa) |
| Virtual | Còpies de l'hipervisor: Proxmox Backup Server, `VBoxManage export` |
| Desplegament | `DISM` i fitxers `.wim`, FOG |

Compte amb les imatges per **clonar**: dos servidors amb el mateix nom, la mateixa identitat i les mateixes claus SSH donen problemes estranys. Abans es generalitzen: **Sysprep** a Windows; a Linux, buidar `/etc/machine-id` i esborrar les claus d'amfitrió SSH.

Alternativa actual: no guardar la màquina, sinó **com es fa**. Amb la instal·lació automatitzada i la configuració en control de versions, es torna a crear i només cal restaurar les dades.

## 3.19 Quotes de disc. Nivells de quota i nivells d'advertència

Una **quota** limita l'espai que pot ocupar algú, perquè una persona no ompli el disc de tothom.

| Nivell | Què passa en arribar-hi | Linux | Windows (quota NTFS) | Windows Server (FSRM) |
| --- | --- | --- | --- | --- |
| **D'advertència** | Avisa o ho apunta. Es pot continuar | Límit **tou** (*soft*) | *Nivell d'advertència* | Llindars: 85 %, 95 %… |
| **De quota** | No es pot escriure més | Límit **dur** (*hard*) | *Límit*, si es marca denegar espai | Quota **estricta** |
| **Període de gràcia** | Dies per baixar del límit tou; passats, es torna dur | 7 dies per defecte | — | — |

| S'aplica a | Linux | NTFS | FSRM |
| --- | --- | --- | --- |
| Usuari | Sí | Sí, per volum | — |
| Grup | Sí | No | — |
| Carpeta | Sí, quota de **projecte** (ext4, XFS) | No | **Sí** |

A Linux també es pot limitar el nombre d'**inodes**, és a dir, de fitxers.

**Decidir la quota.** Si 40 persones comparteixen 500 GB, donar 12,5 GB a cadascuna és segur però malgasta espai. El més habitual és **sobreassignar**: 25 GB per persona, sabent que la mitjana en fa servir 8, i vigilar el volum. És la mateixa idea de les companyies aèries, amb el mateix risc.

## Complements

### Pla de recuperació de desastres

| Apartat | Contingut |
| --- | --- |
| Abast | Quins serveis, per ordre d'importància, amb RPO i RTO |
| Contactes | Qui decideix, qui executa, proveïdors, amb telèfons |
| Procediments | Un per servei, pas a pas, escrit perquè el pugui seguir una altra persona |
| Recursos | On són les còpies, les claus, les llicències i els suports |
| Proves | Data de l'última i què va fallar |

### Glossari

| Terme | Definició |
| --- | --- |
| **Inode** | Fitxa d'un fitxer: tot menys el nom i el contingut |
| **Scrub** | Lectura completa per detectar corrupció |
| **VSS** | Servei de Windows que congela un volum un instant per copiar-lo coherent |
| **Paritat** | Dada calculada que permet reconstruir-ne una de perduda |
| **RPO i RTO** | Dades que es poden perdre i temps que es pot estar aturat |

## Aprofundiment

### Disc ple i cap fitxer gran: dos casos

**Primer cas.** Un volum petit, un registre de 100 MB que un procés té obert, i algú que l'esborra per fer lloc:

```text title="S'esborra el registre i l'espai no torna"
$ df -h m                    184M  101M   70M  60%
$ rm m/registre.log
$ df -h m                    184M  101M   70M  60%     ← igual
$ du -sh m                   20K                       ← du no el troba
$ ls -l /proc/PID/fd         3 -> /tmp/l69/m/registre.log (deleted)
$ kill PID ; df -h m         184M   24K  170M   1%     ← ara sí
```

`rm` treu el **nom**; les dades s'alliberen quan no hi ha cap nom **ni cap procés** que les tingui obertes. Amb un registre actiu, el que toca és buidar-lo (`truncate -s 0 fitxer`) o reiniciar el servei, i que la rotació ho faci sola.

**Segon cas.** El mateix volum, creat amb pocs inodes, i molts fitxers buits:

```text title="No space left on device, amb un 1 % ocupat"
m/2006: No space left on device
$ df -h m                    184M   56K  170M   1%
$ df -i m                    2016  2016     0  100%
```

Davant d'un «no queda espai» s'han de mirar **les dues** xifres.

### Vint mil fitxers petits no són un de gran

Les mateixes dades, 20 MB, repartides de dues maneres:

| | 20.000 fitxers d'1 kB | Un fitxer de 20 MB |
| --- | --- | --- |
| Mida de les dades | 20 MB | 20 MB |
| Espai ocupat | **79 MB** | 20 MB |
| Copiar-los | 1,15 s | 0,008 s |

L'espai surt dels blocs: cada fitxer n'ocupa com a mínim un de 4 kB. El temps, d'obrir, crear i tancar vint mil vegades. És el motiu pel qual una còpia de «només 5 GB» pot durar hores, i per què convé empaquetar abans d'enviar per la xarxa.

### «Desat» vol dir al disc?

Per defecte, escriure deixa les dades a la memòria i el sistema les porta al disc més tard. Al laboratori, 2.000 escriptures de 4 kB:

| Manera | Velocitat aparent |
| --- | --- |
| Sense esperar el disc | 2.200 MB/s |
| Esperant-lo un cop, al final (`fsync`) | 777 MB/s |
| Esperant-lo a **cada** escriptura (`dsync`) | 25 MB/s |

La primera xifra mesura la memòria, no el disc. D'aquí surten tres conseqüències: una prova de velocitat sense sincronitzar no val res, un llapis s'ha de desmuntar, i les bases de dades, que esperen a cada transacció, necessiten discos amb bona **latència**.

### Quant costa reconstruir un RAID 5

Quatre discos de 20 TB. En falla un, i s'han de llegir **sencers** els altres tres.

- **Temps:** 20 TB a 150 MB/s, sense cap altra feina, són 37 hores. Amb usuaris treballant, dies.
- **Risc de lectura:** els fabricants donen una taxa d'errors irrecuperables, habitualment 1 per cada 10¹⁵ bits en discos de servidor i 1 per cada 10¹⁴ en alguns de domèstics.

<!-- prova -->
```bash
$ awk 'BEGIN {b=3*20e12*8; printf "hores: %.0f\n1 error/10^15 bits: %.0f %%\n1 error/10^14 bits: %.0f %%\n", 20e12/150e6/3600, 100*(1-exp(-b/1e15)), 100*(1-exp(-b/1e14))}'
hores: 37
1 error/10^15 bits: 38 %
1 error/10^14 bits: 99 %
```

És la probabilitat teòrica de trobar-hi **algun** error, amb la dada del full de característiques; a la pràctica els discos solen anar millor, i un error pot afectar un sol bloc. Però l'ordre de magnitud explica per què amb discos grans es tria RAID 6 o RAID 10, i per què es fa una lectura completa periòdica (*scrub*): més val trobar el sector dolent **abans** que falli un altre disc.

### Còpies que semblen completes i ocupen com una incremental

`rsync --link-dest` compara amb la còpia anterior. El que ha canviat ho copia; el que no, ho posa com a **enllaç dur** a la còpia vella.

```bash
$ rsync -a --delete --link-dest=../dilluns /srv/dades/ /copies/dimarts/
```

Tres dies de còpies d'un arbre de 400 fitxers i 39 MB, amb un parell de canvis diaris:

| | Mida aparent | Ocupa de debò |
| --- | --- | --- |
| Dilluns | 39 MB | 39 MB |
| Dimarts | 39 MB | Només el que ha canviat |
| Dimecres | 39 MB | Només el que ha canviat |
| **Les tres** | 117 MB | **40 MB** |

Cada directori es restaura sol, sense encadenar res. Té dos límits: un fitxer gran que canvia una mica es torna a copiar sencer, i com que un fitxer sense canvis és **el mateix inode** a totes les còpies, si es fa malbé, es fa malbé a totes.

Les eines com **restic** o **Borg** parteixen els fitxers en trossos, no en repeteixen cap i ho xifren tot. Sis còpies seguides del mateix arbre també han ocupat 40 MB. I hem fet una prova que s'hauria de fer sempre: canviar **un sol byte** del repositori.

```text
$ restic check --read-data
Fatal: repository contains errors
```

Sense `--read-data`, `check` revisa l'estructura però no rellegeix totes les dades. Una còpia que no es llegeix mai pot estar trencada fa mesos.

### Programar i saber quan s'executarà

Una expressió de calendari mal escrita no dona error: s'executa un altre dia. `systemd` permet preguntar-ho:

```text title="El primer dilluns de cada mes a les 9"
$ systemd-analyze calendar 'Mon *-*-1..7 09:00' --iterations=3
    Next elapse: Mon 2027-01-04 09:00:00 UTC
   Iteration #2: Mon 2027-02-01 09:00:00 UTC
   Iteration #3: Mon 2027-03-01 09:00:00 UTC
```

A `cron` aquesta tasca té trampa: `0 9 1-7 * 1` **no** és el primer dilluns, sinó els dies 1 a 7 **i també** tots els dilluns. Quan es posen dia del mes i dia de la setmana, en té prou que se'n compleixi un.

### `findmnt --verify` ajuda, però no ho veu tot

Hem escrit un `fstab` amb un UUID inexistent, un directori que no hi és i `defualts` en lloc de `defaults`:

```text
/srv/dades
   [E] unreachable on boot required source: UUID=0000-1111
/srv/tmp
   [E] unreachable on boot required target: No such file or directory
0 parse errors, 2 errors, 0 warnings
```

Ha trobat els dos primers errors i **no ha dit res** de l'opció mal escrita. Per això després ve `mount -a`: és la prova de debò.

### Diagnòstic ràpid

| Símptoma | Causa probable | Comprovació |
| --- | --- | --- |
| `No space left` amb espai lliure | Inodes esgotats | `df -i` |
| `df` i `du` no quadren | Fitxer esborrat i obert, o un muntatge que tapa dades | `lsof +L1` |
| El volum ha crescut i `df` no | Falta ampliar el sistema de fitxers | `resize2fs` o `xfs_growfs` |
| La còpia nocturna ha passat de 10 minuts a 3 hores | Molts fitxers petits nous, o disc degradat | Nombre de fitxers, `/proc/mdstat`, SMART |
| La còpia ha omplert `/` | El disc de còpies no estava muntat | `mountpoint -q` abans de copiar |
| El RAID fa mesos que està degradat | Ningú no rep l'avís | `mdadm --monitor --scan --oneshot --test` |

## Exercicis resolts

??? example "1. Tens vuit discos de 4 TB. Compara RAID 5, 6 i 10, i tria per a una base de dades i per a un arxiu de vídeo."
    | | Útil | Pot fallar | Escriptura petita |
    | --- | --- | --- | --- |
    | RAID 5 | 7 × 4 = 28 TB | 1 | 4 operacions |
    | RAID 6 | 6 × 4 = 24 TB | 2 | 6 operacions |
    | RAID 10 | 4 × 4 = 16 TB | 1 segur; fins a 4 si són de miralls diferents | 2 operacions |

    - **Base de dades:** RAID 10. Moltes escriptures petites, i reconstruir és copiar un sol disc.
    - **Arxiu de vídeo:** RAID 6. Lectures i escriptures grans i seguides, on la paritat gairebé no penalitza, i importa la capacitat.
    - **RAID 5** amb vuit discos no és bona idea: només en pot fallar un, i en reconstruir se n'han de llegir set.

??? example "2. Hi ha 2 TB de dades, un RTO de 4 hores i un RPO de 24. La xarxa cap al servidor de còpies és d'1 Gbit/s. Es compleix?"
    A 1 Gbit/s, en condicions bones, arriben uns 110 MB/s: 2.000.000 MB ÷ 110 = 18.180 s, **unes 5 hores**. L'RPO sí, amb una còpia diària. L'RTO **no**, i encara falta comptar el temps d'adonar-se'n, decidir i comprovar.

    Opcions, de menys a més cost:

    1. **Restaurar per ordre d'importància.** Potser l'activitat només necessita 200 GB per tornar a començar, i són 30 minuts.
    2. Una còpia recent en un disc local, a més de la de fora.
    3. Xarxa de 10 Gbit/s, si els discos la poden seguir.
    4. Una rèplica a punt.

    O renegociar l'RTO amb l'organització. El que no s'hi val és descobrir-ho el dia de l'avaria.

??? example "3. Completa el diumenge a les 2.00 i incrementals de dilluns a dissabte a les 2.00. Divendres a les 16.00 algú avisa que un full de càlcul és corrupte des de dimecres al migdia. Què restaures?"
    L'última versió bona és anterior a dimecres al migdia: la recull la incremental de **dimecres a les 2.00**, si aquell dia el fitxer havia canviat des de dimarts; si no, l'última que el contingui.

    1. **No** restaurar-ho tot: es perdria la feina de tothom de dimecres a divendres.
    2. Restaurar el fitxer en **un altre lloc**, a partir de la completa i de les incrementals fins a dimecres.
    3. Que l'usuari l'obri i digui si és bo.
    4. Desar-lo al costat del corrupte, que potser té dades aprofitables.

    La incremental de dijous **no** serveix: ja conté la versió corrupta. Si la retenció fos de dos dies, no hi hauria solució. Per això se'n guarden de diàries, setmanals i mensuals.

??? example "4. Un volum de 500 GB ocupa 410 GB. Fa 90 dies n'ocupava 335. Quan s'omple, i què proposes?"
    Creix (410 − 335) ÷ 90 = 0,83 GB al dia. En queden 90: **uns 108 dies**. Però el llindar útil és abans; per arribar al 90 % (450 GB) falten 40 GB, **48 dies**.

    Proposta: mirar **què** creix (`du` comparat amb el d'un mes enrere) abans de comprar res. Si són dades de debò, ampliar el volum lògic amb l'espai lliure del grup i demanar disc. Si són registres o còpies oblidades, corregir la rotació.

    La projecció és una recta, i la realitat no: en un centre educatiu, el setembre no s'assembla a l'agost. Es torna a calcular cada mes.

## Preguntes de repàs

??? question "Tens cinc discos de 2 TB en RAID 6. Quant espai útil hi ha i quants poden fallar?"
    5 − 2 = 3 discos útils: 6 TB. En poden fallar dos.

??? question "`df` diu que el disc és al 100 % però `du` només en troba la meitat. Què pot passar?"
    Un procés manté obert un fitxer esborrat, sovint un registre enorme. `lsof +L1` el troba, i en reiniciar el servei s'allibera l'espai.

??? question "Còpia completa el diumenge i incremental cada dia. Dijous es trenca el disc a les 12 h. Què restaures i què es perd?"
    La completa i les incrementals de dilluns, dimarts, dimecres i, si ja s'havia fet, la de la matinada de dijous, en ordre. Es perd el que s'ha fet des de l'última. Si falta la de dimarts, no es pot refer res posterior amb garanties.

??? question "Per què no s'ha de desfragmentar un SSD?"
    Perquè llegir trossos separats li costa el mateix, i cada escriptura el desgasta. Necessita TRIM.

??? question "Un usuari diu que ha superat l'advertència de quota i encara pot desar. És un error?"
    No. El límit tou només avisa, i dona uns dies de gràcia. El que no es pot superar és el dur.

## Criteris d'avaluació

| Criteri | Apartat |
| --- | --- |
| 3a Compara diversos sistemes de fitxers i analitza les diferències i avantatges d'implementació. | 3.1 |
| 3b Descriu l'estructura de directoris del sistema operatiu. | 3.4 |
| 3c Identifica els directoris contenidors dels fitxers de configuració del sistema (binaris, ordres i llibreries). | 3.4 |
| 3d Utilitza eines d'administració de discos per crear particions, unitats lògiques, volums simples i volums distribuïts. | 3.2, 3.8–3.10 |
| 3e* Implanta sistemes d'emmagatzematge redundant (RAID), i en prova la recuperació. | 3.11 |
| 3f* Implanta i automatitza plans de còpies de seguretat, amb restauració comprovada. | 3.13, 3.14 |
| 3g Administra quotes de disc. | 3.19 |
| 3h Documenta les operacions realitzades i els mètodes a seguir per la recuperació davant de desastres. | 3.15–3.18, Complements |
