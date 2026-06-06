@echo off
chcp 65001 > nul
title Publication APK REA Monitor - Internet (sans WiFi)
color 0B

echo ╔══════════════════════════════════════════════════════════╗
echo ║   PUBLICATION APK — ACCESSIBLE PARTOUT SANS WIFI        ║
echo ║   Upload vers catbox.moe (gratuit, sans compte)         ║
echo ╚══════════════════════════════════════════════════════════╝
echo.

cd /d "C:\Users\DELL\rea"

set APK=mobile_flutter\build\app\outputs\flutter-apk\app-release.apk

if not exist "%APK%" (
    echo [ERREUR] APK introuvable : %APK%
    echo          Lancez d abord BUILD_APK.bat
    pause & exit /b 1
)

for %%A in ("%APK%") do set SIZE=%%~zA
set /a SIZEMB=%SIZE% / 1048576
echo  APK trouve : %APK% (%SIZEMB% MB)
echo.
echo  Upload en cours vers catbox.moe...
echo  (peut prendre 1-2 minutes selon votre connexion)
echo.

:: Upload via curl vers catbox.moe
curl -s -F "reqtype=fileupload" -F "fileToUpload=@%APK%;type=application/vnd.android.package-archive" https://catbox.moe/user/api.php -o public_url.txt

if errorlevel 1 (
    echo [ERREUR] Upload echoue. Verifiez votre connexion internet.
    pause & exit /b 1
)

set /p PUBLIC_URL=<public_url.txt
echo.

if "%PUBLIC_URL%"=="" (
    echo [ERREUR] Reponse vide du serveur. Reessayez.
    pause & exit /b 1
)

echo ╔══════════════════════════════════════════════════════════╗
echo ║   APK PUBLIE !                                          ║
echo ╠══════════════════════════════════════════════════════════╣
echo ║   URL PUBLIQUE :                                        ║
echo ║   %PUBLIC_URL%
echo ╚══════════════════════════════════════════════════════════╝
echo.
echo  Cette URL fonctionne depuis n importe quel telephone
echo  sans WiFi, sans reseau local.
echo.

:: Sauvegarder l URL
echo %PUBLIC_URL% > apk_public_url.txt
echo  URL sauvegardee dans : apk_public_url.txt
echo.

:: Mettre a jour automatiquement le QR code dans le frontend
python update_apk_qr.py "%PUBLIC_URL%" 2>nul

:: Afficher QR code dans le terminal
python -c "
import sys
url = open('apk_public_url.txt').read().strip()
print()
print('  QR CODE — Scannez depuis n importe ou :')
print()
try:
    import qrcode
    qr = qrcode.QRCode(border=2)
    qr.add_data(url)
    qr.make()
    qr.print_ascii(invert=True)
except ImportError:
    print('  ' + url)
    print('  (pip install qrcode pour afficher le QR)')
print()
"

echo.
echo  Partagez ce lien par WhatsApp, email, SMS...
echo  Le lien est permanent et accessible depuis partout.
echo.
pause
