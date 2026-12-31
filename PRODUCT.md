# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

Nota: el producto es una app nativa de escritorio para Linux. `web` es el valor más cercano que admite este esquema; los prototipos de interfaz se hacen en HTML.

## Stack

Blood 0.0.28 con componentes PoraUI v0.4.0. `rclone` (`rclone rcd`) hace las transferencias. Detalle en `docs/plan.md`.

## Users

Desarrolladores en Linux que suben, bajan y organizan archivos en servidores remotos. El autor del proyecto es el primer usuario, en KDE con Wayland.

## Product Purpose

Cliente de archivos remoto tan fácil de usar como Transmit de macOS, o más. Existe porque FileZilla y Dolphin le resultan al usuario complejos, difíciles de entender y aburridos. Tiene éxito si alguien conecta, encuentra y transfiere archivos sin tener que descifrar la interfaz.

## Positioning

La facilidad de uso de Transmit en una app nativa para Linux.

## Operating Context

Escritorio Linux, con teclado y ratón. Trabajo entre una carpeta local y una remota, con servidores guardados.

## Capabilities and Constraints

- Primera versión, fases 1 a 5 de `docs/plan.md`: dos paneles local/remoto, servidores guardados, cola de transferencias y operaciones con archivos.
- Protocolos de la primera versión: SFTP, FTP y FTPS.
- Fuera de la primera versión: edición remota, sincronización de carpetas, S3 y otras nubes.
- No se puede arrastrar desde Dolphin a la app; entre paneles sí, pero hay que construirlo.
- PoraUI no lista un campo de contraseña: hay que enmascararlo.
- Un servidor desconocido o con clave cambiada pide confirmación.
- Borrar pide confirmación. Si el archivo ya existe: reemplazar, omitir o renombrar.
- Nombre: Artery. Decidido el 2026-12-31 (antes, Phoenix FTP).

## Brand Commitments

- El estilo visual lo fija PoraUI: https://github.com/Porabuild/PoraUI
- Referencia de facilidad de uso: Transmit de macOS. Se admite otra propuesta si es mejor.
- Interfaz en español en los prototipos; idiomas del producto sin decidir.

## Evidence on Hand

La primera versión funciona (ver `docs/estado.md`). Todavía no hay usuarios, testimonios ni métricas. No inventarlos.

## Product Principles

1. Se entiende a la primera: cada pantalla deja clara la siguiente acción.
2. Lo frecuente está a la vista; lo avanzado aparece cuando hace falta.
3. Siempre se sabe qué se transfiere, qué falló y cómo reintentarlo.
4. Nada destructivo ocurre sin aviso.
5. Fácil no significa aburrido.

## Accessibility & Inclusion

Uso completo con teclado. Límite conocido: Blood no ofrece lector de pantalla ni método de entrada en Wayland.
