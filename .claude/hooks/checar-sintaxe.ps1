# Hook PostToolUse: confere a sintaxe de qualquer .gd editado, na hora.
# O Godot faz o parse em 0,2 s — bem mais rápido que rodar o jogo inteiro.
# Se o arquivo não compilar, sai com código 2 e o erro vai para o Claude.
$ErrorActionPreference = "Continue"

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

# O hook recebe os arquivos tocados em CLAUDE_FILE_PATHS (JSON).
$alvos = @()
try { $alvos = @($env:CLAUDE_FILE_PATHS | ConvertFrom-Json) } catch { }
$alvos = $alvos | Where-Object { $_ -like "*.gd" }
if (-not $alvos) { exit 0 }

$jogo = Join-Path (Split-Path $PSScriptRoot -Parent | Split-Path -Parent) ("Tropeiros de A" + [char]0xE7 + "o")
$godot = acha-godot
if (-not $godot) { exit 0 }

foreach ($a in $alvos) {
	if (-not (Test-Path $a)) { continue }
	# So scripts do proprio jogo: o parse tem de rodar DENTRO do projeto, senao
	# o Godot nao acha as classes globais (MeshBuf, Modelos...) e acusa erro em
	# arquivo bom.
	if (-not $a.StartsWith($jogo)) { continue }
	$rel = $a.Substring($jogo.Length).TrimStart('\', '/').Replace('\', '/')
	$saida = & $godot --headless --path $jogo --check-only --script ("res://" + $rel) 2>&1 | Out-String
	if ($LASTEXITCODE -ne 0 -and $saida -match "(Parse Error|SCRIPT ERROR)") {
		Write-Error "ERRO DE SINTAXE em $rel`n$saida"
		exit 2
	}
}
exit 0
