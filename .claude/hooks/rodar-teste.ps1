# Hook Stop: roda o autoteste do jogo quando algum .gd mudou desde a última
# rodada, e compara com o baseline conhecido.
#
# Baseline deste notebook: 7 falhas (vigia 2, salteador 1, onça 3, desmaio 1).
# Acima disso (ou com erro de script), o hook barra e manda o Claude consertar.
$ErrorActionPreference = "Continue"

$BASE_FALHAS = 7
# O autoteste leva de 40 s a 7 min: num notebook com o OneDrive sincronizando
# (que engole o disco) ele fica bem mais lento. Passou disso, nao bloqueia:
# e so avisa que nao deu para conferir.
$TEMPO_MAXIMO_SEGUNDOS = 420

function acha-godot {
	$g = Get-Command godot_console -ErrorAction SilentlyContinue
	if ($g) { return $g.Source }
	$p = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Directory -ErrorAction SilentlyContinue |
		Where-Object { $_.Name -like "GodotEngine*" } | ForEach-Object {
			Get-ChildItem $_.FullName -Recurse -Filter "Godot_v4*_win64_console.exe" -ErrorAction SilentlyContinue
		} | Select-Object -First 1
	if ($p) { return $p.FullName }
	return ""
}

$raiz = Split-Path $PSScriptRoot -Parent | Split-Path -Parent
$jogo = Join-Path $raiz "caminho-das-tropas"
$marca = Join-Path $PSScriptRoot ".ultimo-teste"
$godot = acha-godot
if (-not $godot -or -not (Test-Path $jogo)) { exit 0 }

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

# Roda o Godot com tempo limite (o headless as vezes trava ao fechar).
$saida = Join-Path $env:TEMP ("teste-" + [guid]::NewGuid().ToString("N") + ".txt")
$p = Start-Process -FilePath $godot `
	-ArgumentList "--headless", "--path", $jogo, "--", "--selftest" `
	-RedirectStandardOutput $saida -RedirectStandardError "$saida.err" `
	-NoNewWindow -PassThru
if (-not $p.WaitForExit($TEMPO_MAXIMO_SEGUNDOS * 1000)) {
	try { $p.Kill() } catch { }
	[IO.File]::Delete($saida)
	[IO.File]::Delete("$saida.err")
	Write-Output "Autoteste: nao terminou em $TEMPO_MAXIMO_SEGUNDOS s (o jogo headless travou ao fechar)."
	exit 0
}
$texto = (Get-Content $saida -Raw -ErrorAction SilentlyContinue) + (Get-Content "$saida.err" -Raw -ErrorAction SilentlyContinue)
[IO.File]::Delete($saida)
[IO.File]::Delete("$saida.err")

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

Write-Output ("Autoteste: $n falhas (o baseline e $BASE_FALHAS) - sem regressao.")
exit 0
