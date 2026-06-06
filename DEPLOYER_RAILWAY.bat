@echo off
title REA — Deploiement Railway
color 0A

echo.
echo  ╔══════════════════════════════════════════════════════╗
echo  ║     REA MONITOR — Deploiement Cloud Railway         ║
echo  ╚══════════════════════════════════════════════════════╝
echo.

:: Installer Railway CLI
echo [1/4] Installation Railway CLI...
npm install -g @railway/cli --prefer-offline 2>nul
if errorlevel 1 (
  powershell -Command "irm https://railway.app/install.ps1 | iex" 2>nul
)

:: Login Railway
echo.
echo [2/4] Connexion Railway (navigateur va s'ouvrir)...
cd /d "C:\Users\DELL\rea\backend"
railway login

:: Creer projet et deployer
echo.
echo [3/4] Deploiement du backend...
railway init --name rea-monitor-backend
railway up --detach

:: Recuperer l'URL
echo.
echo [4/4] Recuperation de l'URL...
railway domain > railway_url.txt 2>&1
set /p RAILWAY_URL=<railway_url.txt

echo.
echo ✅ Backend deploye sur: https://%RAILWAY_URL%
echo.
echo Copiez cette URL dans l'app mobile:
echo Plus → Parametres → Adresse Serveur
echo.
pause
