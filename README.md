# dataCenter-Admin

Proyecto final de Sistemas Operativos — Universidad Icesi.

El proyecto está compuesto por dos herramientas de administración de sistemas: una desarrollada en Bash para Linux y otra en PowerShell para Windows. Ambas ofrecen un menú interactivo para consultar usuarios, almacenamiento y memoria, así como realizar copias de seguridad en dispositivos USB.

## Integrantes

- Anderson Romero
- Diana Toro
- Juan José Reyes

## 1. Funcionalidades

| Opción | Funcionalidad | Resultado |
| --- | --- | --- |
| 1 | Usuarios y último login | Listado de usuarios y registro de su último inicio de sesión. |
| 2 | Filesystems y espacio libre | Dispositivos o volúmenes, capacidad total y espacio disponible en bytes. |
| 3 | Archivos grandes | Hasta diez archivos ordenados de mayor a menor tamaño, con su tamaño en bytes y su ruta. |
| 4 | Memoria y swap | Memoria RAM libre y espacio de swap utilizado, en bytes y porcentaje. También muestra las capacidades totales. |
| 5 | Copia de seguridad | Copia de un directorio a una unidad USB y generación de un catálogo con las rutas y fechas de modificación de los archivos. |
| 0 | Salir | Finaliza la aplicación. |

## 2. Estructura del proyecto

```text
dataCenter-Admin/
├── docs/
│   ├── Documentacion.md
│   └── Proyecto final.pdf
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

Los archivos `main.sh` y `main.ps1` son los puntos de entrada. Cada opción se implementa en un módulo independiente, que el menú carga automáticamente. No es necesario ejecutar los módulos por separado.

## 3. Requisitos y ejecución

Se debe conservar la estructura de los directorios al descargar o clonar el repositorio. Abra una terminal en el directorio `dataCenter-Admin`, es decir, donde se encuentran `README.md` y la carpeta `src`. Si se utiliza Git, seleccione una rama que contenga las dos implementaciones completas. Los comandos siguientes se ejecutan desde esa ubicación.

### Linux

Se requiere Bash y las utilidades de GNU/Linux utilizadas por los scripts, entre ellas `lastlog`, `df`, `find`, `sort`, `head`, `free`, `awk`, `lsblk`, `findmnt`, `realpath` y `cp`. La mayoría se incluyen habitualmente en las distribuciones de Linux.

```bash
bash src/bash/main.sh
```

### Windows

Se recomienda Windows PowerShell 5.1 de 64 bits con los módulos de Windows LocalAccounts, Storage y CimCmdlets. También puede utilizarse una versión de PowerShell que tenga acceso a esos módulos.

```powershell
.\src\pwsh\main.ps1
```

Si la política de ejecución bloquea los scripts locales de confianza, ejecutar lo siguiente en la misma consola y volver a iniciar el menú:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
.\src\pwsh\main.ps1
```

El cambio de política solo se aplica a esa sesión de PowerShell. Algunas consultas del sistema o archivos protegidos pueden requerir permisos adicionales. No se necesita una interfaz gráfica ni conexión a Internet para usar las herramientas una vez descargadas.

## 4. Guía de uso y comprobación

Al iniciar cualquiera de las aplicaciones se muestra el siguiente menú:

```text
=============================
   dataCenter-Admin
=============================
1) Usuarios y último login
2) Filesystems y espacio libre
3) Archivos grandes
4) Memoria y Swap
5) Copia de seguridad
-----------------------------
0) Salir
=============================
Opción:
```

### Opción 1: usuarios y último login

Seleccione `1` y presione Enter. No se solicita ningún dato adicional. El programa presenta una tabla con el nombre de la cuenta y la fecha y hora del último inicio de sesión registrado.

En Linux se muestran las cuentas locales de `/etc/passwd` que cumplen los filtros de UID y shell interactiva; se incluye `root` si cumple el filtro de shell. En Windows se muestran las cuentas locales que devuelve `Get-LocalUser`, ordenadas por nombre. Una cuenta con la indicación `Nunca` no tiene un ingreso registrado por la consulta correspondiente. Una fecha vacía en Linux puede indicar que el registro no está disponible.

Ejemplo ilustrativo de Windows:

```text
Usuario        Último login
-------        ------------
Administrador  Nunca
usuario        2026-12-02 09:30:00
```

El listado permite identificar las cuentas locales y conocer su actividad de inicio de sesión registrada; no indica si el usuario tiene una sesión abierta en ese momento.

### Opción 2: filesystems y espacio libre

Seleccione `2`. El programa consulta el almacenamiento y presenta su capacidad total y espacio disponible en bytes, sin pedir una unidad específica.

- En Linux se muestran los sistemas de archivos montados, identificados por su dispositivo, excluyendo ciertos sistemas virtuales.
- En Windows se muestran los volúmenes, su letra o identificación, etiqueta, tipo de filesystem y capacidad. `N/D` significa que el dato no está disponible.

Por ejemplo, un filesystem de 107374182400 bytes de capacidad con 26843545600 bytes disponibles tiene 100 GiB de capacidad y 25 GiB disponibles. La aplicación presenta los bytes directamente para conservar la unidad solicitada.

### Opción 3: archivos grandes

Seleccionar `3` e ingresar una ruta válida. Ejemplos:

| Linux | Windows |
| --- | --- |
| `/home` | `C:` |
| `/` | `C:\Users` |
| `/dev/sdb1` (si está montado) | `C:\Users\Public` |

Por ejemplo, si una carpeta contiene tres archivos de 300, 100 y 500 bytes, se muestran en el orden 500, 300 y 100 bytes, junto con sus rutas. Si contiene más de diez archivos, se muestran únicamente los diez mayores. La opción consulta archivos, no los tamaños acumulados de las carpetas.

En Linux se recomienda usar rutas absolutas para que las rutas de los resultados sean completas. En ambos sistemas la búsqueda puede tardar según la cantidad de archivos y los permisos disponibles. Si hay menos de diez archivos accesibles, se muestran los encontrados.

### Opción 4: memoria y swap

Seleccione `4`. Se muestran dos grupos de datos: la memoria física RAM y el espacio de intercambio (swap en Linux o archivos de paginación en Windows). No se requiere ninguna entrada adicional.

Ejemplo ilustrativo:

```text
===== Memoria y Swap =====

Memoria RAM
Total: 8589934592 bytes
Libre: 2147483648 bytes
Porcentaje libre: 25.00%

Memoria Swap
Total: 4294967296 bytes
En uso: 1073741824 bytes
Porcentaje en uso: 25.00%
```

El porcentaje de RAM libre se calcula dividiendo la memoria libre entre la memoria total y multiplicando por 100. El porcentaje de swap se calcula dividiendo el espacio de intercambio utilizado entre su capacidad total y multiplicando por 100. Si no hay swap configurado, la aplicación muestra un mensaje y un porcentaje de uso de cero. Los valores cambian conforme se ejecutan o cierran aplicaciones. En Linux, la RAM libre no incluye la memoria de caché recuperable que el sistema contabiliza como disponible.

### Opción 5: copia de seguridad

Para esta opción se necesita una unidad reconocida por el sistema como USB, montada en Linux o con letra de unidad en Windows, con espacio y permisos de escritura. También puede utilizarse un disco externo si su conexión es identificada como USB.

1. Conectar la USB y seleccionar la opción `5`.
2. Ingresar la ruta de un directorio existente que se desea respaldar.
3. Seleccionar el destino según la plataforma: en Linux ingresar el punto de montaje (por ejemplo, `/media/usuario/USB`); en Windows ingresar la letra de la unidad (por ejemplo, `E`). Los nombres de las rutas y unidades deben corresponder al equipo utilizado.
4. Esperar el resultado y revisar las rutas del backup y del catálogo que imprime el programa.

Cada backup crea una carpeta con la fecha y hora de ejecución. Ejemplo de estructura:

```text
backup_20261202_100000/
├── archivos/
│   ├── documento.txt
│   └── subcarpeta/
│       └── notas.txt
└── catalogo.txt
```

El catálogo contiene la fecha de última modificación y la ruta de cada archivo copiado. Ejemplo en Linux:

```text
2026-11-29 14:30:00  /media/usuario/USB/backup_20261202_100000/archivos/documento.txt
```

#### Ejemplo de uso en Linux

Para identificar el destino, ejecutar en otra terminal:

```bash
lsblk -o NAME,TRAN,SIZE,MOUNTPOINTS
```

La columna `TRAN` identifica la conexión del disco; la columna `MOUNTPOINTS` indica dónde está montada su partición. Si el disco USB tiene una partición montada en `/media/usuario/USB`, se introduce esa ruta, no `/dev/sdb1`. La USB debe estar montada antes de iniciar la copia.

Ejemplo de entradas para la opción 5 (sustituir por las rutas reales):

```text
Ingrese la ruta del directorio de origen: /home/usuario/PruebaBackupSO
Ingrese el punto de montaje de la USB: /media/usuario/USB
```

#### Ejemplo de uso en Windows

Para comprobar que el sistema reconoce el dispositivo:

```powershell
Get-Disk | Format-Table Number, FriendlyName, BusType
Get-Volume | Format-Table DriveLetter, FileSystemLabel, FileSystem
```

El disco debe tener `USB` en `BusType` y una partición con letra asignada. El propio programa muestra las letras USB que admite. Si se encuentra en `E:`, se puede ingresar `E`, `E:` o `E:\`.

```text
Ingrese la ruta del directorio de origen: C:\Users\usuario\PruebaBackupSO
Ingrese la letra de la USB: E
```

#### Comprobación del resultado

Al terminar, la aplicación muestra la ubicación del respaldo y del catálogo. Abra esa carpeta en la USB y compruebe que el contenido del directorio original se encuentre dentro de `archivos`, incluyendo sus subdirectorios. Abra `catalogo.txt` y compare las rutas y fechas con los archivos respaldados. Las fechas corresponden a la última modificación de los archivos copiados, no a la fecha de creación del backup. Si se repite el backup en otro segundo, se crea otra carpeta sin sobrescribir la anterior.

En una máquina virtual, la USB debe estar conectada directamente al sistema invitado mediante la función de acceso a dispositivos USB del hipervisor. Una carpeta compartida de VirtualBox no cumple la validación de USB del programa.

## 5. Consideraciones de uso

- Las opciones muestran la información que el sistema operativo permite consultar. Los archivos o registros sin permisos de lectura pueden no aparecer.
- La RAM libre en Linux corresponde a la columna `free`, no a `available`. Si no hay swap configurado, se muestra un porcentaje de uso de cero como convención de presentación.
- El backup no formatea la USB. Si la copia o la generación del catálogo falla, puede quedar una carpeta parcial. No debe considerarse un respaldo completo en ese caso.
- Las fechas del catálogo se leen de los archivos de destino; la precisión puede depender del sistema de archivos de la USB.

## 6. Uso de inteligencia artificial

Durante el desarrollo del proyecto utilizamos herramientas de inteligencia artificial como ChatGPT y Claude para apoyar algunas actividades, principalmente:

- Consulta y explicación de comandos de Bash y PowerShell.
- Generación, revisión y ajuste de código para las funcionalidades.
- Resolución de dudas y corrección de errores durante el desarrollo.
- Orientación para realizar pruebas en Linux y Windows.
- Apoyo en la redacción y revisión de la documentación.

Como equipo guiamos el desarrollo del proyecto, tomamos las decisiones sobre su implementación y revisamos el código generado con ayuda de estas herramientas para ajustarlo a lo que necesitábamos.
