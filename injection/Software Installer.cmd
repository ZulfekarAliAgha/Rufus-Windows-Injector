@echo off
mode con: cols=85 lines=45
setlocal EnableExtensions EnableDelayedExpansion
title Rufus Windows Injector v0.79 [Software Installer]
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
set "LOG=C:\Install_Log.txt"
goto MAINMENU

:MAINMENU
call :HEADER
echo   [1] Install Office Only - Microsoft Office Professional Plus 2024
echo.
echo   [2] Install Apps Only - Google Chrome, Acrobat Reader, VLC Player and 7-Zip
echo.
echo   [3] Install Both - Microsoft Office Professional Plus 2024 + Apps
echo.
echo   [4] Install Office + Apps Later - Copy WinGet Installer to Desktop
echo.
echo   [ESC] Exit
echo.
echo   Note: Online web installers and WinGet require an active internet connection.
echo.
echo ===================================================================
call :READ_KEY
if /I "%KEY%"=="ESC" goto END
if "%KEY%"=="1" goto OFFICE
if "%KEY%"=="2" goto APPS
if "%KEY%"=="3" goto ALL
if "%KEY%"=="4" goto COPYEXE
goto MAINMENU

:OFFICE
call :INITLOG
echo SELECTED OPTION: [1] Install Office Only - Microsoft Office Professional Plus 2024 >> "%LOG%"
echo. >> "%LOG%"
echo Applications selected: >> "%LOG%"
echo Microsoft Office Professional Plus 2024 >> "%LOG%"
echo. >> "%LOG%"
call :HEADER
echo   Selected: Microsoft Office Professional Plus 2024
echo.
echo   [1/1] Microsoft Office Professional Plus 2024     Installing...      0%%
echo.
echo   Overall Progress: 0%%
echo.
echo ===================================================================
call "%~dp0Office\Office_Installer.cmd"
set "OFFICE_RESULT=%ERRORLEVEL%"
call :HEADER
echo   Selected: Microsoft Office Professional Plus 2024
echo.
if "%OFFICE_RESULT%"=="0" (
 echo   [1/1] Microsoft Office Professional Plus 2024     Completed        100%%
 echo.
 echo   Overall Progress: 100%%
) else (
 echo   [1/1] Microsoft Office Professional Plus 2024     FAILED - Exit Code %OFFICE_RESULT%
 echo.
 echo   Overall Progress: 0%%
)
goto FINISHED

:APPS
call :INITLOG
echo SELECTED OPTION: [2] Install Apps Only - Google Chrome, Acrobat Reader, VLC Player and 7-Zip >> "%LOG%"
echo. >> "%LOG%"
echo Applications selected: >> "%LOG%"
echo Google Chrome >> "%LOG%"
echo Adobe Acrobat Reader >> "%LOG%"
echo VLC Media Player >> "%LOG%"
echo 7-Zip >> "%LOG%"
echo. >> "%LOG%"
call "%~dp0Apps\Apps_Installer.cmd" APPS
set "APPS_RESULT=%ERRORLEVEL%"
goto FINISHED

:ALL
call :INITLOG
echo SELECTED OPTION: [3] Install Both - Microsoft Office Professional Plus 2024 + Apps >> "%LOG%"
echo. >> "%LOG%"
echo Applications selected: >> "%LOG%"
echo Microsoft Office Professional Plus 2024 >> "%LOG%"
echo Google Chrome >> "%LOG%"
echo Adobe Acrobat Reader >> "%LOG%"
echo VLC Media Player >> "%LOG%"
echo 7-Zip >> "%LOG%"
echo. >> "%LOG%"
call :HEADER
echo   Selected: Microsoft Office Professional Plus 2024 + Apps
echo.
echo   [1/5] Microsoft Office Professional Plus 2024     Installing...      0%%
echo   [2/5] Google Chrome                               Waiting...
echo   [3/5] Adobe Acrobat Reader                        Waiting...
echo   [4/5] VLC Media Player                            Waiting...
echo   [5/5] 7-Zip                                       Waiting...
echo.
echo   Overall Progress: 0%%
echo.
echo ===================================================================
call "%~dp0Office\Office_Installer.cmd"
set "OFFICE_RESULT=%ERRORLEVEL%"
call "%~dp0Apps\Apps_Installer.cmd" COMBINED "%OFFICE_RESULT%"
set "APPS_RESULT=%ERRORLEVEL%"
goto FINISHED

:COPYEXE
call :INITLOG
echo SELECTED OPTION: [4] Install Office + Apps Later - Copy WinGet Installer to Desktop >> "%LOG%"
echo. >> "%LOG%"
echo Copy WinGet Installer.cmd to the Desktop for later use. >> "%LOG%"
echo Install the same Office + Apps later using Windows Package Manager. >> "%LOG%"
echo. >> "%LOG%"
call :HEADER
echo   Selected: Install Office + Apps Later with WinGet
echo.
echo   Copy WinGet Installer.cmd to the Desktop for later use.
echo.
echo   Install the same Office + Apps later using Windows Package Manager.
echo.
set "SOURCE_EXE=%~dp0Apps\WinGet Installer.cmd"
set "DESKTOP="
for /f "usebackq delims=" %%D in (`powershell.exe -NoProfile -Command "[Environment]::GetFolderPath('Desktop')"`) do set "DESKTOP=%%D"
if not exist "%SOURCE_EXE%" (
 echo   FAILED - WinGet Installer.cmd not found.
 echo   FAILED - WinGet Installer.cmd not found. >> "%LOG%"
 goto COPYDONE
)
if not defined DESKTOP (
 echo   FAILED - Windows Desktop folder not found.
 echo   FAILED - Windows Desktop folder not found. >> "%LOG%"
 goto COPYDONE
)
copy /Y "%SOURCE_EXE%" "%DESKTOP%\WinGet Installer.cmd" >nul 2>&1
if "%ERRORLEVEL%"=="0" (
 echo   Completed - WinGet Installer.cmd copied to Desktop.
 echo   Completed - WinGet Installer.cmd copied to Desktop. >> "%LOG%"
) else (
 echo   FAILED - WinGet Installer.cmd could not be copied to Desktop.
 echo   FAILED - WinGet Installer.cmd could not be copied to Desktop. >> "%LOG%"
)
:COPYDONE
echo.
echo ===================================================================
<nul set /p "=%BS%  Press any key to continue . . . "
call :READ_KEY
echo.
goto MAINMENU

:FINISHED
echo.
echo   Installation sequence completed.
echo.
echo   Installation Log: C:\Install_Log.txt
echo.
echo ===================================================================
<nul set /p "=%BS%  Press any key to continue . . . "
call :READ_KEY
echo.
goto MAINMENU

:END
endlocal
exit /b

:: ----------------------------------------------------------------------------
:: SUBROUTINES
:: ----------------------------------------------------------------------------

:HEADER
cls
echo ===================================================================
echo                   _____ _____ __    _____ __    __
echo                  ^|__   ^|  ^|  ^|  ^|  ^|  _  ^|  ^|  ^|  ^|
echo                  ^|   __^|  ^|  ^|  ^|__^|     ^|  ^|__^|  ^|
echo                  ^|_____^|_____^|_____^|__^|__^|_____^|__^|
echo.
echo          Rufus Windows Injector v0.79 by Zulali 12/12/2026
echo.
echo ===================================================================
echo                        SOFTWARE INSTALLATION
echo ===================================================================
echo.
exit /b

:INITLOG
echo =================================================== > "%LOG%"
echo              SOFTWARE INSTALLATION LOG             >> "%LOG%"
echo =================================================== >> "%LOG%"
echo. >> "%LOG%"
echo Installation started: %DATE% - %TIME% >> "%LOG%"
echo. >> "%LOG%"
exit /b

:READ_KEY
set "KEY="
for /f "usebackq delims=" %%K in (`powershell.exe -NoProfile -Command "$ign=@(16,160,161,17,162,163,18,164,165); do { $k=[System.Console]::ReadKey($true) } while ($ign -contains [int]$k.Key); if ($k.Key -eq 27) { 'ESC' } else { $k.KeyChar }" 2^>nul`) do (
    set "KEY=%%K"
)
exit /b
