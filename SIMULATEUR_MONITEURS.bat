@echo off
chcp 65001 > nul
title REA — Simulateur de Moniteurs Physiques
color 0A

echo.
echo ╔══════════════════════════════════════════════════════════════╗
echo ║       SYSTÈME INTELLIGENT DE RÉANIMATION — REA              ║
echo ║       Simulateur de Moniteurs (GE / Mindray / Nihon Kohden) ║
echo ╚══════════════════════════════════════════════════════════════╝
echo.

REM ── Vérification Node.js ──────────────────────────────────────────────────
node --version > nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Node.js non trouvé. Installer depuis https://nodejs.org
    pause
    exit /b 1
)
echo [OK] Node.js détecté

REM ── Vérification Python ───────────────────────────────────────────────────
python --version > nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERREUR] Python non trouvé. Installer depuis https://python.org
    pause
    exit /b 1
)
echo [OK] Python détecté

REM ── Vérification MongoDB ──────────────────────────────────────────────────
mongod --version > nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [AVERTISSEMENT] MongoDB non détecté dans PATH. Assurez-vous qu'il tourne.
) else (
    echo [OK] MongoDB détecté
)

echo.
echo ════════════════════════════════════════════════════════════════
echo  DÉMARRAGE DES SERVICES...
echo ════════════════════════════════════════════════════════════════
echo.

REM ── 1. MongoDB ────────────────────────────────────────────────────────────
echo [1/5] Démarrage MongoDB...
start "MongoDB" /min mongod --dbpath "%USERPROFILE%\data\db" --port 27017
timeout /t 2 > nul

REM ── 2. Installation dépendances backend ───────────────────────────────────
echo [2/5] Installation dépendances Backend Node.js...
cd /d "%~dp0backend"
if not exist "node_modules" (
    echo     Installation npm...
    call npm install --silent
)
echo [OK] Backend prêt

REM ── 3. Seed base de données ───────────────────────────────────────────────
echo [3/5] Initialisation base de données (patients + moniteurs)...
copy /y ".env.example" ".env" > nul 2>&1
call node src/config/seed.js
echo [OK] Base de données initialisée

REM ── 4. Service Python ML ──────────────────────────────────────────────────
echo [4/5] Démarrage service Python ML (Prédiction + Chatbot)...
cd /d "%~dp0ml-service"
if not exist "venv" (
    echo     Création environnement virtuel Python...
    python -m venv venv
)
call venv\Scripts\activate.bat
pip install -r requirements.txt -q
if not exist "models\rf_mortality.pkl" (
    echo     Entraînement du modèle ML (première fois)...
    python train_model.py
)
start "REA ML Service" /min cmd /c "venv\Scripts\activate.bat && uvicorn api:app --host 0.0.0.0 --port 8000 --reload"
timeout /t 3 > nul
echo [OK] Service ML démarré sur port 8000

REM ── 5. Backend Node.js + Simulateur ──────────────────────────────────────
echo [5/5] Démarrage Backend API + Simulateur de moniteurs...
cd /d "%~dp0backend"
start "REA Backend + Simulateur" cmd /c "npm run dev"
timeout /t 3 > nul
echo [OK] Backend démarré sur port 5000

REM ── 6. Frontend React ─────────────────────────────────────────────────────
echo.
echo ════════════════════════════════════════════════════════════════
echo  DÉMARRAGE INTERFACE WEB...
echo ════════════════════════════════════════════════════════════════
cd /d "%~dp0frontend"
if not exist "node_modules" (
    echo Installation dépendances Frontend...
    call npm install --silent
)
start "REA Dashboard Web" cmd /c "npm start"

echo.
echo ════════════════════════════════════════════════════════════════
echo  ✅ SYSTÈME REA DÉMARRÉ — SIMULATEUR ACTIF
echo ════════════════════════════════════════════════════════════════
echo.
echo  Services actifs:
echo  ┌─────────────────────────────────────────────────────────┐
echo  │  🏥 Dashboard Web     : http://localhost:3000           │
echo  │  🔧 Backend API       : http://localhost:5000/api       │
echo  │  🤖 ML Service        : http://localhost:8000           │
echo  │  🗄️  MongoDB           : localhost:27017                │
echo  └─────────────────────────────────────────────────────────┘
echo.
echo  Comptes de connexion:
echo  ┌─────────────────────────────────────────────────────────┐
echo  │  Médecin  : benali@rea.dz     /  Doctor@1234           │
echo  │  Infirmier: hadj@rea.dz       /  Nurse@1234            │
echo  │  Admin    : admin@rea.dz      /  Admin@1234            │
echo  └─────────────────────────────────────────────────────────┘
echo.
echo  Le simulateur envoie des vitaux toutes les 3 secondes
echo  (8 moniteurs actifs: GE, Mindray, Nihon Kohden, Philips, Drager)
echo.
echo  Appuyez sur une touche pour ouvrir le dashboard...
pause > nul
start http://localhost:3000
