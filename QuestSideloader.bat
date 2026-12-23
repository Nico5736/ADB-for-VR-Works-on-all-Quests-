@echo off
setlocal enabledelayedexpansion
title Quest APK Sideloader - Quest 2/3/3S
color 0A

:: ============================================================
::  Quest Sideloader
::  Requires: adb.exe in the SAME folder as this script
::            (or installed and added to your system PATH)
::  Works with: Quest 2, Quest 3, Quest 3S
:: ============================================================

:CHECK_ADB
where adb >nul 2>nul
if %errorlevel% neq 0 (
    if exist "%~dp0adb.exe" (
        set "PATH=%~dp0;%PATH%"
    ) else (
        echo.
        echo [ERROR] adb.exe was not found.
        echo   - Download "Android SDK Platform Tools" from Google:
        echo     https://developer.android.com/tools/releases/platform-tools
        echo   - Unzip it and put adb.exe, AdbWinApi.dll, AdbWinUsbApi.dll
        echo     in the SAME folder as this script.
        echo.
        pause
        exit /b
    )
)

:MENU
cls
echo ================================================================
echo                 QUEST 2 / 3 / 3S  -  APK SIDELOADER
echo ================================================================
echo.
echo   Connected devices:
adb devices
echo.
echo ----------------------------------------------------------------
echo   1. Connect over Wi-Fi (wireless debugging)
echo   2. Install an APK (auto-detects OBB/data folder)
echo   3. Install OBB/data files only (for an already-installed app)
echo   4. Uninstall an app
echo   5. List installed apps (non-system)
echo   6. Reboot the headset
echo   7. Disconnect wireless device
echo   8. Exit
echo ----------------------------------------------------------------
echo.
set /p choice="Choose an option (1-8): "

if "%choice%"=="1" goto WIFI_CONNECT
if "%choice%"=="2" goto INSTALL_APK
if "%choice%"=="3" goto INSTALL_OBB
if "%choice%"=="4" goto UNINSTALL
if "%choice%"=="5" goto LIST_APPS
if "%choice%"=="6" goto REBOOT
if "%choice%"=="7" goto DISCONNECT
if "%choice%"=="8" exit /b
goto MENU

:WIFI_CONNECT
cls
echo ================================================================
echo   WIRELESS DEBUGGING SETUP (Android 11+ pairing, Quest default)
echo ================================================================
echo.
echo   On your headset:
echo     Settings -^> System -^> Developer -^> Wireless Debugging
echo     Tap "Pair device with pairing code"
echo.
echo   It will show an IP:PORT and a 6-digit pairing code.
echo.
set /p pairip="Enter PAIRING IP:PORT (e.g. 192.168.1.50:41235): "
set /p paircode="Enter the 6-digit pairing code: "
adb pair %pairip% %paircode%
echo.
echo   Now look at the MAIN wireless debugging screen (not the pairing
echo   popup) for the connection IP:PORT - usually a DIFFERENT port.
set /p connip="Enter CONNECT IP:PORT (e.g. 192.168.1.50:5555): "
adb connect %connip%
echo.
echo   If connected, it will now show up under "adb devices".
pause
goto MENU

:INSTALL_APK
cls
echo ================================================================
echo   INSTALL APK
echo ================================================================
echo.
echo   Drag and drop the .apk file into this window, then press Enter.
echo   (If the game has a data/OBB folder, put it in the SAME folder
echo    as the APK, named either "obb" or matching the package name -
echo    the script will offer to push it automatically.)
echo.
set /p apkpath="APK path: "
set "apkpath=%apkpath:"=%"

if not exist "%apkpath%" (
    echo [ERROR] File not found. Check the path and try again.
    pause
    goto MENU
)

echo.
echo Installing... this can take a minute for large VR games.
adb install -r -g "%apkpath%"
echo.

for %%F in ("%apkpath%") do set "apkfolder=%%~dpF"

echo Checking for an OBB/data folder next to the APK...
if exist "%apkfolder%obb" (
    echo Found "obb" folder.
    set /p pushobb="Push this OBB data to the headset now? (y/n): "
    if /i "!pushobb!"=="y" (
        echo.
        echo NOTE: this pushes everything inside the "obb" folder into
        echo /sdcard/Android/obb/ on the headset, preserving subfolders -
        echo most Quest games expect that layout.
        adb push "%apkfolder%obb" /sdcard/Android/obb/
        echo Done.
    )
) else (
    echo No "obb" folder found next to the APK - if this game needs one,
    echo use option 3 from the main menu to push it manually later.
)
echo.
pause
goto MENU

:INSTALL_OBB
cls
echo ================================================================
echo   PUSH OBB / DATA FILES ONLY
echo ================================================================
echo.
echo   Drag and drop the OBB FOLDER (not a single file) into this
echo   window, then press Enter. The folder name should usually match
echo   the app's package name, e.g. com.developer.gamename
echo.
set /p obbpath="OBB folder path: "
set "obbpath=%obbpath:"=%"

if not exist "%obbpath%" (
    echo [ERROR] Folder not found.
    pause
    goto MENU
)

echo.
echo Pushing to /sdcard/Android/obb/ ...
adb push "%obbpath%" /sdcard/Android/obb/
echo Done.
pause
goto MENU

:UNINSTALL
cls
echo ================================================================
echo   UNINSTALL APP
echo ================================================================
echo.
set /p pkgname="Enter package name (e.g. com.developer.gamename): "
adb uninstall %pkgname%
pause
goto MENU

:LIST_APPS
cls
echo ================================================================
echo   INSTALLED NON-SYSTEM APPS
echo ================================================================
echo.
adb shell pm list packages -3
echo.
pause
goto MENU

:REBOOT
echo Rebooting headset...
adb reboot
pause
goto MENU

:DISCONNECT
adb disconnect
echo Disconnected.
pause
goto MENU
