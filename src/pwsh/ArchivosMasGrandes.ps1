# ============================================================
# Mostrar-ArchivosMasGrandes
# Busca y ordena los archivos de un filesystem o directorio
# para mostrar los diez archivos de mayor tamano.
# Input:  ruta de un directorio o letra de unidad
# Output: nombre, tamano en bytes y ruta completa
# ============================================================
function Mostrar-ArchivosMasGrandes {
    $entrada = Read-Host "Ingrese el filesystem o directorio"

    if ([string]::IsNullOrWhiteSpace($entrada)) {
        Write-Error "Debe ingresar una ruta o letra de filesystem."
        return
    }

    $ruta = $entrada.Trim()

    if ($ruta -match "^[A-Za-z]:?$") {
        $ruta = "{0}:\" -f $ruta.TrimEnd(":")
    }

    try {
        $ubicacion = Resolve-Path -LiteralPath $ruta -ErrorAction Stop
    }
    catch {
        Write-Error "No se pudo encontrar la ruta '$ruta': $($_.Exception.Message)"
        return
    }

    if ($ubicacion.Provider.Name -ne "FileSystem" -or
        -not (Test-Path -LiteralPath $ubicacion.ProviderPath -PathType Container)) {
        Write-Error "'$ruta' no es un directorio o filesystem válido."
        return
    }

    Write-Host ""
    Write-Host "===== 10 archivos más grandes en $($ubicacion.ProviderPath) ====="

    $archivos = @(
        Get-ChildItem -LiteralPath $ubicacion.ProviderPath -File -Recurse -Force -ErrorAction Continue |
            Sort-Object -Property Length -Descending |
            Select-Object -First 10
    )

    if ($archivos.Count -eq 0) {
        Write-Host "No se encontraron archivos en la ruta especificada."
        return
    }

    $resultado = foreach ($archivo in $archivos) {
        [PSCustomObject]@{
            Nombre            = $archivo.Name
            "Tamaño (bytes)"  = $archivo.Length
            "Ruta completa"   = $archivo.FullName
        }
    }

    $resultado | Format-Table -AutoSize -Wrap
}
