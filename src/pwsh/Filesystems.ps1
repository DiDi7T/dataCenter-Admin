# ============================================================
# Mostrar-Filesystems
# Obtiene los volumenes del sistema mediante Get-Volume,
# incluyendo su capacidad total y espacio disponible.
# Input:  ninguno
# Output: tabla de volumenes con sus tamanos en bytes
# ============================================================
function Mostrar-Filesystems {
    try {
        $volumenes = @(Get-Volume -ErrorAction Stop)
    }
    catch {
        Write-Error "No se pudieron obtener los volúmenes del sistema: $($_.Exception.Message)"
        return
    }

    Write-Host ""
    Write-Host "===== Filesystems conectados ====="

    if ($volumenes.Count -eq 0) {
        Write-Host "No se encontraron volúmenes."
        return
    }

    $resultado = foreach ($volumen in $volumenes) {
        $nombre = if ($null -ne $volumen.DriveLetter) {
            "$($volumen.DriveLetter):"
        }
        elseif (-not [string]::IsNullOrWhiteSpace($volumen.FileSystemLabel)) {
            $volumen.FileSystemLabel
        }
        else {
            "Sin letra ni etiqueta"
        }

        $tamano = if ($null -ne $volumen.Size) { $volumen.Size } else { "N/D" }
        $libre = if ($null -ne $volumen.SizeRemaining) { $volumen.SizeRemaining } else { "N/D" }

        [PSCustomObject]@{
            Volumen          = $nombre
            Etiqueta         = $volumen.FileSystemLabel
            Filesystem       = $volumen.FileSystem
            "Tamaño (bytes)" = $tamano
            "Libre (bytes)"  = $libre
        }
    }

    $resultado | Format-Table -AutoSize
}
