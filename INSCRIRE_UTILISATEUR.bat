@echo off
chcp 65001 >nul
echo.
echo ╔══════════════════════════════════════════════════╗
echo ║     REA SYSTEM — INSCRIPTION UTILISATEUR         ║
echo ╚══════════════════════════════════════════════════╝
echo.

:MENU
echo  Choisissez le role a inscrire:
echo  [1] Medecin Reanimateur
echo  [2] Infirmier(ere)
echo  [3] Interne
echo  [4] Quitter
echo.
set /p CHOIX="Votre choix (1/2/3/4): "

if "%CHOIX%"=="4" goto FIN
if "%CHOIX%"=="1" set ROLE=MEDECIN_REANIMATEUR && set ROLE_NOM=Medecin Reanimateur
if "%CHOIX%"=="2" set ROLE=INFIRMIER && set ROLE_NOM=Infirmier
if "%CHOIX%"=="3" set ROLE=INTERNE && set ROLE_NOM=Interne

echo.
echo --- Inscription : %ROLE_NOM% ---
echo.
set /p PRENOM="Prenom       : "
set /p NOM="Nom          : "
set /p EMAIL="Email        : "
set /p PASSWORD="Mot de passe : "
set /p PHONE="Telephone    : "
set /p SPEC="Specialite   : "

echo.
echo Envoi de la requete...
echo.

curl -s -X POST http://localhost:5001/api/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"firstName\":\"%PRENOM%\",\"lastName\":\"%NOM%\",\"email\":\"%EMAIL%\",\"password\":\"%PASSWORD%\",\"role\":\"%ROLE%\",\"phone\":\"%PHONE%\",\"speciality\":\"%SPEC%\",\"unit\":\"REA\"}" ^
  > response.tmp 2>&1

type response.tmp
echo.

findstr /C:"cree" response.tmp >nul 2>&1
if %errorlevel%==0 (
  echo ✅ Inscription reussie ! Connectez-vous sur http://localhost:3000
) else (
  findstr /C:"deja" response.tmp >nul 2>&1
  if %errorlevel%==0 (
    echo ⚠️  Email deja utilise. Essayez un autre email.
  ) else (
    echo ❌ Erreur. Verifiez que le backend tourne sur le port 5001.
  )
)

del response.tmp >nul 2>&1
echo.
echo ──────────────────────────────────────────────────
echo.
goto MENU

:FIN
echo Au revoir !
pause
