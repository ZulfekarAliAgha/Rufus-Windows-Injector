@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Rufus Windows Injector v0.79 [Apps Installer]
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

:: Offline Application Installer
:: This script runs directly from the injection\Apps folder.
:: NOTE: Basic online web installers require an active internet connection.

set "APPS=%~dp0"
set "WIZARD=%~dp0..\Wizard\"
set "LOG=C:\Install_Log.txt"
set "MODE=%~1"
set "OFFICE_RESULT=%~2"
set /a FAILURES=0, COMPLETED=0
set "CHROME_STATUS=Waiting..."
set "ADOBE_STATUS=Waiting..."
set "VLC_STATUS=Waiting..."
set "ZIP_STATUS=Waiting..."

set "CHROME_INSTALLER="
set "ADOBE_EXE="
set "VLC_EXE="
set "ZIP_EXE="
for %%F in ("%APPS%*Chrome*.msi" "%APPS%*Chrome*.exe") do if not defined CHROME_INSTALLER set "CHROME_INSTALLER=%%~fF"
for %%F in ("%APPS%*AcroRdr*.exe" "%APPS%*Acrobat*.exe" "%APPS%*Reader*.exe") do if not defined ADOBE_EXE set "ADOBE_EXE=%%~fF"
for %%F in ("%APPS%*vlc*.exe") do if not defined VLC_EXE set "VLC_EXE=%%~fF"
for %%F in ("%APPS%7z*.exe" "%APPS%*7-Zip*.exe") do if not defined ZIP_EXE set "ZIP_EXE=%%~fF"

if /I "%MODE%"=="COMBINED" (
 set /a TOTAL=5
 if "%OFFICE_RESULT%"=="0" (set "OFFICE_STATUS=Completed        100%%" & set /a COMPLETED=1) else (set "OFFICE_STATUS=FAILED")
) else (
 set /a TOTAL=4
)

echo =================================================== >> "%LOG%"
echo          AUTOMATED APPLICATION LOG HISTORIAN       >> "%LOG%"
echo =================================================== >> "%LOG%"
echo. >> "%LOG%"

call :DISPLAY

:: ------------------------------------------------
:: 1. Google Chrome (Handles MSI, Tagged EXE, and Untagged EXE)
:: ------------------------------------------------
set "CHROME_STATUS=Installing...      0%%"
call :DISPLAY
if defined CHROME_INSTALLER (
 echo [%DATE% - !TIME!] Initiating Google Chrome Setup... >> "%LOG%"
 if /I "!CHROME_INSTALLER:~-4!"==".msi" (
  start /wait "" msiexec.exe /i "!CHROME_INSTALLER!" /qn /norestart
  set "RESULT=!ERRORLEVEL!"
 ) else (
  powershell.exe -NoProfile -Command "$t=[IO.File]::ReadAllText('!CHROME_INSTALLER!',[Text.Encoding]::ASCII); if($t -match 'appguid=\{8A69D345'){exit 0}else{exit 1}" >nul 2>&1
  if "!ERRORLEVEL!"=="0" (
   start /wait "" "!CHROME_INSTALLER!" /silent /install
   set "RESULT=!ERRORLEVEL!"
  ) else (
   echo [%DATE% - !TIME!] Untagged Chrome EXE detected. Unpacking internal Chrome installer... >> "%LOG%"
   set "CHROME_TMP=%TEMP%\ChromeExt_%RANDOM%"
   mkdir "!CHROME_TMP!" >nul 2>&1
   set "SEVENZ="
   if exist "%WIZARD%7z.exe" set "SEVENZ=%WIZARD%7z.exe"
   if not defined SEVENZ if exist "%ProgramFiles%\7-Zip\7z.exe" set "SEVENZ=%ProgramFiles%\7-Zip\7z.exe"
   if not defined SEVENZ if exist "%ProgramFiles(x86)%\7-Zip\7z.exe" set "SEVENZ=%ProgramFiles(x86)%\7-Zip\7z.exe"
   if defined SEVENZ (
    "!SEVENZ!" x "!CHROME_INSTALLER!" -o"!CHROME_TMP!" -y >nul 2>&1
    if exist "!CHROME_TMP!\updater.7z" (
     "!SEVENZ!" e "!CHROME_TMP!\updater.7z" -o"!CHROME_TMP!\unpacked" *_chrome_installer.exe -r -y >nul 2>&1
     set "CHROME_MINI="
     for %%B in ("!CHROME_TMP!\unpacked\*_chrome_installer.exe") do if not defined CHROME_MINI set "CHROME_MINI=%%~fB"
     if defined CHROME_MINI (
      call "!CHROME_MINI!" --system-level --do-not-launch-chrome
      set "RESULT=!ERRORLEVEL!"
      if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "RESULT=0"
     ) else (
      echo [%DATE% - !TIME!] ERROR - *_chrome_installer.exe not found inside updater.7z. >> "%LOG%"
      set "RESULT=75009"
     )
    ) else (
     echo [%DATE% - !TIME!] ERROR - updater.7z not found inside Chrome EXE. >> "%LOG%"
     set "RESULT=75009"
    )
   ) else (
    echo [%DATE% - !TIME!] ERROR - 7z.exe not found in Wizard folder or Program Files. >> "%LOG%"
    set "RESULT=75009"
   )
   if exist "!CHROME_TMP!" rmdir /s /q "!CHROME_TMP!" >nul 2>&1
  )
 )
 if "!RESULT!"=="0" (
  if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" (
   echo [%DATE% - !TIME!] Google Chrome Setup Completed. >> "%LOG%"
   set "CHROME_STATUS=Completed        100%%"
   set /a COMPLETED+=1
   :: Keep the Public Chrome shortcut and remove a duplicate current-user shortcut.
   if exist "%PUBLIC%\Desktop\Google Chrome.lnk" (
    if exist "%USERPROFILE%\Desktop\Google Chrome.lnk" (
     del /f /q "%USERPROFILE%\Desktop\Google Chrome.lnk" >nul 2>&1
    )
   )
  ) else (
   echo [%DATE% - !TIME!] ERROR - Google Chrome exited 0 but chrome.exe was not installed. >> "%LOG%"
   set "CHROME_STATUS=FAILED - Not Installed" & set /a FAILURES+=1
  )
 ) else (
  echo [%DATE% - !TIME!] ERROR - Google Chrome returned exit code !RESULT!. >> "%LOG%"
  set "CHROME_STATUS=FAILED - Exit Code !RESULT!" & set /a FAILURES+=1
 )
) else (
 echo [%DATE% - !TIME!] ERROR - Google Chrome installer not found. >> "%LOG%"
 set "CHROME_STATUS=FAILED - Installer Not Found" & set /a FAILURES+=1
)
call :DISPLAY

:: ------------------------------------------------
:: 2. Adobe Acrobat Reader
:: ------------------------------------------------
set "ADOBE_STATUS=Installing...      0%%"
call :DISPLAY
if defined ADOBE_EXE (
 echo [%DATE% - !TIME!] Initiating Adobe Acrobat Reader Setup... >> "%LOG%"
 start /wait "" "!ADOBE_EXE!" /sAll /rs
 set "RESULT=!ERRORLEVEL!"
 if "!RESULT!"=="0" (
  echo [%DATE% - !TIME!] Adobe Acrobat Reader Setup Completed. >> "%LOG%"
  set "ADOBE_STATUS=Completed        100%%" & set /a COMPLETED+=1
 ) else (
  echo [%DATE% - !TIME!] ERROR - Adobe Acrobat Reader returned exit code !RESULT!. >> "%LOG%"
  set "ADOBE_STATUS=FAILED - Exit Code !RESULT!" & set /a FAILURES+=1
 )
) else (
 echo [%DATE% - !TIME!] ERROR - Adobe Acrobat Reader installer not found. >> "%LOG%"
 set "ADOBE_STATUS=FAILED - Installer Not Found" & set /a FAILURES+=1
)
call :DISPLAY

:: ------------------------------------------------
:: 3. VLC Media Player
:: ------------------------------------------------
set "VLC_STATUS=Installing...      0%%"
call :DISPLAY
if defined VLC_EXE (
 echo [%DATE% - !TIME!] Initiating VLC Media Player Setup... >> "%LOG%"
 start /wait "" "!VLC_EXE!" /S
 set "RESULT=!ERRORLEVEL!"
 if "!RESULT!"=="0" (
  echo [%DATE% - !TIME!] VLC Media Player Setup Completed. >> "%LOG%"
  set "VLC_STATUS=Completed        100%%" & set /a COMPLETED+=1
 ) else (
  echo [%DATE% - !TIME!] ERROR - VLC Media Player returned exit code !RESULT!. >> "%LOG%"
  set "VLC_STATUS=FAILED - Exit Code !RESULT!" & set /a FAILURES+=1
 )
) else (
 echo [%DATE% - !TIME!] ERROR - VLC Media Player installer not found. >> "%LOG%"
 set "VLC_STATUS=FAILED - Installer Not Found" & set /a FAILURES+=1
)
call :DISPLAY

:: ------------------------------------------------
:: 4. 7-Zip
:: ------------------------------------------------
set "ZIP_STATUS=Installing...      0%%"
call :DISPLAY
if defined ZIP_EXE (
 echo [%DATE% - !TIME!] Initiating 7-Zip Setup... >> "%LOG%"
 start /wait "" "!ZIP_EXE!" /S
 set "RESULT=!ERRORLEVEL!"
 if "!RESULT!"=="0" (
  echo [%DATE% - !TIME!] 7-Zip Setup Completed. >> "%LOG%"
  set "ZIP_STATUS=Completed        100%%" & set /a COMPLETED+=1
 ) else (
  echo [%DATE% - !TIME!] ERROR - 7-Zip returned exit code !RESULT!. >> "%LOG%"
  set "ZIP_STATUS=FAILED - Exit Code !RESULT!" & set /a FAILURES+=1
 )
) else (
 echo [%DATE% - !TIME!] ERROR - 7-Zip installer not found. >> "%LOG%"
 set "ZIP_STATUS=FAILED - Installer Not Found" & set /a FAILURES+=1
)
call :DISPLAY

:: ------------------------------------------------
:: Application Installation Completed
:: ------------------------------------------------
echo =================================================== >> "%LOG%"
if "!FAILURES!"=="0" (echo        APPLICATION INSTALLATION COMPLETED           >> "%LOG%") else (echo        APPLICATION INSTALLATION COMPLETED WITH ERRORS >> "%LOG%")
echo =================================================== >> "%LOG%"
echo. >> "%LOG%"
if "!FAILURES!"=="0" (endlocal & exit /b 0) else (endlocal & exit /b 1)

:: ----------------------------------------------------------------------------
:: SUBROUTINES
:: ----------------------------------------------------------------------------

:DISPLAY
set /a OVERALL=COMPLETED*100/TOTAL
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
if /I "%MODE%"=="COMBINED" (
 echo   Selected: Microsoft Office Professional Plus 2024 + Apps
 echo.
 echo   [1/5] Microsoft Office Professional Plus 2024     !OFFICE_STATUS!
 echo   [2/5] Google Chrome                               !CHROME_STATUS!
 echo   [3/5] Adobe Acrobat Reader                        !ADOBE_STATUS!
 echo   [4/5] VLC Media Player                            !VLC_STATUS!
 echo   [5/5] 7-Zip                                       !ZIP_STATUS!
) else (
 echo   Selected: Apps - Google Chrome, Acrobat Reader, VLC Player and 7-Zip
 echo.
 echo   [1/4] Google Chrome                               !CHROME_STATUS!
 echo   [2/4] Adobe Acrobat Reader                        !ADOBE_STATUS!
 echo   [3/4] VLC Media Player                            !VLC_STATUS!
 echo   [4/4] 7-Zip                                       !ZIP_STATUS!
)
echo.
echo   Overall Progress: !OVERALL!%%
exit /b
