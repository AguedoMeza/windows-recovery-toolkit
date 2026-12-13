# Windows Recovery Toolkit

Kit de diagnostico para Windows 11 desde CMD del instalador (WinPE). Proyecto para recuperar una Beelink SER8.

## Scripts

| Script | Accion | Cambios |
| --- | --- | --- |
| `preflight.cmd` | Detecta Windows; consulta BitLocker, hives, RegBack y BCD. Reporte `X:\\wrt_preflight.txt` | Consultas solamente |
| `diagnostico.cmd` | Diagnostico extendido y DISM /CheckHealth. Carga temporalmente el registro SOFTWARE y lo desmonta. | No repara; cargar un hive puede aplicar transacciones pendientes |
| `backup-registry.cmd` | Solicita letra de disco externo independiente, copia SOFTWARE/SYSTEM/SAM/SECURITY/DEFAULT y logs; compara copias byte a byte | Escritura **solo** en destino externo; no restaura |

**No hay un script de restauracion automatica.** No se debe reemplazar el registro sin respaldo verificado, respaldo personal y plan de recuperacion.

## Desde WinPE

1. Iniciar desde USB de instalacion, presionar **Shift + F10**.
2. Si se necesita internet: `wpeutil InitializeNetwork`.
3. Descargar con el curl de Windows instalado si esta accesible:

```cmd
C:\Windows\System32\curl.exe -fL https://raw.githubusercontent.com/AguedoMeza/windows-recovery-toolkit/main/preflight.cmd -o X:\preflight.cmd
type X:\preflight.cmd
X:\preflight.cmd
notepad X:\wrt_preflight.txt
```

La letra `C:` **puede cambiar**; confirmar antes de usar su `curl.exe`. `X:` es memoria RAM; copiar reportes a un medio externo antes de apagar.

## Respaldo del registro

Utilizar una **unidad distinta del SSD interno y distinta de la USB del instalador**. No usar X: como destino. Almacenar el respaldo en disco externo separado y seguro.

```cmd
C:\Windows\System32\curl.exe -fL https://raw.githubusercontent.com/AguedoMeza/windows-recovery-toolkit/main/backup-registry.cmd -o X:\backup-registry.cmd
type X:\backup-registry.cmd
X:\backup-registry.cmd
```

El script pregunta por la letra del disco externo. Se niega a sobrescribir `WRT_REGISTRY_BACKUP` y verifica cada archivo con `fc /b`. Se debe ejecutar desde un arranque **nuevo** de WinPE, antes de cargar manualmente el hive SOFTWARE.

**No sustituye el respaldo de archivos personales.** Ante corrupcion NTFS, conviene copiar primero los documentos esenciales y verificar que abran desde otra computadora; el propio respaldo del registro puede fallar. La presencia de archivos o un SMART sano no garantiza integridad.

## Privacidad y seguridad

- No ejecutar scripts de enlaces acortados sin revisar su destino y contenido.
- Evitar publicar los reportes, nombres de usuario, rutas privadas y metadatos del equipo en GitHub publico.
- No habilitar reparaciones automaticas `chkdsk /f`, `DISM /RestoreHealth`, restauracion del hive ni formateo sin respaldos verificados.
- Los scripts no han sido validados en todas las variantes de WinPE; revisar resultados y errores antes de decidir.

## Reparacion controlada (sin respaldo de documentos)

El usuario puede optar por no respaldar documentos, **aceptando el riesgo real de perdida de datos**. Antes de cualquier cambio se debe:

1. Arrancar WinPE desde cero para liberar hives cargados previamente.
2. Ejecutar `backup-registry.cmd`, con destino externo o en la particion NTFS de la USB de instalacion si hay espacio. Confirmar `BACKUP COMPLETE AND VERIFIED` y existencia de `VERIFIED.OK`.
3. Descargar y revisar `reparar.cmd`. Este solo intenta iniciar el asistente de Restaurar sistema; requiere un punto de restauracion valido para efectuar un cambio. Si no existen puntos, el flujo termina sin reparacion.
4. `rollback-registro.cmd` es una **herramienta de emergencia exclusiva para el registro**: no equivale a restauracion completa ni garantiza boot exitoso. Puede dejar desincronizados logs y otros archivos. No ejecutarlo salvo que el estado sea evaluado previamente y se acepten expresamente sus riesgos.

No hay reparacion NTFS ni reemplazo automatico de claves desde otro equipo. La corrupcion del sistema de archivos sigue sin resolverse. Restaurar sistema tampoco garantiza restaurar NTFS.

## Enlace corto con actualizacion del motor

El enlace corto `https://is.gd/Ryb1Cv` se creo para `backup-registry.cmd`. Ahora ese archivo es un **launcher** que busca `backup-registry-engine.cmd` directamente desde GitHub con un parametro aleatorio `refresh` y cabecera `Cache-Control: no-cache`.

- Se muestra `WRT BACKUP LAUNCHER v2026.12.13.2` al arrancar.
- El motor debe mostrar `WRT BACKUP ENGINE v2026.12.13.2`.
- Si falla descargar el motor, se detiene; no ejecuta una copia local antigua.
- El enlace corto o un CDN pueden seguir entregando temporalmente una **version antigua del propio launcher**: esto no puede corregirse retroactivamente desde GitHub. Si no aparece el mensaje LAUNCHER, usar la URL directa de GitHub una vez para refrescarlo.
- Nunca ejecutar un script descargado sin confirmar que procede del repositorio esperado.

```cmd
C:\Windows\System32\curl.exe -fL "https://is.gd/Ryb1Cv" -o X:\b.cmd
type X:\b.cmd
X:\b.cmd
```

## Investigacion especifica AMD GPIO (SER8)

- `amd-gpio-audit.cmd`: diagnostico sin escritura para identificar versiones de `amdgpio2.inf` y generar `X:\wrt_amd_gpio.txt`.
- [`AMD-GPIO-RECOVERY.md`](AMD-GPIO-RECOVERY.md): referencias de Beelink y condiciones necesarias para una reversión dirigida. **No existe desinstalacion automatica del controlador:** primero confirmar version y paquete exactos.

## Mismo enlace corto: menu dinamico (v2026.12.13.4)

El enlace corto existente `https://is.gd/Ryb1Cv` sigue apuntando a `backup-registry.cmd`. Ese launcher consulta en cada ejecucion `backup-registry-engine.cmd` que ahora presenta el menu:

- **1 - AMD GPIO audit:** descarga y ejecuta `amd-gpio-audit.cmd` (solo lectura).
- **2 - Registry backup:** descarga y ejecuta `backup-registry-core.cmd` (respaldo/validacion con confirmaciones).
- **3 - Exit:** sale sin modificar nada.

El launcher y el menu utilizan consultas con parametros aleatorios para evitar caches intermedias. Si el acortador devuelve una copia de un script anterior, no puede garantizarse la actualizacion; verificar que aparezca `Windows Recovery Toolkit - MENU v2026.12.13.4` antes de elegir.

Desde WinPE:

```cmd
wpeutil InitializeNetwork
C:\Windows\System32\curl.exe -fL https://is.gd/Ryb1Cv -o X:\b.cmd
X:\b.cmd
```

Al seleccionar 1, el reporte se guarda en `X:\wrt_amd_gpio.txt`. Copiarlo a `D:` solo si **D es la USB de instalacion**:

```cmd
copy X:\wrt_amd_gpio.txt D:\wrt_amd_gpio.txt
```

## Hiren's BootCD PE: recuperacion de Beelink SER8 sin formateo (2026-12-13)

**Objetivo actual:** conservar Windows, programas y configuraciones. El respaldo completo de documentos personales queda pospuesto por decision del propietario, salvo que una reinstalacion/formateo resulte la ultima alternativa. Las operaciones sobre registro, controladores y NTFS **siguen con riesgo de perdida de datos**; esto no equivale a disponer de backup de documentos.

Hiren's BootCD PE x64 2.0.0 incluye Registry Editor, Dism++, DriverStore Explorer, CrystalDiskInfo, BOOTICE, DMDE y otras herramientas. Lista oficial: https://www.hirensbootcd.org/download/

### Acceso desde el mismo enlace corto

El acortador original `https://is.gd/Ryb1Cv` sigue apuntando al launcher existente. Menu **v2026.12.13.8**, opcion **6** descarga `hirens-audit.cmd`. En Hiren, iniciar CMD, establecer conexion y ejecutar el launcher desde la USB/Hiren; si no es posible, descargar la URL directa de `hirens-audit.cmd` desde la HP y ponerla en otra USB.

La auditoria **no edita Windows**: detecta el Windows Beelink mediante la presencia de `oem113.inf`, consulta CHKDSK **sin /f**, copia los hives SYSTEM y SOFTWARE al disco temporal `X:`, monta **solo las copias** para inspeccionar `CurrentVersion\SystemRoot`, `Select` y el servicio/dispositivo AMD GPIO, y desmonta. Genera `X:\WRT_HIREN_AUDIT.txt`. Si algun hive no se puede montar, lo registra y detiene esa parte. No automatiza las reparaciones.

### Herramientas GUI de Hiren

- **Registry Editor**: nunca editar registro live de Hiren asumiendo que es el de la Beelink. Cargar un hive *copiado* para inspeccion previa; no hacer escrituras hasta definir rollback y diagnostico.
- **Dism++**: seleccionar la instalacion Windows **offline** de Beelink. Validar claramente el destino antes de cualquier operacion; no asumir compatibilidad de cada funcion.
- **DriverStore Explorer**: en general administra el Windows **que ejecuta** el programa; no usarlo para eliminar `oem113.inf` del Windows offline sin que el programa permita y confirme ese destino.
- **CrystalDiskInfo / DMDE**: usar solo en inspeccion inicial, sin formateo, particionado ni reparacion de sectores/NTFS.
- **BOOTICE**: ninguna escritura sobre BCD/EFI por defecto; revisar solo tras confirmar que es un problema de arranque.

### Orden del trabajo

1. Auditoria Hiren sin escrituras: verificar integridad y valores `SystemRoot`, `CurrentMajorVersionNumber`, `Select` y ruta AMD GPIO.
2. Correlacionar con `dism-remove.log`: el servicio de drivers falla por `Failed to query the value SystemRoot` (0x80070002) y por tanto el proveedor DMI no se inicializa.
3. Diseñar una correccion del registro con backup/rollback **antes** de ejecutarla. No insertar un valor `SystemRoot` por simple suposicion ni borrar hives.
4. Una vez recuperado DISM o confirmado otro metodo seguro, intervenir especificamente `oem113.inf` (GPIO 2.2.0.137) y verificar la vinculacion resultante.
5. Revisar Windows y el NTFS con extrema cautela. CHKDSK /F no se ejecuta automaticamente.

El respaldo tecnico GPIO previo puede existir en la USB `D:\WRT_GPIO_ROLLBACK` o `F:\WRT_GPIO_ROLLBACK`, segun la sesion. En Hiren las letras **pueden cambiar**. Identificarlas visualmente antes de cualquier copia. **No formatear las memorias con respaldos.**
