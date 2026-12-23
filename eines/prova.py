#!/usr/bin/env python3
"""Comprova que els exemples dels apunts fan el que diu la pàgina.

A les pàgines, un comentari just abans d'un bloc de codi diu què és:
  <!-- carpeta: cataleg -->   (un cop per pàgina) treballa en una còpia de exemples/cataleg
  <!-- exemple: cataleg.xml -->   el bloc és el fitxer sencer
  <!-- tros: cataleg.xsd -->      el bloc és un tros literal del fitxer
  <!-- fitxer: consulta.xq -->    crea aquest fitxer a la còpia
  <!-- prova -->                  executa les línies que comencen per «$ » i compara la sortida
  <!-- prova: falla -->           igual, però la darrera ordre ha d'acabar amb error
  <!-- oculta: ordre -->         executa l'ordre sense que surti a la pàgina; ha d'anar bé
Una línia «…» a la sortida vol dir «qualsevol cosa». Els blocs sense comentari no es comproven.

  python3 eines/prova.py [--escriu] [pàgina.md …]     --escriu: torna a escriure sortides i fitxers
"""
import os, re, shutil, subprocess, sys, tempfile
from pathlib import Path

ARREL = Path(__file__).resolve().parent.parent
AVISOS = re.compile(r"writing new configuration file|^\[warning\] \S*/basex")        # avisos inofensius d.altres mòduls
BLOC = re.compile(r"^( *)<!-- (exemple|tros|fitxer|prova)(?:: ([^>]*?))? -->\n+\1```([^\n]*)\n(.*?)^\1```", re.S | re.M)


def igual(mostrat, real):
    parts = [re.escape(p.strip("\n")) for p in re.split(r"^…$", mostrat, flags=re.M)]
    return re.fullmatch(".*".join(parts), real, re.S) is not None


def executa(codi, dins, falla, entorn):
    """Torna (text amb les sortides reals, errors)."""
    errors, nou = [], []
    ordres = re.findall(r"^\$ ((?:.*\\\n)*.*)\n?((?:(?!\$ ).*\n?)*)", codi, re.M)
    for i, (ordre, mostrat) in enumerate(ordres):
        r = subprocess.run(["bash", "-c", ordre], cwd=dins, env=entorn, text=True, stdin=subprocess.DEVNULL,
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=120)
        real = "\n".join(l.rstrip() for l in r.stdout.replace(f"file:{dins}/", "").replace(f"{dins}/", "").strip("\n").splitlines()
                         if not AVISOS.search(l))
        mostrat = "\n".join(l.rstrip() for l in mostrat.strip("\n").splitlines())
        if (r.returncode != 0) != (falla and i == len(ordres) - 1):
            errors.append(f"codi de sortida {r.returncode}: {ordre}\n{real}")
        be = igual(mostrat, real)
        if not be:
            errors.append(f"sortida diferent: {ordre}\n--- real\n{real}")
        nou += [f"$ {ordre}"] + ([mostrat if be else real] if (mostrat if be else real) else [])
    return "\n".join(nou) + "\n", errors


def main():
    escriu = "--escriu" in sys.argv
    pagines = [Path(a) for a in sys.argv[1:] if a != "--escriu"] or sorted((ARREL / "docs").rglob("*.md"))
    dolents = blocs = 0
    for pagina in pagines:
        text = pagina.read_text(encoding="utf-8-sig")
        c = re.search(r"<!-- carpeta: ([\w-]+) -->", text)
        if not c:
            continue
        with tempfile.TemporaryDirectory() as t:
            dins = Path(t).resolve() / c[1]
            shutil.copytree(ARREL / "exemples" / c[1], dins)
            entorn = {**os.environ, "HOME": t, "LC_ALL": "C.UTF-8", "EINES": str(ARREL / "eines"),
                       "XDEBUG_MODE": "off"}      # Xdebug canvia la sortida de var_dump
            entorn.pop("GITHUB_ACTIONS", None)      # yamllint canvia el format de la sortida si la troba

            def bloc(m):
                nonlocal dolents, blocs
                sagnat, tipus, arg, llengua, codi = m.groups()
                codi, nou, errors = re.sub(rf"^{sagnat}", "", codi, flags=re.M), None, []
                if tipus == "exemple":
                    nou = (dins / arg).read_text(encoding="utf-8-sig")
                    errors = [] if nou == codi else [f"el bloc no és igual que {arg}"]
                elif tipus == "tros":
                    pla = lambda s: "\n".join(l.strip() for l in s.strip().splitlines())
                    errors = [] if pla(codi) in pla((dins / arg).read_text(encoding="utf-8-sig")) else [f"el tros no és a {arg}"]
                elif tipus == "fitxer":
                    (dins / arg).parent.mkdir(parents=True, exist_ok=True)
                    (dins / arg).write_text(codi)
                else:
                    nou, errors = executa(codi, dins, arg == "falla", entorn)
                blocs += 1
                for e in errors:
                    if escriu and tipus != "tros" and not e.startswith("codi"):
                        continue
                    dolents += 1
                    print(f"MALAMENT {pagina}:{text[:m.start()].count(chr(10)) + 1}: {e}\n")
                if not (escriu and nou is not None):
                    return m[0]
                cos = "".join((sagnat + l).rstrip() + "\n" for l in nou.splitlines())
                return m[0][:m.start(5) - m.start()] + cos + m[0][m.end(5) - m.start():]

            nou = BLOC.sub(bloc, text)
            for m in re.finditer(r"<!-- oculta: (.+?) -->", text):
                _, errors = executa(f"$ {m[1]}\n…\n", dins, False, entorn)
                blocs, dolents = blocs + 1, dolents + bool(errors)
                if errors:
                    print(f"MALAMENT {pagina}: {errors[0]}\n")
        if nou != text:
            pagina.write_text(nou)
    print(f"{blocs} blocs comprovats, {dolents} errors")
    return dolents > 0


if __name__ == "__main__":
    sys.exit(main())
