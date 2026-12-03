# ============================================================
# Realizar-Backup
# Detecta las unidades USB y realiza una copia de seguridad
# de un directorio junto con su catalogo de archivos.
# Input:  directorio de origen y letra de la unidad USB
# Output: copia de seguridad y archivo catalogo.txt
# ============================================================
function Realizar-Backup {
    Write-Host ""
    Write-Host "===== Copia de seguridad ====="

    $origen = Read-Host "Ingrese la ruta del directorio de origen"

    if (-not (Test-Path -LiteralPath $origen -PathType Container)) {
        Write-Host "Error: el directorio de origen no existe."
        return
    }

    try {
        $origen = (Get-Item -LiteralPath $origen -ErrorAction Stop).FullName

        $discosUsb = Get-Disk -ErrorAction Stop |
            Where-Object { $_.BusType -eq "USB" }

        $unidades = @(
            foreach ($disco in $discosUsb) {
                Get-Partition -DiskNumber $disco.Number -ErrorAction Stop |
                    Where-Object { $_.DriveLetter -match '^[A-Z]$' } |
                    Select-Object -ExpandProperty DriveLetter
            }
        )

        if ($unidades.Count -eq 0) {
            Write-Host "No se encontraron memorias USB conectadas."
            return
        }

        Write-Host ""
        Write-Host "Unidades USB disponibles:"

        foreach ($unidad in $unidades) {
            Write-Host "${unidad}:\"
        }

        Write-Host ""
        $letra = (Read-Host "Ingrese la letra de la USB").Trim()

        if ($letra -notmatch '^[A-Z]:?\\?$') {
            Write-Host "Error: letra de unidad no valida."
            return
        }

        $letra = $letra.Substring(0, 1).ToUpper()

        if ($letra -notin $unidades) {
            Write-Host "Error: la unidad seleccionada no es una USB."
            return
        }

        $usb = "${letra}:\"

        if (-not (Test-Path -LiteralPath $usb -PathType Container)) {
            Write-Host "Error: no se puede acceder a la USB."
            return
        }

        $rutaOrigen = $origen.TrimEnd('\') + '\'

        if ($usb.StartsWith($rutaOrigen, [System.StringComparison]::OrdinalIgnoreCase)) {
            Write-Host "Error: el destino no puede estar dentro del origen."
            return
        }

        $fecha = Get-Date -Format "yyyyMMdd_HHmmss"
        $destino = Join-Path $usb "backup_$fecha"
        $archivos = Join-Path $destino "archivos"
        $catalogo = Join-Path $destino "catalogo.txt"

        New-Item -ItemType Directory -Path $destino -ErrorAction Stop | Out-Null
        New-Item -ItemType Directory -Path $archivos -ErrorAction Stop | Out-Null

        Write-Host ""
        Write-Host "Realizando copia de seguridad..."

        Get-ChildItem -LiteralPath $origen -Force -ErrorAction Stop |
            ForEach-Object {
                Copy-Item -LiteralPath $_.FullName -Destination $archivos -Recurse -Force -ErrorAction Stop
            }

        $contenido = Get-ChildItem -LiteralPath $archivos -File -Recurse -Force -ErrorAction Stop |
            ForEach-Object {
                "{0:yyyy-MM-dd HH:mm:ss}  {1}" -f $_.LastWriteTime, $_.FullName
            }

        Set-Content -LiteralPath $catalogo -Value $contenido -Encoding UTF8 -ErrorAction Stop

        Write-Host ""
        Write-Host "Copia de seguridad realizada correctamente."
        Write-Host "Ubicacion: $destino"
        Write-Host "Catalogo: $catalogo"
        Write-Host ""
    }
    catch {
        Write-Error "No se pudo completar la copia de seguridad: $($_.Exception.Message)"
    }
}
