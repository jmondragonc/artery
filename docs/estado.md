# Estado al 2026-12-31

Contexto para retomar el proyecto en una sesión nueva. El plan completo está en `plan.md`.

## Pedido del usuario
- Cliente de archivos remoto para Linux, y desde el 2026-12-31 también para macOS y Windows, parecido a Transmit de macOS. FileZilla y Dolphin no le gustan.
- Hecho en Blood con los componentes de PoraUI: https://github.com/Porabuild/PoraUI
- Primero el plan (escrito y aprobado hasta la fase 5). Después, una propuesta de interfaz basada en PoraUI.

## Sistemas e idiomas

- `sistema.blood` reúne lo que cambia entre sistemas: rutas, carpetas, llavero, papelera y programas. Dentro de la app las rutas son siempre como en Unix; en Windows, `C:\Users` es `/C:/Users`. `nativa` e `interna` convierten.
- `nativo/` tiene el código C y Objective-C: llavero, papelera, «Abrir con», idioma del sistema y mensaje de arranque.
- `idioma.blood` traduce y `textos.blood` es el catálogo, con la frase en español como clave. Un módulo que no conoce el idioma crea la frase con `idioma.m`; la vista la traduce al mostrarla. Una frase nueva se añade al catálogo en los siete idiomas: `idioma_tests.blood` y `scripts/comprobar-textos.py` fallan si falta.
- El motor de texto de Blood en Linux no busca otra fuente si a la suya le faltan caracteres. En chino, la app pide a fontconfig una que los tenga al arrancar; al cambiar a chino hay que reiniciarla. macOS y Windows no lo necesitan.
- Mac Intel: la biblioteca de sombreadores de Blood 0.0.28 no dibuja texto en GPU AMD. `scripts/parche-intel.py` obliga a compilarlos al abrir. Revisarlo al actualizar Blood.
- `scripts/empaquetar-linux.sh` crea el `.deb` para Debian 13. `scripts/prueba/linux.sh` lo instala, lo usa y lo quita en un contenedor limpio, con llavero y FTPS.
- rclone termina con la app: `setpriv` en Linux, una entrada estándar que se cierra en macOS y un grupo de procesos en Windows.
- En Windows, el fin de las transferencias se avisa dentro de la ventana.

## Paquetes

- `VERSION` manda. Una etiqueta `v*` ejecuta `release.yml`: compila, prueba y deja un borrador. Lo publica una persona.
- `scripts/prueba/paquete.py` instala y usa cada paquete con ratón y teclado contra un SFTP y un FTPS desechables. Hace clic en posiciones fijas: si cambia la distribución de la ventana, hay que ajustarlo.
- Sin firma de desarrollador, macOS y Windows avisan al abrir.

## Estado

Fases 1 a 5 de `plan.md` hechas: es la primera versión acordada.

- Instalar o actualizar: `scripts/instalar.sh`. Deja Artery en el menú de aplicaciones y en el escritorio, con el ejecutable en `~/.local/bin/artery`.
- Abrir durante el desarrollo: `scripts/abrir.sh`. Compila solo si cambió el código.
- Probar sin tocar datos reales: `scripts/probar.sh`.

Módulos: `motor` (rclone), `ajustes` (preferencias), `panel` (listas), `programas` (los instalados en el sistema), `edicion` (archivos abiertos con ellos), `servidores` (guardado, KWallet, huellas, ayudante), `transferencias` (reglas de la cola), `modelo` (estado y mensajes), `operaciones` (qué se pide a rclone y qué se hace con la respuesta), `vista`, `main`.

Atajos: flechas, Re Pág y Av Pág para moverse; izquierda y derecha para cambiar de panel; Intro abre; Ctrl+Intro copia al otro panel; Retroceso o Alt+Arriba sube de carpeta; Alt+Izquierda y Alt+Derecha son atrás y adelante; Ctrl+L pide una ruta; Mayús+clic elige un tramo; F2 renombra; Supr borra; F5 recarga; Ctrl+A elige todo; Ctrl+N crea carpeta.

Ajustes (`ajustes.blood`, guardados en `~/.config/artery/ajustes.json`): copias a la vez, qué hacer si el archivo existe al subir y al bajar, reintentos, límite de subida y de bajada, limpiar la lista, aviso de escritorio, carpeta inicial, ocultos y modo oscuro. Se aplican al momento. De fábrica se pregunta antes de sobrescribir.

Interfaz (rehecha el 2026-12-31 sobre las capturas oficiales de Transmit 5, no sobre el canvas): dos paneles pegados, sin barra lateral ni casillas. Cada panel tiene lugares, atrás, adelante, subir y la ruta completa. El panel derecho es la lista de servidores hasta conectar. La persona rechazó la versión anterior porque no podía salir de la carpeta inicial del servidor.

Importar de Transmit 5 (`transmit.blood`, solo macOS): lee `~/Library/Application Support/Transmit/Connections.transmitstore`, una lista de propiedades binaria de `NSKeyedArchiver`, sin cambiarla. Trae SFTP, FTP y FTPS con su carpeta inicial y sus lugares remotos; omite lo demás y lo dice. No lee las contraseñas del llavero de Transmit. El identificador `transmit-…` evita repetir servidores al importar otra vez.

Abrir con otro programa (`programas.blood`, `edicion.blood`): clic derecho y «Abrir con…», o doble clic, que usa el último programa elegido para esa extensión. Un archivo del servidor se baja a `~/.cache/artery/edicion/<azar>` (modo 700), se vigila cada 400 ms y se sube al guardar. Antes de subir se compara tamaño y fecha con el servidor; si cambió, se pregunta. Las copias con cambios sin subir no se borran.

Siguiente paso pedido: un editor de código dentro de la app.

Decisiones que conviene no deshacer:

- Los campos de PoraUI tampoco tienen menú de clic derecho. En `vista.blood` hay que usar `escribible` y `busqueda`, no `poraui.input` ni `poraui.search_field`: son los que lo añaden. La orden elegida se aplica en `textos` (`main.blood`), cuando el campo recupera el foco. Un mensaje nuevo que cambie el texto de un campo debe añadirse también a `anotar`.
- Los campos de PoraUI v0.4.0 no tratan el doble clic. `seleccion.blood` mira cada pulsación después de cada vuelta de la ventana y selecciona todo el texto, en cualquier campo. Depende de `scene.eph.grip_serial`, un dato interno de `ui`: revisarlo al actualizar Blood.

- Lo que sube encima de un archivo existente usa `Inplace`. Sin eso, rclone crea otro archivo y se pierden dueño y permisos. A cambio, si la conexión se corta a mitad, el del servidor queda incompleto y hay que reintentar.
- Para probar conflictos con `rclone serve sftp` hace falta `--dir-cache-time 0s`: si no, no ve los cambios hechos por fuera.

- Encima de «Inicio» (ruta vacía, la carpeta personal del servidor) siempre está `/`.
- Todo botón sin texto lleva explicación al pasar el puntero (`mando` y `explicar` en `vista`). La persona lo pidió: no hay que adivinar qué hace un icono.
- `id_nombre` en `vista` repite la estructura de `dibujar`. Si cambia una, cambia la otra, o el campo de la barra no recibe el teclado.

- SFTP pide a rclone los tipos de clave que ya están en `known_hosts` (`host_key_algorithms`). Sin eso, rclone negocia otra clave del mismo servidor y la rechaza como si hubiera cambiado.

- Borrar en SFTP usa `skip_links`. Sin eso, borrar un enlace a una carpeta vacía la carpeta de destino.
- Borrar en este equipo mueve a la papelera con `gio trash`.
- Las copias usan `IgnoreTimes`. Sin eso, en FTP se omite un archivo cambiado que pesa lo mismo.
- FTPS usa TLS 1.2: con 1.3, `vsftpd` corta las subidas grandes con un error 426. El puerto 990 usa TLS implícito.
- Antes de copiar, crear o renombrar se vuelve a mirar el destino, porque la lista puede estar vieja.
- KWallet y `ssh-keyscan` corren en otro proceso (`--ayudante`) para no congelar la ventana.

Probado el 2026-12-31 con OpenSSH y `vsftpd` en Docker y con `rclone serve ftp`: conexión con clave, frase de paso y contraseña, huella, subir, bajar, conflictos, cancelar, reintentar, crear, renombrar, borrar y papelera. La ventana real, en un KWin virtual. Ratón y teclado, simulados con la herramienta de PoraUI.

Probado también en la ventana real, con ratón y teclado simulados por KWin: navegar por un servidor real (solo lectura), arrastrar, menú y ruta escrita.

Sin probar: tildes con el teclado físico, FTPS implícito, enlaces simbólicos en FTP y carpetas con miles de archivos.

Límites:

- Las traducciones no las ha revisado nadie que hable esos idiomas de nacimiento.
- Un certificado FTPS propio se rechaza; no hay forma de aceptarlo desde la app.
- Cambiaron dos puntos del plan: un servidor a la vez en lugar de pestañas, y el motor se prueba contra servidores reales en lugar de un `service` falso.

## Fase 1: resultado
Se puede seguir con Blood y PoraUI. Probado el 2026-12-30 en KDE con Wayland:
- La app compila en unos 9 s, abre su ventana y lista un SFTP local en la `Table`, con tildes y ñ. Se ejecuta con `scripts/probar.sh`.
- La galería de PoraUI v0.4.0 abre bien.
- KWallet: guardar, leer y borrar funciona con `secret-tool`, que recibe la contraseña por entrada estándar. Falta integrarlo en la app.
- `rclone` termina aunque la app muera de golpe (`setpriv --pdeathsig`).
- `rclone rcd` rechaza servidores desconocidos y responde 401 sin credenciales (probado con `curl`).


Para la fase 2:
- La `Table` de PoraUI no dibuja `Item.icon`, ni casillas ni barras de progreso en las filas. El diseño los usa: hará falta una tabla propia con piezas de PoraUI.
- La ventana despierta con el socket (`Shell.fd`). El estado no puede guardar descriptores; la petición vive fuera de él.
- Falta poner el motor detrás de un `service`, como pide el plan.
- Herramientas: `~/.local/opt/blood-0.0.28` y `~/.local/opt/rclone-1.76.1`.

## Datos de PoraUI v0.4.0
- Claro: fondo `#f7f6f5`, superficie `#ffffff`, texto `#18181b`, acento `#be1835`.
- Oscuro: fondo obsidiana, texto `#fafafa`, acento `#d91e3e`.
- Radio base 8, radio de campos 12, espaciado 4. Texto de controles 14, leyendas 12.
- Tokens: `bindings/blood/packages/theme/`. Capturas: `bindings/blood/docs/images/`. Catálogo: `bindings/blood/docs/catalog.json`.
- Ejemplo más cercano a esta app: `bindings/blood/examples/workspace/main.blood`.

## Decidido el 2026-12-30
- Público: desarrolladores en Linux.
- Primera versión hasta la fase 5, sin edición remota, sincronización, S3 ni otras nubes.

## Por decidir
- Nada pendiente. El nombre es Artery desde el 2026-12-31; antes fue Phoenix FTP (`phoenix-ftp`) y `cliente-sftp`. Al abrir, `mudar` trae los datos de cualquiera de los dos, y las contraseñas se buscan en KWallet con los tres nombres. La carpeta del proyecto y el espacio de nombres `cliente` del código conservan el suyo.
