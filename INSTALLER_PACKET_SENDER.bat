@echo off
title INSTALLATION PACKET SENDER
color 0B
echo ================================================
echo   TELECHARGEMENT ET INSTALLATION PACKET SENDER
echo ================================================
echo.

:: Verifier si Packet Sender est deja installe
if exist "C:\Program Files\PacketSender\packetsender.exe" (
    echo Packet Sender deja installe !
    echo Lancement...
    start "" "C:\Program Files\PacketSender\packetsender.exe"
    goto FIN
)

if exist "C:\Program Files (x86)\PacketSender\packetsender.exe" (
    echo Packet Sender deja installe !
    echo Lancement...
    start "" "C:\Program Files (x86)\PacketSender\packetsender.exe"
    goto FIN
)

echo Telechargement de Packet Sender...
echo.

:: Telecharger avec curl
curl -L -o "%TEMP%\PacketSenderInstaller.exe" "https://github.com/dannagle/PacketSender/releases/download/v8.6.1/PacketSender_x64_v8.6.1.exe"

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo Echec curl — tentative avec PowerShell...
    powershell -Command "Invoke-WebRequest -Uri 'https://github.com/dannagle/PacketSender/releases/download/v8.6.1/PacketSender_x64_v8.6.1.exe' -OutFile '%TEMP%\PacketSenderInstaller.exe'"
)

if not exist "%TEMP%\PacketSenderInstaller.exe" (
    echo.
    echo ERREUR : Telechargement echoue.
    echo Telechargez manuellement sur : https://packetsender.com/download
    pause
    exit /b 1
)

echo.
echo Telechargement termine !
echo Lancement de l'installation...
echo.

:: Lancer l'installateur
start /wait "" "%TEMP%\PacketSenderInstaller.exe"

echo.
echo Installation terminee !
echo.

:: Lancer Packet Sender apres installation
if exist "C:\Program Files\PacketSender\packetsender.exe" (
    echo Lancement de Packet Sender...
    start "" "C:\Program Files\PacketSender\packetsender.exe"
) else if exist "C:\Program Files (x86)\PacketSender\packetsender.exe" (
    echo Lancement de Packet Sender...
    start "" "C:\Program Files (x86)\PacketSender\packetsender.exe"
) else (
    echo Packet Sender installe. Lancez-le depuis le bureau.
)

:FIN
echo.
echo ================================================
echo   PACKET SENDER PRET !
echo.
echo   Configuration pour REA :
echo   URL    : http://localhost:5001/api/vitals/push
echo   Method : POST
echo   Header : Content-Type: application/json
echo   Body   : voir ENVOYER_VITAUX_LOOP.bat
echo ================================================
pause
