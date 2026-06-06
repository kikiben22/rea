@echo off
chcp 65001 >nul
title REA System - Lancement complet
color 0A

echo.
echo  =========================================================
echo   SYSTEME REA - LANCEMENT COMPLET
echo   Assistant IA Medical + Backend + Services
echo  =========================================================
echo.

:: 1. Arreter les anciens processus
echo [1/6] Arret des anciens services...
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":5001.*LISTENING" 2^>nul') do taskkill /F /PID %%a 2>nul
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":5050.*LISTENING" 2^>nul') do taskkill /F /PID %%a 2>nul
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":8082.*LISTENING" 2^>nul') do taskkill /F /PID %%a 2>nul
for /f "tokens=5" %%a in ('netstat -aon ^| findstr ":8085.*LISTENING" 2^>nul') do taskkill /F /PID %%a 2>nul
timeout /t 2 /nobreak >nul

:: 2. Demarrer Ollama (si pas en marche)
echo [2/5] Verification d'Ollama...
curl -s http://localhost:11434/api/tags >nul 2>&1
if %errorlevel% neq 0 (
    echo Demarrage d'Ollama...
    start /B ollama serve
    timeout /t 3 /nobreak >nul
) else (
    echo Ollama deja en marche.
)

:: 3. Demarrer le serveur ICU Camera Python (port 5050)
echo [3/6] Demarrage du serveur IA Camera ICU (port 5050)...
cd /d "C:\Users\DELL\rea\ml_service"
start /B python icu_api_server.py --port 5050
timeout /t 4 /nobreak >nul
curl -s http://localhost:5050/api/health >nul 2>&1
if %errorlevel% equ 0 (
    echo   OK - Serveur IA Camera operationnel
) else (
    echo   ATTENTION - Serveur IA Camera non demarre
)

:: 4. Demarrer la base medicale Python (port 8082)
echo [4/6] Demarrage de la base medicale REA (port 8082)...
cd /d "C:\Users\DELL\rea\ml_service"
start /B python clinical_api.py
timeout /t 3 /nobreak >nul
curl -s http://localhost:8082/health >nul 2>&1
if %errorlevel% equ 0 (
    echo   OK - Base medicale REA operationnelle
) else (
    echo   ATTENTION - Base medicale non demarree
)

:: 4. Demarrer le service IA Pro (port 8085) - optionnel
echo [4/5] Demarrage du service IA Pro (port 8085)...
start /B python pro_medical_ai.py
timeout /t 2 /nobreak >nul
echo   Service IA Pro en cours de demarrage...

:: 5. Demarrer le backend Node.js (port 5001)
echo [5/5] Demarrage du backend REA (port 5001)...
cd /d "C:\Users\DELL\rea\backend"
start /B node src/server.js
timeout /t 4 /nobreak >nul
curl -s http://localhost:5001/api/health >nul 2>&1
if %errorlevel% equ 0 (
    echo   OK - Backend REA operationnel
) else (
    echo   ATTENTION - Backend non demarre
)

echo.
echo  =========================================================
echo   SYSTEME REA DEMARRE
echo  =========================================================
echo   Backend      : http://localhost:5001
echo   Interface Web: http://localhost:3000
echo   Base medicale: http://localhost:8082/docs
echo   IA Pro       : http://localhost:8085/docs
echo  =========================================================
echo.
echo  L'assistant IA repond maintenant aux medecins.
echo  Modeles disponibles: REA-Medical-Base + IA-Pro
echo.

pause
