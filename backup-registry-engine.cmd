@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Windows Recovery Toolkit - WinPE Menu
echo =============================================
echo Windows Recovery Toolkit - MENU v2026.12.13.8
echo =============================================
echo 1 - AMD GPIO audit (READ ONLY)
echo 2 - Registry backup and verification
echo 3 - Exit
echo 4 - REMOVE AMD GPIO 2.2.0.137 (BACKUP ON F: + CONFIRM)
echo 5 - COPY previous GPIO backups and DISM logs D: to F: (SAFE)
echo 6 - HIREN PE audit: registry, AMD GPIO, NTFS (READ ONLY)
echo.
set "OPT="
set /p "OPT=Choose 1, 2, 3, 4, 5 or 6: "
if "%OPT%"=="1" goto gpio
if "%OPT%"=="2" goto backup
if "%OPT%"=="3" goto done
if "%OPT%"=="4" goto removegpio
if "%OPT%"=="5" goto copygpio
if "%OPT%"=="6" goto hirenaudit
echo Invalid option. No changes made.
exit /b 1

:gpio
set "FILE=amd-gpio-audit.cmd"
set "LABEL=AMD GPIO audit"
goto download

:backup
set "FILE=backup-registry-core.cmd"
set "LABEL=Registry backup"
goto download

:removegpio
set "FILE=remove-amd-gpio-137.cmd"
set "LABEL=AMD GPIO 2.2.0.137 targeted removal"
goto download

:copygpio
set "FILE=move-gpio-backup-to-f.cmd"
set "LABEL=Copy previous GPIO backup D to F"
goto download

:hirenaudit
set "FILE=hirens-audit.cmd"
set "LABEL=Hiren offline Windows audit"
goto download

:download
set "WIN="
for %%D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do (
 if not defined WIN if exist "%%D:\Windows\System32\curl.exe" if exist "%%D:\Windows\System32\config\SOFTWARE" set "WIN=%%D:"
)
if not defined WIN (
 echo ERROR: Offline Windows installation with curl.exe not found.
 exit /b 2
)
set "RUNNER=%SystemDrive%\wrt_selected.cmd"
set "URL=https://raw.githubusercontent.com/AguedoMeza/windows-recovery-toolkit/main/%FILE%?refresh=%RANDOM%%RANDOM%"
if exist "%RUNNER%" del "%RUNNER%" >nul 2>&1
echo Downloading latest %LABEL%...
"%WIN%\Windows\System32\curl.exe" -fLSs --retry 2 -H "Cache-Control: no-cache" "%URL%" -o "%RUNNER%"
if errorlevel 1 goto fail
if not exist "%RUNNER%" goto fail
for %%F in ("%RUNNER%") do if %%~zF LSS 1000 goto fail
echo Running downloaded %LABEL%:
call "%RUNNER%"
set "RC=%ERRORLEVEL%"
echo Tool exit code: %RC%
exit /b %RC%

:fail
echo ERROR: Could not download or validate latest script. Nothing executed.
exit /b 3

:done
echo No action taken.
exit /b 0
