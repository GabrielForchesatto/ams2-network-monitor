@echo off
powershell -NoProfile -Command "$p = Get-Content '%~dp0dados\monitor.pid' -ErrorAction SilentlyContinue; if ($p) { Stop-Process -Id $p -ErrorAction SilentlyContinue; 'Monitor parado.' } else { 'Monitor nao estava rodando.' }"
timeout /t 3 >nul
