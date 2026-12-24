# 1. Instal·lació de programari lliure i propietari

<!-- carpeta: biblioteca -->

!!! abstract "Resultat d'aprenentatge"
    **RA1.** Instal·la sistemes operatius, analitzant-ne les característiques i interpretant-ne la documentació tècnica.

    A la pràctica: [Guia del laboratori · A1](../a1-installar.md).

## 1.1 Estructura d'un sistema informàtic

Un **sistema informàtic** és el conjunt de maquinari, programari, dades i persones que tracta informació. Si en falla una part, falla tot.

| Element | Què fa | Exemples |
| --- | --- | --- |
| **Processador (CPU)** | Executa instruccions | Nuclis, memòria cau, instruccions de virtualització |
| **Memòria principal (RAM)** | Guarda el que s'està fent servir. Es perd en apagar | DDR5 |
| **Emmagatzematge** | Guarda el que ha de durar | SSD NVMe, disc dur |
| **Entrada i sortida** | Comunica amb l'exterior | Xarxa, pantalla, teclat |
| **Busos** | Uneixen les peces | PCIe, SATA, USB |
| **Firmware** | Engega el maquinari i busca un sistema operatiu | UEFI |
| **Sistema operatiu** | Reparteix el maquinari entre els programes | Linux, Windows |
| **Aplicacions** | Fan la feina de l'usuari | Navegador, base de dades |

El programari s'organitza en **capes**, i cada una només parla amb la de sota:

```text
  persona ─► aplicacions ─► biblioteques ─► nucli ─► controladors ─► maquinari
```

Per això el mateix programa funciona amb discos de marques diferents: qui sap com és el disc és el controlador, no el programa.

### Memòria: per què n'hi ha de tantes menes

| Nivell | Temps d'accés orientatiu | Capacitat habitual |
| --- | --- | --- |
| Memòria cau de la CPU | 1–20 ns | MB |
| RAM | 100 ns | GB |
| SSD NVMe | 100 µs (mil vegades més que la RAM) | TB |
| Disc dur | 10 ms (cent mil vegades més) | Desenes de TB |

Quan la RAM s'acaba, el sistema passa dades al disc (**memòria d'intercanvi**, *swap*). La taula explica per què aleshores tot va a pas de tortuga.

## 1.2 Arquitectura d'un sistema operatiu

El **nucli** (*kernel*) és la part que sempre és a la memòria i que té el control del maquinari. Tota la resta (intèrpret d'ordres, escriptori, eines) són programes que en fan ús.

### Mode nucli i mode usuari

El processador té dos nivells de privilegi:

| | Mode usuari | Mode nucli |
| --- | --- | --- |
| Qui hi corre | Aplicacions i la majoria de serveis | Nucli i controladors |
| Pot tocar el maquinari | No | Sí |
| Si falla | Es tanca aquell programa | Cau tot el sistema: *kernel panic* o pantalla d'error |

Un programa que vol llegir un fitxer no toca el disc: fa una **crida al sistema** (*syscall*) i el nucli ho fa per ell, després de comprovar que en té permís. Aquesta frontera és la base de tota la seguretat que veurem.

### Tipus de nucli

| Tipus | Idea | Avantatge | Inconvenient | Exemple |
| --- | --- | --- | --- | --- |
| **Monolític** | Tot en un sol espai, amb mòduls que es carreguen i es descarreguen | Rapidesa | Un controlador dolent ho fa caure tot | Linux |
| **Micronucli** | El mínim al nucli; controladors i fitxers, fora | Aïllament | Més comunicació interna | QNX, seL4 |
| **Híbrid** | Disseny de micronucli amb molts serveis dins del nucli | Compromís | Més complex | Windows NT, XNU (macOS) |

## 1.3 Funcions d'un sistema operatiu

| Funció | Què resol | On es veu |
| --- | --- | --- |
| **Gestió de processos** | Molts programes, pocs processadors | Prioritats, estats, planificador |
| **Gestió de memòria** | Que cap programa no llegeixi la d'un altre | Memòria virtual, paginació, *swap* |
| **Gestió de fitxers** | Trobar i desar dades amb nom | Directoris, permisos |
| **Gestió d'entrada i sortida** | Maquinari divers amb una sola manera de fer-lo servir | Controladors |
| **Xarxa** | Comunicar-se amb altres equips | Pila TCP/IP, tallafoc |
| **Seguretat** | Qui pot fer què | Comptes, permisos, auditoria |
| **Interfície** | Que persones i programes li puguin demanar coses | Terminal, escriptori, API |

**Exemple.** En obrir un document, el sistema crea un procés, li dona memòria, comprova els permisos, demana els blocs al disc, els deixa a la memòria cau i dibuixa la finestra. Si el document és en un servidor, també hi intervé la xarxa.

## 1.4 Tipus de sistemes operatius

| Criteri | Tipus | Exemples |
| --- | --- | --- |
| **Ús** | Escriptori | Windows 11, Ubuntu Desktop, macOS |
| | Servidor | Windows Server, Ubuntu Server, RHEL, AlmaLinux, Debian |
| | Mòbil | Android, iOS |
| | Encastat i temps real | FreeRTOS, QNX, Zephyr |
| | Hipervisor | Proxmox VE, VMware ESXi |
| **Usuaris** | Monousuari o **multiusuari** | Gairebé tots els actuals són multiusuari |
| **Tasques** | Monotasca o **multitasca** | Ídem |
| **Llicència** | Lliure o propietari | Linux, FreeBSD / Windows, macOS |
| **Suport** | De llarga durada (LTS) o contínua (*rolling*) | Ubuntu LTS / Arch Linux |

### Escriptori i servidor

Comparteixen nucli. Canvia què porten instal·lat, com estan ajustats i quant de temps tenen suport.

| | Escriptori | Servidor |
| --- | --- | --- |
| Prioritat | Que respongui de pressa a qui hi ha davant | Que atengui molta gent sense aturar-se |
| Entorn gràfic | Sí | Millor sense: menys memòria, menys actualitzacions, menys superfície d'atac |
| Reinicis | Quan convé | Planificats |
| Administració | Al davant | A distància |

### Com es tria

1. **L'aplicació mana.** Quins sistemes admet el programa que s'ha de fer servir?
2. **Suport.** Fins quan rep correccions de seguretat? Un sistema sense suport no s'instal·la.
3. **Maquinari.** Compleix els requisits? Hi ha controladors?
4. **Persones.** Qui el mantindrà i què sap fer?
5. **Cost total.** Llicències, formació, hores i migració.

## 1.5 Tipus d'aplicacions

| Tipus | Funció | Exemples |
| --- | --- | --- |
| **De sistema** | Fer funcionar i administrar l'equip | Eines de disc, tallafoc |
| **De programació** | Crear altres programes | Compiladors, editors |
| **D'aplicació** | Feina de l'usuari | Ofimàtica, disseny, gestió |

També es poden classificar per la manera com arriben:

| Forma | Com és | Exemple |
| --- | --- | --- |
| **Nativa** | Instal·lada a l'equip, compilada per a aquell sistema | Paquet `.deb`, instal·lador `.msi` |
| **Portable** | S'executa sense instal·lar | Un directori en un llapis |
| **Web** | Al navegador | Correu web |
| **Client/servidor** | Una part a cada banda | Base de dades |
| **En contenidor o caixa de sorra** | Amb les seves biblioteques i aïllada de la resta | Flatpak, Snap, MSIX, Docker |

## 1.6 Llicències i tipus de llicències

La **llicència** és el contracte que diu què es pot fer amb un programa. Tenir-ne una còpia no vol dir poder-la fer servir.

### Programari lliure

Dona quatre llibertats: **usar-lo** per a qualsevol cosa, **estudiar-lo** i modificar-lo, **redistribuir-lo** i **distribuir-ne les modificacions**. *Lliure* no vol dir *gratuït*: Red Hat cobra per la subscripció i el programari és lliure.

| Llicència | Què obliga a fer si es distribueix | Exemples |
| --- | --- | --- |
| **GPL** (*copyleft* fort) | Publicar el codi derivat amb la mateixa llicència | Linux (v2), Bash i Samba (v3) |
| **LGPL** (*copyleft* feble) | Només els canvis de la biblioteca | glibc |
| **AGPL** | Com la GPL, i també si es dona servei per xarxa | Nextcloud |
| **MIT, BSD, Apache 2.0** (permissives) | Conservar l'avís d'autoria | OpenSSH, Kubernetes |

### Programari propietari

| Modalitat | Condicions |
| --- | --- |
| **OEM** | Ve amb l'equip i no es pot passar a un altre |
| **Al detall** (*retail*) | Es compra a part i es pot traslladar |
| **Per volum** | Moltes còpies amb un sol contracte |
| **Per a educació** | Preu o condicions per a centres, sense ús comercial |
| **Subscripció** | Es paga per temps. Si s'acaba, deixa de funcionar o de rebre actualitzacions |
| **Avaluació** | Completa durant uns dies, només per provar |
| **Gratuïta** (*freeware*) | No es paga, però el codi és tancat i les condicions poden excloure l'empresa |

Els errors cars són sempre els mateixos: fer servir a l'empresa un programa gratuït només per a ús personal, clonar un equip OEM en un altre, o comptar servidors i oblidar les [llicències de client](8-incidencies.md#83-llicencies-de-client-i-llicencies-de-servidor).

## 1.7 Gestors d'arrencada

Un **gestor d'arrencada** és el programa que el firmware executa i que carrega el nucli del sistema operatiu.

### Del botó al sistema

```text
 firmware UEFI ─► partició EFI ─► gestor d'arrencada ─► nucli ─► primer procés ─► serveis
                  (FAT32)         GRUB / bootmgfw        │
                                                         └─ Linux: initramfs ─► systemd
                                                            Windows: smss ─► wininit, services
```

| | BIOS antiga | UEFI |
| --- | --- | --- |
| On busca | Primer sector del disc (MBR, 512 bytes) | Fitxers `.efi` a la **partició EFI** |
| Taula de particions | MBR: 4 primàries i fins a 2 TiB | GPT: 128 particions i discos enormes |
| Diversos sistemes | Es trepitgen el sector | Cada un té el seu directori i una entrada al firmware |
| Verificació | Cap | **Secure Boot** |

### Secure Boot

El firmware només executa programes signats per una clau en què confia. Microsoft signa el seu gestor i també un petit carregador, **shim**, que les distribucions de Linux fan servir per carregar GRUB i el nucli amb les seves pròpies claus.

!!! warning "Els certificats del 2011 han caducat"
    Els certificats de Microsoft amb què es van fabricar els equips durant més d'una dècada van caducar entre el juny i l'octubre de 2026. Els equips **continuen arrencant**, però si no han rebut els de 2023 ja no poden instal·lar noves correccions
    de l'arrencada. Cal tenir el firmware i el sistema al dia, també a les màquines virtuals.

### GRUB i Windows Boot Manager

| | GRUB 2 | Windows Boot Manager |
| --- | --- | --- |
| Configuració | `/etc/default/grub` i `/etc/grub.d/` | Base **BCD** |
| Es canvia amb | `update-grub` (genera `/boot/grub/grub.cfg`) | `bcdedit`, `bcdboot` |
| Opció d'emergència | Opcions avançades: nuclis anteriors i mode de recuperació | Entorn de recuperació (WinRE) |

Amb **arrencada dual**, s'instal·la primer Windows i després Linux: GRUB pot oferir Windows al menú, però Windows no té en compte ningú més. Avui una màquina virtual sol ser millor idea.

## 1.8 Consideracions prèvies a la instal·lació de sistemes operatius lliures i propietaris

Deu minuts de preparació estalvien una tarda.

| Pregunta | Per què |
| --- | --- |
| El maquinari compleix els **requisits**? | Els mínims fan que arrenqui; els recomanats, que es pugui treballar |
| És **compatible**? | Controladors de xarxa i de disc, sobretot en equips molt nous o molt vells |
| Hi ha **dades** al disc? | Còpia, i comprovar que es pot restaurar |
| Quina **taula de particions** i quin esquema? | Canviar-ho després costa |
| Quin **nom**, quina adreça, a quina xarxa? | Un servidor no pot dir-se `DESKTOP-7F3K` |
| Tenim **llicència**? | Edició i clau |
| La **imatge** és autèntica? | Vegeu a sota |
| Com es torna **enrere**? | Instantània, imatge o equip vell guardat |

### Esquemes de particions habituals

| | Linux amb UEFI | Windows amb UEFI |
| --- | --- | --- |
| Arrencada | EFI, FAT32, 512 MB–1 GB | EFI, FAT32, 100–300 MB |
| Reservada | — | MSR, 16 MB |
| Sistema | `/` en ext4, sovint sobre LVM | `C:` en NTFS |
| Intercanvi | Fitxer o partició de *swap* | Fitxer `pagefile.sys` |
| Recuperació | — | Partició WinRE, al final del disc |
| Dades | `/home`, `/srv` o `/var` a part, si convé | Un altre volum (`D:`) |

Separar les dades del sistema permet reinstal·lar sense perdre-les i evita que un registre que creix deixi el sistema sense espai.

### Comprovar la imatge

Una imatge modificada és una porta oberta abans de començar. S'ha de comprovar que és **íntegra** (el resum coincideix) i **autèntica** (el resum està signat per qui toca).

```bash
$ sha256sum -c SHA256SUMS --ignore-missing
$ gpg --verify SHA256SUMS.gpg SHA256SUMS
```

Amb el resum sol no n'hi ha prou: qui pot canviar la imatge al servidor també pot canviar el fitxer de resums. La signatura no la pot falsificar.

## 1.9 Instal·lació de sistemes operatius. Requisits, versions i llicències

### Requisits

| Sistema | CPU | RAM | Disc | Altres |
| --- | --- | --- | --- | --- |
| **Windows 11** | 64 bits de la llista compatible, 1 GHz, 2 nuclis | 4 GB | 64 GB | UEFI amb Secure Boot i TPM 2.0 |
| **Windows Server 2025** | 64 bits a 1,4 GHz amb SSE4.2, POPCNT i traducció d'adreces de segon nivell | 2 GB amb escriptori | 32 GB | TPM 2.0 només per a algunes funcions, com BitLocker |
| **Ubuntu Server 26.04** | 64 bits | 1,5 GB | 4–5 GB | — |
| **Ubuntu Desktop 26.04** | 2 nuclis a 2 GHz | 6 GB | 25 GB | — |

Són mínims oficials. Amb els mínims, un servidor engega i poca cosa més.

### Versions i suport

| Sistema | Ritme | Suport |
| --- | --- | --- |
| **Ubuntu LTS** | Cada dos anys, a l'abril dels anys parells | 5 anys, ampliables amb Ubuntu Pro |
| **Ubuntu intermèdia** | Cada sis mesos | 9 mesos: no és per a servidors |
| **Debian** | Uns dos anys | 3 anys, més 2 de suport de llarga durada |
| **RHEL i AlmaLinux** | Uns tres anys | 10 anys |
| **Windows 11** | Una versió l'any | 24 mesos (Home, Pro i Pro Education) o 36 (Enterprise i Education) |
| **Windows Server LTSC** | Uns tres anys | 5 anys de suport estàndard i 5 d'ampliat. La versió 2025, fins al novembre de 2034 |

### Edicions de Windows

| Edició | Es pot unir a un domini | BitLocker complet | Per a |
| --- | --- | --- | --- |
| Home | No | No | Casa |
| Pro i Pro Education | Sí | Sí | Empresa petita i centres |
| Enterprise i Education | Sí | Sí | Organitzacions grans |

I de Windows Server: **Standard** (dret a dues màquines virtuals per servidor amb la llicència completa) i **Datacenter** (sense límit). Totes dues es poden instal·lar en mode **Server Core**, sense escriptori, que és el recomanat, o amb **experiència d'escriptori**.

### Fases d'una instal·lació

1. Arrencar des del suport: llapis USB, imatge ISO en una màquina virtual o xarxa (PXE).
2. Idioma, teclat i zona horària.
3. Disc i particions. **És el moment en què es perden dades.**
4. Còpia de fitxers i instal·lació del gestor d'arrencada.
5. Nom de l'equip, compte d'administració i xarxa.
6. Primer inici: actualitzacions, controladors, hora correcta i una instantània.

L'hora sembla un detall i no ho és: amb el rellotge malament fallen els certificats, els dominis i la interpretació dels registres.

## 1.10 Instal·lació/desinstal·lació d'aplicacions. Requisits, versions i llicències

### Repositoris i instal·ladors

Un **gestor de paquets** baixa el programa d'un **repositori** de confiança, en comprova la signatura, hi afegeix les **dependències** i apunta quins fitxers ha posat, per poder-los treure.

| | Gestor de paquets | Instal·lador baixat del web |
| --- | --- | --- |
| Origen | Repositori signat | El que l'usuari trobi al cercador |
| Dependències | Automàtiques | A mà, o dins del paquet |
| Actualitzacions | Totes juntes | Cada programa la seva, si en té |
| Desinstal·lar | Net | Depèn |

| Tasca | Debian i Ubuntu (APT) | RHEL i AlmaLinux (DNF) | Windows (WinGet) |
| --- | --- | --- | --- |
| Actualitzar l'índex | `apt update` | (automàtic) | `winget source update` |
| Buscar | `apt search nginx` | `dnf search nginx` | `winget search firefox` |
| Instal·lar | `apt install nginx` | `dnf install nginx` | `winget install --id Mozilla.Firefox` |
| Informació i versió | `apt show nginx` | `dnf info nginx` | `winget show --id Mozilla.Firefox` |
| Actualitzar-ho tot | `apt upgrade` | `dnf upgrade` | `winget upgrade --all` |
| Treure | `apt remove` (o `purge`, també la configuració) | `dnf remove` | `winget uninstall` |

A Linux també hi ha formats independents de la distribució: **Snap** i **Flatpak**. A Windows, **MSI** (el clàssic, que es pot desplegar per directiva) i **MSIX** (aïllat i amb desinstal·lació neta).

### Abans d'instal·lar

- **Origen:** repositori oficial o web del fabricant, mai un portal de descàrregues.
- **Requisits:** versió del sistema, arquitectura i dependències.
- **Llicència:** es pot fer servir en una empresa?
- **Suport:** quan es va publicar l'última versió? Qui corregeix els errors?
- **Permisos:** demana ser administrador? Per a què?

## 1.11 Actualització de sistemes operatius i aplicacions

| Tipus | Què porta | Urgència |
| --- | --- | --- |
| **De seguretat** | Tanca un forat | Dies; hores si s'està explotant |
| **De correcció** | Arregla errors | La finestra de manteniment següent |
| **De funcions** | Novetats | Després de provar-les |
| **De versió** | Un altre sistema | Projecte, amb còpia i pla de tornada |

### Un bon procés

```text
 avís ─► equips de prova ─► grup pilot ─► la resta ─► comprovar qui falta
              │ (1 dia)        │ (2–7 dies)
              └── falla? ──────┴──► aturar, desinstal·lar i informar
```

- **Automàtiques** per a les de seguretat. A Ubuntu ho fa `unattended-upgrades`; a Windows, Windows Update amb una directiva.
- Una actualització que demana **reinici** no està aplicada fins que es reinicia. A Ubuntu, ho diu l'existència de `/var/run/reboot-required`.
- **Tornar enrere:** instantània de la màquina, versió anterior del paquet o desinstal·lar l'actualització des de Configuració.

No actualitzar també és una decisió, i sol ser la pitjor: molts atacs massius aprofiten errors que ja tenien correcció.

## 1.12 Fitxers d'inici de sistemes operatius

| Fase | Linux | Windows |
| --- | --- | --- |
| Gestor d'arrencada | `/boot/efi/EFI/ubuntu/shimx64.efi`, `/boot/grub/grub.cfg` | `\EFI\Microsoft\Boot\bootmgfw.efi`, base `BCD` |
| Nucli | `/boot/vmlinuz-…` | `C:\Windows\System32\ntoskrnl.exe` (el carrega `winload.efi`) |
| Controladors per trobar el disc | `/boot/initrd.img-…` (*initramfs*) | Els marcats com a d'arrencada al registre |
| Primer procés | `systemd` (PID 1) | `smss.exe`, després `wininit.exe` i `services.exe` |
| Què s'engega | Unitats de `/etc/systemd/system` i `/usr/lib/systemd/system` | Clau `HKLM\SYSTEM\CurrentControlSet\Services` |
| Discos a muntar | `/etc/fstab` | Gestor de volums |
| Inici de cada usuari | `~/.profile`, `~/.bashrc` | Carpeta *Inici* i claus `Run` del registre |

L'*initramfs* resol un problema d'ou i gallina: per llegir el disc cal un controlador que és al disc. Per això el gestor d'arrencada carrega, amb el nucli, un petit sistema de fitxers en memòria que ja el porta.

### On es trenca

| Símptoma | Fase | Per on començar |
| --- | --- | --- |
| No surt res, o el menú del firmware | Firmware o partició EFI | Ordre d'arrencada, entrada UEFI |
| Consola `grub>` o `grub rescue>` | GRUB no troba la seva configuració | Arrencar amb un suport i reinstal·lar GRUB |
| Pantalla de WinRE en bucle | Gestor o BCD | Reparació d'inici, `bcdboot` |
| `Kernel panic` o error d'aturada | Nucli o controlador | Nucli anterior; mode segur |
| Es queda en **mode d'emergència** | Muntatge: una línia dolenta a `/etc/fstab` | `journalctl -xb`, corregir-la |
| Arrenca, però falta un servei | Serveis | `systemctl --failed`; Visor d'esdeveniments |

## 1.13 Registre del sistema

La paraula vol dir dues coses diferents.

### El Registre de Windows: la configuració

És una base de dades jeràrquica amb la configuració del sistema, dels programes i dels usuaris.

| Branca | Què hi ha | On es desa |
| --- | --- | --- |
| `HKEY_LOCAL_MACHINE` (HKLM) | L'equip: maquinari, serveis, programari | `C:\Windows\System32\config\` (`SYSTEM`, `SOFTWARE`, `SAM`, `SECURITY`) |
| `HKEY_USERS` (HKU) | Tots els usuaris carregats | `NTUSER.DAT` de cada perfil |
| `HKEY_CURRENT_USER` (HKCU) | L'usuari actual: és una drecera a dins d'HKU | Ídem |
| `HKEY_CLASSES_ROOT` (HKCR) | Tipus de fitxer i programes que els obren | Combinació d'HKLM i HKCU |

Es consulta amb `regedit`, `reg query` o PowerShell, que el tracta com un disc: `Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'`. Abans de tocar-lo, s'**exporta la clau**. Els «netejadors de registre» no acceleren res i trenquen coses.

A Linux no hi ha un equivalent únic: la configuració són **fitxers de text** a `/etc` i, per a cada persona, fitxers ocults al seu directori. Es poden comparar, copiar i posar en control de versions.

### El registre d'esdeveniments: què ha passat

És el diari del sistema. A Linux, `journalctl` i `/var/log`; a Windows, el Visor d'esdeveniments. Es desenvolupa a [6.4](6-rendiment.md#64-registre-de-successos) i [7.4](7-auditories.md#74-registre-del-sistema-operatiu).

## 1.14 Actualització i manteniment de controladors de dispositius

Un **controlador** tradueix les peticions del nucli al llenguatge d'un dispositiu concret. La majoria corren en mode nucli: són la peça externa amb més poder.

| | Linux | Windows |
| --- | --- | --- |
| D'on surten | La majoria, **amb el nucli**, com a mòduls | Windows Update i el fabricant |
| Llistar-los | `lsmod`, `lspci -k` | Administrador de dispositius, `pnputil /enum-drivers` |
| Informació | `modinfo e1000e` | `Get-PnpDevice` |
| Carregar o instal·lar | `modprobe` | `pnputil /add-driver controlador.inf /install` |
| Tornar enrere | Arrencar amb el nucli anterior | *Revertir el controlador anterior* |
| Firmware | `fwupdmgr` | Windows Update o el fabricant |

**Signatura.** Windows de 64 bits només carrega controladors signats. Amb Secure Boot, les distribucions de Linux també ho exigeixen als mòduls externs, com els que compila DKMS: s'ha de registrar la clau pròpia.

**Quan s'actualitzen.** Si corregeixen un problema que tenim o un forat de seguretat. «N'hi ha un de més nou» no és un motiu en un servidor que va bé. L'ordre de confiança és: el del sistema, el del fabricant de l'equip, el del fabricant del component i, mai, el d'un «buscador de controladors».

## Complements

### Tècniques de rescat

| Situació | Linux | Windows |
| --- | --- | --- |
| Arrencar amb el mínim | Mode de recuperació de GRUB, `systemd.unit=rescue.target` | Mode segur |
| No arrenca res | Suport d'instal·lació, muntar el disc i entrar-hi amb `chroot` | WinRE des del suport d'instal·lació |
| Reparar l'arrencada | `grub-install` i `update-grub` | *Reparació d'inici*, `bcdboot C:\Windows` |
| Fitxers del sistema malmesos | `dpkg --verify`, reinstal·lar el paquet | `sfc /scannow`, `DISM /Online /Cleanup-Image /RestoreHealth` |
| Sistema de fitxers | `fsck`, amb el volum desmuntat | `chkdsk C: /f` |

Que amb un llapis es pugui entrar en un equip aliè explica per què el **xifratge del disc** i la contrasenya del firmware no són manies.

### Què s'ha de documentar

Equip i ubicació, sistema i versió, origen i resum de la imatge, particions, nom i adreça, programari instal·lat i d'on ve, incidències i com s'han resolt. Amb això, una altra persona ha de poder repetir la instal·lació.

### Glossari

| Terme | Definició |
| --- | --- |
| **Distribució** | Nucli Linux amb eines, instal·lador i repositoris propis |
| **Initramfs** | Sistema de fitxers en memòria que munta el disc de debò |
| **LTS / LTSC** | Versió amb suport de llarga durada |
| **Pedaç** (*patch*) | Correcció que se suma a una versió |
| **PXE** | Arrencada per la xarxa |
| **TPM** | Xip que guarda claus i mesura l'arrencada per detectar canvis |

## Aprofundiment

### La frontera entre l'usuari i el nucli, vista de debò

`strace` ensenya les crides al sistema que fa un programa. Un simple `cat` d'un fitxer amb una sola paraula es redueix a tres peticions útils: obrir, llegir i escriure.

```text title="strace cat /etc/hostname (resumit)"
openat(AT_FDCWD, "/etc/hostname", O_RDONLY) = 3
read(3, "vm\n", 131072)                 = 3
write(1, "vm\n", 3)                     = 3
```

El `3` que torna `openat` és el **descriptor**: el número amb què el programa es refereix al fitxer a partir d'ara. El programa no sap en quin disc és ni quin sistema de fitxers té. I si no hi ha permís, qui diu que no és el nucli:

```text title="strace cat /etc/shadow, com a usuari nobody"
openat(AT_FDCWD, "/etc/shadow", O_RDONLY) = -1 EACCES (Permission denied)
```

Quan un programa falla amb un missatge que no diu res, `strace` sol ensenyar quin fitxer buscava o quin permís li faltava.

### Un resum correcte no demostra l'origen

Al laboratori hem signat el fitxer de resums, hem canviat la imatge i, com faria un atacant amb accés al servidor, també hem recalculat el resum. Les dues comprovacions no diuen el mateix:

```text title="La imatge i el SHA256SUMS s'han substituït alhora"
$ sha256sum -c SHA256SUMS
a.iso: OK
$ gpg --verify SHA256SUMS.sig SHA256SUMS
gpg: BAD signature from "Projecte Exemple <lab@example.org>" [ultimate]
```

El resum només diu «aquest fitxer és el que descriu aquesta llista». Qui respon per la llista és la signatura. I la signatura val el que val la **clau**: cal obtenir-la o comprovar-ne l'empremta per un altre camí, no des de la mateixa pàgina de la descàrrega.

### Per què l'MBR s'atura a 2 TiB

L'MBR apunta la posició de cada partició amb un número de 32 bits, comptat en sectors de 512 bytes:

<!-- prova -->
```bash
$ echo "$((2**32 * 512)) bytes = $((2**32 * 512 / 2**40)) TiB"
2199023255552 bytes = 2 TiB
$ awk 'BEGIN {printf "Un disc de 4 TB en té %.2f TiB\n", 4e12 / 2^40}'
Un disc de 4 TB en té 3.64 TiB
```

El segon càlcul explica una altra sorpresa habitual. El fabricant compta en **TB** (potències de 10) i molts sistemes en **TiB** (potències de 2). No falta espai: són dues unitats.

### Llegir una versió: el pedaç que no es veu

Les distribucions estables no solen pujar de versió per arreglar un forat. Agafen només la correcció i l'apliquen a la versió que ja tenien (***backport***). El que canvia és el final del número:

```text
1:9.6p1-3ubuntu13.20
│ │     └ revisió de la distribució: aquí es veuen els pedaços
│ └ versió del projecte original
└ època: força l'ordre quan el projecte canvia la manera de numerar
```

Per això un escàner que només mira «OpenSSH 9.6» pot donar per vulnerable un servidor que ja està corregit. Es comprova amb l'avís de seguretat de la distribució, comparant la revisió. I comparar no és ordenar text: 2.10 és **posterior** a 2.9.

<!-- prova -->
```bash
$ dpkg --compare-versions 2.10 gt 2.9 && echo 'Per a dpkg, 2.10 és més nova'
Per a dpkg, 2.10 és més nova
$ printf '2.9\n2.10\n' | LC_ALL=C sort | tail -1
2.9
$ dpkg --compare-versions 1:9.6p1-3ubuntu13.9 lt 1:9.6p1-3ubuntu13.20 && echo 'La revisió 13.9 és anterior'
La revisió 13.9 és anterior
```

### Què s'ha de renovar aquest curs

El calendari de suport es mira abans d'instal·lar i, després, un cop l'any. Situació al desembre de 2026:

| Sistema | Data | Què s'ha de fer |
| --- | --- | --- |
| Windows 11 24H2, Home i Pro | Sense actualitzacions des del 13 d'octubre de 2026 | Passar a 26H2, disponible des del final de setembre |
| Windows Server 2016 | 12 de gener de 2027 | Migrar. Les actualitzacions ampliades són de pagament i temporals |
| Windows Server 2019 | 9 de gener de 2029 | Planificar-ho |
| Windows Server 2022 | Suport ampliat des del 13 d'octubre de 2026 | Continua rebent pedaços de seguretat |
| Ubuntu 26.04 LTS | Abril de 2031 | Res: és la que fem servir |

!!! info "Ordres de sempre, programes nous"
    Ubuntu 26.04 porta per defecte `sudo-rs`, una reescriptura de `sudo` en Rust, i moltes de les ordres bàsiques (`ls`, `cat`…) també en Rust. S'usen igual, però algun missatge o alguna opció poc habitual pot ser diferent. Si un guió antic falla en
    actualitzar, és un dels primers llocs on mirar.

### Diagnòstic ràpid

| Símptoma | Causa probable | Comprovació |
| --- | --- | --- |
| El llapis d'instal·lació no surt al menú | S'ha gravat per a BIOS o Secure Boot el rebutja | Opcions UEFI, tornar a gravar-lo |
| Windows no veu cap disc | Falta el controlador d'emmagatzematge | *Carregar controlador*; mode del controlador al firmware |
| Després d'actualitzar el nucli no arrenca | Mòdul extern sense compilar | Nucli anterior al menú de GRUB, `dkms status` |
| `apt` diu que la signatura no és vàlida | Clau que falta, o rellotge equivocat | `date` abans que res |
| L'equip demana la clau de BitLocker | Ha canviat el firmware o l'arrencada | Clau de recuperació; **suspendre** BitLocker abans d'actualitzar el firmware |

## Exercicis resolts

??? example "1. Un servidor nou té un SSD de 480 GB i dos discos durs de 4 TB. Proposa-hi les particions."
    **SSD, GPT:** partició EFI d'1 GB en FAT32; `/boot` d'1 o 2 GB en ext4; la resta, LVM, amb 60 GB per a `/`, 40 GB per a `/var` i **espai sense assignar**.

    **Discos durs:** RAID 1 (4 TB útils, 3,64 TiB) i a sobre un volum LVM per a `/srv`.

    Per què: les dades queden separades del sistema i es pot reinstal·lar sense tocar-les. `/var` a part evita que un registre desbocat ompli `/`. Deixar espai lliure al grup permet ampliar el que calgui més endavant; en canvi, encongir és difícil
    o, amb XFS, impossible. Amb discos de 4 TB la taula ha de ser GPT.

    El que **no** resol: el RAID no és una còpia de seguretat. En falta una, en un altre equip.

??? example "2. Un inventari diu: 12 equips amb Windows 11 Pro 24H2, 3 amb Windows 11 Enterprise 24H2 i un Windows Server 2016. És 20 de desembre de 2026. Ordena la feina."
    1. **Els 12 Pro**: no reben actualitzacions des del 13 d'octubre. Ja és un incompliment, i passar a 26H2 és una actualització petita, perquè comparteix base amb 24H2.
    2. **El servidor 2016**: queden tres setmanes. No hi ha temps per a una migració ben feta, o sigui que cal un pla: data de migració, suport ampliat de pagament si no hi arribem, i mentrestant aïllar-lo.
    3. **Els 3 Enterprise**: tenen 36 mesos en lloc de 24, fins a l'octubre de 2027. Poden esperar.

    El mateix número de versió caduca en dates diferents segons l'**edició**: l'inventari ha de recollir totes dues coses.

??? example "3. Un servidor remot no torna després de reiniciar. Per la consola hi surt «You are in emergency mode». Què fas?"
    El nucli i `systemd` han arrencat: no és ni el firmware ni GRUB. En aquesta fase el sospitós és un muntatge.

    1. Entrar amb la contrasenya de `root` i mirar `journalctl -xb -p err`: dirà quina unitat `.mount` ha fallat.
    2. Comparar `/etc/fstab` amb `blkid`: el disc existeix? L'UUID és el mateix?
    3. Si `/` és de només lectura, `mount -o remount,rw /`.
    4. Comentar o corregir la línia, `systemctl daemon-reload`, `mount -a`. Si no dona error, reiniciar.

    **Prevenció:** `nofail` als volums que no calen per arrencar i `mount -a` després de cada canvi, abans de reiniciar.

??? example "4. Una empresa vol fer servir un programa GPL, modificar-lo per a ús intern i vendre un producte que n'inclou una biblioteca LGPL. Què ha de publicar?"
    - **Ús intern modificat, GPL:** res. L'obligació neix en **distribuir**, i dins de l'empresa no es distribueix.
    - **Si l'ofereix com a servei web:** amb GPL, tampoc. Amb **AGPL**, sí que hauria d'oferir el codi als usuaris del servei.
    - **Producte amb una biblioteca LGPL:** ha d'oferir el codi de la biblioteca, amb els seus canvis, i permetre que l'usuari la substitueixi per una altra versió. El codi propi pot continuar tancat.

    És una orientació tècnica. Abans de vendre, el contracte l'ha de revisar algú que en sàpiga de debò.

## Preguntes de repàs

??? question "Un programa d'usuari intenta escriure directament al disc. Què passa?"
    El processador no ho permet en mode usuari i el nucli atura el programa. L'ha de demanar amb una crida al sistema, i el nucli hi comprova els permisos.

??? question "Has baixat una ISO i el resum SHA-256 coincideix amb el de la mateixa pàgina. N'hi ha prou?"
    Demostra que no s'ha malmès, però no qui l'ha feta. Si han entrat al servidor, han pogut canviar totes dues coses. Falta comprovar la signatura del fitxer de resums.

??? question "Un equip amb BIOS antiga i un disc de 4 TB. Quin problema hi ha?"
    L'MBR només pot adreçar 2 TiB. Cal GPT, i per arrencar Windows des d'un disc GPT cal UEFI.

??? question "Després d'afegir un disc a `/etc/fstab`, el servidor es queda en mode d'emergència. Què ha passat?"
    El sistema no ha pogut muntar un volum que considera imprescindible: UUID mal escrit o disc desconnectat. Es corregeix la línia i, per a discos que poden faltar, s'hi posa l'opció `nofail`.

??? question "Es pot vendre programari amb llicència GPL?"
    Sí. L'obligació és donar el codi font i les mateixes llibertats a qui el rep, no regalar-lo.

## Criteris d'avaluació

| Criteri | Apartat |
| --- | --- |
| 1a Identifica els elements funcionals d'un sistema informàtic. | 1.1 |
| 1b Identifica les característiques, funcions i arquitectura d'un sistema operatiu. | 1.2, 1.3 |
| 1c Compara diferents sistemes operatius, les seves versions i llicències d'ús. | 1.4, 1.6, 1.9 |
| 1d* Realitza instal·lacions de diferents sistemes operatius, comprovant abans la integritat de les imatges. | 1.7–1.9 |
| 1e Preveu i aplica tècniques d'actualització i rescat del sistema. | 1.11, 1.14, Complements |
| 1f Soluciona incidències del sistema i procés d'inici. | 1.12, Complements |
| 1g Utilitza eines per conèixer el programari instal·lat en el sistema i el seu origen. | 1.10, 3.6 |
| 1h Elabora documentació de suport relativa a les instal·lacions i les incidències. | Complements |
