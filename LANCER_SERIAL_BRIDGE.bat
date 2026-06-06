@echo off
echo ========================================
echo   INSTALLATION + LANCEMENT SERIAL BRIDGE
echo ========================================

pip install pyserial >nul 2>&1
if errorlevel 1 (
    pip3 install pyserial >nul 2>&1
)

echo [OK] pyserial installé
echo.
python SERIAL_BRIDGE.py
pause
