#!/usr/bin/env python3
"""Prueba un paquete ya instalado como lo usaría una persona, con ratón y teclado.

Contra un servidor SFTP y otro FTPS desechables: conecta, sube, baja, edita y borra. Cada paso se comprueba en el disco.
Escribe en la carpeta personal y en el llavero, así que solo corre en una máquina desechable (`CI=true`).

    paquete.py <ejecutable> <rclone> <carpeta de capturas>
"""
import base64
import json
import os
import re
import shutil
import subprocess
import sys
import time

if os.environ.get("CI") != "true":
    sys.exit("Esta prueba escribe en la carpeta personal y en el llavero. Solo corre con CI=true.")

EXE, RCLONE, FOTOS = (os.path.abspath(x) for x in sys.argv[1:4])
MAC, WIN = sys.platform == "darwin", sys.platform == "win32"
AQUI = os.path.dirname(os.path.abspath(__file__))
CASA = os.path.expanduser("~")
BASE = os.path.join(CASA, "prueba-artery")
LOCAL = os.path.join(BASE, "local")
if MAC:
    DATOS, EDICION = f"{CASA}/Library/Application Support/Artery", f"{CASA}/Library/Caches/Artery/edicion"
elif WIN:
    DATOS, EDICION = f"{CASA}/AppData/Roaming/Artery", f"{CASA}/AppData/Local/Artery/edicion"
else:
    DATOS, EDICION = f"{CASA}/.config/artery", f"{CASA}/.cache/artery/edicion"
CLAVE = "Prueba-ñ-1"
procesos = []


def orden(*a, **k):
    return subprocess.run(a, check=True, capture_output=True, text=True, encoding="utf-8", **k).stdout


# Ventana, ratón y teclado de cada sistema. Las coordenadas son del interior de la ventana.
if MAC:
    MANDO = os.path.join(BASE, "mando")

    def marco(pid):
        r = subprocess.run([MANDO, "ventana", str(pid)], capture_output=True, text=True)
        return tuple(map(int, r.stdout.split())) if r.returncode == 0 else None

    def frente(pid):
        subprocess.run([MANDO, "frente", str(pid)])

    def pulsar(x, y, veces):
        orden(MANDO, "clic", str(x), str(y), str(veces))

    def tecla(nombre, principal=False):
        orden(MANDO, "tecla", str({"intro": 36, "suprimir": 117}[nombre]), str(int(principal)))

    def foto(nombre):
        subprocess.run(["screencapture", "-x", os.path.join(FOTOS, nombre + ".png")])
elif WIN:
    import ctypes
    from ctypes import wintypes

    U = ctypes.windll.user32
    U.SetProcessDpiAwarenessContext(ctypes.c_void_p(-4))
    U.FindWindowW.restype = wintypes.HWND

    def ventana():
        return U.FindWindowW(None, "Artery")

    def marco(_pid):
        v = ventana()
        if not v:
            return None
        r, p = wintypes.RECT(), wintypes.POINT(0, 0)
        U.GetClientRect(wintypes.HWND(v), ctypes.byref(r))
        U.ClientToScreen(wintypes.HWND(v), ctypes.byref(p))
        return (p.x, p.y, r.right, r.bottom)

    def frente(_pid):
        # Windows solo deja pasar al frente a quien acaba de recibir una tecla.
        U.keybd_event(0x12, 0, 0, 0)
        U.SetForegroundWindow(wintypes.HWND(ventana()))
        U.keybd_event(0x12, 0, 2, 0)

    def pulsar(x, y, veces):
        U.SetCursorPos(int(x), int(y))
        time.sleep(0.15)
        for _ in range(veces):
            U.mouse_event(2, 0, 0, 0, 0)
            time.sleep(0.04)
            U.mouse_event(4, 0, 0, 0, 0)
            time.sleep(0.04)

    def tecla(nombre, principal=False):
        codigo, extendida = {"intro": (0x0D, 0), "suprimir": (0x2E, 1)}[nombre]
        if principal:
            U.keybd_event(0x11, 0, 0, 0)
        U.keybd_event(codigo, 0, extendida, 0)
        time.sleep(0.05)
        U.keybd_event(codigo, 0, extendida | 2, 0)
        if principal:
            U.keybd_event(0x11, 0, 2, 0)

    def foto(nombre):
        ruta = os.path.join(FOTOS, nombre + ".png")
        subprocess.run(["powershell", "-NoProfile", "-Command", "Add-Type -A System.Windows.Forms,System.Drawing; $b=[Windows.Forms.Screen]::PrimaryScreen.Bounds; $i=New-Object Drawing.Bitmap $b.Width,$b.Height; [Drawing.Graphics]::FromImage($i).CopyFromScreen(0,0,0,0,$i.Size); $i.Save('" + ruta + "')"])
else:
    def marco(pid):
        r = subprocess.run("xdotool search --onlyvisible --name '^Artery$' | tail -1", shell=True, capture_output=True, text=True).stdout.strip()
        if not r:
            return None
        g = dict(x.split("=") for x in orden("xdotool", "getwindowgeometry", "--shell", r).split())
        return tuple(int(g[k]) for k in ("X", "Y", "WIDTH", "HEIGHT"))

    def frente(pid):
        subprocess.run("xdotool windowfocus $(xdotool search --onlyvisible --name '^Artery$' | tail -1)", shell=True)

    def pulsar(x, y, veces):
        orden("xdotool", "mousemove", str(x), str(y))
        time.sleep(0.1)
        orden("xdotool", "click", "--repeat", str(veces), "--delay", "60", "1")

    def tecla(nombre, principal=False):
        orden("xdotool", "key", ("ctrl+" if principal else "") + {"intro": "Return", "suprimir": "Delete"}[nombre])

    def foto(nombre):
        subprocess.run(["import", "-window", "root", os.path.join(FOTOS, nombre + ".png")])


def esperar(que, condicion, segundos=20):
    fin = time.time() + segundos
    while time.time() < fin:
        try:
            r = condicion()
        except OSError:
            r = None
        if r:
            print(f"  bien: {que}", flush=True)
            return r
        time.sleep(0.2)
    foto("fallo")
    sys.exit(f"  MAL: {que} (tras {segundos} s)")


def escribir(ruta, texto):
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    with open(ruta, "w", encoding="utf-8", newline="") as f:
        f.write(texto)


def leer(ruta):
    with open(ruta, encoding="utf-8", newline="") as f:
        return f.read()


def servir(nombre, puerto, *programa):
    registro = open(os.path.join(BASE, nombre + ".log"), "wb")
    procesos.append(subprocess.Popen(programa, stdout=registro, stderr=registro, stdin=subprocess.DEVNULL))
    import socket

    def abierto():
        with socket.create_connection(("localhost", puerto), 1):
            return True
    esperar(f"servidor {nombre}", abierto)


def preparar():
    shutil.rmtree(BASE, ignore_errors=True)
    os.makedirs(FOTOS, exist_ok=True)
    escribir(os.path.join(LOCAL, "subir.txt"), "hola, señal ñ\n")
    for s in ("sftp", "ftps"):
        for n in ("bajar", "borrar", "editar"):
            escribir(os.path.join(BASE, s, n + ".txt"), f"{n} en {s}\n")
    if MAC:
        orden("clang", "-fobjc-arc", os.path.join(AQUI, "mac.m"), "-framework", "AppKit", "-o", MANDO)
    llave, anfitrion = os.path.join(BASE, "id"), os.path.join(BASE, "anfitrion")
    for x in (llave, anfitrion):
        orden("ssh-keygen", "-q", "-t", "ed25519", "-N", "", "-f", x)
    escribir(os.path.join(CASA, ".ssh", "known_hosts"), "[127.0.0.1]:2222 " + " ".join(leer(anfitrion + ".pub").split()[:2]) + "\n")
    # Sin caché, para que vea los cambios hechos en el disco.
    servir("sftp", 2222, RCLONE, "serve", "sftp", os.path.join(BASE, "sftp"), "--addr", "127.0.0.1:2222", "--user", "prueba", "--authorized-keys", llave + ".pub", "--key", anfitrion,
           "--dir-cache-time", "0s", "--vfs-cache-mode", "off", "--config", "NUL" if WIN else "/dev/null")
    servidores = [{"id": "prueba-sftp", "nombre": "SFTP", "protocolo": "Sftp", "equipo": "127.0.0.1", "puerto": "2222", "usuario": "prueba", "acceso": "Clave", "archivo_clave": llave.replace("\\", "/")}]
    if MAC or WIN:
        cert, key = os.path.join(BASE, "cert.pem"), os.path.join(BASE, "key.pem")
        orden("openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "30", "-subj", "/CN=localhost", "-addext", "subjectAltName=DNS:localhost", "-addext", "extendedKeyUsage=serverAuth", "-keyout", key, "-out", cert)
        # La app solo acepta certificados en los que confíe el sistema.
        if MAC:
            orden("sudo", "security", "add-trusted-cert", "-d", "-r", "trustRoot", "-k", "/Library/Keychains/System.keychain", cert)
        else:
            orden("certutil", "-addstore", "-f", "Root", cert)
        servir("ftps", 2121, sys.executable, os.path.join(AQUI, "ftps.py"), os.path.join(BASE, "ftps"), "2121", "prueba", CLAVE, cert, key)
        datos = {"id": "prueba-ftps", "nombre": "FTPS", "protocolo": "Ftps", "equipo": "localhost", "puerto": "2121", "usuario": "prueba", "acceso": "Contrasena"}
        servidores.append(datos)
        r = subprocess.run([EXE, "--ayudante"], input=json.dumps({"clase": "recordar", "datos": datos, "secreto": CLAVE}).encode(), capture_output=True, timeout=30)
        if json.loads(r.stdout)["error"]:
            sys.exit(f"El llavero no guardó la contraseña: {r.stdout!r}")
        print("  bien: contraseña en el llavero", flush=True)
    escribir(os.path.join(DATOS, "servidores.json"), json.dumps(servidores))
    escribir(os.path.join(DATOS, "ajustes.json"), json.dumps({"carpeta": "~/prueba-artery/local", "idioma": "en", "limpiar": True, "programas": [{"extension": "txt", "programa": "habitual"}]}))
    return servidores


def main():
    servidores = preparar()
    entorno = {k: v for k, v in os.environ.items() if k != "CLIENTE_RCLONE"}
    if not (MAC or WIN):
        entorno["CLIENTE_RCLONE"] = RCLONE
    app = subprocess.Popen([EXE], env=entorno)
    procesos.append(app)
    esperar("la ventana se abre", lambda: marco(app.pid), 40)
    time.sleep(3)
    frente(app.pid)
    time.sleep(1)
    foto("1-inicio")

    def clic(x, y, veces=1):
        """`x` e `y` negativas cuentan desde el otro borde. La ventana se dibuja en puntos."""
        mx, my, ancho, alto = marco(app.pid)
        pulsar(mx + (x if x >= 0 else ancho + x), my + (y if y >= 0 else alto + y), veces)
        time.sleep(0.7)

    def fila(lado, n, veces=1):
        ancho = marco(app.pid)[2]
        clic(200 if lado == "local" else ancho // 2 + 200, 166 + 28 * n, veces)

    def borrar(lado, n):
        fila(lado, n)
        tecla("suprimir")
        time.sleep(0.7)
        clic(-50, -25)

    # La estrella guarda la carpeta actual en los marcadores y la quita.
    def marcadores():
        return json.loads(leer(os.path.join(DATOS, "ajustes.json"))).get("lugares", [])
    clic(marco(app.pid)[2] // 2 - 127, 103)
    esperar("la estrella añade el marcador", lambda: len(marcadores()) == 1)
    clic(marco(app.pid)[2] // 2 - 127, 103)
    esperar("la estrella quita el marcador", lambda: not marcadores())

    for i, s in enumerate(servidores):
        nombre = s["nombre"].lower()
        raiz = os.path.join(BASE, nombre)
        print(nombre, flush=True)
        clic(marco(app.pid)[2] // 2 + 150, 134 + 58 * i)
        time.sleep(4)
        foto(f"2-{nombre}-conectado")
        fila("local", 0)
        tecla("intro", True)
        esperar("sube", lambda: leer(os.path.join(raiz, "subir.txt")) == "hola, señal ñ\n")
        time.sleep(1.5)
        fila("remoto", 0)
        tecla("intro", True)
        esperar("baja", lambda: leer(os.path.join(LOCAL, "bajar.txt")) == f"bajar en {nombre}\n")
        time.sleep(1.5)
        borrar("local", 0)
        esperar("mueve a la papelera", lambda: not os.path.exists(os.path.join(LOCAL, "bajar.txt")))
        time.sleep(1)
        borrar("remoto", 1)
        esperar("borra en el servidor", lambda: not os.path.exists(os.path.join(raiz, "borrar.txt")))
        time.sleep(1.5)
        if MAC or WIN:
            fila("remoto", 1, 2)

            def copia():
                for d, _, archivos in os.walk(EDICION):
                    if "editar.txt" in archivos and leer(os.path.join(d, "editar.txt")) == f"editar en {nombre}\n":
                        return os.path.join(d, "editar.txt")
            ruta = esperar("abre para editar", copia)
            time.sleep(4)
            foto(f"3-{nombre}-editor")
            # Que se abra el editor, y no otra cosa.
            lista = orden("tasklist") if WIN else orden("ps", "-axo", "command")
            editor = "notepad.exe" if WIN else "TextEdit.app"
            esperar(f"abre {editor}", lambda: editor.lower() in lista.lower(), 1)
            escribir(ruta, "editado\n")
            esperar("sube lo editado", lambda: leer(os.path.join(raiz, "editar.txt")) == "editado\n")
            subprocess.run(["taskkill", "/F", "/IM", "notepad.exe"] if WIN else ["killall", "TextEdit"], capture_output=True)
            time.sleep(1)
            frente(app.pid)
            time.sleep(1)
        foto(f"4-{nombre}-final")
        # Desconectar: con el botón de expulsar del panel y, la segunda vez, con el de arriba.
        # En macOS, el de arriba deja sitio a los botones de la ventana.
        if nombre == "sftp":
            clic(marco(app.pid)[2] // 2 + 24, 103)
        else:
            clic(140 if MAC else 60, 24)
        time.sleep(1.5)
        foto(f"4-{nombre}-desconectado")
    if app.poll() is not None:
        sys.exit(f"La app se cerró sola: {app.returncode}")
    def quedan():
        if WIN:
            lista = orden("powershell", "-NoProfile", "-Command", "Get-CimInstance Win32_Process -Filter \"Name='rclone.exe'\" | ForEach-Object { \"$($_.ProcessId) padre $($_.ParentProcessId): $($_.CommandLine)\" }")
        else:
            lista = orden("ps", "-axo", "pid,ppid,command")
        return [x for x in lista.splitlines() if "rclone" in x and x.rstrip().endswith(" rcd")]
    # Sin esto, no ver ninguno después no probaría nada.
    esperar("rclone está en marcha", quedan)
    app.kill()
    app.wait()
    vivos = []

    def ninguno():
        vivos[:] = quedan()
        return not vivos
    try:
        esperar("rclone termina con la app", ninguno, 10)
    except SystemExit:
        print(f"app: {app.pid}", *vivos, sep="\n")
        raise
    if MAC or WIN:
        # Para mirar a ojo que hay letras y no cuadros.
        escribir(os.path.join(LOCAL, "中文 Привет ñ.txt"), "")
        for i in ("zh", "ru", "de"):
            escribir(os.path.join(DATOS, "ajustes.json"), json.dumps({"carpeta": "~/prueba-artery/local", "idioma": i}))
            app = subprocess.Popen([EXE], env=entorno)
            procesos.append(app)
            esperar(f"se abre en {i}", lambda: marco(app.pid), 40)
            time.sleep(3)
            foto(f"5-idioma-{i}")
            app.kill()
            app.wait()
    if MAC:
        # El mismo archivo inventado que usa `transmit_tests.blood`.
        trozos = re.findall(r't\.push\("([^"]+)"\)', leer(os.path.join(AQUI, "..", "..", "transmit_tests.blood")))
        almacen = f"{CASA}/Library/Application Support/Transmit/Connections.transmitstore"
        os.makedirs(os.path.dirname(almacen), exist_ok=True)
        with open(almacen, "wb") as f:
            f.write(base64.b64decode("".join(trozos)))
        escribir(os.path.join(DATOS, "servidores.json"), "[]")
        escribir(os.path.join(DATOS, "ajustes.json"), json.dumps({"carpeta": "~/prueba-artery/local", "idioma": "en"}))
        app = subprocess.Popen([EXE], env=entorno)
        procesos.append(app)
        esperar("se abre sin servidores", lambda: marco(app.pid), 40)
        time.sleep(3)
        frente(app.pid)
        time.sleep(1)
        foto("6-transmit-antes")
        _, _, ancho, alto = marco(app.pid)
        clic(ancho * 3 // 4 + 75, alto // 2 + 48)
        esperar("importa los servidores de Transmit", lambda: len(json.loads(leer(os.path.join(DATOS, "servidores.json")))) == 6)
        time.sleep(1)
        foto("7-transmit-despues")
        app.kill()
        app.wait()
    print("Todo bien")


try:
    main()
finally:
    for p in procesos:
        if p.poll() is None:
            p.kill()
