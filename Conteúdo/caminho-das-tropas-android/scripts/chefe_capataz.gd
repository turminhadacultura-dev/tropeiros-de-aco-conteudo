class_name ChefeCapataz
extends Chefe
## O Capataz Sombra (Etapa 21): chefão da Fase 6.
## A furtividade abre o portão em três etapas; o rebenque fecha os fechos.

const FERRO := Color(0.18, 0.21, 0.22)
const CORRENTE := Color(0.38, 0.36, 0.30)
const MADEIRA := Color(0.30, 0.18, 0.10)
const LUZ := Color(1.0, 0.72, 0.32)

var corpo: Node3D
var capataz: Tropeiro
var fechos: Array[MeshInstance3D] = []
var fechos_abertos := 0
var portao: Node3D
var _mat_aviso: StandardMaterial3D
var _mat_fecho: StandardMaterial3D
var _mat_aberto: StandardMaterial3D
var _faixa: MeshInstance3D
var _anel: MeshInstance3D
var _fala: Label3D
var _fala_t := 0.0
var _t := 0.0
var _pausa := 1.5
var _travado_t := 0.0
var _alvo := Vector3.ZERO


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"chicote": 2.0, "luz": 3.0, "vigia": 4.0}
	_rng.seed = 1760
	_mat_aviso = Chefe.mat_aviso()
	_mat_fecho = Rig.mat(LUZ, 0.9)
	_mat_fecho.emission_enabled = true
	_mat_fecho.emission = LUZ
	_mat_fecho.emission_energy_multiplier = 1.4
	_mat_aberto = Rig.mat(FERRO, 0.9)
	_build_corpo()
	_build_avisos()
	recolher()


func _build_corpo() -> void:
	portao = Node3D.new()
	portao.name = "PortaoDeCapaoAlto"
	add_child(portao)
	var b := MeshBuf.new()
	for k in 5:
		Props.box(b, Vector3(-3.8 + k * 1.9, 1.5, 0), Vector3(0.12, 3.0, 0.18), FERRO)
	Props.box(b, Vector3(0, 0.35, 0), Vector3(4.0, 0.15, 0.18), FERRO)
	Props.box(b, Vector3(0, 2.85, 0), Vector3(4.0, 0.15, 0.18), FERRO)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	portao.add_child(mi)
	capataz = Tropeiro.new()
	capataz.name = "Capataz"
	capataz.poncho_override = Color(0.12, 0.10, 0.08)
	capataz.hat_override = Color(0.08, 0.07, 0.06)
	add_child(capataz)
	capataz.build(1760)
	_fala = Label3D.new()
	_fala.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_fala.no_depth_test = true
	_fala.font_size = 34
	_fala.outline_size = 10
	add_child(_fala)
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


func _build_avisos() -> void:
	_faixa = _mesh_aviso()
	_faixa.scale = Vector3(14.0, 0.03, 0.8)
	add_child(_faixa)
	_faixa.visible = false
	_anel = _mesh_aviso()
	_anel.scale = Vector3(4.5, 0.03, 4.5)
	add_child(_anel)
	_anel.visible = false


func _mesh_aviso() -> MeshInstance3D:
	var no := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(1.0, 1.0)
	no.mesh = mesh
	no.material_override = _mat_aviso
	no.visible = false
	no.rotation.x = -PI * 0.5
	return no


func recolher() -> void:
	estado = "guarda"
	_t = 0.0
	_pausa = 1.5
	_travado_t = 0.0
	global_position = _chao(centro)
	portao.global_position = _chao(centro) + Vector3(0, 0.0, -4.0)
	if capataz:
		capataz.visible = true
		capataz.global_position = global_position
	_faixa.visible = false
	_anel.visible = false


func _chao(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z) if world else p.y, p.z)


func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"
		_t = 0.0


func forcar(a: String, alvo: Vector3) -> void:
	ataque = a
	_alvo = alvo
	match a:
		"chicote":
			_iniciar_chicote(alvo)
		"luz":
			_iniciar_luz(alvo)
		"vigia":
			_iniciar_vigia(alvo)
		"travado":
			_estado_travado()
		"vitoria":
			derrotar()


func _process(delta: float) -> void:
	if world == null:
		return
	_descontar_recargas(delta)
	if capataz == null:
		return
	if estado in ["rondando", "guarda"]:
		var p := centro + Vector3(cos(Time.get_ticks_msec() * 0.00025), 0.0, sin(Time.get_ticks_msec() * 0.00025)) * 3.5
		capataz.global_position = _chao(p)
		capataz.look_at(_chao(player.global_position), Vector3.UP)
		capataz.animate(1.0 * delta, delta, false)
		if ia and estado == "rondando":
			_pausa -= delta
			if _pausa <= 0.0:
				_pausa = _rng.randf_range(2.5, 4.5)
				var opcoes: Array[String] = []
				for k in recarga:
					if float(recarga[k]) <= 0.0:
						opcoes.append(k)
				if not opcoes.is_empty():
					forcar(str(opcoes[_rng.randi() % opcoes.size()]), player.global_position)
		return
	if pausado:
		return
	_t -= delta
	match estado:
		"chicote":
			if _t <= 0.0:
				if Vector2(player.global_position.x - _faixa.global_position.x, player.global_position.z - _faixa.global_position.z).length() < 4.0:
					acertou.emit("chicote", (player.global_position - centro).normalized() * 4.0)
				estado = "rondando"
				_faixa.visible = false
		"luz":
			if _t <= 0.0:
				if Vector2(player.global_position.x - _alvo.x, player.global_position.z - _alvo.z).length() < 4.5:
					acertou.emit("luz", (player.global_position - _alvo).normalized() * 3.5)
				estado = "rondando"
				_anel.visible = false
		"vigia":
			if _t <= 0.0:
				acertou.emit("vigia", (player.global_position - centro).normalized() * 2.5)
				estado = "rondando"
		"travado":
			_travado_t -= delta
			if _travado_t <= 0.0:
				estado = "rondando"
				_faixa.visible = false


func _iniciar_chicote(alvo: Vector3) -> void:
	estado = "chicote"
	ataque = "chicote"
	_t = _ataque("chicote", "aviso", 1.2)
	recarga["chicote"] = _ataque("chicote", "recarga", 4.5)
	_faixa.visible = true
	_faixa.global_position = _chao(centro) + Vector3(0, 0.12, 0)
	_faixa.look_at(_chao(alvo), Vector3.UP)
	_dizer("luta")


func _iniciar_luz(alvo: Vector3) -> void:
	estado = "luz"
	ataque = "luz"
	_t = _ataque("luz", "aviso", 1.4)
	recarga["luz"] = _ataque("luz", "recarga", 5.0)
	_alvo = _chao(alvo)
	_anel.visible = true
	_anel.global_position = _alvo + Vector3(0, 0.15, 0)
	_dizer("luta")


func _iniciar_vigia(alvo: Vector3) -> void:
	estado = "vigia"
	ataque = "vigia"
	_t = _ataque("vigia", "aviso", 1.5)
	recarga["vigia"] = _ataque("vigia", "recarga", 6.0)
	_dizer("luta")


func _estado_travado() -> void:
	estado = "travado"
	_travado_t = 4.5
	_faixa.visible = true
	_faixa.global_position = _chao(portao.global_position) + Vector3(0, 0.12, 0)
	_dizer("travado")


func vulneravel() -> bool:
	return estado == "travado"


func alvo_do_golpe(p: Vector3, _fwd: Vector3) -> String:
	if not vulneravel():
		return "corpo"
	for f in fechos:
		if f.material_override != _mat_aberto and f.global_position.distance_to(p) < 2.5:
			return "ponto_fraco"
	return "corpo"


func pontos_restantes() -> int:
	return int(dados.get("pontos", 3)) - fechos_abertos


func acertar_ponto_fraco() -> int:
	if not vulneravel():
		return pontos_restantes()
	for f in fechos:
		if f.material_override != _mat_aberto:
			f.material_override = _mat_aberto
			fechos_abertos += 1
			break
	if fechos_abertos >= int(dados.get("pontos", 3)):
		derrotar()
	return maxf(int(dados.get("pontos", 3)) - fechos_abertos, 0)


func derrotar() -> void:
	estado = "vencido"
	_faixa.visible = false
	_anel.visible = false
	for f in fechos:
		f.material_override = _mat_aberto
	fechos_abertos = int(dados.get("pontos", 3))
	if capataz:
		capataz.visible = false
