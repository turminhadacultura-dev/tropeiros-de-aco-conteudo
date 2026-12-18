class_name ChefeLoboCerracao
extends "res://scripts/chefe_ciclo.gd"
## O Lobo da Cerração, chefão da Fase 9.

const NEVE := Color(0.82, 0.88, 0.91)
const GELO := Color(0.46, 0.68, 0.76)
const CRISTAL := Color(0.55, 0.82, 0.94)
const PRETO := Color(0.08, 0.10, 0.11)

var corpo: Node3D
var cristais: Array[MeshInstance3D] = []
var pedra: Node3D
var _mat_cristal: StandardMaterial3D
var _mat_quebrado: StandardMaterial3D


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"investida_gelo": 2.0, "nevasca": 3.0, "garras": 2.5}
	_rng.seed = 1953
	_mat_cristal = Rig.mat(CRISTAL, 0.8)
	_mat_cristal.emission_enabled = true
	_mat_cristal.emission = CRISTAL
	_mat_cristal.emission_energy_multiplier = 1.5
	_mat_quebrado = Rig.mat(PRETO, 0.9)
	_build_corpo()
	pedra.global_position = _chao(centro + rumo * 4)
	var rocha := MeshBuf.new()
	Props.ell(rocha, Vector3.UP * 0.55, Vector3(1.2, 1.15, 1.0), Color("668196"))
	Props.ell(rocha, Vector3.UP * 1.35, Vector3(0.93, 0.43, 0.78), Color("e0faff"))
	var mi := MeshInstance3D.new()
	mi.mesh = rocha.to_mesh(Props.vc_mat())
	pedra.add_child(mi)
	configurar(cristais, _mat_quebrado, ["investida_gelo", "garras", "nevasca"])


func _build_corpo() -> void:
	corpo = Node3D.new()
	corpo.name = "LoboDaCerracao"
	add_child(corpo)
	var b := MeshBuf.new()
	Props.ell(b, Vector3(0, 0.9, 0), Vector3(0.9, 0.55, 1.4), PRETO)
	Props.ell(b, Vector3(0, 1.55, -0.8), Vector3(0.58, 0.48, 0.62), PRETO)
	for sd in [-1.0, 1.0]:
		Props.ell(b, Vector3(sd * 0.38, 1.95, -0.95), Vector3(0.12, 0.42, 0.12), PRETO)
		Props.ell(b, Vector3(sd * 0.55, 0.35, 0.75), Vector3(0.18, 0.35, 0.18), GELO)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	corpo.add_child(mi)
	for k in 3:
		var c := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.14
		cyl.bottom_radius = 0.22
		cyl.height = 0.65
		c.mesh = cyl
		c.material_override = _mat_cristal
		c.position = Vector3(-0.32 + k * 0.32, 0.85, -0.55)
		c.rotation.z = deg_to_rad(-18.0 + k * 18.0)
		corpo.add_child(c)
		cristais.append(c)
	# O modelo do Blender (lobo_ceracao.glb) cobre o corpo de código; os cristais (o ponto fraco) ficam.
	var modelo := ChefeCorpo.novo("lobo_ceracao", 1.2)
	if modelo != null:
		ChefeCorpo.esconder_codigo(corpo, cristais)
		corpo.add_child(modelo)
	pedra = Node3D.new()
	pedra.name = "PedraDaInvestida"
	add_child(pedra)


func _rondar() -> void:
	var ang := _relogio * 0.45
	corpo.global_position = _voltar_a_ronda(_chao(centro + Vector3(cos(ang), 0, sin(ang))*6))
	_olhar(corpo, player.global_position)


func _preparar(alvo: Vector3) -> void:
	match ataque:
		"investida_gelo":
			if arena.quente(alvo):
				_t += 1.2
			_marcar(corpo.global_position, alvo, 1.6)
		"nevasca":
			_marcar(alvo, alvo, 3.0)
		"garras":
			_marcar(corpo.global_position, corpo.global_position, 3.2)


func _abre(atingiu: bool) -> bool:
	if ataque == "nevasca" and ato >= 2:
		arena.apagar_fogueiras()
	if ataque != "investida_gelo":
		return false
	corpo.global_position = _destino
	return not atingiu and (arena.quente(_destino) or _destino.distance_to(pedra.global_position) < 3.5)


func _janela(atingiu: bool) -> float:
	var tempo := super(atingiu)
	if ataque == "investida_gelo" and arena.quente(_destino):
		_resposta = "O gelo amoleceu"
		return tempo + (3.0 if ato == 3 else 1.5)
	return tempo


func _corpos() -> Array[Node3D]:
	return [corpo]
