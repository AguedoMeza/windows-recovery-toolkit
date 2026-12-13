@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT - Backup offline registry v2026.12.13.2 (NO RESTORE)
set "WIN="
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
 if not defined WIN if exist "%%D:\Windows\System32\config\SOFTWARE" if exist "%%D:\Windows\System32\ntoskrnl.exe" set "WIN=%%D:"
)
if not defined WIN (
 echo ERROR: Windows not found.
 exit /b 2
)
echo WRT BACKUP ENGINE v2026.12.13.2
echo WINDOWS SOURCE: %WIN%\Windows
echo This copies offline registry files. It does not repair Windows.
echo Run ONLY after a fresh reboot into WinPE.
echo.
set "DRV="
set /p "DRV=External backup drive LETTER (example F): "
set "DRV=%DRV:~0,1%"
if "%DRV%"=="" exit /b 2
set "VALID="
for %%L in (A B C D E F G H I J K L M N O P Q R S T U V W Y Z) do if /I "%DRV%"=="%%L" set "VALID=1"
if not defined VALID (
 echo ERROR: Enter one drive letter only.
 exit /b 2
)
if /I "%DRV%:"=="%WIN%" (
 echo ERROR: Destination is Windows volume. Backup MUST be external.
 exit /b 2
)
if /I "%DRV%"=="X" (
 echo ERROR: X: is RAM and will be lost at shutdown.
 exit /b 2
)
if not exist "%DRV%:\" (
 echo ERROR: Drive not found.
 exit /b 2
)
if exist "%DRV%:\sources\boot.wim" call :confirmusb
if errorlevel 1 exit /b 2
echo Destination %DRV%: must be a DIFFERENT physical storage device.
echo Check available space: at least 300 MB recommended.
dir "%DRV%:\" | more
echo.
set /p "OK=Type BACKUP to confirm external destination: "
if /I not "%OK%"=="BACKUP" (
 echo Cancelled.
 exit /b 1
)
set "DEST=%DRV%:\WRT_REGISTRY_BACKUP"
if exist "%DEST%\" (
 echo Existing backup directory found. Existing files will NOT be overwritten.
 if not exist "%WIN%\Windows\System32\fc.exe" (
  echo ERROR: verification tool unavailable.
  exit /b 5
 )
 goto completeexisting
)
mkdir "%DEST%" || exit /b 3
set "ERRORS=0"
set "SRC=%WIN%\Windows\System32\config"
if not exist "%WIN%\Windows\System32\fc.exe" (
 echo ERROR: fc.exe not available on installed Windows. Cannot verify.
 exit /b 5
)
echo Backing up registry hives and verifying byte-by-byte...
call :copyverify SOFTWARE
call :copyverify SYSTEM
call :copyverify SAM
call :copyverify SECURITY
call :copyverify DEFAULT
echo Optional registry log files:
for %%F in (SOFTWARE.LOG1 SOFTWARE.LOG2 SYSTEM.LOG1 SYSTEM.LOG2 SAM.LOG1 SAM.LOG2 SECURITY.LOG1 SECURITY.LOG2 DEFAULT.LOG1 DEFAULT.LOG2) do (
 if exist "%SRC%\%%F" call :copyverify %%F
)
echo. > "%DEST%\BACKUP_INFO.txt"
echo Windows source: %WIN% >> "%DEST%\BACKUP_INFO.txt"
echo Backup date: %DATE% %TIME% >> "%DEST%\BACKUP_INFO.txt"
echo Verification failures: %ERRORS% >> "%DEST%\BACKUP_INFO.txt"
echo.
if not "%ERRORS%"=="0" (
 echo BACKUP INCOMPLETE: %ERRORS% failed copies or verifications.
 echo Do not attempt registry repair.
 exit /b 4
)
> "%DEST%\VERIFIED.OK" echo Validated by backup-registry.cmd: %DATE% %TIME%
echo BACKUP COMPLETE AND VERIFIED at %DEST%
echo This is NOT a personal-files backup.
echo Do not run repairs without separately backing up personal files.
exit /b 0

:copyverify
if not exist "%SRC%\%~1" (
 echo MISSING: %~1
 set /a ERRORS+=1 >nul
 exit /b 1
)
copy /b /v "%SRC%\%~1" "%DEST%\%~1" >nul
if errorlevel 1 (
 echo COPY FAILED: %~1
 set /a ERRORS+=1 >nul
 exit /b 1
)
"%WIN%\Windows\System32\fc.exe" /b "%SRC%\%~1" "%DEST%\%~1" >nul
if errorlevel 1 (
 echo VERIFY FAILED: %~1
 set /a ERRORS+=1 >nul
 exit /b 1
)
echo VERIFIED: %~1
exit /b 0

:confirmusb
echo WARNING: Destination is the Windows installer USB.
echo This USB will hold both installer and registry recovery copies.
set "USBOK="
set /p "USBOK=Type USB to accept that risk: "
if /I not "%USBOK%"=="USB" exit /b 1
exit /b 0

:verifyexisting
set "SRC=%WIN%\Windows\System32\config"
set "ERRORS=0"
for %%F in (SOFTWARE SYSTEM SAM SECURITY DEFAULT) do call :verifyfile %%F
for %%F in (SOFTWARE.LOG1 SOFTWARE.LOG2 SYSTEM.LOG1 SYSTEM.LOG2 SAM.LOG1 SAM.LOG2 SECURITY.LOG1 SECURITY.LOG2 DEFAULT.LOG1 DEFAULT.LOG2) do (
 if exist "%SRC%\%%F" call :verifyfile %%F
)
if not "%ERRORS%"=="0" (
 echo INCOMPLETE: %ERRORS% failed or missing files.
 echo Do NOT attempt rollback.
 exit /b 4
)
> "%DEST%\VERIFIED.OK" echo Verified against live offline source at %DATE% %TIME%
echo BACKUP COMPLETE AND VERIFIED at %DEST%
exit /b 0

:verifyfile
if not exist "%DEST%\%~1" (
 echo MISSING BACKUP: %~1
 set /a ERRORS+=1 >nul
 exit /b 1
)
"%WIN%\Windows\System32\fc.exe" /b "%SRC%\%~1" "%DEST%\%~1" >nul
if errorlevel 1 (
 echo VERIFY FAILED: %~1
 set /a ERRORS+=1 >nul
 exit /b 1
)
echo VERIFIED: %~1
exit /b 0

:completeexisting
set "SRC=%WIN%\Windows\System32\config"
set "ERRORS=0"
if exist "%DEST%\VERIFIED.OK" del "%DEST%\VERIFIED.OK"
echo Verifying registry backup and copying only missing LOG files...
for %%F in (SOFTWARE SYSTEM SAM SECURITY DEFAULT) do call :verifyfile %%F
for %%F in (SOFTWARE.LOG1 SOFTWARE.LOG2 SYSTEM.LOG1 SYSTEM.LOG2 SAM.LOG1 SAM.LOG2 SECURITY.LOG1 SECURITY.LOG2 DEFAULT.LOG1 DEFAULT.LOG2) do (
 if exist "%SRC%\%%F" call :missinglog %%F
)
if not "%ERRORS%"=="0" (
 echo INCOMPLETE: %ERRORS% failed or missing files. Do NOT attempt rollback.
 exit /b 4
)
> "%DEST%\BACKUP_INFO.txt" echo Registry backup verified on %DATE% %TIME%
>> "%DEST%\BACKUP_INFO.txt" echo Offline Windows: %WIN%
>> "%DEST%\BACKUP_INFO.txt" echo Verification failures: 0
> "%DEST%\VERIFIED.OK" echo Verified on %DATE% %TIME%
echo BACKUP COMPLETE AND VERIFIED at %DEST%
exit /b 0

:missinglog
if not exist "%DEST%\%~1" (
 echo Copying missing log: %~1
 copy /b /v "%SRC%\%~1" "%DEST%\%~1" >nul
 if errorlevel 1 (
  echo COPY FAILED: %~1
  set /a ERRORS+=1 >nul
  exit /b 1
 )
)
call :verifyfile %~1
exit /b
