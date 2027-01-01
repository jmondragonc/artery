<p align="center"><img src="recursos/artery.svg" width="120" alt=""></p>

# Artery

A two-pane SFTP, FTP and FTPS client for macOS, Windows and Linux. It is written in [Blood](https://github.com/anomalyco/blood) with [PoraUI](https://github.com/Porabuild/PoraUI). [rclone](https://rclone.org) does the transfers.

## Features

- Drag files between your computer and the server, with several copies at a time.
- Bookmark folders: drag one to the bar above the path, right-click it, or select it and click the star.
- Open a server file with any installed app. Artery uploads it every time you save.
- Artery asks before it overwrites or deletes, unless you change that in Settings.
- Passwords are stored in the system keychain: Keychain on macOS, Credential Manager on Windows, and the Secret Service (such as KWallet) on Linux.
- The fingerprint of every SFTP server is checked against your `known_hosts`.
- On macOS, import your servers and their saved folders from Transmit 5. Passwords are not imported.
- Available in English, Spanish, Brazilian Portuguese, French, German, Russian and Simplified Chinese. Artery follows the system language; you can pick another one in Settings.

## Install

Download Artery from the [releases page](https://github.com/jmondragonc/artery/releases). rclone is included.

The packages are not signed with a developer certificate, so macOS and Windows show a warning the first time. You can check a download against `SHA256SUMS.txt`.

### macOS 15 or later

1. Download the `.dmg` for your Mac: `macos-arm64` for Apple silicon, `macos-x64` for Intel.
2. Open it and drag Artery to Applications.
3. Open Artery. macOS blocks it and offers no way to continue; close the message.
4. Go to **System Settings > Privacy & Security**, scroll down and click **Open Anyway**.

### Windows 10 (1809) or later, 64-bit

Run `Artery-…-windows-x64-setup.exe`. It installs for your account only and does not need administrator rights. If SmartScreen appears, click **More info > Run anyway**.

To use Artery without installing it, extract `Artery-…-windows-x64-portable.zip` and open `artery.exe`. Settings are still stored in your user profile.

### Debian 13 and systems based on it, such as Wild OS, 64-bit

Download `artery_…_amd64.deb` and install it from its folder:

```sh
sudo apt install ./artery_*_amd64.deb
```

Artery then appears in the applications menu. If you installed it earlier with `scripts/instalar.sh`, remove that copy, or the menu keeps opening it:

```sh
rm -f ~/.local/bin/artery ~/.local/share/applications/artery.desktop "$(xdg-user-dir DESKTOP)/artery.desktop"
```

Your servers and settings stay.

### Build it on Linux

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

Artery also uses `secret-tool`, `gio`, `notify-send` and `ssh-keyscan`. For Chinese, install a font such as Noto Sans CJK and restart Artery after you change the language.

## Known limits

- An FTPS server needs a certificate that your system trusts. Self-signed certificates are rejected.
- Artery connects to one server at a time.
- When you replace a file on the server, Artery writes into it to keep its owner and permissions. If the connection drops halfway, the file is left incomplete and you have to retry.

## Development

The code, its comments and the documents in `docs/` are in Spanish.

- `blood test` runs the tests.
- `scripts/comprobar-textos.py` checks that every phrase is in the translation catalog, `textos.blood`.
- `scripts/abrir.sh` builds the app if needed and opens it with your servers (Linux).
- `scripts/probar.sh` opens it with a disposable local SFTP server and leaves your data alone (Linux).
- [`docs/estado.md`](docs/estado.md) explains the modules and decisions, and [`docs/auditoria.md`](docs/auditoria.md) lists what the audit found.

To release a version, update `VERSION`, write `docs/releases/v<version>.md` and push the tag `v<version>`. GitHub Actions builds the packages, uses each one against disposable servers and creates a draft release.

## License

[MIT](LICENSE). The licenses of the bundled software are in [`recursos/licencias`](recursos/licencias).
