@echo off
REM Lance l'environnement DEV (le code est modifiable en direct et mode debug)
cd /d "%~dp0"
docker compose -f compose.dev.yaml up --build
pause