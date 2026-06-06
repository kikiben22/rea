@echo off
chcp 65001 >nul
title Assistant IA Médical Professionnel — REA v3.0
color 0A

echo.
echo  ╔══════════════════════════════════════════════════════╗
echo  ║   ASSISTANT IA MÉDICAL PROFESSIONNEL — REA v3.0     ║
echo  ║   Spécialisé pour les médecins réanimateurs         ║
echo  ╚══════════════════════════════════════════════════════╝
echo.

:: Vérifier Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERREUR] Python non trouvé. Installez Python 3.11+
    pause & exit /b 1
)

:: Installer dépendances si nécessaire
echo [1/3] Vérification des dépendances...
pip install fastapi uvicorn httpx pydantic --quiet

:: Vérifier Ollama
echo [2/3] Vérification d'Ollama...
curl -s http://localhost:11434/api/tags >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Démarrage d'Ollama...
    start /B ollama serve
    timeout /t 3 /nobreak >nul
)

:: Vérifier le modèle rea-medical
echo [3/3] Vérification du modèle rea-medical...
ollama list 2>nul | findstr "rea-medical" >nul
if %errorlevel% neq 0 (
    echo [INFO] Création du modèle rea-medical...
    cd /d "C:\Users\DELL\rea\ml_service"
    ollama create rea-medical -f Modelfile
    if %errorlevel% neq 0 (
        echo [ATTENTION] Utilisation de gemma3:4b comme fallback
    )
)

echo.
echo  ✅ Démarrage du service IA médical...
echo  📡 URL : http://localhost:8085
echo  📖 Docs: http://localhost:8085/docs
echo.

:: Lancer le service
cd /d "C:\Users\DELL\rea\ml_service"
python pro_medical_ai.py

pause
