# Documento de diseño — dataCenter-Admin

## 1. Descripción general

El proyecto implementa dos herramientas de línea de comandos para facilitar las labores del administrador de un data center. Una está desarrollada en Bash para Linux y la otra en PowerShell para Windows. Ambas ofrecen cinco funcionalidades equivalentes mediante un menú interactivo, utilizando las herramientas propias de cada sistema operativo.

El objetivo es consultar información de usuarios, sistemas de archivos y memoria, localizar archivos de gran tamaño y realizar copias de seguridad en dispositivos USB con un catálogo de los archivos respaldados.

## 2. Arquitectura y estructura de archivos

Se adoptó una arquitectura modular: cada funcionalidad reside en un archivo independiente y los menús principales coordinan su ejecución. Esta separación permite localizar fácilmente la implementación de cada opción, mantener los módulos por separado y reutilizar sus funciones sin duplicar el código del menú.

```text
dataCenter-Admin/
├── docs/
│   ├── Proyecto final.pdf
│   └── Documentacion.md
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

### `src/bash/main.sh`

Es el punto de entrada de la aplicación en Linux. Obtiene la ubicación del propio script mediante `BASH_SOURCE[0]` y carga los módulos usando `source`. De esta forma, las funciones quedan disponibles en la misma sesión de Bash y no se depende del directorio de trabajo para localizar los módulos.

```bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/usuarios.sh"
source "$SCRIPT_DIR/filesystems.sh"
source "$SCRIPT_DIR/archivos_grandes.sh"
source "$SCRIPT_DIR/memoria.sh"
source "$SCRIPT_DIR/backup.sh"
```

El menú se ejecuta dentro de un ciclo `while true`. La instrucción `read` recibe la opción del usuario y `case` determina qué función llamar. La opción `0` termina la ejecución con `exit 0`; una opción desconocida muestra un mensaje de error.

### `src/pwsh/main.ps1`

Es el punto de entrada de la aplicación en Windows. Utiliza dot-sourcing para cargar los módulos y `$PSScriptRoot` para obtener la ubicación del script principal.

```powershell
. "$PSScriptRoot\Usuarios.ps1"
. "$PSScriptRoot\Filesystems.ps1"
. "$PSScriptRoot\ArchivosMasGrandes.ps1"
. "$PSScriptRoot\Memoria.ps1"
. "$PSScriptRoot\Backup.ps1"
```

El menú utiliza un ciclo `do while`, recibe la opción mediante `Read-Host` y selecciona la función con `switch`. El ciclo finaliza cuando el usuario selecciona `0`. Las opciones inválidas se notifican mediante un mensaje.

### Flujo de ejecución

```text
Inicio de la aplicación
        |
Carga de los cinco módulos
        |
Presentación del menú <---------------------+
        |                                   |
Lectura de la opción                        |
        |                                   |
Opciones 1 a 5 -> Ejecución de la función --+
Opción inválida -> Mensaje de error --------+
Opción 0 -> Fin
```

Los módulos definen funciones y no despliegan menús propios. Por ello, al cargarlos no se realiza automáticamente una consulta ni una copia de seguridad: solo se ejecuta la función asociada a la opción seleccionada. Las opciones 1, 2 y 4 consultan el sistema sin pedir parámetros; las opciones 3 y 5 solicitan los datos necesarios de manera interactiva. Bash utiliza texto y tuberías para procesar resultados; PowerShell combina cmdlets y objetos con propiedades que permiten consultar y organizar la información antes de imprimirla.

### Correspondencia entre módulos

| Opción | Archivo y función en Bash | Archivo y función en PowerShell |
| --- | --- | --- |
| 1 | `usuarios.sh` — `mostrar_usuarios` | `Usuarios.ps1` — `Mostrar-Usuarios` |
| 2 | `filesystems.sh` — `mostrar_filesystems` | `Filesystems.ps1` — `Mostrar-Filesystems` |
| 3 | `archivos_grandes.sh` — `mostrar_archivos_grandes` | `ArchivosMasGrandes.ps1` — `Mostrar-ArchivosMasGrandes` |
| 4 | `memoria.sh` — `mostrar_memoria` | `Memoria.ps1` — `Mostrar-Memoria` |
| 5 | `backup.sh` — `realizar_backup` | `Backup.ps1` — `Realizar-Backup` |

## 3. Funcionalidades

### Opción 1 — Usuarios y último login

**Entrada:** ninguna. **Salida:** tabla con el nombre de cada usuario consultado y su último inicio de sesión.

#### `src/bash/usuarios.sh`

La función `mostrar_usuarios` lee `/etc/passwd`, cuyos campos se encuentran separados por `:`. Mediante `IFS=:` y `read` extrae el nombre del usuario, su UID y su shell.

El listado se limita a las cuentas que cumplen los siguientes filtros: excluye UID menores que 1000, excepto el UID 0, y excluye las shells `/usr/sbin/nologin`, `/bin/false`, `/sbin/nologin` y `/bin/sync`. El propósito es concentrar la consulta en cuentas que pueden iniciar sesiones interactivas según esos criterios.

Para cada cuenta utiliza `lastlog -u` con `LANG=C`, obtiene la última línea con `tail -1` y procesa el registro mediante `awk`. Si la línea contiene `Never`, imprime `Nunca`; en los demás casos selecciona los campos de fecha y hora. Finalmente, `printf` organiza la salida en las columnas USUARIO y ÚLTIMO LOGIN.

La información depende de la existencia de registros de `lastlog`. El script oculta los mensajes de error de esa consulta, por lo que un resultado vacío no debe interpretarse necesariamente como una cuenta que nunca ha iniciado sesión.

#### `src/pwsh/Usuarios.ps1`

La función `Mostrar-Usuarios` utiliza `Get-LocalUser` para consultar las cuentas locales y `Sort-Object -Property Name` para ordenarlas por nombre. La propiedad `LastLogon` contiene el último inicio de sesión registrado; si es nula se presenta `Nunca`, y si existe se formatea como `yyyy-MM-dd HH:mm:ss`.

Los resultados se construyen mediante `PSCustomObject` y se presentan con `Format-Table -AutoSize`. Un bloque `try/catch` informa si falla la consulta. También se contempla una lista sin usuarios.

A diferencia de Bash, esta implementación no aplica un filtro de UID ni de cuentas interactivas; muestra las cuentas locales devueltas por Windows.

**Interpretación de los datos.** El UID identifica numéricamente una cuenta en Linux, mientras que la shell indica el intérprete asociado al usuario. La fecha de login se obtiene de los registros del sistema, no de la fecha de creación de la cuenta. En Windows, `LastLogon` se consulta como propiedad de cada objeto de usuario. El alcance es local: no se enumeran cuentas remotas de un directorio corporativo. Las dos funciones presentan el último ingreso registrado, no una lista de sesiones activas.

### Opción 2 — Filesystems y espacio libre

**Entrada:** ninguna. **Salida:** tabla de almacenamiento con capacidad y espacio libre en bytes.

#### `src/bash/filesystems.sh`

La función `mostrar_filesystems` utiliza `df --block-size=1` para consultar los sistemas de archivos montados y expresar sus capacidades en bytes. La opción `--output=source,size,avail` selecciona el dispositivo, tamaño total y espacio disponible. Se excluyen los tipos `tmpfs`, `devtmpfs`, `squashfs`, `overlay` y `efivarfs` mediante `-x`.

`tail -n +2` elimina el encabezado original de `df`. Un ciclo `while read` procesa las filas y `printf` las presenta en una tabla con columnas DISPOSITIVO, TAMAÑO (bytes) y LIBRE (bytes).

La consulta describe los sistemas de archivos montados, no un inventario de todos los discos físicos que estén conectados pero sin montar. El valor disponible corresponde a la columna `avail` de `df`.

#### `src/pwsh/Filesystems.ps1`

La función `Mostrar-Filesystems` consulta los volúmenes mediante `Get-Volume`. Para identificarlos utiliza su letra de unidad, su etiqueta o el texto `Sin letra ni etiqueta`, según la información disponible.

Las propiedades `Size` y `SizeRemaining` proporcionan la capacidad total y el espacio disponible en bytes, respectivamente, por lo que no requieren conversiones. Cuando una propiedad es nula, se muestra `N/D`.

Los objetos resultantes contienen las columnas Volumen, Etiqueta, Filesystem, Tamaño (bytes) y Libre (bytes). Se presentan con `Format-Table -AutoSize`. La función controla errores de consulta mediante `try/catch` y notifica cuando no se encuentran volúmenes.

**Interpretación de los datos.** Un disco físico puede contener varias particiones y sistemas de archivos. Por esta razón, una fila de la tabla no representa necesariamente un disco físico completo. En Linux, `source` identifica el origen del filesystem, `size` su capacidad y `avail` el espacio disponible reportado por `df`; en Windows, `Size` y `SizeRemaining` describen el volumen. El espacio disponible puede diferir del espacio físicamente libre debido a reservas del filesystem. Los valores no representan la memoria RAM.

### Opción 3 — Los diez archivos más grandes

**Entrada:** ruta de un directorio, punto de montaje o identificación de unidad admitida por la plataforma. **Salida:** hasta diez archivos ordenados de mayor a menor tamaño, con sus tamaños en bytes y rutas.

#### `src/bash/archivos_grandes.sh`

La función `mostrar_archivos_grandes` solicita una ruta o dispositivo. Si la entrada comienza por `/dev/`, consulta su punto de montaje con `df --output=target`; de lo contrario utiliza la ruta ingresada. Después verifica que el resultado sea un directorio existente.

La búsqueda se realiza con la siguiente secuencia de comandos:

```bash
find "$ruta" -xdev -type f -printf '%s %p\n' 2>/dev/null \
    | sort -rn \
    | head -10
```

- `find -type f` recorre los archivos regulares. `-xdev` evita descender a otros sistemas de archivos montados dentro de la ruta seleccionada.
- `-printf '%s %p\n'` obtiene el tamaño en bytes y la ruta.
- `sort -rn` ordena numéricamente de mayor a menor y `head -10` conserva hasta diez resultados.

Un ciclo `while read` recibe los resultados y los presenta mediante `printf`. Para obtener rutas completas se debe ingresar una ruta absoluta o un dispositivo cuyo punto de montaje pueda resolverse correctamente. La conversión del dispositivo elimina espacios, por lo que es preferible ingresar directamente el punto de montaje cuando contiene espacios. Los errores de acceso de `find` se ocultan y pueden quedar archivos sin examinar.

#### `src/pwsh/ArchivosMasGrandes.ps1`

La función `Mostrar-ArchivosMasGrandes` recibe una letra de unidad o una ruta. Rechaza una entrada vacía, convierte una letra como `C` o `C:` en `C:\` y utiliza `Resolve-Path -LiteralPath` para resolver la ubicación. Comprueba que pertenezca al proveedor `FileSystem` y que sea un directorio válido con `Test-Path`.

`Get-ChildItem -File -Recurse -Force` recorre los archivos y subdirectorios, incluyendo elementos ocultos cuando los permisos lo permiten. `Sort-Object -Property Length -Descending` los ordena por tamaño y `Select-Object -First 10` selecciona los primeros diez.

Cada resultado presenta `Name`, `Length` y `FullName` en las columnas Nombre, Tamaño (bytes) y Ruta completa. Si no se encuentran archivos, la función lo informa. Los errores durante el recorrido pueden mostrarse sin detener toda la búsqueda, debido al uso de `-ErrorAction Continue`.

**Ejemplo de procesamiento.** Si se examinan cuatro archivos de 120, 500, 30 y 200 bytes, el orden de salida será 500, 200, 120 y 30 bytes. El límite de diez se aplica después de ordenar, no antes. En ambos casos se usa el tamaño lógico del archivo (`%s` en GNU find y `Length` en PowerShell), no el espacio que sus bloques ocupan físicamente en el disco. Los resultados corresponden a los archivos que se pudieron recorrer; los permisos y la cantidad de elementos influyen en el alcance y duración de la consulta.

### Opción 4 — Memoria libre y swap en uso

**Entrada:** ninguna. **Salida:** memoria RAM total y libre, porcentaje de RAM libre, swap total y utilizado, y porcentaje de swap utilizado.

Los porcentajes se calculan sobre la capacidad total correspondiente:

```text
Porcentaje de RAM libre = (RAM libre / RAM total) × 100
Porcentaje de swap en uso = (swap utilizado / swap total) × 100
```

Ambos porcentajes se presentan con dos decimales. Si la capacidad de swap es cero, se evita la división por cero y se informa que el sistema no tiene swap configurado; en ese caso se muestra 0.00 % como convención de presentación.

#### `src/bash/memoria.sh`

La función `mostrar_memoria` ejecuta `LC_ALL=C free -b`. La configuración regional garantiza las etiquetas `Mem:` y `Swap:` del comando, y `-b` solicita los valores en bytes.

La salida se procesa mediante `awk`: en la fila `Mem:`, `$2` es la RAM total y `$4` la RAM libre; en la fila `Swap:`, `$2` es el swap total y `$3` el swap utilizado. `printf` muestra los resultados y los porcentajes calculados.

La memoria RAM libre corresponde estrictamente al campo `free`, no al campo `available`, que incluye una estimación de memoria que puede recuperarse para ejecutar aplicaciones.

#### `src/pwsh/Memoria.ps1`

La función `Mostrar-Memoria` consulta dos clases del sistema mediante `Get-CimInstance`:

| Clase | Propiedades utilizadas | Conversión |
| --- | --- | --- |
| `Win32_OperatingSystem` | `TotalVisibleMemorySize`, `FreePhysicalMemory` | De KB a bytes, multiplicando por `1KB` (1024). |
| `Win32_PageFileUsage` | `AllocatedBaseSize`, `CurrentUsage` | De MB a bytes, multiplicando por `1MB` (1048576). |

El archivo de paginación de Windows se utiliza como equivalente del swap. Si existen varios archivos de paginación, un ciclo `foreach` suma sus capacidades y usos antes de calcular el porcentaje.

Los resultados se imprimen con `Write-Host` y los porcentajes se formatean mediante `{0:F2}`. Las consultas están dentro de un bloque `try/catch`, que notifica los errores y finaliza la función si no se puede obtener la información. El formato decimal puede variar de acuerdo con la configuración regional de Windows.

**Ejemplo de cálculo.** Para una RAM total de 8589934592 bytes y una RAM libre de 2147483648 bytes, el porcentaje libre es 25.00 %. Si el swap tiene una capacidad de 4294967296 bytes y utiliza 1073741824 bytes, su porcentaje de uso es también 25.00 %. Las dos divisiones se realizan sobre sus propias capacidades, no sobre la suma de RAM y swap. Los valores de Windows relativos a paginación se obtienen con la granularidad que reporta `Win32_PageFileUsage` (MB), aunque se presenten convertidos a bytes.

### Opción 5 — Backup a USB con catálogo

**Entrada:** directorio de origen y punto de montaje de la USB (Linux) o letra de unidad (Windows). **Salida:** directorio de respaldo en la USB, archivo `catalogo.txt` y mensajes con el resultado y las rutas generadas.

Las dos implementaciones crean una carpeta `backup_yyyyMMdd_HHmmss` en la raíz de la unidad USB. Dentro se crea una subcarpeta `archivos` para el contenido respaldado y un archivo `catalogo.txt` separado. Esto evita que el catálogo entre en conflicto con archivos del origen que tengan ese mismo nombre.

#### `src/bash/backup.sh`

La función `realizar_backup` sigue este procedimiento:

1. Solicita el directorio de origen con `read -r -p`, comprueba su existencia mediante `-d` y normaliza la ruta con `realpath`.
2. Muestra los dispositivos mediante `lsblk -o NAME,TRAN,SIZE,MOUNTPOINTS`. Solicita el punto de montaje de la USB y comprueba que exista.
3. Utiliza `findmnt -n -o SOURCE --mountpoint` para obtener el dispositivo montado en esa ruta. `lsblk -s -r -n -o TRAN` consulta el transporte del dispositivo y sus dependencias; `grep -qx usb` verifica que se identifique una conexión USB.
4. Rechaza el origen `/` y un destino igual al origen o ubicado dentro de él, para evitar una copia recursiva hacia sí misma en esos casos.
5. Obtiene la fecha con `date +%Y%m%d_%H%M%S` y crea la carpeta de respaldo mediante `mkdir`. Si ya existe una carpeta con ese nombre, la creación falla en lugar de sobrescribirla.
6. Utiliza `cp -r --preserve=timestamps` para copiar el directorio y sus subdirectorios a `archivos`, solicitando la conservación de las marcas de tiempo.
7. Ejecuta `find -type f -printf` sobre los archivos copiados y redirige la salida a `catalogo.txt`. La función informa si falla la copia o la generación del catálogo.

El punto de montaje debe corresponder a la raíz de un dispositivo montado y reconocido como USB, no a una carpeta cualquiera dentro de un disco. La opción no monta ni formatea unidades automáticamente.

#### `src/pwsh/Backup.ps1`

La función `Realizar-Backup` sigue este procedimiento:

1. Solicita el directorio de origen mediante `Read-Host`. Lo valida con `Test-Path -PathType Container` y obtiene su ruta completa mediante `Get-Item`.
2. Utiliza `Get-Disk` y filtra los discos cuya propiedad `BusType` es `USB`. Con `Get-Partition` obtiene las letras de las particiones de esos discos. Si no hay letras disponibles, informa que no se encontraron memorias USB.
3. Muestra las unidades disponibles y solicita una letra. Admite formatos como `E`, `E:` o `E:\`; normaliza la entrada y comprueba que pertenezca a la lista de USB detectadas.
4. Comprueba que la unidad sea accesible y rechaza un destino que se encuentre dentro del origen según la comparación de rutas implementada.
5. Construye las rutas con `Join-Path`, genera el nombre con `Get-Date` y crea los directorios con `New-Item -ItemType Directory`.
6. Enumera el contenido del origen con `Get-ChildItem -Force` y lo copia a `archivos` mediante `Copy-Item -Recurse -Force`, incluidos los subdirectorios y elementos ocultos accesibles.
7. Recorre los archivos copiados con `Get-ChildItem -File -Recurse -Force`. De cada uno obtiene las propiedades `LastWriteTime` y `FullName`, y guarda el resultado en `catalogo.txt` usando `Set-Content -Encoding UTF8`.

La función utiliza `try/catch` y `-ErrorAction Stop` en las operaciones de consulta, copia y escritura que pueden fallar. Si se produce un error, se informa al usuario y no se presenta el mensaje de éxito.

#### Organización y validación del respaldo

Por ejemplo, dado un directorio de origen `PruebaBackupSO` con un archivo `documento.txt` y otro archivo `notas.txt` dentro de `subdir`, el resultado se organiza así:

```text
Raíz de la USB/
└── backup_20261202_100000/
    ├── archivos/
    │   ├── documento.txt
    │   └── subdir/
    │       └── notas.txt
    └── catalogo.txt
```

La carpeta `archivos` contiene el contenido del origen y conserva la jerarquía de sus subdirectorios. La fecha incorporada en el nombre de la carpeta de backup identifica el momento de ejecución, mientras que cada entrada del catálogo registra una fecha de modificación. Las dos fechas tienen propósitos diferentes: una permite distinguir respaldos y la otra identificar la versión temporal de cada archivo.

| Validación | Motivo |
| --- | --- |
| Origen existente y de tipo directorio | Evita iniciar una copia de una ruta inexistente o de un archivo individual. |
| Destino montado (Linux) o accesible por letra (Windows) | Permite localizar el sistema de archivos en el que se escribirá el respaldo. |
| Transporte USB | Evita seleccionar como destino un disco interno que no cumple el criterio de conexión. |
| Comparación del origen y destino | Evita los casos contemplados de copia recursiva hacia el propio directorio. |
| Creación de una carpeta nueva | Separa los respaldos realizados en distintos segundos de ejecución. |
| Comprobación de errores de copia y escritura | Evita mostrar el mensaje de éxito cuando una operación detecta un fallo. |

La detección de USB se basa en el transporte reportado por el sistema operativo, no en la capacidad o forma física del dispositivo. Por tanto, también puede admitir discos externos HDD o SSD que se identifiquen como USB. Una carpeta compartida de una máquina virtual no cumple este criterio; es necesario que el dispositivo USB sea visible directamente para el sistema invitado.

#### Formato del catálogo

El catálogo registra una entrada por archivo regular encontrado en el respaldo, con la fecha de última modificación y la ruta de destino. Por ejemplo, en Linux:

```text
2026-11-29 14:32:10  /media/usuario/USB/backup_20261202_100000/archivos/documento.txt
2026-11-29 09:15:44  /media/usuario/USB/backup_20261202_100000/archivos/subdir/notas.txt
```

En Windows, una entrada equivalente sería:

```text
2026-11-29 14:32:10  E:\backup_20261202_100000\archivos\documento.txt
```

En Bash, `find -printf` utiliza `%TY`, `%Tm` y `%Td` para el año, mes y día; `%TH`, `%TM` y `%.2TS` para las horas, minutos y segundos; `%p` para la ruta. La redirección `>` escribe el resultado en el catálogo. En PowerShell, el operador `-f` aplica el patrón `yyyy-MM-dd HH:mm:ss` a `LastWriteTime` y agrega `FullName` como segundo campo. Las rutas del catálogo corresponden al destino y no al directorio original.

La fecha se obtiene del archivo copiado, no de la hora de ejecución del backup. La conservación y precisión de las marcas de tiempo dependen de la operación de copia y del sistema de archivos de destino.

Si la copia falla, puede permanecer una carpeta parcial en la USB. El procedimiento no comprueba previamente todo el espacio necesario, no elimina automáticamente respaldos anteriores ni realiza una verificación de integridad por hashes. Está orientado a una copia de directorios, no a una imagen completa del disco.

## 4. Ejecución y verificación

Las siguientes comprobaciones permiten evaluar las salidas de los módulos con los datos del equipo en el que se ejecutan. Los resultados numéricos dependen de las cuentas, dispositivos, archivos y memoria de ese sistema.

| Opción | Procedimiento | Resultado esperado |
| --- | --- | --- |
| 1 | Ejecutar sin parámetros. | Aparecen usuarios locales según los criterios de consulta de cada plataforma y sus registros de ingreso disponibles. |
| 2 | Ejecutar con las unidades habituales montadas o accesibles. | Se muestran los tamaños y el espacio disponible en bytes. |
| 3 | Seleccionar una carpeta con archivos de tamaños diferentes. | Se presentan hasta diez archivos ordenados por tamaño descendente. Una ruta inexistente produce un error. |
| 4 | Consultar la memoria del equipo y comparar los porcentajes con las capacidades mostradas. | Los valores se expresan en bytes y los porcentajes se calculan con dos decimales; se contempla la ausencia de swap. |
| 5 | Respaldar una carpeta pequeña con archivos y subdirectorios en una USB. | Se crean `archivos/` y `catalogo.txt`. Los archivos conservan su contenido y se comprueban sus fechas. |
| 5 (validaciones) | Ingresar un origen inexistente o intentar seleccionar una unidad no reconocida como USB. | El programa informa el error y no inicia la copia. |
| 0 | Seleccionar salir. | Finaliza el menú. |

Para el backup se recomienda repetir la operación después de que cambie el segundo de ejecución, verificar que los respaldos anteriores permanezcan intactos y comparar el contenido de los archivos con el origen. En Linux puede utilizarse `diff -r` para comparar ambos directorios; en Windows puede utilizarse `Get-FileHash` sobre los archivos correspondientes para comparar su contenido.

### Ejemplo reproducible para comprobar el respaldo

Utilice una carpeta de prueba que no contenga información importante y una unidad USB con espacio disponible. Para crear archivos de ejemplo en Linux:

```bash
mkdir -p "$HOME/PruebaBackupSO/subdir"
printf 'Documento de prueba\n' > "$HOME/PruebaBackupSO/documento.txt"
printf 'Notas de prueba\n' > "$HOME/PruebaBackupSO/subdir/notas.txt"
touch -t 202611291432.10 "$HOME/PruebaBackupSO/documento.txt"
```

En Windows PowerShell:

```powershell
$origen = Join-Path $HOME 'PruebaBackupSO'
New-Item -ItemType Directory -Path "$origen\subdir" -Force | Out-Null
Set-Content -LiteralPath "$origen\documento.txt" -Value 'Documento de prueba'
Set-Content -LiteralPath "$origen\subdir\notas.txt" -Value 'Notas de prueba'
(Get-Item -LiteralPath "$origen\documento.txt").LastWriteTime = [datetime]'2026-11-29T14:32:10'
```

Seleccione la opción 5 e introduzca la ruta absoluta de la carpeta de prueba y el destino USB correspondiente. Después de completar la operación, sustituya las siguientes rutas de ejemplo por las que indique el programa.

**Linux:**

```bash
backup='/media/usuario/USB/backup_20261202_100000'
diff -r "$HOME/PruebaBackupSO" "$backup/archivos"
cat "$backup/catalogo.txt"
stat -c '%y %n' "$HOME/PruebaBackupSO/documento.txt" "$backup/archivos/documento.txt"
```

Si `diff -r` no muestra diferencias y termina correctamente, el contenido de los directorios coincide. `stat` permite comparar la fecha de modificación del archivo original y de su copia, considerando la precisión del filesystem de destino.

**Windows:**

```powershell
$backup = 'E:\backup_20261202_100000'
Get-ChildItem -LiteralPath "$backup\archivos" -File -Recurse
Get-Content -LiteralPath "$backup\catalogo.txt"
Get-FileHash -LiteralPath "$HOME\PruebaBackupSO\documento.txt"
Get-FileHash -LiteralPath "$backup\archivos\documento.txt"
Get-Item -LiteralPath "$HOME\PruebaBackupSO\documento.txt", "$backup\archivos\documento.txt" |
    Select-Object FullName, LastWriteTime
```

Los hashes del archivo original y su copia deben coincidir si ambos tienen el mismo contenido. Repita la comparación con el archivo de `subdir`. El catálogo debe contener una entrada para cada archivo respaldado con su ruta y fecha de modificación. Estas comprobaciones son externas al programa y permiten evaluar el resultado sin alterar su implementación.
