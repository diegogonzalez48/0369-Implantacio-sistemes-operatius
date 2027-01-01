# 7. Directives de seguretat i auditories

<!-- carpeta: biblioteca -->

!!! abstract "Resultat d'aprenentatge"
    **RA7.** Audita la utilització i l'accés a recursos, identificant i respectant les necessitats de seguretat del sistema.

    A la pràctica: [Guia del laboratori · A7](../a7-auditar.md).

Els permisos diuen què **es pot** fer. L'auditoria diu què **s'ha fet**, o què s'ha intentat.

## 7.1 Requisits de seguretat del sistema i de les dades

| Propietat | Vol dir | Es perd quan… |
| --- | --- | --- |
| **Confidencialitat** | Només ho veu qui ha de veure-ho | Una carpeta de nòmines és oberta a tothom |
| **Integritat** | Ningú no ho canvia sense permís | Es modifica una factura |
| **Disponibilitat** | Hi és quan cal | Cau el servidor |
| **Autenticitat** | Se sap qui és qui | Comptes compartits |
| **Traçabilitat** | Se sap qui ha fet què | No hi ha registres |

### Classificar abans de protegir

| Classe | Exemple | Accés | Auditoria |
| --- | --- | --- | --- |
| **Pública** | Horari | Tothom | Cap |
| **Interna** | Manuals | Personal | Canvis |
| **Confidencial** | Contractes | Un grup | Canvis i accessos denegats |
| **Restringida** | Dades de salut, nòmines | Persones concretes | **Tots** els accessos |

### D'on surten els requisits

- La **llei**: protecció de dades (RGPD i LOPDGDD) i, al sector públic i els seus proveïdors, l'Esquema Nacional de Seguretat.
- Els **contractes** amb clients.
- L'**anàlisi de riscos** pròpia.
- Les **guies tècniques**: CIS Benchmarks, guies CCN-STIC, línies base de Microsoft.

## 7.2 Drets d'usuari

Un **dret** permet una acció sobre el sistema, no sobre un fitxer.

| Dret (Windows) | Permet | Hauria de tenir-lo |
| --- | --- | --- |
| Iniciar sessió localment | Entrar davant de l'equip | Als servidors, només administradors |
| Permetre l'inici de sessió per Serveis d'escriptori remot | RDP | Un grup concret |
| Denegar l'inici de sessió… | El contrari. Guanya | Comptes de servei, administradors del domini als equips |
| Apagar el sistema | Apagar | Als servidors, administradors |
| Fer còpies de seguretat de fitxers | **Llegir-ho tot** | El compte de còpies |
| Prendre possessió de fitxers | Fer-se propietari, i donar-se permisos | Administradors |
| Depurar programes | Llegir la memòria d'altres processos, contrasenyes incloses | Ningú, si és possible |
| Administrar el registre d'auditoria i de seguretat | Veure i **esborrar** el registre | Auditors, i pocs |

Cada persona veu els seus amb `whoami /priv`.

A Linux, l'equivalent es reparteix:

| Mecanisme | Exemple |
| --- | --- |
| Grups | `sudo`, `adm`, `systemd-journal` |
| Regles de `sudo` | Una ordre concreta |
| **Capacitats** (*capabilities*) | `CAP_NET_BIND_SERVICE`: fer servir un port per sota de 1024 sense ser `root` |
| **Polkit** | Qui pot apagar o muntar un llapis des de l'escriptori |
| PAM (`access.conf`, `time.conf`) | Qui pot entrar, des d'on i a quina hora |

Si algú vol un dret «per si de cas», no el necessita.

## 7.3 Directives de seguretat local

La **directiva de seguretat local** (`secpol.msc`) és la configuració de seguretat d'**un** equip. Si és en un domini, les del domini hi passen per sobre.

| Apartat | Conté |
| --- | --- |
| Directives de compte | Contrasenyes i bloqueig |
| Directives locals → *Assignació de drets d'usuari* | El que hem vist a 7.2 |
| Directives locals → *Opcions de seguretat* | Nom de l'administrador, avís d'inici, comportament de la xarxa |
| Directives locals → *Directiva d'auditoria* | Nou categories grans |
| **Configuració avançada de la directiva d'auditoria** | Més de cinquanta subcategories. És la que s'ha de fer servir |
| Tallafoc, control d'aplicacions | — |

Les categories bàsiques i les avançades **no s'han de barrejar**: el resultat és imprevisible.

`secedit /export /cfg actual.inf` exporta la configuració a text. Permet comparar dos equips, guardar l'estat abans d'un canvi i demostrar com estava.

A Linux no hi ha un sol lloc: `/etc/login.defs`, `/etc/security/`, `/etc/ssh/sshd_config`, `/etc/sudoers.d/`, `sysctl`, i AppArmor o SELinux, que limiten què pot fer cada programa encara que corri com a `root`.

## 7.4 Registre del sistema operatiu

| Registre | Linux | Windows |
| --- | --- | --- |
| Inicis de sessió | `/var/log/auth.log` (Debian, Ubuntu), `/var/log/secure` (RHEL), `journalctl -u ssh` | *Seguretat* |
| Auditoria del nucli | `/var/log/audit/audit.log` | *Seguretat* |
| Qui ha entrat | `last` (a Ubuntu 26.04, paquet `wtmpdb`), `lastlog2` | Esdeveniments 4624 |
| Qui és aquí ara | `who`, `loginctl` | `quser` |
| Ordres d'administració | `sudo` ho apunta al registre d'autenticació | 4688, si s'activa; registre de PowerShell |

La diferència entre els registres normals i l'**auditoria**: els normals els escriu cada programa si vol i com vol. L'auditoria la fa el **nucli**, i no depèn que el programa col·labori.

## 7.5 Objectius de l'auditoria

| Objectiu | Pregunta |
| --- | --- |
| **Detectar** | Algú ho està intentant? |
| **Investigar** | Què va passar exactament? |
| **Demostrar** | Es compleix la norma? |
| **Dissuadir** | Saben que queda escrit? |
| **Millorar** | Quins permisos sobren? |

Segons qui la fa, és **interna** o **externa**. Segons quan, **contínua** (alertes) o **puntual** (revisió anual). I segons què mira, de **configuració** (està ben posat?) o d'**activitat** (què s'ha fet?).

Qui audita no ha de ser qui administra. Si és la mateixa persona, almenys els registres s'han d'enviar a un lloc que ella no pugui modificar.

## 7.6 Àmbit de l'auditoria. Aspectes auditables

| Aspecte | Exemples | Correctes | Erronis |
| --- | --- | --- | --- |
| **Inicis de sessió** | Local, remot, serveis | Sí | **Sí** |
| **Comptes i grups** | Altes, baixes, canvis de grup | **Sí** | Sí |
| **Privilegis** | Ús de `sudo`, inici d'administradors | **Sí** | Sí |
| **Accés a fitxers** | Carpetes confidencials | Només les restringides | **Sí** |
| **Directives** | Canvis en l'auditoria mateixa | **Sí** | Sí |
| **Processos** | Programes que s'executen | En servidors crítics | — |
| **Sistema** | Arrencades, hora, esborrat de registres | **Sí** | Sí |

**Correcte** i **erroni** responen preguntes diferents. Els erronis ensenyen intents; però l'atacant que ja té la contrasenya només deixa successos **correctes**. Cal tots dos on importa.

### El cost d'auditar

Cada succés gasta CPU, disc i, sobretot, atenció.

**Exemple.** S'auditen tots els accessos correctes en un servidor de fitxers: 50 persones, 2.000 obertures per hora cadascuna (un programa n'obre moltes sense que es noti), 8 hores, 500 bytes per succés:

```text
50 × 2.000 × 8 × 500 B = 400 MB al dia   →   uns 8 GB al mes, i 800.000 línies cada dia
```

Si només s'auditen els denegats i una carpeta restringida, poden ser unes desenes de línies. **Auditar-ho tot és com no auditar res.** Abans i després d'activar una auditoria, es mesura el rendiment.

### Pla d'auditoria

| Punt | Exemple |
| --- | --- |
| Objectiu | Saber qui intenta entrar a la carpeta de nòmines |
| Abast | Carpeta `nomines`, tots els usuaris |
| Successos | Accessos correctes i denegats |
| Mecanisme | SACL i directiva *Sistema de fitxers* |
| Conservació | 1 any, en un altre servidor |
| Qui ho revisa i quan | Responsable de seguretat, cada dilluns |
| Llindar d'alerta | Més de 5 denegacions d'una persona en 10 minuts |
| Avís al personal | Norma d'ús signada |

### Límits legals

Controlar equips de treball afecta la **intimitat** de les persones. A grans trets: s'ha d'haver **informat** abans, ha de ser **proporcional** a l'objectiu, i els registres són dades personals, amb la seva protecció i un termini. Auditar accessos a una carpeta és una cosa; llegir el correu d'algú n'és una altra. En cas de dubte, es consulta abans d'activar res.

## 7.7 Mecanismes d'auditoria. Alarmes i accions correctives

### Windows: dues condicions

Per auditar fitxers calen **les dues**:

[![Directiva d'auditoria i SACL de la carpeta: només amb totes dues surt l'esdeveniment 4663](../assets/images/auditoria-dues-condicions.svg){ width="800" loading=lazy }](../assets/images/auditoria-dues-condicions.svg)

Amb una de sola, no surt res. És l'error més freqüent.

```powershell
auditpol /get /category:*
```

### Linux: `auditd`

El nucli compara cada crida al sistema amb unes **regles**:

```text title="/etc/audit/rules.d/exemple.rules"
-a always,exit -F arch=b64 -F path=/etc/shadow -F perm=wa -F key=comptes
│                │            │                 │          └ etiqueta per buscar-ho
│                │            │                 └ escriptura o canvi d'atributs
│                │            └ què
│                └ arquitectura
└ registra-ho sempre, en acabar la crida
```

| Ordre | Per a |
| --- | --- |
| `auditctl -l` | Regles actives |
| `augenrules --load` | Carregar les de `/etc/audit/rules.d/` |
| `ausearch -k comptes -i` | Buscar per etiqueta, amb noms en lloc de números |
| `aureport --auth --summary` | Resums |

`auditd` guarda l'**`auid`**: l'usuari que va iniciar la sessió. Si la Marta fa `sudo`, l'acció surt com a `root` però l'`auid` continua sent el seu.

### Alarmes i accions correctives

| Situació | Alarma | Acció |
| --- | --- | --- |
| Molts errors amb **un** compte | Força bruta | Bloqueig, i parlar amb la persona |
| Pocs errors amb **molts** comptes | *Password spraying*: una contrasenya, molts noms | Bloquejar l'origen. El bloqueig de comptes no ho atura |
| Un error rere un altre i, de cop, un **encert** | Possible intrusió | Canviar contrasenya, tancar sessions, investigar |
| Algú afegit a administradors | Immediata, sempre | Verificar qui ho ha demanat |
| **Registre esborrat** | Immediata, sempre | Tractar-ho com un incident |

Una acció correctiva té **responsable i data**. «S'hauria de mirar» no és una acció.

## 7.8 Informació del registre d'auditoria

Tot registre útil respon cinc preguntes:

| Pregunta | Camp a Windows | Camp a `auditd` |
| --- | --- | --- |
| **Qui** | *Subject* | `auid`, `uid` |
| **Què** | Id. d'esdeveniment, *Accesses* | `syscall`, `key` |
| **Quan** | *TimeCreated* | `msg=audit(…)` |
| **Des d'on** | *Source Network Address*, *Workstation* | `addr`, `terminal` |
| **Amb quin resultat** | *Keywords*, *Status* | `success`, `exit` |

### Esdeveniments de seguretat de Windows

| Id. | Què és |
| --- | --- |
| **4624** / **4625** | Inici de sessió correcte / erroni |
| **4634**, **4647** | Final de sessió |
| **4672** | Sessió amb privilegis d'administrador |
| **4720** / **4726** | Compte creat / esborrat |
| **4728**, **4732**, **4756** | Afegit a un grup global / local / universal |
| **4740** | Compte bloquejat |
| **4663** | Accés a un objecte |
| **4656** | S'ha demanat accés a un objecte. Amb error, és un accés **denegat** |
| **4719** | Ha canviat la directiva d'auditoria |
| **1102** | S'ha **esborrat** el registre de seguretat |
| **4768**, **4769**, **4771** | Kerberos: tiquet inicial, tiquet de servei, error de preautenticació |

El **tipus d'inici de sessió** del 4624 diu com s'ha entrat: 2, al teclat; 3, per la xarxa; 4, tasca programada; 5, servei; 7, desbloqueig; 10, escriptori remot.

## 7.9 Tècniques i eines d'auditoria

| Tècnica | Eines |
| --- | --- |
| **Consulta** de registres | `Get-WinEvent`, `ausearch`, `journalctl`, `grep` i `awk` |
| **Comparació** amb una línia base de configuració | CIS-CAT, Lynis, OpenSCAP, *Policy Analyzer* |
| **Revisió** de permisos i comptes | `Get-ACL`, `getfacl`, `Search-ADAccount` |
| **Integritat** de fitxers | AIDE, `dpkg --verify` |
| **Centralització i correlació** (SIEM) | Wazuh, Splunk, Elastic, Microsoft Sentinel |
| **Prova** | Fer l'acció prohibida i comprovar que queda registrada |

L'última és la que se sol oblidar: una auditoria que no s'ha provat pot fer mesos que no registra res.

### Analitzar un registre

<!-- prova -->
```bash
$ grep -c 'Failed password' accessos.log
6
$ grep 'Failed password' accessos.log | grep -oE 'from [0-9.]+' | sort | uniq -c | sort -rn
      5 from 203.0.113.50
      1 from 192.0.2.11
$ grep 'Failed password' accessos.log | grep 203.0.113.50 | sed -E 's/.*for (invalid user )?([a-z]+) from.*/\2/' | sort | uniq -c | sort -rn
      2 root
      2 admin
      1 marta
$ grep 'command not allowed' accessos.log | cut -d' ' -f1,4-
2026-11-02T10:02:33 joan : command not allowed ; TTY=pts/1 ; PWD=/home/joan ; USER=root ; COMMAND=/usr/bin/cat /etc/shadow
```

Lectura: des de `203.0.113.50` hi ha cinc errors en quinze segons amb tres noms diferents. No és algú que s'equivoca. En canvi, en Joan ha fallat un cop i ha entrat set segons després, des de l'adreça de sempre. I mitja hora més tard ha intentat llegir `/etc/shadow` amb `sudo`: això **sí** que mereix una pregunta.

### Conservar els registres

| Decisió | Criteri |
| --- | --- |
| **Mida màxima** | Que hi càpiga el temps que triguem a mirar-lo. Per defecte sol ser massa petita |
| **Quan s'omple** | Sobreescriure, arxivar o **aturar el sistema**. L'última només si la norma ho demana |
| **Rotació** | Per mida o per dies, comprimint |
| **Còpia** | En un altre equip, de seguida |
| **Integritat** | Permisos estrictes, resums, suport que no es pugui modificar |
| **Termini** | El que digui la norma, i després s'esborren: són dades personals |

Tots els equips han de tenir la **mateixa hora** (NTP). Amb cinc minuts de diferència no es pot reconstruir què va passar abans.

## 7.10 Informes d'auditoria

Un informe no és un bolcat de registres. El llegirà algú que ha de **decidir**.

| Apartat | Contingut |
| --- | --- |
| **Resum** | Una pàgina, sense tecnicismes: què s'ha trobat i què s'ha de fer |
| **Objectiu i abast** | Què s'ha mirat, de quan a quan, i què **no** |
| **Metodologia** | Eines i consultes, perquè es pugui repetir |
| **Troballes** | Una per una |
| **Recomanacions** | Amb prioritat, responsable i termini |
| **Annexos** | Extractes dels registres |

| Camp d'una troballa | Exemple |
| --- | --- |
| Fet | Cinc comptes de personal que ja no hi és continuen actius |
| Evidència | `Search-ADAccount -AccountInactive -TimeSpan 90` del 2 de novembre |
| Risc | Alt: ningú no notaria que es fan servir |
| Causa | Recursos humans no avisa de les baixes |
| Recomanació | Desactivar-los avui; afegir sistemes al procediment de baixa |

Es descriuen **fets**, no suposicions. «Des del compte d'en Joan es va intentar llegir `/etc/shadow` a les 10.02» és un fet. «En Joan volia robar contrasenyes» no ho és: potser algú altre feia servir la seva sessió.

I l'informe és **confidencial**: és un mapa dels punts febles.

## Complements

### Cadena de custòdia

Si el registre pot acabar en un procés disciplinari o judicial, s'ha de poder demostrar que no s'ha tocat: còpia, resum SHA-256, data, qui l'ha feta i qui l'ha tinguda. Els originals no s'obren ni s'ordenen.

### Glossari

| Terme | Definició |
| --- | --- |
| **SACL** | Llista que diu quins accessos a un objecte s'han de registrar |
| **SIEM** | Sistema que recull registres de molts equips i els relaciona |
| **Correlació** | Unir successos separats que expliquen una mateixa cosa |
| **Fals positiu** | Alarma sense motiu |
| **`auid`** | Usuari que va obrir la sessió, encara que després sigui `root` |

## Aprofundiment

### Un accés denegat, camp per camp

Amb una regla sobre la carpeta `nomines`, en Joan intenta llegir un fitxer que és de la Marta:

```text title="ausearch -k nomines -i (resumit)"
type=PATH    name=nomines/desembre.csv mode=file,600 ouid=marta
type=SYSCALL syscall=openat success=no exit=EACCES(Permission denied)
             a2=O_RDONLY auid=unset uid=joan comm=cat exe=/usr/bin/cat key=nomines
type=PROCTITLE proctitle=cat nomines/desembre.csv
```

| Camp | Resposta |
| --- | --- |
| `uid=joan` | Qui era en aquell moment |
| `syscall=openat`, `a2=O_RDONLY` | Volia **llegir**, no escriure |
| `name`, `ouid` | Quin fitxer, i de qui és |
| `success=no`, `exit=EACCES` | No ho ha aconseguit, per permisos |
| `exe` | Amb quin programa **de debò**, no el nom que diu tenir |
| `key` | Quina regla ho ha recollit |

Una sola acció genera **diverses línies** amb el mateix número de succés. `ausearch` les ajunta; `grep`, no.

I un detall que s'ha de saber llegir: `auid=unset`. A la prova, el procés no venia de cap inici de sessió. En un servidor real, això vol dir que l'ha engegat un **servei** o una tasca, no una persona que hagi entrat. Si s'esperava un nom, falta `pam_loginuid`, i l'auditoria està coixa.

### De l'error a l'encert: buscar el patró

Un error i, tot seguit, un encert des de la mateixa adreça pot ser una persona distreta o un atacant que ho ha aconseguit. El guió ho diu amb el compte d'errors previs:

<!-- prova -->
```bash
$ awk '/Failed/ {match($0, /from [0-9.]+/); ip=substr($0, RSTART+5, RLENGTH-5); e[ip]++} /Accepted/ {match($0, /from [0-9.]+/); ip=substr($0, RSTART+5, RLENGTH-5); match($0, /for [a-z]+/); print substr($0, 12, 8), substr($0, RSTART+4, RLENGTH-4), ip, "errors previs:", e[ip]+0}' accessos.log
08:01:12 marta 192.0.2.10 errors previs: 0
09:30:09 joan 192.0.2.11 errors previs: 1
```

Amb un error previ i des de l'adreça habitual, en Joan és una persona distreta. Si la segona línia digués `203.0.113.50` i `errors previs: 5`, seria un **incident**, i l'ordre de les accions seria: tancar la sessió, bloquejar el compte, conservar els registres i, després, investigar.

### Per què falla un inici de sessió a Windows

L'esdeveniment 4625 porta un codi que canvia la interpretació:

| *Sub Status* | Vol dir | Què suggereix si n'hi ha molts |
| --- | --- | --- |
| `0xC0000064` | L'usuari **no existeix** | Algú prova noms |
| `0xC000006A` | Usuari bo, contrasenya dolenta | Prova contrasenyes, o una credencial vella |
| `0xC0000234` | Compte bloquejat | Conseqüència dels anteriors |
| `0xC0000072` | Compte desactivat | Fa servir comptes de gent que ha plegat |
| `0xC0000071` | Contrasenya caducada | Sol ser normal |
| `0xC000006F` | Fora de l'horari permès | Convé preguntar |

Moltes files amb `…64` i noms diferents són una **enumeració**. Moltes amb `…6A`, un nom diferent cada cop i la mateixa adreça, *password spraying*.

### Un registre que delata els canvis

Si cada línia inclou el resum de l'anterior, no se'n pot canviar una sense que es trenqui la resta. És una **cadena de resums**:

<!-- fitxer: cadena.sh -->
```bash title="cadena.sh: escriu el resum acumulat de cada línia"
h=inici
while IFS= read -r linia; do
    h=$(printf '%s%s' "$h" "$linia" | sha256sum | cut -c1-12)
    echo "$h"
done < "$1"
```

<!-- prova -->
```bash
$ bash cadena.sh accessos.log > cadena.txt; tail -1 cadena.txt
829709a61706
$ sed '6s/marta/anna/' accessos.log > alterat.log; bash cadena.sh alterat.log | diff cadena.txt - | grep -c '^>'
5
```

Hem canviat **una** paraula de la línia 6 i han canviat cinc resums: el de la 6 i tots els de després. N'hi ha prou de guardar l'últim resum en un altre lloc per saber si algú ha tocat el registre. `journald` fa una cosa semblant amb `journalctl --setup-keys` i `journalctl --verify`.

Detecta el canvi, no l'evita. I si l'atacant també pot recalcular la cadena i no n'hi ha cap còpia a fora, no serveix de res: per això els registres s'**envien** de seguida a un altre equip.

### Quant cap al registre

Un registre de seguretat de 128 MB, amb successos d'uns 500 bytes:

<!-- prova -->
```bash
$ awk 'BEGIN {n = 128*1024*1024/500; printf "%d successos\n", n; for (d = 5000; d <= 500000; d *= 10) printf "%6d al dia: %.1f dies\n", d, n/d}'
268435 successos
  5000 al dia: 53.7 dies
 50000 al dia: 5.4 dies
500000 al dia: 0.5 dies
```

Si es revisa cada dilluns, el segon cas ja ha perdut més d'un dia, i el tercer, gairebé tota la setmana. La mida es calcula al revés: successos al dia × dies que es volen conservar × mida, i un marge.

### Diagnòstic ràpid

| Símptoma | Causa probable | Comprovació |
| --- | --- | --- |
| No surt cap 4663 | Falta la SACL o la subcategoria | `auditpol /get /subcategory:"File System"` |
| En surten milers per minut | SACL per a *Tothom* amb control total | Reduir accions i usuaris |
| `auditctl -l` diu `No rules` després de reiniciar | Regla posada a mà, sense fitxer | `/etc/audit/rules.d/` i `augenrules --load` |
| Hi ha un forat d'hores al registre | Equip apagat, registre ple o **esborrat** | 1102, 6005, 6006, mida màxima |
| Els successos de dos servidors no quadren | Rellotges | `chronyc tracking`, `w32tm /query /status` |
| `audit: backlog limit exceeded` | Massa successos per al que es pot escriure | Menys regles, o `-b` més gran |

## Exercicis resolts

??? example "1. Amb `accessos.log`, escriu la cronologia de l'incident i digues què és fet i què és suposició."
    | Hora | Fet |
    | --- | --- |
    | 08.01.12 | `marta` entra amb clau des de `192.0.2.10` |
    | 08.14.40–08.14.55 | Cinc errors des de `203.0.113.50`: `admin` (2), `root` (2), `marta` (1) |
    | 09.30.02 i 09.30.09 | `joan` falla i entra, des de `192.0.2.11` |
    | 10.02.33 | Des de la sessió de `joan`, `sudo cat /etc/shadow`: denegat |
    | 10.05.10 | `marta` reinicia el servei `cataleg` amb `sudo` |

    **Es pot afirmar:** l'atac extern no va aconseguir entrar, segons aquest registre. L'intent de llegir `/etc/shadow` va fallar.

    **No es pot afirmar:** que fos en Joan qui ho va escriure; que l'adreça externa i el seu compte tinguin relació; que l'atacant sabés que la `marta` existeix o que ho endevinés.

    **Preguntes pendents:** on era en Joan a les 10.02? `192.0.2.11` és el seu equip? I per què aquest servidor accepta contrasenyes des d'internet?

??? example "2. En una hora hi ha 240 esdeveniments 4625 des d'una mateixa adreça, repartits entre 240 comptes, i un 4624. El llindar de bloqueig és de 10. Què ha passat i què fas?"
    És ***password spraying***: una contrasenya habitual, provada un cop a cada compte. Cap compte no arriba a 10 errors, o sigui que el bloqueig no salta. El 4624 indica que **un compte la tenia**.

    1. **Aquell compte:** tancar sessions, canviar la contrasenya, i revisar què ha fet des de llavors.
    2. **L'adreça:** bloquejar-la, sabent que en poden fer servir una altra.
    3. **Els altres 240:** ningú més no tenia aquella contrasenya, però l'atacant en provarà una altra. Segon factor i llista de contrasenyes prohibides.
    4. **La detecció:** una alerta que compti **comptes diferents per adreça**, i no errors per compte.

??? example "3. Dissenya l'auditoria d'una carpeta de dades de salut a Windows, perquè sigui útil i no un abocador."
    - **Objectiu:** saber qui hi accedeix i qui ho intenta.
    - **Directiva:** *Accés a objectes → Sistema de fitxers*, correctes i erronis, amb la configuració **avançada**.
    - **SACL** a la carpeta, per a *Tothom*: llegir dades, escriure, esborrar i canviar permisos. **No** «control total»: afegiria lectures d'atributs, que no diuen res i ho omplen tot.
    - **Exclusions:** el compte de còpies llegeix tota la carpeta cada nit. Es documenta i es filtra en l'anàlisi; no es deixa sense registrar.
    - **Conservació:** enviament a un altre servidor, amb accés per al responsable de seguretat i no per als administradors de la carpeta.
    - **Prova:** un usuari sense permís hi intenta entrar, un altre llegeix i un altre esborra. Han de sortir els tres.
    - **Persones:** el personal ho sap, i consta en la norma d'ús.

??? example "4. Converteix aquesta nota en una troballa d'informe: «el servidor vell té la contrasenya de sempre i tothom la sap, un desastre»."
    | Camp | Text |
    | --- | --- |
    | **Fet** | El compte local `Administrador` de `SRV02` és d'ús compartit. Quatre persones del departament en confirmen que coneixen la contrasenya, que no ha canviat des del març de 2023 |
    | **Evidència** | `Get-LocalUser Administrador`, camp `PasswordLastSet`, 3 de novembre. Entrevistes del mateix dia |
    | **Risc** | **Alt.** No es pot saber qui fa cada acció, i qui plega conserva l'accés |
    | **Causa** | No hi ha comptes d'administració individuals ni cap procediment per canviar la contrasenya en les baixes |
    | **Recomanació** | 1) Canviar-la avui (Sistemes). 2) Comptes individuals, abans de 15 dies. 3) Windows LAPS per a la local, abans de 30 |

    Han desaparegut «de sempre», «tothom» i «desastre», i hi han entrat xifres, dates i responsables. L'informe no diu **quina** és la contrasenya.

## Preguntes de repàs

??? question "Has posat una SACL a la carpeta i al registre no surt res. Què falta?"
    Activar la subcategoria *Sistema de fitxers* a la directiva d'auditoria. Calen les dues coses.

??? question "Per què s'han d'auditar també els inicis de sessió correctes?"
    Perquè qui ha robat una contrasenya entra a la primera. Només els correctes diuen des d'on i a quina hora.

??? question "En un registre hi ha un 1102 a les 3 de la matinada. Què vol dir?"
    Algú ha esborrat el registre de seguretat. S'ha de tractar com un incident i buscar els successos a la còpia centralitzada.

??? question "Un atacant prova la contrasenya `Hivern2026!` amb 300 comptes, un cop cada un. El bloqueig de comptes ho atura?"
    No: cap compte no arriba al llindar. Es detecta mirant els errors per **origen**, no per compte.

??? question "Tothom administra amb el compte `Administrador`. Quina propietat es perd?"
    La traçabilitat: el registre diu què s'ha fet, però no qui.

## Criteris d'avaluació

| Criteri | Apartat |
| --- | --- |
| 7a Administra drets d'usuari i directives de seguretat. | 7.2, 7.3 |
| 7b Identifica els successos i esdeveniments auditables. | 7.6, 7.8 |
| 7c Elabora un pla d'auditories. | 7.5, 7.6 |
| 7d Identifica les repercussions de les auditories en el rendiment del sistema. | 7.6 |
| 7e Audita successos correctes i erronis. | 7.6, 7.7 |
| 7f Audita els intents d'accés i els accessos a recursos del sistema. | 7.7, 7.9 |
| 7g* Gestiona els registres d'auditoria, protegint-los i fixant-ne la conservació. | 7.9 |
| 7h Documenta el procés d'auditoria i els seus resultats. | 7.10 |
