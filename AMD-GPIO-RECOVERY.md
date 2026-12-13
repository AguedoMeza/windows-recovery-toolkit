# Beelink SER8 8845HS — posible fallo AMD GPIO

## Evidencia

WinDbg del equipo mostro `DPC_WATCHDOG_VIOLATION (0x133)` con `amdgpio2.sys` en la pila. Beelink publico un aviso por incompatibilidad de controladores chipset/GPIO en SER8 8845HS y 8745HS y recomienda, entre otras alternativas, regresar AMD GPIO a `2.2.0.136`.

Fuentes:
- https://forum.bee-link.com/d/11253-ser8-chipset-driver-compatibility-notice
- https://www.bee-link.com/es/blogs/all/ser8-chipset-driver-compatibility-notice-1
- https://www.reddit.com/r/BeelinkOfficial/comments/1tj29rb/ser8_r7_8745hs_freezing_dpc_watchdog_violation/

**Importante:** Esto puede explicar los bloqueos, pero no demuestra que la corrupcion NTFS o el error DISM tengan la misma causa. No instalar BIOS por este script.

## Paso 1: auditoria sin modificaciones

Desde la consola WinPE arrancada con la USB de Windows 11:

```cmd
wpeutil InitializeNetwork
C:\Windows\System32\curl.exe -fL https://raw.githubusercontent.com/AguedoMeza/windows-recovery-toolkit/main/amd-gpio-audit.cmd -o X:\g.cmd
type X:\g.cmd
X:\g.cmd
```

El reporte queda en `X:\wrt_amd_gpio.txt`. Si la USB del instalador sigue siendo `D:`, conservarlo asi:

```cmd
copy X:\wrt_amd_gpio.txt D:\wrt_amd_gpio.txt
```

El script inspecciona el controlador, carpetas `amdgpio2.inf_*`, los INF que encuentra y la lista de drivers offline con DISM. **Si DISM falla al inicializarse, su parte del informe puede estar vacia**, pero el archivo INF puede contener un campo `DriverVer` que ayude a identificar las versiones presentes en el almacen.

Los directorios de DriverStore no garantizan que esa version este **activa**. No asumirlo sin determinar paquete e instalacion efectiva.

## Paso 2: evaluar reparacion (NO automatizada)

1. Identificar el paquete **especifico** asociado con AMD GPIO Controller y version 2.2.0.137, si existe. El `oemNN.inf` depende de cada instalacion; NO copiar el numero de un foro.
2. Comprobar si existe ya la version 2.2.0.136, o descargar exclusivamente la version del fabricante para el hardware exacto. No ejecutar archivos recibidos de sitios no oficiales.
3. Si se puede iniciar modo seguro, preferir la reversión guiada por el Administrador de dispositivos tal como describe Beelink.
4. Solo si el inventario identifica con certeza el paquete incorrecto considerar `dism /image:C:\ /remove-driver /driver:oemNN.inf` desde WinPE como intervencion **de escritura**, y verificar que DISM pueda operar con esta instalacion. Este comando NO se incluye en el script debido al error DISM 2 ya observado.
5. La desinstalacion de paquetes puede dejar sin controlador un dispositivo o afectar el arranque. Hacer copia del paquete y de archivos personales antes de escribir si es posible. No hay rollback garantizado solo por haber copiado los hives de registro.

## Paso 3: valorar BIOS

El aviso oficial tambien menciona una actualizacion de BIOS para este conflicto. **No aplicar automaticamente**. Verificar SKU exacto, BIOS actual y archivo adecuado con soporte de Beelink y suministro electrico confiable. Flashear BIOS con un archivo incorrecto puede inutilizar el equipo.

## No hacer

- No borrar `amdgpio2.sys` directamente.
- No borrar carpetas de DriverStore manualmente.
- No eliminar indiscriminadamente todos los paquetes AMD.
- No ejecutar `DISM /Remove-Driver` por nombre supuesto.
- No tratar la copia parcial del registro como rollback integral.

## Auditoria v3 de asociacion del controlador (13/12/2026)

`amd-gpio-audit.cmd` v3 añade una busqueda de coincidencias en los INF `oem*.inf` y consulta una **copia temporal** de `C:\Windows\System32\config\SYSTEM` desde `X:\wrt_gpio_system_copy.hiv`. La monta temporalmente en `HKLM\WRT_GPIO_AUDIT` y la desmonta al terminar. No cambia el hive instalado.

El reporte `X:\wrt_amd_gpio.txt` debe incluir:
- `PUBLISHED OEM INF PACKAGES`, para aproximar el `oemNN.inf` correspondiente.
- `SELECT current control set`, para identificar el control set usado en el ultimo arranque.
- `ControlSet... service settings`, en especial `ImagePath` de `amdgpio2`.
- `ControlSet... ACPI ... device binding`, para revisar `Service` y `Driver` de `GPIO0010`, `AMD0030`, `AMDI0030`, `AMDI0031`.

**Limitaciones:** esta tecnica no demuestra que Windows cargara exactamente un binario desde una ruta dada en el ultimo fallo. La carga de una copia del SYSTEM puede fallar por archivos/logs incompletos. El reporte no incluye inventario fiable si no puede montarse, y no se debe inferir que la version `2.2.0.137` esta activa solo por existir en DriverStore.

Para revisarlo, ejecutar la opcion 1 del menu habitual y conservar el reporte en USB antes de apagar.

## Opcion 4: retirada puntual de AMD GPIO 2.2.0.137 (alto riesgo)

El menu existente `https://is.gd/Ryb1Cv` ofrece la opcion 4, que descarga `remove-amd-gpio-137.cmd`.

**Alcance:** intenta exclusivamente `dism /Image:C:\ /Remove-Driver /Driver:oem113.inf` desde USB WinPE. Se basa en la auditoria v3 del equipo que vincula `ACPI\AMDI0030` y el servicio `amdgpio2` a `oem113.inf` (2.2.0.137), con paquete alternativo `oem21.inf` (2.2.0.133). Las identidades se vuelven a validar durante la ejecucion; no confiar en numeros OEM de otras computadoras.

**Salvaguardas antes de ejecutar DISM:** comprobacion C: Windows, D: USB de instalacion, INF 2.2.0.137 y 2.2.0.133 exactos y comparacion binaria; copia y verifica en `D:\WRT_GPIO_ROLLBACK` el SYSTEM hive, ambos INF, los archivos de los dos paquetes (incluidos SYS y CAT); confirmacion escrita `ELIMINAR`. Si falla algo, no intenta retirar.

**Limitaciones:** DISM ya devolvio Error 87 durante otras consultas; puede fallar tambien `/Remove-Driver`. En ese caso no habra edicion de registro ni eliminacion manual de archivos. Un exito de DISM **no equivale a que la version 2.2.0.133 se asocie automaticamente** ni a que Windows vaya a arrancar. No hay rollback automatizado ni copia total de los datos personales. La unidad C: tiene inconsistencias NTFS sin resolver. Conservar USB y los archivos del respaldo. No sustituir manualmente el archivo SYS ni editar el servicio ImagePath sin evaluacion posterior.

## Segunda USB F: (menu v2026.12.13.7)

En el entorno actual, `D:` es la USB instaladora y `F:` es una segunda memoria conectada para resguardar datos.

- **Opcion 5 (recomendada tras el error DISM 87):** ejecuta `move-gpio-backup-to-f.cmd`, copia `D:\WRT_GPIO_ROLLBACK` a `F:\WRT_GPIO_ROLLBACK` y valida el archivo SYSTEM cuando este disponible. No elimina el respaldo original de D: ni reintenta DISM. El log quedara en `F:\WRT_GPIO_ROLLBACK\dism-remove.log`.
- **Opcion 4 (solo si se decide reintentar posteriormente):** el script `remove-amd-gpio-137.cmd` guarda nuevos respaldos y logs en F:, con las mismas validaciones de identidad y confirmacion `ELIMINAR`. Como DISM ya fallo con 87, no se espera que simplemente cambiar de USB solucione la eliminacion.

Verificar las letras de unidad despues de cada reinicio; las letras de WinPE pueden cambiar. No abrir o sobrescribir datos en F: si se muestra como el volumen del sistema.
