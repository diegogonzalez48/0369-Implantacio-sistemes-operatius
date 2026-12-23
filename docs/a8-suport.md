# A8 · Desplegar i donar suport

<!-- carpeta: desatesa -->

> **RA8.** Implanta programari específic amb estructura client/servidor donant resposta als requisits funcionals.

!!! tip "Teoria general"
    La teoria completa, amb els títols del currículum, és a [8. Resolució d'incidències i assistència tècnica](teoria/8-incidencies.md).

!!! abstract "A8 · Desplegar i donar suport (12 h, setmanes 31–33)"
    - **Pt8** Una instal·lació desatesa de cada sistema, actualitzacions repartides des de la xarxa, dues incidències resoltes a distància i una guia per a usuaris.
    - **Q8** Qüestionari i prova **Pe4** (setmana 33, RA7 i RA8).

Arriben vint equips. A l'A1 vas trigar una tarda amb dos.

## 1. Quant costa

Calcula les llicències de Windows Server *Standard* i les CAL per a aquest cas, i digues què passaria amb Samba:

> Un servidor amb dos processadors de 10 nuclis i dues màquines virtuals. 45 persones: 25 a l'oficina, cadascuna amb el seu equip i un portàtil, i 20 al taller, que comparteixen 5 equips en dos torns.

Es poden barrejar CAL d'usuari i de dispositiu? Justifica la combinació més econòmica.

## 2. Ubuntu sense preguntes

<!-- exemple: autoinstall.yaml -->
```yaml title="autoinstall.yaml"
#cloud-config
# Resposta per a una instal·lació desatesa d'Ubuntu Server 26.04.
# La contrasenya és un resum: genera'l amb «openssl passwd -6» i no publiquis mai aquest fitxer amb el de debò.
autoinstall:
  version: 1
  locale: ca_ES.UTF-8
  keyboard:
    layout: es
    variant: cat
  timezone: Europe/Madrid
  identity:
    hostname: srv02
    username: administra
    password: "$6$CANVIA-HO$POSA-AQUI-EL-RESUM"
  ssh:
    install-server: true
    allow-pw: false
    authorized-keys:
      - "ssh-ed25519 POSA-AQUI-LA-TEVA-CLAU-PUBLICA administra@pc01"
  storage:
    layout:
      name: lvm
      sizing-policy: scaled        # deixa espai lliure al grup de volums
  packages:
    - chrony
    - unattended-upgrades
  updates: security
  late-commands:
    - echo "Instal·lat amb autoinstall el $(date -I)" > /target/etc/empresa-origen
  shutdown: reboot
```

1. Genera el resum de la contrasenya amb `openssl passwd -6`, i posa-hi la teva clau **pública** SSH.
2. Crea el segon disc, amb l'etiqueta que busca l'instal·lador:

```bash
$ sudo apt install cloud-image-utils
$ touch meta-data && cp autoinstall.yaml user-data
$ cloud-localds resposta.iso user-data meta-data
```

3. Crea la màquina `srv02`, amb la ISO d'Ubuntu i `resposta.iso`, i engega-la. L'instal·lador pregunta una sola cosa: si vols continuar. És una protecció, perquè **esborra el disc**. Per saltar-se-la s'ha d'afegir `autoinstall` a la línia del nucli.
4. Comprova: nom, SSH només amb clau i `/etc/empresa-origen`.

La instal·lació de l'A1 també va deixar un fitxer de resposta: `/var/log/installer/autoinstall-user-data`. Compara'l amb aquest.

## 3. Windows sense preguntes

<!-- tros: autounattend.xml -->
```xml title="autounattend.xml (fragment: el disc)"
          <DiskID>0</DiskID>
          <WillWipeDisk>true</WillWipeDisk>
          <CreatePartitions>
            <CreatePartition wcm:action="add"><Order>1</Order><Type>EFI</Type><Size>300</Size></CreatePartition>
            <CreatePartition wcm:action="add"><Order>2</Order><Type>MSR</Type><Size>16</Size></CreatePartition>
            <CreatePartition wcm:action="add"><Order>3</Order><Type>Primary</Type><Extend>true</Extend></CreatePartition>
          </CreatePartitions>
```

El fitxer sencer és a `exemples/desatesa/`. Obre'l amb *Windows System Image Manager* (Windows ADK), i valida'l contra la imatge del teu disc d'instal·lació.

```bash title="Una ISO només amb el fitxer de resposta"
$ sudo apt install genisoimage libxml2-utils
$ xmllint --noout autounattend.xml
$ mkdir resposta && cp autounattend.xml resposta/ && genisoimage -J -r -o resposta-win.iso resposta
```

Connecta-la com a segon lector a una màquina `pc03` buida. Localitza al fitxer la **fase** on es posa cada cosa: el disc, el nom, el compte.

- Si demana una clau, cal afegir a `UserData` la [clau genèrica de l'edició](https://learn.microsoft.com/en-us/windows-server/get-started/kms-client-activation-keys) que publica Microsoft. Serveix per instal·lar, no per activar.
- La contrasenya hi és **en clar**. Què n'has de fer, d'aquest fitxer, quan s'acabi el desplegament?

!!! warning "Tutorials caducats"
    Molts vídeos ensenyen MDT i WDS. MDT es va retirar el gener de 2026, i WDS té bloquejada la instal·lació desatesa per defecte des de l'abril. Per a molts equips iguals, a 0371 vas fer servir **FOG**.

### Aplicacions

Instal·la el mateix conjunt de programes a tots els equips, sense finestres:

```powershell
winget import -i programari.json --accept-package-agreements --accept-source-agreements
msiexec /i 7zip.msi /qn /norestart /l*v C:\7zip.log; $LASTEXITCODE
```

## 4. Actualitzacions des de casa

=== "Ubuntu: apt-cacher-ng"

    ```bash title="srv01"
    $ sudo apt install apt-cacher-ng
    $ ss -ltn | grep 3142
    LISTEN 0      250          0.0.0.0:3142       0.0.0.0:*
    ```

    Escolta a **totes** les interfícies. Limita'l a la xarxa de l'empresa (`BindAddress` a `/etc/apt-cacher-ng/acng.conf`, o el tallafoc).

    <!-- exemple: 01proxy -->
    ```text title="A cada client: /etc/apt/apt.conf.d/01proxy"
    // /etc/apt/apt.conf.d/01proxy: els paquets es demanen a la memòria cau de srv01
    Acquire::http::Proxy "http://srv01.empresa.lab:3142";
    ```

    Instal·la el mateix paquet a dos clients i compara el temps. Mira l'informe a `http://srv01:3142/acng-report.html`.

=== "Windows: WSUS"

    ```powershell title="dc01 (en una empresa, un servidor a part)"
    Install-WindowsFeature UpdateServices -IncludeManagementTools
    New-Item D:\WSUS -ItemType Directory
    & 'C:\Program Files\Update Services\Tools\wsusutil.exe' postinstall CONTENT_DIR=D:\WSUS
    ```

    A la consola: **només** Windows 11, **només** actualitzacions crítiques i de seguretat, un sol idioma. La primera sincronització triga hores i ocupa molt: fes-la abans de la sessió, o en una demostració compartida.

    1. Crea els grups `Pilot` i `Tothom`.
    2. `Client-WSUS.ps1` crea la directiva que hi envia els equips. Demana HTTPS (8531): cal posar-hi un certificat.
    3. Aprova **una** actualització per a `Pilot`. A `pc01`: `gpupdate /force` i *Cerca actualitzacions*.
    4. Llegeix l'informe: quins equips falten?

!!! danger "🔒 WSUS, al dia i mai a internet"
    L'octubre de 2025 es va explotar una vulnerabilitat crítica (CVE-2025-59287) que donava el control del servidor sense contrasenya. Abans de fer servir el rol, `dc01` ha de tenir totes les actualitzacions. I WSUS està **obsolet**: es manté, però no
    evolucionarà.

## 5. El protocol

En grups de quatre, escriviu el protocol d'incidències d'`empresa.lab` en una pàgina: canals d'entrada, taula de prioritats, temps de resposta, quan s'escala i a qui, i quan es tanca.

Poseu-lo a prova amb aquestes cinc, que arriben **alhora**:

1. La directora no pot obrir un PDF.
2. Ningú de vendes no entra a la carpeta compartida.
3. Una persona nova comença demà i no té compte.
4. Un ordinador del taller demana un pagament en criptomoneda.
5. La impressora fa ratlles.

En quin ordre, i per què? Què feu amb la 4 **en el primer minut**?

## 6. Assistència

En parelles, dues rondes. Una persona fa d'usuària, amb una avaria preparada i un paper amb el que sap (poc). L'altra fa de tècnica, **des d'un altre lloc de l'aula**.

1. Obre el tiquet a GLPI, amb les paraules de l'usuària.
2. Fes les quatre preguntes: des de quan, a qui més, què diu exactament, què feies.
3. Demana permís i connecta-t'hi.
4. Resol o escala, passats 15 minuts.
5. Comprova-ho **amb ella**, i tanca.
6. Escriu l'article per a la base de coneixement.

| Situació | Eina |
| --- | --- |
| Servidor Linux | `ssh srv01` |
| Un Windows, amb l'usuària al davant | *Assistència ràpida* |
| Un Windows, sense ningú | Escriptori remot |
| Deu Windows alhora | `Invoke-Command -ComputerName pc01, pc03 -ScriptBlock { Get-HotFix }` |

Després, intercanvieu els papers i valoreu: s'ha entès? S'ha sentit ben tractada?

### En anglès

Busca a la documentació oficial l'error que et doni el professorat i escriu un resum de cinc a deu línies **en anglès**: símptoma, versions afectades, causa i solució o *workaround*.

## 7. La guia

Una pàgina per a una persona de l'oficina que **no** sap res d'informàtica. Tria: canviar la contrasenya, recuperar una versió anterior d'un fitxer o connectar-se a la carpeta del departament.

Prova-la amb algú d'un altre cicle, sense ajudar-lo. Apunta on s'encalla i corregeix-la. Es lliuren **les dues versions**.

## 8. Lliurament

**Pt8:** càlcul de llicències; fitxers de resposta **sense contrasenyes ni claus**, amb la prova que funcionen i el temps que han trigat; actualització aprovada per al pilot i informe, i mesura amb la memòria cau d'APT; protocol i ordre de les cinc
incidències; dos tiquets amb l'article de coneixement; resum en anglès; i les dues versions de la guia.

## Autoavaluació

??? question "La instal·lació desatesa d'Ubuntu s'atura i pregunta si vols continuar. Què falta?"
    La paraula `autoinstall` a la línia del nucli. Sense, demana confirmació perquè ningú no esborri un disc per error.

??? question "Un `msiexec` torna 3010. Ha fallat?"
    No. S'ha instal·lat i cal reiniciar.

??? question "Si algú controla `srv01`, pot colar un paquet dolent als clients d'`apt-cacher-ng`?"
    No si els clients comproven les signatures, com fa APT per defecte. Podria no servir actualitzacions, i això també és un problema.

??? question "Un company resol en dos minuts una cosa que passa cada setmana. Què li falta fer?"
    Obrir un problema i buscar-ne la causa, i mentrestant escriure l'article perquè ho pugui resoldre qualsevol.

## Criteris d'avaluació treballats

| Criteri | Apartat |
| --- | --- |
| 8a Instal·la programari específic segons la documentació tècnica. | 3, 4 |
| 8b Realitza instal·lacions desateses. | 2, 3 |
| 8c* Configura i utilitza un servidor d'actualitzacions, amb un grup pilot abans del desplegament general. | 4 |
| 8d Planifica protocols d'actuació per resoldre incidències. | 5 |
| 8e Segueix els protocols d'actuació per resoldre incidències. | 5, 6 |
| 8f Dóna assistència tècnica mitjançant la xarxa i documentant les incidències. | 6 |
| 8g Elabora guies visuals i manuals per instruir en l'ús de sistemes operatius o aplicacions. | 7 |
| 8h Documenta les tasques realitzades. | 8 |
| 8i* Interpreta documentació professional en llengua anglesa. | 6 |
