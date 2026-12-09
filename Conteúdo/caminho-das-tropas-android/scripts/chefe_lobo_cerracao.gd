class_name ChefeLoboCerracao
extends Chefe
## O Lobo da Cerração, chefão da Fase 9.

const NEVE := Color(0.82, 0.88, 0.91)
const GELO := Color(0.46, 0.68, 0.76)
const CRISTAL := Color(0.55, 0.82, 0.94)
const PRETO := Color(0.08, 0.10, 0.11)

var corpo: Node3D
var cristais: Array[MeshInstance3D] = []
var cristais_quebrados := 0
var pedra: Node3D
var _mat_cristal: StandardMaterial3D
var _mat_quebrado: StandardMaterial3D
var _mat_aviso: StandardMaterial3D
var _faixa: MeshInstance3D
var _aneis: Array[MeshInstance3D] = []
var _t := 0.0
var _pausa := 1.5
var _travado_t := 0.0
var _alvo := Vector3.ZERO


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"investida_gelo": 2.0, "nevasca": 3.0, "garras": 2.5}
	_rng.seed = 1953
	_mat_aviso = Chefe.mat_aviso()
	_mat_cristal = Rig.mat(CRISTAL, 0.8)
	_mat_cristal.emission_enabled = true
	_mat_cristal.emission = CRISTAL
	_mat_cristal.emission_energy_multiplier = 1.5
	_mat_quebrado = Rig.mat(PRETO, 0.9)
	_build_corpo()
	_build_avisos()
	recolher()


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
	pedra = Node3D.new()
	pedra.name = "PedraDaInvestida"
	add_child(pedra)


func _build_avisos() -> void:
	_faixa = _mesh_aviso()
	_faixa.scale = Vector3(16.0, 0.03, 1.0)
	add_child(_faixa)
	_faixa.visible = false
	for k in 5:
		var a := _mesh_aviso()
		a.scale = Vector3(2.0, 0.03, 2.0)
		add_child(a)
		a.visible = false
		_aneis.append(a)


func _mesh_aviso() -> MeshInstance3D:
	var no := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(1.0, 1.0)
	no.mesh = mesh
	no.material_override = _mat_aviso
	no.rotation.x = -PI * 0.5
	return no


func recolher() -> void:
	estado = "guarda"
	_t = 0.0
	_pausa = 1.5
	global_position = _chao(centro)
	corpo.global_position = global_position
	_faixa.visible = false
	for a in _aneis:
		a.visible = false


func _chao(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z) if world else p.y, p.z)


func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"


func forcar(a: String, alvo: Vector3) -> void:
	ataque = a
	_alvo = alvo
	match a:
		"investida_gelo":
			estado = "investida_gelo"
			_t = _ataque(a, "aviso", 1.2)
			recarga[a] = _ataque(a, "recarga", 4.5)
			_faixa.visible = true
			_faixa.global_position = _chao(centro)
			_faixa.look_at(_chao(alvo), Vector3.UP)
		"nevasca":
			estado = "nevasca"
			_t = _ataque(a, "aviso", 1.4)
			recarga[a] = _ataque(a, "recarga", 5.0)
			for k in _aneis.size():
				var ang := TAU * k / _aneis.size()
				var p := _chao(alvo + Vector3(cos(ang), 0, sin(ang)) * (2.5 + k % 2))
				_aneis[k].visible = true
				_aneis[k].global_position = p
		"garras":
			estado = "garras"
			_t = _ataque(a, "aviso", 1.1)
			recarga[a] = _ataque(a, "recarga", 4.0)
		"travado":
			_estado_travado()
		"vitoria":
			derrotar()


func _process(delta: float) -> void:
	if world == null:
		return
	_descontar_recargas(delta)
	if estado in ["rondando", "guarda"]:
		var p := centro + Vector3(cos(Time.get_ticks_msec() * 0.0003), 0, sin(Time.get_ticks_msec() * 0.0003)) * 5.0
		corpo.global_position = _chao(p)
		corpo.look_at(_chao(player.global_position), Vector3.UP)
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
		"investida_gelo":
			if _t <= 0.0:
				var d := Vector2(player.global_position.x - _faixa.global_position.x, player.global_position.z - _faixa.global_position.z).length()
				if d < 2.0:
					acertou.emit("investida_gelo", (player.global_position - centro).normalized() * 5.0)
				estado = "rondando"
				_faixa.visible = false
		"nevasca":
			if _t <= 0.0:
				for a in _aneis:
					if a.visible and Vector2(player.global_position.x - a.global_position.x, player.global_position.z - a.global_position.z).length() < 2.0:
						acertou.emit("nevasca", (player.global_position - a.global_position).normalized() * 4.0)
						break
				estado = "rondando"
				for a in _aneis:
					a.visible = false
		"garras":
			if _t <= 0.0:
				if player.global_position.distance_to(corpo.global_position) < 3.2:
					acertou.emit("garras", (player.global_position - corpo.global_position).normalized() * 3.0)
				estado = "rondando"
		"travado":
			_travado_t -= delta
			if _travado_t <= 0.0:
				estado = "rondando"


func _estado_travado() -> void:
	estado = "travado"
	_travado_t = 4.5


func vulneravel() -> bool:
	return estado == "travado"


func alvo_do_golpe(p: Vector3, _fwd: Vector3) -> String:
	if not vulneravel():
		return "corpo"
	for c in cristais:
		if c.material_override != _mat_quebrado and c.global_position.distance_to(p) < 2.5:
			return "ponto_fraco"
	return "corpo"


func pontos_restantes() -> int:
	return int(dados.get("pontos", 3)) - cristais_quebrados


func acertar_ponto_fraco() -> int:
	if not vulneravel():
		return pontos_restantes()
	for c in cristais:
		if c.material_override != _mat_quebrado:
			c.material_override = _mat_quebrado
			cristais_quebrados += 1
			break
	if cristais_quebrados >= int(dados.get("pontos", 3)):
		derrotar()
	return maxf(int(dados.get("pontos", 3)) - cristais_quebrados, 0)


func derrotar() -> void:
	estado = "vencido"
	for c in cristais:
		c.material_override = _mat_quebrado
	cristais_quebrados = int(dados.get("pontos", 3))
