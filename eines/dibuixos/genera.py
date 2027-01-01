"""Genera els dibuixos del web.

    python3 eines/dibuixos/genera.py    ->  docs/assets/images/*.svg

Els SVG es desen al repositori: el web no carrega cap script ni cap CDN.
Per canviar un dibuix, edita aquest fitxer i torna'l a executar; no retoquis
els SVG a mà. L'estil (estil.py) és el mateix a tots els mòduls.
"""
from estil import *


def arrencada():
    d = Dibuix("del-boto-al-sistema", 454, "Del botó a la pantalla d'inici",
        "El firmware UEFI llegeix la partició EFI, carrega el gestor d'arrencada i aquest carrega el nucli. A Linux segueixen initramfs i systemd; a Windows, smss, wininit i services. Secure Boot comprova la signatura del carregador i del nucli.")
    xs = d.cadena(112, (("g", "Firmware UEFI", "comprova el maquinari"), ("b", "Partició EFI", "FAT32, fitxers .efi"), ("l", "Gestor", "tria el sistema")), 70, 28, 772, 46)
    d.linia([(xs[2], 149), (xs[2], 168), (83, 168), (83, 188)], TINTA, 2.6, fletxa=True); d.text(400, 162, "un sistema o l'altre", 13, SUAU)
    for y, n, g, c, p in ((228, "Linux", "GRUB", "t", (("t", "Nucli"), ("t", "initramfs", "controladors"), ("t", "systemd", "primer procés"), ("t", "Serveis", "i inici de sessió"))), (316, "Windows", "bootmgfw", "b", (("b", "Nucli"), ("b", "smss"), ("b", "wininit"), ("b", "services", "i inici de sessió")))):
        d.caixa(28, y - 36, 110, 72, C[c][0], C[c][0], 9); d.text(83, y - 2, n, 16, "#ffffff", pes=700); d.text(83, y + 18, g, 13, "#ffffff", mono=True)
        d.linia([(140, y), (162, y)], TINTA, 2.6, fletxa=True); d.cadena(y, p, 62, 166, 772, 26)
    d.nota(364, "Secure Boot només deixa passar carregadors signats per algú de confiança.", "«No bootable device»: el problema és abans del gestor (disc, ordre d'arrencada o partició EFI).", "Si surt el menú i falla després, és el sistema.")
    return d


def diagnosi():
    d = Dibuix("diagnosi-capes", 500, "La primera pregunta que falla diu on és el problema",
        "Sis preguntes en ordre per diagnosticar la xarxa: l'enllaç, l'adreça, la passarel·la, internet, els noms i el servei, amb l'ordre que les respon i què vol dir que falli.")
    d.text(74, 74, "Pregunta", 13, SUAU, "start"); d.text(268, 74, "Com es mira", 13, SUAU, "start"); d.text(560, 74, "Si falla…", 13, SUAU, "start")
    for i, (q, o, f, c) in enumerate((("Hi ha enllaç?", "ip link", "cable, Wi-Fi o targeta", "g"), ("Tinc adreça?", "ip address", "DHCP o adreça mal posada", "b"), ("Hi ha passarel·la?", "ping 192.0.2.1", "màscara, VLAN, encaminador", "b"), ("Hi ha internet?", "ping 9.9.9.9", "encaminador o operador", "t"), ("Funcionen els noms?", "resolvectl query example.org", "DNS", "o"), ("Respon el servei?", "nc -vz example.org 443", "tallafocs o servidor", "l"))):
        y = 84 + i * 56; d.caixa(28, y, 744, 46, C[c][1], C[c][0], 8, 1.5); d.numero(52, y + 23, i + 1, C[c][0])
        d.text(74, y + 28, q, 15, anc="start", pes=700); d.text(268, y + 28, o, 14, anc="start", mono=True); d.text(560, y + 28, f, 14, C[c][0], "start", 600)
    d.nota(428, "Si la 4 va bé i la 5 no, és el DNS: no cal tocar res més.", "Compte: hi ha xarxes que bloquegen el ping. Si la 3 no respon però la 5 sí, la passarel·la funciona.")
    return d


def capes_disc():
    d = Dibuix("capes-disc", 440, "Del disc a la carpeta, capa per capa",
        "Tres discos físics formen volums físics. LVM els ajunta en un grup, del grup surten volums lògics, cada volum té un sistema de fitxers i es munta en una carpeta.")
    capes = (("Carpeta", "on s'hi arriba", "t"), ("Sistema de fitxers", "ext4, XFS", "t"), ("Volum lògic", "mida que pot créixer", "b"), ("Grup de volums", "tot l'espai, junt", "l"), ("Partició o disc", "el maquinari", "g"))
    for i, (n, s, c) in enumerate(capes):
        y = 66 + i * 58; d.text(28, y + 24, n, 15, C[c][0], "start", 700); d.text(28, y + 42, s, 13, SUAU, "start")
    def b(x, y, w, t, c, m=False): d.caixa(x, y, w, 46, C[c][1], C[c][0], 7, 1.6); d.text(x + w / 2, y + 28, t, 14, C[c][0], pes=700, mono=m)
    for x, w, t, f, l in ((210, 270, "/srv/dades", "XFS", "lv_dades · 300 GB"), (492, 160, "/home", "ext4", "lv_home · 150 GB")):
        b(x, 66, w, t, "t", True); b(x, 124, w, f, "t"); b(x, 182, w, l, "b")
    d.caixa(664, 182, 108, 46, FONS, BLAU, 7, 1.6, "5 4"); d.text(718, 210, "lliure: 50 GB", 13, BLAU)
    b(210, 240, 562, "vg_empresa · 500 GB", "l")
    for x, w, t in ((210, 218, "sdb · 200 GB"), (440, 218, "sdc · 200 GB"), (670, 102, "sdd · 100")): b(x, 298, w, t, "g")
    d.nota(364, "Si /srv/dades s'omple, s'allarga el volum amb l'espai lliure i després el sistema de fitxers, sense aturar res.", "Si falla un disc d'un grup sense redundància, es perden els volums que hi tenien dades: LVM sol no és RAID ni còpia.")
    return d


def domini():
    d = Dibuix("arbre-domini", 470, "Un domini és un arbre de calaixos",
        "A dalt hi ha el domini empresa.lab. A sota, les unitats organitzatives Usuaris, Grups i Equips. A dins, els comptes, els grups i els ordinadors. El nom complet es llegeix de baix a dalt.")
    d.bloc(400, 92, 240, 50, "empresa.lab", "dc=empresa,dc=lab", c="t", ple=True)
    for x, n, c, fills in ((150, "ou=Usuaris", "b", ("cn=Marta Soler", "cn=Joan Riba")), (400, "ou=Grups", "l", ("cn=G_Vendes", "cn=G_Direccio")), (650, "ou=Equips", "o", ("cn=pc01", "cn=srv01"))):
        d.linia([(400, 118), (400, 140), (x, 140), (x, 158)], SUAU, 2.2, fletxa=True); d.bloc(x, 182, 190, 44, n, c=c, mono=True)
        for i, f in enumerate(fills):
            y = 246 + i * 46; d.linia([(x - 80, 205), (x - 80, y), (x - 62, y)], SUAU, 2.2); d.caixa(x - 60, y - 17, 160, 34, FONS, C[c][0], 6, 1.5); d.text(x + 20, y + 5, f, 13, mono=True)
    d.linia([(252, 246), (282, 246), (282, 292), (318, 292)], TEAL, 2.4, "5 4", False)
    d.caixa(28, 322, 744, 54, TEAL_C, TEAL, 8); d.text(44, 345, "El nom complet de la Marta, de baix a dalt:", 14, anc="start", pes=600); d.text(44, 366, "cn=Marta Soler,ou=Usuaris,dc=empresa,dc=lab", 14, TEAL, "start", 700, True)
    d.nota(392, "Línia de punts: la Marta és membre de G_Direccio. Els permisos es donen al grup, no a la persona.", "Les directives s'enllacen a les OU i valen per als comptes i equips que hi ha a dins, no per als membres d'un grup.")
    return d


def tiquets():
    d = Dibuix("entrar-domini", 440, "La contrasenya no viatja: viatgen tiquets",
        "L'equip pregunta al DNS on és el controlador de domini. L'usuària s'identifica i rep un primer tiquet. Amb aquest demana un tiquet per al servidor de fitxers i l'hi presenta.")
    d.pc(92, 206, BLAU); d.text(92, 250, "Equip de", 15, pes=700); d.text(92, 269, "la Marta", 15, pes=700)
    for y, n, s, c in ((96, "DNS", "al controlador", LILA), (210, "Controlador de domini", "Kerberos", TEAL), (324, "Servidor de fitxers", "membre del domini", TARONJA)):
        d.servidor(600, y, c); d.text(630, y - 2, n, 14, c, "start", 700); d.text(630, y + 17, s, 13, SUAU, "start")
    def f(n, y1, y2, t, c, xe=350): d.linia([(160, y1), (566, y2)], c, 2.8, doble=True); d.numero(xe - len(t) * 3.9 - 24, (y1 + y2) / 2 + (xe - 363) * (y2 - y1) / 406, n, c); d.etiqueta(xe, (y1 + y2) / 2 + (xe - 363) * (y2 - y1) / 406, t, c, FONS, 14)
    f(1, 180, 96, "on hi ha un controlador?", LILA, 380); f(2, 200, 190, "soc la Marta → tiquet inicial", TEAL, 378); f(3, 220, 232, "tiquet per al fitxer?", TEAL, 378); f(4, 242, 324, "aquí tens el tiquet", TARONJA, 380)
    d.nota(372, "Sense DNS no es troba el controlador: és el primer que es mira quan un equip no entra al domini.", "Els tiquets porten l'hora. Amb més de cinc minuts de diferència entre rellotges, es rebutgen.")
    return d


def portes():
    d = Dibuix("dues-portes", 410, "Dues portes, i mana la més estreta",
        "Per la xarxa cal passar el permís de compartició i el permís del sistema de fitxers. Amb compartició Canviar i NTFS Lectura, el resultat és Lectura. Des del mateix servidor només compta el permís del sistema de fitxers.")
    def porta(x, y, h, t, v, c): d.caixa(x - 52, y - 60, 104, 120, C[c][1], C[c][0], 6, 2); d.caixa(x - 26, y + 60 - h, 52, h, FONS, C[c][0], 3, 2); d.text(x, y - 72, t, 14, C[c][0], pes=700); d.text(x, y + 82, v, 15, C[c][0], pes=700)
    d.text(28, 76, "Per la xarxa", 16, TEAL, "start", 700)
    d.pc(80, 182, BLAU); d.text(80, 226, "Client", 14, pes=600); porta(270, 182, 100, "Compartició", "Canviar", "b"); porta(480, 182, 52, "NTFS o POSIX", "Lectura", "o"); d.full(690, 196, TEAL); d.text(690, 240, "Resultat:", 13, SUAU); d.text(690, 260, "Lectura", 17, TEAL, pes=700)
    for a, b in ((112, 214), (326, 424), (536, 660)): d.linia([(a, 214), (b, 214)], TINTA, 3, fletxa=True)
    d.zona(28, 286, 744, 56, "Al mateix servidor", "g"); d.text(44, 330, "Només hi ha la segona porta: el permís de compartició no hi compta.", 14, anc="start")
    d.nota(354, "El més net: compartició àmplia i afinar només al sistema de fitxers. Així hi ha un sol lloc on mirar.")
    return d


def auditoria():
    d = Dibuix("auditoria-dues-condicions", 380, "Per auditar fitxers a Windows calen les dues claus",
        "Calen dues condicions: la directiva d'auditoria del sistema de fitxers activada i una entrada d'auditoria a la carpeta. Només amb les dues surt l'esdeveniment 4663 al registre de seguretat.")
    for x, n, t, a, b, c in ((150, 1, "Directiva d'auditoria", "Accés a objectes:", "Sistema de fitxers", "b"), (400, 2, "Auditoria a la carpeta", "SACL: qui i", "quina acció", "o")):
        d.caixa(x - 110, 74, 220, 120, C[c][1], C[c][0], 10, 2); d.numero(x - 84, 100, n, C[c][0]); d.text(x + 14, 106, t, 15, C[c][0], pes=700); d.clau(x, 132, C[c][0]); d.text(x, 166, a, 14); d.text(x, 184, b, 14)
    d.text(275, 142, "+", 26, pes=700); d.linia([(514, 134), (566, 134)], TINTA, 3, fletxa=True)
    d.bloc(672, 134, 200, 120, "Esdeveniment 4663", "qui, quin fitxer", "i quina acció", c="t", ple=True)
    for i, (a, b, r, c) in enumerate((("sí", "no", "Res al registre", VERMELL), ("no", "sí", "Res al registre", VERMELL), ("sí", "sí", "Queda registrat", TEAL))):
        x = 28 + i * 252; d.caixa(x, 220, 240, 66, FONS, c, 8, 1.8); d.text(x + 120, 246, f"directiva: {a} · carpeta: {b}", 14); d.text(x + 120, 270, r, 15, c, pes=700)
    d.nota(302, "Auditar-ho tot omple el registre i amaga el que importa: tria poques carpetes i poques accions.", "Linux ho fa amb una sola regla d'auditd sobre el fitxer o la carpeta.")
    return d


desa(arrencada, diagnosi, capes_disc, domini, tiquets, portes, auditoria)
