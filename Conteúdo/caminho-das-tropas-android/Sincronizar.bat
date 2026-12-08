@echo off
rem Traz para a versao Android o que mudou na pasta principal do jogo.
cd /d "%~dp0"
python mobile\sincronizar.py
pause
