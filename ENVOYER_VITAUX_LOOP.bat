@echo off
title SIMULATEUR MONITEURS REA — ENVOI CONTINU
color 0A
echo ================================================
echo   SIMULATEUR VITAUX EN CONTINU — SYSTEME REA
echo   Appuie sur CTRL+C pour arreter
echo ================================================
echo.

:LOOP

echo [%time%] Envoi vitaux tous les lits...
echo.

:: ---- LIT-01 Stable ----
curl -s -X POST http://localhost:5001/api/vitals/push -H "Content-Type: application/json" -d "{\"bedNumber\":\"LIT-01\",\"fc\":78,\"spo2\":97,\"pas\":118,\"pad\":72,\"fr\":16,\"temp\":37.1,\"etco2\":38,\"glasgow\":15,\"apiKey\":\"REA2024\"}" > nul
echo  LIT-01 OK  FC=78  SpO2=97  PAS=118

:: ---- LIT-02 Modere ----
curl -s -X POST http://localhost:5001/api/vitals/push -H "Content-Type: application/json" -d "{\"bedNumber\":\"LIT-02\",\"fc\":102,\"spo2\":94,\"pas\":98,\"pad\":60,\"fr\":24,\"temp\":38.2,\"etco2\":33,\"glasgow\":12,\"apiKey\":\"REA2024\"}" > nul
echo  LIT-02 OK  FC=102 SpO2=94  PAS=98

:: ---- LIT-03 Critique ----
curl -s -X POST http://localhost:5001/api/vitals/push -H "Content-Type: application/json" -d "{\"bedNumber\":\"LIT-03\",\"fc\":135,\"spo2\":88,\"pas\":75,\"pad\":45,\"fr\":34,\"temp\":39.4,\"etco2\":25,\"glasgow\":7,\"apiKey\":\"REA2024\"}" > nul
echo  LIT-03 OK  FC=135 SpO2=88  PAS=75  [CRITIQUE]

:: ---- LIT-04 Desaturation ----
curl -s -X POST http://localhost:5001/api/vitals/push -H "Content-Type: application/json" -d "{\"bedNumber\":\"LIT-04\",\"fc\":115,\"spo2\":85,\"pas\":105,\"pad\":65,\"fr\":28,\"temp\":37.8,\"etco2\":30,\"glasgow\":10,\"apiKey\":\"REA2024\"}" > nul
echo  LIT-04 OK  FC=115 SpO2=85  PAS=105 [DESATURATION]

:: ---- LIT-05 Hypotension ----
curl -s -X POST http://localhost:5001/api/vitals/push -H "Content-Type: application/json" -d "{\"bedNumber\":\"LIT-05\",\"fc\":125,\"spo2\":91,\"pas\":65,\"pad\":40,\"fr\":30,\"temp\":40.1,\"etco2\":22,\"glasgow\":8,\"apiKey\":\"REA2024\"}" > nul
echo  LIT-05 OK  FC=125 SpO2=91  PAS=65  [HYPOTENSION]

:: ---- LIT-06 Bradycardie ----
curl -s -X POST http://localhost:5001/api/vitals/push -H "Content-Type: application/json" -d "{\"bedNumber\":\"LIT-06\",\"fc\":32,\"spo2\":93,\"pas\":88,\"pad\":55,\"fr\":22,\"temp\":36.9,\"etco2\":34,\"glasgow\":13,\"apiKey\":\"REA2024\"}" > nul
echo  LIT-06 OK  FC=32  SpO2=93  PAS=88  [BRADYCARDIE]

:: ---- LIT-07 Post-Op ----
curl -s -X POST http://localhost:5001/api/vitals/push -H "Content-Type: application/json" -d "{\"bedNumber\":\"LIT-07\",\"fc\":72,\"spo2\":98,\"pas\":125,\"pad\":78,\"fr\":15,\"temp\":36.8,\"etco2\":40,\"glasgow\":15,\"apiKey\":\"REA2024\"}" > nul
echo  LIT-07 OK  FC=72  SpO2=98  PAS=125

:: ---- LIT-08 Arret Cardiaque ----
curl -s -X POST http://localhost:5001/api/vitals/push -H "Content-Type: application/json" -d "{\"bedNumber\":\"LIT-08\",\"fc\":15,\"spo2\":82,\"pas\":55,\"pad\":30,\"fr\":4,\"temp\":35.2,\"etco2\":15,\"glasgow\":3,\"apiKey\":\"REA2024\"}" > nul
echo  LIT-08 OK  FC=15  SpO2=82  PAS=55  [ARRET CARDIAQUE !!!]

echo.
echo  Prochain envoi dans 5 secondes...
echo ------------------------------------------------
timeout /t 5 /nobreak > nul

goto LOOP
