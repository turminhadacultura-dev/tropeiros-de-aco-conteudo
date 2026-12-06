@echo off
rem Abre o projeto no editor do Godot.
cd /d "%~dp0"
for /r "%LOCALAPPDATA%\Microsoft\WinGet\Packages" %%G in (Godot_v4*_win64.exe) do (
  start "" "%%G" --editor --path "%~dp0."
  goto :eof
)
echo Godot 4 nao encontrado. Instale com: winget install GodotEngine.GodotEngine
pause
