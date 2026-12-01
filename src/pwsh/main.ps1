# ============================================================
# Punto de entrada de dataCenter-Admin para PowerShell.
# Carga los módulos y despliega el menú principal.
# ============================================================

. "$PSScriptRoot\Usuarios.ps1"
. "$PSScriptRoot\Filesystems.ps1"
. "$PSScriptRoot\ArchivosMasGrandes.ps1"

do {
    Write-Host ""
    Write-Host "============================="
    Write-Host "   dataCenter-Admin"
    Write-Host "============================="
    Write-Host "1) Usuarios y último login"
    Write-Host "2) Filesystems y espacio libre"
    Write-Host "3) Archivos grandes"
    Write-Host "-----------------------------"
    Write-Host "0) Salir"
    Write-Host "============================="

    $opcion = Read-Host "Opción"

    switch ($opcion) {
        "1" { Mostrar-Usuarios }
        "2" { Mostrar-Filesystems }
        "3" { Mostrar-ArchivosMasGrandes }
        "0" { Write-Host "Saliendo..." }
        default { Write-Host "Opción inválida." }
    }
} while ($opcion -ne "0")
