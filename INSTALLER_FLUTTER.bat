@echo off
title INSTALLATION FLUTTER — REA MOBILE
color 0B
echo ================================================
echo   INSTALLATION FLUTTER POUR REA MOBILE
echo ================================================
echo.

:: Verifier si Flutter est deja installe
where flutter >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo Flutter deja installe !
    flutter --version
    goto DONE
)

echo Telechargement de Flutter SDK...
echo Taille : ~700MB — patientez...
echo.

:: Telecharger Flutter SDK
curl -L -o "%TEMP%\flutter_windows.zip" "https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.4-stable.zip"

if %ERRORLEVEL% NEQ 0 (
    powershell -Command "Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.27.4-stable.zip' -OutFile '%TEMP%\flutter_windows.zip'"
)

echo.
echo Extraction de Flutter dans C:\flutter ...
powershell -Command "Expand-Archive -Path '%TEMP%\flutter_windows.zip' -DestinationPath 'C:\' -Force"

echo.
echo Ajout de Flutter au PATH...
setx PATH "%PATH%;C:\flutter\bin" /M

echo.
echo ================================================
echo   FLUTTER INSTALLE DANS C:\flutter
echo ================================================
echo.
echo IMPORTANT : Ferme et rouvre ce terminal puis lance :
echo   flutter doctor
echo   pour verifier l'installation
echo.

:DONE
pause
