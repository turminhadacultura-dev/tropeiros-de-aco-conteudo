@echo off
cd /d "%~dp0"
start "" "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --factory-startup "Tropeiro-Sapo.blend" -P "Montagem.py"
