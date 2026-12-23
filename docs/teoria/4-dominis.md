# 4. Administració de dominis

!!! abstract "Resultat d'aprenentatge"
    **RA4.** Centralitza la informació en servidors administrant estructures de dominis i analitzant-ne els avantatges.

    A la pràctica: [Guia del laboratori · A4](../a4-domini.md).

## 4.1 Estructura client/servidor

En el model **client/servidor**, un equip demana (client) i un altre respon (servidor). El contrari és **d'igual a igual**, on tots fan de tot.

| | Grup de treball | Domini |
| --- | --- | --- |
| On són els comptes | A cada equip | Al servidor |
| Canviar una contrasenya | A cada equip on tinguis compte | Un cop |
| Donar d'alta una persona en 20 equips | 20 altes | 1 |
| Configurar els equips | Un per un | Directives |
| Si cau el servidor | No n'hi ha | Problemes: per això se'n posen **dos** |
| Té sentit | Fins a 5–10 equips | A partir d'aquí |

**Exemple.** Amb 20 equips i 30 persones que es poden asseure a qualsevol lloc, sense domini hi ha 600 comptes per mantenir. Amb domini, 30.

Un servidor pot tenir diversos **rols**: directori, fitxers, impressió, DNS. Però el controlador de domini és la peça més delicada i no hauria de fer res més que directori i DNS.

## 4.2 Protocol LDAP

Un **servei de directori** és una base de dades pensada per a **moltes lectures i pocs canvis**, organitzada en forma d'arbre: usuaris, grups, equips. **LDAP** (*Lightweight Directory Access Protocol*) és el protocol per consultar-lo i modificar-lo.

### L'arbre

```text
dc=example,dc=org                          ← arrel
├── ou=Persones
│   ├── cn=Marta Soler                     ← entrada
│   └── cn=Joan Riba
├── ou=Grups
│   └── cn=catalogadors
└── ou=Equips
```

| Sigla | Què és |
| --- | --- |
| **DC** | Component del domini: `example.org` és `dc=example,dc=org` |
| **OU** | Unitat organitzativa: un calaix |
| **CN** | Nom comú |
| **DN** | Nom complet i únic, de baix a dalt: `cn=Marta Soler,ou=Persones,dc=example,dc=org` |

Cada **entrada** té **atributs** (`mail`, `telephoneNumber`), i l'**esquema** diu quins pot tenir segons la seva classe.

### Operacions

| Operació | Què fa |
| --- | --- |
| *Bind* | Identificar-se |
| *Search* | Buscar, a partir d'un punt i amb un **filtre** |
| *Add*, *Modify*, *Delete* | Canviar |

```text title="Filtres"
(sAMAccountName=marta)
(&(objectClass=user)(department=Cataleg))        i
(|(department=Cataleg)(department=Prestec))      o
(!(mail=*))                                      sense correu
```

### Ports i seguretat

| Port | Què és |
| --- | --- |
| 389 | LDAP. Pot xifrar-se amb StartTLS, o signar-se |
| 636 | LDAPS: xifrat des del principi |
| 3268 i 3269 | Catàleg global d'Active Directory |

Una identificació simple per LDAP sense xifrar envia la contrasenya **en clar**. Els dominis nous amb Windows Server 2025 ja exigeixen signatura per defecte, i alguns dispositius antics (escàners, tallafocs) hi deixen de funcionar.

| Producte | Llicència |
| --- | --- |
| **Active Directory** | Propietari (Windows Server) |
| **Samba AD** | Lliure: un domini compatible amb Active Directory |
| **OpenLDAP**, **389 Directory Server** | Lliures: directori genèric |
| **FreeIPA** | Lliure: domini per a equips Linux |

## 4.3 Concepte de domini. Subdominis. Requisits necessaris per muntar un domini

Un **domini** és un conjunt d'equips, usuaris i regles que comparteixen el mateix directori. El servidor que el té s'anomena **controlador de domini** (DC).

| Element lògic | Què és |
| --- | --- |
| **Domini** | Unitat d'administració, amb nom DNS: `biblio.example.org` |
| **Subdomini** o domini fill | `sucursal.biblio.example.org`: té administradors propis i hi confia el pare |
| **Arbre** | Dominis que comparteixen el nom |
| **Bosc** | Un o més arbres. És la **frontera de seguretat** de debò |
| **Relació de confiança** | Permet que usuaris d'un domini entrin a recursos d'un altre |

| Element físic | Què és |
| --- | --- |
| **Controlador de domini** | Hi ha una còpia del directori a cada un, i es **repliquen** |
| **Lloc** (*site*) | Una ubicació amb bona xarxa: els equips busquen el DC més proper |
| **Catàleg global** | Resum de tots els dominis del bosc |
| **Funcions FSMO** | Cinc tasques que només pot fer un DC a la vegada, com l'emulador de PDC, que dona l'hora |

**Un domini, en general, n'hi ha prou.** Els subdominis afegeixen feina i només es justifiquen amb administracions realment separades. Per organitzar departaments hi ha les unitats organitzatives.

### Com s'entra

1. L'equip pregunta al **DNS** on hi ha un controlador (registre SRV `_ldap._tcp.dc._msdcs.…`).
2. L'usuari demana a **Kerberos** un tiquet, demostrant que sap la contrasenya sense enviar-la.
3. Amb aquest tiquet en demana un per a cada servei. No torna a escriure la contrasenya.

Kerberos és molt estricte amb l'**hora**: amb més de cinc minuts de diferència, no deixa entrar.

### Requisits

| Requisit | Per què |
| --- | --- |
| **Nom** definitiu del servidor | Canviar-lo després és delicat |
| **Adreça IP fixa** | Tothom l'ha de trobar |
| **DNS** propi, i que els clients el facin servir | Sense DNS no hi ha domini |
| **Hora** sincronitzada | Kerberos |
| **Nom del domini** ben triat | Un subdomini d'un nom que **sigui nostre**: `ad.example.org`. No `.local`, que ja té un altre ús, ni un nom d'algú altre |
| Volum NTFS | Base de dades (`NTDS`) i `SYSVOL` |
| Contrasenya de restauració (DSRM) guardada | Pot fer falta d'aquí a cinc anys |
| **Segon controlador** i còpia | Si l'únic DC mor, ningú no entra enlloc |

El **nivell funcional** marca la versió mínima de Windows Server que poden tenir els controladors i quines funcions hi ha. Pujar-lo és fàcil; baixar-lo, gairebé impossible.

## 4.4 Administració de comptes. Comptes predeterminats

| Compte | Per a què | Què se n'ha de fer |
| --- | --- | --- |
| **Administrador** | Primer administrador del domini | Contrasenya llarguíssima, guardada, i no fer-lo servir cada dia |
| **Convidat** | Accés sense compte | Deixar-lo desactivat |
| **krbtgt** | Signa els tiquets de Kerberos | No es toca. Si es compromet, se'n canvia la contrasenya **dos cops** |

### Nom dels comptes

| Atribut | Exemple | Notes |
| --- | --- | --- |
| **UPN** | `marta@biblio.example.org` | El recomanat, sembla un correu |
| **sAMAccountName** | `BIBLIO\marta` | Antic: 20 caràcters com a màxim |

Cal una **norma** decidida abans: `msoler`, i `msoler2` si ja existeix. Sense espais ni accents.

### Eines

| Eina | Per a |
| --- | --- |
| *Centre d'administració d'Active Directory* | Feina diària; ensenya l'ordre de PowerShell equivalent |
| *Usuaris i equips d'Active Directory* (`dsa.msc`) | La clàssica |
| Mòdul **ActiveDirectory** de PowerShell | Tot el que es repeteix |
| `samba-tool` | Dominis de Samba |

S'administra **des d'un equip client** amb les eines remotes (RSAT), no entrant al controlador.

## 4.5 Contrasenyes. Bloquejos de comptes

En un domini, la política de contrasenyes és **única** i s'aplica des de la directiva enllaçada a l'arrel (*Default Domain Policy*). Posar-la en una altra unitat organitzativa no fa res als comptes del domini: només afecta els locals d'aquells equips.

| Paràmetre | Per defecte | Recomanable |
| --- | --- | --- |
| Longitud mínima | 7 | 14, que és el màxim de la directiva clàssica |
| Complexitat | Sí | Amb longitud i llista de prohibides, prescindible |
| Vigència màxima | 42 dies | Sense caducitat, si hi ha detecció de filtracions i segon factor |
| Historial | 24 | 24 |
| Llindar de bloqueig | 0 (mai) en un domini clàssic | 10 |

Per demanar-ne més a alguns, hi ha les **directives específiques** (*fine-grained*): 20 caràcters per als administradors, per exemple. S'apliquen a **grups o usuaris**, no a unitats organitzatives, i si n'hi ha dues guanya la de número de **precedència** més baix.

### Un compte bloquejat

| Situació | Qui la causa | Què es fa |
| --- | --- | --- |
| **Bloquejat** | Massa errors | Desbloquejar… i preguntar-se **per què** |
| **Desactivat** | Un administrador | Activar-lo només si toca |
| **Caducat** | La data de fi del compte | Ampliar-la, si ho autoritza qui toca |
| **Contrasenya caducada** | El temps | Canviar-la |

Si un compte es bloqueja cada matí, sol ser un mòbil, una unitat de xarxa o una tasca programada amb la contrasenya vella. L'esdeveniment **4740** del controlador diu des de quin equip.

## 4.6 Comptes d'usuari i equips

Els **equips** també tenen compte, amb contrasenya, que canvien sols cada 30 dies. Per això, si es restaura una instantània antiga d'un equip, pot dir que **s'ha trencat la relació de confiança**: la seva contrasenya i la del domini ja no són la mateixa.

| | Usuari | Equip |
| --- | --- | --- |
| Nom | `marta` | `PC014$` |
| Es crea | L'administrador | En unir-lo, o abans (*preparat*) |
| Contenidor per defecte | `CN=Users` | `CN=Computers` |

Aquests contenidors per defecte **no són unitats organitzatives** i no s'hi poden enllaçar directives. Usuaris i equips s'han de moure a les OU que toqui.

### Comptes de servei

Un programa que necessita entrar al domini no ha de fer servir el compte de ningú. Els **comptes de servei gestionats** (gMSA) tenen una contrasenya de més de cent caràcters que el domini canvia sol i que ningú no coneix.

### Organitzar els objectes

Una **unitat organitzativa** serveix per a dues coses: **aplicar directives** i **delegar** l'administració. No serveix per donar permisos: d'això se n'encarreguen els grups.

```text
biblio.example.org
└── Biblioteca
    ├── Usuaris ── Cataleg, Prestec, Direccio
    ├── Equips ─── Sales, Oficines, Portatils
    ├── Servidors
    └── Grups
```

Tres nivells solen ser suficients. Si l'organigrama canvia cada any, millor dividir per tipus d'objecte o per ubicació.

## 4.7 Perfils mòbils i obligatoris

| Tipus | On és | Què passa en sortir |
| --- | --- | --- |
| **Mòbil** (*roaming*) | `\\srv\perfils$\marta` | Es desa al servidor, i la persona troba el seu escriptori a qualsevol equip |
| **Obligatori** (*mandatory*) | `\\srv\perfils$\sala` | No es desa res: per a aules i punts de consulta |

A la ruta s'hi afegeix sola una **versió**: Windows 11 i Windows Server 2025 fan servir `.V6`. Un perfil de Windows 7 (`.V2`) no val.

Per fer-lo obligatori, es canvia el nom de `NTUSER.DAT` a `NTUSER.MAN`.

| Problema dels perfils mòbils | Solució |
| --- | --- |
| Inicis i tancaments lents, perquè es copia tot | **Redirecció de carpetes**: Documents i Escriptori viuen al servidor i no es copien |
| Dos equips alhora: guanya l'últim que surt | Redirecció, i avisar |
| Perfils corruptes | Límits de mida i exclusions |

Avui es combina la redirecció amb eines de sincronització, i en escriptoris remots s'usen **contenidors de perfil** (FSLogix), que munten el perfil com un disc i no copien res.

## 4.8 Carpetes personals

La **carpeta personal** és un espai al servidor, només per a una persona, que es veu com una unitat de xarxa (`H:`).

| | Carpeta personal | Perfil mòbil |
| --- | --- | --- |
| Conté | Documents que la persona hi desa | Tot l'entorn |
| Es copia en entrar | No | Sí |
| Atribut | `HomeDirectory`, `HomeDrive` | `ProfilePath` |

El recurs compartit ha de permetre que cadascú entri **només** a la seva:

| Qui | Permís NTFS a l'arrel | S'aplica a |
| --- | --- | --- |
| Usuaris autenticats | Travessar i llistar | Només aquesta carpeta |
| Propietari creador | Control total | Subcarpetes i fitxers |
| SYSTEM i administradors | Control total | Tot |

El nom acabat en `$` (`personals$`) amaga el recurs de la llista. **No el protegeix**: qui en sap el nom hi arriba. Protegeixen els permisos.

## 4.9 Plantilles d'usuari. Variables d'entorn

Una **plantilla** és un compte desactivat, amb els grups, l'horari i les rutes del lloc de treball. Es **copia** per crear-ne de nous.

| Es copia | No es copia |
| --- | --- |
| Grups, horari, ruta del perfil i carpeta personal, departament, caducitat | Nom, contrasenya, telèfon, correu, permisos donats directament al compte |

La ruta ha de portar una **variable**, que cada compte substitueix pel seu nom:

```text
\\srv\personals$\%username%
```

| Variable | Valor |
| --- | --- |
| `%USERNAME%`, `%USERDOMAIN%` | Usuari i domini |
| `%COMPUTERNAME%` | Equip |
| `%USERPROFILE%`, `%APPDATA%` | Perfil i dades d'aplicació |
| `%LOGONSERVER%` | Controlador que ens ha atès |
| `%SystemRoot%` | `C:\Windows` |

A Linux l'equivalent són `$USER`, `$HOME`, `$HOSTNAME` i `$PATH`. Es consulten amb `env`; a PowerShell, `Get-ChildItem env:`.

Per a moltes altes, un **CSV i un guió** van més enllà que una plantilla: es pot revisar abans, repetir i guardar com a document de què s'ha fet.

## 4.10 Administració de grups. Tipus. Estratègies d'imbricació. Grups predeterminats

### Tipus

| Tipus | Per a |
| --- | --- |
| **De seguretat** | Donar permisos (i també correu) |
| **De distribució** | Només llistes de correu |

### Àmbit

| Àmbit | Pot tenir membres de | Es pot fer servir a | Per a |
| --- | --- | --- | --- |
| **Global** | El seu domini | Tot el bosc | Agrupar **persones** per funció |
| **Local de domini** | Tot el bosc | El seu domini | Representar un **permís** sobre un recurs |
| **Universal** | Tot el bosc | Tot el bosc | Organitzacions amb diversos dominis |

### AGDLP

**A**ccounts → **G**lobal → **D**omain **L**ocal → **P**ermissions:

```text
 marta ─┐
        ├─► G_cataleg ──► DL_fons_RW ──► permís «Modificar» sobre \\srv\fons
 joan  ─┘        │
                 └──────► DL_imatges_R ─► permís «Llegir» sobre \\srv\imatges
```

- Arriba una persona: s'afegeix a `G_cataleg`. No es toca cap carpeta.
- Canvia qui pot escriure al fons: es canvien els membres de `DL_fons_RW`. No es toca cap carpeta.
- Qui pot escriure al fons? Es miren els membres d'**un** grup.

Donar permisos directament a persones sembla més ràpid el primer dia. Al cap de dos anys, ningú no sap qui pot fer què.

### Grups predeterminats

| Grup | Poder |
| --- | --- |
| **Administradors d'empresa** | Tot el bosc. Buit gairebé sempre |
| **Administradors d'esquema** | Canviar l'esquema. Buit gairebé sempre |
| **Administradors del domini** | Tot el domini i tots els seus equips |
| **Operadors de comptes**, **de còpia**, **de servidor** | Antics i massa poderosos: no fer-los servir |
| **Usuaris protegits** (*Protected Users*) | Al contrari: qui hi és té inicis de sessió més segurs |
| **Usuaris del domini** i **Equips del domini** | Tothom |

Si `Administradors del domini` té deu persones, el problema no és tècnic.

## Complements

### Un domini en màquines virtuals

Per practicar cal una **xarxa interna**, sense un altre DHCP que doni un DNS diferent. L'ordre és: controlador, DNS, client. I les instantànies es fan de **totes** les màquines alhora i apagades: restaurar-ne només una trenca la confiança.

### Active Directory i Samba

| | Active Directory | Samba AD |
| --- | --- | --- |
| Llicència | Servidor + CAL | GPLv3, sense cost |
| Clients Windows | Sí | Sí |
| Directives de grup | Sí | Sí, s'editen des d'un Windows |
| Nivell funcional | 2016 o 2025 | 2008 R2 per defecte; es pot demanar 2016 |
| Entorn gràfic | Propi | El de Windows (RSAT), i `samba-tool` |
| Encaixa en | Qualsevol mida | Organitzacions petites, centres, laboratoris |

### Què s'ha de documentar

Nom i nivell funcional, controladors i adreces, dibuix de les OU, norma de noms, taula de grups i permisos, política de contrasenyes, i on és guardada la contrasenya de restauració (no quina és).

### Glossari

| Terme | Definició |
| --- | --- |
| **NTDS.dit** | Fitxer amb la base de dades del directori |
| **SYSVOL** | Carpeta replicada entre controladors, amb les directives i els guions |
| **RSAT** | Eines per administrar servidors Windows a distància |
| **Tiquet** | Prova temporal d'identitat que dona Kerberos |
| **Replicació** | Còpia dels canvis entre controladors |

## Preguntes de repàs

??? question "Un equip nou no troba el domini, però fa `ping` al controlador. Què mires primer?"
    Quin servidor DNS fa servir. Si és el de l'encaminador o un de públic, no coneix els registres del domini.

??? question "Vols que els administradors tinguin contrasenyes de 20 caràcters i la resta de 14. Com es fa?"
    Amb la directiva del domini a 14 i una directiva específica de 20 aplicada al grup d'administradors.

??? question "Dona el DN d'un usuari `Joan Riba` a l'OU `Prestec`, dins de `Usuaris`, al domini `biblio.example.org`."
    `CN=Joan Riba,OU=Prestec,OU=Usuaris,DC=biblio,DC=example,DC=org`

??? question "Per què posar un grup global dins d'un de local de domini en lloc de donar el permís al global?"
    Per separar qui és cadascú del que es pot fer. Els permisos de la carpeta no canvien mai, i mirant un sol grup se sap qui hi té accés.

??? question "Una empresa amb dues oficines vol dos dominis. Què li dius?"
    Que amb un domini, dos llocs i un controlador a cada oficina n'hi ha prou. Els subdominis són per a administracions separades de debò.

## Criteris d'avaluació

| Criteri | Apartat |
| --- | --- |
| 4a Implementa dominis. | 4.1–4.3 |
| 4b Administra comptes d'usuari i comptes d'equip. | 4.4–4.6 |
| 4c Centralitza la informació personal dels usuaris del domini mitjançant l'ús de perfils mòbils i carpetes personals. | 4.7, 4.8 |
| 4d Crea i administra grups de seguretat. | 4.10 |
| 4e Crea plantilles que facilitin l'administració d'usuaris amb característiques similars. | 4.9 |
| 4f Organitza els objectes del domini per facilitar-ne l'administració. | 4.6 |
| 4g Utilitza màquines virtuals per administrar dominis i verificar-ne el funcionament. | Complements |
| 4h Documenta l'estructura del domini i les tasques realitzades. | Complements |
