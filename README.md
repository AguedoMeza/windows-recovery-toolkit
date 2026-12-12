# Windows Recovery Toolkit

Scripts para diagnosticar instalaciones de Windows 11 desde la consola del instalador (WinPE). Iniciado para diagnosticar una Beelink SER8.

## diagnostico.cmd

- Detecta la instalacion de Windows sin asumir letra C.
- Enumera volumenes y estado de BitLocker.
- Comprueba existencia de los hives SOFTWARE y SYSTEM y los archivos RegBack.
- Consulta BCD y ejecuta DISM /CheckHealth (sin reparacion).
- Carga temporalmente el hive SOFTWARE bajo HKLM\\WRT_DIAG_SOFTWARE, consulta claves de Windows y lo descarga.
- Guarda un informe en `X:\diagnostico_beelink.txt` (RAM: desaparece al reiniciar).

**Precauciones:** Sin CHKDSK /F, SFC /SCANNOW, DISM /RestoreHealth, cambios de arranque ni formateo. `reg load` puede efectuar recuperacion automatica de transacciones del hive; no se garantiza ausencia absoluta de escrituras. Los informes pueden contener nombres de volúmenes, rutas o metadatos sensibles: no los subas a este repositorio publico.

## Ejecutar desde la consola del instalador de Windows

```cmd
wpeutil InitializeNetwork
C:\Windows\System32\curl.exe -fL https://raw.githubusercontent.com/AguedoMeza/windows-recovery-toolkit/main/diagnostico.cmd -o X:\diagnostico.cmd
type X:\diagnostico.cmd
X:\diagnostico.cmd
notepad X:\diagnostico_beelink.txt
```

Si Windows no esta en C:, encuentra la letra correcta y usa el `curl.exe` adecuado o lleva el script en otra USB. Si falla la descarga, no ejecutes un archivo parcial. Revisa el contenido antes de ejecutarlo.

El reporte debe copiarse a un medio seguro antes de reiniciar, si se necesita conservar.
