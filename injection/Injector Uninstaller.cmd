@echo off
mode con: cols=85 lines=45
setlocal EnableExtensions EnableDelayedExpansion
title Rufus Windows Injector v0.79 [Uninstaller]
color 0F

:: ===================================================================
::                   _____ _____ __    _____ __    __
::                  |__   |  |  |  |  |  _  |  |  |  |
::                  |   __|  |  |  |__|     |  |__|  |
::                  |_____|_____|_____|__|__|_____|__|
::
:: PROJECT: Rufus Windows Injector
:: VERSION: v0.79 by Zulali 12/12/2026
:: ===================================================================

:: Auto-elevate to Administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

for /f %%A in ('"prompt $H &echo on &for %%B in (1) do rem"') do set "BS=%%A"

call :HEADER
echo.
echo   Removing Rufus Windows Injector...

if not exist "%~dp0Wizard\Engine.ps1" (
    echo   Engine.ps1 not found in "%~dp0Wizard".
    echo.
    echo ===================================================================
    <nul set /p "=%BS%  Press any key to exit . . . "
    call :READ_KEY
    echo.
    exit /b 1
)

set "INSTALLED_STATE=0"
for /f "delims=" %%A in ('powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Wizard\Engine.ps1" -Action Uninstall') do (
    if "%%A"=="NOT_INSTALLED" set "INSTALLED_STATE=1"
    if "%%A"=="UNINSTALLATION_COMPLETED" set "INSTALLED_STATE=2"
)
set "PS_EXIT=%errorlevel%"

if %PS_EXIT% neq 0 (
    echo   PowerShell failed with exit code %PS_EXIT%.
    echo.
    echo ===================================================================
    <nul set /p "=%BS%  Press any key to exit . . . "
    call :READ_KEY
    echo.
    exit /b %PS_EXIT%
)

if "%INSTALLED_STATE%"=="1" (
    echo   Rufus Windows Injector is not installed.
    echo.
    echo ===================================================================
    <nul set /p "=%BS%  Press any key to exit . . . "
    call :READ_KEY
    echo.
    exit /b 0
)

echo   Uninstallation sequence completed.
echo.
echo   Note: Your Rufus bootable Windows USB drive has been restored.
echo.
echo ===================================================================
<nul set /p "=%BS%  Press any key to exit . . . "
call :READ_KEY
echo.
exit /b 0

:: ----------------------------------------------------------------------------
:: SUBROUTINES
:: ----------------------------------------------------------------------------

:HEADER
echo ===================================================================
echo                   _____ _____ __    _____ __    __
echo                  ^|__   ^|  ^|  ^|  ^|  ^|  _  ^|  ^|  ^|  ^|
echo                  ^|   __^|  ^|  ^|  ^|__^|     ^|  ^|__^|  ^|
echo                  ^|_____^|_____^|_____^|__^|__^|_____^|__^|
echo.
echo          Rufus Windows Injector v0.79 by Zulali 12/12/2026
echo.
echo ===================================================================
echo                       INJECTOR UNINSTALLATION
echo ===================================================================
exit /b

:READ_KEY
set "KEY="
for /f "usebackq delims=" %%K in (`powershell.exe -NoProfile -Command "$ign=@(16,160,161,17,162,163,18,164,165); do { $k=[System.Console]::ReadKey($true) } while ($ign -contains [int]$k.Key); if ($k.Key -eq 27) { 'ESC' } else { $k.KeyChar }" 2^>nul`) do (
    set "KEY=%%K"
)
exit /b
