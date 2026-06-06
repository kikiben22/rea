@echo off
chcp 65001 > nul
title REA — Arrêt des services
color 0C

echo.
echo [REA] Arrêt de tous les services...
echo.

taskkill /F /FI "WINDOWTITLE eq REA*" > nul 2>&1
taskkill /F /IM mongod.exe > nul 2>&1
taskkill /F /IM node.exe > nul 2>&1
taskkill /F /IM python.exe > nul 2>&1
taskkill /F /IM uvicorn.exe > nul 2>&1

echo [OK] Tous les services REA arrêtés.
timeout /t 2
