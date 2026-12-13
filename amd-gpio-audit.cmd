@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT - AMD GPIO Offline Audit - READ ONLY
echo =====================================================
echo WRT AMD GPIO audit v2 - Beelink SER8 8845HS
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
echo WRT AMD GPIO audit v2 > "%REPORT%"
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
echo === Offline third-party driver listing (DISM may fail with bad registry) === >> "%REPORT%"
dism /image:%WIN%\ /get-drivers /format:table >> "%REPORT%" 2>&1
echo. >> "%REPORT%"
echo === Windows\INF published packages matching AMD GPIO; human review needed === >> "%REPORT%"
echo Use the offline DISM driver listing above to find Published Name oemNN.inf. >> "%REPORT%"
echo Do not assume an oem number from another PC. >> "%REPORT%"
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
