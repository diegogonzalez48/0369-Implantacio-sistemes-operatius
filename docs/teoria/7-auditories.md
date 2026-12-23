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

```text
 1. Directiva d'auditoria: «Sistema de fitxers» activada      (què sap registrar l'equip)
 2. SACL a la carpeta: qui i quina acció                      (sobre què)
```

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
