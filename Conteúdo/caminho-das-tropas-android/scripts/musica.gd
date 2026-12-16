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
const FAIXAS_JOGO := [
	"trilha_exploracao_2", "estrada_estelar", "taverna_tropeiro", "noite_lanternas", "duelo_fronteira",
	"cidade_encantada", "heavy_metal", "marcha_tropeiros", "fronteira_sombria", "furia_de_aco",
	"ruinas_mata", "selva_misteriosa", "selva_noturna", "despertar_colosso", "travessia_picos",
	"torres_cristal", "camara_profunda", "dark_ominous", "cume_estelar", "mercado_feiticeiros",
	"sanfona", "masmorra_subterranea", "tema_principal", "vento_cortante", "trilha_exploracao",
	"tema_abertura_1", "camara_profunda_1", "golpe_final", "tuneis_esquecidos", "emboscada_selva",
	"extended", "extended_outro", "ultimo_confronto",
	"tropeiros_de_aco_16_bit_retro_mix", "tropeiros_de_aco_extended", "tropeiros_de_aco_camara_profunda",
	"tropeiros_de_aco_duelo_na_fronteira", "tropeiros_de_aco_enigmas_de_pedra",
	"tropeiros_de_aco_extended_escolhida", "tropeiros_de_aco_marcha_dos_tropeiros",
	"tropeiros_de_aco_tema_de_abertura", "tropeiros_de_aco_trilha_exploracao", "tropeiros_de_aco_os_tropeiros",
	"tropeiros_de_aco_trovao", "tropeiros_de_aco_fuga_das_sombras",
]
const TROCA_MIN := 35.0
const TROCA_MAX := 115.0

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
##
## Os nomes sao das **musicas**, e nao da fase: a mesma faixa serve a varias
## fases sem ser copiada, e o APK nao cresce duas vezes.
## A escolha de cada faixa esta na tabela de `audio/musica/LEIAME.md`.
const POR_FASE := {
	1: {"exploracao": ["trilha_exploracao_2", "estrada_estelar"], "pouso": ["taverna_tropeiro"],
		"noite": ["noite_lanternas"], "chefe": ["duelo_fronteira"]},
	2: {"exploracao": ["cidade_encantada", "heavy_metal"], "pouso": ["marcha_tropeiros"],
		"noite": ["fronteira_sombria"], "chefe": ["furia_de_aco"]},
	3: {"exploracao": ["ruinas_mata", "selva_misteriosa"],
		"noite": ["selva_noturna"], "chefe": ["despertar_colosso"]},
	4: {"exploracao": ["travessia_picos", "torres_cristal"],
		"noite": ["camara_profunda"], "chefe": ["dark_ominous"]},
	# Fase 5 (Corredeiras do Rio Iapó, 1935): o rio cheio, a correnteza.
	5: {"exploracao": ["cume_estelar", "tema_principal"], "pouso": ["sanfona"],
		"noite": ["camara_profunda_1"], "chefe": ["golpe_final"]},
	# Fase 6 (Muros de Capão Alto, 1760): a fazenda, o muro, a madrugada.
	6: {"exploracao": ["tuneis_esquecidos", "masmorra_subterranea"], "pouso": ["taverna_tropeiro"],
		"noite": ["noite_lanternas"], "chefe": ["furia_de_aco"]},
	# Fase 7 (Arenitos de Vila Velha, 1820): o vento cortante, o faroeste.
	7: {"exploracao": ["vento_cortante", "trilha_exploracao"], "pouso": ["tema_abertura_1"],
		"noite": ["selva_noturna"], "chefe": ["heavy_metal"]},
	# Fase 8 (Noite na Vila Nova de Castro, 1899): a vila de noite, os telhados.
	8: {"exploracao": ["mercado_feiticeiros", "extended_outro"], "pouso": ["tema_principal"],
		"noite": ["cidade_encantada"], "chefe": ["duelo_fronteira"]},
	# Fase 9 (Bosque da Geada Negra, 1953): o gelo, o bosque em cerração.
	9: {"exploracao": ["camara_profunda_1", "tuneis_esquecidos"], "pouso": ["extended"],
		"noite": ["camara_profunda"], "chefe": ["despertar_colosso"]},
	# Fase 10 (Paredões do Cânion Guartelá, 1871): o clímax, todas as eras.
	10: {"exploracao": ["cume_estelar", "extended_outro"], "pouso": ["marcha_tropeiros"],
		"noite": ["tuneis_esquecidos"], "chefe": ["ultimo_confronto"]},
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
var _rng := RandomNumberGenerator.new()
var _tempo_troca := 0.0
var _ultima_faixa := ""
var _modo_aleatorio := false


func _ready() -> void:
	_rng.randomize()
	_tempo_troca = _rng.randf_range(TROCA_MIN, TROCA_MAX)
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.bus = "Musica"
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
	# Na exploração a música é sorteada (decisão do usuário, 15/12/2026): troca de
	# faixa a cada TROCA_MIN..TROCA_MAX s. Qualquer outro momento sai do sorteio
	# pelo caminho normal (com a espera de FIRME s, ou na hora se for urgente).
	if _modo_aleatorio and m == "exploracao" and _perigo_t <= 0.0:
		_pedido = ""
		_tempo_troca -= delta
		if _tempo_troca <= 0.0 or _lista.is_empty():
			_tocar_aleatoria()
		return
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
	_modo_aleatorio = false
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
	if m == "exploracao":
		_modo_aleatorio = true
		_tocar_aleatoria()
		return
	_modo_aleatorio = false
	var nova := faixas_de(m, fase)
	if nova == _lista and not nova.is_empty():
		momento = m   # mesma música (por exemplo: pouso numa fase sem música de pouso)
		return
	_tocar_lista(nova, m)


func _tocar_aleatoria() -> void:
	var candidatas: Array[String] = []
	for faixa in FAIXAS_JOGO:
		if _stream(faixa) != null and faixa != _ultima_faixa:
			candidatas.append(faixa)
	if candidatas.is_empty() and _ultima_faixa != "" and _stream(_ultima_faixa) != null:
		candidatas.append(_ultima_faixa)
	if candidatas.is_empty():
		_lista.clear()
		return
	if FAIXAS_JOGO.is_empty():
		return
	var nome: String = candidatas[_rng.randi_range(0, candidatas.size() - 1)]
	_ultima_faixa = nome
	_lista = FAIXAS_JOGO
	_faixa = FAIXAS_JOGO.find(nome)
	_tempo_troca = _rng.randf_range(TROCA_MIN, TROCA_MAX)
	momento = "aleatoria"
	_tocar_lista([nome], momento)


func _tocar_lista(nova: Array, m: String) -> void:
	momento = m
	_lista = nova
	_alvo[_ativo] = 0.0   # o player atual some
	if nova.is_empty():
		return
	if m == "aleatoria":
		_faixa = 0
	else:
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
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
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
	if _modo_aleatorio:
		_tocar_aleatoria()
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

