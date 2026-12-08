@echo off
rem ============================================================================
rem  TESTES-3060.bat - roda no DESKTOP (RTX 3060), que e o PC de teste.
rem
rem  O que faz: fica de olho na pasta .claude\testes\pedidos (que chega pelo
rem  OneDrive) e, quando alguem pede, roda o autoteste e o bench do jogo AQUI,
rem  na 3060, e devolve o resultado.
rem
rem  Para deixar rodando: de duplo clique e deixa a janela aberta.
rem  Para uma rodada e sair:   de duplo clique de novo (ou rode com "uma-vez").
rem
rem  Se voce mexeu no codigo do guarda, feche esta janela e abra de novo: e o
rem  jeito de ele pegar a versao nova.
rem ============================================================================
cd /d "%~dp0"
title Testes - PC de teste (RTX 3060)

if "%1"=="uma-vez" (
    powershell -NoProfile -ExecutionPolicy Bypass -File ".claude\testes\trabalhador.ps1" -UmaVez
    echo.
    pause
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File ".claude\testes\trabalhador.ps1"
