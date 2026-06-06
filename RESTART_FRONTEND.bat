@echo off
title Redemarrage Frontend REA
echo.
echo  Arret du frontend en cours...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :3000 ^| findstr LISTENING') do (
    taskkill /F /PID %%a >nul 2>&1
)
timeout /t 2 /nobreak >nul

echo  Demarrage frontend...
cd /d C:\Users\DELL\rea\frontend
start "FRONTEND REA" cmd /k "npm start"

echo.
echo  Frontend redemarrage...
echo  Attends "Compiled successfully!" puis ouvre localhost:3000
echo.
timeout /t 30 /nobreak >nul
start http://localhost:3000/ordonnances
