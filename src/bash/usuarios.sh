#!/usr/bin/env bash

# ============================================================
# mostrar_usuarios()
# Muestra los usuarios del sistema que pueden hacer login
# interactivo, junto con la fecha y hora de su último ingreso.
# Filtra por UID < 1000 (usuarios de sistema) y por shells
# que no permiten login interactivo (nologin, false, sync).
# Input:  ninguno
# Output: tabla a stdout con columnas usuario | último login
# ============================================================
mostrar_usuarios() {
    local shells_invalidas="/usr/sbin/nologin /bin/false /sbin/nologin /bin/sync"

    echo ""
    echo "===== Usuarios del sistema ====="
    printf "%-20s %s\n" "USUARIO" "ÚLTIMO LOGIN"
    printf "%-20s %s\n" "-------" "------------"

    while IFS=: read -r usuario _ uid _ _ _ shell; do
        # Saltar UIDs de sistema (< 1000) excepto root (0)
        [[ "$uid" -lt 1000 && "$uid" -ne 0 ]] && continue

        # Saltar shells que no permiten login interactivo
        local es_invalida=false
        for shell_inv in $shells_invalidas; do
            if [[ "$shell" == "$shell_inv" ]]; then
                es_invalida=true
                break
            fi
        done
        $es_invalida && continue

        local ultimo_login
        ultimo_login=$(LANG=C lastlog -u "$usuario" 2>/dev/null \
            | tail -1 \
            | awk '{
                if ($0 ~ /Never/) print "Nunca"
                else print $4, $5, $6, $7, $8
            }')

        printf "%-20s %s\n" "$usuario" "$ultimo_login"
    done < /etc/passwd

    echo ""
}