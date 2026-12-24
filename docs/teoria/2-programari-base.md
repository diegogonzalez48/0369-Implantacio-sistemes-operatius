# 2. Administració de programari de base

!!! abstract "Resultat d'aprenentatge"
    **RA2.** Configura el programari de base, atenent les necessitats d'explotació del sistema informàtic.

    A la pràctica: [Guia del laboratori · A2](../a2-comptes-xarxa.md).

## 2.1 Administració d'usuaris i grups locals

Un **compte** diu al sistema qui és cadascú, i un **grup** reuneix comptes que necessiten el mateix. Són **locals** quan només existeixen en un equip.

Per dins, el sistema no fa servir noms sinó números:

| | Linux | Windows |
| --- | --- | --- |
| Identificador d'usuari | **UID**: 0 és `root`; 1–999, serveis; des de 1000, persones | **SID**: `S-1-5-21-…-1001` |
| Identificador de grup | **GID** | SID també |
| On es desen els comptes | `/etc/passwd`, `/etc/group` | Base **SAM** |
| On es desen les contrasenyes | `/etc/shadow`, només resums | SAM, només resums |

Els permisos s'apunten als números. Per això, si s'esborra un compte i se'n crea un altre amb el mateix nom, **no recupera** els permisos: a Windows el SID nou és diferent. I a Linux pot passar el contrari: un usuari nou que hereta un UID antic es queda els fitxers de l'anterior.

### Els fitxers de Linux

```text title="Una línia de /etc/passwd"
marta:x:1001:1001:Marta Soler:/home/marta:/bin/bash
  │   │  │    │       │           │           └ intèrpret d'ordres
  │   │  │    │       │           └ directori personal
  │   │  │    │       └ nom complet
  │   │  │    └ GID del grup principal
  │   │  └ UID
  │   └ la contrasenya és a /etc/shadow
  └ nom
```

### Les ordres

| Tasca | Linux | Windows (PowerShell) |
| --- | --- | --- |
| Crear | `useradd -m -s /bin/bash marta` | `New-LocalUser marta` |
| Contrasenya | `passwd marta` | `Set-LocalUser marta -Password …` |
| Afegir a un grup | `usermod -aG catalogadors marta` | `Add-LocalGroupMember catalogadors -Member marta` |
| Bloquejar | `usermod -L marta` | `Disable-LocalUser marta` |
| Que caduqui un dia | `chage -E 2027-06-30 marta` | `Set-LocalUser marta -AccountExpires 2027-06-30` |
| Esborrar | `userdel -r marta` | `Remove-LocalUser marta` |
| Consultar | `id marta`, `getent passwd marta` | `Get-LocalUser`, `Get-LocalGroupMember` |

!!! warning "La `a` de `usermod -aG`"
    `usermod -G catalogadors marta` **substitueix** tots els grups secundaris. Si un d'ells era `sudo`, l'usuari deixa de ser administrador. L'opció `-a` (*append*) n'afegeix.

### El cicle de vida d'un compte

1. **Alta** amb una petició escrita: qui la demana, quina feina farà.
2. **Canvis** de lloc: treure els grups vells, no només afegir els nous.
3. **Baixa**: bloquejar el mateix dia, traspassar els fitxers i esborrar al cap d'un temps.

Els comptes oblidats són la porta preferida d'un atacant: ningú no nota que es fan servir.

## 2.2 Usuaris i grups predeterminats

| Funció | Linux | Windows |
| --- | --- | --- |
| Administrador absolut | `root` (UID 0) | `Administrador` (SID acabat en `-500`), desactivat a Windows 11 |
| Convidat | — | `Convidat`, desactivat |
| El sistema mateix | `root` | `SYSTEM` (`S-1-5-18`), amb més poder que l'administrador |
| Serveis | Un compte per servei: `www-data`, `postgres`, `sshd` | `LOCAL SERVICE`, `NETWORK SERVICE`, comptes virtuals `NT SERVICE\…` |
| Sense privilegis | `nobody` | — |

| Grup | Què permet |
| --- | --- |
| `sudo` (Ubuntu) o `wheel` (RHEL) | Executar ordres com a `root` |
| `adm` | Llegir registres del sistema |
| `docker` | Fer anar contenidors, que a la pràctica **equival a ser `root`** |
| **Administradors** | Control total de l'equip Windows |
| **Usuaris** | Ús normal, sense canviar el sistema |
| **Operadors de còpia de seguretat** | Llegir **tots** els fitxers, encara que els permisos diguin que no |
| **Usuaris d'escriptori remot** | Entrar per RDP |

A Windows també hi ha **identitats especials**, a les quals no s'afegeix ningú perquè s'hi pertany segons com s'entra: *Tothom*, *Usuaris autenticats*, *Xarxa*, *Interactiu*.

## 2.3 Seguretat de comptes d'usuari

### Mínim privilegi

Cada persona i cada servei han de tenir **el que necessiten i res més**. A la pràctica:

- Es treballa amb un compte normal i es puja de nivell només per a una tasca: `sudo` a Linux, **UAC** a Windows.
- Els administradors tenen **dos comptes**: el de cada dia i el d'administrar.
- Els serveis no corren mai com a `root` o `SYSTEM` si ho poden evitar.

`sudo` és millor que entrar com a `root` perquè queda escrit **qui** ha fet cada cosa, i perquè es pot concedir una sola ordre:

```text title="/etc/sudoers.d/cataleg (s'edita sempre amb visudo)"
marta  ALL=(root) /usr/bin/systemctl restart cataleg
```

### Contrasenyes

| Criteri antic | Criteri actual (NIST SP 800-63B-4) |
| --- | --- |
| 8 caràcters amb majúscula, número i símbol | **Longitud**: 15 o més si és l'únic factor |
| Canviar-la cada 90 dies | Només si hi ha indicis que s'ha filtrat |
| Pregunta secreta | No |
| — | Comparar amb llistes de contrasenyes conegudes |
| — | Permetre enganxar-la, per poder fer servir un **gestor de contrasenyes** |
| — | **Segon factor** sempre que es pugui |

Obligar a canviar-la sovint porta a `Primavera2026!`, `Estiu2026!`… que és fàcil d'endevinar.

El sistema no desa la contrasenya sinó un **resum** lent i amb **sal** (un valor aleatori diferent per a cada compte). Així, dues contrasenyes iguals donen resums diferents i provar-ne moltes surt car.

### Bloqueig per intents fallits

| Paràmetre | Què vol dir | Valor raonable |
| --- | --- | --- |
| **Llindar** | Errors abans de bloquejar | 10 |
| **Finestra** | Temps en què s'acumulen els errors | 15 min |
| **Durada** | Temps bloquejat | 15 min |

Un llindar de 3 bloqueja sobretot persones distretes i permet a un atacant deixar fora tota l'empresa: només ha de fallar tres vegades amb cada nom. És una **denegació de servei**.

### On es configura

| | Linux | Windows |
| --- | --- | --- |
| Qualitat | `pam_pwquality`, `/etc/security/pwquality.conf` | `secpol.msc` → *Directives de compte* |
| Bloqueig | `pam_faillock`, `/etc/security/faillock.conf` | Ídem, o `net accounts` |
| Caducitat | `chage`, `/etc/login.defs` | Ídem |

**PAM** (*Pluggable Authentication Modules*) és la peça de Linux que decideix com s'autentica cada programa. És una cadena de mòduls: `required` (ha de passar, però se segueix fins al final), `requisite` (si falla, s'atura) i `sufficient` (si passa, ja n'hi ha prou). Un error en aquests fitxers pot deixar fora tothom: es prova amb una altra sessió de `root` oberta.

## 2.4 Administració de perfils locals d'usuari

El **perfil** és l'entorn d'una persona: documents, escriptori, preferències.

| | Linux | Windows |
| --- | --- | --- |
| On | `/home/marta` | `C:\Users\marta` |
| Model per als nous | `/etc/skel` | `C:\Users\Default` |
| Comú a tothom | `/etc/profile`, `/etc/profile.d/` | `C:\Users\Public` i `C:\ProgramData` |
| Preferències | Fitxers ocults i `~/.config` | `NTUSER.DAT` (HKCU) i `AppData` |

A Windows es crea el primer cop que la persona entra, no en crear el compte. `AppData` té tres parts: `Roaming` (pot seguir l'usuari a un altre equip), `Local` (només d'aquest equip) i `LocalLow` (programes amb poca confiança).

Per treure un perfil de Windows **no s'esborra la carpeta**: queda l'entrada al registre i la persona entrarà amb un perfil temporal. Es fa des de *Propietats del sistema → Perfils d'usuari* o amb PowerShell.

| Tipus | On viu | Desa els canvis |
| --- | --- | --- |
| **Local** | A l'equip | Sí, només allà |
| **Mòbil** | En un servidor | Sí, a tot arreu. Vegeu [4.7](4-dominis.md#47-perfils-mobils-i-obligatoris) |
| **Obligatori** | En un servidor | No: sempre comença igual |
| **Temporal** | A l'equip | No: és senyal d'avaria |

## 2.5 Configuració del protocol TCP/IP en un client de xarxa

Un equip necessita quatre dades per navegar:

| Dada | Exemple | Sense això… |
| --- | --- | --- |
| **Adreça IP** | `192.0.2.20` | No hi ha xarxa |
| **Màscara** o prefix | `/24` (`255.255.255.0`) | No sap qui és a la seva xarxa |
| **Passarel·la** | `192.0.2.1` | Només arriba als veïns |
| **Servidor DNS** | `192.0.2.53` | Arriba a les adreces, però no als noms |

### Automàtica o fixa

| | DHCP | Fixa |
| --- | --- | --- |
| Per a | Equips d'usuari | Servidors, impressores, equips de xarxa |
| Avantatge | No cal tocar res | No canvia mai |
| Alternativa | **Reserva**: el servidor DHCP dona sempre la mateixa | |

Una adreça `169.254.x.x` vol dir que l'equip ha demanat adreça i no li ha contestat ningú (**APIPA**).

A IPv6, l'equip sol fer-se l'adreça sol (**SLAAC**) a partir del prefix que anuncia l'encaminador. Les que comencen per `fe80::` són d'enllaç local i només serveixen dins de la mateixa xarxa.

### Consultar i provar

| Què vull saber | Linux | Windows |
| --- | --- | --- |
| Adreces | `ip address` | `ipconfig /all`, `Get-NetIPConfiguration` |
| Rutes | `ip route` | `Get-NetRoute`, `route print` |
| Veïns | `ip neighbour` | `Get-NetNeighbor`, `arp -a` |
| Arriba? | `ping`, `tracepath` | `ping`, `tracert` |
| El port és obert? | `nc -vz servidor 443` | `Test-NetConnection servidor -Port 443` |
| Qui escolta aquí? | `ss -ltnup` | `Get-NetTCPConnection -State Listen` |

### Diagnosticar per capes

```text
 1. Cable o Wi-Fi?      ip link           (UP? DOWN?)
 2. Tinc adreça?        ip address        (169.254? cap?)
 3. Passarel·la?        ping 192.0.2.1
 4. Internet?           ping 9.9.9.9
 5. Noms?               resolvectl query example.org
 6. El servei?          nc -vz example.org 443
```

El primer pas que falla és on és el problema. Si el 4 va bé i el 5 no, és el DNS: no cal tocar res més.

## 2.6 Configuració de la resolució de noms

Les persones fan servir noms; la xarxa, adreces. Hi ha diversos mètodes i es proven **en ordre**:

| Mètode | Abast | Notes |
| --- | --- | --- |
| Fitxer **hosts** | Un equip | Mana sobre la resta. Útil per provar, impossible de mantenir en cent equips |
| **DNS** | Tot el món, o un domini intern | El normal |
| **mDNS** (`.local`) | La xarxa local | Sense servidor: impressores, equips domèstics |
| **LLMNR i NetBIOS** | La xarxa local, a Windows | Antics i insegurs: qualsevol pot respondre. S'han de desactivar |

| | Linux | Windows |
| --- | --- | --- |
| Fitxer hosts | `/etc/hosts` | `C:\Windows\System32\drivers\etc\hosts` |
| Ordre | `/etc/nsswitch.conf`, línia `hosts:` | Registre |
| Qui resol | `systemd-resolved` | Servei *Client DNS* |
| Consultar | `resolvectl query`, `dig` | `Resolve-DnsName` |
| Buidar la memòria cau | `resolvectl flush-caches` | `Clear-DnsClientCache` |

`getent hosts nom` fa la consulta **com ho farà un programa** (hosts i DNS), mentre que `dig` només pregunta al DNS. Si donen respostes diferents, mira el fitxer hosts.

<!-- carpeta: biblioteca -->
<!-- prova -->
```bash
$ getent hosts localhost | wc -l
1
```

**Noms complets.** `cataleg.biblio.example.org.` és un **FQDN**: equip, domini i, al final, el punt de l'arrel. Si s'escriu només `cataleg`, l'equip hi afegeix el **sufix de cerca** configurat.

## 2.7 Fitxers de configuració de xarxa

| Sistema | On | Qui ho aplica |
| --- | --- | --- |
| **Ubuntu** | `/etc/netplan/*.yaml` | Netplan, que ho passa a `systemd-networkd` (servidor) o a NetworkManager (escriptori) |
| **Debian** | `/etc/network/interfaces` | `ifupdown` |
| **RHEL, AlmaLinux** | `/etc/NetworkManager/system-connections/*.nmconnection` | NetworkManager (`nmcli`) |
| **Windows** | Registre, per interfície | `Get-NetIPAddress`, `netsh`, Configuració |

```yaml title="/etc/netplan/10-servidor.yaml"
network:
  version: 2
  ethernets:
    enp1s0:
      addresses: [192.0.2.20/24]
      routes:
        - to: default
          via: 192.0.2.1
      nameservers:
        addresses: [192.0.2.53]
        search: [biblio.example.org]
```

En YAML, el **sagnat** forma part del significat i s'ha de fer amb espais. `netplan try` aplica el canvi i, si en dos minuts ningú no el confirma, torna a l'anterior: és la manera de no quedar-se fora d'un servidor remot.

```powershell title="Windows"
New-NetIPAddress -InterfaceAlias Ethernet -IPAddress 192.0.2.30 -PrefixLength 24 -DefaultGateway 192.0.2.1
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 192.0.2.53
```

Altres fitxers útils a Linux: `/etc/hostname` (nom de l'equip), `/etc/services` (nom de cada port) i `/etc/resolv.conf`. Aquest últim, a Ubuntu, **el genera el sistema**: si s'edita a mà, el canvi es perd.

## 2.8 Optimització de sistemes per a ordinadors portàtils. Arxius de xarxa sense connexió

Un portàtil té tres problemes que un equip fix no té: la bateria, la xarxa que ve i va, i que es perd.

### Energia

| Estat | Què guarda | Consum |
| --- | --- | --- |
| **Suspensió** (S3) o **en espera modern** (S0) | Tot a la RAM | Poc |
| **Hibernació** (S4) | La RAM al disc | Cap |
| **Apagat** | Res | Cap |

| | Linux | Windows |
| --- | --- | --- |
| Perfil | `powerprofilesctl set power-saver` | `powercfg /list`, `powercfg /setactive` |
| Informe de bateria | `upower -d` | `powercfg /batteryreport` |
| Què l'impedeix dormir | `systemd-inhibit --list` | `powercfg /requests` |
| Què el gasta | `powertop` | *Configuració → Bateria* |

El que més consumeix és la **pantalla**. Abaixar-ne la brillantor estalvia més que qualsevol altre ajust.

### Seguretat

- **Xifratge complet del disc**: BitLocker o LUKS. Sense, qui troba el portàtil té els fitxers, encara que no sàpiga la contrasenya.
- Clau de recuperació guardada en un altre lloc.
- Bloqueig automàtic i perfil de xarxa **pública** fora de l'oficina, amb el tallafoc tancat.
- VPN per arribar als recursos de l'empresa.

### Arxius de xarxa sense connexió

Permeten treballar amb els fitxers d'un servidor encara que no hi hagi xarxa. Windows en guarda una còpia local i la **sincronitza** en tornar.

| Opció del recurs | Comportament |
| --- | --- |
| Manual | Cada persona tria què vol tenir sempre disponible |
| Automàtic | Es guarda tot el que s'obre |
| Mai | No es permet: per a dades confidencials o bases de dades |

El punt feble és el **conflicte**: si el fitxer ha canviat a les dues bandes, el sistema no sap quin és el bo i ho pregunta. No serveix per a fitxers que editen diverses persones alhora.

Avui moltes organitzacions ho resolen amb una eina de sincronització (OneDrive, Nextcloud), amb la mateixa idea i les mateixes limitacions.

## Complements

### Processos i serveis

Un **procés** és un programa en execució; un **servei** (o *dimoni*) és un procés que treballa sense ningú al davant i que arrenca amb el sistema.

| Tasca | Linux (`systemctl`) | Windows (PowerShell) |
| --- | --- | --- |
| Estat | `status cron` | `Get-Service Spooler` |
| Engegar, aturar | `start`, `stop`, `restart` | `Start-Service`, `Stop-Service` |
| Que arrenqui amb el sistema | `enable`, `disable` | `Set-Service Spooler -StartupType Automatic` |
| Que no arrenqui de cap manera | `mask` | `-StartupType Disabled` |
| Tornar a llegir la configuració | `reload` | (depèn del servei) |
| Què ha fallat | `systemctl --failed`, `journalctl -u cron` | Visor d'esdeveniments, *Sistema* |

`start` i `enable` són coses diferents: `start` és ara, `enable` és a partir del pròxim inici. `enable --now` fa les dues.

**Cada servei engegat és superfície d'atac.** Si no se sap per a què serveix, s'investiga; si no cal, s'atura.

### Màquines virtuals per provar

Una **màquina virtual** permet provar un canvi, trencar-ho tot i tornar a una **instantània** (*snapshot*).

| Xarxa de la màquina | Veu internet | La veuen des de fora | Per a |
| --- | --- | --- | --- |
| NAT | Sí | No | Descarregar i actualitzar |
| Pont (*bridge*) | Sí | Sí, com un equip més | Donar servei |
| Interna o aïllada | No | Només les altres màquines | Proves de domini, de DHCP o de seguretat |

Una instantània no és una còpia de seguretat: depèn del mateix disc que la màquina.

### Glossari

| Terme | Definició |
| --- | --- |
| **PAM** | Mòduls que decideixen com s'autentica a Linux |
| **SID** | Identificador únic d'un compte de Windows |
| **UAC** | Avís de Windows abans de donar permisos d'administrador a un programa |
| **Sal** | Valor aleatori que s'afegeix a la contrasenya abans de fer-ne el resum |
| **FQDN** | Nom d'equip complet, amb el domini |

## Aprofundiment

### L'UID que torna

A [2.1](#21-administracio-dusuaris-i-grups-locals) dèiem que els permisos s'apunten a números. Això és el que passa a Linux si s'esborra un compte i es dona d'alta una altra persona:

```text title="Laboratori: en Joan plega i arriba algú altre"
# id -u joan
30058
# ls -l /srv/informe-joan.txt
-rw------- 1 joan joan 7 … /srv/informe-joan.txt
# userdel -r joan
# ls -ln /srv/informe-joan.txt
-rw------- 1 30058 30068 7 … /srv/informe-joan.txt      ← fitxer orfe
# useradd -m nou && id -u nou
30058
# sudo -u nou cat /srv/informe-joan.txt
secret
```

`userdel -r` només esborra el directori personal i la bústia. La resta de fitxers queden **orfes**, i el sistema reutilitza el primer número lliure. Per això, en una baixa, es bloqueja primer, es busquen els fitxers i s'esborra al final:

```bash
$ sudo find / -xdev -uid 30058 -ls          # abans d'esborrar el compte
$ sudo find / -xdev -nouser -ls             # els orfes que ja hi ha
```

### Una lletra que treu l'administrador

```text title="usermod sense -a"
# id marta
uid=30057(marta) gid=30067(marta) groups=30067(marta),4(adm),27(sudo)
# usermod -G catalogadors marta
# id marta
uid=30057(marta) gid=30067(marta) groups=30067(marta),30066(catalogadors)
```

No hi ha cap avís. I si la Marta tenia una sessió oberta, encara hi pot fer servir `sudo` una estona, perquè els grups es llegeixen **en entrar**: l'error es descobreix l'endemà.

### Per a què serveix la sal

La mateixa contrasenya, amb dues sals:

<!-- prova -->
```bash
$ openssl passwd -6 -salt sal-aina Mateixa-frase | cut -c1-34
$6$sal-aina$TyNlyDDxNg9XyXWOChdyzw
$ openssl passwd -6 -salt sal-bila Mateixa-frase | cut -c1-34
$6$sal-bila$R2dfUVhAgnQkwqMqCWep92
```

Sense sal, qui robés el fitxer veuria de seguida quines persones comparteixen contrasenya, i podria fer servir taules calculades abans. Amb sal, ha d'atacar els comptes d'un en un. El prefix diu l'algorisme: `$6$` és SHA-512 i `$y$`, **yescrypt**, el que fan servir avui Debian i Ubuntu, que a més ocupa memòria expressament per complicar els atacs amb targetes gràfiques.

### Complexa no vol dir bona

`pwscore` puntua de 0 a 100 amb les regles de `pam_pwquality`:

| Contrasenya | Resultat |
| --- | --- |
| `martasoler`, per a l'usuària `marta` | Rebutjada: conté el nom de l'usuària |
| `Estiu2026!` | **65**: acceptada |
| `quatre peixos blaus corren` | 100 |

`Estiu2026!` passa el filtre i és de les primeres que provaria un atacant: estació, any i signe. Les regles compten lletres i símbols; no saben què fa servir la gent. Per això la norma actual demana **longitud** i **comparar amb llistes de contrasenyes conegudes**.

### Una màscara equivocada: funciona a estones

És una de les avaries més difícils de veure, perquè part de la xarxa respon. Al laboratori hi ha tres equips al mateix cable. Al tercer li hem posat `/25` en lloc de `/24`:

| Des de | Cap a | Resultat |
| --- | --- | --- |
| A `192.0.2.20/24` | B `192.0.2.130/24` | Respon |
| A `192.0.2.20/24` | C `192.0.2.140/25` | **100 % de pèrdua** |
| C `192.0.2.140/25` | B `192.0.2.130/24` | Respon |
| C `192.0.2.140/25` | A `192.0.2.20/24` | `Network is unreachable` |

C creu que la seva xarxa va de `.128` a `.255`:

<!-- prova -->
```bash
$ python3 -c "import ipaddress as i; c=i.ip_interface('192.0.2.140/25').network; print(c, [str(a) for a in map(i.ip_address, ('192.0.2.130','192.0.2.20')) if a in c])"
192.0.2.128/25 ['192.0.2.130']
```

Fixa't en els dos errors. C ho sap de seguida, perquè no té cap ruta cap a A. En canvi, A envia el paquet, **arriba**, i qui no pot contestar és C: a A només veu silenci. Quan un `ping` falla sense explicació, s'ha de mirar **també la tornada**.

### Diagnòstic ràpid

| Símptoma | Causa probable | Comprovació |
| --- | --- | --- |
| Navega per adreça i no per nom | DNS | `resolvectl status` |
| Resol diferent `dig` que el navegador | Línia vella a `/etc/hosts` | `getent hosts nom` |
| Xarxa bona a estones, amb desconnexions | Dos equips amb la mateixa adreça | `ip neighbour`: la MAC va canviant |
| `sudo` diu que l'usuari no hi és | S'ha tret del grup, o no ha tornat a entrar | `id usuari` (el que diu el sistema) i `id` (el de la sessió) |
| El servei s'engega a mà i no en arrencar | Falta `enable` | `systemctl is-enabled` |
| El servei cau de seguida | Configuració o permisos | `journalctl -u nom -n 50` |

## Exercicis resolts

??? example "1. Un equip té `192.0.2.70/26` i passarel·la `192.0.2.1`. Navega?"
    No. Amb `/26` les xarxes van de 64 en 64: la seva és `192.0.2.64/26`, de `.65` a `.126`. La passarel·la `.1` és en una **altra** xarxa, i l'equip no pot arribar a qui l'hauria de treure d'allà.

    O la màscara és `/24` i algú s'ha equivocat, o la passarel·la ha de ser dins del rang, per exemple `192.0.2.65`. Es pregunta quin és el pla d'adreces; no es canvia a l'atzar fins que funciona.

??? example "2. Escriu el procediment de baixa d'una persona, amb ordres, per a un servidor Linux."
    ```bash
    $ sudo usermod --lock --expiredate 1 joan        # ni contrasenya ni clau SSH
    $ sudo loginctl terminate-user joan               # tanca el que té obert
    $ sudo crontab -l -u joan                         # tasques programades?
    $ sudo find / -xdev -user joan -print > joan.txt  # què és seu
    ```

    Després es traspassen els fitxers a qui digui el responsable, es guarda el directori personal el temps que marqui la norma i, al final, `userdel`.

    El detall important és `--expiredate 1`: `usermod -L` només invalida la **contrasenya**. Amb una clau SSH autoritzada es podria continuar entrant.

??? example "3. Vols que la Marta pugui llegir registres i afegeixes a sudoers `marta ALL=(root) /usr/bin/less /var/log/*`. Quin problema hi ha?"
    Dos:

    - `less` permet **executar ordres** des de dins. Com que corre com a `root`, la Marta en treu un intèrpret d'ordres de `root`. Passa el mateix amb editors, paginadors i moltes eines.
    - Amb el `sudo` clàssic, el `*` accepta més del que sembla, com ara `/var/log/../../etc/shadow`. El `sudo-rs` d'Ubuntu 26.04 és més estricte: només admet el comodí com a últim argument sencer. La mateixa regla pot fer coses diferents en dos servidors.

    La solució bona és no fer servir `sudo`: afegir-la al grup **`adm`**, que ja pot llegir els registres. Abans de donar una ordre amb `sudo`, la pregunta és «què més sap fer aquest programa?».

??? example "4. Has de canviar l'adreça d'un servidor que és a 40 km. Com ho fas sense haver-hi d'anar?"
    1. Comprovar que hi ha una **segona via**: consola de l'hipervisor o targeta de gestió.
    2. Editar el YAML i validar-lo amb `sudo netplan generate`, que només en comprova la sintaxi.
    3. `sudo netplan try --timeout 120`: aplica el canvi i, si no es confirma, torna enrere.
    4. Obrir una **sessió nova** a l'adreça nova. Si entra, confirmar a la primera. Si l'antiga es talla i no hi ha confirmació, en dos minuts tot torna a ser com abans.
    5. Actualitzar el DNS, el monitoratge i la documentació.

    La sessió nova és la prova bona: la que ja és oberta pot continuar viva encara que ningú més no pugui entrar.

## Preguntes de repàs

??? question "S'ha esborrat per error el compte d'en Joan i se n'ha creat un altre amb el mateix nom. No pot obrir els seus documents. Per què?"
    Els permisos estan donats al SID antic. El compte nou en té un de diferent, encara que el nom sigui igual. S'han de tornar a donar els permisos, o canviar el propietari.

??? question "Un equip arriba a `9.9.9.9` però no a `example.org`. On és el problema?"
    A la resolució de noms: servidor DNS mal configurat, caigut o filtrat.

??? question "Per què un llindar de bloqueig de 3 intents pot ser pitjor que un de 10?"
    Bloqueja gent que s'equivoca i dona a un atacant una manera fàcil de deixar fora tothom. Amb contrasenyes llargues, 10 intents no serveixen per endevinar-ne cap.

??? question "Has canviat el fitxer de Netplan d'un servidor remot. Quina ordre fas servir i per què?"
    `netplan try`: si el canvi talla la connexió i no es pot confirmar, es desfà sol.

??? question "Quina diferència hi ha entre `systemctl stop` i `systemctl disable`?"
    `stop` l'atura ara, però tornarà a arrencar amb el sistema. `disable` fa que no arrenqui més, però ara continua en marxa.

## Criteris d'avaluació

| Criteri | Apartat |
| --- | --- |
| 2a Planifica, crea i configura comptes d'usuari, grups, perfils i polítiques de contrasenyes locals. | 2.1–2.4 |
| 2b Assegura l'accés al sistema mitjançant l'ús de directives de compte i directives de contrasenyes. | 2.3 |
| 2c Actua sobre els serveis i processos en funció de les necessitats del sistema. | Complements, 6.6 |
| 2d Instal·la, configura i verifica protocols de xarxa. | 2.5, 2.7 |
| 2e Analitza i configura els diferents mètodes de resolucions de noms. | 2.6 |
| 2f Optimitza l'ús dels sistemes operatius per a sistemes portàtils. | 2.8 |
| 2g Utilitza màquines virtuals per realitzar tasques de configuració de sistemes operatius. | Complements |
| 2h Documenta les tasques de configuració del programari de base. | Complements d'1 |
