class_name FalasChico
extends Node
## Os comentários espontâneos do Chico durante a jornada (`data/falas_chico.json`).
## Poucas e espaçadas: uma fala a cada 2,5 a 4,5 minutos, nunca em cena nem em luta, e cada uma só uma vez
## por partida. O `main` entrega o contexto (hora, mata, chuva, a madrinha por perto...) e escuta o sinal.
##
## Uma fala do JSON:  {"id": "...", "texto": "...", "quando": ["noite", "mata"], "fases": [1, 2],
##                     "noites_min": 2, "evento": "susto", "peso": 1.0}
## `quando` (todos têm de valer): noite, dia, amanhecer, entardecer, chuva, mata, aberto, agua, pouso, toca,
## ferido, madrinha, montado, a_pe. `evento`: a fala só vale logo depois do evento (o susto, o salto, o pouso).

signal falou(id: String, texto: String)

const ARQUIVO := "res://data/falas_chico.json"
## Quanto tempo (s) um evento continua valendo para as falas que o pedem.
const JANELA_EVENTO := 25.0

var falas: Array = []
var intervalo := Vector2(150.0, 270.0)
var primeira_apos := 75.0
var usadas := {}           ## id -> true (vem e vai para o salvamento)

var _espera := 0.0
var _evento := ""
var _evento_t := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	carregar()
	_espera = primeira_apos


func carregar() -> void:
	var f := FileAccess.open(ARQUIVO, FileAccess.READ)
	if f == null:
		push_warning("Falas do Chico: arquivo não abriu.")
		return
	var d: Variant = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		push_warning("Falas do Chico: JSON inválido.")
		return
	falas = (d as Dictionary).get("falas", []) as Array
	var iv := (d as Dictionary).get("intervalo", [150, 270]) as Array
	intervalo = Vector2(float(iv[0]), float(iv[1]))
	primeira_apos = float((d as Dictionary).get("primeira_apos", 75.0))


## O jogo avisa que algo aconteceu (`susto`, `salto`, `pouso`). Vale por `JANELA_EVENTO` segundos.
func evento(nome: String) -> void:
	_evento = nome
	_evento_t = JANELA_EVENTO
	if nome == "salto":
		_espera = minf(_espera, 9.0)   # o Chico comenta logo que acorda na era nova


## Os rótulos que valem agora, a partir do contexto do `main`.
static func rotulos(ctx: Dictionary) -> Array[String]:
	var r: Array[String] = []
	var noite := float(ctx.get("noite", 0.0))
	var hora := float(ctx.get("hora", 12.0))
	var chuva := float(ctx.get("chuva", 0.0))
	var mata := float(ctx.get("mata", 0.0))
	if noite > 0.6:
		r.append("noite")
	elif noite < 0.2 and chuva < 0.3:
		r.append("dia")
	if hora >= 5.3 and hora < 8.5:
		r.append("amanhecer")
	if hora >= 16.5 and hora < 19.0:
		r.append("entardecer")
	if chuva > 0.3:
		r.append("chuva")
	if mata > 0.55:
		r.append("mata")
	elif mata < 0.15:
		r.append("aberto")
	for k in ["agua", "pouso", "toca", "ferido", "madrinha", "montado"]:
		if bool(ctx.get(k, false)):
			r.append(k)
	if not bool(ctx.get("montado", false)):
		r.append("a_pe")
	return r


## Falas que podem ser ditas agora: todas as condições batem e ela ainda não foi dita.
func candidatas(ctx: Dictionary) -> Array:
	var ro := rotulos(ctx)
	var fase := int(ctx.get("fase", 1))
	var noites := int(ctx.get("noites", 0))
	var out: Array = []
	for f: Dictionary in falas:
		var id := str(f.get("id", ""))
		if id == "" or usadas.has(id):
			continue
		if f.has("fases") and not (f["fases"] as Array).has(fase):
			continue
		if noites < int(f.get("noites_min", 0)):
			continue
		if f.has("evento") and (str(f["evento"]) != _evento or _evento_t <= 0.0):
			continue
		var ok := true
		for q in f.get("quando", []):
			if not ro.has(str(q)):
				ok = false
				break
		if ok:
			out.append(f)
	return out


## Chamado de tempos em tempos (2 s) pelo `main`, só quando o jogo está em jogo e livre.
## Devolve a fala dita (ou `{}`).
func passo(delta: float, ctx: Dictionary, livre: bool) -> Dictionary:
	_evento_t = maxf(0.0, _evento_t - delta)
	if not livre:
		return {}
	_espera -= delta
	var pode_evento := _evento_t > 0.0 and (_espera < intervalo.x * 0.4 or _evento == "salto")
	if _espera > 0.0 and not pode_evento:
		return {}
	var lista := candidatas(ctx)
	if lista.is_empty():
		return {}
	var pesos := PackedFloat32Array()
	var soma := 0.0
	for f: Dictionary in lista:
		# Quanto mais específica a fala (mais condições), mais ela cabe no momento.
		var w := float(f.get("peso", 1.0)) * (1.0 + 0.6 * float((f.get("quando", []) as Array).size()))
		if f.has("evento"):
			w *= 4.0
		pesos.append(w)
		soma += w
	var sorteio := _rng.randf() * soma
	var escolhida: Dictionary = lista[lista.size() - 1]
	for i in lista.size():
		sorteio -= pesos[i]
		if sorteio <= 0.0:
			escolhida = lista[i]
			break
	usadas[str(escolhida["id"])] = true
	_espera = _rng.randf_range(intervalo.x, intervalo.y)
	if str(escolhida.get("evento", "")) != "":
		_evento_t = 0.0
	falou.emit(str(escolhida["id"]), str(escolhida["texto"]))
	return escolhida
