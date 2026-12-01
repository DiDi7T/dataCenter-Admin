# Documento de Diseño

## 1. Descripción general

dataCenter-Admin es un conjunto de dos herramientas de administración de data centers, este proyecto pretende desarrollar el enunciado del proyecto final de la materia sistemas operativos. Cada herramienta expone un menú interactivo con cinco funcionalidades orientadas a la gestión cotidiana de un data center.

Las dos herramientas son funcionalmente equivalentes pero independientes entre sí:

- **admin.sh** — implementación en Bash, orientada a servidores Linux.
- **admin.ps1** — implementación en PowerShell, orientada a servidores Windows.

## 2. Arquitectura y estructura de archivos

Para este proyecto al igual que en el de bash, las funcionalidades fueran modulares, pensando en los principios que hemos aprendido en la carrera soble la modularidad y el pensar siempre en que los sistemas pueden escalar, realmente consultando a la IA decia que para este proyecto no era necesario, sin embargo pensamos que de esta manera seria mas ordenado y nos permitiria trabajar mejor en equipo sin conflictos en el desarrollo. Entonces la estructura planteada es la siguiente:

```
dataCenter-Admin/
├── docs/
│   ├── Proyecto final.pdf
│   └── diseño.md
├── src/
│   ├── bash/
│   │   ├── main.sh
│   │   ├── usuarios.sh
│   │   ├── filesystems.sh
│   │   ├── archivos_grandes.sh
│   │   ├── memoria.sh
│   │   └── backup.sh
│   └── pwsh/
│       ├── main.ps1
│       ├── Usuarios.ps1
│       ├── Filesystems.ps1
│       ├── ArchivosMasGrandes.ps1
│       ├── Memoria.ps1
│       └── Backup.ps1
└── README.md
```

Cada opción del menú vive en su propio archivo en lugar de concentrar todo en un único script.
Como se explico anteriormente esto es asi para procurar:

- **Distribución del trabajo en equipo**: cada integrante trabaja en su módulo sin generar conflictos de merge en git.
- **Separación de responsabilidades**: una función de backup no tiene por qué estar en el mismo contexto que una función de memoria.
- **Mantenibilidad**: si hay que corregir la opción 3, el archivo relevante es evidente.

En Bash, `main.sh` carga los módulos con `source` usando una ruta calculada dinámicamente para que el script funcione independientemente del directorio desde el que se ejecute:

```bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/usuarios.sh"
source "$SCRIPT_DIR/filesystems.sh"
# ...
```

y en powershell seria `main.ps1` usa dot-sourcing con `$PSScriptRoot`:

```powershell
. "$PSScriptRoot\Usuarios.ps1"
. "$PSScriptRoot\Filesystems.ps1"
# ...
```

Ambos mecanismos son estándar en sus respectivas plataformas y no dependen del directorio de trabajo actual.

### Ejecución en Windows

Desde la raíz del repositorio, se inicia el menú de PowerShell con:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\src\pwsh\main.ps1
```

La opción 1 consulta las cuentas locales con `Get-LocalUser`, la opción 2 enumera volúmenes con `Get-Volume` y la opción 3 acepta una letra de unidad (por ejemplo, `C:`), un punto de montaje o una ruta de directorio. La búsqueda de archivos incluye subdirectorios y muestra tamaño en bytes y ruta completa. La disponibilidad de `Get-LocalUser` y `Get-Volume` depende de los módulos de Windows que proporcionan esos cmdlets.

## 3. Funcionalidades

### Opción 1 — Usuarios y último login

Muestra los usuarios registrados en el sistema junto con la fecha y hora de su último ingreso.

| Plataforma | Comando principal | Justificación |
| --- | --- | --- |
| Bash | `last` + `awk` | `last` lee `/var/log/wtmp` y entrega el historial de logins; `awk` filtra y formatea la salida |
| PowerShell | `Get-LocalUser` + propiedad `LastLogon` | Propiedad nativa del objeto usuario en Windows |

### Opción 2 — Filesystems y espacio libre
Lista los discos o filesystems conectados, con tamaño total y espacio libre expresados en bytes.

| Plataforma | Comando principal | Justificación |
| --- | --- | --- |
| Bash | `df --block-size=1` | El flag `--block-size=1` fuerza la salida en bytes en lugar de kilobytes (default) |
| PowerShell | `Get-Volume` | Entrega `Size` y `SizeRemaining` directamente en bytes |

### Opción 3 — Los 10 archivos más grandes

Recibe como entrada un filesystem o directorio especificado por el usuario y muestra los diez archivos de mayor tamaño con su ruta completa.

| Plataforma | Comando principal | Justificación |
| --- | --- | --- |
| Bash | `find` + `sort -rn` + `head -10` | `find <dir> -type f -printf '%s %p\n'` lista tamaño y ruta; `sort -rn` ordena de mayor a menor; `head -10` recorta |
| PowerShell | `Get-ChildItem -Recurse` + `Sort-Object Length -Descending` | Pipeline nativo; `Select-Object -First 10` recorta |

### Opción 4 — Memoria libre y swap en uso

Muestra la memoria RAM libre y el espacio de swap en uso, expresados en bytes y en porcentaje.

| Plataforma | Comando principal | Justificación |
| --- | --- | --- |
| Bash | `free -b` | El flag `-b` entrega valores en bytes; el porcentaje se calcula con `awk` sobre los valores extraídos |
| PowerShell | `Get-WmiObject Win32_OperatingSystem` + `Win32_PageFileUsage` | Expone `FreePhysicalMemory`, `TotalVisibleMemorySize` y datos de paginación |

### Opción 5 — Backup a USB con catálogo

Copia un directorio especificado por el usuario a una memoria USB. Genera además un archivo `catalogo.txt` en la raíz del destino con el nombre y fecha de última modificación de cada archivo copiado.

| Plataforma | Comando principal | Justificación |
| --- | --- | --- |
| Bash | `cp -r` + `find` + `stat -c '%y %n'` | `stat -c '%y %n'` extrae fecha de modificación y nombre; se redirige a `catalogo.txt` |
| PowerShell | `Copy-Item -Recurse` + `Get-ChildItem` | La propiedad `LastWriteTime` de cada `FileInfo` construye el catálogo |

Formato del catálogo generado:

```
2026-11-29 14:32:10  /media/usb/backup/archivo.conf
2026-11-29 09:15:44  /media/usb/backup/subdir/otro.log
```

## 4. Notas
Cada funcionalidad debe tener un comentario pequeñito al inicio que sirva para documentar, puede ser asi:
```bash
# ============================================================
# nombre_funcion()
# Descripción breve de qué hace.
# Input:  descripción de lo que lee (stdin, variable, argumento)
# Output: descripción de lo que imprime o retorna
# ============================================================
nombre_funcion() {
    local var=...
}
```