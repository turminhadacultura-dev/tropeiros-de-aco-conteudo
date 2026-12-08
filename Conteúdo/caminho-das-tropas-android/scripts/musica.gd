class_name Musica
extends Node
## A trilha sonora (Etapa 19c). O `main.gd` diz, a cada quadro, em que **momento** o
## jogo está ("exploracao", "noite", "chefe"...); este nó escolhe a faixa da fase
## e troca com fade cruzado. O som sintetizado (`audio.gd`: vento, grilos, bichos,
## o relógio do salto) continua por cima: a música fica mais baixa que ele.
##
## As faixas ficam em `audio/musica/` (OGG, convertidas das MP3 de
## `Conteúdo/musicas/`; a lista de onde veio cada uma está em `audio/musica/LEIAME.md`).
## Escolha do usuário, 08/12/2026: a proposta de `Conteúdo/musicas/PROPOSTA-TRILHA-SONORA.md`.

const DIR := "res://audio/musica/"

## Faixas que valem em qualquer fase.
const GERAIS := {
	"titulo": ["titulo"],
	"abertura": ["abertura"],
	"perigo": ["perigo"],
	"fenda": ["fenda"],
	"final": ["final"],
	"vitoria": ["vitoria"],
}

## Faixas por fase. Um momento que falta numa fase cai na exploração.
const POR_FASE := {
	1: {"exploracao": ["f1_exploracao_1", "f1_exploracao_2"], "pouso": ["f1_pouso"],
		"noite": ["f1_noite"], "chefe": ["f1_chefe"]},
	2: {"exploracao": ["f2_exploracao_1", "f2_exploracao_2"], "pouso": ["f2_pouso"],
		"noite": ["f2_noite"], "chefe": ["f2_chefe"]},
	3: {"exploracao": ["f3_exploracao_1", "f3_exploracao_2"],
		"noite": ["f3_noite"], "chefe": ["f3_chefe"]},
	4: {"exploracao": ["f4_exploracao_1", "f4_exploracao_2"],
		"noite": ["f4_noite"], "chefe": ["f4_chefe"]},
}

## Momentos que entram na hora (os outros esperam o pedido ficar firme).
const URGENTES := ["chefe", "perigo", "fenda", "silencio", "titulo", "final"]
## Quanto tempo um pedido comum precisa durar para a música trocar (s).
const FIRME := 3.0
## Depois do perigo, a música de perigo ainda segura um pouco (s).
const SEGURA_PERIGO := 6.0

## Volume da música (dB) com o volume geral no máximo; abaixo do som do mundo.
const VOLUME_DB := -9.0
## Quanto a música baixa durante uma narração ou um desafio (dB).
const ABAFADO_DB := -7.0
const FADE := 2.0

var ligada := true
var momento := ""          # o que está tocando agora
var fase := 1

var _players: Array[AudioStreamPlayer] = []
var _ativo := 0            # índice do player que está tocando
var _lista: Array = []     # as faixas do momento atual
var _faixa := -1           # índice em `_lista`
var _pedido := ""
var _pedido_t := 0.0
var _perigo_t := 0.0
var _abafar := false
var _ganho := [0.0, 0.0]   # 0..1 de cada player (o fade)
var _alvo := [0.0, 0.0]
var _fanfarra_t := 0.0
var _cache := {}


func _ready() -> void:
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -80.0
		p.finished.connect(_on_fim.bind(i))
		add_child(p)
		_players.append(p)


## O momento que o jogo pede agora (chamado a cada quadro pelo `main.gd`).
func pedir(m: String, p_fase: int, abafar: bool, delta: float) -> void:
	if not ligada:
		return
	fase = p_fase
	_abafar = abafar
	if _fanfarra_t > 0.0:
		_fanfarra_t -= delta
		if _fanfarra_t > 0.0:
			return
		momento = ""   # a fanfarra acabou: volta ao que o jogo pedir
	if m == "perigo":
		_perigo_t = SEGURA_PERIGO
	elif _perigo_t > 0.0 and m != "chefe" and m != "silencio" and m != "fenda" and m != "titulo":
		_perigo_t -= delta
		m = "perigo"
	if m == momento:
		_pedido = ""
		return
	if m != _pedido:
		_pedido = m
		_pedido_t = 0.0
	_pedido_t += delta
	if m in URGENTES or momento == "" or _pedido_t >= FIRME:
		_trocar(m)


## Uma faixa curta por cima de tudo (a vitória sobre o chefão): toca `segundos`
## e depois a música volta a seguir o jogo.
func fanfarra(nome: String, segundos: float) -> void:
	if not ligada:
		return
	_tocar_lista([nome], nome)
	_fanfarra_t = segundos


## As faixas de um momento nesta fase (vazio = silêncio).
func faixas_de(m: String, p_fase: int) -> Array:
	if m == "silencio" or m == "":
		return []
	if GERAIS.has(m):
		return GERAIS[m]
	var f: Dictionary = POR_FASE.get(p_fase, {})
	if f.has(m):
		return f[m]
	return f.get("exploracao", [])


func _trocar(m: String) -> void:
	_pedido = ""
	var nova := faixas_de(m, fase)
	if nova == _lista and not nova.is_empty():
		momento = m   # mesma música (por exemplo: pouso numa fase sem música de pouso)
		return
	_tocar_lista(nova, m)


func _tocar_lista(nova: Array, m: String) -> void:
	momento = m
	_lista = nova
	_alvo[_ativo] = 0.0   # o player atual some
	if nova.is_empty():
		return
	_faixa = randi() % nova.size() if m == "exploracao" else 0
	_ativo = 1 - _ativo
	_comecar(_ativo, nova[_faixa])


func _comecar(i: int, nome: String) -> void:
	var s := _stream(nome)
	var p := _players[i]
	p.stop()
	if s == null:
		_alvo[i] = 0.0
		return
	p.stream = s
	print("Música: %s (fase %d) -> %s" % [momento, fase, nome])
	_ganho[i] = 0.0
	_alvo[i] = 1.0
	p.play()


func _stream(nome: String) -> AudioStream:
	if _cache.has(nome):
		return _cache[nome]
	var path := DIR + nome + ".ogg"
	var s: AudioStream = null
	if ResourceLoader.exists(path):
		s = load(path)
	else:
		push_warning("Música não encontrada: " + path)
	_cache[nome] = s
	return s


## A faixa acabou (elas terminam em fade): a próxima da lista, sem pausa.
func _on_fim(i: int) -> void:
	if i != _ativo or _lista.is_empty() or _alvo[i] == 0.0:
		return
	if _fanfarra_t > 0.0:
		return
	_faixa = (_faixa + 1) % _lista.size()
	_comecar(i, _lista[_faixa])
	_ganho[i] = 1.0


func _process(delta: float) -> void:
	var base := VOLUME_DB + (ABAFADO_DB if _abafar else 0.0)
	for i in 2:
		_ganho[i] = move_toward(_ganho[i], _alvo[i], delta / FADE)
		var p := _players[i]
		if _ganho[i] <= 0.001:
			if p.playing and _alvo[i] == 0.0:
				p.stop()
			p.volume_db = -80.0
		else:
			p.volume_db = base + linear_to_db(_ganho[i])


func tocando() -> String:
	var p := _players[_ativo]
	if not p.playing or _lista.is_empty():
		return ""
	return str(_lista[_faixa])
