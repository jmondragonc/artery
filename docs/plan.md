# Plan: cliente de archivos remoto para Linux en Blood, con PoraUI

**Objetivo:** una app nativa al estilo de Transmit: dos paneles, servidores guardados, cola de transferencias y edición remota. Va en un repo propio.

## Decisión principal
- **Blood hace la interfaz y la lógica; `rclone` hace las transferencias.** La app lanza `rclone rcd` y le habla por HTTP local.
- Motivo: no encontré SSH ni FTP en Blood 0.0.28, y sus autores desaconsejan su criptografía para producción.
- Ventaja: SFTP, FTP y FTPS desde el inicio, y S3, B2 o Drive después sin escribir protocolos.
- El acceso al motor va detrás de un `service` de Blood, para probar con un servidor falso y poder cambiarlo.

## Fases
1. **Prueba técnica (decide si seguimos).** Instalar herramientas, abrir la galería de PoraUI en tu KDE con Wayland y listar una carpeta SFTP real en una `Table`.
2. **Navegación.** Dos paneles local/remoto, ruta con `Breadcrumbs`, orden, búsqueda, archivos ocultos, teclado y pestañas.
3. **Servidores.** Alta y edición con `Modal` y `Form`, favoritos en la barra lateral, clave SSH, agente o contraseña.
4. **Transferencias.** Cola con progreso, velocidad, cancelar y reintentar; al existir el archivo: reemplazar, omitir o renombrar.
5. **Operaciones.** Crear carpeta, renombrar, borrar con confirmación, menú contextual y arrastrar entre paneles.
6. **Edición remota.** Abrir en tu editor y subir al guardar, con aviso si el archivo cambió en el servidor.
7. **Sincronizar carpetas**, siempre con vista previa, y paquete `.deb`.

## Seguridad
- `rclone` escucha solo en `127.0.0.1`, con puerto y credenciales aleatorios por sesión, nunca en los argumentos.
- Verificación de `known_hosts` activada de forma explícita; un servidor desconocido o con clave cambiada pide confirmación.
- Contraseñas en KWallet, nunca en texto plano. `ui.desktop` no ofrece credenciales en Linux: hay que integrarlo aparte y probarlo en la fase 1.

## Límites conocidos en Linux
- No se puede arrastrar desde Dolphin a la app: Blood aún no entrega ese evento. Entre paneles hay que construirlo.
- Sin lector de pantalla ni método de entrada en Wayland; probar tildes y ñ en la fase 1.
- PoraUI no lista un campo de contraseña: habrá que enmascararlo.
- Blood es pre-alpha y rompe compatibilidad: se fijan Blood 0.0.28 y PoraUI v0.4.0.

## Qué se instala (necesita tu `sudo`)
- `clang-19`, `lld-19`, cabeceras de Wayland, XCB y fuentes, `wgpu-native 29.0.1.1`, Blood 0.0.28 y un `rclone` actual (tienes 1.60.1; la última es 1.76.1).

## Pruebas
- Unitarias con motor falso, y de integración contra servidores SFTP y FTPS en Docker: cortes de red, nombres con tildes y archivos grandes.

## Por decidir
- Nombre de la app.
- ¿Primera versión hasta la fase 5? Es lo que recomiendo; edición remota y sincronización irían después.
- ¿Necesitas S3 u otras nubes en la primera versión? Propongo que no.
