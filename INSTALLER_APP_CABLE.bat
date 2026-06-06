@echo off
title INSTALLER APP SUR TELEPHONE — CABLE USB
color 0B
echo ================================================
echo   INSTALLATION REA MONITOR SUR TELEPHONE
echo   Via Cable USB
echo ================================================
echo.
echo AVANT DE CONTINUER :
echo  1. Connecte ton telephone avec le cable USB
echo  2. Active le Debogage USB sur ton telephone :
echo     Parametres ^> Options developpeur ^> Debogage USB ON
echo  3. Accepte la connexion sur l'ecran du telephone
echo.
pause

set PROJECT=C:\Users\DELL\rea\mobile_flutter

:: Verifier Flutter
where flutter >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    set FLUTTER=flutter
) else if exist "C:\flutter\bin\flutter.bat" (
    set FLUTTER=C:\flutter\bin\flutter.bat
) else (
    echo Flutter non trouve !
    pause
    exit /b 1
)

cd /d "%PROJECT%"

echo.
echo Appareils connectes :
call %FLUTTER% devices
echo.

echo Installation de l'app sur le telephone...
call %FLUTTER% install

echo.
echo ================================================
echo   APP INSTALLEE ! Cherche REA Monitor sur
echo   ton telephone.
echo ================================================
pause
