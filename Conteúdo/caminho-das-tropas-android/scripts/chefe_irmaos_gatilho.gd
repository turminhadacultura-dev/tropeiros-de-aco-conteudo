class_name ChefeIrmaosGatilho
extends Chefe
## Os Irmãos Gatilho (Etapa 23): chefão da Fase 8.
## Dois pistoleiros ficam sincronizados até o jogador separá-los por telhados
## ou becos. A falta de sincronia expõe três cartuchos trocados.

const FERRO := Color(0.16, 0.18, 0.19)
const PRETO := Color(0.07, 0.07, 0.08)
const OURO := Color(0.78, 0.55, 0.24)

var irmao_a: Tropeiro
var irmao_b: Tropeiro
var cartuchos: Array[MeshInstance3D] = []
var cartuchos_expostos := 0
var _mat_aviso: StandardMaterial3D
var _mat_cartucho: StandardMaterial3D
var _mat_fechado: StandardMaterial3D
var _linha: MeshInstance3D
var _aneis: Array[MeshInstance3D] = []
var _falas: Array[Label3D] = []
var _t := 0.0
var _pausa := 1.5
var _travado_t := 0.0
var _alvo := Vector3.ZERO
var _sincronia_t := 0.0


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"tiro": 2.0, "linha": 3.0, "reunir": 4.0}
	_rng.seed = 1899
	_mat_aviso = Chefe.mat_aviso()
	_mat_cartucho = Rig.mat(OURO, 0.9)
	_mat_cartucho.emission_enabled = true
	_mat_cartucho.emission = OURO
	_mat_cartucho.emission_energy_multiplier = 1.2
	_mat_fechado = Rig.mat(FERRO, 0.9)
	_build_corpo()
	_build_avisos()
	recolher()


func _build_corpo() -> void:
	irmao_a = Tropeiro.new()
	irmao_a.name = "GatilhoA"
	irmao_a.poncho_override = Color(0.12, 0.10, 0.09)
	irmao_a.hat_override = PRETO
	add_child(irmao_a)
	irmao_a.build(1899)

	irmao_b = Tropeiro.new()
	irmao_b.name = "GatilhoB"
	irmao_b.poncho_override = Color(0.10, 0.11, 0.12)
	irmao_b.hat_override = PRETO
	add_child(irmao_b)
	irmao_b.build(1900)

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

	for k in 2:
		var l := Label3D.new()
		l.name = "FalaGatilho%d" % (k + 1)
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.font_size = 30
		l.outline_size = 8
		add_child(l)
		_falas.append(l)


func _build_avisos() -> void:
	_linha = _mesh_aviso()
	_linha.scale = Vector3(12.0, 0.03, 0.65)
	add_child(_linha)
	_linha.visible = false
	for k in 4:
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
	_travado_t = 0.0
	_sincronia_t = 0.0
	global_position = _chao(centro)
	_posicionar_irmaos()
	for c in cartuchos:
		c.visible = false
		c.material_override = _mat_cartucho
	_linha.visible = false
	for a in _aneis:
		a.visible = false


func _chao(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z) if world else p.y, p.z)


func _posicionar_irmaos() -> void:
	var lado := Vector3(rumo.z, 0.0, -rumo.x).normalized()
	if irmao_a:
		irmao_a.visible = true
		irmao_a.global_position = _chao(centro + lado * 5.0)
		irmao_a.look_at(_chao(player.global_position), Vector3.UP)
	if irmao_b:
		irmao_b.visible = true
		irmao_b.global_position = _chao(centro - lado * 5.0)
		irmao_b.look_at(_chao(player.global_position), Vector3.UP)


func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"
		_t = 0.0


func forcar(a: String, alvo: Vector3) -> void:
	ataque = a
	_alvo = alvo
	match a:
		"tiro":
			_iniciar_tiro(alvo)
		"linha":
			_iniciar_linha(alvo)
		"reunir":
			_iniciar_reunir(alvo)
		"travado":
			_estado_travado()
		"vitoria":
			derrotar()


func _process(delta: float) -> void:
	if world == null:
		return
	_descontar_recargas(delta)
	if estado in ["rondando", "guarda"]:
		_sincronia_t += delta
		_posicionar_irmaos()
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
		"tiro":
			if _t <= 0.0:
				var separacao := irmao_a.global_position.distance_to(irmao_b.global_position)
				if separacao < 7.0:
					acertou.emit("tiro", (player.global_position - centro).normalized() * 4.0)
				estado = "rondando"
				_linha.visible = false
		"linha":
			if _t <= 0.0:
				for a in _aneis:
					if a.visible:
						var d := Vector2(player.global_position.x - a.global_position.x,
							player.global_position.z - a.global_position.z).length()
						if d < 2.0:
							acertou.emit("linha", (player.global_position - a.global_position).normalized() * 3.5)
							break
				estado = "rondando"
				for a in _aneis:
					a.visible = false
		"reunir":
			if _t <= 0.0:
				var d := irmao_a.global_position.distance_to(irmao_b.global_position)
				if d < 6.0:
					acertou.emit("reunir", (player.global_position - centro).normalized() * 4.5)
				estado = "rondando"
		"travado":
			_travado_t -= delta
			if _travado_t <= 0.0:
				estado = "rondando"
				for c in cartuchos:
					c.visible = false


func _iniciar_tiro(alvo: Vector3) -> void:
	estado = "tiro"
	ataque = "tiro"
	_t = _ataque("tiro", "aviso", 1.2)
	recarga["tiro"] = _ataque("tiro", "recarga", 4.2)
	_linha.visible = true
	_linha.global_position = _chao(centro) + Vector3(0, 0.12, 0)
	_linha.look_at(_chao(alvo), Vector3.UP)
	_dizer("luta")


func _iniciar_linha(alvo: Vector3) -> void:
	estado = "linha"
	ataque = "linha"
	_t = _ataque("linha", "aviso", 1.4)
	recarga["linha"] = _ataque("linha", "recarga", 5.0)
	for k in _aneis.size():
		var ang := TAU * k / _aneis.size()
		var p := _chao(alvo + Vector3(cos(ang), 0, sin(ang)) * (3.0 + k % 2))
		_aneis[k].visible = true
		_aneis[k].global_position = p + Vector3(0, 0.12, 0)
	_dizer("luta")


func _iniciar_reunir(alvo: Vector3) -> void:
	estado = "reunir"
	ataque = "reunir"
	_t = _ataque("reunir", "aviso", 1.5)
	recarga["reunir"] = _ataque("reunir", "recarga", 6.0)
	_alvo = _chao(alvo)
	_dizer("sincronia")


func _estado_travado() -> void:
	estado = "travado"
	_travado_t = 5.0
	for k in cartuchos.size():
		cartuchos[k].visible = true
		cartuchos[k].global_position = _chao(centro + Vector3(-2.0 + k * 2.0, 0, -1.0))
	_dizer("travado")


func vulneravel() -> bool:
	return estado == "travado"


func alvo_do_golpe(p: Vector3, _fwd: Vector3) -> String:
	if not vulneravel():
		return "corpo"
	for c in cartuchos:
		if c.visible and c.material_override != _mat_fechado and c.global_position.distance_to(p) < 2.5:
			return "ponto_fraco"
	return "corpo"


func pontos_restantes() -> int:
	return int(dados.get("pontos", 3)) - cartuchos_expostos


func acertar_ponto_fraco() -> int:
	if not vulneravel():
		return pontos_restantes()
	for c in cartuchos:
		if c.visible and c.material_override != _mat_fechado:
			c.material_override = _mat_fechado
			cartuchos_expostos += 1
			break
	if cartuchos_expostos >= int(dados.get("pontos", 3)):
		derrotar()
	return maxf(int(dados.get("pontos", 3)) - cartuchos_expostos, 0)


func derrotar() -> void:
	estado = "vencido"
	_linha.visible = false
	for a in _aneis:
		a.visible = false
	for c in cartuchos:
		c.visible = false
		c.material_override = _mat_fechado
	cartuchos_expostos = int(dados.get("pontos", 3))
	if irmao_a:
		irmao_a.visible = false
	if irmao_b:
		irmao_b.visible = false
