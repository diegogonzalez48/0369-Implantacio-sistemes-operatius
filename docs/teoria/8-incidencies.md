# 8. Resolució d'incidències i assistència tècnica

<!-- carpeta: biblioteca -->

!!! abstract "Resultat d'aprenentatge"
    **RA8.** Implanta programari específic amb estructura client/servidor donant resposta als requisits funcionals.

    A la pràctica: [Guia del laboratori · A8](../a8-suport.md).

## 8.1 Interpretació, anàlisi i elaboració de documentació tècnica

### Llegir-la

| Document | Què hi busquem |
| --- | --- |
| **Notes de versió** (*release notes*) | Què canvia, què s'elimina, problemes coneguts |
| **Requisits del sistema** (*system requirements*) | Mínims i recomanats |
| **Matriu de compatibilitat** | Quines versions funcionen juntes |
| **Referència** | Totes les opcions d'una ordre |
| **Guia** (*how-to*) | Els passos per a un cas |
| **Article de coneixement** (KB) | Un error concret i la seva solució |
| **Avís de seguretat** (*advisory*) | Versions afectades i versió que ho arregla |

Abans de seguir una guia, tres comprovacions: **de quina versió** parla, **de quan** és i **qui** l'ha escrita. Un article de fa sis anys pot fer més mal que bé.

L'anglès tècnic és previsible. Les paraules que canvien el significat són poques:

| Anglès | Vol dir |
| --- | --- |
| *must*, *required* | Obligatori |
| *should*, *recommended* | Recomanat |
| *may*, *optional* | Opcional |
| *deprecated* | Encara funciona, però es deixarà de mantenir. No s'ha de triar per a res nou |
| *removed*, *no longer supported* | Ja no hi és, o ja no s'arregla |
| *known issue* / *workaround* | Problema conegut / manera d'evitar-lo mentrestant |
| *out-of-band update* | Actualització fora de calendari: és urgent |
| *breaking change* | Canvi que trenca configuracions anteriors |

### Escriure-la

- **Una idea per frase** i un verb per pas.
- Ordres i sortides en **text**, no en captures: s'han de poder copiar i buscar.
- **Data, versió i autor**. Un document sense data no es pot jutjar.
- Mai contrasenyes: es diu **on** són.
- Al costat del que es documenta, i en control de versions si es pot.

La prova: que una altra persona ho segueixi sense preguntar res.

## 8.2 Interpretació, anàlisi i elaboració de manuals d'instal·lació i configuració de sistemes operatius i aplicacions

| Document | Per a qui | Ha de tenir |
| --- | --- | --- |
| **Manual d'instal·lació** | Tècnics | Requisits, passos, comprovacions, com es desfà |
| **Manual d'administració** | Qui ho mantindrà | Arrencada, còpies, actualitzacions, avaries, contactes |
| **Guia d'usuari** | Tothom | Una tasca, amb captures |
| **Guia ràpida** | Tothom | Una pàgina |

### Un pas ben escrit

| Dolent | Bo |
| --- | --- |
| «Configureu la xarxa adequadament.» | «Escriviu l'adreça `192.0.2.20/24` i la passarel·la `192.0.2.1`.» |
| «Reinicieu si cal.» | «Reinicieu. Ha de sortir la pantalla d'inici en menys de dos minuts.» |
| Deu accions en un paràgraf | Un número per acció, i **què s'ha de veure** després |

### Guies visuals

- Retallar la captura al que importa i **marcar-hi** on s'ha de prémer.
- Text alternatiu, i no dir només «el botó verd»: hi ha qui no distingeix colors o fa servir un lector de pantalla.
- Difuminar noms i dades.
- El nom del botó tal com surt a la pantalla, en l'idioma de l'usuari.
- Provar-la amb algú que **no** en sàpiga. On s'encalla, falla la guia, no la persona.

## 8.3 Llicències de client i llicències de servidor

En programari client/servidor propietari, sovint es paga per les dues bandes.

| Llicència | Què cobreix |
| --- | --- |
| **De servidor** | Executar-lo en una màquina. A Windows Server, es compta per **nuclis** físics |
| **D'accés de client** (CAL) | Que un usuari o un dispositiu el **faci servir** |
| **CAL d'escriptori remot** (RDS) | A més de l'altra, per fer sessions remotes de treball |

### Càlcul a Windows Server

- Mínim de **8 nuclis per processador** i **16 per servidor**, encara que en tingui menys.
- S'han de llicenciar **tots** els nuclis físics.
- *Standard* completa dona dret a **dues** màquines virtuals. Per a dues més, es torna a llicenciar tot el servidor.

| CAL per **usuari** | CAL per **dispositiu** |
| --- | --- |
| Una persona, amb tants equips com vulgui | Un equip, amb tantes persones com vulgui |
| Convé si hi ha més equips que persones | Convé si es treballa per torns |

**Exemple.** Un servidor amb un processador de 24 nuclis, per a quatre màquines virtuals amb *Standard*. Hi ha 30 persones en tres torns, amb 10 equips compartits:

```text
nuclis:   24 × 2 (dues vegades, per arribar a 4 màquines) = 48 nuclis  →  24 paquets de 2
clients:  per usuari, 30 CAL; per dispositiu, 10 CAL      →  per dispositiu
```

Samba, Linux i la resta de programari lliure **no necessiten CAL**. El que s'hi pot pagar és el suport. Però si una màquina Linux fa servir serveis d'un Windows Server, com el directori, sí que en cal per a qui hi accedeix.

Les condicions canvien: abans de comprar es llegeix el document vigent del fabricant.

## 8.4 Instal·lacions desateses

Una instal·lació **desatesa** es fa sense ningú que contesti preguntes. Les respostes són en un fitxer.

| | A mà | Desatesa | Clonació d'imatge |
| --- | --- | --- | --- |
| Per equip | 1 h de persona | Minuts | Minuts |
| Error típic | Oblits, cada equip diferent | Un error al fitxer surt a tots | La imatge es fa vella |
| Maquinari divers | Sí | Sí | Cal vigilar controladors |
| Canviar una cosa | A cada equip | Una línia | Refer la imatge |

Surt a compte a partir d'uns cinc equips, o de dos si s'ha de repetir. I encara que sigui un de sol, el fitxer és **la documentació exacta** de com s'ha instal·lat.

### Eines

| Sistema | Eina |
| --- | --- |
| **Ubuntu Server** | *autoinstall* (instal·lador Subiquity) |
| **Debian** | *preseed* |
| **RHEL, AlmaLinux** | *Kickstart* |
| **Windows** | `autounattend.xml`, amb el Windows ADK |
| **Per xarxa** | PXE, amb FOG, Foreman o iPXE |
| **Al núvol** | Windows Autopilot i Intune; `cloud-init` |

!!! warning "Eines de Microsoft que ja no s'han de triar"
    El **Microsoft Deployment Toolkit** (MDT) es va retirar el gener de 2026. I els **Serveis de desplegament de Windows** (WDS) ja no permeten instal·lar Windows 11 de principi a fi amb la imatge del disc d'instal·lació, i des de l'abril de 2026 tenen
    desactivada per defecte la instal·lació desatesa, per una vulnerabilitat: el fitxer de respostes, amb credencials, viatjava sense autenticar. Molts tutorials encara els recomanen.

### Aplicacions desateses

Cada tipus d'instal·lador té la seva opció silenciosa:

| Instal·lador | Ordre |
| --- | --- |
| MSI | `msiexec /i programa.msi /qn /norestart /l*v registre.log` |
| EXE | `/S`, `/quiet`, `/silent`: depèn de qui l'ha fet |
| WinGet | `winget install --id … --silent --accept-package-agreements` |
| APT | `DEBIAN_FRONTEND=noninteractive apt-get install -y …` |

El **codi de sortida** diu com ha anat: 0, bé; 3010, bé però cal reiniciar; 1603, error greu.

## 8.5 Implementació de fitxers de resposta

### Windows: `autounattend.xml`

La instal·lació passa per **fases** (*passes*), i cada configuració va a la seva:

| Fase | Quan | Què s'hi posa |
| --- | --- | --- |
| `windowsPE` | Abans de copiar res | Idioma, **discos**, edició, clau |
| `offlineServicing` | Sobre la imatge | Controladors, pedaços |
| `specialize` | Primer inici, com a sistema | Nom, xarxa, domini |
| `oobeSystem` | Benvinguda | Comptes, preguntes que s'amaguen |

Es crea amb *Windows System Image Manager* (ADK), que valida cada opció. El programa d'instal·lació el busca sol a l'**arrel** del suport.

### Ubuntu: `autoinstall`

Un fitxer YAML a la imatge, en un segon suport amb l'etiqueta `CIDATA` o en un servidor web:

```yaml
autoinstall:
  version: 1
  identity:
    hostname: srv-biblio
    username: tecnic
    password: "$6$…"          # un resum, no la contrasenya
  ssh:
    install-server: true
```

El camp `password` vol un **resum** (`openssl passwd -6`). Un resum es pot atacar sense límit d'intents: el fitxer no s'ha de publicar.

### Bones pràctiques

| Risc | Mesura |
| --- | --- |
| Esborra el disc sense preguntar | Provar-lo en una màquina virtual buida; etiqueta ben visible al llapis |
| Porta credencials | Contrasenya temporal que es canvia al primer inici; destruir el suport |
| Tots els equips amb la mateixa contrasenya local | Windows LAPS, o només clau SSH |
| Ningú no sap quina versió s'ha fet servir | Control de versions |

## 8.6 Servidors d'actualitzacions automàtiques

Un **servidor d'actualitzacions** baixa els paquets un sol cop i els reparteix per la xarxa.

**Exemple.** 100 equips i una actualització mensual de 1 GB: 100 GB d'internet sense servidor, 1 GB amb servidor.

| | WSUS | Memòria cau d'APT | Mirall d'APT |
| --- | --- | --- | --- |
| Per a | Windows | Debian i Ubuntu | Ídem |
| Decideix **quines** s'instal·len | **Sí** | No | Sí, si es congela la versió |
| Espai | Desenes o centenars de GB | El que es fa servir | Centenars de GB |
| Eines | Rol de Windows Server | `apt-cacher-ng` | `aptly`, `apt-mirror` |
| Ports | 8530 (HTTP) i 8531 (HTTPS) | 3142 | 80 o 443 |

### Com treballa WSUS

```text
 Microsoft Update ─► WSUS ─► aprovar per a «Pilot» ─► (uns dies) ─► aprovar per a «Tothom» ─► informe
```

1. Es trien **productes** i **classificacions**. Com menys, millor.
2. Els equips s'ordenen en **grups**.
3. Una **directiva** diu als equips quin servidor han de fer servir i quan instal·lar.
4. S'**aprova** primer per al grup pilot.
5. Es miren els informes: qui falta, i per què.

Microsoft va declarar WSUS **obsolet** el setembre de 2024: no tindrà novetats, però continua inclòs i suportat a Windows Server 2025. Les alternatives que proposa són al núvol (Intune, Windows Autopatch, Azure Update Manager).

!!! danger "Un servidor d'actualitzacions és un objectiu de primera"
    Qui el controla pot enviar programes a tots els equips. L'octubre de 2025 es va explotar una vulnerabilitat crítica de WSUS (CVE-2025-59287) que permetia executar codi sense autenticar-se, i Microsoft va haver de publicar un pedaç fora de
    calendari. Ha d'estar actualitzat, amb HTTPS, i els seus ports no s'han de veure **mai** des d'internet.

A Linux, la signatura dels paquets protegeix encara que el servidor intermedi sigui compromès: APT comprova la clau de la distribució, no la de la memòria cau.

## 8.7 Parts d'incidències

Un **part** o **tiquet** és el registre d'una petició d'ajuda, des que arriba fins que es tanca. El que no té tiquet no existeix: no es pot comptar, ni repartir, ni recordar.

| Concepte (ITIL) | Què és | Exemple |
| --- | --- | --- |
| **Incidència** | Alguna cosa que funcionava ha deixat de fer-ho | No puc imprimir |
| **Petició de servei** | Es demana alguna cosa prevista | Un compte nou |
| **Problema** | La **causa** d'una o més incidències | El controlador de la impressora falla amb l'última actualització |
| **Canvi** | Modificació planificada | Canviar el controlador a tots els equips |

### Què ha de tenir

| Camp | Exemple |
| --- | --- |
| Número, data i hora | 2026-0412, 3 de novembre, 9.12 |
| Qui i com se'l localitza | Joan Riba, extensió 214 |
| Equip i servei afectats | PC014, impressora de la planta 2 |
| Símptoma, amb **les seves paraules** i el text de l'error | «Surt una pàgina en blanc» |
| Impacte i urgència → **prioritat** | 1 persona, avui → mitjana |
| Què s'ha provat | Reiniciar la cua |
| Solució i causa | Controlador revertit a la versió anterior |
| Tancament, **confirmat per l'usuari** | 9.40 |

### Prioritat

| | Urgència alta | Mitjana | Baixa |
| --- | --- | --- | --- |
| **Impacte alt** (tothom) | 1 · Crítica | 2 · Alta | 3 · Mitjana |
| **Mitjà** (un departament) | 2 · Alta | 3 · Mitjana | 4 · Baixa |
| **Baix** (una persona) | 3 · Mitjana | 4 · Baixa | 5 · Planificada |

La prioritat la dona la taula, no qui crida més fort. A cada una li correspon un temps de resposta i un de resolució, pactats en un **acord de nivell de servei** (SLA).

Eines lliures: GLPI, Zammad, osTicket. Propietàries: ServiceNow, Jira Service Management.

## 8.8 Protocols d'actuació

Un **protocol** diu què es fa, qui ho fa i quan es demana ajuda, perquè no depengui de qui és de guàrdia.

```text
 rebre ─► registrar ─► classificar ─► diagnosticar ─► resoldre ─► comprovar ─► tancar
                                          │                        amb l'usuari
                                          └─ passat el temps ─► escalar
```

| Nivell | Qui | Resol |
| --- | --- | --- |
| **1** | Atenció a l'usuari | El conegut, amb guions i base de coneixement |
| **2** | Tècnics | El que demana investigar |
| **3** | Especialistes o fabricant | Errors de producte, disseny |

**Escalar no és un fracàs.** Ho és tenir algú aturat tot el matí per no demanar ajuda. En escalar es passa tot el que s'ha fet, perquè ningú no hagi de tornar a començar.

### Diagnosticar

1. **Identificar** el problema: preguntar, veure'l, què ha canviat.
2. **Teoria** de la causa, començant per la més senzilla.
3. **Provar-la**. Si no és, una altra.
4. **Pla** d'acció, amb els efectes i la manera de desfer-lo.
5. **Aplicar** o escalar.
6. **Verificar** tot el sistema, i prevenir.
7. **Documentar**.

Les preguntes que més temps estalvien: *Des de quan? Li passa a algú més? Què diu exactament el missatge? Què feia just abans?*

### Atendre persones

- Escoltar fins al final. Qui truca ja porta estona barallant-s'hi.
- Sense argot: «el programa que fa anar la impressora», i no «l'*spooler*».
- Dir què es farà, quant es trigarà i **tornar a trucar** encara que no hi hagi novetats.
- No culpar. Si molta gent fa el mateix error, el problema és el disseny.
- **Mai** demanar la contrasenya. Si l'hi demanem un cop, la donarà al pròxim que truqui.

### Base de coneixement

Una incidència resolta que es repeteix ha de tenir un article: símptoma, causa, solució i data. La segona vegada es resol en dos minuts. La cinquena, s'obre un **problema** i se n'elimina la causa.

## 8.9 Administració remota

| Protocol | Port | Per a | Xifrat |
| --- | --- | --- | --- |
| **SSH** | 22 | Línia d'ordres, fitxers i túnels. Linux i Windows | Sí |
| **RDP** | 3389 | Escriptori de Windows | Sí |
| **WinRM** (PowerShell remot) | 5985 i 5986 | Ordres a molts Windows alhora | Sí (el 5985, a nivell de missatge amb Kerberos) |
| **VNC** | 5900 | Escriptori de qualsevol sistema | **Depèn**: millor dins d'un túnel |
| **Telnet** | 23 | Res | **No**. Prohibit |

### Administrar i assistir

| | Administració | Assistència |
| --- | --- | --- |
| L'usuari hi és | No cal | **Sí**, i veu què es fa |
| Sessió | Pròpia | La de l'usuari, compartida |
| Consentiment | No escau | **Demanat cada vegada** |
| Eines | SSH, RDP, WinRM, Windows Admin Center, Cockpit | Assistència ràpida, RustDesk, AnyDesk, TeamViewer |

### Seguretat

- **Mai** RDP ni SSH amb contrasenya oberts a internet. VPN o passarel·la, i segon factor.
- SSH amb **claus** i sense entrar com a `root`.
- Un compte per persona, per saber qui ha fet què.
- Les eines d'assistència, instal·lades i controlades per l'organització. Són les preferides dels **estafadors** que truquen dient que són del suport: el personal ha de saber que nosaltres no truquem sense tiquet.
- Avisar abans d'agafar el control, i dir quan s'acaba.
- Abans de tocar la xarxa d'un equip remot, un pla per no quedar-se fora: reinici programat o canvi que es desfà sol.

## Complements

### Implantar programari client/servidor

| Fase | Preguntes |
| --- | --- |
| **Requisits** | Què ha de fer? Per a quanta gent? Amb què s'ha d'integrar? |
| **Tria** | Compleix? Suport, llicència, cost, com se'n surt |
| **Prova** | Funciona amb les nostres dades, en un entorn a part? |
| **Pilot** | Un departament, dues setmanes |
| **Desplegament** | Servidor, clients (desatès), formació i guia |
| **Tancament** | Acceptació per escrit, documentació, qui el manté |

El client i el servidor tenen **versions**. S'actualitza primer el servidor si admet clients antics; si no, tots alhora. Ho diu la matriu de compatibilitat.

### Glossari

| Terme | Definició |
| --- | --- |
| **ADK** | Eines de Microsoft per preparar instal·lacions |
| **ITIL** | Conjunt de bones pràctiques de gestió de serveis |
| **SLA** | Acord sobre temps i qualitat del servei |
| **CAL** | Llicència d'accés de client |
| **Escalar** | Passar una incidència a qui la pot resoldre |

## Aprofundiment

### La contrasenya «oculta» del fitxer de resposta

El *Windows System Image Manager* pot desar les contrasenyes amagades, i el fitxer mostra `PlainText` a `false`. Sembla xifrat. És només una **codificació**, i es desfà amb una ordre:

<!-- prova -->
```bash
$ echo 'VABlAG0AcABvAHIAYQBsAC0AMgAwADIANwAhAFAAYQBzAHMAdwBvAHIAZAA=' | base64 -d | tr -d '\0'; echo
Temporal-2027!Password
```

La contrasenya és `Temporal-2027!`; el sufix `Password` és el nom del camp, que l'eina hi afegeix. Conclusió: un `autounattend.xml` es tracta com si portés la contrasenya escrita. No va a un recurs obert ni a un repositori, és d'un compte temporal i es canvia al primer inici. Windows en pot deixar còpies a `C:\Windows\Panther`: s'han de comprovar.

A Ubuntu, el camp vol un resum. És millor, però tampoc no és públic: es pot atacar sense límit d'intents.

### Una clau SSH que només serveix per a una cosa

Una clau autoritzada pot portar condicions. Aquesta només permet consultar l'estat, faci el que faci qui la té:

```text title="~/.ssh/authorized_keys"
restrict,command="/usr/bin/uptime" ssh-ed25519 AAAA… monitor
```

```text title="Amb aquesta clau es demana una altra ordre"
$ ssh -i clau_monitor remot@srv 'cat /etc/passwd'
 18:58:26 up 24 min,  0 user,  load average: 0.45, 1.00, 0.57
```

El servidor ignora la petició i executa la seva. És la manera de donar accés a un sistema de monitoratge o de còpies sense regalar un compte sencer. Amb `PasswordAuthentication no` i `PermitRootLogin no`, la resta de portes queden tancades:

```text
root@127.0.0.1: Permission denied (publickey).
```

### L'avís que no s'ha de saltar

Quan un servidor es reinstal·la, canvia la seva clau d'amfitrió. El client ho detecta:

```text
@    WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!     @
Host key verification failed.
```

Pot ser una reinstal·lació, o algú **al mig** que es fa passar pel servidor. Els dos casos es veuen iguals des del client. El que s'ha de fer és demanar l'empremta a qui el va instal·lar, o llegir-la a la consola amb `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`. Només si coincideix, `ssh-keygen -R servidor`. La recepta «esborra el fitxer i ja està» desactiva la protecció justament el dia que fa falta.

### Canvis que es desfan sols

`netplan try` ho fa per a la xarxa. La idea serveix per a qualsevol canvi remot arriscat: es programa la tornada **abans** de fer-lo, i s'anul·la si tot va bé.

```bash
$ sudo cp /etc/ssh/sshd_config /root/sshd_config.bo
$ sudo systemd-run --on-active=5min --unit=torna \
    sh -c 'cp /root/sshd_config.bo /etc/ssh/sshd_config && systemctl restart ssh'
$ sudo sshd -t && sudo systemctl reload ssh       # el canvi
$ sudo systemctl stop torna.timer                 # NOMÉS si una sessió nova hi entra
```

`sshd -t` valida la configuració: si hi ha un error, el servei no es recarrega.

### Què vol dir un 99,9 %

Un SLA de disponibilitat es tradueix en minuts, i cada nou costa molt més que l'anterior:

<!-- prova -->
```bash
$ for d in 99 99.5 99.9 99.99; do awk -v d=$d 'BEGIN {printf "%5s %%: %6.1f min al mes, %5.1f hores en un any\n", d, 30*24*60*(1-d/100), 365*24*(1-d/100)}'; done
   99 %:  432.0 min al mes,  87.6 hores en un any
 99.5 %:  216.0 min al mes,  43.8 hores en un any
 99.9 %:   43.2 min al mes,   8.8 hores en un any
99.99 %:    4.3 min al mes,   0.9 hores en un any
```

Abans de signar-ne un es pregunta: compten les parades planificades? Es mesura tot el dia o en horari laboral? Què passa si s'incompleix? I si un servei en necessita tres al 99,9 %, el conjunt és 0,999³ = **99,7 %**: no pot ser millor que les peces de què depèn.

### Els tiquets també són dades

Un registre d'incidències permet decidir on s'ha de treballar. Amb una exportació senzilla:

<!-- fitxer: tiquets.csv -->
```text title="tiquets.csv"
num,categoria,prioritat,minuts,reobert
1,impressora,4,35,no
2,contrasenya,4,8,no
3,xarxa,2,140,no
4,impressora,4,50,si
5,contrasenya,4,6,no
6,impressora,3,45,no
7,contrasenya,4,7,no
8,correu,1,95,no
9,impressora,4,40,si
10,contrasenya,4,9,no
```

<!-- prova -->
```bash
$ awk -F, 'NR > 1 {n[$2]++; m[$2] += $4; r[$2] += ($5 == "si")} END {for (c in n) printf "%-12s %d tiquets, %3d min, %d reoberts\n", c, n[c], m[c], r[c]}' tiquets.csv | sort -k4 -rn
impressora   4 tiquets, 170 min, 2 reoberts
xarxa        1 tiquets, 140 min, 0 reoberts
correu       1 tiquets,  95 min, 0 reoberts
contrasenya  4 tiquets,  30 min, 0 reoberts
```

Contrasenyes i impressora empaten en nombre de tiquets. En **temps**, la impressora costa gairebé sis vegades més, i la meitat es reobren: la solució que s'aplica no arregla la causa. Aquí hi ha un **problema**, en el sentit d'ITIL. I les contrasenyes, curtes i repetides, són candidates a l'autoservei.

Compte amb mesurar persones per nombre de tiquets tancats: s'aconsegueixen tiquets tancats, no incidències resoltes.

### Diagnòstic ràpid

| Símptoma | Causa probable | Comprovació |
| --- | --- | --- |
| La instal·lació desatesa pregunta coses | Falta una resposta, o el fitxer no s'ha trobat | Nom i lloc exactes; `setupact.log` |
| `autoinstall` s'ignora | Etiqueta del suport o sagnat del YAML | Etiqueta `CIDATA`; `/var/log/installer/` |
| L'MSI torna 1603 | Error genèric | Registre `/l*v`; buscar-hi `Return value 3` |
| Un equip no apareix a WSUS | No li arriba la directiva, o està clonat sense generalitzar | `gpresult /r`; identificador repetit |
| SSH: `Permission denied (publickey)` | Permisos de `~/.ssh`, o clau no oferta | `ssh -v`; registre del servidor |
| RDP diu que no confia en l'equip | Certificat propi | Esperat la primera vegada; si apareix de cop, comprovar-ho |

## Exercicis resolts

??? example "1. Un servidor amb dos processadors de 20 nuclis ha de tenir cinc màquines virtuals amb Windows Server Standard. Hi treballen 45 persones amb un portàtil cadascuna i un mòbil. Quantes llicències calen?"
    **Servidor.** 2 × 20 = 40 nuclis; supera els mínims. Cada llicència completa dona dret a 2 màquines virtuals: per a 5 en calen **tres** voltes. 40 × 3 = **120 nuclis**, o 60 paquets de 2. Donen dret a 6 màquines.

    **Clients.** 45 persones i 90 dispositius: per **usuari**, 45 CAL.

    **Abans de comprar:** comparar-ho amb una llicència *Datacenter* dels 40 nuclis, sense límit de màquines. El punt en què surt a compte depèn dels preus del moment. I preguntar si les cinc màquines han de ser Windows.

??? example "2. Entren alhora: a) el correu no va a ningú; b) la directora no pot imprimir i té una reunió d'aquí a mitja hora; c) una persona demana un programa nou; d) el lector de codis d'un dels tres taulells falla. Ordena-ho."
    | | Impacte | Urgència | Prioritat |
    | --- | --- | --- | --- |
    | a | Alt | Alta | **1** |
    | b | Baix (una persona) | Alta | **3** |
    | d | Baix o mitjà: queden dos taulells | Mitjana | **3 o 4** |
    | c | Baix | Baixa. És una **petició**, no una incidència | **5** |

    El correu, primer. Però *b* té una **solució provisional** d'un minut, imprimir en una altra impressora, i es pot oferir mentre es treballa en *a*. Prioritat no vol dir fer les coses d'una en una: vol dir a qui s'assignen els recursos quan no n'hi ha per a tothom. El càrrec no surt a la taula. La reunió, sí: és urgència.

??? example "3. Corregeix aquest pas d'un manual: «Entreu al servidor amb la contrasenya habitual (Bibl!o22), obriu la configuració de xarxa i canvieu el que calgui. Si falla, reinicieu.»"
    > **3. Canviar l'adreça de `srv-biblio`.** *Temps: 5 minuts. El catàleg s'atura 1 minut.*
    >
    > 1. Obriu una sessió SSH amb el vostre compte. La contrasenya d'emergència és al gestor, entrada `srv-biblio`.
    > 2. Editeu `/etc/netplan/10-servidor.yaml` i canvieu `192.0.2.20/24` per `192.0.2.21/24`.
    > 3. Executeu `sudo netplan try`. Ha de sortir el compte enrere de 120 segons.
    > 4. Des d'un altre terminal, `ssh srv-biblio.example.org`. **Si entra**, premeu Retorn al primer. **Si no**, no toqueu res: l'adreça anterior torna sola.

    Què s'ha arreglat: fora la contrasenya, que a més ara **s'ha de canviar**; un pas per acció; el valor exacte; què s'ha de veure; i una tornada enrere que no és «reinicieu».

??? example "4. Planifica l'actualització d'un programa de préstec, client i servidor, en 60 equips. El proveïdor diu que el servidor 5 admet clients 4 i 5, però un client 5 no funciona amb un servidor 4."
    La matriu de compatibilitat decideix l'ordre: **primer el servidor**.

    1. **Prova** en un entorn a part, amb una còpia de les dades: servidor 5 amb clients 4 i 5.
    2. **Servidor**, fora d'horari: còpia i restauració comprovada, instantània, actualització, prova de préstec i devolució. Els 60 clients vells continuen funcionant.
    3. **Pilot:** 5 equips, d'un taulell, una setmana.
    4. **Onades** de 15 o 20, amb instal·lació silenciosa i recollint el codi de sortida: 0, bé; 3010, reinici pendent; qualsevol altre, llista de revisió.
    5. **Tancament:** l'inventari ha de dir 60 de 60 en versió 5.

    **Punt de no retorn:** quan el servidor 5 modifica l'estructura de la base de dades, ja no n'hi ha prou de reinstal·lar el 4. Tornar enrere vol dir restaurar la còpia i perdre els préstecs d'entremig. Per això el pas 2 es valida **la mateixa nit**, i no l'endemà amb gent al taulell.

## Preguntes de repàs

??? question "Un servidor amb dos processadors de 6 nuclis. Quants nuclis de Windows Server s'han de llicenciar?"
    16. En té 12, però el mínim és de 8 per processador i 16 per servidor.

??? question "La documentació diu que una funció és *deprecated*. Es pot fer servir?"
    Funciona i té suport, però no s'ha de triar per a res nou, i cal planificar-ne la substitució.

??? question "Deu persones avisen que no els va el correu. Quants tiquets i quina prioritat?"
    Una incidència principal, amb les altres vinculades. Impacte alt i urgència alta: crítica.

??? question "Un usuari truca a l'hora de plegar i dicta la contrasenya perquè li ho arregleu. Què feu?"
    No la feu servir i demaneu-li que la canviï. Es resol amb assistència remota, amb ell davant, o amb un compte d'administració propi.

??? question "Per què s'aprova una actualització primer per a un grup pilot?"
    Perquè, si falla, afecti cinc equips i no cinc-cents. El pilot ha de tenir equips variats i gent que avisi.

## Criteris d'avaluació

| Criteri | Apartat |
| --- | --- |
| 8a Instal·la programari específic segons la documentació tècnica. | 8.1, Complements |
| 8b Realitza instal·lacions desateses. | 8.4, 8.5 |
| 8c* Configura i utilitza un servidor d'actualitzacions, amb un grup pilot abans del desplegament general. | 8.6 |
| 8d Planifica protocols d'actuació per resoldre incidències. | 8.8 |
| 8e Segueix els protocols d'actuació per resoldre incidències. | 8.7, 8.8 |
| 8f Dóna assistència tècnica mitjançant la xarxa i documentant les incidències. | 8.7, 8.9 |
| 8g Elabora guies visuals i manuals per instruir en l'ús de sistemes operatius o aplicacions. | 8.2 |
| 8h Documenta les tasques realitzades. | 8.1, 8.7 |
| 8i* Interpreta documentació professional en llengua anglesa. | 8.1 |
