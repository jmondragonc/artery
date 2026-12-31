// En Linux todo esto lo hacen programas del escritorio (`secret-tool`, `gio`). Aquí nada llega a llamarse.
#define _POSIX_C_SOURCE 200809L
#include "nativo.h"
#include <stdlib.h>

int32_t artery_secreto_leer(const uint8_t *id, uint64_t id_n, uint8_t *sale, uint64_t caben, uint64_t *largo) {
    (void)id; (void)id_n; (void)sale; (void)caben;
    *largo = 0;
    return ARTERY_SIN_SOPORTE;
}

int32_t artery_secreto_guardar(const uint8_t *id, uint64_t id_n, const uint8_t *nombre, uint64_t nombre_n,
                               const uint8_t *clave, uint64_t clave_n) {
    (void)id; (void)id_n; (void)nombre; (void)nombre_n; (void)clave; (void)clave_n;
    return ARTERY_SIN_SOPORTE;
}

int32_t artery_secreto_borrar(const uint8_t *id, uint64_t id_n) {
    (void)id; (void)id_n;
    return ARTERY_SIN_SOPORTE;
}

int32_t artery_papelera(const uint8_t *ruta, uint64_t ruta_n) {
    (void)ruta; (void)ruta_n;
    return ARTERY_SIN_SOPORTE;
}

int32_t artery_abrir_con(const uint8_t *ruta, uint64_t ruta_n, int32_t preguntar) {
    (void)ruta; (void)ruta_n; (void)preguntar;
    return ARTERY_SIN_SOPORTE;
}

uint64_t artery_idioma(uint8_t *sale, uint64_t caben) {
    (void)sale; (void)caben;
    return 0;
}

void artery_mensaje(const uint8_t *texto, uint64_t texto_n) { (void)texto; (void)texto_n; }

// El motor de texto no busca otra fuente cuando a la suya le faltan caracteres. fontconfig elige una con chino si se le pide aquí.
void artery_fuentes_chinas(void) { setenv("FC_LANG", "zh-cn", 1); }
