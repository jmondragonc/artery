#define WIN32_LEAN_AND_MEAN
#ifndef UNICODE
#define UNICODE
#endif
#include <windows.h>
#include <shellapi.h>
#include <shlobj.h>
#include <wincred.h>
#include <stdlib.h>
#include <string.h>
#include <wchar.h>
#include "nativo.h"

// Copia a UTF-16 con `antes` delante y dos ceros al final, como pide SHFileOperation. Se libera con free.
static wchar_t *ancho(const wchar_t *antes, const uint8_t *p, uint64_t n) {
    if (n == 0 || n > 32000) return NULL;
    int k = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, (const char *)p, (int)n, NULL, 0);
    if (k <= 0) return NULL;
    size_t a = wcslen(antes);
    wchar_t *w = calloc(a + (size_t)k + 2, sizeof *w);
    if (!w) return NULL;
    memcpy(w, antes, a * sizeof *w);
    MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, (const char *)p, (int)n, w + a, k);
    // Un cero en medio cortaría la ruta y se actuaría sobre otra.
    if (wcslen(w) != a + (size_t)k) { free(w); return NULL; }
    return w;
}

static wchar_t *ruta_windows(const uint8_t *p, uint64_t n) {
    wchar_t *w = ancho(L"", p, n);
    if (w) for (wchar_t *c = w; *c; c++) if (*c == L'/') *c = L'\\';
    return w;
}

int32_t artery_secreto_leer(const uint8_t *id, uint64_t id_n, uint8_t *sale, uint64_t caben, uint64_t *largo) {
    *largo = 0;
    wchar_t *quien = ancho(L"artery:", id, id_n);
    if (!quien) return ARTERY_FALLO;
    PCREDENTIALW c = NULL;
    BOOL bien = CredReadW(quien, CRED_TYPE_GENERIC, 0, &c);
    DWORD error = bien ? 0 : GetLastError();
    free(quien);
    if (!bien) return error == ERROR_NOT_FOUND ? ARTERY_NO_ESTA : ARTERY_FALLO;
    int32_t r = ARTERY_FALLO;
    if (c->CredentialBlobSize <= caben) {
        memcpy(sale, c->CredentialBlob, c->CredentialBlobSize);
        *largo = c->CredentialBlobSize;
        r = ARTERY_BIEN;
    }
    SecureZeroMemory(c->CredentialBlob, c->CredentialBlobSize);
    CredFree(c);
    return r;
}

int32_t artery_secreto_guardar(const uint8_t *id, uint64_t id_n, const uint8_t *nombre, uint64_t nombre_n,
                               const uint8_t *clave, uint64_t clave_n) {
    if (clave_n == 0 || clave_n > CRED_MAX_CREDENTIAL_BLOB_SIZE) return ARTERY_FALLO;
    wchar_t *quien = ancho(L"artery:", id, id_n);
    if (!quien) return ARTERY_FALLO;
    wchar_t *visible = ancho(L"Artery: ", nombre, nombre_n);
    CREDENTIALW c = { 0 };
    c.Type = CRED_TYPE_GENERIC;
    c.TargetName = quien;
    // Un nombre demasiado largo se omite: solo es informativo.
    c.Comment = visible && wcslen(visible) < CRED_MAX_STRING_LENGTH ? visible : NULL;
    c.UserName = L"artery";
    c.CredentialBlob = (LPBYTE)clave;
    c.CredentialBlobSize = (DWORD)clave_n;
    c.Persist = CRED_PERSIST_LOCAL_MACHINE;
    BOOL bien = CredWriteW(&c, 0);
    free(quien);
    free(visible);
    return bien ? ARTERY_BIEN : ARTERY_FALLO;
}

int32_t artery_secreto_borrar(const uint8_t *id, uint64_t id_n) {
    wchar_t *quien = ancho(L"artery:", id, id_n);
    if (!quien) return ARTERY_FALLO;
    BOOL bien = CredDeleteW(quien, CRED_TYPE_GENERIC, 0);
    DWORD error = bien ? 0 : GetLastError();
    free(quien);
    if (bien) return ARTERY_BIEN;
    return error == ERROR_NOT_FOUND ? ARTERY_NO_ESTA : ARTERY_FALLO;
}

int32_t artery_papelera(const uint8_t *ruta, uint64_t ruta_n) {
    wchar_t *w = ruta_windows(ruta, ruta_n);
    if (!w) return ARTERY_FALLO;
    SHFILEOPSTRUCTW op = { 0 };
    op.wFunc = FO_DELETE;
    op.pFrom = w;
    // Si algo no cabe en la papelera, Windows pregunta antes de borrarlo del todo.
    op.fFlags = FOF_ALLOWUNDO | FOF_NOCONFIRMATION | FOF_WANTNUKEWARNING | FOF_SILENT | FOF_NOERRORUI;
    int r = SHFileOperationW(&op);
    free(w);
    if (op.fAnyOperationsAborted) return ARTERY_CANCELADO;
    return r == 0 ? ARTERY_BIEN : ARTERY_FALLO;
}

int32_t artery_abrir_con(const uint8_t *ruta, uint64_t ruta_n, int32_t preguntar) {
    wchar_t *w = ruta_windows(ruta, ruta_n);
    if (!w) return ARTERY_FALLO;
    HRESULT com = CoInitializeEx(NULL, COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    if (!preguntar) {
        SHELLEXECUTEINFOW x = { .cbSize = sizeof x };
        x.fMask = SEE_MASK_FLAG_NO_UI | SEE_MASK_NOASYNC;
        x.lpFile = w;
        x.nShow = SW_SHOWNORMAL;
        if (ShellExecuteExW(&x)) {
            free(w);
            if (SUCCEEDED(com)) CoUninitialize();
            return ARTERY_BIEN;
        }
        // Sin programa habitual, se pregunta.
    }
    OPENASINFO o = { 0 };
    o.pcszFile = w;
    o.oaifInFlags = OAIF_EXEC;
    HRESULT r = SHOpenWithDialog(NULL, &o);
    free(w);
    if (SUCCEEDED(com)) CoUninitialize();
    if (r == HRESULT_FROM_WIN32(ERROR_CANCELLED)) return ARTERY_CANCELADO;
    return SUCCEEDED(r) ? ARTERY_BIEN : ARTERY_FALLO;
}

uint64_t artery_idioma(uint8_t *sale, uint64_t caben) {
    ULONG cuantos = 0, n = 0;
    if (!GetUserPreferredUILanguages(MUI_LANGUAGE_NAME, &cuantos, NULL, &n) || n == 0) return 0;
    wchar_t *w = calloc(n, sizeof *w);
    if (!w) return 0;
    uint64_t r = 0;
    if (GetUserPreferredUILanguages(MUI_LANGUAGE_NAME, &cuantos, w, &n) && w[0]) {
        char b[86];
        int k = WideCharToMultiByte(CP_UTF8, 0, w, -1, b, sizeof b, NULL, NULL);
        if (k > 1 && (uint64_t)(k - 1) <= caben) {
            r = (uint64_t)(k - 1);
            memcpy(sale, b, r);
        }
    }
    free(w);
    return r;
}

void artery_mensaje(const uint8_t *texto, uint64_t texto_n) {
    wchar_t *w = ancho(L"", texto, texto_n);
    if (w) MessageBoxW(NULL, w, L"Artery", MB_OK | MB_ICONERROR | MB_SETFOREGROUND);
    free(w);
}

void artery_fuentes_chinas(void) {}
