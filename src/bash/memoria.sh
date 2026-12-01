
mostrar_memoria() {
    echo ""
    echo "===== Memoria y Swap ====="

    LC_ALL=C free -b | awk '
        /^Mem:/ {
            printf "\nMemoria RAM\n"
            printf "Total: %s bytes\n", $2
            printf "Libre: %s bytes\n", $4
            printf "Porcentaje libre: %.2f%%\n", ($4 / $2) * 100
        }

        /^Swap:/ {
            printf "\nMemoria Swap\n"
            printf "Total: %s bytes\n", $2
            printf "En uso: %s bytes\n", $3

            if ($2 > 0) {
                printf "Porcentaje en uso: %.2f%%\n", ($3 / $2) * 100
            } else {
                printf "Porcentaje en uso: 0.00%%\n"
                printf "El sistema no tiene swap configurado.\n"
            }
        }
    '

    echo ""
}
