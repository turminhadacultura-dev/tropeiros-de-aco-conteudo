class_name ChefeComandanteCorvo
extends Chefe
## Comandante Corvo, chefão da Fase 10 e fim da jornada.

const FERRO := Color(0.12, 0.14, 0.16)
const OURO := Color(1.0, 0.62, 0.22)
const FISSURA := Color(0.75, 0.18, 0.12)

var comandante: Tropeiro
var maquina: Node3D
var nucleos: Array[MeshInstance3D] = []
var nucleos_apagados := 0
var joaquim: Tropeiro
var _mat_aviso: StandardMaterial3D
var _mat_nucleo: StandardMaterial3D
var _mat_apagado: StandardMaterial3D
var _faixas: Array[MeshInstance3D] = []
var _aneis: Array[MeshInstance3D] = []
var _t := 0.0
var _pausa := 1.5
var _travado_t := 0.0


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"fissura": 2.0, "pulso": 3.0, "espelho": 4.0}
	_rng.seed = 1871
	_mat_aviso = Chefe.mat_aviso()
	_mat_nucleo = Rig.mat(OURO, 0.9)
	_mat_nucleo.emission_enabled = true
	_mat_nucleo.emission = OURO
	_mat_nucleo.emission_energy_multiplier = 2.0
	_mat_apagado = Rig.mat(FERRO, 0.9)
	_build_corpo()
	_build_avisos()
	recolher()


func _build_corpo() -> void:
	maquina = Node3D.new()
	maquina.name = "MaquinaDoTempo"
	add_child(maquina)
	var b := MeshBuf.new()
	Props.box(b, Vector3(0, 1.5, 0), Vector3(3.2, 1.5, 0.35), FERRO)
	for k in 4:
		var ang := TAU * k / 4.0
		var p := Vector3(cos(ang) * 2.1, 1.5 + sin(ang) * 1.2, 0)
		Props.tube(b, PackedVector3Array([Vector3(0, 1.5, 0), p]), 0.08, OURO, 8)
		var n := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.22
		cyl.bottom_radius = 0.22
		cyl.height = 0.18
		n.mesh = cyl
		n.material_override = _mat_nucleo
		n.position = p
		n.rotation.z = PI * 0.5
		maquina.add_child(n)
		nucleos.append(n)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	maquina.add_child(mi)

	comandante = Tropeiro.new()
	comandante.name = "Comandante"
	comandante.poncho_override = Color(0.08, 0.06, 0.05)
	comandante.hat_override = Color(0.05, 0.05, 0.05)
	add_child(comandante)
	comandante.build(1871)
	joaquim = Tropeiro.new()
	joaquim.name = "JoaquimDaMaquina"
	add_child(joaquim)
	joaquim.build(1871)


func _build_avisos() -> void:
	for k in 4:
		var f := _mesh_aviso()
		f.scale = Vector3(12.0, 0.03, 0.8)
		add_child(f)
		f.visible = false
		_faixas.append(f)
	for k in 5:
		var a := _mesh_aviso()
		a.scale = Vector3(2.2, 0.03, 2.2)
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
	global_position = _chao(centro)
	maquina.global_position = global_position
	comandante.visible = true
	comandante.global_position = global_position + Vector3(0, 0, -4.0)
	joaquim.visible = true
	joaquim.global_position = global_position + Vector3(0, 0, 1.5)
	for f in _faixas:
		f.visible = false
	for a in _aneis:
		a.visible = false


func _chao(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z) if world else p.y, p.z)


func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"


func forcar(a: String, alvo: Vector3) -> void:
	ataque = a
	match a:
		"fissura":
			estado = "fissura"
			_t = _ataque(a, "aviso", 1.3)
			recarga[a] = _ataque(a, "recarga", 5.0)
			for k in _faixas.size():
				var f := _faixas[k]
				f.visible = true
				f.global_position = _chao(alvo) + Vector3(cos(TAU * k / 4.0) * 3.0, 0.12, sin(TAU * k / 4.0) * 3.0)
		"pulso":
			estado = "pulso"
			_t = _ataque(a, "aviso", 1.5)
			recarga[a] = _ataque(a, "recarga", 6.0)
			for k in _aneis.size():
				var ang := TAU * k / _aneis.size()
				var p := _chao(alvo + Vector3(cos(ang), 0, sin(ang)) * (3.0 + k % 2))
				_aneis[k].visible = true
				_aneis[k].global_position = p
		"espelho":
			estado = "espelho"
			_t = _ataque(a, "aviso", 1.4)
			recarga[a] = _ataque(a, "recarga", 5.5)
		"travado":
			_estado_travado()
		"vitoria":
			derrotar()


func _process(delta: float) -> void:
	if world == null:
		return
	_descontar_recargas(delta)
	if estado in ["rondando", "guarda"]:
		comandante.global_position = _chao(centro + Vector3(cos(Time.get_ticks_msec() * 0.0002), 0, sin(Time.get_ticks_msec() * 0.0002)) * 4.0)
		comandante.look_at(_chao(player.global_position), Vector3.UP)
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
		"fissura", "espelho":
			if _t <= 0.0:
				if player.global_position.distance_to(maquina.global_position) < 10.0:
					acertou.emit(estado, (player.global_position - maquina.global_position).normalized() * 5.0)
				estado = "rondando"
				for f in _faixas:
					f.visible = false
		"pulso":
			if _t <= 0.0:
				for a in _aneis:
					if a.visible and Vector2(player.global_position.x - a.global_position.x, player.global_position.z - a.global_position.z).length() < 2.2:
						acertou.emit("pulso", (player.global_position - a.global_position).normalized() * 5.0)
						break
				estado = "rondando"
				for a in _aneis:
					a.visible = false
		"travado":
			_travado_t -= delta
			if _travado_t <= 0.0:
				estado = "rondando"


func _estado_travado() -> void:
	estado = "travado"
	_travado_t = 5.0


func vulneravel() -> bool:
	return estado == "travado"


func alvo_do_golpe(p: Vector3, _fwd: Vector3) -> String:
	if not vulneravel():
		return "corpo"
	for n in nucleos:
		if n.material_override != _mat_apagado and n.global_position.distance_to(p) < 3.0:
			return "ponto_fraco"
	return "corpo"


func pontos_restantes() -> int:
	return int(dados.get("pontos", 4)) - nucleos_apagados


func acertar_ponto_fraco() -> int:
	if not vulneravel():
		return pontos_restantes()
	for n in nucleos:
		if n.material_override != _mat_apagado:
			n.material_override = _mat_apagado
			nucleos_apagados += 1
			break
	if nucleos_apagados >= int(dados.get("pontos", 4)):
		derrotar()
	return maxf(int(dados.get("pontos", 4)) - nucleos_apagados, 0)


func derrotar() -> void:
	estado = "vencido"
	for n in nucleos:
		n.material_override = _mat_apagado
	nucleos_apagados = int(dados.get("pontos", 4))
	if comandante:
		comandante.visible = false
