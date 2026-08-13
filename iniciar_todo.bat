@echo off
title Iniciar HomeTask Smartwatch & REST API Server
echo =======================================================
echo    Iniciando Servidor REST API y App Smartwatch...
echo =======================================================
echo.

echo 1. Iniciando servidor REST API en puerto 3000...
start "HomeTask REST API Server" cmd /k "cd /d %~dp0server && node server.js"

timeout /t 3 /nobreak > nul

echo 2. Abriendo panel de control de administracion...
start http://localhost:3000/admin

echo 3. Lanzando Aplicacion Flutter en Chrome...
cd /d %~dp0Aplicaci-n_Task
flutter run -d chrome

pause
