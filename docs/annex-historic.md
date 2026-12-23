# Annex · De l'antic MP01 a 2026-27

L'antic MP01 Implantació de sistemes operatius (Decret 197/2013) tenia 231 h: quatre unitats formatives (198 h) i 33 h de lliure disposició. Al perfil de ciberseguretat el mòdul té les mateixes hores totals, però 99 h es fan a l'empresa i 132 h al
centre, i s'organitza per resultats d'aprenentatge.

| Bloc de l'antic MP01 | On és ara | Què canvia |
| --- | --- | --- |
| UF1 (60 h), instal·lació, configuració i explotació: instal·lar sistemes | [A1](a1-installar.md) | Imatges verificades amb signatura, UEFI, TPM i Secure Boot, rescat |
| UF1: programari de base | [A2](a2-comptes-xarxa.md) | Contrasenyes llargues sense caducitat, bloqueig provat, Netplan |
| UF2 (80 h), gestió de la informació i de recursos en una xarxa: discos i còpies | [A3](a3-discos-copies.md) | Espais d'emmagatzematge en lloc de discos dinàmics, restauració comprovada |
| UF2: dominis | [A4](a4-domini.md) | Windows Server 2025, directives específiques, comparació amb Samba AD |
| UF2: accés al domini | [A5](a5-recursos-directives.md) | Matriu provada cel·la per cel·la, SMB 3 xifrat, ACL a Linux |
| UF3 (25 h), implantació de programari específic | [A8](a8-suport.md) | Autoinstall i ADK (MDT ja no existeix), grup pilot, atenció a l'usuari |
| UF4 (33 h), seguretat, rendiment i recursos: rendiment | [A6](a6-rendiment.md) | Línia de base, pressió de recursos (PSI), càrrega simulada |
| UF4: auditoria | [A7](a7-auditar.md) | Directiva avançada, `auditd`, informe amb accions |

L'ordre també canvia: el programari específic (antiga UF3) passa al final, quan ja hi ha un domini per desplegar-lo i 0371 ja ha treballat les imatges.

## I després d'aquest mòdul?

| Mòdul | Què hi continua |
| --- | --- |
| 0376 Implantació d'aplicacions web (1r) | Un servei sobre un servidor com `srv01` |
| 0377 Administració de SGBD (1r) | Un altre, amb els seus comptes i permisos |
| 0378 Seguretat i alta disponibilitat (1r) | La política de còpies, el xifratge i l'alta disponibilitat |
| 0374 Administració de sistemes operatius (2n) | LDAP i Kerberos a fons, Linux al domini, impressió, automatització i guions |
| 0370 Planificació i administració de xarxes (2n) | La xarxa que hi ha a sota |
| C037 Seguretat en sistemes, xarxes i serveis (2n) | Bastionar aquests sistemes |
| C038 Ciberseguretat i hacking ètic (2n) | Atacar-los i investigar-ne els registres |
