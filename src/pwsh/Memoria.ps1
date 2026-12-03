# ============================================================
# Mostrar-Memoria
# Consulta la memoria RAM y los archivos de paginacion
# del sistema mediante Get-CimInstance.
# Input:  ninguno
# Output: memoria libre y swap en uso en bytes y porcentaje
# ============================================================
function Mostrar-Memoria {
    try {
        $sistema = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        $swap = Get-CimInstance -ClassName Win32_PageFileUsage -ErrorAction Stop
    }
    catch {
        Write-Error "No se pudo obtener la información de memoria: $($_.Exception.Message)"
        return
    }

    $ramTotal = $sistema.TotalVisibleMemorySize * 1KB
    $ramLibre = $sistema.FreePhysicalMemory * 1KB
    $porcentajeLibre = ($ramLibre / $ramTotal) * 100

    $swapTotal = 0
    $swapUsado = 0

    foreach ($archivo in $swap) {
        $swapTotal += $archivo.AllocatedBaseSize * 1MB
        $swapUsado += $archivo.CurrentUsage * 1MB
    }

    Write-Host ""
    Write-Host "===== Memoria y Swap ====="

    Write-Host ""
    Write-Host "Memoria RAM"
    Write-Host "Total: $ramTotal bytes"
    Write-Host "Libre: $ramLibre bytes"
    Write-Host ("Porcentaje libre: {0:F2}%" -f $porcentajeLibre)

    Write-Host ""
    Write-Host "Memoria Swap"
    Write-Host "Total: $swapTotal bytes"
    Write-Host "En uso: $swapUsado bytes"

    if ($swapTotal -gt 0) {
        $porcentajeSwap = ($swapUsado / $swapTotal) * 100
        Write-Host ("Porcentaje en uso: {0:F2}%" -f $porcentajeSwap)
    }
    else {
        Write-Host "Porcentaje en uso: 0.00%"
        Write-Host "El sistema no tiene swap configurado."
    }

    Write-Host ""
}
