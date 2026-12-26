# 0369 · Implantació de sistemes operatius

Apunts de teoria del mòdul **0369 (MP01) Implantació de sistemes operatius** del CFGS **Administració de Sistemes Informàtics en Xarxa (ASIX)**, perfil professional en ciberseguretat, 1r curs. Curs 2026-27.

!!! info "Què és aquest mòdul"
    És la base de tot el cicle. Aquí aprens a **instal·lar** sistemes lliures i propietaris, a **configurar-los**, a no perdre **les dades**, a **centralitzar-los** en un domini, a decidir **qui hi pot fer què**, a **vigilar-los**, a **auditar-los** i a
    **ajudar** la gent que els fa servir. Els apunts s'organitzen per resultats d'aprenentatge (RA), sense unitats formatives.

| Camp | Valor |
| --- | --- |
| Durada | 132 h al centre (4 h/setmana, setmanes 1–33) + 99 h d'estada a l'empresa |
| Entorn | Windows 11 26H2, Windows Server 2025 i Ubuntu 26.04 LTS, en màquines virtuals |
| Abans has de saber | Fer servir un ordinador. Res més |
| Referència | RD 1629/2009 (títol ASIX), RD 500/2024 i currículum de Catalunya, perfil de ciberseguretat (promocions 2024-2026 i posteriors) |

!!! note "Calendari provisional"
    Les setmanes són una proposta i poden canviar segons l'horari i el calendari de l'estada.

## Resultats d'aprenentatge

| RA | Enunciat | Activitat | Pes |
| --- | --- | --- | --- |
| RA1 | Instal·la sistemes operatius, analitzant-ne les característiques i interpretant-ne la documentació tècnica. | A1 | 15 % |
| RA2 | Configura el programari de base, atenent les necessitats d'explotació del sistema informàtic. | A2 | 12 % |
| RA3 | Assegura la informació del sistema, descrivint els procediments i utilitzant còpies de seguretat i sistemes tolerants a errors. | A3 | 19 % |
| RA4 | Centralitza la informació en servidors administrant estructures de dominis i analitzant-ne els avantatges. | A4 | 15 % |
| RA5 | Administra l'accés a dominis analitzant i respectant requeriments de seguretat. | A5 | 12 % |
| RA6 | Detecta problemes de rendiment monitorant el sistema amb les eines adequades i documentant el procediment. | A6 | 9 % |
| RA7 | Audita la utilització i l'accés a recursos, identificant i respectant les necessitats de seguretat del sistema. | A7 | 9 % |
| RA8 | Implanta programari específic amb estructura client/servidor donant resposta als requisits funcionals. | A8 | 9 % |

## Activitats i calendari

| Setmanes | Activitat | RA | Hores |
| --- | --- | --- | --- |
| 1–5 | [A1 · Instal·lar i arrencar](a1-installar.md) | RA1 | 20 |
| 6–9 | [A2 · Comptes, serveis i xarxa](a2-comptes-xarxa.md) (Pe1) | RA2 | 16 |
| 10–15 | [A3 · Discos, RAID i còpies](a3-discos-copies.md) | RA3 | 24 |
| 16–20 | [A4 · El domini](a4-domini.md) (Pe2) | RA4 | 20 |
| 21–24 | [A5 · Accés a recursos i directives](a5-recursos-directives.md) | RA5 | 16 |
| 25–27 | [A6 · Vigilar el rendiment](a6-rendiment.md) (Pe3) | RA6 | 12 |
| 28–30 | [A7 · Auditar els accessos](a7-auditar.md) | RA7 | 12 |
| 31–33 | [A8 · Desplegar i donar suport](a8-suport.md) (Pe4) | RA8 | 12 |

Tot passa a la mateixa xarxa, la d'`empresa.lab`, que creix d'activitat en activitat:

```text
        A1–A2                    A3                 A4–A5               A6–A7            A8
 pc01  Windows 11   ─┐
                     ├─►  dc01  Windows  ─►  domini empresa.lab  ─►  mesurar  ─►  desplegar
 srv01 Ubuntu Server ┘          Server       permisos, directives    i auditar    i donar suport
                          discos i còpies
```

## Com s'avalua

Cada RA es qualifica de 0 a 10 i se supera amb un 5. Amb tots els RA superats:

**QMP = 0,9 · (0,15 · RA1 + 0,12 · RA2 + 0,19 · RA3 + 0,15 · RA4 + 0,12 · RA5 + 0,09 · RA6 + 0,09 · RA7 + 0,09 · RA8) + 0,1 · Estada**

| Instrument | Què és | Quan |
| --- | --- | --- |
| **Pt1–Pt8** · Pràctiques amb configuració, comprovacions i informe tècnic | 55 % de cada RA | A cada activitat |
| **Pe1–Pe4** · Proves individuals teoricopràctiques | 25 % del RA | Setmanes 9, 20, 27 i 33 |
| **Q1–Q8** · Qüestionaris a Moodle | 10 % del RA | Al final de cada activitat |
| **G** · Graella d'observació | 10 % | A totes les sessions |

Un permís que no s'ha provat amb qui **no** ha de poder entrar no està acabat. Una còpia que no s'ha restaurat, tampoc.

## Com fer servir aquests apunts

- **[Teoria del currículum](teoria/index.md)**: els continguts oficials del mòdul, amb els mateixos títols i la mateixa numeració, explicats de manera general. És la referència per estudiar i preparar les proves.
- **Guia del laboratori** (les pàgines A1–A8): com es fa amb les eines de l'aula, activitat per activitat.

Cada pàgina de la guia té l'explicació amb ordres reals, el lliurament, preguntes d'autoavaluació i els criteris d'avaluació. Els criteris marcats amb un asterisc (*) estan contextualitzats o afegits a la programació.

!!! tip "Convencions"
    - A la guia, l'empresa fictícia `empresa.lab`; a la teoria, una biblioteca. Totes les persones i les dades són inventades.
    - Una línia que comença per `$` és una ordre de Linux; els blocs de PowerShell no porten cap símbol. La resta és el que respon.
    - L'ús d'IA generativa es permet per entendre ordres i errors, però s'ha de declarar a l'informe i cal provar cada resultat. No hi enganxis mai dades personals, contrasenyes ni claus.

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). Les marques són dels seus propietaris. Els textos oficials del currículum (resultats d'aprenentatge, criteris i títols dels continguts) són de la Generalitat de Catalunya.
