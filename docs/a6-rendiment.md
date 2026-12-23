# A6 · Vigilar el rendiment

<!-- carpeta: rendiment -->

> **RA6.** Detecta problemes de rendiment monitorant el sistema amb les eines adequades i documentant el procediment.

!!! tip "Teoria general"
    La teoria completa, amb els títols del currículum, és a [6. Supervisió del rendiment del sistema](teoria/6-rendiment.md).

!!! abstract "A6 · Vigilar el rendiment (12 h, setmanes 25–27)"
    - **Pt6** Línia de base de les dues màquines, alertes que es disparen quan toca, i un coll d'ampolla trobat sense saber quin era.
    - **Q6** Qüestionari i prova **Pe3** (setmana 27, RA5 i RA6).

## 1. Què és normal

Abans de provocar res, mesura en repòs. Omple una columna per màquina:

| Mesura | `srv01` | `dc01` |
| --- | --- | --- |
| CPU ocupada | `vmstat 2 5` (`us`+`sy`) | Administrador de tasques |
| Càrrega i nombre de CPU | `uptime`, `nproc` | *Longitud de la cua del processador* |
| Memòria **disponible** | `free -m` | `\Memory\Available MBytes` |
| Latència de disc | `iostat -x 2 3` (`r_await`, `w_await`) | *Mitjana de segons de disc/transferència* |
| Processos | `ps aux | wc -l` | `(Get-Process).Count` |

La primera línia de `vmstat` i `iostat` és la mitjana **des que va arrencar**: no la facis servir.

## 2. Línia de base

=== "srv01"

    ```bash
    $ sudo apt install sysstat
    $ systemctl list-timers 'sysstat*'
    $ sar -u              # CPU d'avui, una mostra cada 10 minuts
    $ sar -r              # memòria
    $ sar -d -p           # discos
    ```

    A Ubuntu 26.04 recull dades des del primer moment. En versions anteriors calia posar `ENABLED="true"` a `/etc/default/sysstat`.

=== "dc01"

    <!-- exemple: Linia-Base.ps1 -->
    ```powershell title="Linia-Base.ps1"
    #Requires -RunAsAdministrator
    <#
    .SYNOPSIS
        Crea un conjunt de recopiladors que desa una mostra cada 15 segons, per tenir una línia de base.
    .EXAMPLE
        .\Linia-Base.ps1; logman start LiniaBase; logman stop LiniaBase
    #>
    [CmdletBinding()]
    param([string]$Desti = 'C:\PerfLogs\LiniaBase')
    $ErrorActionPreference = 'Stop'

    # Els comptadors canvien de nom amb l'idioma de Windows. Aquests són els noms en anglès.
    $comptadors = @(
        '\Processor Information(_Total)\% Processor Time'
        '\System\Processor Queue Length'
        '\Memory\Available MBytes'
        '\Memory\Pages/sec'
        '\PhysicalDisk(_Total)\Avg. Disk sec/Transfer'
        '\PhysicalDisk(_Total)\Current Disk Queue Length'
        '\Network Interface(*)\Bytes Total/sec'
    )
    $llista = Join-Path $env:TEMP 'comptadors.txt'
    Set-Content -Path $llista -Value $comptadors
    logman.exe create counter LiniaBase -cf $llista -si 15 -f bincirc -max 100 -o $Desti
    if ($LASTEXITCODE) { throw 'logman no ha pogut crear el conjunt.' }
    ```

    ```powershell
    .\Linia-Base.ps1
    logman start LiniaBase
    logman query LiniaBase
    ```

    Si el Windows no és en anglès, els comptadors tenen un altre nom: `typeperf -q` els llista.

Deixa-ho córrer **durant tota l'activitat**. El fitxer `.blg` s'obre amb el Monitor de rendiment, i `relog fitxer.blg -f csv -o dades.csv` el passa a CSV.

## 3. Successos

```bash title="srv01"
$ journalctl -p warning -b --no-pager | tail -20
$ journalctl -u ssh --since today
$ journalctl --list-boots | tail -3
$ systemctl --failed
```

```powershell title="dc01"
Get-WinEvent -FilterHashtable @{ LogName='System','Application'; Level=1,2; StartTime=(Get-Date).AddDays(-7) } |
    Group-Object ProviderName, Id | Sort-Object Count -Descending | Select-Object -First 10 Count, Name
Get-WinEvent -FilterHashtable @{ LogName='System'; Id=1074,6005,6006,41 } | Select-Object -First 5 TimeCreated, Id, Message
```

Tria **dos** errors de cada màquina, busca què volen dir a la documentació del fabricant i decideix: s'ha de fer alguna cosa, o és soroll? Justifica-ho.

Crea també una **vista personalitzada** al Visor d'esdeveniments amb els inicis de sessió erronis i els serveis caiguts.

## 4. Alertes

<!-- exemple: vigila.sh -->
```bash title="vigila.sh"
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
```

```bash
$ ./vigila.sh
Tot dins dels llindars.
$ DISC_MAX=5 ./vigila.sh; echo "Codi: $?"
ALERTA: disc: / al 22%
Codi: 1
```

Una alerta s'ha de **provar** baixant el llindar. Posa-la en marxa cada cinc minuts:

```bash
$ sudo install -m 755 vigila.sh /usr/local/sbin/
$ sudo cp vigila.{service,timer} /etc/systemd/system/ && sudo systemctl daemon-reload
$ sudo systemctl enable --now vigila.timer
$ journalctl -t vigila --since today
```

A `dc01`, al Monitor de rendiment: *Conjunts de recopiladors de dades → Definit per l'usuari → Nou → Alerta de comptador*. Espai lliure de `D:` per sota del 15 %, que escrigui al registre d'esdeveniments.

Per a cada alerta, escriu **què ha de fer** qui la rebi. Si no ho saps, treu-la.

!!! question "Ampliació"
    `vigila.sh` avisa cada cinc minuts mentre dura el problema. Fes que avisi només quan **comença** i quan **s'acaba**.

## 5. Processos

```bash
$ ps -eo pid,ppid,user,stat,%cpu,%mem,etime,comm --sort=-%cpu | head
$ pstree -p | head -20
$ ps -eLf | wc -l            # fils, no processos
$ systemd-cgtop -n 1
```

1. Quin procés té el PID 1, i de qui és fill el teu `bash`?
2. Quants fils té `lsass.exe` a `dc01`? I `systemd-journald` a `srv01`?
3. Troba la ruta i la signatura de tres processos `svchost.exe` amb Process Explorer.

## 6. Trobar el coll d'ampolla

En parelles. Un executa **una** d'aquestes càrregues a `srv01` sense dir quina, i l'altre l'ha de descobrir només mirant:

```bash title="La persona que amaga"
$ sudo apt install stress-ng fio
$ stress-ng --cpu 4 --timeout 120                                     # A
$ stress-ng --vm 1 --vm-bytes 90% --vm-keep --timeout 120             # B
$ fio --name=c --directory=/var/tmp --rw=randwrite --bs=4k --size=200M --fsync=1 --runtime=120 --time_based    # C
```

Així es veuen dues d'elles en un servidor amb 2 CPU:

```text title="vmstat 1"
procs -----------memory---------- ---swap-- -----io---- -system-- -------cpu-------
 r  b   swpd   free   buff  cache   si   so    bi    bo   in   cs us sy id wa st gu
 4  0      0 572264  40600 1458336    0    0     0     0 2024 1008 99  1  0  0  0  0
 0  1      0 573688  55956 1472484    0    0     0  7752 5558 6686  2 31 50 16  0  0
```

- **Primera fila:** `r` és 4 amb només 2 CPU, i `us` és al 99 %. Falta processador.
- **Segona fila:** `r` és 0, però hi ha un procés bloquejat (`b`), escriptures constants (`bo`) i espera (`wa`). És el disc.

Com seria la fila de la càrrega **B**? Pista: `si` i `so`.

El nucli també ho diu directament, amb la **pressió** (PSI): el percentatge de temps que algú ha estat esperant un recurs.

```bash
$ cat /proc/pressure/{cpu,memory,io}
some avg10=12.41 avg60=3.84 avg300=1.04 total=7472834
```

### Millorar i demostrar-ho

Tria una de les tres i prova **un** canvi: una CPU més, 1 GB més de RAM o un límit al procés que molesta. Repeteix la mateixa prova tres vegades abans i tres després.

| | Abans (mitjana de 3) | Després (mitjana de 3) | Diferència |
| --- | --- | --- | --- |
| Operacions per segon | | | |
| Latència | | | |

Si la diferència és més petita que la que hi ha entre dues repeticions, no has demostrat res.

## 7. Lliurament

**Pt6:** taula de repòs; línia de base de tres dies com a mínim, amb un gràfic comentat de cada màquina; quatre successos investigats; dues alertes, provades i amb l'acció associada; informe del coll d'ampolla (símptoma, mesures, causa, acció, resultat);
i registre de canvis.

## Autoavaluació

??? question "`%util` del disc és al 50 % i l'usuari es queixa. Pot ser el disc?"
    Sí. `%util` diu el temps que ha estat ocupat, no si arriba al límit. S'ha de mirar la latència (`await`) i la cua.

??? question "La línia de base és d'un diumenge a la tarda. Serveix?"
    Per a poc: no s'hi veu cap dia de feina. Cal, com a mínim, una setmana sencera.

??? question "Per què `vigila.service` té `SuccessExitStatus=1`?"
    Perquè 1 vol dir «hi ha alertes», no que el guió hagi fallat. Si no, el servei constaria com a caigut i el mateix guió n'avisaria.

## Criteris d'avaluació treballats

| Criteri | Apartat |
| --- | --- |
| 6a Identifica els objectes monitorables en un sistema informàtic. | 1 |
| 6b Identifica els tipus de successos. | 3 |
| 6c Utilitza eines de monitoratge en temps real. | 1, 5, 6 |
| 6d Monitora el rendiment mitjançant registres de comptador i de seguiment del sistema. | 2 |
| 6e Planifica i configura alertes de rendiment. | 4 |
| 6f Interpreta els registres de rendiment emmagatzemats. | 2, 7 |
| 6g Analitza el sistema mitjançant tècniques de simulació per optimitzar-ne el rendiment. | 6 |
| 6h Elabora documentació de suport i incidències. | 7 |
