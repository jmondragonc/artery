#import <Foundation/Foundation.h>
#import <Security/Security.h>
#include <string.h>
#include "nativo.h"

static NSString *const SERVICIO = @"artery";

static NSString *texto(const uint8_t *p, uint64_t n) {
    if (n == 0) return @"";
    return [[NSString alloc] initWithBytes:p length:(NSUInteger)n encoding:NSUTF8StringEncoding];
}

static NSMutableDictionary *busqueda(NSString *quien) {
    return [@{ (id)kSecClass: (id)kSecClassGenericPassword,
               (id)kSecAttrService: SERVICIO,
               (id)kSecAttrAccount: quien } mutableCopy];
}

int32_t artery_secreto_leer(const uint8_t *cual, uint64_t cual_n, uint8_t *sale, uint64_t caben, uint64_t *largo) {
    @autoreleasepool {
        *largo = 0;
        NSString *quien = texto(cual, cual_n);
        if (quien.length == 0) return ARTERY_FALLO;
        NSMutableDictionary *q = busqueda(quien);
        q[(id)kSecReturnData] = @YES;
        q[(id)kSecMatchLimit] = (id)kSecMatchLimitOne;
        CFTypeRef r = NULL;
        OSStatus s = SecItemCopyMatching((__bridge CFDictionaryRef)q, &r);
        if (s == errSecItemNotFound) return ARTERY_NO_ESTA;
        if (s == errSecUserCanceled) return ARTERY_CANCELADO;
        if (s != errSecSuccess || !r) return ARTERY_FALLO;
        NSData *d = CFBridgingRelease(r);
        if (d.length > caben) return ARTERY_FALLO;
        memcpy(sale, d.bytes, d.length);
        *largo = d.length;
        return ARTERY_BIEN;
    }
}

int32_t artery_secreto_guardar(const uint8_t *cual, uint64_t cual_n, const uint8_t *nombre, uint64_t nombre_n,
                               const uint8_t *clave, uint64_t clave_n) {
    @autoreleasepool {
        NSString *quien = texto(cual, cual_n), *visible = texto(nombre, nombre_n);
        if (quien.length == 0 || !visible || clave_n == 0) return ARTERY_FALLO;
        NSDictionary *nuevo = @{ (id)kSecValueData: [NSData dataWithBytes:clave length:(NSUInteger)clave_n],
                                 (id)kSecAttrLabel: [@"Artery: " stringByAppendingString:visible] };
        OSStatus s = SecItemUpdate((__bridge CFDictionaryRef)busqueda(quien), (__bridge CFDictionaryRef)nuevo);
        if (s == errSecItemNotFound) {
            NSMutableDictionary *q = busqueda(quien);
            [q addEntriesFromDictionary:nuevo];
            s = SecItemAdd((__bridge CFDictionaryRef)q, NULL);
        }
        if (s == errSecUserCanceled) return ARTERY_CANCELADO;
        return s == errSecSuccess ? ARTERY_BIEN : ARTERY_FALLO;
    }
}

int32_t artery_secreto_borrar(const uint8_t *cual, uint64_t cual_n) {
    @autoreleasepool {
        NSString *quien = texto(cual, cual_n);
        if (quien.length == 0) return ARTERY_FALLO;
        OSStatus s = SecItemDelete((__bridge CFDictionaryRef)busqueda(quien));
        if (s == errSecItemNotFound) return ARTERY_NO_ESTA;
        return s == errSecSuccess ? ARTERY_BIEN : ARTERY_FALLO;
    }
}

int32_t artery_papelera(const uint8_t *ruta, uint64_t ruta_n) {
    @autoreleasepool {
        NSString *r = texto(ruta, ruta_n);
        if (r.length == 0) return ARTERY_FALLO;
        NSURL *u = [NSURL fileURLWithPath:r];
        return [NSFileManager.defaultManager trashItemAtURL:u resultingItemURL:nil error:nil] ? ARTERY_BIEN : ARTERY_FALLO;
    }
}

int32_t artery_abrir_con(const uint8_t *ruta, uint64_t ruta_n, int32_t preguntar) {
    (void)ruta; (void)ruta_n; (void)preguntar;
    return ARTERY_SIN_SOPORTE;
}

uint64_t artery_idioma(uint8_t *sale, uint64_t caben) {
    @autoreleasepool {
        const char *s = NSLocale.preferredLanguages.firstObject.UTF8String;
        size_t n = s ? strlen(s) : 0;
        if (n == 0 || n > caben) return 0;
        memcpy(sale, s, n);
        return n;
    }
}

void artery_mensaje(const uint8_t *que, uint64_t que_n) {
    @autoreleasepool {
        NSString *t = texto(que, que_n);
        if (t) CFUserNotificationDisplayAlert(0, kCFUserNotificationStopAlertLevel, NULL, NULL, NULL, CFSTR("Artery"), (__bridge CFStringRef)t, NULL, NULL, NULL, NULL);
    }
}

void artery_fuentes_chinas(void) {}
