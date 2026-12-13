@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT - Preflight WinPE
set "WIN="
set "OUT=%SystemDrive%\wrt_preflight.txt"
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
  if not defined WIN if exist "%%D:\Windows\System32\config\SOFTWARE" if exist "%%D:\Windows\System32\ntoskrnl.exe" set "WIN=%%D:"
)
if not defined WIN (
 echo ERROR: Windows installation not found.
 exit /b 2
)
> "%OUT%" echo Windows Recovery Toolkit - Preflight
>> "%OUT%" echo Date: %DATE% %TIME%
>> "%OUT%" echo Offline Windows: %WIN%
>> "%OUT%" echo.
>> "%OUT%" echo === BitLocker ===
manage-bde -status %WIN% >> "%OUT%" 2>&1
>> "%OUT%" echo.
>> "%OUT%" echo === Registry files ===
dir /a "%WIN%\Windows\System32\config\SOFTWARE*" >> "%OUT%" 2>&1
dir /a "%WIN%\Windows\System32\config\SYSTEM*" >> "%OUT%" 2>&1
>> "%OUT%" echo.
>> "%OUT%" echo === RegBack ===
dir /a "%WIN%\Windows\System32\config\RegBack" >> "%OUT%" 2>&1
>> "%OUT%" echo.
>> "%OUT%" echo === SafeBoot flag ===
bcdedit /enum {default} >> "%OUT%" 2>&1
>> "%OUT%" echo.
>> "%OUT%" echo === Completed ===
echo Windows detected: %WIN%
echo Report: %OUT%
echo No repairs or registry hive loads performed.
echo WARNING: X: is temporary. Copy report to external drive before shutdown.
endlocal
