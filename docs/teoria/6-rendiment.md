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
