
#!/usr/bin/env bash

# ============================================================
# main.sh
# Punto de entrada de dataCenter-Admin.
# Carga los módulos y despliega el menú principal.
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/usuarios.sh"
source "$SCRIPT_DIR/filesystems.sh"
source "$SCRIPT_DIR/archivos_grandes.sh"
source "$SCRIPT_DIR/memoria.sh"
source "$SCRIPT_DIR/backup.sh"

while true; do
    echo ""
    echo "============================="
    echo "   dataCenter-Admin"
    echo "============================="
    echo "1) Usuarios y último login"
    echo "2) Filesystems y espacio libre"
    echo "3) Archivos grandes"
    echo "4) Memoria y Swap"
    echo "5) Copia de seguridad"
    echo "-----------------------------"
    echo "0) Salir"
    echo "============================="
    read -rp "Opción: " opcion

    case $opcion in
        1) mostrar_usuarios ;;
        2) mostrar_filesystems ;;
        3) mostrar_archivos_grandes ;;
        4) mostrar_memoria ;;
        5) realizar_backup ;;
        0) echo "Saliendo..."; exit 0 ;;
        *) echo "Opción inválida." ;;
    esac
done
