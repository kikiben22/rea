@echo off
title REA — Service IA Medicale
color 0A
echo.
echo  ========================================
echo   ARIA - ASSISTANT IA MEDICAL REA
echo   100%% Local - Sans Internet
echo  ========================================
echo.

cd /d "%~dp0ml_service"

:: Verifier Python
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERREUR] Python non installe !
    echo Telechargez Python sur python.org
    pause
    exit
)

:: Installer dependances si necessaire
echo [1/3] Verification des dependances...
pip install fastapi uvicorn pydantic --quiet

:: Lancer le service clinique medical
echo [2/3] Demarrage du service IA medical (port 8082)...
start "ARIA Medical Service" cmd /k "python clinical_api.py"

echo [3/3] Service IA lance !
echo.
echo  Service accessible sur : http://localhost:8082
echo  Documentation API    : http://localhost:8082/docs
echo.

:: Optionnel : Creer le modele Ollama si installe
ollama --version >nul 2>&1
if not errorlevel 1 (
    echo [BONUS] Ollama detecte - Creation modele REA-Medical...
    ollama create rea-medical -f Modelfile
    echo Modele rea-medical cree !
) else (
    echo [INFO] Ollama non installe - Service local suffisant
)

echo.
echo  Vous pouvez maintenant utiliser le chatbot dans l'application REA !
echo.
pause
