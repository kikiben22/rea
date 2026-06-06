@echo off
chcp 65001 > nul
title REA Monitor — Deploiement Cloud
color 0B

echo.
echo  ╔══════════════════════════════════════════════════════════════╗
echo  ║   REA MONITOR — Déploiement Backend Cloud (Railway)         ║
echo  ║   MongoDB Atlas connecté — Accessible partout               ║
echo  ╚══════════════════════════════════════════════════════════════╝
echo.
echo  Ce script va:
echo  1. Créer un repo GitHub pour le backend
echo  2. Pousser le code
echo  3. Déployer sur Railway (gratuit)
echo  4. Donner l URL pour l app mobile
echo.

:: Demander le token GitHub
echo  ÉTAPE 1: Créez un Personal Access Token sur GitHub
echo  → Allez sur: https://github.com/settings/tokens/new
echo  → Cochez: repo (full control)
echo  → Générez et copiez le token
echo.
set /p GITHUB_TOKEN=  Collez votre token GitHub ici:

if "%GITHUB_TOKEN%"=="" (
    echo [ERREUR] Token vide. Relancez le script.
    pause & exit /b 1
)

:: Demander le nom d'utilisateur GitHub
set /p GITHUB_USER=  Votre nom d'utilisateur GitHub:

echo.
echo  [1/4] Création du repo GitHub rea-monitor-backend...

:: Créer le repo via API GitHub
curl -s -X POST ^
  -H "Authorization: token %GITHUB_TOKEN%" ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"rea-monitor-backend\",\"private\":false,\"description\":\"REA Monitor Backend API\"}" ^
  https://api.github.com/user/repos > repo_result.txt 2>&1

findstr "\"full_name\"" repo_result.txt > nul
if errorlevel 1 (
    echo  Repo existe peut-être déjà. On continue...
)

echo  ✓ Repo prêt

:: Pousser le code
echo.
echo  [2/4] Push du code backend vers GitHub...
cd /d "C:\Users\DELL\rea\backend"
git remote remove origin 2>nul
git remote add origin https://%GITHUB_TOKEN%@github.com/%GITHUB_USER%/rea-monitor-backend.git
git branch -M main
git push -u origin main 2>&1

if errorlevel 1 (
    echo [ERREUR] Push échoué. Vérifiez votre token et votre connexion.
    pause & exit /b 1
)
echo  ✓ Code poussé sur GitHub

echo.
echo  [3/4] Déploiement sur Railway...
echo.
echo  ╔══════════════════════════════════════════════════════════════╗
echo  ║   OUVREZ RAILWAY MAINTENANT :                               ║
echo  ║                                                             ║
echo  ║   1. Allez sur → https://railway.app/new                   ║
echo  ║   2. Cliquez "Deploy from GitHub repo"                     ║
echo  ║   3. Sélectionnez: rea-monitor-backend                     ║
echo  ║   4. Ajoutez ces variables d'environnement:                ║
echo  ║                                                             ║
echo  ║   MONGODB_URI = mongodb+srv://ICU_db_user:w3aS3scvhFcQ...  ║
echo  ║   JWT_SECRET  = rea_jwt_secret_2024_production             ║
echo  ║   DEVICE_API_KEY = REA2024                                 ║
echo  ║   NODE_ENV    = production                                  ║
echo  ║   PORT        = 5001                                        ║
echo  ║                                                             ║
echo  ║   5. Cliquez Deploy → Copiez l URL du backend              ║
echo  ╚══════════════════════════════════════════════════════════════╝
echo.
start https://railway.app/new

set /p BACKEND_URL=  Collez ici l URL Railway de votre backend (ex: rea-backend.up.railway.app):

if "%BACKEND_URL%"=="" (
    echo [AVERTISSEMENT] URL vide. L app mobile utilisera l adresse par défaut.
    goto :end
)

:: Mettre à jour l'app mobile avec la nouvelle URL
echo.
echo  [4/4] Mise à jour de l app mobile avec l URL cloud...
powershell -Command "(Get-Content 'C:\Users\DELL\rea\mobile_flutter\lib\services\api_service.dart') -replace '192\.168\.100\.122', '%BACKEND_URL%' -replace \"static const String DEFAULT_HOST = '.*';\", \"static const String DEFAULT_HOST = '%BACKEND_URL%';\" | Set-Content 'C:\Users\DELL\rea\mobile_flutter\lib\services\api_service.dart'"

echo.
echo  ╔══════════════════════════════════════════════════════════════╗
echo  ║   ✅ DÉPLOIEMENT TERMINÉ !                                  ║
echo  ║                                                             ║
echo  ║   Backend URL: https://%BACKEND_URL%                       ║
echo  ║   Base de données: MongoDB Atlas (cloud)                   ║
echo  ║                                                             ║
echo  ║   L app mobile est configurée pour ce backend.             ║
echo  ║   Lancez BUILD_APK.bat pour reconstruire l APK.            ║
echo  ╚══════════════════════════════════════════════════════════════╝
echo.

:end
del repo_result.txt 2>nul
pause
