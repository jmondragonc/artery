// Lo que Blood no ofrece: llavero, papelera y «Abrir con…» de macOS y Windows.
// Los textos llegan en UTF-8, con su largo y sin cero final.
#pragma once
#include <stdint.h>

enum {
    ARTERY_BIEN = 0,
    ARTERY_NO_ESTA = 1,
    ARTERY_FALLO = 2,
    ARTERY_SIN_SOPORTE = 3,
    ARTERY_CANCELADO = 4,
};

int32_t artery_secreto_leer(const uint8_t *id, uint64_t id_n, uint8_t *sale, uint64_t caben, uint64_t *largo);
int32_t artery_secreto_guardar(const uint8_t *id, uint64_t id_n, const uint8_t *nombre, uint64_t nombre_n,
                               const uint8_t *clave, uint64_t clave_n);
int32_t artery_secreto_borrar(const uint8_t *id, uint64_t id_n);
int32_t artery_papelera(const uint8_t *ruta, uint64_t ruta_n);
// Abre con el programa habitual, o deja que el sistema pregunte cuál. Solo Windows.
int32_t artery_abrir_con(const uint8_t *ruta, uint64_t ruta_n, int32_t preguntar);
// Idioma del sistema, como `es-MX`. Devuelve el largo, o 0 si no se sabe.
uint64_t artery_idioma(uint8_t *sale, uint64_t caben);
// Muestra un mensaje del sistema y espera a que se cierre.
void artery_mensaje(const uint8_t *texto, uint64_t texto_n);
// Elige fuentes con caracteres chinos. Hay que llamarla antes de abrir la ventana. Solo hace falta en Linux.
void artery_fuentes_chinas(void);
