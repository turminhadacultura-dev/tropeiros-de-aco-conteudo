# Hook Stop: roda o autoteste do jogo quando algum .gd mudou desde a última
# rodada, e compara com o baseline conhecido.
#
# **Os testes rodam no PC de teste (o desktop RTX 3060), não neste notebook.**
# O pedido vai pelo OneDrive (a pasta do projeto é a mesma nos dois PCs) e a
# resposta volta pelo mesmo caminho. Ver `.claude\testes\`.
#
# Baseline: 7 falhas (vigia 2, salteador 1, onça 3, desmaio 1).
# Acima disso (ou com erro de script), o hook barra e manda o Claude consertar.
$ErrorActionPreference = "Continue"
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$BASE_FALHAS = 7
# Tempo que o hook espera a resposta do PC de teste (o pedido + o teste + o
# OneDrive). O limite do hook no settings.json precisa ser maior que isso
# (esta em 900 s; ver ajustes-hooks.json).
$TEMPO_ESPERA_PC_TESTE = 1500

$raiz = Split-Path $PSScriptRoot -Parent | Split-Path -Parent
$jogo = Join-Path $raiz ("Tropeiros de A" + [char]0xE7 + "o")
$marca = Join-Path $PSScriptRoot ".ultimo-teste"
# O Godot nao precisa estar aqui: quem roda o teste e o PC de teste (a 3060).
if (-not (Test-Path $jogo)) { exit 0 }

# O .gd mais recente (scripts e shaders) e o marcador da última rodada.
# O marcador guarda ticks (inteiro): horario local x UTC daria 3 h de diferenca.
$arquivos = Get-ChildItem (Join-Path $jogo "scripts") -Recurse -File -Include *.gd,*.gdshader -ErrorAction SilentlyContinue
if (-not $arquivos) { exit 0 }
$maisNovo = ($arquivos | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1).LastWriteTimeUtc.Ticks

$antes = 0
if (Test-Path $marca) {
	[void][int64]::TryParse((Get-Content $marca -Raw).Trim(), [ref]$antes)
}
if ($antes -gt 0 -and $maisNovo -le $antes) { exit 0 }

# Os testes rodam no PC de teste (o desktop RTX 3060). O pedido vai pelo
# OneDrive e a resposta volta pelo mesmo caminho.
$dirTestes = Join-Path (Split-Path $PSScriptRoot -Parent) "testes"
$pedir = Join-Path $dirTestes "pedir.ps1"
if (-not (Test-Path $pedir)) { exit 0 }

# O PC de teste avisa que esta vivo reescrevendo um arquivo a cada ~2 s. Se
# nenhum batimento estiver fresco, o guarda nao esta rodando: nao adianta mandar
# o pedido (ele ficaria esperando).
#
# Quem manda no teste e a 3060: se houver batimento de OUTRA maquina, ele vale
# primeiro, mesmo que aqui tambem exista um guarda rodando. O batimento local
# so entra como reserva, para o caso do Claude Code estar rodando na propria
# 3060 (ai o guarda e local e responde na hora). O prazo e folgado (240 s)
# porque o OneDrive entrega o batimento com atraso.
$batRemoto = $null; $idadeRemoto = 999999
$batLocal = $null; $idadeLocal = 999999
foreach ($b in @(Get-ChildItem $dirTestes -Filter "batimento*.txt" -ErrorAction SilentlyContinue)) {
	$i = 999999
	try {
		$i = [int]((Get-Date) - [datetime]::Parse((Get-Content $b.FullName -Raw).Trim())).TotalSeconds
	} catch { }
	if ($b.Name -like "*$env:COMPUTERNAME*") {
		if ($i -lt $idadeLocal) { $batLocal = $b; $idadeLocal = $i }
	} else {
		if ($i -lt $idadeRemoto) { $batRemoto = $b; $idadeRemoto = $i }
	}
}
$idade = $idadeRemoto
if ($idade -gt 240 -and $idadeLocal -le 240) { $idade = $idadeLocal }
if ($idade -gt 240) {
	if ($idade -eq 999999) {
		Write-Output "Autoteste: o PC de teste (RTX 3060) nao esta de guarda. Rode o TESTES-3060.bat no desktop."
	} else {
		Write-Output "Autoteste: o PC de teste (RTX 3060) parou de responder (ha $idade s). Rode o TESTES-3060.bat no desktop."
	}
	exit 0
}

$saidaPedido = Join-Path $env:TEMP ("pedido-" + [guid]::NewGuid().ToString("N") + ".txt")
$pp = Start-Process -FilePath "powershell" `
	-ArgumentList "-NoProfile", "-File", "`"$pedir`"", "-SoSelftest", "-EsperaSegundos", $TEMPO_ESPERA_PC_TESTE `
	-RedirectStandardOutput $saidaPedido -RedirectStandardError "$saidaPedido.err" `
	-NoNewWindow -PassThru
$terminou = $pp.WaitForExit(($TEMPO_ESPERA_PC_TESTE + 60) * 1000)
if (-not $terminou) { try { $pp.Kill() } catch { } }
$texto = (Get-Content $saidaPedido -Raw -Encoding UTF8 -ErrorAction SilentlyContinue) + (Get-Content "$saidaPedido.err" -Raw -Encoding UTF8 -ErrorAction SilentlyContinue)
[IO.File]::Delete($saidaPedido)
[IO.File]::Delete("$saidaPedido.err")

if (-not $terminou) {
	Write-Output "Autoteste: o PC de teste (RTX 3060) nao respondeu a tempo."
	exit 0
}
if ($pp.ExitCode -eq 3) {
	Write-Output ("Autoteste: o PC de teste (RTX 3060) nao respondeu.`n" + $texto)
	exit 0
}

[IO.File]::WriteAllText($marca, [string]$maisNovo)

if ($texto -match "(Parse Error|SCRIPT ERROR)") {
	Write-Error "ERRO DE SCRIPT no autoteste:`n$texto"
	exit 2
}

$falhas = @([regex]::Matches($texto, "(?m)^\s*FALHA .+$") | ForEach-Object { $_.Value.Trim() })
$n = $falhas.Count
if ($n -gt $BASE_FALHAS) {
	Write-Error ("AUTOTESTE com $n falhas (o baseline e $BASE_FALHAS). As novas:`n" + ($falhas -join "`n"))
	exit 2
}

Write-Output ("Autoteste (na RTX 3060): $n falhas (o baseline e $BASE_FALHAS) - sem regressao.")
exit 0
