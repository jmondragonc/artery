<p align="center"><img src="recursos/artery.svg" width="120" alt=""></p>

# Artery

An easy-to-use, two-pane SFTP, FTP and FTPS client for Linux. It is written in [Blood](https://github.com/anomalyco/blood) with [PoraUI](https://github.com/Porabuild/PoraUI). [rclone](https://rclone.org) does the transfers.

## Features

- Drag files between your computer and the server, with several copies at a time.
- Open a server file with any installed app. Artery uploads it every time you save.
- Artery asks before it overwrites or deletes.
- Passwords are stored in the system keychain, not in a file.
- The fingerprint of every SFTP server is checked against your `known_hosts`.

## Install

This is a first version, tested only on Debian 13 with KDE and Wayland. You need to build it.

1. Put Blood 0.0.28 in `~/.local/opt/blood-0.0.28`.
2. Put rclone 1.76.1 in `~/.local/opt/rclone-1.76.1/rclone`. To use another path, set `CLIENTE_RCLONE` when you open the app.
3. Install the system libraries. This asks for `sudo`:

   ```sh
   scripts/instalar-dependencias.sh
   ```

4. Build and install for your user:

   ```sh
   scripts/instalar.sh
   ```

Artery appears in the applications menu. You can also open it with `~/.local/bin/artery`.

The app also uses `secret-tool`, `gio`, `notify-send` and `ssh-keyscan`.

## Development

The code, its comments and the documents in `docs/` are in Spanish.

- `blood test` runs the tests.
- `scripts/abrir.sh` builds the app if needed and opens it with your servers.
- `scripts/probar.sh` opens it with a disposable local SFTP server and leaves your data alone.
- [`docs/estado.md`](docs/estado.md) explains the modules, decisions and known limits.

## License

[MIT](LICENSE).
