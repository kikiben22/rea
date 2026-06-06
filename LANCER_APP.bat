@echo off
echo ================================
echo   LANCEMENT SYSTEME REA
echo ================================

:: Liberer le port 5001 si occupé
echo Liberation du port 5001...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :5001 ^| findstr LISTENING') do (
    taskkill /F /PID %%a >nul 2>&1
)

:: Liberer le port 3000 si occupé
echo Liberation du port 3000...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :3000 ^| findstr LISTENING') do (
    taskkill /F /PID %%a >nul 2>&1
)

timeout /t 2 /nobreak > nul

:: Lancer le Backend
echo Lancement Backend...
start "BACKEND REA" cmd /k "cd /d C:\Users\DELL\rea\backend && node src\server.js"

:: Attendre que le backend démarre
timeout /t 5 /nobreak > nul

:: Lancer le Frontend
echo Lancement Frontend...
start "FRONTEND REA" cmd /k "cd /d C:\Users\DELL\rea\frontend && npm start"

echo.
echo Les 2 fenetres sont ouvertes.
echo Attends 2 minutes puis ouvre Chrome sur : localhost:3000
echo.

:: Ouvrir le navigateur après 25 secondes
timeout /t 25 /nobreak > nul
start http://localhost:3000
