class_name Especial
extends Node3D
## Um personagem especial (o Seu Bento ou a Dona Firmina) parado perto da fenda.
## Não pede nada nem dá missão: quando o jogador chega perto, conta **uma**
## curiosidade do tropeirismo e só. Quem aparece em cada fenda é sorteado pela
## semente da fase (`sortear`); o texto vem de `data/curiosidades_especiais.json`.

const DADOS := "res://data/curiosidades_especiais.json"
const FALA_DE := 7.0       ## a que distância ele puxa conversa
const OLHA_DE := 30.0      ## a que distância ele acompanha o jogador com a cabeça

signal entregou(id: String)

static var _cache := {}

var tropeiro: Tropeiro
var player: Node3D
var quem := ""
var nome := ""
var curiosidade := ""
## O presente desta fase (id, nome, fala, efeito), vazio se não há.
var presente := {}
## Perguntas que o jogo responde: a fenda já foi resolvida? o item já é do jogador?
var resolvida: Callable
var ja_tem: Callable
var _cd := 0.0
var _rng := RandomNumberGenerator.new()


## Os dados do arquivo (vazio se não existir).
static func dados() -> Dictionary:
	if _cache.is_empty():
		var f := FileAccess.open(DADOS, FileAccess.READ)
		if f:
			var p: Variant = JSON.parse_string(f.get_as_text())
			if p is Dictionary:
				_cache = p as Dictionary
	return _cache


## Quem está nesta fenda ("seu_bento" ou "dona_firmina") e qual curiosidade conta.
## Só depende da semente do mundo e da fase: o mesmo lugar, a mesma pessoa.
static func sortear(semente: int, fase_id: int) -> Dictionary:
	var d := dados()
	var chaves: Array = []
	for k: String in d.keys():
		if not k.begins_with("_"):
			chaves.append(k)
	chaves.sort()
	if chaves.is_empty():
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = semente * 53 + fase_id * 7919 + 4242
	var quem_sorteado := str(chaves[rng.randi_range(0, chaves.size() - 1)])
	var pessoa := d[quem_sorteado] as Dictionary
	var falas := pessoa.get("curiosidades", []) as Array
	if falas.is_empty():
		return {}
	return {
		"quem": quem_sorteado,
		"nome": str(pessoa.get("nome", quem_sorteado)),
		"texto": str(falas[rng.randi_range(0, falas.size() - 1)]),
	}


## O presente que o especial da fase dá depois de a fenda ser resolvida.
static func presente_da(fase_id: int) -> Dictionary:
	return (dados().get("_presentes", {}) as Dictionary).get(str(fase_id), {}) as Dictionary


func build(sorteio: Dictionary, seed_value: int) -> void:
	quem = str(sorteio.get("quem", ""))
	nome = str(sorteio.get("nome", ""))
	curiosidade = str(sorteio.get("texto", ""))
	_rng.seed = seed_value
	tropeiro = Tropeiro.new()
	tropeiro.name = "Especial_" + quem
	tropeiro.modelo_nome = quem
	tropeiro.name_tag = nome
	add_child(tropeiro)
	tropeiro.build(seed_value)
	_cd = _rng.randf_range(0.0, 2.0)


func _process(dt: float) -> void:
	if player == null or tropeiro == null:
		return
	var d := global_position.distance_to(player.global_position)
	if d > OLHA_DE:
		return
	var pp := player.global_position
	tropeiro.look_at_world(pp + Vector3(0, 1.4, 0), d < 12.0)
	tropeiro.animate(0.0, dt, true)
	# Perto, o corpo todo se vira para o jogador (devagar).
	if d < 12.0:
		var alvo := atan2(pp.x - global_position.x, pp.z - global_position.z)
		rotation.y = lerp_angle(rotation.y, alvo, clampf(dt * 2.0, 0.0, 1.0))
	_cd -= dt
	if d < FALA_DE and _cd <= 0.0 and not tropeiro.is_speaking():
		if _hora_do_presente():
			tropeiro.say("%s: %s" % [nome, str(presente.get("fala", ""))], 9.0)
			entregou.emit(str(presente.get("id", "")))
		else:
			tropeiro.say("%s: %s" % [nome, curiosidade], 9.0)
		_cd = 24.0


## A fenda foi resolvida e o item ainda não é do jogador: é hora de entregar.
func _hora_do_presente() -> bool:
	if presente.is_empty() or not resolvida.is_valid() or not ja_tem.is_valid():
		return false
	return bool(resolvida.call()) and not bool(ja_tem.call())
