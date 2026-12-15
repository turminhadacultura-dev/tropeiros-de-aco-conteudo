# O PC de teste: roda na RTX 3060 (o desktop). Fica de olho na pasta de
# pedidos (que chega pelo OneDrive), roda o Godot e devolve o resultado.
#
# Para deixar rodando: duplo clique em `TESTES-3060.bat` na raiz do PROJETO.
# Para uma rodada sozinha (sem ficar de guarda): duplo clique no mesmo .bat.
#
# O que ele roda:
#   selftest — o autoteste (headless, sem janela)
#   bench    — a medicao de desempenho (precisa da janela: mede a GPU)
#
# Atencao: o autoteste demora ~5 min desde a Etapa 16 (o teste do trem monta a
# linha de ferro inteira). O stdout do Godot vai bufferizado: durante o teste o
# arquivo de saida parece parado, mas o teste esta rodando.
param(
	[switch]$UmaVez
)

$ErrorActionPreference = "Continue"
. (Join-Path $PSScriptRoot "comum.ps1")

New-Dir $DirPedidos
New-Dir $DirRespostas

function Batimento {
	Set-Content -Path $ArqBatimento -Value ((Get-Date).ToString('o')) -Encoding UTF8
}

# Roda o Godot e devolve a saida (texto) + o codigo de saida.
function Roda-Godot {
	param([string]$Modo)
	$godot = Get-Godot
	if (-not $godot) { return @("", "Godot nao encontrado neste PC", 3) }
	$saida = Join-Path $env:TEMP ("teste3060-" + [guid]::NewGuid().ToString("N") + ".txt")
	# O Start-Process do PowerShell 5.1 nao poe aspas nos argumentos: o caminho do
	# jogo tem espaco ("Tropeiros de Aco"), entao as aspas vao aqui, na mao.
	$jogoArg = "`"$Jogo`""
	# O import antes de tudo: um script novo (com class_name) so e reconhecido
	# depois do --import, que reescreve o cache de classes globais. Sem isso o
	# autoteste quebra com "Could not find type ..." quando o OneDrive traz
	# scripts novos para este PC.
	Start-Process -FilePath $godot -ArgumentList @("--headless", "--path", $jogoArg, "--import") `
		-WorkingDirectory $Jogo -Wait -WindowStyle Hidden | Out-Null
	$args = @("--path", $jogoArg, "--", "--$Modo")
	if ($Modo -eq "selftest") { $args = @("--headless", "--path", $jogoArg, "--", "--selftest") }
	else {
		# O bench precisa da GPU: usa o executavel normal (com janela) e nao o console.
		$godot = Get-GodotExec
	}
	$p = Start-Process -FilePath $godot -ArgumentList $args -WorkingDirectory $Jogo `
		-RedirectStandardOutput $saida -RedirectStandardError "$saida.err" -PassThru
	# Enquanto o Godot roda, o batimento continua: e o que avisa ao notebook que
	# o PC de teste esta vivo (o teste pode levar minutos).
	# O limite e folgado: com o teste do trem (Etapa 16) o autoteste leva uns
	# 5-10 min, e mais na 3060 se ela estiver ocupada.
	$limite = (Get-Date).AddSeconds(1800)
	while (-not $p.HasExited -and (Get-Date) -lt $limite) {
		Batimento
		Start-Sleep -Seconds 2
	}
	if (-not $p.HasExited) {
		try { $p.Kill() } catch { }
		Remove-Item $saida, "$saida.err" -Force -ErrorAction SilentlyContinue
		return @("", "O $Modo nao terminou em 1800 s", 3)
	}
	$txt = (Get-Content $saida -Raw -ErrorAction SilentlyContinue) + (Get-Content "$saida.err" -Raw -ErrorAction SilentlyContinue)
	Remove-Item $saida, "$saida.err" -Force -ErrorAction SilentlyContinue
	return @($txt, "", 0)
}

function Atende-Pedido {
	param([string]$Arquivo)
	$conteudo = Get-Content $Arquivo -Raw -ErrorAction SilentlyContinue
	if (-not $conteudo) { return }
	$id = ([regex]::Match($conteudo, "(?m)^id=(.+)$")).Groups[1].Value.Trim()
	$cmds = ([regex]::Match($conteudo, "(?m)^comandos=(.+)$")).Groups[1].Value.Trim()
	if (-not $id) { Remove-Item $Arquivo -Force -ErrorAction SilentlyContinue; return }

	Write-Host "[$((Get-Date).ToString('HH:mm:ss'))] pedido $id ($cmds) - rodando no $env:COMPUTERNAME"
	# O cliente reenvia o pedido de tempos em tempos (o OneDrive as vezes
	# engole um arquivo novo). Se ja existe resposta para esse id, o pedido e
	# repetido: apaga e nao roda o teste de novo.
	if (Test-Path (Join-Path $DirRespostas "resposta-$id.txt")) {
		Write-Host "[$((Get-Date).ToString('HH:mm:ss'))] pedido $id repetido (ja tem resposta): descartado"
		Remove-Item $Arquivo -Force -ErrorAction SilentlyContinue
		return
	}
	$relatorio = @()
	$codigo = 0
	foreach ($c in ($cmds -split ",")) {
		$c = $c.Trim()
		if (-not $c) { continue }
		# O Godot em headless as vezes cai no meio do teste (ja aconteceu neste
		# projeto). Se a rodada nao termina com "RESULTADO", ela parou no meio:
		# tenta de novo, ate duas vezes.
		$tenta = 0
		while ($true) {
			$tenta++
			$r = Roda-Godot -Modo $c
			$texto = $r[0]
			# O autoteste termina com "RESULTADO"; o bench, com a linha "BENCH  quadros=".
			$terminou = ($texto -match "RESULTADO") -or (($c -eq "bench") -and ($texto -match "BENCH\s+quadros="))
			if ($terminou -or $tenta -ge 2 -or $r[2] -ne 0) { break }
			Write-Host "[$((Get-Date).ToString('HH:mm:ss'))] a rodada de $c nao terminou (o Godot caiu?): tentando de novo"
			Batimento
		}
		$relatorio += "===== $c ====="
		$relatorio += $texto
		if ($r[2] -ne 0) { $codigo = $r[2] }
		if (-not $terminou) {
			$relatorio += ""
			$relatorio += "ATENCAO: a rodada de $c nao chegou ao fim (RESULTADO ausente). O Godot caiu no meio do teste."
			$codigo = 4
		}
	}

	# O autoteste: o codigo de saida e o numero de falhas comparadas com o baseline.
	if ($codigo -eq 0) {
		$txt = $relatorio -join "`n"
		$falhas = @([regex]::Matches($txt, "(?m)^\s*FALHA .+$"))
		if ($falhas.Count -gt 0) {
			$relatorio += ""
			$relatorio += "FALHAS: $($falhas.Count)"
			foreach ($f in $falhas) { $relatorio += $f.Value.Trim() }
		}
		if ($txt -match "(Parse Error|SCRIPT ERROR)") {
			$relatorio += ""
			$relatorio += "ERRO DE SCRIPT no teste."
			$codigo = 2
		}
	}

	$destino = Join-Path $DirRespostas "resposta-$id.txt"
	@(
		"id=$id"
		"pc=$env:COMPUTERNAME"
		"codigo=$codigo"
		"fim=$((Get-Date).ToString('o'))"
		"---saida---"
		($relatorio -join "`n")
	) | Set-Content -Path $destino -Encoding UTF8

	Write-Host "[$((Get-Date).ToString('HH:mm:ss'))] resposta $id gravada (codigo=$codigo)"
	Remove-Item $Arquivo -Force -ErrorAction SilentlyContinue
}

Batimento
Write-Host "PC de teste: $env:COMPUTERNAME"
Write-Host "Jogo: $Jogo"
Write-Host "Pedidos: $DirPedidos"
Write-Host "De olho. Ctrl+C para parar."

while ($true) {
	Batimento
	# Limpa as respostas velhas: se o notebook desistiu de esperar, a resposta
	# dele fica na pasta para sempre. So some arquivo da pasta de respostas com
	# mais de uma hora.
	$velhas = @(Get-ChildItem $DirRespostas -Filter "resposta-*.txt" -ErrorAction SilentlyContinue |
		Where-Object { $_.LastWriteTime -lt (Get-Date).AddHours(-1) })
	foreach ($v in $velhas) { Remove-Item -LiteralPath $v.FullName -Force -ErrorAction SilentlyContinue }
	$pedidos = @(Get-ChildItem $DirPedidos -Filter "pedido-*.txt" -ErrorAction SilentlyContinue)
	foreach ($p in $pedidos) {
		try { Atende-Pedido -Arquivo $p.FullName } catch { Write-Warning $_ }
	}
	if ($UmaVez -and $pedidos.Count -eq 0) { break }
	Start-Sleep -Seconds 2
}
