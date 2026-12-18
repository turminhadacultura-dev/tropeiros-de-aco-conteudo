class_name ChefeCorvoAco
extends "res://scripts/chefe_ciclo.gd"
## O Corvo-de-Aço (Etapa 22): chefão voador da Fase 7.
## Mergulha, lança plumas e cria um vento de turbina. A sombra dourada
## expõe três válvulas das asas; fechar todas derruba o autômato.

const ACO := Color(0.18, 0.20, 0.22)
const ACO_CLARO := Color(0.36, 0.39, 0.40)
const OURO := Color(1.0, 0.68, 0.20)
const ASA_RAIO := 3.8

var cristal: Node3D
var corpo: Node3D
var asas: Array[Node3D] = []
var valvulas: Array[MeshInstance3D] = []
var _mat_valvula: StandardMaterial3D
var _mat_fechada: StandardMaterial3D


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"mergulho": 2.0, "plumas": 3.0, "turbina": 4.0}
	_rng.seed = 1820
	_mat_valvula = Rig.mat(OURO, 0.8)
	_mat_valvula.emission_enabled = true
	_mat_valvula.emission = OURO
	_mat_valvula.emission_energy_multiplier = 1.6
	_mat_fechada = Rig.mat(ACO, 0.9)
	_build_corpo()
	cristal = Props.make("cristal")
	add_child(cristal)
	cristal.global_position = _chao(centro + rumo * 4)
	var brilho := OmniLight3D.new()
	brilho.light_color = Color("ffbf45")
	brilho.light_energy = 3
	brilho.omni_range = 4
	cristal.add_child(brilho)
	brilho.position.y = 1.4
	configurar(valvulas, _mat_fechada, ["mergulho", "plumas", "turbina"])


func _build_corpo() -> void:
	corpo = Node3D.new()
	corpo.name = "CorvoDeAco"
	add_child(corpo)
	var b := MeshBuf.new()
	Props.box(b, Vector3(0, 0.20, 0), Vector3(0.9, 0.34, 1.2), ACO)
	for sd in [-1.0, 1.0]:
		var asa := Node3D.new()
		asa.name = "Asa"
		corpo.add_child(asa)
		var pts := PackedVector3Array([
			Vector3(sd * 0.5, 0.15, 0.0),
			Vector3(sd * ASA_RAIO, 0.55, -0.4),
			Vector3(sd * (ASA_RAIO - 0.5), 0.15, -1.2),
			Vector3(sd * 0.8, -0.05, -0.2)
		])
		var ia := b.add(pts[0], Vector3.UP, ACO_CLARO, Vector2.ZERO)
		var ib := b.add(pts[1], Vector3.UP, ACO_CLARO, Vector2.ONE)
		var ic := b.add(pts[2], Vector3.UP, ACO_CLARO, Vector2.ONE)
		var id := b.add(pts[3], Vector3.UP, ACO_CLARO, Vector2.ZERO)
		b.tri(ia, ib, ic)
		b.tri(ia, ic, id)
		asas.append(asa)
	for k in 3:
		var v := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.16
		cyl.bottom_radius = 0.16
		cyl.height = 0.10
		v.mesh = cyl
		v.material_override = _mat_valvula
		v.position = Vector3(-1.2 + k * 1.2, 0.38, -0.55)
		v.rotation.z = PI * 0.5
		corpo.add_child(v)
		valvulas.append(v)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	corpo.add_child(mi)
	# O modelo do Blender (corvo_aco.glb) cobre o corpo de código; as válvulas (o ponto fraco) ficam.
	var modelo := ChefeCorpo.novo("corvo_aco", 1.0)
	if modelo != null:
		ChefeCorpo.esconder_codigo(corpo, valvulas)
		corpo.add_child(modelo)


func _rondar() -> void:
	var ang := _relogio * 0.6
	corpo.global_position = _voltar_a_ronda(_chao(centro + Vector3(cos(ang), 0, sin(ang))*6) + Vector3.UP * 5)
	_olhar(corpo, player.global_position)


func _preparar(alvo: Vector3) -> void:
	if ataque == "turbina":
		_marcar(corpo.global_position, alvo, 2)
	else:
		_marcar(alvo, alvo, 2.5 if ataque == "mergulho" else 3.2)


func _abre(atingiu: bool) -> bool:
	if ataque != "mergulho":
		return false
	corpo.global_position = _destino + Vector3.UP * 1.2
	return not atingiu and _destino.distance_to(cristal.global_position) < 4.0


func _corpos() -> Array[Node3D]:
	return [corpo]
