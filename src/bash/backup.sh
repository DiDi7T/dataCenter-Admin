#!/usr/bin/env bash

# ============================================================
# realizar_backup()
# Copia un directorio a una memoria USB y genera un catalogo
# con las rutas y fechas de modificacion de los archivos.
# Input:  directorio de origen y punto de montaje de la USB
# Output: copia de seguridad y archivo catalogo.txt
# ============================================================
realizar_backup() {
    local origen usb dispositivo destino

    echo ""
    echo "===== Copia de seguridad ====="

    read -r -p "Ingrese la ruta del directorio de origen: " origen

    if [[ ! -d "$origen" ]]; then
        echo "Error: el directorio de origen no existe."
        return 1
    fi

    origen=$(realpath -- "$origen") || return 1

    echo ""
    echo "Dispositivos conectados:"
    lsblk -o NAME,TRAN,SIZE,MOUNTPOINTS

    echo ""
    read -r -p "Ingrese el punto de montaje de la USB: " usb

    if [[ ! -d "$usb" ]]; then
        echo "Error: la ruta de destino no existe."
        return 1
    fi

    usb=$(realpath -- "$usb") || return 1
    dispositivo=$(findmnt -n -o SOURCE --mountpoint "$usb")

    if [[ -z "$dispositivo" ]]; then
        echo "Error: la ruta no corresponde a un dispositivo montado."
        return 1
    fi

    if ! lsblk -s -r -n -o TRAN "$dispositivo" | grep -qx usb; then
        echo "Error: el dispositivo seleccionado no es una USB."
        return 1
    fi

    if [[ "$origen" == "/" || "$usb" == "$origen" || "$usb" == "$origen/"* ]]; then
        echo "Error: el destino no puede estar dentro del origen."
        return 1
    fi

    destino="$usb/backup_$(date +%Y%m%d_%H%M%S)"

    if ! mkdir -- "$destino"; then
        echo "Error: no se pudo crear el directorio del backup."
        return 1
    fi

    echo ""
    echo "Realizando copia de seguridad..."

    if ! cp -r --preserve=timestamps -- "$origen" "$destino/archivos"; then
        echo "Error: la copia de seguridad no se pudo completar."
        return 1
    fi

    if ! find "$destino/archivos" -type f \
        -printf '%TY-%Tm-%Td %TH:%TM:%.2TS  %p\n' > "$destino/catalogo.txt"; then
        echo "Error: no se pudo generar el catalogo."
        return 1
    fi

    echo ""
    echo "Copia de seguridad realizada correctamente."
    echo "Ubicacion: $destino"
    echo "Catalogo: $destino/catalogo.txt"
    echo ""
}
