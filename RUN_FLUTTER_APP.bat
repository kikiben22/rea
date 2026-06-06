@echo off
title RUN FLUTTER APP — REA MOBILE
color 0A
echo ================================================
echo   LANCEMENT REA MONITOR SUR TELEPHONE
echo ================================================
echo.

set PATH=C:\flutter\bin;%PATH%
cd /d C:\Users\DELL\rea\mobile_flutter

echo [1/3] Installation dependances...
flutter pub get

echo.
echo [2/3] Verification telephone...
flutter devices

echo.
echo [3/3] Lancement sur le telephone...
flutter run -d R94X601F7JR

pause
