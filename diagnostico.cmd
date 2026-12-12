@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Windows Recovery Toolkit - Diagnostic (read-only)
set "WIN="
set "OUT=%SystemDrive%\diagnostico_beelink.txt"
set "REGKEY=HKLM\WRT_DIAG_SOFTWARE"
echo ==================================================
echo Windows Recovery Toolkit - diagnostico no destructivo
echo WinPE / Windows Setup - 2026-12
echo ==================================================
echo.
echo IMPORTANTE: NO subas el reporte a un repositorio publico.
echo Se intentara guardar en %OUT%
echo X: suele ser temporal; copia el reporte a un medio seguro.
echo.
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
 if not defined WIN if exist "%%D:\Windows\System32\config\SOFTWARE" if exist "%%D:\Windows\System32\ntoskrnl.exe" set "WIN=%%D:"
)
if not defined WIN (
 echo ERROR: No se encontro la instalacion de Windows. No se modifico nada.
 exit /b 2
)
echo Instalacion detectada: %WIN%\Windows
echo.
echo Windows Recovery Toolkit - read-only > "%OUT%"
echo Inicio: %DATE% %TIME% >> "%OUT%"
echo Sistema Windows: %WIN% >> "%OUT%"
echo. >> "%OUT%"
echo ===== VOLUMES ===== >> "%OUT%"
(echo list volume) | diskpart >> "%OUT%" 2>&1
echo. >> "%OUT%"
echo ===== BITLOCKER ===== >> "%OUT%"
manage-bde -status %WIN% >> "%OUT%" 2>&1
echo. >> "%OUT%"
echo ===== NTFS ===== >> "%OUT%"
echo CHKDSK omitted: previously tested and repair failed. >> "%OUT%"
echo. >> "%OUT%"
echo ===== REGISTRY FILES ===== >> "%OUT%"
dir /a "%WIN%\Windows\System32\config\SOFTWARE" >> "%OUT%" 2>&1
dir /a "%WIN%\Windows\System32\config\SYSTEM" >> "%OUT%" 2>&1
echo. >> "%OUT%"
echo ===== REGBACK ===== >> "%OUT%"
dir /a "%WIN%\Windows\System32\config\RegBack" >> "%OUT%" 2>&1
echo. >> "%OUT%"
echo ===== BCD ENUM (system default store) ===== >> "%OUT%"
bcdedit /enum all >> "%OUT%" 2>&1
echo. >> "%OUT%"
echo ===== DISM CHECKHEALTH - NO REPAIR ===== >> "%OUT%"
dism /Image:%WIN%\ /Cleanup-Image /CheckHealth >> "%OUT%" 2>&1
echo. >> "%OUT%"
echo ===== OFFLINE SOFTWARE HIVE QUERY ===== >> "%OUT%"
reg query "%REGKEY%" >nul 2>&1
if not errorlevel 1 (
 echo WARNING: %REGKEY% already exists. Skipping hive load for safety. >> "%OUT%"
) else (
 reg load "%REGKEY%" "%WIN%\Windows\System32\config\SOFTWARE" >> "%OUT%" 2>&1
 if errorlevel 1 (
  echo ERROR: Unable to load SOFTWARE hive. >> "%OUT%"
 ) else (
  reg query "%REGKEY%\Microsoft" >> "%OUT%" 2>&1
  reg query "%REGKEY%\Microsoft\Windows NT" >> "%OUT%" 2>&1
  reg query "%REGKEY%\Microsoft\Windows NT\CurrentVersion" >> "%OUT%" 2>&1
  reg unload "%REGKEY%" >> "%OUT%" 2>&1
 )
)
echo. >> "%OUT%"
echo ===== END ===== >> "%OUT%"
echo Fin: %DATE% %TIME% >> "%OUT%"
echo.
echo DIAGNOSTICO FINALIZADO.
echo Reporte: %OUT%
echo.
echo Para verlo: notepad %OUT%
echo No publiques este reporte sin revisar datos sensibles.
endlocal
