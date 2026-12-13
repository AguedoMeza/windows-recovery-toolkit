@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT - Remove AMD GPIO 2.2.0.137 with USB backup
echo =====================================================
echo WRT AMD GPIO targeted removal v2 - HIGH RISK
echo TARGET: oem113.inf / AMD GPIO 2.2.0.137 ONLY
echo NO automatic registry edits or direct SYS deletion.
echo =====================================================
echo WARNING: Driver removal may make Windows unbootable.
echo Existing NTFS problems also remain unresolved.
echo.
set "WIN=C:"
set "USB=F:"
set "PKG=amdgpio2.inf_amd64_487ee5525dcee517"
set "OLD=amdgpio2.inf_amd64_573c186b1abc7b65"
set "REPO=%WIN%\Windows\System32\DriverStore\FileRepository"
set "BACK=%USB%\WRT_GPIO_ROLLBACK"
set "LOG=%BACK%\removal-result.txt"
set "FC=%WIN%\Windows\System32\fc.exe"
if not exist "%WIN%\Windows\System32\config\SYSTEM" goto badwindows
if not exist "%WIN%\Windows\INF\oem113.inf" goto badtarget
if not exist "%WIN%\Windows\INF\oem21.inf" goto badold
if not exist "%REPO%\%PKG%\amdgpio2.inf" goto badtarget
if not exist "%REPO%\%PKG%\amdgpio2.sys" goto badtarget
if not exist "%REPO%\%OLD%\amdgpio2.inf" goto badold
if not exist "%REPO%\%OLD%\amdgpio2.sys" goto badold
if not exist "D:\sources\boot.wim" goto badusb
if not exist "%USB%\" goto badusb
if exist "%USB%\Windows\System32\config\SYSTEM" goto badusb
if not exist "%FC%" goto badwindows
"%FC%" /b "%WIN%\Windows\INF\oem113.inf" "%REPO%\%PKG%\amdgpio2.inf" >nul 2>&1
if errorlevel 1 goto badtarget
"%FC%" /b "%WIN%\Windows\INF\oem21.inf" "%REPO%\%OLD%\amdgpio2.inf" >nul 2>&1
if errorlevel 1 goto badold
"%WIN%\Windows\System32\findstr.exe" /i /c:"2.2.0.137" "%WIN%\Windows\INF\oem113.inf" >nul 2>&1
if errorlevel 1 goto badtarget
"%WIN%\Windows\System32\findstr.exe" /i /c:"2.2.0.133" "%WIN%\Windows\INF\oem21.inf" >nul 2>&1
if errorlevel 1 goto badold
echo All target and fallback INF versions verified.
echo.
echo USB destination: %BACK%
if not exist "%BACK%" md "%BACK%"
if not exist "%BACK%" goto badusb
echo Backup write test > "%BACK%\write-test.txt"
if not exist "%BACK%\write-test.txt" goto badusb
del "%BACK%\write-test.txt" >nul 2>&1
if not exist "%BACK%\old-2.2.0.133" md "%BACK%\old-2.2.0.133"
if not exist "%BACK%\bad-2.2.0.137" md "%BACK%\bad-2.2.0.137"
echo Backing up SYSTEM hive (offline)...
copy /b /y "%WIN%\Windows\System32\config\SYSTEM" "%BACK%\SYSTEM.before-gpio-removal" >nul
if errorlevel 1 goto backupfail
echo Backing up published INF files...
copy /b /y "%WIN%\Windows\INF\oem113.inf" "%BACK%\oem113.inf" >nul
if errorlevel 1 goto backupfail
copy /b /y "%WIN%\Windows\INF\oem21.inf" "%BACK%\oem21.inf" >nul
if errorlevel 1 goto backupfail
echo Backing up AMD GPIO packages...
xcopy "%REPO%\%PKG%\*" "%BACK%\bad-2.2.0.137\" /e /h /k /y /i >nul
if errorlevel 1 goto backupfail
xcopy "%REPO%\%OLD%\*" "%BACK%\old-2.2.0.133\" /e /h /k /y /i >nul
if errorlevel 1 goto backupfail
echo Verifying backed-up files...
"%FC%" /b "%WIN%\Windows\System32\config\SYSTEM" "%BACK%\SYSTEM.before-gpio-removal" >nul 2>&1
if errorlevel 1 goto backupfail
"%FC%" /b "%WIN%\Windows\INF\oem113.inf" "%BACK%\oem113.inf" >nul 2>&1
if errorlevel 1 goto backupfail
"%FC%" /b "%WIN%\Windows\INF\oem21.inf" "%BACK%\oem21.inf" >nul 2>&1
if errorlevel 1 goto backupfail
"%FC%" /b "%REPO%\%PKG%\amdgpio2.sys" "%BACK%\bad-2.2.0.137\amdgpio2.sys" >nul 2>&1
if errorlevel 1 goto backupfail
"%FC%" /b "%REPO%\%OLD%\amdgpio2.sys" "%BACK%\old-2.2.0.133\amdgpio2.sys" >nul 2>&1
if errorlevel 1 goto backupfail
if not exist "%BACK%\bad-2.2.0.137\amdgpio2.cat" goto backupfail
if not exist "%BACK%\old-2.2.0.133\amdgpio2.cat" goto backupfail
echo Backups verified at %BACK%
echo.
echo The next step attempts to REMOVE oem113.inf from offline C:.
echo This does NOT automatically install or bind oem21.inf.
echo DISM previously returned error 87, so this may fail.
echo If it fails, script will NOT edit registry or delete SYS files.
echo.
set "CONFIRM="
set /p "CONFIRM=To attempt removal type ELIMINAR exactly: "
if not "%CONFIRM%"=="ELIMINAR" goto cancelled
echo === Removing only oem113.inf ===
echo Target oem113.inf version 2.2.0.137; fallback oem21.inf available. > "%LOG%"
dism /Image:%WIN%\ /Remove-Driver /Driver:oem113.inf /LogPath:"%BACK%\dism-remove.log"
set "RC=%ERRORLEVEL%"
echo DISM exit code: %RC% >> "%LOG%"
if not "%RC%"=="0" goto dismfailed
echo DISM reported SUCCESS. >> "%LOG%"
echo DISM reported success. Do not assume old driver was rebound.
echo Retain USB backup; boot Windows and verify Device Manager.
exit /b 0

:dismfailed
echo DISM FAILED with exit code %RC%.
echo Registry was not manually changed; no driver file manually deleted.
echo See %LOG% and dism-remove.log on USB.
exit /b %RC%

:cancelled
echo Cancelled. Only USB backups created. No offline driver changes.
exit /b 0

:backupfail
echo ERROR: Backup incomplete or unverifiable. NO REMOVAL ATTEMPTED.
exit /b 10

:badwindows
echo ERROR: Expected Windows installation not found on C:. NO CHANGES.
exit /b 11

:badtarget
echo ERROR: Exact oem113.inf 2.2.0.137 identity not verified. NO CHANGES.
exit /b 12

:badold
echo ERROR: Verified alternate oem21.inf 2.2.0.133 not present. NO CHANGES.
exit /b 13

:badusb
echo ERROR: F: backup USB not found/not writable, or installer D: unavailable. NO CHANGES.
exit /b 14
