@echo off
title REA Monitor
cd /d "%~dp0"

if not exist "backend\node_modules" (
    echo Installation backend...
    cd backend && npm install && cd ..
)
if not exist "frontend\node_modules" (
    echo Installation frontend...
    cd frontend && npm install && cd ..
)

start "Backend" cmd /k "cd /d %~dp0backend && node src\server.js"
timeout /t 3 /nobreak >nul
start "Frontend" cmd /k "cd /d %~dp0frontend && npm start"
timeout /t 5 /nobreak >nul
start http://localhost:3000
