@echo off
chcp 65001 >nul
echo.
echo ╔══════════════════════════════════════════════════════╗
echo ║     REA SYSTEM — ENVOI DES SIGNES VITAUX             ║
echo ║     Simule un moniteur physique (GE/Mindray)         ║
echo ╚══════════════════════════════════════════════════════╝
echo.

:MENU
echo  [1] Envoyer des signes vitaux pour un patient
echo  [2] Simulation continue (toutes les 5 sec)
echo  [3] Quitter
echo.
set /p CHOIX="Votre choix (1/2/3): "
if "%CHOIX%"=="3" goto FIN
if "%CHOIX%"=="2" goto SIMULATION
if "%CHOIX%"=="1" goto MANUEL

:MANUEL
echo.
set /p LIT="Numero de lit (ex: LIT-01): "
echo.
echo --- Entrez les signes vitaux ---
set /p FC="FC  - Frequence cardiaque (bpm)  ex: 85  : "
set /p SPO2="SpO2 - Saturation oxygene (%%)     ex: 97  : "
set /p PAS="PAS  - Pression arterielle syst.   ex: 120 : "
set /p PAD="PAD  - Pression arterielle diast.  ex: 80  : "
set /p FR="FR   - Frequence respiratoire      ex: 18  : "
set /p TEMP="Temp - Temperature (C)            ex: 37.2: "
set /p ETCO2="EtCO2 - CO2 expire               ex: 38  : "
set /p GCS="GCS  - Score Glasgow (3-15)       ex: 15  : "
echo.
echo Envoi en cours...

curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"%LIT%\",\"fc\":%FC%,\"spo2\":%SPO2%,\"pas\":%PAS%,\"pad\":%PAD%,\"fr\":%FR%,\"temp\":%TEMP%,\"etco2\":%ETCO2%,\"glasgow\":%GCS%,\"apiKey\":\"REA2024\"}"

echo.
echo ✅ Signes vitaux envoyes pour le lit %LIT%
echo    Verifiez le dashboard: http://localhost:3000
echo.
pause
goto MENU

:SIMULATION
echo.
set /p LIT="Numero de lit (ex: LIT-01): "
echo.
echo Simulation demarree pour le lit %LIT% — Ctrl+C pour arreter
echo.

:LOOP
set /a FC=60 + !random! %% 60
set /a SPO2=94 + !random! %% 6
set /a PAS=100 + !random! %% 60
set /a PAD=60 + !random! %% 30
set /a FR=14 + !random! %% 16
set /a ETCO2=32 + !random! %% 14
set /a GCS=13 + !random! %% 3

set TEMPS=37
set /a DEC=!random! %% 10
set TEMP=%TEMPS%.%DEC%

echo [%time%] Lit %LIT% — FC:%FC% SpO2:%SPO2% PAS:%PAS% PAD:%PAD% FR:%FR% Temp:%TEMP% GCS:%GCS%

curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"%LIT%\",\"fc\":%FC%,\"spo2\":%SPO2%,\"pas\":%PAS%,\"pad\":%PAD%,\"fr\":%FR%,\"temp\":%TEMP%,\"etco2\":%ETCO2%,\"glasgow\":%GCS%,\"apiKey\":\"REA2024\"}" >nul 2>&1

timeout /t 5 /nobreak >nul
goto LOOP

:FIN
echo Au revoir !
pause
