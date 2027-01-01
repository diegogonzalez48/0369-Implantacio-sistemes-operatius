# 0369 · Implantació de sistemes operatius (ASIX1)

**🌐 Web dels apunts: <https://diegogonzalez48.github.io/0369-Implantacio-sistemes-operatius/>**

Apunts de teoria del mòdul **0369 (MP01) Implantació de sistemes operatius** del CFGS ASIX, perfil professional en ciberseguretat, 1r curs, organitzats per resultats d'aprenentatge (RA1–RA8) i activitats (A1–A8).

Els apunts tenen dues parts: la [Teoria del currículum](docs/teoria/index.md), amb els títols oficials dels vuit blocs de continguts, i la guia del laboratori:

| Activitat | Tema | RA |
| --- | --- | --- |
| [Laboratori i normes](docs/laboratori.md) | Màquines, xarxa i normes | — |
| [A1](docs/a1-installar.md) | Instal·lar i arrencar: Windows 11 i Ubuntu Server | RA1 |
| [A2](docs/a2-comptes-xarxa.md) | Comptes, serveis i xarxa | RA2 |
| [A3](docs/a3-discos-copies.md) | Discos, RAID i còpies | RA3 |
| [A4](docs/a4-domini.md) | El domini: Active Directory i Samba | RA4 |
| [A5](docs/a5-recursos-directives.md) | Accés a recursos i directives | RA5 |
| [A6](docs/a6-rendiment.md) | Vigilar el rendiment | RA6 |
| [A7](docs/a7-auditar.md) | Auditar els accessos | RA7 |
| [A8](docs/a8-suport.md) | Desplegar i donar suport | RA8 |
| [Annex](docs/annex-historic.md) | De l'antic MP01 a 2026-27 | — |

Els fitxers de les pràctiques són a [`exemples/`](exemples/).

## Web

El web es genera amb [Zensical](https://zensical.org/) (successor de Material for MkDocs, que llegeix el mateix
`mkdocs.yml`) i es publica a GitHub Pages automàticament amb cada `push` a `main`.

Per activar-ho la primera vegada: **Settings → Pages → Build and deployment → Source: GitHub Actions**.

## Treballar en local

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install --require-hashes -r requirements.txt
zensical serve          # http://127.0.0.1:8000
```

Les pàgines són fitxers Markdown a `docs/`; el menú es defineix a `mkdocs.yml`.

## Provar els exemples

Un comentari abans de cada bloc de les pàgines (`<!-- prova -->`, `<!-- exemple: copia.sh -->`…) diu què s'ha de comprovar: que l'ordre dona la sortida mostrada, o que el codi és el del fitxer.

```bash
sudo apt install acl
python3 eines/prova.py            # comprova les pàgines
python3 eines/prova.py --escriu   # i torna a escriure les sortides mostrades
```

`eines/prova_sistema.sh` prova de debò els guions de la guia: comptes i bloqueig, RAID, LVM, quotes, còpies, permisos, Samba, NFS, auditoria i un domini de Samba. **Destrueix la configuració de la màquina**: només es pot fer servir en una d'un sol ús.

Els guions de PowerShell s'analitzen, i els que no necessiten un domini s'executen, a Windows Server 2025 amb GitHub Actions. Les instal·lacions i el domini de Windows no entren en cap prova automàtica.

## Manteniment

El web és estàtic: el risc és a la cadena de construcció (Python, Zensical i les actions), no al servidor.
Aquest repositori comparteix la plantilla de manteniment amb la resta de mòduls.

| Component | Versió | Fi de suport |
| --- | --- | --- |
| Ubuntu (contingut) | 26.04 LTS | abril de 2031 |
| Windows 11 (contingut) | 26H2 | 10/10/2028 (Pro Education) |
| Windows Server (contingut) | 2025 | 14/11/2034 |
| Zensical (generador) | 0.1.8 (beta, MIT) | sense data; manté `mkdocs.yml` |
| Python (CI) | 3.14 | 31/10/2030 |
| Runner de GitHub Actions | `ubuntu-26.04` | 29/05/2031 |
| Actions (checkout, setup-python, pages) | fixades per SHA | Node 24: 30/04/2028 |

**Automàtic**

- Dependabot obre cada dilluns una PR agrupada si hi ha versions noves (amb 7 dies d'espera).
- El workflow *Auditoria de seguretat* passa `pip-audit` (PyPI i OSV) a cada *push*, PR i l'1 de cada mes, i revisa els enllaços externs.
- El workflow *Exemples dels apunts* executa els exemples a Ubuntu 26.04 i a Windows Server 2025 a cada canvi i l'1 de cada mes.
- Cal tenir actives les alertes de Dependabot i el *secret scanning* amb *push protection* a *Settings → Advanced Security*.

**Revisions manuals**: cada setembre, fusionar les PR pendents, revisar aquesta taula i la versió de Windows 11; abans de l'octubre de 2030, passar a Python 3.15; abans del maig de 2031, canviar el
runner a la següent LTS d'Ubuntu.

### Actualitzar les dependències a mà

```bash
pip install pip-tools
pip-compile --generate-hashes --strip-extras --allow-unsafe -o requirements.txt requirements.in
pip-compile --generate-hashes --strip-extras --allow-unsafe -o .github/audit/requirements.txt .github/audit/requirements.in
```

Els dibuixos són a `docs/assets/images/` i es generen amb `python3 eines/dibuixos/genera.py` (només biblioteca estàndard). No es retoquen a mà.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). Els textos oficials del currículum són de la Generalitat de Catalunya.
