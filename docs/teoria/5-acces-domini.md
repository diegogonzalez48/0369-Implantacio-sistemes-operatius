# 5. Administració de l'accés al domini

<!-- carpeta: biblioteca -->

!!! abstract "Resultat d'aprenentatge"
    **RA5.** Administra l'accés a dominis analitzant i respectant requeriments de seguretat.

    A la pràctica: [Guia del laboratori · A5](../a5-recursos-directives.md).

## 5.1 Equips del domini

**Unir** un equip al domini vol dir crear-li un compte i establir una **relació de confiança**: a partir d'aquí, accepta els usuaris del domini i en rep la configuració.

| Què canvia en unir-lo | Conseqüència |
| --- | --- |
| Els usuaris del domini hi poden entrar | Sense crear cap compte local |
| `Administradors del domini` entra al grup local d'administradors | Es pot administrar a distància |
| Rep les directives de grup | Configuració centralitzada |
| Agafa l'hora del controlador | Kerberos funciona |

### Requisits i passos

1. Edició que ho permeti: Windows Pro, Pro Education, Education o Enterprise. La Home, no.
2. **DNS**: el servidor del domini.
3. Nom definitiu i hora correcta.
4. Un compte amb dret a unir equips.

```powershell
Add-Computer -DomainName biblio.example.org -OUPath 'OU=Sales,OU=Equips,DC=biblio,DC=example,DC=org' -Restart
```

| Error | Causa habitual |
| --- | --- |
| No s'ha pogut contactar amb un controlador | DNS equivocat |
| Accés denegat | El compte no pot unir equips, o el nom ja existeix i és d'un altre |
| El nom ja s'està fent servir | Compte d'equip antic: esborrar-lo o restablir-lo |
| La relació de confiança ha fallat | Instantània antiga: `Test-ComputerSecureChannel -Repair` |

Per defecte, **qualsevol usuari** del domini pot unir-hi deu equips. S'ha de posar a zero i donar aquest dret només a qui toca.

Els equips **Linux** també s'hi poden unir, amb `realmd` i SSSD. Es treballa a segon.

## 5.2 Permisos i drets

Sembla el mateix i no ho és:

| | Permís | Dret d'usuari |
| --- | --- | --- |
| Sobre què | Un **objecte**: fitxer, carpeta, impressora | El **sistema** |
| Exemple | Modificar `informe.odt` | Apagar el servidor, entrar per escriptori remot |
| On es guarda | A la llista de control de l'objecte | A la directiva de seguretat de l'equip |
| Si es contradiuen | El dret pot passar per sobre: qui pot fer còpies de seguretat llegeix qualsevol fitxer | |

Els drets es veuen amb detall a [7.2](7-auditories.md#72-drets-dusuari).

## 5.3 Administració de l'accés a recursos. SAMBA. NFS

Un **recurs compartit** és una carpeta o una impressora que un servidor ofereix a la xarxa.

| | SMB | NFS |
| --- | --- | --- |
| Origen | Windows; a Linux, **Samba** | Unix i Linux |
| Port | 445/TCP | 2049/TCP (NFSv4) |
| S'identifica | L'**usuari**, amb contrasenya o Kerberos | L'**equip**, per l'adreça; l'usuari, només amb Kerberos |
| Permisos | Compartició + sistema de fitxers | Exportació + sistema de fitxers |
| Xifratge | SMB 3 | Amb Kerberos (`krb5p`) o TLS |
| Ideal per a | Persones amb Windows, macOS o Linux | Servidors Linux entre ells |

### SAMBA

**Samba** és la implementació lliure de SMB. Es configura a `/etc/samba/smb.conf`:

```ini title="Un recurs a smb.conf"
[fons]
    path = /srv/fons
    valid users = @catalogadors @direccio
    write list = @catalogadors
    read only = yes
```

| Paràmetre | Què fa |
| --- | --- |
| `valid users` | Qui hi pot entrar. `@` vol dir grup |
| `read only`, `write list` | Lectura per a tothom i escriptura per a uns quants |
| `browseable = no` | No surt a la llista |
| `inherit acls = yes` | Els fitxers nous hereten les llistes de control |
| `guest ok = yes` | Sense contrasenya. Pràcticament mai |

`testparm` comprova la sintaxi. En un servidor que no és en un domini, els usuaris de Samba tenen **una contrasenya a part** (`smbpasswd -a marta`), perquè el protocol necessita un resum diferent del de Linux.

**SMB 1** és obsolet i perillós: és el que va aprofitar WannaCry el 2017. Avui ve desactivat, i no s'ha de tornar a activar per un escàner vell.

### NFS

```text title="/etc/exports"
/srv/imatges  192.0.2.0/24(ro,sync,no_subtree_check)
/srv/feina    192.0.2.15(rw,sync,no_subtree_check,root_squash)
```

| Opció | Què fa |
| --- | --- |
| `ro`, `rw` | Lectura, o lectura i escriptura |
| `sync` | No diu «desat» fins que és al disc |
| `root_squash` | El `root` del client es converteix en `nobody`. És el valor per defecte i **no s'ha de treure** |
| `all_squash` | Tothom és `nobody` |
| `sec=krb5p` | Identifica l'usuari i xifra |

!!! warning "Dos paranys de NFS"
    **Un espai de més.** `/srv/feina 192.0.2.15 (rw)`, amb un espai abans del parèntesi, dona `rw` **a tothom**.

    **Els números manen.** Sense Kerberos, el servidor es creu el UID que li diu el client. Si en Joan és el 1001 al client i la Marta és el 1001 al servidor, en Joan veu els fitxers de la Marta.

## 5.4 Permisos de xarxa. Permisos locals. Herència. Permisos efectius

### Dues portes

Per arribar a un fitxer per la xarxa s'han de travessar dues portes, i **mana la més estreta**:

[![Compartició amb Canviar i NTFS amb Lectura donen Lectura: mana la porta més estreta](../assets/images/dues-portes.svg){ width="800" loading=lazy }](../assets/images/dues-portes.svg)

| Compartició | NTFS | Resultat per la xarxa | Resultat al mateix servidor |
| --- | --- | --- | --- |
| Llegir | Modificar | **Llegir** | Modificar |
| Canviar | Llegir | **Llegir** | Llegir |
| Control total | Modificar | **Modificar** | Modificar |

La pràctica més neta és una compartició àmplia (*Canviar* per a usuaris autenticats) i afinar **només amb NTFS**. Així hi ha un sol lloc on mirar.

### Permisos bàsics

| NTFS | Permet |
| --- | --- |
| **Lectura** | Obrir i veure propietats |
| **Lectura i execució** | A més, executar i travessar carpetes |
| **Escriptura** | Crear i escriure |
| **Modificar** | Tot això, i esborrar |
| **Control total** | A més, canviar permisos i propietari. Als usuaris no els cal mai |

| Linux | A un fitxer | A un directori |
| --- | --- | --- |
| `r` (4) | Llegir-lo | Veure'n la llista |
| `w` (2) | Modificar-lo | **Crear i esborrar** dins |
| `x` (1) | Executar-lo | **Entrar-hi** |

Esborrar un fitxer depèn del permís del **directori**, no del fitxer.

<!-- prova -->
```bash
$ mkdir fons && touch fons/inventari.txt && chmod 640 fons/inventari.txt && chmod 750 fons
$ stat -c '%a %A %n' fons fons/inventari.txt
750 drwxr-x--- fons
640 -rw-r----- fons/inventari.txt
```

`640` es llegeix per dígits: 6 = 4+2 (el propietari llegeix i escriu), 4 (el grup llegeix), 0 (la resta, res). La **umask** diu quins permisos es treuen als fitxers nous:

<!-- prova -->
```bash
$ (umask 027; touch fons/nou.txt; mkdir fons/nova; stat -c '%a %n' fons/nou.txt fons/nova)
640 fons/nou.txt
750 fons/nova
```

| Permís especial | Efecte |
| --- | --- |
| **setgid** en un directori (`2770`) | Els fitxers nous són del grup del directori. Imprescindible en carpetes d'equip |
| **sticky** (`1777`) | Cadascú només pot esborrar el que és seu, com a `/tmp` |
| **setuid** en un programa (`4755`) | S'executa amb els permisos del propietari, com `passwd` |

### Herència

A **NTFS**, una carpeta transmet els permisos al que conté.

| | Explícit | Heretat |
| --- | --- | --- |
| D'on ve | Es posa en aquell objecte | De la carpeta pare |
| Es pot canviar allà | Sí | No, s'ha de canviar a dalt o tallar l'herència |
| Preferència | Més | Menys |

En **tallar l'herència** es pregunta si es volen copiar els permisos o treure'ls. **Copiar** un fitxer li dona els permisos de la carpeta nova. **Moure'l** dins del mateix volum en conserva els explícits, i això explica molts «no ho entenc, a tots els altres els funciona».

### Permisos efectius

Què pot fer de debò una persona, comptant tots els seus grups:

1. Una **denegació explícita** guanya a tot.
2. Després, els permisos **explícits** se sumen.
3. Després, la denegació **heretada**.
4. Al final, els permisos **heretats**, que també se sumen.
5. Si res no ho permet, està **denegat**.

**Exemple.** La Marta és de `catalogadors` (Modificar) i de `becaris` (denegar Escriptura, explícit). No pot escriure, encara que ho permeti l'altre grup. Per això les denegacions es fan servir poc: són difícils de trobar. Quasi sempre és millor **no permetre** que denegar.

Es consulten a *Propietats → Seguretat → Opcions avançades → Accés efectiu*, o a Linux provant-ho: `sudo -u marta test -w /srv/fons && echo sí`. Un canvi de grup no es nota fins que la persona **torna a iniciar sessió**.

## 5.5 Delegació de permisos

**Delegar** és donar una part de l'administració sense donar-la tota. A Active Directory es fa sobre una **unitat organitzativa**.

| Tasca | A qui |
| --- | --- |
| Restablir contrasenyes de l'OU `Prestec` | Grup `DEL_contrasenyes_prestec` |
| Unir equips a l'OU `Sales` | Tècnics d'aula |
| Modificar els membres d'un grup | El responsable del departament (*Gestionat per*) |

Es fa amb l'**Assistent de delegació de control** o amb `dsacls`. Bones pràctiques:

- Delegar en **grups**, mai en persones.
- La delegació més petita que resolgui el cas.
- Documentar-la: l'assistent serveix per posar-ne, no per veure'n la llista.
- Provar que **no** pot fer res més, i que no pot tocar administradors.

A Linux, la delegació es fa amb regles de `sudo` limitades a ordres concretes.

## 5.6 Llistes de control d'accés

Una **llista de control d'accés** (ACL) és la llista de qui pot fer què sobre un objecte. Cada línia és una **ACE**.

| | NTFS | POSIX (Linux) |
| --- | --- | --- |
| Entrades | Usuaris i grups, permetre i denegar | Usuaris i grups; només permetre |
| Llistes | **DACL** (accés) i **SACL** (auditoria) | Accés i **per defecte** (el que hereten els nous) |
| Herència | Dinàmica: un canvi a dalt baixa | En el moment de **crear** el fitxer |
| Ordres | `icacls`, `Get-Acl`, `Set-Acl` | `getfacl`, `setfacl` |

Els permisos clàssics de Linux només admeten un propietari i un grup. Amb una ACL se n'hi poden afegir més:

<!-- prova -->
```bash
$ setfacl -m g:games:rx,d:g:games:rx fons
$ getfacl -c fons
user::rwx
group::r-x
group:games:r-x
mask::r-x
other::---
default:user::rwx
default:group::r-x
default:group:games:r-x
default:mask::r-x
default:other::---
$ stat -c '%A %n' fons
drwxr-x--- fons
```

A `ls -l`, el signe `+` després dels permisos avisa que hi ha una ACL. I la línia **mask** és un sostre: cap usuari o grup amb nom no pot passar-lo. Un `chmod g-w` **canvia la màscara**, i pot deixar sense efecte permisos que la llista encara ensenya; `getfacl` ho marca amb `#effective`:

<!-- prova -->
```bash
$ setfacl -m g:games:rwx fons && chmod g-w fons
$ getfacl -c fons | grep games
group:games:rwx	#effective:r-x
default:group:games:r-x
```

Per la xarxa, NFSv4 té el seu propi model d'ACL, més semblant al de NTFS.

## 5.7 Directives de grup. Drets d'usuari. Directives de seguretat. Objectes de directiva. Àmbit de les directives. Plantilles

Una **directiva de grup** (GPO) és un conjunt de configuracions que els equips i els usuaris reben sols.

### Objectes de directiva

| Part | S'aplica a | Quan |
| --- | --- | --- |
| **Configuració de l'equip** | L'equip, hi entri qui hi entri | En arrencar, i cada 90 minuts (més fins a 30 d'aleatoris) |
| **Configuració de l'usuari** | La persona, entri on entri | En iniciar sessió, i cada 90 minuts |

| Apartat | Què s'hi posa |
| --- | --- |
| *Directives* | El que s'**imposa**: l'usuari no ho pot canviar i, si es treu la directiva, desapareix |
| *Preferències* | El que es **proposa**: unitats de xarxa, dreceres. L'usuari ho pot canviar i es queda |

Una GPO no fa res fins que s'**enllaça** a un lloc, un domini o una OU.

### Directives de seguretat i drets d'usuari

A *Configuració de l'equip → Directives → Configuració de Windows → Configuració de seguretat*: directives de comptes, **drets d'usuari**, opcions de seguretat, auditoria, tallafoc, serveis i BitLocker.

### Àmbit

S'apliquen en aquest ordre, i **l'última guanya**:

```text
 Local ─► Lloc ─► Domini ─► OU pare ─► OU filla
```

| Mecanisme | Efecte |
| --- | --- |
| **Bloquejar l'herència** en una OU | No hi arriben les de dalt |
| **Forçar** un enllaç (*Enforced*) | Passa per sobre del bloqueig i de les de baix |
| **Filtre de seguretat** | Només s'aplica a certs grups. Els equips han de conservar el permís de **llegir-la** |
| **Filtre WMI** | Segons característiques: només portàtils, només Windows 11 |
| **Processament en bucle** (*loopback*) | La configuració d'usuari depèn de l'equip on s'asseu: aules, quioscos |

**Exemple.** Al domini, una GPO prohibeix el llapis USB. A l'OU `Direccio`, una altra el permet. A Direcció **es permet**, perquè l'OU s'aplica després. Si la del domini és *forçada*, es prohibeix.

### Plantilles

Les **plantilles administratives** (`.admx`, amb els textos a `.adml`) diuen quines opcions surten a l'editor. Es poden afegir les de Firefox, Chrome, Office… Es guarden al **magatzem central**, `SYSVOL\…\Policies\PolicyDefinitions`, perquè tots els administradors vegin les mateixes.

També hi ha **línies base de seguretat** ja fetes (Microsoft, CIS), que són un bon punt de partida i s'han de provar abans.

### Comprovar

| Ordre | Per a |
| --- | --- |
| `gpupdate /force` | Aplicar ara |
| `gpresult /r` i `gpresult /h informe.html` | Què s'ha aplicat i què no, i **per què** |
| *Resultats de directiva de grup* (GPMC) | El mateix, a distància |

Si una directiva no s'aplica, gairebé sempre és perquè: és configuració d'**usuari** enllaçada a una OU d'**equips** (o al revés), l'objecte no és en aquella OU, una altra guanya, o el filtre de seguretat l'exclou.

Bones pràctiques: una GPO per a cada propòsit, amb un nom que ho digui; provar-la en una OU de proves; no tocar les dues per defecte, excepte per a contrasenyes; fer-ne còpia (`Backup-GPO`).

## Complements

### Bloquejar accessos no autoritzats

| Mesura | Evita |
| --- | --- |
| Llindar de bloqueig i contrasenyes llargues | Endevinar |
| Limitar **des d'on** i **quan** es pot entrar | Comptes usats a hores estranyes |
| Administradors que només entren a servidors | Que en roben la contrasenya en un equip qualsevol |
| Contrasenya d'administrador local diferent a cada equip (**Windows LAPS**) | Que un equip compromès els obri tots |
| Desactivar comptes sense ús | Comptes oblidats |
| Signatura SMB i LDAP, sense NTLM on es pugui | Suplantació a la xarxa |

### Matriu de permisos

Es fa **abans** de tocar res, i és la documentació:

| Recurs | Catalogadors | Préstec | Direcció | Informàtica |
| --- | --- | --- | --- | --- |
| `fons` | Modificar | Llegir | Llegir | Control total |
| `prestec` | — | Modificar | Llegir | Control total |
| `direccio` | — | — | Modificar | — |

Cada cel·la s'ha de provar, **també les buides**. I la fila de Direcció planteja una pregunta de debò: l'administrador hi hauria d'entrar?

### Glossari

| Terme | Definició |
| --- | --- |
| **ACE** | Una línia d'una llista de control d'accés |
| **GPMC** | Consola per administrar directives de grup |
| **UNC** | Ruta de xarxa: `\\servidor\recurs` |
| **LAPS** | Gestió automàtica de les contrasenyes d'administrador local |

## Aprofundiment

### Les dues portes, comprovades

Dues comparticions de Samba apunten a la mateixa carpeta, una de lectura i l'altra d'escriptura. Una tercera, d'escriptura, apunta a una carpeta on el grup només pot llegir. L'Anna és del grup; l'Oriol, no.

| Compartició | Carpeta (grup) | Anna llegeix | Anna escriu | Oriol |
| --- | --- | --- | --- | --- |
| Lectura | `rwx` | Sí | **Accés denegat** | Accés denegat |
| Escriptura | `rwx` | Sí | Sí | Accés denegat |
| Escriptura | `r-x` | Sí | **Accés denegat** | Accés denegat |

La primera i la tercera fila donen el **mateix missatge** per dos motius diferents. Per saber quina porta tanca, es prova al mateix servidor: si allà pot escriure, el que limita és la compartició.

I l'Oriol, que té usuari i contrasenya vàlids, no passa enlloc encara que la compartició digui «escriptura»: el nucli comprova els seus permisos com si fos assegut davant del servidor.

### Esborrar el que no es pot modificar

En un directori on tothom pot escriure hi ha un fitxer de `root` amb permisos `444`, de només lectura. Un usuari qualsevol fa `rm -f` i **desapareix**. El permís del fitxer protegeix el contingut; el del directori, els noms.

El mateix en un directori amb el bit *sticky* (`1777`), i encara que el fitxer sigui `666`:

```text
rm: cannot remove 't/r': Operation not permitted
```

### El grup dels fitxers nous

La Marta crea un fitxer en dues carpetes del grup `fons`:

| Permisos de la carpeta | El fitxer nou és del grup | Els companys hi poden entrar? |
| --- | --- | --- |
| `770` | `marta` | **No** |
| `2770`, amb setgid | `fons` | Sí, si la umask ho permet |

És la causa del clàssic «els fitxers que crea la Marta no els pot obrir ningú». El setgid resol el **grup**; perquè a més hi puguin **escriure**, cal una ACL per defecte o una umask `007`.

### Copiar, moure i crear no hereten igual

Una carpeta d'equip amb una ACL per defecte que dona `rwx` al grup `adm`. Hi arriben tres fitxers: un de copiat i un de mogut, tots dos amb permisos `600` a l'origen, i un de creat allà mateix.

<!-- prova -->
```bash
$ mkdir equip privat && setfacl -m d:g:adm:rwx equip && (umask 077; echo a > privat/copiat; echo b > privat/mogut)
$ cp privat/copiat equip/ && mv privat/mogut equip/ && (umask 022; echo c > equip/creat)
$ for f in copiat mogut creat; do echo "$f: $(getfacl -cE equip/$f | grep -E 'adm|mask' | paste -sd' ')"; done
copiat: group:adm:rwx mask::---
mogut:
creat: group:adm:rwx mask::rw-
```

- **Creat allà:** hereta la llista i el grup hi pot llegir i escriure.
- **Copiat:** té l'entrada, però `cp` ha respectat el `600` de l'origen i la **màscara** ha quedat a zero. Sembla que hi tinguin accés i no en tenen.
- **Mogut:** dins del mateix volum només canvia de nom, i conserva els permisos d'abans. No ha heretat res.

Es corregeix amb `setfacl -R -m g:adm:rwX,m::rwX equip`. La `X` majúscula dona l'execució només als directoris. I si `mv` creua a un altre volum, en realitat copia i esborra: el resultat pot ser diferent segons on fos el fitxer.

### Quina directiva guanya? Un cas complet

El PC014 és a `OU=Sales,OU=Equips`. La Marta és a `OU=Cataleg,OU=Usuaris`.

| GPO | Enllaçada a | Part | Què diu |
| --- | --- | --- | --- |
| A | Domini, **forçada** | Equip | Tallafoc activat |
| B | `Equips` | Equip | Tallafoc desactivat; bloqueig de pantalla als 10 minuts |
| C | `Sales` | Equip | Bloqueig als 3 minuts |
| D | `Cataleg` | Usuari | Unitat `F:` cap al fons |
| E | `Sales` | Usuari | Sense tauler de control |

Resultat quan la Marta seu al PC014:

- **Tallafoc activat**: A és forçada i passa per sobre de B.
- **Bloqueig als 3 minuts**: C s'aplica després de B.
- **Unitat `F:`**: D, perquè segueix la persona.
- **El tauler de control, disponible**: E és configuració d'**usuari** enllaçada on només hi ha **equips**. No li arriba a ningú.

Si a `Sales` s'activa el **processament en bucle**, E sí que s'aplica. En mode *combinar*, la Marta rep D i E; en mode *substituir*, només E, i perd la unitat `F:`.

### Diagnòstic ràpid

| Símptoma | Causa probable | Comprovació |
| --- | --- | --- |
| Llegeix per la xarxa i no pot desar | Una de les dues portes | Provar al servidor mateix |
| Tothom del grup hi entra menys un | Denegació explícita, o no ha tornat a entrar | *Accés efectiu*, `whoami /groups` |
| `getfacl` diu `rwx` i no pot escriure | La màscara | Buscar-hi `#effective` |
| Per NFS, els fitxers són d'algú altre | UID diferents als dos equips | `id` a tots dos costats |
| La directiva no surt a `gpresult` | OU equivocada, o part d'usuari i d'equip confoses | Moure l'objecte i `gpupdate` |
| Surt com a **denegada** | Filtre de seguretat o WMI | El motiu és al mateix informe |

## Exercicis resolts

??? example "1. La Marta és de `catalogadors` i de `becaris`. A la carpeta `fons`: `catalogadors`, Modificar, heretat; `becaris`, Denegar escriptura, **heretat**; `marta`, Escriptura, **explícit**. Pot escriure?"
    **Sí.** L'ordre és: denegacions explícites (cap), permisos explícits (`marta`, Escriptura: concedit). Windows s'atura aquí, i la denegació heretada no s'arriba a mirar.

    És el cas que trenca la regla simplificada «denegar sempre guanya». Un permís explícit passa per davant d'una denegació heretada. I també ensenya per què la llista està mal feta: hi ha un permís donat a una **persona**. D'aquí a un any, ningú no
    recordarà per què existeix.

??? example "2. Llegeix aquest `/etc/exports` i troba-hi els errors."
    ```text
    /srv/fons     192.0.2.0/24(ro,sync) 192.0.2.15(rw,sync,no_root_squash)
    /srv/nomines  192.0.2.30 (rw,sync)
    /srv/tmp      *(rw,sync)
    ```

    - **Línia 1:** `no_root_squash` permet que qui sigui `root` a `192.0.2.15` ho sigui sobre els fitxers del servidor. Fora.
    - **Línia 2:** hi ha un **espai** abans del parèntesi. `192.0.2.30` rep les opcions per defecte, de lectura, i **tothom** rep `rw` sobre les nòmines. És l'error greu.
    - **Línia 3:** qualsevol equip que hi arribi hi pot escriure. Com a mínim, limitar-ho a la xarxa.

    I un problema de fons: sense `sec=krb5p`, el control és per adreça i per UID, i les nòmines viatgen sense xifrar. Després de corregir-ho, `exportfs -ra` i revisar amb `exportfs -v`, que ensenya el que el servidor ha entès.

??? example "3. Tradueix a Linux: a la carpeta `fons`, `catalogadors` modifica, `direccio` llegeix i la resta no hi entra. Els fitxers nous han de funcionar igual."
    ```bash
    $ sudo chgrp catalogadors /srv/fons
    $ sudo chmod 2770 /srv/fons
    $ sudo setfacl -m g:direccio:rx,d:g::rwx,d:g:direccio:rx,d:o::- /srv/fons
    ```

    - `2770`: el grup hi pot fer de tot, la resta res, i els fitxers nous són del grup.
    - `g:direccio:rx`: l'accés d'avui.
    - Les entrades `d:`: el que heretaran els nous. Sense, Direcció veuria la carpeta però no els fitxers que s'hi creïn.

    Es prova amb els tres perfils, i sobretot el que ha de **fallar**: `sudo -u joan ls /srv/fons` ha de dir que no.

??? example "4. Els tècnics de l'aula han de poder restablir contrasenyes de l'alumnat, però no del professorat. Com ho delegues i com ho proves?"
    1. L'alumnat ha de ser en una **OU pròpia**: `OU=Alumnat,OU=Usuaris`. La delegació es fa sobre l'OU, no sobre un grup d'usuaris.
    2. Crear el grup `DEL_contrasenyes_alumnat`, amb els tècnics.
    3. Assistent de delegació sobre `Alumnat`: restablir contrasenyes i obligar a canviar-les a l'inici de sessió següent.
    4. **Provar-ho** amb un compte de tècnic: restablir la d'un alumne (sí), la d'un professor (no), la d'un administrador (no), i esborrar un alumne (no).
    5. Documentar-ho i auditar-ho: l'esdeveniment 4724 diu qui ha restablert la contrasenya de qui.

    Cal pensar en el risc: qui pot canviar la contrasenya d'un compte **pot entrar com aquell compte**. Per això mai no es delega sobre OU on hi hagi administradors.

## Preguntes de repàs

??? question "Compartició: *Llegir* per a Tothom. NTFS: *Modificar* per a la Marta. Pot desar des del seu equip? I asseguda al servidor?"
    Des del seu equip no: mana la compartició. Al servidor sí, perquè només compta NTFS.

??? question "Un directori té permisos `drwxr-xr-x` i és de `root`. Dins hi ha un fitxer `rw-rw-rw-`. En Joan el pot esborrar?"
    No. El pot modificar i buidar, però esborrar-lo demana escriptura al directori.

??? question "Has afegit la Marta al grup i encara diu «accés denegat». Què li demanes?"
    Que tanqui la sessió i torni a entrar. Els grups es llegeixen en iniciar sessió.

??? question "Una GPO amb el fons d'escriptori (configuració d'usuari) està enllaçada a l'OU `Equips` i no fa res. Per què?"
    Perquè els usuaris no són en aquesta OU. S'ha d'enllaçar a la dels usuaris o activar el processament en bucle.

??? question "Què té de perillós `no_root_squash` en NFS?"
    Que qui és `root` al seu equip també ho és sobre els fitxers del servidor.

## Criteris d'avaluació

| Criteri | Apartat |
| --- | --- |
| 5a Incorpora equips al domini. | 5.1 |
| 5b Preveu bloquejos d'accessos no autoritzats al domini. | Complements, 4.5 |
| 5c* Administra l'accés a recursos locals i recursos en xarxa, donant els permisos a grups i amb mínim privilegi. | 5.3–5.6 |
| 5d Atén als requeriments de seguretat. | 5.2, 5.5, Complements |
| 5e Implementa i verifica directives de grup. | 5.7 |
| 5f Assigna directives de grup. | 5.7 |
| 5g Documenta les tasques i les incidències. | Complements |
