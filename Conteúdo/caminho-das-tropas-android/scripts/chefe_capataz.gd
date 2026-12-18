class_name ChefeCapataz
extends "res://scripts/chefe_ciclo.gd"
## O Capataz Sombra (Etapa 21): chefão da Fase 6.
## A furtividade abre o portão em três etapas; o rebenque fecha os fechos.

const FERRO := Color(0.18, 0.21, 0.22)
const CORRENTE := Color(0.38, 0.36, 0.30)
const MADEIRA := Color(0.30, 0.18, 0.10)
const LUZ := Color(1.0, 0.72, 0.32)

var corpo: Node3D
var capataz: Node3D
var fechos: Array[MeshInstance3D] = []
var portao: Node3D
var _mat_fecho: StandardMaterial3D
var _mat_aberto: StandardMaterial3D


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"chicote": 2.0, "luz": 3.0, "vigia": 4.0}
	_rng.seed = 1760
	_mat_fecho = Rig.mat(LUZ, 0.9)
	_mat_fecho.emission_enabled = true
	_mat_fecho.emission = LUZ
	_mat_fecho.emission_energy_multiplier = 1.4
	_mat_aberto = Rig.mat(FERRO, 0.9)
	_build_corpo()
	portao.global_position = _chao(centro + Vector3(0, 0, -4))
	configurar(fechos, _mat_aberto, ["vigia", "chicote", "luz"])


func _build_corpo() -> void:
	portao = Node3D.new()
	portao.name = "PortaoDeCapaoAlto"
	add_child(portao)
	var modelo := Modelos.criar_sem_giro("cenario/portao_fazenda")
	if modelo != null:
		# Mesmo vão de oito metros e os mesmos três alvos da arena.
		modelo.scale.x = 8.0 / 4.16
		for i in 3:
			var fecho := modelo.find_child("fecho_%d" % (i + 1), true, false) as Node3D
			if fecho != null:
				fecho.visible = false
		portao.add_child(modelo)
	else:
		var b := MeshBuf.new()
		for k in 5:
			Props.box(b, Vector3(-3.8 + k * 1.9, 1.5, 0), Vector3(0.12, 3.0, 0.18), FERRO)
		Props.box(b, Vector3(0, 0.35, 0), Vector3(4.0, 0.15, 0.18), FERRO)
		Props.box(b, Vector3(0, 2.85, 0), Vector3(4.0, 0.15, 0.18), FERRO)
		var mi := MeshInstance3D.new()
		mi.mesh = b.to_mesh(Props.vc_mat())
		portao.add_child(mi)
	# O modelo do Blender (capataz_sombra.glb); sem ele, o Tropeiro por código.
	capataz = ChefeCorpo.novo("capataz_sombra", 1.4)
	if capataz != null:
		add_child(capataz)
	else:
		var t := Tropeiro.new()
		t.name = "Capataz"
		t.poncho_override = Color(0.12, 0.10, 0.08)
		t.hat_override = Color(0.08, 0.07, 0.06)
		add_child(t)
		t.build(1760)
		capataz = t
	for k in 3:
		var no := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.22
		cyl.bottom_radius = 0.22
		cyl.height = 0.12
		no.mesh = cyl
		no.material_override = _mat_fecho
		no.position = Vector3(-2.0 + k * 2.0, 1.8, 0.35)
		no.rotation.z = PI * 0.5
		portao.add_child(no)
		fechos.append(no)


func _rondar() -> void:
	var ang := _relogio * 0.25
	capataz.global_position = _chao(centro + Vector3(cos(ang), 0, sin(ang)) * 3.5)
	if _distracao > 0:
		capataz.global_position = _chao(capataz.global_position.lerp(_isca, 1.0 - minf(1.0, _distracao / 5.0)))
		_olhar(capataz, _isca)
	else:
		_olhar(capataz, player.global_position)


func _preparar(alvo: Vector3) -> void:
	if _distracao > 0 and ataque != "vigia":
		alvo = _isca
	elif ia and ataque != "vigia":
		match 3 if player.lantern_on() and ato >= 2 else _ruido():
			0: alvo = centro
			1: alvo = alvo.lerp(centro, 0.5)
			3: alvo += player.velocity.slide(Vector3.UP).limit_length(2.0)
	if ataque == "chicote":
		_marcar(capataz.global_position, alvo, 1.4)
	elif ataque == "vigia":
		_marcar(portao.global_position, portao.global_position, 5.5)
	else:
		_marcar(alvo, alvo, 4.5)


func _atingiu() -> bool:
	return super() and not (ataque == "vigia" and player.crouching)


func _abre(_atingiu_jogador: bool) -> bool:
	if ataque != "vigia":
		return false
	return (player.crouching and player.global_position.distance_to(portao.global_position) <= 5.5) or (_distracao > 0 and _ruido() <= 1)


func _corpos() -> Array[Node3D]:
	return [capataz]


func _finalizar() -> void:
	capataz.hide()
