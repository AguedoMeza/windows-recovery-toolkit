@echo off
setlocal EnableExtensions DisableDelayedExpansion
title WRT - Copy AMD GPIO backups D to F
echo ================================================
echo WRT GPIO BACKUP TRANSFER v1 - COPY ONLY
echo Source: D:\WRT_GPIO_ROLLBACK
echo Target: F:\WRT_GPIO_ROLLBACK
echo ================================================
if not exist "D:\WRT_GPIO_ROLLBACK\removal-result.txt" goto missing
if not exist "F:\" goto missingusb
if exist "F:\Windows\System32\config\SYSTEM" goto missingusb
if not exist "F:\WRT_GPIO_ROLLBACK" md "F:\WRT_GPIO_ROLLBACK"
if not exist "F:\WRT_GPIO_ROLLBACK" goto fail
echo Write test > "F:\WRT_GPIO_ROLLBACK\wrt-write-test.tmp"
if not exist "F:\WRT_GPIO_ROLLBACK\wrt-write-test.tmp" goto fail
del "F:\WRT_GPIO_ROLLBACK\wrt-write-test.tmp" >nul 2>&1
echo Copying previous backups and DISM logs. Existing D: files will not be deleted.
xcopy "D:\WRT_GPIO_ROLLBACK\*" "F:\WRT_GPIO_ROLLBACK\" /e /h /k /y /i
if errorlevel 1 goto fail
if not exist "F:\WRT_GPIO_ROLLBACK\removal-result.txt" goto fail
if not exist "F:\WRT_GPIO_ROLLBACK\dism-remove.log" goto fail
if not exist "D:\WRT_GPIO_ROLLBACK\SYSTEM.before-gpio-removal" goto skiphive
if not exist "F:\WRT_GPIO_ROLLBACK\SYSTEM.before-gpio-removal" goto fail
set "FC=C:\Windows\System32\fc.exe"
if not exist "%FC%" goto nofc
"%FC%" /b "D:\WRT_GPIO_ROLLBACK\SYSTEM.before-gpio-removal" "F:\WRT_GPIO_ROLLBACK\SYSTEM.before-gpio-removal" >nul 2>&1
if errorlevel 1 goto fail
:noFC
:skiphive
echo.
echo COPY COMPLETED. Source on D: remains unchanged.
echo DISM removal FAILED earlier (87); this does not retry it.
echo Examine F:\WRT_GPIO_ROLLBACK\dism-remove.log.
exit /b 0
:missing
echo ERROR: No previous removal-result.txt found on D:. No files copied.
exit /b 2
:missingusb
echo ERROR: Second USB F: not detected. No files copied.
exit /b 3
:fail
echo ERROR: Copy or validation failed. Check free space and USB letters.
echo Original D: backup remains untouched.
exit /b 4
