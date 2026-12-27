@echo off
setlocal EnableExtensions
title Rufus Windows Injector v0.79 [Office Installer]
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

:: Offline Microsoft Office Installer
:: This script runs directly from the injection\Office folder.

set "OFFICE=%~dp0"
set "SRC_DIR=%OFFICE:~0,-1%"
set "LOG=C:\Install_Log.txt"

echo =================================================== >> "%LOG%"
echo            AUTOMATED OFFICE LOG HISTORIAN          >> "%LOG%"
echo =================================================== >> "%LOG%"
echo. >> "%LOG%"

echo [%DATE% - %TIME%] Initiating Microsoft Office Setup... >> "%LOG%"

if not exist "%OFFICE%setup.exe" (
 echo [%DATE% - %TIME%] ERROR - Office setup.exe not found. >> "%LOG%"
 endlocal & exit /b 1
)
if not exist "%OFFICE%Office\" (
 echo [%DATE% - %TIME%] ERROR - Offline Office installation files not found. >> "%LOG%"
 endlocal & exit /b 1
)

set "BASE_CFG="
if exist "%OFFICE%Configuration.xml" set "BASE_CFG=%OFFICE%Configuration.xml"
if not defined BASE_CFG if exist "%OFFICE%Configuration.xml.xml" set "BASE_CFG=%OFFICE%Configuration.xml.xml"

if not defined BASE_CFG (
 echo [%DATE% - %TIME%] ERROR - Configuration.xml not found in %OFFICE%. >> "%LOG%"
 endlocal & exit /b 1
)

set "HAS_ENGB=0"
set "HAS_ENUS=0"
dir /s /b "%OFFICE%Office\Data\*en-gb*" >nul 2>&1 && set "HAS_ENGB=1"
dir /s /b "%OFFICE%Office\Data\*en-us*" >nul 2>&1 && set "HAS_ENUS=1"

set "DETECTED_LANG="
if "%HAS_ENGB%"=="1" if "%HAS_ENUS%"=="0" set "DETECTED_LANG=en-gb"
if "%HAS_ENUS%"=="1" if "%HAS_ENGB%"=="0" set "DETECTED_LANG=en-us"

set "CFG_FILE=%BASE_CFG%"
set "TEMP_CFG=%TEMP%\Office_Config_%RANDOM%.xml"

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$q=[char]34; $c=[IO.File]::ReadAllText('%BASE_CFG%'); $c=$c -replace ('SourcePath='+$q+'[^'+$q+']*'+$q),('SourcePath='+$q+'%SRC_DIR%'+$q); if('%DETECTED_LANG%' -ne ''){$c=$c -replace ('Language ID='+$q+'[^'+$q+']*'+$q),('Language ID='+$q+'%DETECTED_LANG%'+$q)}; [IO.File]::WriteAllText('%TEMP_CFG%',$c,[Text.UTF8Encoding]::new($false))" >nul 2>&1

if exist "%TEMP_CFG%" (
 set "CFG_FILE=%TEMP_CFG%"
 if defined DETECTED_LANG echo [%DATE% - %TIME%] Detected local Office language stream: %DETECTED_LANG%. >> "%LOG%"
 echo [%DATE% - %TIME%] Using dynamic Office SourcePath: %SRC_DIR% >> "%LOG%"
)

pushd "%OFFICE%"
echo [%DATE% - %TIME%] Running Microsoft Office setup with "%CFG_FILE%"... >> "%LOG%"
setup.exe /configure "%CFG_FILE%"
set "RESULT=%ERRORLEVEL%"
popd

if exist "%TEMP_CFG%" del /f /q "%TEMP_CFG%" >nul 2>&1

if "%RESULT%"=="0" (
 echo [%DATE% - %TIME%] Microsoft Office Setup Completed. >> "%LOG%"
 echo. >> "%LOG%"
 echo =================================================== >> "%LOG%"
 echo          OFFICE INSTALLATION COMPLETED              >> "%LOG%"
 echo =================================================== >> "%LOG%"
) else (
 echo [%DATE% - %TIME%] ERROR - Microsoft Office Setup returned exit code %RESULT%. >> "%LOG%"
 echo. >> "%LOG%"
 echo =================================================== >> "%LOG%"
 echo            OFFICE INSTALLATION FAILED               >> "%LOG%"
 echo =================================================== >> "%LOG%"
)

endlocal & exit /b %RESULT%

:: ------------------------------------------------
:: Locate Configuration.xml
:: ------------------------------------------------
set "BASE_CFG="
if exist "%OFFICE%Configuration.xml" set "BASE_CFG=%OFFICE%Configuration.xml"
if not defined BASE_CFG if exist "%OFFICE%Configuration.xml.xml" set "BASE_CFG=%OFFICE%Configuration.xml.xml"

if not defined BASE_CFG (
 echo [%DATE% - %TIME%] ERROR - Configuration.xml not found in %OFFICE%. >> "%LOG%"
 endlocal & exit /b 1
)

:: ------------------------------------------------
:: Detect Language Stream (en-gb / en-us)
:: ------------------------------------------------
set "HAS_ENGB=0"
set "HAS_ENUS=0"
dir /s /b "%OFFICE%Office\Data\*en-gb*" >nul 2>&1 && set "HAS_ENGB=1"
dir /s /b "%OFFICE%Office\Data\*en-us*" >nul 2>&1 && set "HAS_ENUS=1"

set "DETECTED_LANG="
if "%HAS_ENGB%"=="1" if "%HAS_ENUS%"=="0" set "DETECTED_LANG=en-gb"
if "%HAS_ENUS%"=="1" if "%HAS_ENGB%"=="0" set "DETECTED_LANG=en-us"

:: ------------------------------------------------
:: Build Temp XML with Explicit SourcePath & Language
:: ------------------------------------------------
set "CFG_FILE=%BASE_CFG%"
set "TEMP_CFG=%TEMP%\Office_Config_%RANDOM%.xml"

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$c=[IO.File]::ReadAllText('%BASE_CFG%'); $c=$c -replace 'SourcePath=\"[^\"]*\"','SourcePath=\"%SRC_DIR%\"'; if('%DETECTED_LANG%' -ne ''){$c=[regex]::Replace($c,'<Language\b[^>]*/>','<Language ID=\"%DETECTED_LANG%\" />')}; [IO.File]::WriteAllText('%TEMP_CFG%',$c,[Text.UTF8Encoding]::new($false))" >nul 2>&1

if exist "%TEMP_CFG%" (
 set "CFG_FILE=%TEMP_CFG%"
 if defined DETECTED_LANG echo [%DATE% - %TIME%] Detected local Office language stream: %DETECTED_LANG%. >> "%LOG%"
 echo [%DATE% - %TIME%] Using dynamic Office SourcePath: %SRC_DIR% >> "%LOG%"
)

:: ------------------------------------------------
:: Run Microsoft Office Setup
:: ------------------------------------------------
pushd "%OFFICE%"
echo [%DATE% - %TIME%] Running Microsoft Office setup with "%CFG_FILE%"... >> "%LOG%"
setup.exe /configure "%CFG_FILE%"
set "RESULT=%ERRORLEVEL%"
popd

if exist "%TEMP_CFG%" del /f /q "%TEMP_CFG%" >nul 2>&1

:: ------------------------------------------------
:: Microsoft Office Installation Result
:: ------------------------------------------------
if "%RESULT%"=="0" (
 echo [%DATE% - %TIME%] Microsoft Office Setup Completed. >> "%LOG%"
 echo. >> "%LOG%"
 echo =================================================== >> "%LOG%"
 echo          OFFICE INSTALLATION COMPLETED              >> "%LOG%"
 echo =================================================== >> "%LOG%"
) else (
 echo [%DATE% - %TIME%] ERROR - Microsoft Office Setup returned exit code %RESULT%. >> "%LOG%"
 echo. >> "%LOG%"
 echo =================================================== >> "%LOG%"
 echo            OFFICE INSTALLATION FAILED               >> "%LOG%"
 echo =================================================== >> "%LOG%"
)

endlocal & exit /b %RESULT%
