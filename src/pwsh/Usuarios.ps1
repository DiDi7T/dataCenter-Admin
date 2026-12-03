# ============================================================
# Mostrar-Usuarios
# Muestra los usuarios locales del sistema y la fecha
# de su ultimo inicio de sesion mediante Get-LocalUser.
# Input:  ninguno
# Output: tabla con los usuarios y su ultimo login
# ============================================================
function Mostrar-Usuarios {
    try {
        $usuarios = @(Get-LocalUser -ErrorAction Stop | Sort-Object -Property Name)
    }
    catch {
        Write-Error "No se pudieron obtener los usuarios locales: $($_.Exception.Message)"
        return
    }

    Write-Host ""
    Write-Host "===== Usuarios del sistema ====="

    if ($usuarios.Count -eq 0) {
        Write-Host "No se encontraron usuarios locales."
        return
    }

    $resultado = foreach ($usuario in $usuarios) {
        $ultimoLogin = if ($null -eq $usuario.LastLogon) {
            "Nunca"
        }
        else {
            $usuario.LastLogon.ToString("yyyy-MM-dd HH:mm:ss")
        }

        [PSCustomObject]@{
            Usuario         = $usuario.Name
            "Último login"  = $ultimoLogin
        }
    }

    $resultado | Format-Table -AutoSize
}
