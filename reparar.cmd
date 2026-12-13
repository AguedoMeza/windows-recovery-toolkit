@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT - Reparacion guiada con punto de retorno
echo ==========================================
echo WRT - Reparacion guiada / WinPE
echo ==========================================
echo No ejecutar CHKDSK /F ni modificar archivos del registro.
echo La restauracion de Windows puede revertir cambios del sistema,
echo pero NO garantiza recuperar documentos o reparar NTFS.
echo.
set "WIN="
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
 if not defined WIN if exist "%%D:\Windows\System32\config\SOFTWARE" if exist "%%D:\Windows\System32\ntoskrnl.exe" set "WIN=%%D:"
)
if not defined WIN (
 echo ERROR: no se encontro instalacion de Windows.
 exit /b 2
)
echo Windows: %WIN%\Windows
echo.
set "BK="
set /p "BK=Letra de USB con respaldo del registro (ejemplo D): "
set "BK=%BK:~0,1%"
if not exist "%BK%:\WRT_REGISTRY_BACKUP\BACKUP_INFO.txt" (
 echo ERROR: no existe WRT_REGISTRY_BACKUP en esa unidad.
 echo Antes ejecuta backup-registry.cmd desde WinPE NUEVO.
 exit /b 3
)
for %%F in (SOFTWARE SYSTEM SAM SECURITY DEFAULT) do (
 if not exist "%BK%:\WRT_REGISTRY_BACKUP\%%F" (
  echo ERROR: falta %%F. Reparacion detenida.
  exit /b 4
 )
)
echo.
echo Se encontro respaldo del registro en %BK%:\WRT_REGISTRY_BACKUP.
type "%BK%:\WRT_REGISTRY_BACKUP\BACKUP_INFO.txt"
echo.
echo Esta herramienta SOLO intenta lanzar Restaurar sistema (punto de restauracion).
echo NO reconstruye claves ausentes desde otra computadora.
echo NO restaura archivos ni cambia configuracion sin tu eleccion posterior.
echo.
set "GO="
set /p "GO=Escribe RESTAURAR para abrir el asistente de Restaurar sistema: "
if /I not "%GO%"=="RESTAURAR" (
 echo Cancelado. No se ejecuto reparacion.
 exit /b 1
)
if exist "X:\Windows\System32\rstrui.exe" (
 echo Iniciando Restaurar sistema...
 X:\Windows\System32\rstrui.exe /offline:%WIN%\Windows
) else (
 echo WinPE no incluye rstrui.exe. Abre las opciones avanzadas.
 echo Ruta: Reparar mi PC - Solucionar problemas - Opciones avanzadas - Restaurar sistema.
)
echo.
echo Si no hay puntos de restauracion, NO improvises reemplazos de registro.
echo Si el asistente modifica Windows, conservar el registro anterior
echo NO equivale a revertir todos los archivos de Windows.
exit /b 0
