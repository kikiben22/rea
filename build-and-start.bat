@echo off
title REA Monitor — Build + Démarrage
color 0A
cd /d "%~dp0"

echo [1/3] Build du frontend React...
cd frontend
call npm run build
cd ..

echo [2/3] Demarrage du backend (sert aussi le frontend)...
echo.
echo  Ouvrir dans le navigateur : http://localhost:5001
echo.
start "REA Monitor" cmd /k "cd /d %~dp0backend && node src\server.js"

timeout /t 4 /nobreak >nul
start http://localhost:5001
