@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT - Latest Registry Backup Bootstrap
echo WRT BACKUP LAUNCHER v2026.12.13.3
echo This launcher requests a fresh engine from the public repository.
echo.
set "WIN="
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
 if not defined WIN if exist "%%D:\Windows\System32\curl.exe" if exist "%%D:\Windows\System32\config\SOFTWARE" set "WIN=%%D:"
)
if not defined WIN (
 echo ERROR: Offline Windows or curl.exe not found. Cannot update.
 exit /b 2
)
set "ENGINE=%SystemDrive%\wrt_engine_latest.cmd"
set "URL=https://raw.githubusercontent.com/AguedoMeza/windows-recovery-toolkit/main/backup-registry-engine.cmd?refresh=%RANDOM%%RANDOM%"
if exist "%ENGINE%" del "%ENGINE%" >nul 2>&1
echo Downloading latest engine...
"%WIN%\Windows\System32\curl.exe" -fLSs --retry 2 -H "Cache-Control: no-cache" "%URL%" -o "%ENGINE%"
if errorlevel 1 (
 echo ERROR: Download failed. Stopped without executing a cached engine.
 exit /b 3
)
if not exist "%ENGINE%" (
 echo ERROR: Engine file not found.
 exit /b 4
)
for %%F in ("%ENGINE%") do if %%~zF LSS 4000 goto badengine

echo Running downloaded engine:
call "%ENGINE%"
set "RESULT=%ERRORLEVEL%"
echo Engine exit code: %RESULT%
exit /b %RESULT%

:badengine
echo ERROR: Downloaded engine too small or invalid. No execution.
exit /b 5
