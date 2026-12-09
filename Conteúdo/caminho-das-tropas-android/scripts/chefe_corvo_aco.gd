class_name ChefeCorvoAco
extends Chefe
## O Corvo-de-Aço (Etapa 22): chefão voador da Fase 7.
## Mergulha, lança plumas e cria um vento de turbina. A sombra dourada
## expõe três válvulas das asas; fechar todas derruba o autômato.

const ACO := Color(0.18, 0.20, 0.22)
const ACO_CLARO := Color(0.36, 0.39, 0.40)
const OURO := Color(1.0, 0.68, 0.20)
const ASA_RAIO := 3.8

var corpo: Node3D
var asas: Array[Node3D] = []
var valvulas: Array[MeshInstance3D] = []
var valvulas_fechadas := 0
var _mat_aviso: StandardMaterial3D
var _mat_valvula: StandardMaterial3D
var _mat_fechada: StandardMaterial3D
var _faixa: MeshInstance3D
var _aneis: Array[MeshInstance3D] = []
var _fala: Label3D
var _t := 0.0
var _pausa := 1.5
var _travado_t := 0.0
var _alvo := Vector3.ZERO
var _voo_t := 0.0


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"mergulho": 2.0, "plumas": 3.0, "turbina": 4.0}
	_rng.seed = 1820
	_mat_aviso = Chefe.mat_aviso()
	_mat_valvula = Rig.mat(OURO, 0.8)
	_mat_valvula.emission_enabled = true
	_mat_valvula.emission = OURO
	_mat_valvula.emission_energy_multiplier = 1.6
	_mat_fechada = Rig.mat(ACO, 0.9)
	_build_corpo()
	_build_avisos()
	recolher()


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
	_fala = Label3D.new()
	_fala.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_fala.no_depth_test = true
	_fala.font_size = 34
	_fala.outline_size = 10
	add_child(_fala)


func _build_avisos() -> void:
	_faixa = _mesh_aviso()
	_faixa.scale = Vector3(16.0, 0.03, 0.8)
	add_child(_faixa)
	_faixa.visible = false
	for k in 6:
		var anel := _mesh_aviso()
		anel.scale = Vector3(1.8, 0.03, 1.8)
		add_child(anel)
		anel.visible = false
		_aneis.append(anel)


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
	global_position = _chao(centro)
	corpo.global_position = global_position + Vector3(0, 5.0, 0)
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
		"mergulho":
			_iniciar_mergulho(alvo)
		"plumas":
			_iniciar_plumas(alvo)
		"turbina":
			_iniciar_turbina(alvo)
		"travado":
			_estado_travado()
		"vitoria":
			derrotar()


func _process(delta: float) -> void:
	if world == null:
		return
	_descontar_recargas(delta)
	if estado in ["rondando", "guarda"]:
		_voo_t += delta
		var p := centro + Vector3(cos(_voo_t * 0.42), 0.0, sin(_voo_t * 0.42)) * 8.0
		corpo.global_position = _chao(p) + Vector3(0, 5.0 + sin(_voo_t * 1.6) * 0.8, 0)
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
		"mergulho":
			if _t <= 0.0:
				if Vector2(player.global_position.x - _alvo.x, player.global_position.z - _alvo.z).length() < 3.5:
					acertou.emit("mergulho", (player.global_position - _alvo).normalized() * 5.0)
				estado = "rondando"
				_faixa.visible = false
		"plumas":
			if _t <= 0.0:
				for anel in _aneis:
					if anel.visible:
						var d := Vector2(player.global_position.x - anel.global_position.x,
							player.global_position.z - anel.global_position.z).length()
						if d < 1.8:
							acertou.emit("plumas", (player.global_position - anel.global_position).normalized() * 3.5)
							break
				estado = "rondando"
				for anel in _aneis:
					anel.visible = false
		"turbina":
			if _t <= 0.0:
				var d := Vector2(player.global_position.x - corpo.global_position.x,
					player.global_position.z - corpo.global_position.z).length()
				if d < 8.0:
					acertou.emit("turbina", (player.global_position - corpo.global_position).normalized() * 4.5)
				estado = "rondando"
		"travado":
			_travado_t -= delta
			if _travado_t <= 0.0:
				estado = "rondando"
				_faixa.visible = false


func _iniciar_mergulho(alvo: Vector3) -> void:
	estado = "mergulho"
	ataque = "mergulho"
	_t = _ataque("mergulho", "aviso", 1.2)
	recarga["mergulho"] = _ataque("mergulho", "recarga", 4.5)
	_alvo = _chao(alvo)
	_faixa.visible = true
	_faixa.global_position = _alvo + Vector3(0, 0.12, 0)
	_faixa.look_at(_chao(corpo.global_position), Vector3.UP)
	_dizer("luta")


func _iniciar_plumas(alvo: Vector3) -> void:
	estado = "plumas"
	ataque = "plumas"
	_t = _ataque("plumas", "aviso", 1.4)
	recarga["plumas"] = _ataque("plumas", "recarga", 5.0)
	for k in _aneis.size():
		var ang := TAU * k / _aneis.size()
		var p := _chao(alvo + Vector3(cos(ang), 0, sin(ang)) * (3.0 + k % 2))
		_aneis[k].visible = true
		_aneis[k].global_position = p + Vector3(0, 0.12, 0)
	_dizer("luta")


func _iniciar_turbina(alvo: Vector3) -> void:
	estado = "turbina"
	ataque = "turbina"
	_t = _ataque("turbina", "aviso", 1.5)
	recarga["turbina"] = _ataque("turbina", "recarga", 6.0)
	_alvo = _chao(alvo)
	_dizer("luta")


func _estado_travado() -> void:
	estado = "travado"
	_travado_t = 4.5
	corpo.global_position = _chao(centro) + Vector3(0, 1.2, 0)
	_dizer("travado")


func vulneravel() -> bool:
	return estado == "travado"


func alvo_do_golpe(p: Vector3, _fwd: Vector3) -> String:
	if not vulneravel():
		return "corpo"
	for v in valvulas:
		if v.material_override != _mat_fechada and v.global_position.distance_to(p) < 2.8:
			return "ponto_fraco"
	return "corpo"


func pontos_restantes() -> int:
	return int(dados.get("pontos", 3)) - valvulas_fechadas


func acertar_ponto_fraco() -> int:
	if not vulneravel():
		return pontos_restantes()
	for v in valvulas:
		if v.material_override != _mat_fechada:
			v.material_override = _mat_fechada
			valvulas_fechadas += 1
			break
	if valvulas_fechadas >= int(dados.get("pontos", 3)):
		derrotar()
	return maxf(int(dados.get("pontos", 3)) - valvulas_fechadas, 0)


func derrotar() -> void:
	estado = "vencido"
	_faixa.visible = false
	for a in _aneis:
		a.visible = false
	for v in valvulas:
		v.material_override = _mat_fechada
	valvulas_fechadas = int(dados.get("pontos", 3))
