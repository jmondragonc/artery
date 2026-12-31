<p align="center"><img src="recursos/artery.svg" width="120" alt=""></p>

# Artery

Cliente de archivos remoto para Linux: SFTP, FTP y FTPS en dos paneles, fácil de usar. Está hecho en [Blood](https://github.com/anomalyco/blood) con [PoraUI](https://github.com/Porabuild/PoraUI). [rclone](https://rclone.org) hace las transferencias.

## Qué hace

- Sube y baja archivos arrastrándolos entre tu equipo y el servidor, con varias copias a la vez.
- Abre un archivo del servidor con cualquier programa instalado y lo sube cada vez que guardas.
- Pregunta antes de sobrescribir y antes de borrar.
- Guarda las contraseñas en el llavero del sistema, no en un archivo.
- Comprueba la huella de cada servidor SFTP con tu `known_hosts`.

## Instalar

Es una primera versión, probada solo en Debian 13 con KDE y Wayland. Hay que compilarla.

1. Pon Blood 0.0.28 en `~/.local/opt/blood-0.0.28`.
2. Pon rclone 1.76.1 en `~/.local/opt/rclone-1.76.1/rclone`. Para usar otra ruta, define `CLIENTE_RCLONE` al abrir la app.
3. Instala las bibliotecas del sistema. Pide `sudo`:

   ```sh
   scripts/instalar-dependencias.sh
   ```

4. Compila e instala para tu usuario:

   ```sh
   scripts/instalar.sh
   ```

Artery aparece en el menú de aplicaciones. También se abre con `~/.local/bin/artery`.

La app usa además `secret-tool`, `gio`, `notify-send` y `ssh-keyscan`.

## Desarrollo

- `blood test` ejecuta las pruebas.
- `scripts/abrir.sh` compila si hace falta y abre la app con tus servidores.
- `scripts/probar.sh` la abre con un servidor SFTP local desechable, sin tocar tus datos.
- [`docs/estado.md`](docs/estado.md) explica los módulos, las decisiones y los límites conocidos.

## Licencia

[MIT](LICENSE).
