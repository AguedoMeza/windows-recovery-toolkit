@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT - Restauracion de emergencia del registro
echo ======================================================
echo WRT - ROLLBACK SOLO DEL REGISTRO (EMERGENCIA)
echo ======================================================
echo ADVERTENCIA: esta operacion SOBREESCRIBE archivos de registro.
echo Solo usar desde USB WinPE, NUNCA desde Windows iniciado.
echo NO revierte CHKDSK, archivos del sistema, drivers ni NTFS.
echo Restaurar hives viejos puede empeorar una instalacion.
echo Usar exclusivamente bajo supervision tras analizar diagnostico.
echo.
set "WIN="
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
 if not defined WIN if exist "%%D:\Windows\System32\config\SOFTWARE" if exist "%%D:\Windows\System32\ntoskrnl.exe" set "WIN=%%D:"
)
if not defined WIN (
 echo ERROR: no se encontro Windows.
 exit /b 2
)
set "DRV="
set /p "DRV=Letra de unidad del respaldo verificado: "
set "DRV=%DRV:~0,1%"
set "BACK=%DRV%:\WRT_REGISTRY_BACKUP"
if not exist "%BACK%\BACKUP_INFO.txt" (
 echo ERROR: respaldo no encontrado.
 exit /b 3
)
echo Verificando respaldo...
for %%F in (SOFTWARE SYSTEM SAM SECURITY DEFAULT) do (
 if not exist "%BACK%\%%F" (
  echo ERROR: falta %%F. No se cambiara nada.
  exit /b 4
 )
)
if not exist "%BACK%\VERIFIED.OK" (
 echo ERROR: no se puede confirmar respaldo verificado.
 echo No se cambiara nada.
 exit /b 5
)
echo.
echo Windows destino: %WIN%\Windows
echo Copias origen: %BACK%
echo Se reemplazaran cinco hives con datos del respaldo.
echo Al hacerlo tambien podrian cambiar cuentas, software y servicios.
echo.
set "CONF="
set /p "CONF=Escribe RESTAURAR-REGISTRO para autorizar: "
if /I not "%CONF%"=="RESTAURAR-REGISTRO" (
 echo Cancelado. No hubo cambios.
 exit /b 1
)
echo.
echo IMPORTANTE: verifica que el origen y la unidad de Windows coincidan.
echo Cualquier error en medio de la copia podria impedir el arranque.
set "FINAL="
set /p "FINAL=Escribe ACEPTO-EL-RIESGO para comenzar la sobrescritura: "
if /I not "%FINAL%"=="ACEPTO-EL-RIESGO" (
 echo Cancelado.
 exit /b 1
)
set "TARGET=%WIN%\Windows\System32\config"
for %%F in (SOFTWARE SYSTEM SAM SECURITY DEFAULT) do (
 echo Restaurando %%F...
 copy /b /y "%BACK%\%%F" "%TARGET%\%%F" >nul
 if errorlevel 1 (
  echo FALLO de escritura en %%F. DETENER. No reiniciar normalmente.
  exit /b 6
 )
 fc /b "%BACK%\%%F" "%TARGET%\%%F" >nul
 if errorlevel 1 (
  echo FALLO de verificacion en %%F. DETENER. No reiniciar normalmente.
  exit /b 7
 )
)
echo.
echo REGISTRO RESTAURADO. No significa que el sistema este recuperado.
echo IMPORTANTE: transacciones LOG1/LOG2 no fueron revertidas.
echo Este rollback es limitado y puede no recuperar el arranque.
echo Revisa con un tecnico antes de arrancar si hubo errores.
exit /b 0
