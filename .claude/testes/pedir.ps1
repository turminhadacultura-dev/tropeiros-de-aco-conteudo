# Cliente do teste: roda no notebook (ou em qualquer PC) e pede que o **PC de
# teste** (a RTX 3060) rode o autoteste e o bench, devolvendo o resultado.
#
# Uso:
#   powershell -File .claude\testes\pedir.ps1                 # autoteste + bench
#   powershell -File .claude\testes\pedir.ps1 -SoSelftest     # só o autoteste
#   powershell -File .claude\testes\pedir.ps1 -SoBench        # só o bench
#
# Devolve: 0 se deu tudo certo, 2 se o teste falhou (regressão), 3 se o PC de
# teste não respondeu.
param(
	[switch]$SoSelftest,
	[switch]$SoBench,
	[int]$EsperaSegundos = 900
)

$ErrorActionPreference = "Continue"
# O texto do Godot e do relatorio vem em UTF-8: sem isto o console mostra
# "vǦ" no lugar de "vê".
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }
. (Join-Path $PSScriptRoot "comum.ps1")

New-Dir $DirPedidos
New-Dir $DirRespostas

# O PC de teste está ligado? O batimento é um arquivo que ele reescreve a cada
# volta do laço (a cada ~2 s). Vale o mais recente QUE NÃO SEJA DESTA MÁQUINA:
# um trabalhador rodado aqui não conta como PC de teste.
$batimento = ""
$maisNovo = $null
foreach ($b in @(Get-ChildItem $PSScriptRoot -Filter "batimento*.txt" -ErrorAction SilentlyContinue)) {
	if ($b.Name -like "*$env:COMPUTERNAME*") { continue }
	if (-not $maisNovo -or $b.LastWriteTime -gt $maisNovo.LastWriteTime) { $maisNovo = $b }
}
if ($maisNovo) { $batimento = (Get-Content $maisNovo.FullName -Raw -ErrorAction SilentlyContinue) }

$id = (Get-Date).ToString("yyyyMMdd-HHmmss-fff")
$resposta = Join-Path $DirRespostas "resposta-$id.txt"

$comandos = @()
if (-not $SoBench) { $comandos += "selftest" }
if (-not $SoSelftest) { $comandos += "bench" }

function Envia-Pedido {
	param([int]$Tentativa)
	# Cada tentativa e um arquivo novo: o OneDrive as vezes engole um arquivo
	# recem-criado, e reescrever o mesmo pode acabar em "nao pode sobrescrever"
	# quando a copia do outro PC ja apagou ele.
	$arq = Join-Path $DirPedidos "pedido-$id-$Tentativa.txt"
	@(
		"id=$id"
		"comandos=$($comandos -join ',')"
		"origem=$env:COMPUTERNAME"
		"criado=$((Get-Date).ToString('o'))"
		"tentativa=$Tentativa"
	) | Set-Content -Path $arq -Encoding UTF8
	return $arq
}

$tentativa = 0
$pedidos = @()
$ultimoArquivo = Envia-Pedido -Tentativa $tentativa
$pedidos += $ultimoArquivo

Write-Output "Pedido $id enviado ao PC de teste. Esperando (limite ${EsperaSegundos}s)..."
$limite = (Get-Date).AddSeconds($EsperaSegundos)
$ultimoEnvio = Get-Date
while ((Get-Date) -lt $limite) {
	if (Test-Path $resposta) {
		Start-Sleep -Milliseconds 400   # deixa o OneDrive terminar de baixar
		$texto = Get-Content $resposta -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
		foreach ($p in $pedidos) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
		Remove-Item $resposta -Force -ErrorAction SilentlyContinue
		$m = [regex]::Match($texto, "(?m)^codigo=(\d+)")
		$saida = [regex]::Match($texto, "(?s)^.*?---saida---\r?\n(.*)$")
		if ($saida.Success) { Write-Output $saida.Groups[1].Value }
		$codigo = if ($m.Success) { [int]$m.Groups[1].Value } else { 0 }
		exit $codigo
	}
	# Se o pedido nao chegou no PC de teste (o OneDrive engoliu o arquivo),
	# mandamos outro: um arquivo novo, com o mesmo id. O guarda ve que ja
	# existe resposta para esse id e nao roda o teste de novo.
	#
	# So reenviamos enquanto o pedido NAO tiver sido consumido: quando o PC de
	# teste apaga o pedido, o OneDrive traz a exclusao de volta e o arquivo
	# some aqui. Se ele sumiu, o pedido chegou e o teste esta rodando la.
	#
	# O intervalo e longo (120 s) porque o OneDrive pode demorar minutos para
	# levar o pedido ate o outro PC: mandar muitas vezes encheria a fila de
	# pedidos repetidos.
	if (((Get-Date) - $ultimoEnvio).TotalSeconds -ge 120 -and (Test-Path $ultimoArquivo)) {
		$ultimoEnvio = Get-Date
		$tentativa++
		# As tentativas antigas sao o mesmo pedido: nao deixamos copias se
		# acumulando na fila, senao o PC de teste roda o teste varias vezes.
		foreach ($p in $pedidos) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
		$pedidos = @()
		$ultimoArquivo = Envia-Pedido -Tentativa $tentativa
		$pedidos += $ultimoArquivo
	}
	Start-Sleep -Seconds 2
}

# Não respondeu.
foreach ($p in $pedidos) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue }
$idade = "desconhecida"
if ($batimento) {
	try {
		$idade = [int]((Get-Date) - [datetime]::Parse($batimento.Trim())).TotalSeconds
	} catch { }
}
# (o texto vai numa variavel: no PowerShell 5.1 um "+" no inicio da linha nao
#  continua a expressao dentro de um argumento de comando)
$msg = "O PC de teste nao respondeu em ${EsperaSegundos}s (batimento com $idade s). Verifique se o 'TESTES-3060.bat' esta rodando no desktop da RTX 3060."
Write-Error $msg
exit 3
