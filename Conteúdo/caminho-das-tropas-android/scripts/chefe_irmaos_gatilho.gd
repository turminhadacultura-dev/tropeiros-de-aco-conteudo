class_name ChefeIrmaosGatilho
extends "res://scripts/chefe_ciclo.gd"
## Os Irmãos Gatilho (Etapa 23): chefão da Fase 8.
## Dois pistoleiros ficam sincronizados até o jogador separá-los por telhados
## ou becos. A falta de sincronia expõe três cartuchos trocados.

const FERRO := Color(0.16, 0.18, 0.19)
const PRETO := Color(0.07, 0.07, 0.08)
const OURO := Color(0.78, 0.55, 0.24)

var _duelo := 0.0
var irmao_a: Node3D
var irmao_b: Node3D
var cartuchos: Array[MeshInstance3D] = []
var _mat_cartucho: StandardMaterial3D
var _mat_fechado: StandardMaterial3D


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"tiro": 2.0, "linha": 3.0, "reunir": 4.0}
	_rng.seed = 1899
	_mat_cartucho = Rig.mat(OURO, 0.9)
	_mat_cartucho.emission_enabled = true
	_mat_cartucho.emission = OURO
	_mat_cartucho.emission_energy_multiplier = 1.2
	_mat_fechado = Rig.mat(FERRO, 0.9)
	_build_corpo()
	configurar(cartuchos, _mat_fechado, ["reunir", "tiro", "linha"])


func _build_corpo() -> void:
	# Os modelos do Blender (irmao_azul / irmao_vermelho .glb); sem eles, dois Tropeiros por código.
	irmao_a = ChefeCorpo.novo("irmao_azul", 1.4)
	irmao_b = ChefeCorpo.novo("irmao_vermelho", 1.4)
	if irmao_a != null and irmao_b != null:
		irmao_a.name = "GatilhoA"
		irmao_b.name = "GatilhoB"
		add_child(irmao_a)
		add_child(irmao_b)
	else:
		if irmao_a != null:
			irmao_a.free()
		if irmao_b != null:
			irmao_b.free()
		var ta := Tropeiro.new()
		ta.name = "GatilhoA"
		ta.poncho_override = Color(0.12, 0.10, 0.09)
		ta.hat_override = PRETO
		add_child(ta)
		ta.build(1899)
		irmao_a = ta
		var tb := Tropeiro.new()
		tb.name = "GatilhoB"
		tb.poncho_override = Color(0.10, 0.11, 0.12)
		tb.hat_override = PRETO
		add_child(tb)
		tb.build(1900)
		irmao_b = tb

	# Os cartuchos e as falas valem com qualquer corpo (modelo ou código).
	for k in 3:
		var no := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.10
		cyl.bottom_radius = 0.10
		cyl.height = 0.48
		no.mesh = cyl
		no.material_override = _mat_cartucho
		no.position = Vector3(-2.0 + k * 2.0, 0.5, -1.0)
		no.visible = false
		add_child(no)
		cartuchos.append(no)


func _cortar_sinal(i: int) -> void:
	if i == 2:
		_duelo = 2.4
		_zona.hide()
		_chamada.hide()
		estado = "saque"
		return
	arena.gastar(i)
	_travar()
	_t += 1.5


func dica_arena() -> String:
	if _duelo > 0:
		return "Espere o relógio…" if _duelo > 1.25 else "Saque agora! [Q]"
	return "Sino desvia o tiro. Janela encurta a linha. Relógio inicia o duelo [E]."


func golpe_cenario(_pos: Vector3, _frente: Vector3) -> bool:
	if _duelo <= 0:
		return false
	if _duelo <= 1.25:
		arena.gastar(2)
		_travar()
		_t += 2.0
	else:
		_retomar()
	_duelo = 0
	return true


func _atividade(delta: float) -> void:
	super(delta)
	if estado != "saque":
		_duelo = 0
	elif _duelo > 0:
		_duelo = maxf(0, _duelo - delta)
		if _duelo == 0:
			_retomar()


func _rondar() -> void:
	var lado := Vector3(rumo.z, 0, -rumo.x)
	irmao_a.global_position = _chao(centro + lado * 5)
	irmao_b.global_position = _chao(centro - lado * 5)
	_olhar(irmao_a, player.global_position)
	_olhar(irmao_b, player.global_position)


func _preparar(alvo: Vector3) -> void:
	if ataque == "reunir":
		_marcar(centro, centro, 3)
		_zona.material_override = _seguro
	elif ataque == "tiro":
		var desvio := rumo * 5.0 if arena.usados.has(0) else Vector3.ZERO
		_marcar(irmao_a.global_position, irmao_b.global_position + desvio, 1.5)
	else:
		_marcar(alvo, alvo, 1.5 if arena.usados.has(1) else 3.0)


func _atingiu() -> bool:
	return ataque != "reunir" and super()


func _abre(_atingiu_jogador: bool) -> bool:
	return ataque == "reunir" and player.global_position.distance_to(centro) <= 3.0


func _corpos() -> Array[Node3D]:
	return [irmao_a, irmao_b]


func _finalizar() -> void:
	irmao_a.hide()
	irmao_b.hide()
