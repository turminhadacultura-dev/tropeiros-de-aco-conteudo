class_name ChefeBalsa
extends Chefe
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
var valvulas_fechadas := 0
var _mat_aviso: StandardMaterial3D
var _mat_valvula: StandardMaterial3D
var _mat_valvula_fechada: StandardMaterial3D
var _faixa: MeshInstance3D
var _rede: MeshInstance3D
var _anel: MeshInstance3D
var _ancora: MeshInstance3D
var _fala: Label3D
var _fala_t := 0.0
var _t := 0.0
var _pausa := 1.5
var _travado_t := 0.0
var _angulo := 0.0
var _alvo_rede := Vector3.ZERO


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"correnteza": 2.0, "rede": 3.0, "redemoinho": 4.0}
	_rng.seed = 1935
	_mat_aviso = Chefe.mat_aviso()
	_mat_valvula = StandardMaterial3D.new()
	_mat_valvula.albedo_color = VALVULA
	_mat_valvula.emission_enabled = true
	_mat_valvula.emission = VALVULA
	_mat_valvula.emission_energy_multiplier = 1.5
	_mat_valvula_fechada = Rig.mat(FERRO_ESCURO, 0.9)
	_build_corpo()
	_build_avisos()
	recolher()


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

	_fala = Label3D.new()
	_fala.name = "FalaDaBalsa"
	_fala.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_fala.no_depth_test = true
	_fala.font_size = 34
	_fala.outline_size = 10
	add_child(_fala)


func _build_avisos() -> void:
	_faixa = _mesh_aviso()
	_faixa.scale = Vector3(15.0, 0.03, 1.2)
	add_child(_faixa)
	_faixa.visible = false

	_rede = _mesh_aviso()
	_rede.scale = Vector3(0.12, 2.5, 4.0)
	add_child(_rede)
	_rede.visible = false

	_anel = _mesh_aviso()
	_anel.scale = Vector3(4.0, 0.03, 4.0)
	add_child(_anel)
	_anel.visible = false

	_ancora = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.12
	cyl.bottom_radius = 0.25
	cyl.height = 1.4
	cyl.radial_segments = 8
	_ancora.mesh = cyl
	_ancora.material_override = Rig.mat(FERRO, 0.9)
	add_child(_ancora)
	_ancora.visible = false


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
	balsa.global_position = global_position
	_faixa.visible = false
	_rede.visible = false
	_anel.visible = false
	_ancora.visible = false
	if motorista:
		motorista.visible = true


func _chao(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z) if world else p.y, p.z)


func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"
		_t = 0.0


func forcar(a: String, alvo: Vector3) -> void:
	ataque = a
	_alvo_rede = alvo
	match a:
		"correnteza":
			_iniciar_correnteza()
		"rede":
			_iniciar_rede(alvo)
		"redemoinho":
			_iniciar_redemoinho(alvo)
		"travado":
			_estado_travado()
		"vitoria":
			derrotar()


func _process(delta: float) -> void:
	if world == null:
		return
	_descontar_recargas(delta)
	if balsa == null:
		return
	_angulo += delta * 0.18
	if estado in ["rondando", "guarda"]:
		var p := centro + Vector3(cos(_angulo), 0.0, sin(_angulo)) * 6.0
		balsa.global_position = _chao(p) + Vector3(0, 1.0, 0)
		balsa.look_at(_chao(player.global_position), Vector3.UP)
		return
	if pausado:
		return
	_fala_t = maxf(_fala_t - delta, 0.0)
	if _fala_t <= 0.0:
		_fala.visible = false
	_t -= delta
	match estado:
		"correnteza":
			if _t <= 0.0:
				_aplicar_correnteza()
				estado = "rondando"
				_faixa.visible = false
		"rede":
			if _t <= 0.0:
				if Vector2(player.global_position.x - _alvo_rede.x, player.global_position.z - _alvo_rede.z).length() < 3.0:
					acertou.emit("rede", (player.global_position - _alvo_rede).normalized() * 3.0)
				estado = "rondando"
				_rede.visible = false
		"redemoinho":
			if _t <= 0.0:
				if Vector2(player.global_position.x - _alvo_rede.x, player.global_position.z - _alvo_rede.z).length() < 4.2:
					acertou.emit("redemoinho", (player.global_position - _alvo_rede).normalized() * 4.5)
				estado = "rondando"
				_anel.visible = false
		"travado":
			_travado_t -= delta
			if _travado_t <= 0.0:
				estado = "rondando"
				_ancora.visible = false
				for v in valvulas:
					v.material_override = _mat_valvula

	if ia and estado == "rondando":
		_pausa -= delta
		if _pausa <= 0.0:
			_pausa = _rng.randf_range(2.5, 4.5)
			var opcoes := []
			for k in recarga:
				if float(recarga[k]) <= 0.0:
					opcoes.append(k)
			if not opcoes.is_empty():
				var a := str(opcoes[_rng.randi() % opcoes.size()])
				forcar(a, player.global_position)


func _iniciar_correnteza() -> void:
	estado = "correnteza"
	ataque = "correnteza"
	_t = _ataque("correnteza", "aviso", 1.4)
	recarga["correnteza"] = _ataque("correnteza", "recarga", 5.0)
	_faixa.visible = true
	_faixa.global_position = _chao(centro) + Vector3(0, 0.12, 0)
	_faixa.look_at(_chao(player.global_position), Vector3.UP)
	_dizer("luta")


func _aplicar_correnteza() -> void:
	var meio := (_faixa.global_position - centro).normalized()
	var lado := player.global_position - centro
	if absf(lado.dot(meio) - 0.0) < 3.0:
		acertou.emit("correnteza", meio * 5.0)


func _iniciar_rede(alvo: Vector3) -> void:
	estado = "rede"
	ataque = "rede"
	_t = _ataque("rede", "aviso", 1.2)
	recarga["rede"] = _ataque("rede", "recarga", 5.5)
	_alvo_rede = _chao(alvo)
	_rede.visible = true
	_rede.global_position = _alvo_rede + Vector3(0, 2.0, 0)
	_rede.look_at(_chao(balsa.global_position), Vector3.UP)
	_dizer("luta")


func _iniciar_redemoinho(alvo: Vector3) -> void:
	estado = "redemoinho"
	ataque = "redemoinho"
	_t = _ataque("redemoinho", "aviso", 1.5)
	recarga["redemoinho"] = _ataque("redemoinho", "recarga", 6.0)
	_alvo_rede = _chao(alvo)
	_anel.visible = true
	_anel.global_position = _alvo_rede + Vector3(0, 0.15, 0)
	_dizer("luta")


func _estado_travado() -> void:
	estado = "travado"
	_travado_t = 4.5
	_ancora.visible = true
	_ancora.global_position = _chao(player.global_position) + Vector3(0, 0.7, 0)
	for v in valvulas:
		v.material_override = _mat_valvula
	_dizer("travado")


func vulneravel() -> bool:
	return estado == "travado"


func alvo_do_golpe(p: Vector3, fwd: Vector3) -> String:
	if not vulneravel():
		return "corpo"
	var melhor := INF
	for v in valvulas:
		if v.material_override == _mat_valvula_fechada:
			continue
		melhor = minf(melhor, v.global_position.distance_to(p))
	if melhor < 2.5:
		return "ponto_fraco"
	return "corpo"


func pontos_restantes() -> int:
	return int(dados.get("pontos", 3)) - valvulas_fechadas


func acertar_ponto_fraco() -> int:
	if not vulneravel():
		return pontos_restantes()
	for i in valvulas.size():
		var v := valvulas[i]
		if v.material_override != _mat_valvula_fechada:
			v.material_override = _mat_valvula_fechada
			valvulas_fechadas += 1
			break
	if valvulas_fechadas >= int(dados.get("pontos", 3)):
		derrotar()
	return maxf(int(dados.get("pontos", 3)) - valvulas_fechadas, 0)


func derrotar() -> void:
	estado = "vencido"
	_faixa.visible = false
	_rede.visible = false
	_anel.visible = false
	_ancora.visible = false
	for v in valvulas:
		v.material_override = _mat_valvula_fechada
	if motorista:
		motorista.visible = false
	valvulas_fechadas = int(dados.get("pontos", 3))
