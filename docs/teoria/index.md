# Teoria del currículum

Aquesta secció desenvolupa els **continguts oficials** del mòdul 0369 *Implantació de sistemes operatius* (currículum del CFGS ASIX, perfil professional en ciberseguretat). Hi trobaràs els mateixos títols i la mateixa numeració que el
currículum, explicats de manera general.

- **Teoria del currículum** (aquesta secció): conceptes, comparacions i criteris per triar. Serveix per estudiar i per preparar les proves.
- **Guia del laboratori** (secció següent del menú): com es fa tot això amb les eines de l'aula, activitat per activitat.

Cada pàgina indica el resultat d'aprenentatge (RA) que treballa. Al final hi ha un apartat de **complements**, amb temes que ajuden a entendre els criteris d'avaluació però que no surten a la llista de continguts, un d'**aprofundiment**, amb proves de laboratori i taules de diagnòstic, quatre **exercicis resolts** i unes preguntes per repassar.

| Bloc de continguts | Resultat d'aprenentatge | Guia del laboratori |
| --- | --- | --- |
| [1. Instal·lació de programari lliure i propietari](1-installacio.md) | RA1 | [A1](../a1-installar.md) |
| [2. Administració de programari de base](2-programari-base.md) | RA2 | [A2](../a2-comptes-xarxa.md) |
| [3. Administració i assegurament de la informació](3-informacio.md) | RA3 | [A3](../a3-discos-copies.md) |
| [4. Administració de dominis](4-dominis.md) | RA4 | [A4](../a4-domini.md) |
| [5. Administració de l'accés al domini](5-acces-domini.md) | RA5 | [A5](../a5-recursos-directives.md) |
| [6. Supervisió del rendiment del sistema](6-rendiment.md) | RA6 | [A6](../a6-rendiment.md) |
| [7. Directives de seguretat i auditories](7-auditories.md) | RA7 | [A7](../a7-auditar.md) |
| [8. Resolució d'incidències i assistència tècnica](8-incidencies.md) | RA8 | [A8](../a8-suport.md) |

## Els exemples

Els exemples fan servir una **biblioteca** inventada, com la teoria de 0372, 0373, 0376 i 0377. Els de terminal són a
[`exemples/biblioteca/`](https://github.com/diegogonzalez48/0369-Implantacio-sistemes-operatius/tree/main/exemples/biblioteca) i funcionen en qualsevol Linux:

```bash
$ git clone https://github.com/diegogonzalez48/0369-Implantacio-sistemes-operatius.git
$ cd 0369-Implantacio-sistemes-operatius/exemples/biblioteca && ./crea.sh
```

## Convencions

- Una línia que comença per `$` és una ordre. La resta és el que respon.
- Les taules posen sempre **Linux i Windows de costat**. Si no es diu una altra cosa, Linux és Ubuntu o Debian.
- Les sortides mostrades s'han obtingut executant els exemples. Les dels apartats d'**aprofundiment** surten d'un laboratori amb Ubuntu 24.04 i Samba 4.19: a la versió 26.04 algun missatge pot canviar, i els temps i les mides depenen de cada màquina.
- Els noms i les adreces són els reservats per a documentació: `example.org`, `192.0.2.0/24`, `203.0.113.0/24`.
