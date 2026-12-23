# Laboratori i normes

Cada alumne administra **la seva pròpia empresa**: un client i un servidor de cada família. El que facis malament a l'A2, ho trobaràs a l'A5.

## 1. Les màquines

| Màquina | Sistema | RAM | Disc | Adreça | Des de |
| --- | --- | --- | --- | --- | --- |
| `pc01` | Windows 11 Pro Education 26H2 | 4 GB | 64 GB | `10.10.10.101` | A1 |
| `srv01` | Ubuntu Server 26.04 LTS | 2 GB | 25 GB, i 4 discos d'1 GB a l'A3 | `10.10.10.11` | A1 |
| `dc01` | Windows Server 2025 Standard (avaluació de 180 dies) | 4 GB | 60 GB, i 3 discos de 10 GB a l'A3 | `10.10.10.10` | A3 |
| `pc02` | Ubuntu Desktop 26.04 LTS, optatiu | 4–6 GB | 25 GB | `10.10.10.102` | A1 |

Amb **16 GB** de RAM hi caben totes menys una. Amb **8 GB**, engega'n dues i instal·la `dc01` sense escriptori.

!!! warning "La llicència d'avaluació caduca"
    `dc01` té 180 dies. Si l'instal·les al novembre, no arriba al juny. `slmgr /dlv` diu quants en queden i `slmgr /rearm` els renova: fes-ho a la primavera, abans que caduqui, i apunta-ho al registre de canvis.

## 2. La xarxa

Una **xarxa NAT** de VirtualBox: les màquines es veuen entre elles i surten a internet, però des de fora no s'hi pot entrar.

```bash title="Al teu equip"
$ VBoxManage natnetwork add --netname empresa --network 10.10.10.0/24 --enable --dhcp on
$ VBoxManage modifyvm srv01 --nic1 natnetwork --nat-network1 empresa
```

La passarel·la és `10.10.10.1`. A l'A2 deixaràs de fer servir el DHCP als servidors, i a l'A4 el DNS passarà a ser `dc01`.

A l'aula, les màquines també poden ser a Proxmox. Les adreces de l'enunciat manen sobre les d'aquests apunts.

## 3. Els fitxers

```bash title="A srv01, un sol cop"
$ git clone https://github.com/diegogonzalez48/0369-Implantacio-sistemes-operatius.git
$ cd 0369-Implantacio-sistemes-operatius/exemples
```

| Carpeta de `exemples/` | Què hi ha | Activitat |
| --- | --- | --- |
| `usuaris/` | Alta des d'un CSV, contrasenyes i bloqueig | A2 |
| `discos/` | RAID simulat amb fitxers | A3 |
| `copies/` | Còpia, restauració i temporitzador | A3 |
| `domini/` | Domini amb Windows i amb Samba | A4 |
| `recursos/` | Samba, NFS i permisos | A5 |
| `rendiment/` | Llindars i línia de base | A6 |
| `auditoria/` | Regles d'`auditd` i directiva de Windows | A7 |
| `desatesa/` | Fitxers de resposta i actualitzacions | A8 |
| `biblioteca/` | Exemples de la teoria | — |

**Llegeix cada guió abans d'executar-lo**, sobretot els que demanen `sudo` o ser administrador. Si no saps dir què fa una línia, pregunta-ho. Les guies [Bash segur](https://diegogonzalez48.github.io/Bash-Segur/) i
[PowerShell segur](https://diegogonzalez48.github.io/PowerShell-Segur/) expliquen la sintaxi.

## 4. Instantànies

Una instantània de cada màquina, **apagada**, al començament de cada activitat: `abans-A2`, `abans-A3`… A partir de l'A4, les de `dc01` i `pc01` es fan i es restauren **juntes**: si no, es trenca la confiança amb el domini.

Serveix per desfer una pràctica. **No és una còpia de seguretat**: és al mateix disc que la màquina.

## 5. Registre de canvis

Cada canvi s'anota abans de passar al següent. És el mateix format de 0376, 0377, 0378 i C037:

| Data i hora | Què | Per què | Comprovació | Com es desfà |
| --- | --- | --- | --- | --- |
| 20/10 9:15 | `usermod -aG vendes bserra` a `srv01` | Petició 2026-031 | `id bserra` ensenya `vendes` | `gpasswd -d bserra vendes` |

Si no saps omplir l'última columna, encara no estàs a punt per fer el canvi.

## 6. Normes

!!! danger "Dades i ètica"
    1. **Cap dada personal real** a comptes, fitxers ni captures.
    2. Cap contrasenya ni clau de producte en un lliurament o en un repositori.
    3. Les ordres que esborren discos es fan **només** dins d'una màquina virtual, i després de mirar dues vegades el nom del disc.
    4. L'auditoria i les proves d'accés es fan a les teves màquines. No entris a les d'un company sense permís, encara que puguis.
    5. En l'assistència remota de l'A8, no s'agafa mai el control sense avisar.

## 7. Plantilla de l'informe

Objectiu, entorn i versions, procediment (pas, ordre, comprovació), proves del que **ha de fallar**, incidències, registre de canvis, documentació consultada i declaració d'ús d'IA. L'informe de l'A1 i el de l'A8 porten un resum en anglès de cinc a
deu línies.
