@echo off
echo ================================================
echo   ENVOI SIGNES VITAUX — SYSTEME REA
echo ================================================
echo.

:: LIT-01 — Patient Stable
echo [LIT-01] Patient Stable...
curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"LIT-01\",\"fc\":78,\"spo2\":97,\"pas\":118,\"pad\":72,\"fr\":16,\"temp\":37.1,\"etco2\":38,\"glasgow\":15,\"apiKey\":\"REA2024\"}"
echo.

:: LIT-02 — Patient Modere
echo [LIT-02] Patient Modere...
curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"LIT-02\",\"fc\":102,\"spo2\":94,\"pas\":98,\"pad\":60,\"fr\":24,\"temp\":38.2,\"etco2\":33,\"glasgow\":12,\"apiKey\":\"REA2024\"}"
echo.

:: LIT-03 — Patient Critique
echo [LIT-03] Patient Critique...
curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"LIT-03\",\"fc\":135,\"spo2\":88,\"pas\":75,\"pad\":45,\"fr\":34,\"temp\":39.4,\"etco2\":25,\"glasgow\":7,\"apiKey\":\"REA2024\"}"
echo.

:: LIT-04 — Desaturation SpO2
echo [LIT-04] Desaturation SpO2...
curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"LIT-04\",\"fc\":115,\"spo2\":85,\"pas\":105,\"pad\":65,\"fr\":28,\"temp\":37.8,\"etco2\":30,\"glasgow\":10,\"apiKey\":\"REA2024\"}"
echo.

:: LIT-05 — Hypotension Severe
echo [LIT-05] Hypotension Severe...
curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"LIT-05\",\"fc\":125,\"spo2\":91,\"pas\":65,\"pad\":40,\"fr\":30,\"temp\":40.1,\"etco2\":22,\"glasgow\":8,\"apiKey\":\"REA2024\"}"
echo.

:: LIT-06 — Bradycardie
echo [LIT-06] Bradycardie...
curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"LIT-06\",\"fc\":32,\"spo2\":93,\"pas\":88,\"pad\":55,\"fr\":22,\"temp\":36.9,\"etco2\":34,\"glasgow\":13,\"apiKey\":\"REA2024\"}"
echo.

:: LIT-07 — Patient Stable Post-Op
echo [LIT-07] Patient Stable Post-Op...
curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"LIT-07\",\"fc\":72,\"spo2\":98,\"pas\":125,\"pad\":78,\"fr\":15,\"temp\":36.8,\"etco2\":40,\"glasgow\":15,\"apiKey\":\"REA2024\"}"
echo.

:: LIT-08 — Arret Cardiaque
echo [LIT-08] Arret Cardiaque CRITIQUE...
curl -s -X POST http://localhost:5001/api/vitals/push ^
  -H "Content-Type: application/json" ^
  -d "{\"bedNumber\":\"LIT-08\",\"fc\":15,\"spo2\":82,\"pas\":55,\"pad\":30,\"fr\":4,\"temp\":35.2,\"etco2\":15,\"glasgow\":3,\"apiKey\":\"REA2024\"}"
echo.

echo ================================================
echo   TOUS LES VITAUX ENVOYES !
echo   Verifiez le dashboard : http://localhost:3000
echo ================================================
pause
