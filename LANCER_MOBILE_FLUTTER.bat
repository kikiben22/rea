@echo off
title LANCER APP MOBILE FLUTTER — REA
color 0B
echo ================================================
echo   LANCEMENT APPLICATION MOBILE REA — FLUTTER
echo ================================================
echo.

:: Verifier Flutter
where flutter >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    set PATH=%PATH%;C:\flutter\bin
)

where flutter >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo Flutter non trouve !
    echo Lance d'abord : INSTALLER_FLUTTER.bat
    pause
    exit /b 1
)

cd /d "C:\Users\DELL\rea\mobile_flutter"

echo Installation des dependances Flutter...
call flutter pub get

echo.
echo Appareils disponibles :
call flutter devices

echo.
echo Lancement sur emulateur Android...
call flutter run

pause
