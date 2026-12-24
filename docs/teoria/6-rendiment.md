# 6. Supervisió del rendiment del sistema

<!-- carpeta: biblioteca -->

!!! abstract "Resultat d'aprenentatge"
    **RA6.** Detecta problemes de rendiment monitorant el sistema amb les eines adequades i documentant el procediment.

    A la pràctica: [Guia del laboratori · A6](../a6-rendiment.md).

«Va lent» és una queixa, no un diagnòstic. Aquest bloc explica com es passa de l'una a l'altre: mesurar, comparar amb el que és normal i trobar **quin recurs** limita la resta.

## 6.1 Eines de monitoratge en temps real

Ensenyen què passa **ara**. Serveixen per quan el problema és viu.

| Recurs | Linux | Windows |
| --- | --- | --- |
| Visió general | `top`, `htop`, `btop` | Administrador de tasques |
| CPU | `mpstat -P ALL 2` | Monitor de recursos |
| Memòria | `free -h`, `vmstat 2` | Monitor de recursos |
| Disc | `iostat -x 2`, `iotop` | Monitor de recursos |
| Xarxa | `ss -s`, `iftop`, `nload` | Monitor de recursos, `Get-NetTCPConnection` |
| Un procés a fons | `pidstat -p PID 2`, `strace` | Process Explorer, Process Monitor (Sysinternals) |

### Què es mira de cada recurs

Una manera ordenada és el **mètode USE**: per a cada recurs, **ús** (quin percentatge), **saturació** (quanta feina fa cua) i **errors**.

| Recurs | Ús | Saturació | Errors |
| --- | --- | --- | --- |
| CPU | % ocupat | Cua de processos, càrrega | — |
| Memòria | % ocupat, disponible | Intercanvi amb el disc | Processos matats per falta de memòria (*OOM*) |
| Disc | % ocupat | Cua i latència | Registre del nucli, SMART |
| Xarxa | Mbit/s respecte al màxim | Paquets descartats | Errors de la interfície |

La **saturació** és el que nota la gent. Una CPU al 95 % fent còpies de nit no molesta ningú; un disc al 60 % amb una latència de 200 ms, sí.

### La càrrega de Linux

`uptime` dona tres números: la mitjana de processos que **corren o esperen** en 1, 5 i 15 minuts.

- Es compara amb el nombre de CPU (`nproc`). Una càrrega de 4 és el màxim just per a 4 CPU, i un problema per a 1.
- Inclou els processos que esperen el **disc**. Una càrrega alta amb la CPU tranquil·la apunta al disc.
- Els tres junts diuen la tendència: `8,1 3,0 1,2` està empitjorant; `1,2 3,0 8,1` ja ha passat.

### La memòria «plena»

A Linux és normal que quedi poca memòria **lliure**: el sistema fa servir la que sobra per recordar fitxers i la torna quan cal. El número que importa és la **disponible** (`available`).

## 6.2 Eines de monitoratge continuat

Desen mesures cada cert temps. Són l'única manera de respondre «què va passar ahir a les onze?» i de saber **què és normal**.

| | Linux | Windows |
| --- | --- | --- |
| En un equip | **`sar`** (paquet `sysstat`), una mostra cada 10 minuts | **Conjunts de recopiladors de dades** (Monitor de rendiment, `logman`) |
| De molts equips | Zabbix, Prometheus i Grafana, Netdata | Els mateixos, o Azure Monitor |

```bash
$ sar -u -s 10:00:00 -e 12:00:00 -f /var/log/sysstat/sa15     # CPU, el dia 15 al matí
$ sar -r                                                      # memòria, avui
```

### Comptadors i seguiment

| | Registre de **comptadors** | Registre de **seguiment** (*trace*) |
| --- | --- | --- |
| Desa | Un valor cada X segons | Cada esdeveniment, quan passa |
| Exemple | % de CPU cada 15 s | Cada lectura de disc, amb qui l'ha feta |
| Mida | Petita | Molt gran |
| S'activa | Sempre | Minuts, per investigar |
| Eines | `sar`, Monitor de rendiment | `perf`, `bpftrace` / ETW, Windows Performance Recorder |

### Cada quant

| Interval | Bo per a | Problema |
| --- | --- | --- |
| 1–5 s | Diagnòstic curt | Omple el disc |
| 15–60 s | Línia de base d'uns dies | — |
| 5–10 min | Historial de mesos | Amaga pics curts |

Un pic de 20 segons al 100 % desapareix en una mitjana de 10 minuts. Que el gràfic sigui pla no vol dir que no hagi passat res.

### Línia de base

La **línia de base** és el registre del sistema quan va **bé**: una setmana sencera, amb dilluns, tancament de mes i còpies nocturnes. Sense, qualsevol número és discutible: una cua de disc de 3, és molt? Depèn de si sempre és 3.

## 6.3 Eines d'anàlisi del rendiment

Mesurar no és analitzar. L'anàlisi busca el **coll d'ampolla**: el recurs que, si es millorés, faria anar més de pressa tota la resta.

| Símptoma | Sospitós | Confirmació |
| --- | --- | --- |
| CPU alta i cua més llarga que el nombre de CPU | CPU | Un procés la consumeix? O molts? |
| Poca memòria disponible i intercanvi constant (`si`, `so` a `vmstat`) | **Memòria**, encara que sembli el disc | Qui creix? |
| CPU ociosa amb espera de disc alta (`wa`) | Disc | Latència a `iostat` |
| Tot tranquil i l'usuari espera | Xarxa, base de dades o un altre servidor | Mesurar des del client |

El segon cas enganya molta gent: el disc treballa molt **perquè** falta memòria. Posar-hi un disc millor tractaria el símptoma.

**Exemple.** Mostres d'un matí a la biblioteca. Quan va anar lent, i per què?

<!-- prova -->
```bash
$ cat rendiment.csv
hora,cpu,espera_disc,mem_lliure_mb
09:00,12,1,2900
09:15,18,2,2750
09:30,25,3,2600
09:45,31,38,2550
10:00,29,44,2500
10:15,33,41,2480
10:30,22,4,2520
10:45,15,2,2610
$ awk -F, 'NR>1 && $3>20 {n++; if (!i) i=$1; f=$1} END {print n " mostres amb espera de disc alta, de " i " a " f}' rendiment.csv
3 mostres amb espera de disc alta, de 09:45 a 10:15
$ awk -F, 'NR>1 {if ($3>20) {a+=$2; na++} else {b+=$2; nb++}} END {printf "CPU: %.0f %% amb el problema, %.0f %% sense\n", a/na, b/nb}' rendiment.csv
CPU: 31 % amb el problema, 18 % sense
```

La CPU puja, però en queda gairebé un 70 % de lliure; la memòria tampoc no baixa. El que es dispara és l'espera de disc, entre tres quarts de deu i un quart d'onze. Pregunta següent: quina tasca comença a tres quarts de deu?

### Simulació

Provocar càrrega **controlada** permet saber fins on arriba un sistema abans que ho descobreixin els usuaris.

| Eina | Carrega |
| --- | --- |
| `stress-ng` | CPU, memòria, disc |
| `fio` | Disc, amb patrons realistes |
| `iperf3` | Xarxa, entre dos equips |
| `diskspd` | Disc, a Windows |
| `ab`, `k6` | Un servei web |

| Prova | Pregunta |
| --- | --- |
| De **càrrega** | Aguanta el que esperem? |
| D'**estrès** | On es trenca, i com? |
| De **durada** | I al cap de dos dies? (fuites de memòria) |
| De **canvi** | Amb el doble de memòria, millora? |

Es canvia **una sola cosa** cada vegada, es repeteix la mesura i s'apunta. Mai en producció ni en equips d'altri sense permís.

## 6.4 Registre de successos

Un **succés** (*event*) és alguna cosa que ha passat i que el sistema apunta: qui, què, quan i amb quin resultat.

| | Linux | Windows |
| --- | --- | --- |
| On | *Journal* de `systemd` i fitxers de `/var/log` | Fitxers `.evtx` |
| Eina | `journalctl` | Visor d'esdeveniments, `Get-WinEvent` |
| Format | Camps, o text | XML amb camps |

### Registres de Windows

| Registre | Contingut |
| --- | --- |
| **Sistema** | Serveis, controladors, arrencades |
| **Aplicació** | Programes |
| **Seguretat** | Auditoria: inicis de sessió, accessos |
| **Instal·lació** | Actualitzacions i rols |
| *Aplicacions i serveis* | Un registre per component: PowerShell, DNS, directives de grup… |

### Tipus i gravetat

| Windows | Linux (syslog) | Vol dir |
| --- | --- | --- |
| **Crític** | 0–2: `emerg`, `alert`, `crit` | El sistema no pot continuar |
| **Error** | 3: `err` | Alguna cosa ha fallat |
| **Advertència** | 4: `warning` | Pot fallar aviat |
| **Informació** | 5–6: `notice`, `info` | Ha anat bé |
| **Detall** | 7: `debug` | Per desenvolupar |
| **Auditoria correcta** o **amb error** | — | Només al registre de seguretat |

Hi ha errors que surten sempre i no volen dir res. Per això també cal una línia de base dels registres.

### Successos que convé conèixer

| Id. de Windows | Què és |
| --- | --- |
| 41 (Kernel-Power) | S'ha reiniciat sense aturar-se bé |
| 1074 | Algú ha ordenat reiniciar, i per què |
| 6005 i 6006 | Inici i aturada del registre: serveixen per saber quan va arrencar |
| 7031 i 7034 | Un servei ha caigut |
| 7 (disk) i 55 (Ntfs) | Bloc defectuós, sistema de fitxers malmès |

## 6.5 Monitoratge de successos

Milers de línies no les llegeix ningú: es **filtren**, es **subscriuen** o es converteixen en **alertes**.

```bash title="Linux"
$ journalctl -p err -b                                 # errors des de l'última arrencada
$ journalctl -u nginx --since "2 hours ago"            # un servei
$ journalctl -k -g 'I/O error'                         # el nucli, amb un text
$ journalctl -f                                        # en directe
```

```powershell title="Windows"
Get-WinEvent -FilterHashtable @{ LogName='System'; Level=1,2; StartTime=(Get-Date).AddDays(-1) } |
    Group-Object ProviderName, Id | Sort-Object Count -Descending
```

A Windows, `-FilterHashtable` filtra **al servei de registre** i és molt més ràpid que portar-ho tot i filtrar amb `Where-Object`.

### Centralitzar

| Sistema | Com |
| --- | --- |
| Linux | `rsyslog` o `systemd-journal-remote` |
| Windows | **Reenviament d'esdeveniments** (WEF) a un recopilador |
| Tot junt | Graylog, Splunk, Wazuh, Elastic |

Té tres avantatges: un sol lloc on buscar, poder relacionar successos de diversos equips, i que qui ataca un equip no en pugui esborrar el rastre.

### Alertes

Una bona **alerta** es dispara quan algú ha de fer alguna cosa, i diu què.

| Dolenta | Bona |
| --- | --- |
| CPU > 80 % | CPU > 90 % **durant 15 minuts** en horari laboral |
| Disc > 80 % | Al ritme actual, s'omple en **menys de 7 dies** |
| Hi ha un error al registre | El servei de préstec no respon fa 2 minuts |

Si en sonen vint al dia i cap no és important, al cap d'una setmana ningú no les mira: és la **fatiga d'alertes**. Es treuen les que mai no han provocat cap acció.

| | Linux | Windows |
| --- | --- | --- |
| Alerta local | Un guió amb un temporitzador | *Alerta de comptador de rendiment*; tasca vinculada a un esdeveniment |

## 6.6 Gestió d'aplicacions, processos i subprocessos

| Concepte | Què és |
| --- | --- |
| **Programa** | Un fitxer al disc |
| **Procés** | Un programa en execució, amb la seva memòria i un número (PID) |
| **Subprocés** o **fil** (*thread*) | Una línia d'execució dins d'un procés. Comparteix memòria amb els altres fils |
| **Procés pare** i **fill** | Qui l'ha engegat (PPID) i qui ha engegat |

Els fils són més lleugers, però un que falla pot fer caure tot el procés. Per això els navegadors fan servir un procés per a cada lloc.

### Estats

```text
              ┌────────────── s'acaba el torn ◄───────────┐
              ▼                                           │
 nou ──► preparat ────────── li toca ──────────────► executant-se ──► acabat ──► (zombi)
              ▲                                           │
              └── arriba la dada ◄── bloquejat ◄── espera una dada
```

| Lletra a `ps` | Estat |
| --- | --- |
| `R` | Corrent o preparat |
| `S` | Dormint: espera, i es pot despertar |
| `D` | Espera el disc. No es pot matar |
| `T` | Aturat |
| `Z` | **Zombi**: ha acabat i el pare no n'ha recollit el resultat. No gasta memòria, però en grans quantitats delata un programa mal fet |

### Actuar

| Tasca | Linux | Windows |
| --- | --- | --- |
| Llistar | `ps aux`, `ps -ef --forest` | `Get-Process`, `tasklist /svc` |
| Acabar bé | `kill PID` (senyal TERM) | `Stop-Process -Id` és forçat; `taskkill /PID` sense `/F` ho demana |
| Acabar per força | `kill -9 PID` (KILL) | `taskkill /F /PID` |
| Prioritat | `nice`, `renice` (de −20 a 19: com més alt, menys prioritat) | Detalls → *Establir prioritat* |
| Limitar | `CPUQuota=`, `MemoryMax=` a la unitat de `systemd` | Objectes de treball (*job objects*) |

`kill` demana al programa que acabi, i li dona temps de desar. `kill -9` el talla en sec i pot deixar fitxers a mitges: és l'últim recurs. Sigui com sigui, reiniciar un servei **sense mirar el registre** esborra les proves.

## 6.7 Monitoratge d'aplicacions i processos

Que el procés existeixi no vol dir que el servei funcioni. Hi ha tres nivells:

| Nivell | Pregunta | Exemple |
| --- | --- | --- |
| **Procés** | És en marxa? | `systemctl is-active nginx` |
| **Port** | Accepta connexions? | `nc -z localhost 443` |
| **Funció** | Fa el que ha de fer? | Demanar una pàgina i comprovar-hi un text |

Només el tercer respon el que interessa a l'usuari.

De cada aplicació interessa: **temps de resposta**, **peticions** per segon, **errors** i com de prop és del límit. I de cada procés, sobretot la **tendència** de memòria: si puja cada dia i no baixa mai, és una fuita.

| Què vull saber | Linux | Windows |
| --- | --- | --- |
| Memòria i CPU d'un servei sencer | `systemctl status`, `systemd-cgtop` | `Get-Process`, comptador *Procés* |
| Quins fitxers té oberts | `lsof -p PID` | `handle.exe` (Sysinternals) |
| Quines connexions té | `ss -tnp` | `Get-NetTCPConnection -OwningProcess PID` |
| Quin programa és de debò | `ls -l /proc/PID/exe` | Ruta i signatura a Process Explorer |

Un procés amb nom conegut des d'una **ruta estranya** (`svchost.exe` a `C:\Users`) no és un problema de rendiment: és un problema de seguretat.

## Complements

### Un mètode per a cada queixa

1. **Concretar**: què, qui, des de quan, sempre o a estones, què ha canviat.
2. **Mirar els quatre recursos**, en un minut.
3. **Comparar** amb la línia de base.
4. **Hipòtesi**, i una prova que la pugui desmentir.
5. **Un canvi**, i tornar a mesurar.
6. **Escriure-ho**, també si no era el que semblava.

### Informe de rendiment

| Apartat | Exemple |
| --- | --- |
| Símptoma | El catàleg triga 12 s, de 9.45 a 10.15 |
| Mesures | Espera de disc del 41 %, contra un 2 % habitual |
| Causa | La còpia programada a les 9.45 |
| Acció | Moure-la a les 2.30 |
| Resultat | 0,8 s; espera de disc, 2 % |

### Glossari

| Terme | Definició |
| --- | --- |
| **Coll d'ampolla** | Recurs que limita el conjunt |
| **Latència** | Temps que triga una operació |
| **Cabal** | Feina feta per unitat de temps |
| **OOM** | Situació en què Linux mata un procés per falta de memòria |
| **ETW** | Sistema de seguiment d'esdeveniments de Windows |

## Aprofundiment

### La càrrega arriba tard

En una màquina de 2 CPU hem engegat 6 processos que no paren de calcular:

| Moment | Càrrega (1, 5 i 15 min) |
| --- | --- |
| Abans | 0,27 · 0,32 · 0,19 |
| 70 segons després | 4,22 · 1,51 · 0,62 |

Hi ha 6 processos que volen CPU des del primer segon, i al cap de més d'un minut la càrrega encara diu 4,22. És una **mitjana amortida**: tendeix a 6, però hi arriba a poc a poc, i en acabar també baixa a poc a poc. Per saber què passa **ara**, la columna `r` de `vmstat 1` ja diu 6.

Els tres números junts expliquen la història: una càrrega que puja (el d'1 minut és el més gran) i que fa poc que ha començat.

### La memòria cau, amb números

Es llegeix un fitxer d'1,5 GB dues vegades:

| | Lliure | Memòria cau | **Disponible** | Temps de lectura |
| --- | --- | --- | --- | --- |
| Abans | 6.825 MB | 382 MB | 6.834 MB | |
| Primera lectura | 5.403 MB | 1.813 MB | 6.843 MB | 0,91 s, del disc |
| Segona lectura | | | | **0,21 s**, de la memòria |

La memòria **lliure** ha baixat 1,4 GB i la **disponible** no s'ha mogut. Un monitor que avisi per memòria lliure sonaria cada nit, amb la còpia de seguretat, sense cap motiu.

També té una conseqüència per a qui mesura: la segona prova sempre surt millor. Abans de comparar dos discos o dues configuracions, s'ha de partir del mateix estat.

### La mitjana amaga els que esperen

Mil peticions a un catàleg: 970 responen en uns 120 ms i 30 en uns 4 segons.

| Mesura | Valor | Què diu |
| --- | --- | --- |
| Mitjana | 235 ms | Un temps que **no ha tingut ningú** |
| Mediana | 122 ms | L'experiència normal |
| Percentil 95 | 163 ms | Encara sembla que tot va bé |
| **Percentil 99** | **4.074 ms** | Hi ha gent esperant 4 segons |

Si una persona fa 50 consultes al dia, gairebé segur que en troba alguna de lenta. Per això els temps de resposta es donen amb **percentils**, i es diu quin.

Amb la CPU passa el mateix. Un pic de 20 segons al 100 % dins d'un interval de 10 minuts al 5 %:

<!-- prova -->
```bash
$ awk 'BEGIN {printf "%.1f %%\n", (20*100 + 580*5) / 600}'
8.2 %
```

### Per què al 90 % tot s'enfonsa

Mentre un recurs té marge, la feina no s'espera gaire. En acostar-se al límit, la cua creix molt més de pressa que l'ús. Amb un model senzill de cues, si una operació triga 10 ms:

<!-- prova -->
```bash
$ awk 'BEGIN {for (i = split("50 80 90 95 99", u); i > 0; i--) t = sprintf("ús del %d %%: %.0f ms\n", u[i], 10 / (1 - u[i]/100)) t; printf "%s", t}'
ús del 50 %: 20 ms
ús del 80 %: 50 ms
ús del 90 %: 100 ms
ús del 95 %: 200 ms
ús del 99 %: 1000 ms
```

Passar del 50 al 80 % es nota poc. Del 90 al 95 %, es **dobla** l'espera. La realitat no segueix la fórmula exactament, però la forma de la corba sí: per això es planifica l'ampliació amb el 70 o el 80 %, i no quan ja és ple.

### Prioritat no és velocitat

Dos processos iguals, forçats a compartir **la mateixa** CPU durant 5 segons, un amb `nice 0` i l'altre amb `nice 15`:

| Prioritat | Voltes fetes |
| --- | --- |
| `nice 0` | 47,4 milions |
| `nice 15` | 3,6 milions |

El primer ha fet unes 13 vegades més feina. Però si la CPU està lliure, el de `nice 15` va **igual de ràpid**: només cedeix quan hi ha competència. És ideal per a una còpia o un informe pesat. I per al disc no serveix: la prioritat d'entrada i sortida es demana a part, amb `ionice`.

### Demanar o tallar

Un programa que desa la feina quan li demanen que acabi:

<!-- fitxer: desa.sh -->
```bash title="desa.sh"
trap 'echo desat > estat.txt; exit 0' TERM
echo pendent > estat.txt
while :; do sleep 0.1; done
```

<!-- prova -->
```bash
$ bash desa.sh & p=$!; sleep 0.5; kill "$p"; wait "$p"; cat estat.txt
desat
$ (bash desa.sh & p=$!; sleep 0.5; kill -9 "$p"; wait "$p") 2> /dev/null; cat estat.txt
pendent
```

Amb `kill -9` el programa ni se n'assabenta: el nucli l'elimina. Per això `systemctl stop` envia primer TERM, espera (90 segons per defecte) i només després envia KILL.

Un **zombi**, en canvi, no es pot matar ni amb `-9`, perquè ja és mort. Al laboratori ocupava 0 kB i ha continuat en estat `Z` després del `kill -9`. Ha desaparegut quan el **pare** n'ha recollit el resultat: si n'hi ha molts, el programa que s'ha de reiniciar és el pare.

### Diagnòstic ràpid

| Símptoma | Causa probable | Comprovació |
| --- | --- | --- |
| Càrrega alta i CPU ociosa | Processos esperant el disc o un NFS que no respon | `ps -eo state,pid,cmd`, buscant-hi la `D` |
| Tot va lent cada dia a la mateixa hora | Tasca programada | `systemctl list-timers`, Programador de tasques |
| Un servei es reinicia sol | OOM | `journalctl -k -g 'Out of memory'` |
| La memòria del servei puja cada dia | Fuita | Gràfic d'una setmana, no una mostra |
| Màquina virtual lenta sense motiu | L'amfitrió va just | Columna `st` a `vmstat` |
| Ràpid al servidor i lent al client | Xarxa o DNS | Mesurar des del client |

## Exercicis resolts

??? example "1. En un servidor amb 4 CPU, `vmstat 5` dona això. Quin és el coll d'ampolla?"
    ```text
     r  b   swpd   free   buff  cache   si   so    bi    bo   us sy id wa
     1  6 3145728  98304   2048  61440 4200 3900  4800  4100    9  6 12 73
     2  7 3170304  91000   1980  60100 4500 4300  5100  4400   10  7 10 73
    ```

    La columna `wa` (73 %) crida l'atenció i fa pensar en el disc. Però `si` i `so` no són zero: el sistema porta i treu **memòria d'intercanvi** sense parar, hi ha 3 GB a l'intercanvi i la memòria cau és mínima (60 MB).

    El coll d'ampolla és la **memòria**. El disc treballa perquè en falta. CPU: només 1 o 2 processos preparats per a 4 CPU, no és el problema.

    Següent pas: `ps aux --sort=-rss | head`, i veure si el que més ocupa ha crescut o sempre ha estat així. Posar un disc més ràpid milloraria el símptoma i deixaria la causa.

??? example "2. Amb aquestes mostres, calcula la mitjana i el percentil 90, i digues si es compleix «el 90 % de les consultes, per sota de 500 ms»."
    <!-- fitxer: temps.txt -->
    ```text title="temps.txt (ms)"
    120
    95
    130
    110
    2300
    105
    140
    100
    125
    115
    ```

    <!-- prova -->
    ```bash
    $ awk '{s += $1} END {print "mitjana:", s / NR}' temps.txt
    mitjana: 334
    $ sort -n temps.txt | awk '{v[NR] = $1} END {i = int(0.9 * NR + 0.999); print "p90:", v[i]}'
    p90: 140
    ```

    L'objectiu **es compleix**: el p90 és 140 ms. La mitjana, 334 ms, no descriu ni les nou consultes bones ni la dolenta. Amb deu mostres, però, el percentil és molt poc fiable: n'hi ha prou amb una altra consulta lenta perquè passi a 2.300 ms. Cal
    recollir-ne centenars, i en hores diferents.

??? example "3. Reescriu aquestes tres alertes: «CPU > 70 %», «hi ha errors al registre», «el servidor no respon al ping»."
    | Alerta nova | Per què | Què s'hi ha de fer |
    | --- | --- | --- |
    | El p95 del catàleg passa d'1 s durant 10 minuts, en horari d'obertura | Mesura el que nota l'usuari; la CPU al 70 % pot ser normal | Mirar els quatre recursos, començant pel disc |
    | Més de 20 errors del servei de préstec en 5 minuts | Un error aïllat no és una avaria | Registre del servei; reinici segons el protocol |
    | La consulta de prova del catàleg falla 3 cops seguits | El `ping` pot anar bé amb el servei caigut, i pot estar bloquejat amb el servei bo | Comprovar servei, port i base de dades |

    Totes tenen **durada** (no salten per un pic), **context** (quan) i **acció**. Si en una no se sap què posar a l'última columna, no ha de ser una alerta: que sigui un gràfic.

??? example "4. Es proposa doblar la memòria del servidor del catàleg perquè va lent. Què demanes abans de signar la compra?"
    1. **Mesures**, no impressions: memòria disponible i intercanvi durant una setmana, amb les hores en què la gent es queixa.
    2. **La línia de base**: com estava quan anava bé? Què ha canviat des de llavors?
    3. **Una prova.** En una màquina virtual, doblar la memòria un matí i repetir la mateixa mesura.
    4. **Un criteri d'èxit** escrit abans: «el p95 ha de baixar d'1,2 s a menys de 0,5 s».

    Amb les dades de [6.3](#63-eines-danalisi-del-rendiment), la resposta seria que **no**: la memòria lliure no baixa gairebé, i el que es dispara és l'espera de disc entre les 9.45 i les 10.15. Canviar l'hora d'una tasca surt gratis.

## Preguntes de repàs

??? question "Un servidor amb 8 CPU té una càrrega de 9 i la CPU al 10 %. Què passa?"
    La majoria de processos no corren: esperen el disc. S'ha de mirar la latència i qui hi escriu.

??? question "`free` diu 200 MB lliures i 6 GB disponibles. Cal ampliar la memòria?"
    No. El sistema fa servir la que sobra com a memòria cau i la tornarà quan calgui.

??? question "Quina diferència hi ha entre un registre de comptadors i un de seguiment?"
    El de comptadors desa valors a intervals fixos i es pot tenir sempre actiu. El de seguiment desa cada esdeveniment, amb molt de detall, i s'activa poca estona.

??? question "Per què `kill -9` és l'últim recurs?"
    Perquè no deixa que el programa desi ni tanqui res. Primer es demana amb `kill` i s'espera.

??? question "El monitor diu que el procés del web és actiu i els usuaris veuen un error. Què falla en el monitoratge?"
    Que només comprova el procés. Ha de comprovar la funció: demanar una pàgina i mirar la resposta.

## Criteris d'avaluació

| Criteri | Apartat |
| --- | --- |
| 6a Identifica els objectes monitorables en un sistema informàtic. | 6.1 |
| 6b Identifica els tipus de successos. | 6.4 |
| 6c Utilitza eines de monitoratge en temps real. | 6.1, 6.6 |
| 6d Monitora el rendiment mitjançant registres de comptador i de seguiment del sistema. | 6.2 |
| 6e Planifica i configura alertes de rendiment. | 6.5 |
| 6f Interpreta els registres de rendiment emmagatzemats. | 6.2, 6.3 |
| 6g Analitza el sistema mitjançant tècniques de simulació per optimitzar-ne el rendiment. | 6.3 |
| 6h Elabora documentació de suport i incidències. | Complements |
