@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT - AMD GPIO Offline Audit - READ ONLY
echo =====================================================
echo WRT AMD GPIO audit v3 - Beelink SER8 8845HS
echo READ ONLY: no drivers will be removed or installed.
echo =====================================================
set "WIN="
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
 if not defined WIN if exist "%%D:\Windows\System32\config\SOFTWARE" if exist "%%D:\Windows\System32\drivers\amdgpio2.sys" set "WIN=%%D:"
)
if not defined WIN (
 echo Windows with amdgpio2.sys was not found automatically.
 echo Confirm the Windows drive letter and run manually if needed.
 exit /b 2
)
set "REPORT=X:\wrt_amd_gpio.txt"
echo WRT AMD GPIO audit v3 > "%REPORT%"
echo Date: %DATE% %TIME% >> "%REPORT%"
echo Offline Windows: %WIN% >> "%REPORT%"
echo. >> "%REPORT%"
echo === AMD GPIO driver binary === >> "%REPORT%"
dir /a "%WIN%\Windows\System32\drivers\amdgpio2.sys" >> "%REPORT%" 2>&1
echo. >> "%REPORT%"
echo === AMD GPIO DriverStore INF folders === >> "%REPORT%"
dir /a /b "%WIN%\Windows\System32\DriverStore\FileRepository\amdgpio2.inf_*" >> "%REPORT%" 2>&1
echo. >> "%REPORT%"
echo === DriverVer lines and INF metadata from matching folders === >> "%REPORT%"
for /d %%G in ("%WIN%\Windows\System32\DriverStore\FileRepository\amdgpio2.inf_*") do (
 echo Folder: %%~fG >> "%REPORT%"
 if exist "%%~fG\amdgpio2.inf" type "%%~fG\amdgpio2.inf" >> "%REPORT%" 2>&1
)
echo. >> "%REPORT%"
echo === BINARY COMPARISON: live system32 vs stored versions === >> "%REPORT%"
set "FC=%WIN%\Windows\System32\fc.exe"
if not exist "%FC%" (
 echo Comparison unavailable: fc.exe is missing. >> "%REPORT%"
) else (
 for /d %%G in ("%WIN%\Windows\System32\DriverStore\FileRepository\amdgpio2.inf_*") do (
  if exist "%%~fG\amdgpio2.sys" call :COMPARE "%%~fG\amdgpio2.sys" "%%~nxG"
 )
)
echo. >> "%REPORT%"
echo === PUBLISHED OEM INF PACKAGES (NOT AUTOMATICALLY ACTIVE) === >> "%REPORT%"
set "FINDSTR=%WIN%\Windows\System32\findstr.exe"
if not exist "%FINDSTR%" (
 echo Windows findstr.exe unavailable; cannot inspect published INF files. >> "%REPORT%"
) else (
 for %%G in ("%WIN%\Windows\INF\oem*.inf") do (
  "%FINDSTR%" /i /c:"amdgpio2.sys" /c:"AMD GPIO" /c:"amdgpio2.inf" "%%~fG" >nul 2>&1
  if not errorlevel 1 (
   echo MATCHING OEM INF: %%~nxG >> "%REPORT%"
   "%FINDSTR%" /i /b /c:"DriverVer" /c:"Provider" /c:"CatalogFile" "%%~fG" >> "%REPORT%" 2>&1
  )
 )
)
echo. >> "%REPORT%"
echo === OFFLINE SYSTEM REGISTRY FROM TEMPORARY COPY === >> "%REPORT%"
echo The installed SYSTEM hive is copied to X: before loading. >> "%REPORT%"
set "HIVE=X:\wrt_gpio_system_copy.hiv"
if exist "%HIVE%" del "%HIVE%" >nul 2>&1
copy /b "%WIN%\Windows\System32\config\SYSTEM" "%HIVE%" >nul 2>&1
if errorlevel 1 (
 echo ERROR: Could not copy SYSTEM hive. Original unchanged. >> "%REPORT%"
 goto afterhive
)
reg query HKLM\WRT_GPIO_AUDIT >nul 2>&1
if not errorlevel 1 (
 echo ERROR: Temporary audit mount already exists; aborting hive inspection to avoid touching it. >> "%REPORT%"
 goto afterhive
)
reg load HKLM\WRT_GPIO_AUDIT "%HIVE%" >> "%REPORT%" 2>&1
if errorlevel 1 (
 echo ERROR: Cannot load copied hive; no offline registry data collected. >> "%REPORT%"
 goto afterhive
)
echo -- SELECT current control set -- >> "%REPORT%"
reg query HKLM\WRT_GPIO_AUDIT\Select >> "%REPORT%" 2>&1
for %%S in (001 002 003 004 005) do call :CONTROLSET %%S
reg unload HKLM\WRT_GPIO_AUDIT >> "%REPORT%" 2>&1
:afterhive
echo. >> "%REPORT%"
echo === INTERPRETATION === >> "%REPORT%"
echo OEM INF presence is not proof of device binding. >> "%REPORT%"
echo The service ImagePath and device Enum Driver/Service values are clues, not proof of loaded in-memory binary. >> "%REPORT%"
echo No drivers, installed hives, or boot settings have been changed by this script. >> "%REPORT%"
echo. >> "%REPORT%"
echo === END === >> "%REPORT%"
echo.
echo Report saved at %REPORT%
echo IMPORTANT: X: is temporary. Copy report to installer USB before shutdown.
echo Example if USB is D: copy X:\wrt_amd_gpio.txt D:\wrt_amd_gpio.txt
echo.
echo Do not remove any driver until its INF and version are verified.
exit /b 0

:COMPARE
echo Comparing system32 to %~2... 
echo Folder: %~2 >> "%REPORT%"
"%FC%" /b "%WIN%\Windows\System32\drivers\amdgpio2.sys" "%~1" >nul 2>&1
if errorlevel 2 (
 echo RESULT: ERROR or inaccessible binary >> "%REPORT%"
 echo Comparison could not be completed.
 exit /b 2
)
if errorlevel 1 (
 echo RESULT: DIFFERENT binaries >> "%REPORT%"
 echo Different.
 exit /b 1
)
echo RESULT: BYTE-FOR-BYTE MATCH >> "%REPORT%"
echo Exact match.
exit /b 0

:CONTROLSET
reg query HKLM\WRT_GPIO_AUDIT\ControlSet%~1\Services\amdgpio2 >nul 2>&1
if errorlevel 1 exit /b 0
echo -- ControlSet%~1 service settings -- >> "%REPORT%"
reg query HKLM\WRT_GPIO_AUDIT\ControlSet%~1\Services\amdgpio2 /s >> "%REPORT%" 2>&1
for %%I in (GPIO0010 AMD0030 AMDI0030 AMDI0031) do (
 reg query HKLM\WRT_GPIO_AUDIT\ControlSet%~1\Enum\ACPI\%%I >nul 2>&1
 if not errorlevel 1 (
  echo -- ControlSet%~1 ACPI %%I device binding -- >> "%REPORT%"
  reg query HKLM\WRT_GPIO_AUDIT\ControlSet%~1\Enum\ACPI\%%I /s >> "%REPORT%" 2>&1
 )
)
exit /b 0
