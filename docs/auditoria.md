# Auditoría

Hecha sobre el código de `main`, en Linux, con Blood 0.0.28 y rclone 1.76.1. Punto de partida: `blood check` pasa, `blood test` pasa (42 pruebas) y `blood lint` deja unos 21 avisos de estilo.

Cada punto dice cómo se sabe: **reproducido** en la app o con una prueba, o **leído** en el código sin haberlo provocado.

## Corregido

| Gravedad | Problema | Cómo se sabe | Arreglo |
|---|---|---|---|
| Alta | Nadie leía la salida de errores de rclone después de arrancar. Al llenarse (248 errores bastaron), rclone se paraba y las copias quedaban colgadas. | Reproducido | La ventana la vacía mientras haya algo en marcha. Comprobado con 400 KB de errores. |
| Alta | Un `servidores.json` o `ajustes.json` dañado se cargaba vacío y el siguiente guardado lo pisaba: se perdían todos los servidores. | Leído; ahora con prueba | Antes de escribir, el archivo ilegible se aparta como `….ilegible-1`. Si no se puede apartar, no se guarda. |
| Alta | Al pegar `sftp://ana:se@creta@equipo.com`, parte de la contraseña acababa en el campo del servidor y en disco. Con una `/` en la contraseña pasaba lo mismo con la carpeta. | Reproducido | Las credenciales acaban en la última `@`. |
| Media | Si una orden no llegaba a rclone, la copia quedaba «activa» para siempre y ocupaba un sitio de la cola. | Leído; ahora con prueba | La copia pasa a fallida y se puede reintentar. Las operaciones que dependían de esa orden se descartan. |
| Media | `Ctrl+L`, `Ctrl+N`, `Ctrl+A`, `Ctrl+Intro` y `Ctrl`+clic no hacían nada: respondían a la tecla Super. | Reproducido con `Ctrl+L`; los demás usan el mismo valor | Usan `cmd`, que es Ctrl en Linux y Windows, y Cmd en macOS. |
| Media | `Ctrl+Intro` con una fila recién pulsada la abría en lugar de copiarla al otro panel. | Reproducido al probar los paquetes | La fila deja pasar los atajos con la tecla principal. |

Límite del arreglo de direcciones: `ana:12/x@equipo` y `equipo:12/x@y` no se distinguen. Se trata siempre como contraseña, así que una dirección con puerto y una `@` en la carpeta hay que corregirla a mano.

## Corregido al portar a macOS y Windows

- **Mayúsculas en los nombres.** En esos sistemas `Foto.jpg` y `foto.jpg` son el mismo archivo. Antes de bajar se mira el disco, no solo la lista, así que se pregunta. Leído; ahora con prueba.
- **Nombres que envía el servidor.** En Windows, los nombres que no se pueden usar (`:`, `\`, `CON`…) se cambian en la copia de trabajo de una edición. Leído; ahora con prueba.

## Riesgos conocidos, sin cambio

- **Reemplazar escribe dentro del archivo remoto** para conservar dueño y permisos. Si la subida se corta, el archivo remoto queda a medias. Leído.
- **Ediciones sin subir al cerrar.** La copia se conserva en la carpeta de edición, pero la app no vuelve a ofrecerla. Leído.
- **Conectar por SFTP espera a `ssh-keygen`** en el hilo de la ventana. Suele ser inmediato. Leído.
- **`known_hosts` como enlace simbólico** se sustituye por un archivo normal al aprobar una huella. Leído.
- **Borrar enlaces por FTP** no se ha probado.

## Revisado sin problemas

- rclone escucha solo en `127.0.0.1`, con credenciales nuevas en cada sesión que viajan por entorno, no por argumentos.
- Las contraseñas van al llavero por la entrada estándar y no se escriben en `servidores.json`.
- Un servidor desconocido no se acepta sin aprobar su huella; una huella cambiada bloquea la conexión.
- Borrar en SFTP no sigue enlaces. La copia de trabajo de una edición se crea solo para la cuenta (`0700`).
- El historial de git no contiene claves ni contraseñas reconocibles.
