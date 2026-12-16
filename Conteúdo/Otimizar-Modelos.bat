@echo off
chcp 65001 >nul
rem Otimiza para o jogo os modelos do Blender das pastas de Conteudo (Tropeiro-Sapo, Mula-D e as novas).
rem Saida: Conteudo\Modelos-Jogo\<pasta>\  e a lista em Conteudo\arte\Design\Modelos-Otimizados.md
rem Uso:  duplo clique              -> so os modelos novos ou mudados
rem       Otimizar-Modelos.bat tudo -> refaz todos
cd /d "%~dp0"
set BL=
for /d %%B in ("C:\Program Files\Blender Foundation\Blender*") do set "BL=%%B\blender.exe"
if not defined BL (
  echo Blender nao encontrado. Instale com: winget install BlenderFoundation.Blender
  pause
  goto :eof
)
echo Usando %BL%
echo.
set PYTHONUNBUFFERED=1
"%BL%" -b --factory-startup --python "_tools\modelos\otimizar_modelos.py" -- %*
echo.
pause
