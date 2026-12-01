#!/usr/bin/env bash

# ============================================================
# mostrar_archivos_grandes()
# Muestra los 10 archivos más grandes de un filesystem o disco
# especificado por el usuario, con su ruta completa y tamaño.
# Acepta punto de montaje (/home) o dispositivo (/dev/nvme1n1p3).
# Input:  ruta o dispositivo ingresado por el usuario (stdin)
# Output: lista a stdout con tamaño y ruta completa
# ============================================================
mostrar_archivos_grandes() {
    read -rp "Ingrese el filesystem o disco: " entrada

    local ruta
    # Si es un dispositivo, convertir a punto de montaje
    if [[ "$entrada" == /dev/* ]]; then
        ruta=$(df --output=target "$entrada" 2>/dev/null | tail -1 | tr -d ' ')
        if [[ -z "$ruta" || "$ruta" == "Mounted" ]]; then
            echo "Error: no se encontró punto de montaje para $entrada"
            return 1
        fi
    else
        ruta="$entrada"
    fi

    # Verificar que la ruta existe
    if [[ ! -d "$ruta" ]]; then
        echo "Error: $ruta no es un directorio válido."
        return 1
    fi

    echo ""
    echo "===== 10 archivos más grandes en $ruta ====="
    printf "%15s  %s\n" "TAMAÑO (bytes)" "RUTA"
    printf "%15s  %s\n" "--------------" "----"

    find "$ruta" -xdev -type f -printf '%s %p\n' 2>/dev/null \
        | sort -rn \
        | head -10 \
        | while read -r tamanio ruta_archivo; do
            printf "%15s  %s\n" "$tamanio" "$ruta_archivo"
        done

    echo ""
}