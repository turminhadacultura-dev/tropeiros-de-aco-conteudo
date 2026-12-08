# Arquivos compartilhados entre o notebook e o PC de teste (a RTX 3060).
#
# O transporte é o OneDrive: o notebook deixa um "pedido" na pasta `pedidos\`
# e o PC de teste (que roda o `trabalhador.ps1`) pega o pedido, roda o Godot
# e devolve o resultado na pasta `respostas\`.
#
# Por que não SSH: os dois PCs estão na mesma rede, mas o desktop não responde
# a ping/SMB (firewall). O OneDrive já sincroniza a pasta do projeto, então
# não é preciso abrir nada no firewall nem pedir privilégio de administrador.

$Raiz = Split-Path $PSScriptRoot -Parent | Split-Path -Parent
$Jogo = Join-Path $Raiz ("Tropeiros de A" + [char]0xE7 + "o")
$DirPedidos = Join-Path $PSScriptRoot "pedidos"
$DirRespostas = Join-Path $PSScriptRoot "respostas"
# O batimento tem o nome da maquina: se os dois PCs usassem o mesmo arquivo, o
# OneDrive criaria copias de conflito ("batimento (2).txt") toda vez que os dois
# escrevessem. Cada um no seu nome, sem conflito.
$ArqBatimento = Join-Path $PSScriptRoot "batimento-$env:COMPUTERNAME.txt"

function New-Dir {
	param([string]$Caminho)
	if (-not (Test-Path $Caminho)) {
		New-Item -ItemType Directory -Path $Caminho -Force | Out-Null
	}
}

function Get-Godot {
	$g = Get-Command godot_console -ErrorAction SilentlyContinue
	if ($g) { return $g.Source }
	$p = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Directory -ErrorAction SilentlyContinue |
		Where-Object { $_.Name -like "GodotEngine*" } | ForEach-Object {
			Get-ChildItem $_.FullName -Recurse -Filter "Godot_v4*_win64_console.exe" -ErrorAction SilentlyContinue
		} | Select-Object -First 1
	if ($p) { return $p.FullName }
	return ""
}

# O console e o executável normal: o bench precisa da janela (ele mede a GPU),
# o autoteste roda sem ela.
function Get-GodotExec {
	$c = Get-Godot
	if (-not $c) { return "" }
	$normal = $c -replace "_console\.exe$", ".exe"
	if (Test-Path $normal) { return $normal }
	return $c
}
