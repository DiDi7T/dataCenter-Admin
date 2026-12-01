#!/usr/bin/env bash

# ============================================================
# mostrar_filesystems()
# Muestra los filesystems reales montados en el sistema,
# con su tamaño total y espacio libre expresados en bytes.
# Excluye filesystems virtuales (tmpfs, devtmpfs, squashfs).
# Input:  ninguno
# Output: tabla a stdout con columnas dispositivo | tamaño | libre
# ============================================================
mostrar_filesystems() {
    echo ""
    echo "===== Filesystems conectados ====="
    printf "%-25s %20s %20s\n" "DISPOSITIVO" "TAMAÑO (bytes)" "LIBRE (bytes)"
    printf "%-25s %20s %20s\n" "-----------" "--------------" "-------------"

    df --block-size=1 \
        -x tmpfs \
        -x devtmpfs \
        -x squashfs \
        -x overlay \
        -x efivarfs \
        --output=source,size,avail \
    | tail -n +2 \
    | while read -r dispositivo tamanio libre; do
        printf "%-25s %20s %20s\n" "$dispositivo" "$tamanio" "$libre"
    done

    echo ""
}