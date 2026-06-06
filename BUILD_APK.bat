@echo off
title BUILD APK — REA MOBILE
color 0A
echo ================================================
echo   GENERATION APK — REA MONITOR
echo ================================================
echo.

set FLUTTER=C:\flutter\bin\flutter
set PROJECT=C:\Users\DELL\rea\mobile_flutter

:: Verifier Flutter
where flutter >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    set FLUTTER=flutter
) else if exist "C:\flutter\bin\flutter.bat" (
    set FLUTTER=C:\flutter\bin\flutter.bat
) else (
    echo Flutter non trouve ! Lance INSTALLER_FLUTTER.bat d'abord.
    pause
    exit /b 1
)

cd /d "%PROJECT%"

echo [1/3] Installation des dependances...
call %FLUTTER% pub get

echo.
echo [2/3] Build APK en cours... (peut prendre 2-3 minutes)
call %FLUTTER% build apk --release

echo.
echo [3/3] APK genere !
echo.

set APK=%PROJECT%\build\app\outputs\flutter-apk\app-release.apk

if exist "%APK%" (
    echo ================================================
    echo   APK PRET :
    echo   %APK%
    echo ================================================
    echo.
    echo Ouverture du dossier...
    explorer "%PROJECT%\build\app\outputs\flutter-apk\"
    echo.
    echo Pour partager :
    echo  - Cable USB   : flutter install
    echo  - WhatsApp    : envoie le fichier app-release.apk
    echo  - QR Code     : utilise qrcode.show avec un lien
) else (
    echo ERREUR : APK non genere. Verifie les logs ci-dessus.
)

pause
