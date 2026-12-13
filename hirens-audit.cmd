@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT Hiren - offline registry diagnostics
echo ============================================
echo WRT Hiren Offline Registry Audit v1
echo READ ONLY on the installed Windows.
echo ============================================
set "WIN="
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
 if not defined WIN if exist "%%D:\Windows\System32\config\SOFTWARE" if exist "%%D:\Windows\System32\config\SYSTEM" if exist "%%D:\Windows\INF\oem113.inf" set "WIN=%%D:"
)
if not defined WIN (
 echo Cannot uniquely identify this Beelink Windows volume using oem113.inf.
 echo No registry mounted and no Windows data changed.
 exit /b 2
)
set "R=X:\WRT_HIREN_AUDIT.txt"
set "S=X:\wrt_hiren_sys.hiv"
set "W=X:\wrt_hiren_soft.hiv"
echo WRT Hiren Offline Registry Audit v1 > "%R%"
echo Date: %DATE% %TIME% >> "%R%"
echo Offline Windows: %WIN% >> "%R%"
echo Hiren's running from: %SystemRoot% >> "%R%"
echo. >> "%R%"
echo === TARGET AMD GPIO INF === >> "%R%"
findstr /i /c:"DriverVer" "%WIN%\Windows\INF\oem113.inf" >> "%R%" 2>&1
echo. >> "%R%"
echo === READ ONLY CHKDSK (NO /F OR /R) === >> "%R%"
chkdsk %WIN% >> "%R%" 2>&1
echo. >> "%R%"
echo === TEMPORARY COPIES OF OFFLINE HIVES === >> "%R%"
reg query HKLM\WRT_HIREN_SYS >nul 2>&1
if not errorlevel 1 goto occupied
reg query HKLM\WRT_HIREN_SOFT >nul 2>&1
if not errorlevel 1 goto occupied
copy /b /y "%WIN%\Windows\System32\config\SYSTEM" "%S%" >nul
if errorlevel 1 goto copyfail
copy /b /y "%WIN%\Windows\System32\config\SOFTWARE" "%W%" >nul
if errorlevel 1 goto copyfail
reg load HKLM\WRT_HIREN_SYS "%S%" >> "%R%" 2>&1
if errorlevel 1 goto sysfail
reg load HKLM\WRT_HIREN_SOFT "%W%" >> "%R%" 2>&1
if errorlevel 1 goto softfail
echo -- SOFTWARE CurrentVersion -- >> "%R%"
reg query "HKLM\WRT_HIREN_SOFT\Microsoft\Windows NT\CurrentVersion" /v SystemRoot >> "%R%" 2>&1
reg query "HKLM\WRT_HIREN_SOFT\Microsoft\Windows NT\CurrentVersion" /v CurrentMajorVersionNumber >> "%R%" 2>&1
reg query "HKLM\WRT_HIREN_SOFT\Microsoft\Windows NT\CurrentVersion" /v CurrentBuildNumber >> "%R%" 2>&1
echo -- SYSTEM Select -- >> "%R%"
reg query HKLM\WRT_HIREN_SYS\Select >> "%R%" 2>&1
echo -- SYSTEM ControlSet001 Service -- >> "%R%"
reg query HKLM\WRT_HIREN_SYS\ControlSet001\Services\amdgpio2 /v ImagePath >> "%R%" 2>&1
echo -- SYSTEM ControlSet001 device -- >> "%R%"
reg query HKLM\WRT_HIREN_SYS\ControlSet001\Enum\ACPI\AMDI0030\0 /v Driver >> "%R%" 2>&1
reg query HKLM\WRT_HIREN_SYS\ControlSet001\Enum\ACPI\AMDI0030\0 /v Service >> "%R%" 2>&1
reg unload HKLM\WRT_HIREN_SOFT >> "%R%" 2>&1
reg unload HKLM\WRT_HIREN_SYS >> "%R%" 2>&1
goto done
:softfail
echo ERROR: Could not load SOFTWARE copy. >> "%R%"
reg unload HKLM\WRT_HIREN_SYS >> "%R%" 2>&1
goto done
:sysfail
echo ERROR: Could not load SYSTEM copy. >> "%R%"
goto done
:copyfail
echo ERROR: Could not copy both hives to temporary X: drive. >> "%R%"
goto done
:occupied
echo ERROR: Temporary hive mount key already exists; no changes made. >> "%R%"
:done
echo. >> "%R%"
echo === END (NO CHANGES TO INSTALLED WINDOWS) === >> "%R%"
echo Report ready: %R%
echo Use Notepad to view the report; X: is temporary.
echo Do NOT use chkdsk /f or registry edits yet.
exit /b 0
