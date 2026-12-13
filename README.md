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
