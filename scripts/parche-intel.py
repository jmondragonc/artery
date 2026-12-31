"""Hace que la app para Mac Intel compile sus sombreadores al abrir.

La biblioteca precompilada de Blood 0.0.28 no dibuja texto, iconos ni imágenes en GPU AMD
(comprobado en una Radeon RX 5500 XT). Blood la descarta y compila el código que lleva incluido
cuando su huella no coincide, así que basta con cambiar un byte de esa huella.

Falla si la huella no aparece exactamente una vez: al actualizar Blood hay que revisarlo.
"""
import sys

HUELLA = bytes.fromhex("442de0c3c754d506d5dd080eeb72a48e62af2861fe4ab2ef9df0b72413aac756")

ruta = sys.argv[1]
with open(ruta, "rb") as f:
    datos = bytearray(f.read())
if datos.count(HUELLA) != 1:
    sys.exit(f"La huella aparece {datos.count(HUELLA)} veces en {ruta}; se esperaba una.")
datos[datos.index(HUELLA)] ^= 0xFF
with open(ruta, "r+b") as f:
    f.write(datos)
print(f"{ruta}: compilará sus sombreadores al abrir")
