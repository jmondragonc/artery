#!/usr/bin/env python3
"""Comprueba que cada frase que usa el código está en `textos.blood`, y que no sobra ninguna.

Que cada una tenga los siete idiomas y los mismos huecos lo comprueba `idioma_tests.blood`.
"""
import glob
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# Mayúscula inicial, pero no son frases para la persona.
FUERA = {"Artery", "NUL", "Downloads", "Desktop", "Documents", "Name", "Size", "ModTime", "IsDir", "Español", "English", "Deutsch", "Chinese"}


def literales(s):
    """Posición y texto de cada literal, también los que van dentro de una interpolación."""
    salida = []

    def cadena(i):
        ini = i
        i += 1
        while s[i] != '"':
            if s[i] == "\\" or s.startswith("$$", i):
                i += 2
            elif s.startswith("${", i):
                nivel, i = 1, i + 2
                while nivel:
                    if s[i] == '"':
                        i = cadena(i)
                        continue
                    nivel += {"{": 1, "}": -1}.get(s[i], 0)
                    i += 1
            else:
                i += 1
        salida.append((ini, s[ini + 1:i]))
        return i + 1

    i = 0
    while i < len(s):
        if s.startswith("//", i):
            i = s.find("\n", i)
            if i < 0:
                break
        elif s[i] == "'":
            i = s.index("'", i + (3 if s[i + 1] == "\\" else 1)) + 1
        elif s[i] == '"':
            i = cadena(i)
        else:
            i += 1
    return sorted(salida)


def leer(nombre):
    with open(os.path.join(RAIZ, nombre), encoding="utf-8") as f:
        return f.read()


def main():
    catalogo = {fila.group(1) for fila in re.finditer(r'^    \["((?:[^"\\]|\\.)*)"', leer("textos.blood"), re.M)}
    usadas, fallos = set(), []
    for ruta in sorted(glob.glob(os.path.join(RAIZ, "*.blood"))):
        archivo = os.path.basename(ruta)
        if archivo.endswith("_tests.blood") or archivo in ("textos.blood", "package.blood"):
            continue
        s = leer(archivo)
        for ini, texto in literales(s):
            if texto in catalogo:
                usadas.add(texto)
                continue
            previo = s[s.rfind("\n", 0, ini) + 1:ini]
            marcado = re.search(r"(?:\.d|\bm|\bclave)\($", previo)
            # Una frase suelta: empieza con mayúscula y no lleva código dentro.
            suelta = re.match(r"[A-ZÁÉÍÓÚÑ¿¡][a-záéíóúñ]+(?:[ ….?:]|$)", texto) and "$" not in texto and texto not in FUERA and "Desktop Entry" not in texto
            # Los errores de rclone y de SSH que se buscan para explicarlos.
            if marcado or (suelta and not previo.endswith(".contains(")):
                fallos.append(f"{archivo}:{s.count(chr(10), 0, ini) + 1}: sin traducir: {texto}")
    fallos += [f"textos.blood: nadie usa: {x}" for x in sorted(catalogo - usadas)]
    print("\n".join(fallos) or f"{len(catalogo)} frases, todas en el catálogo")
    return 1 if fallos else 0


if __name__ == "__main__":
    sys.exit(main())
