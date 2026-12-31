"""icono-windows.py <exe> <ico>: mete el icono en el ejecutable. Blood no enlaza recursos de Windows.

La ventana de Blood busca el icono con el identificador 1.
"""
import ctypes
import struct
import sys
from ctypes import wintypes

RT_ICON, RT_GROUP_ICON, IDIOMA = 3, 14, 0
K = ctypes.WinDLL("kernel32", use_last_error=True)
K.BeginUpdateResourceW.restype = wintypes.HANDLE
K.BeginUpdateResourceW.argtypes = [wintypes.LPCWSTR, wintypes.BOOL]
K.UpdateResourceW.argtypes = [wintypes.HANDLE, ctypes.c_void_p, ctypes.c_void_p, wintypes.WORD, ctypes.c_char_p, wintypes.DWORD]
K.EndUpdateResourceW.argtypes = [wintypes.HANDLE, wintypes.BOOL]


def bien(r):
    if not r:
        raise ctypes.WinError(ctypes.get_last_error())
    return r


with open(sys.argv[2], "rb") as f:
    ico = f.read()
cuantos = struct.unpack_from("<HHH", ico)[2]
h = bien(K.BeginUpdateResourceW(sys.argv[1], False))
grupo = struct.pack("<HHH", 0, 1, cuantos)
for i in range(cuantos):
    cabecera, (largo, donde) = ico[6 + 16 * i:6 + 16 * i + 8], struct.unpack_from("<II", ico, 6 + 16 * i + 8)
    bien(K.UpdateResourceW(h, RT_ICON, i + 1, IDIOMA, ico[donde:donde + largo], largo))
    grupo += cabecera + struct.pack("<IH", largo, i + 1)
bien(K.UpdateResourceW(h, RT_GROUP_ICON, 1, IDIOMA, grupo, len(grupo)))
bien(K.EndUpdateResourceW(h, False))
print(f"{sys.argv[1]}: {cuantos} tamaños de icono")
