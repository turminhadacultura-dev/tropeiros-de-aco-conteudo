class_name ChefeBalsa
extends "res://scripts/chefe_ciclo.gd"
## A Balsa de Ferro (Etapa 20): chefe da Fase 5, nas Corredeiras do Rio Iapó.
##
## Três ataques: correnteza em faixa, rede lançada e redemoinho.
## A balsa fica vulnerável quando uma ancora a trava perto do fundo. Cada travamento
## abre uma válvula da hélice; fechar três válvulas vence a batalha.

const FERRO := Color(0.25, 0.29, 0.29)
const FERRO_ESCURO := Color(0.12, 0.15, 0.16)
const MADEIRA := Color(0.31, 0.18, 0.10)
const AGUA := Color(0.12, 0.32, 0.36)
const VALVULA := Color(0.78, 0.48, 0.12)

var balsa: Node3D
var cabine: Node3D
var motorista: Tropeiro
var valvulas: Array[MeshInstance3D] = []
var _mat_valvula: StandardMaterial3D
var _mat_valvula_fechada: StandardMaterial3D
var _ancora: MeshInstance3D


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"correnteza": 2.0, "rede": 3.0, "redemoinho": 4.0}
	_rng.seed = 1935
	_mat_valvula = StandardMaterial3D.new()
	_mat_valvula.albedo_color = VALVULA
	_mat_valvula.emission_enabled = true
	_mat_valvula.emission = VALVULA
	_mat_valvula.emission_energy_multiplier = 1.5
	_mat_valvula_fechada = Rig.mat(FERRO_ESCURO, 0.9)
	_build_corpo()
	_ancora = MeshInstance3D.new()
	var ferro := CylinderMesh.new()
	ferro.top_radius = 0.12
	ferro.bottom_radius = 0.25
	ferro.height = 1.4
	_ancora.mesh = ferro
	_ancora.material_override = Rig.mat(FERRO, 0.9)
	add_child(_ancora)
	configurar(valvulas, _mat_valvula_fechada, ["rede", "correnteza", "redemoinho"])


func _build_corpo() -> void:
	balsa = Node3D.new()
	balsa.name = "BalsaDeFerro"
	add_child(balsa)

	var b := MeshBuf.new()
	Props.box(b, Vector3(0, 0.75, 0), Vector3(7.0, 0.35, 3.8), MADEIRA)
	Props.box(b, Vector3(0, 1.05, 0), Vector3(6.2, 0.25, 3.2), FERRO)
	for k in 7:
		var x := -3.0 + k
		Props.box(b, Vector3(x, 1.25, 1.45), Vector3(0.12, 1.15, 0.12), FERRO)
		Props.box(b, Vector3(x, 1.25, -1.45), Vector3(0.12, 1.15, 0.12), FERRO)

	cabine = Node3D.new()
	cabine.name = "Cabine"
	balsa.add_child(cabine)
	Props.box(b, Vector3(1.9, 2.15, 0), Vector3(2.4, 1.8, 2.4), FERRO_ESCURO)
	Props.box(b, Vector3(1.9, 3.15, 0), Vector3(1.7, 0.12, 1.7), FERRO)

	for k in 3:
		var ang := TAU * k / 3.0
		var no := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.25
		cyl.bottom_radius = 0.25
		cyl.height = 0.12
		cyl.radial_segments = 12
		no.mesh = cyl
		no.material_override = _mat_valvula
		no.position = Vector3(-2.6, 1.55, cos(ang) * 1.25)
		no.rotation.z = PI * 0.5
		balsa.add_child(no)
		valvulas.append(no)

	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	balsa.add_child(mi)
	motorista = Tropeiro.new()
	motorista.name = "GuardaDaBalsa"
	balsa.add_child(motorista)
	motorista.global_position = global_position + Vector3(1.9, 1.6, 0)
	# O modelo do Blender (balsa_ferro.glb: 7,8 m, a proa em -Z e a hélice em +Z) cobre a balsa de código;
	# as 3 válvulas do convés dele (valvula_1..3) viram o ponto fraco. Sem o .glb, vale a balsa de antes.
	var modelo := Modelos.criar("cenario/balsa_ferro")
	if modelo != null:
		modelo.scale = Vector3.ONE * 1.3
		mi.queue_free()
		for v in valvulas:
			v.queue_free()
		valvulas.clear()
		balsa.add_child(modelo)
		for k in range(1, 4):
			var v := modelo.find_child("valvula_%d" % k, true, false) as MeshInstance3D
			if v != null:
				v.material_override = _mat_valvula
				valvulas.append(v)
		motorista.position = Vector3(0.0, 1.0, 3.4)


func _rondar() -> void:
	var ang := _relogio * 0.18
	balsa.global_position = _chao(centro + Vector3(cos(ang), 0, sin(ang)) * 5)
	_olhar(balsa, centro)


func _preparar(alvo: Vector3) -> void:
	if ataque == "correnteza":
		var eixo := (alvo - centro).slide(Vector3.UP).normalized()
		_marcar(centro - eixo * 14, centro + eixo * 14, 2.1 if _cheia() else 1.4)
	else:
		_marcar(alvo, alvo, 3.0 if ataque == "rede" else 4.0)


func _abre(atingiu: bool) -> bool:
	return ataque in ["rede", "redemoinho"] and not atingiu


func _expor(aberto: bool) -> void:
	super(aberto)
	_ancora.visible = aberto
	if aberto:
		_ancora.global_position = balsa.global_position + balsa.global_basis.x * 3 + Vector3.UP * 0.7


func _corpos() -> Array[Node3D]:
	return [balsa]


func _finalizar() -> void:
	if motorista:
		motorista.hide()
