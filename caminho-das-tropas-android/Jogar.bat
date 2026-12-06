@echo off
rem Abre o jogo Caminho das Tropas (Godot 4.7 instalado via winget).
rem Antes, importa os modelos novos do Blender (art\modelos): sem isso o jogo nao os enxerga.
cd /d "%~dp0"
tasklist /FI "IMAGENAME eq Godot_v4.7.2-stable_win64.exe" 2>nul | find /i "Godot" >nul
if not errorlevel 1 (
  echo O jogo ja esta aberto em outra janela.
  timeout /t 4 >nul
  goto :eof
)
echo Abrindo o Caminho das Tropas, aguarde alguns segundos...
for /r "%LOCALAPPDATA%\Microsoft\WinGet\Packages" %%C in (Godot_v4*_win64_console.exe) do (
  "%%C" --headless --path "%~dp0." --import >nul 2>&1
  goto :abrir
)
:abrir
for /r "%LOCALAPPDATA%\Microsoft\WinGet\Packages" %%G in (Godot_v4*_win64.exe) do (
  start "" "%%G" --path "%~dp0."
  goto :eof
)
echo Godot 4 nao encontrado. Instale com: winget install GodotEngine.GodotEngine
pause
