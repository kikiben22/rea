@echo off
echo Arrêt de l'ancien serveur...
taskkill /F /IM node.exe 2>/dev/null
timeout /t 2 /nobreak >/dev/null
echo Démarrage du nouveau serveur...
cd /d "%~dp0backend"
node src/server.js
