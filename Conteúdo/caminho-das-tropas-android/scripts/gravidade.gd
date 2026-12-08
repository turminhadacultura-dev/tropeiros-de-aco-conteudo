class_name Gravidade
extends Node3D
## O ciclo da gravidade da Fase 4 (Furnas do Espelho): o ar da dimensão
## espelhada oscila entre leve e pesada. Quem manda é o bloco "gravidade" de
## `data/fases.json` (o período e os dois pesos); as outras nove fases não
## têm o bloco e, portanto, não têm ciclo — a gravidade é a de sempre.
##
## O ciclo tem quatro fatias: leve (o ar flutua e a água das cascatas está em
## cima), a descida, pesada e a subida. A água e a gravidade andam juntas: a
## cascata só vira degrau quando o ar está leve — por isso o degrau some
## justamente quando o jogador não consegue mais pular.

signal mudou(leve: bool, mult: float)

const PERIODO := 45.0
const MULT_LEVE := 0.35
const MULT_PESADA := 1.5
## As fatias do ciclo (soma = 1).
const F_LEVE := 0.45
const F_DESCIDA := 0.10
const F_PESADA := 0.35
## O resto é a subida.
const F_SUBIDA := 1.0 - F_LEVE - F_DESCIDA - F_PESADA

var periodo := PERIODO
var mult_leve := MULT_LEVE
var mult_pesada := MULT_PESADA
var tempo := 0.0
var player: Player
## As cascatas que sobem e descem com o ciclo (a Fase 4).
var cascatas: Array = []
## O ciclo só anda quando o jogo está em jogo: no diário, na narração e no
## menu o ar não muda (e o degrau não some enquanto o jogador lê).
var ativo := true

var _mult := 1.0
var _nivel := 0.0
var _fase := "leve"


func setup(p_player: Player, cfg: Dictionary) -> void:
	player = p_player
	periodo = maxf(float(cfg.get("periodo", PERIODO)), 6.0)
	mult_leve = float(cfg.get("leve", MULT_LEVE))
	mult_pesada = float(cfg.get("pesada", MULT_PESADA))
	tempo = 0.0
	_calc()


## O peso do ar agora (1 = a gravidade de sempre).
func mult() -> float:
	return _mult


## O quanto a água está em cima (1 = a cascata no alto, 0 = baixa).
func nivel() -> float:
	return _nivel


## O ar está leve? (é quando o pulo vai alto e a cascata serve de degrau)
func leve() -> bool:
	return _fase == "leve"


## A fase do ciclo: "leve", "pesada", "subindo" ou "descendo".
func fase() -> String:
	return _fase


## Quanto falta (em segundos) para o fim da fatia atual.
func falta() -> float:
	var f := _frac()
	var fim := F_LEVE
	if _fase == "pesada":
		fim = F_LEVE + F_DESCIDA + F_PESADA
	elif _fase == "descendo":
		fim = F_LEVE + F_DESCIDA
	elif _fase == "subindo":
		fim = 1.0
	return maxf((fim - f) * periodo, 0.0)


## Força um estado do ciclo (o autoteste e as capturas): "leve" ou "pesada".
func forcar(estado: String) -> void:
	if estado == "pesada":
		tempo = (F_LEVE + F_DESCIDA + F_PESADA * 0.5) * periodo
	else:
		tempo = F_LEVE * periodo * 0.5
	_calc()


func _frac() -> float:
	if periodo <= 0.0:
		return 0.0
	return fmod(tempo, periodo) / periodo


func _process(dt: float) -> void:
	if not ativo:
		return
	tempo += dt
	_calc()


## O peso do ar e a altura da água, a partir do relógio do ciclo.
func _calc() -> void:
	var f := _frac()
	var m := mult_leve
	var nivel := 1.0
	var fase := "leve"
	if f < F_LEVE:
		m = mult_leve
		nivel = 1.0
	elif f < F_LEVE + F_DESCIDA:
		var u := (f - F_LEVE) / maxf(F_DESCIDA, 0.001)
		m = lerpf(mult_leve, mult_pesada, u)
		nivel = 1.0 - u
		fase = "descendo"
	elif f < F_LEVE + F_DESCIDA + F_PESADA:
		m = mult_pesada
		nivel = 0.0
		fase = "pesada"
	else:
		var u := (f - F_LEVE - F_DESCIDA - F_PESADA) / maxf(F_SUBIDA, 0.001)
		m = lerpf(mult_pesada, mult_leve, u)
		nivel = u
		fase = "subindo"
	var virou := fase != _fase
	_mult = m
	_nivel = clampf(nivel, 0.0, 1.0)
	_fase = fase
	if player != null and is_instance_valid(player):
		player.gravity_mult = m
	for c in cascatas:
		var casc := c as Cascata
		if casc != null and is_instance_valid(casc):
			casc.set_nivel(_nivel)
	if virou:
		mudou.emit(leve(), _mult)
