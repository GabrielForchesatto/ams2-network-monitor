@echo off
start "" /min powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0monitor.ps1"
echo Monitor de rede iniciado (fica em segundo plano).
timeout /t 3 >nul
