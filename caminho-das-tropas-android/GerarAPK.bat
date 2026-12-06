@echo off
rem Sincroniza com a pasta principal, roda o autoteste e gera build\CaminhoDasTropas.apk
cd /d "%~dp0"
python mobile\sincronizar.py --apk
pause
