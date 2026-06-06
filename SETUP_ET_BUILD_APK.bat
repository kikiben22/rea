@echo off
title BUILD APK + QR CODE — REA MOBILE
color 0A
echo ================================================
echo   CREATION APP MOBILE REA — SANS CABLE
echo ================================================
echo.

set PATH=C:\flutter\bin;%PATH%
set PROJECT=C:\Users\DELL\rea\mobile_flutter

cd /d "%PROJECT%"

echo [1/4] Generation des fichiers Android/iOS...
flutter create . --org com.rea.monitor --platforms android,ios,windows

echo.
echo [2/4] Installation des dependances...
flutter pub get

echo.
echo [3/4] Build APK...
flutter build apk --release

echo.
set APK=%PROJECT%\build\app\outputs\flutter-apk\app-release.apk

if not exist "%APK%" (
    echo Essai debug APK...
    flutter build apk --debug
    set APK=%PROJECT%\build\app\outputs\flutter-apk\app-debug.apk
)

echo [4/4] Lancement serveur QR Code...
copy "%APK%" "C:\Users\DELL\rea\rea-monitor.apk" > nul

:: Creer serveur Node.js pour partager l'APK
echo var http=require('http'),fs=require('fs'),path=require('path'); > C:\Users\DELL\rea\share_apk.js
echo var os=require('os'); >> C:\Users\DELL\rea\share_apk.js
echo var apk='C:/Users/DELL/rea/rea-monitor.apk'; >> C:\Users\DELL\rea\share_apk.js
echo var ifaces=os.networkInterfaces(); >> C:\Users\DELL\rea\share_apk.js
echo var ip='localhost'; >> C:\Users\DELL\rea\share_apk.js
echo Object.values(ifaces).flat().forEach(function(i){if(i.family==='IPv4'&&!i.internal)ip=i.address;}); >> C:\Users\DELL\rea\share_apk.js
echo http.createServer(function(req,res){ >> C:\Users\DELL\rea\share_apk.js
echo   if(req.url==='/download'){ >> C:\Users\DELL\rea\share_apk.js
echo     res.setHeader('Content-Disposition','attachment; filename=rea-monitor.apk'); >> C:\Users\DELL\rea\share_apk.js
echo     res.setHeader('Content-Type','application/vnd.android.package-archive'); >> C:\Users\DELL\rea\share_apk.js
echo     fs.createReadStream(apk).pipe(res); >> C:\Users\DELL\rea\share_apk.js
echo   } else { >> C:\Users\DELL\rea\share_apk.js
echo     res.setHeader('Content-Type','text/html'); >> C:\Users\DELL\rea\share_apk.js
echo     res.end('<html><body style="background:#0a0e1a;color:white;font-family:sans-serif;text-align:center;padding:40px"><h1 style="color:#00bfff">REA Monitor</h1><p>Application Mobile ICU</p><a href="/download" style="background:#0066ff;color:white;padding:16px 32px;border-radius:10px;text-decoration:none;font-size:18px;display:inline-block;margin:20px">TELECHARGER APK</a><br><br><p style="color:#8a9bbf">Installe puis connecte-toi avec :<br>admin@rea.dz / Admin@1234</p></body></html>'); >> C:\Users\DELL\rea\share_apk.js
echo   } >> C:\Users\DELL\rea\share_apk.js
echo }).listen(8888,function(){console.log('Serveur APK: http://'+ip+':8888');}); >> C:\Users\DELL\rea\share_apk.js

start "SERVEUR APK" cmd /k "node C:\Users\DELL\rea\share_apk.js"
timeout /t 3 > nul

:: Afficher QR code dans le navigateur
for /f "tokens=*" %%i in ('powershell -Command "(Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.InterfaceAlias -notlike '*Loopback*' -and $_.InterfaceAlias -notlike '*Bluetooth*'} | Select-Object -First 1).IPAddress"') do set MYIP=%%i

echo.
echo ================================================
echo   APK PRET ! INSTALLE SUR TON TELEPHONE :
echo.
echo   1. Connecte ton telephone au meme WiFi
echo   2. Ouvre Chrome sur ton telephone
echo   3. Tape cette adresse :
echo.
echo      http://%MYIP%:8888
echo.
echo   4. Clique "TELECHARGER APK"
echo   5. Installe le fichier APK
echo ================================================
echo.
echo Ouverture du lien QR dans le navigateur...
start http://qrcodelink.app/?url=http://%MYIP%:8888
start http://%MYIP%:8888

pause
