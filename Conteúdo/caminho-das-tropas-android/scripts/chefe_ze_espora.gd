class_name ChefeZeEspora
extends Chefe
## O Zé Espora (Etapa 18): o batedor do Corvo, montado numa mula blindada.
## Chefão da Fase 1, na arena da última toca.
##
## Três ataques, cada um com um aviso visível antes (para o jogador aprender):
## - **investida**: a mula raspa o chão, uma faixa vermelha marca o caminho e ela
##   dispara em linha reta. Se bater num mourão, fica **tonta** e a fita da sela
##   fica à mostra (é o ponto fraco);
## - **laço**: o Zé gira o laço por cima do chapéu e um círculo marca o chão em
##   volta do jogador. Quem fica dentro, de pé, é laçado (agachar [C] escapa);
## - **coice**: quem fica atrás da mula leva um coice (a mula baixa a cabeça e
##   levanta a garupa antes).
##
## Quem decide o que o golpe do jogador faz é o `Combate`; aqui fica o corpo,
## a cabeça e os ataques do chefe.

const RONDA_DIST := 7.5
const RONDA_VEL := 3.2
const INVESTIDA_VEL := 14.0
const INVESTIDA_MAX := 24.0
const LACO_RAIO := 2.4
const COICE_DIST := 3.4
const TONTO_TEMPO := 3.6
## A mula, de ponta a ponta (no espaço do chefe, -Z é a frente).
const FRENTE_Z := -1.15
const TRAS_Z := 0.95

## Os mourões da arena (onde a investida para). Estados próprios: investida,
## laco, coice e tonto (o travado do Zé).
var troncos: Array[Vector3] = []
var _no := -1
var _outro := -1
var _linha: MeshInstance3D
var _armada_tarde := false
var _sal: MeshInstance3D
var _tempo_sal := 0.0


func _mourao_perto() -> int:
	for k in troncos.size():
		if player.global_position.distance_to(troncos[k]) < 3.1:
			return k
	return -1


func dica_arena() -> String:
	if _outro >= 0:
		return "Passe para o outro lado da corda."
	if _no >= 0:
		return "Feche o laço durante a investida [E]." if ato > 1 else "Amarre a outra ponta em outro mourão [E]."
	if bolsa and bolsa.contar("sal") > 0 and estado == "rondando":
		return "Mire no chão [E] para usar sal ou una dois mourões."
	return "Una dois mourões com [E] para derrubar a mula."


func foco(cam: Vector3, fwd: Vector3) -> String:
	var k := _mourao_perto()
	if k >= 0:
		return "[E] Desatar a corda" if k == _no or _outro >= 0 else "[E] Amarrar a corda"
	if bolsa and bolsa.contar("sal") > 0 and _tempo_sal <= 0 and estado == "rondando" and fwd.y < -0.4 and player.global_position.distance_to(centro) < raio - 1.5:
		return "[E] Espalhar sal no chão ×%d" % bolsa.contar("sal")
	return ""


func interagir() -> void:
	var k := _mourao_perto()
	if k < 0:
		if bolsa and _tempo_sal <= 0 and estado == "rondando" and bolsa.remover("sal"):
			_sal = MeshInstance3D.new()
			var b := MeshBuf.new()
			Props.ell(b, Vector3.ZERO, Vector3(0.6,0.14,0.6), Color("fff5dc"))
			_sal.mesh = b.to_mesh(Props.vc_mat())
			get_parent().add_child(_sal)
			_sal.global_position = player.global_position + Vector3.UP * 0.08
			_tempo_sal = 10.0
		return
	if k == _no or _outro >= 0:
		_desatar()
	elif _no < 0:
		_no = k
	else:
		_outro = k
		_armada_tarde = estado == "investida" or (estado == "aviso" and ataque == "investida" and _t <= 0.55)
		var a := troncos[_no] + Vector3.UP * 0.55
		var b := troncos[k] + Vector3.UP * 0.55
		_linha = MeshInstance3D.new()
		var fio := BoxMesh.new()
		fio.size = Vector3(0.075, 0.075, a.distance_to(b))
		_linha.mesh = fio
		_linha.material_override = Rig.mat(Color("f0bc63"), 0.9)
		get_parent().add_child(_linha)
		_linha.global_position = (a + b) / 2
		_linha.look_at(b)


func _desatar() -> void:
	if is_instance_valid(_linha):
		_linha.queue_free()
	_no = -1
	_outro = -1


func _limpar_iscas() -> void:
	_desatar()
	_tempo_sal = 0
	if is_instance_valid(_sal):
		_sal.queue_free()


func _tropecar(i: int) -> void:
	estado = "tonto"
	ataque = ""
	_t = TONTO_TEMPO
	_poeira.emitting = false
	_estrelas.visible = true
	travou.emit(i)
	_dizer("tonto")
	recarga["investida"] = _ataque("investida", "recarga", 4.5)


var mule: Mule
var rider: Tropeiro
var fitas: Array[MeshInstance3D] = []
var _chapas: Array[MeshInstance3D] = []
var _corpo: AnimatableBody3D
var _pausa := 1.5
var _lado := 1.0
var _lado_t := 0.0
var _rumo := Vector3.FORWARD
var _alvo := Vector3.ZERO
var _andou := 0.0
var _acertou_nesta := false
var _fala_t := 4.0

# Os avisos (no chão e no ar): top-level, não giram com o chefe.
var _faixa: Node3D
var _anel: MeshInstance3D
var _laco_cabeca: MeshInstance3D
var _estrelas: Node3D
var _corda: MeshInstance3D
var _mat_aviso: StandardMaterial3D
var _mat_fita: StandardMaterial3D
var _poeira: GPUParticles3D

# O Zé, a pé, depois de cair.
var _fuga_t := 0.0
## O modelo do Blender (ze_espora.glb) que entra no lugar do Tropeiro por código na queda.
## Fica null se o arquivo não existe: aí o Tropeiro cai e foge como antes.
var _ze_pe: ZeAPe


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"investida": 1.5, "laco": 3.0, "coice": 0.0}
	_rng.seed = 4242
	# A mula do Blender com o Zé montado (MulaZe); sem os .glb, a mula de peças (mula_blindada.glb) ou a de código.
	mule = MulaZe.new() if MulaZe.disponivel() else Mule.new()
	mule.name = "MulaBlindada"
	add_child(mule)
	mule.modelo_proprio = "personagens/mula_blindada"
	mule.build("sela", 1871, sounds)
	_blindar()
	rider = Tropeiro.new()
	rider.name = "ZeEspora"
	rider.poncho_override = Color(0.13, 0.11, 0.11)
	rider.hat_override = Color(0.1, 0.08, 0.07)
	rider.build(77)
	mule.attach_rider(rider)
	rider.set_riding()
	# O corpo que o jogador não atravessa (e que o empurra na investida).
	_corpo = AnimatableBody3D.new()
	_corpo.sync_to_physics = false
	var col := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(0.85, 1.5, 2.0)
	col.shape = bx
	col.position = Vector3(0, 1.05, -0.1)
	_corpo.add_child(col)
	add_child(_corpo)
	_build_avisos()


## As chapas de ferro da mula e as três fitas da sela (o ponto fraco).
func _blindar() -> void:
	var ferro := Rig.mat(Color(0.42, 0.43, 0.45), 0.38)
	var rebite := Rig.mat(Color(0.25, 0.22, 0.2), 0.5)
	var b := mule.body
	if mule is MulaZe:
		_fitas_da_sela(b)   # a armadura já vem no modelo; só as fitas (o ponto fraco) são de código
		return
	var modelada := _chapas_do_modelo()
	for s in ([] if modelada else [-1.0, 1.0]):
		# Chapas dos lados: duas, sobrepostas como escamas.
		for k in 2:
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.05, 0.46, 0.7)
			mi.mesh = bm
			mi.material_override = ferro
			mi.position = Vector3(s * 0.4, 1.06, -0.42 + k * 0.62)
			mi.rotation.z = s * 0.12
			b.add_child(mi)
			_chapas.append(mi)
			for r in 3:
				var rv := MeshInstance3D.new()
				var sm := SphereMesh.new()
				sm.radius = 0.025
				sm.height = 0.05
				rv.mesh = sm
				rv.material_override = rebite
				rv.position = Vector3(s * 0.03, 0.17, -0.25 + r * 0.25)
				mi.add_child(rv)
	# Peitoral.
	if modelada:
		_fitas_da_sela(b)
		return
	var peito := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(0.66, 0.5, 0.05)
	peito.mesh = pm
	peito.material_override = ferro
	peito.position = Vector3(0, 1.0, -0.92)
	peito.rotation.x = -0.25
	b.add_child(peito)
	_chapas.append(peito)
	# Testeira (a chapa da cabeça).
	var test := MeshInstance3D.new()
	var tm := BoxMesh.new()
	# No espaço da cabeça, o eixo Y aponta para o focinho e o Z para o topo.
	tm.size = Vector3(0.22, 0.42, 0.05)
	test.mesh = tm
	test.material_override = ferro
	test.position = Vector3(0, 0.2, 0.13)
	mule.head.add_child(test)
	_chapas.append(test)
	_fitas_da_sela(b)


## As chapas de ferro do Blender (mula_blindada_chapas.glb: 6 placas com rebites, o peitoral e a
## testeira). Cada uma vira um MeshInstance3D solto, para cair da mula como as de código.
## Devolve false se o modelo não existe.
func _chapas_do_modelo() -> bool:
	if mule.modelo_proprio == "" or not Modelos.tem(mule.modelo_proprio + "_chapas"):
		return false
	var raiz := Modelos.criar(mule.modelo_proprio + "_chapas")
	if raiz == null:
		return false
	var cabeca_no_corpo := mule.neck.transform * mule.head.transform   # a pose de descanso, ainda sem animar
	for node: Node in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var xf := Transform3D()
		var n: Node = mi
		while n != null and n != raiz:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var chapa := MeshInstance3D.new()
		chapa.name = String(mi.name)
		chapa.mesh = mi.mesh
		if String(mi.name).contains("testeira"):
			mule.head.add_child(chapa)
			chapa.transform = cabeca_no_corpo.affine_inverse() * xf
		else:
			mule.body.add_child(chapa)
			chapa.transform = xf
		_chapas.append(chapa)
	raiz.free()
	return true


## As três fitas de couro trançado que prendem a sela (cilha): vermelhas. É o ponto fraco do chefão.
func _fitas_da_sela(b: Node3D) -> void:
	_mat_fita = StandardMaterial3D.new()
	_mat_fita.albedo_color = Color(0.78, 0.12, 0.08)
	_mat_fita.roughness = 0.7
	_mat_fita.emission_enabled = true
	_mat_fita.emission = Color(1.0, 0.25, 0.1)
	_mat_fita.emission_energy_multiplier = 0.0
	for k in 3:
		var f := MeshInstance3D.new()
		var fm := BoxMesh.new()
		fm.size = Vector3(0.9, 0.06, 0.07)
		f.mesh = fm
		f.material_override = _mat_fita
		f.position = Vector3(0, 1.5, -0.12 + k * 0.17)
		b.add_child(f)
		# As pontas descem pelos lados da barriga.
		for s in [-1.0, 1.0]:
			var p := MeshInstance3D.new()
			var pmm := BoxMesh.new()
			pmm.size = Vector3(0.03, 0.55, 0.07)
			p.mesh = pmm
			p.material_override = _mat_fita
			p.position = Vector3(s * 0.44, -0.3, 0)
			f.add_child(p)
		fitas.append(f)


func _build_avisos() -> void:
	_mat_aviso = Chefe.mat_aviso()
	# A faixa da investida: pedaços que seguem o relevo.
	_faixa = Node3D.new()
	_faixa.top_level = true
	add_child(_faixa)
	for k in 12:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(1.5, 1.7)
		qm.orientation = PlaneMesh.FACE_Y
		q.mesh = qm
		q.material_override = _mat_aviso
		_faixa.add_child(q)
	_faixa.visible = false
	# O círculo do laço.
	_anel = MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = LACO_RAIO - 0.18
	tor.outer_radius = LACO_RAIO
	tor.rings = 32
	tor.ring_segments = 4
	_anel.mesh = tor
	_anel.material_override = _mat_aviso
	_anel.top_level = true
	_anel.visible = false
	add_child(_anel)
	# O laço girando por cima do chapéu.
	_laco_cabeca = MeshInstance3D.new()
	var tl := TorusMesh.new()
	tl.inner_radius = 0.62
	tl.outer_radius = 0.66
	tl.rings = 20
	tl.ring_segments = 4
	_laco_cabeca.mesh = tl
	_laco_cabeca.material_override = Rig.mat(Color(0.62, 0.5, 0.3), 0.9)
	_laco_cabeca.position = Vector3(0.2, 3.1, 0)
	_laco_cabeca.visible = false
	add_child(_laco_cabeca)
	# A corda, no arremesso.
	_corda = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.02
	cm.bottom_radius = 0.02
	cm.height = 1.0
	cm.radial_segments = 4
	_corda.mesh = cm
	_corda.material_override = Rig.mat(Color(0.62, 0.5, 0.3), 0.9)
	_corda.top_level = true
	_corda.visible = false
	add_child(_corda)
	# As estrelinhas da mula tonta.
	_estrelas = Node3D.new()
	_estrelas.position = Vector3(0, 2.15, -1.35)
	_estrelas.visible = false
	add_child(_estrelas)
	for k in 4:
		var e := MeshInstance3D.new()
		var em := SphereMesh.new()
		em.radius = 0.11
		em.height = 0.22
		e.mesh = em
		e.material_override = Rig.mat(Color(1.0, 0.85, 0.3), 0.5, 2.5)
		var a := TAU * k / 4.0
		e.position = Vector3(cos(a), 0, sin(a)) * 0.45
		_estrelas.add_child(e)
	# Poeira da investida.
	_poeira = GPUParticles3D.new()
	_poeira.amount = 40
	_poeira.lifetime = 1.0
	_poeira.emitting = false
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 60.0
	pm.initial_velocity_min = 0.6
	pm.initial_velocity_max = 1.6
	pm.gravity = Vector3(0, -0.6, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.4
	pm.color = Color(0.62, 0.45, 0.32, 0.55)
	_poeira.process_material = pm
	var dm := SphereMesh.new()
	dm.radius = 0.18
	dm.height = 0.36
	var dmat := StandardMaterial3D.new()
	dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.vertex_color_use_as_albedo = true
	dm.material = dmat
	_poeira.draw_pass_1 = dm
	_poeira.position = Vector3(0, 0.2, 0.6)
	add_child(_poeira)


# ---------------------------------------------------------------- consultas

func frente() -> Vector3:
	var f := -global_basis.z
	f.y = 0.0
	return f.normalized()


## Distância do ponto `p` até a mula (o segmento do focinho à garupa), no chão.
func dist_corpo(p: Vector3) -> float:
	var a := global_transform * Vector3(0, 0, FRENTE_Z)
	var b := global_transform * Vector3(0, 0, TRAS_Z)
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var ap := Vector2(p.x - a.x, p.z - a.z)
	var t := clampf(ap.dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return (ap - ab * t).length()


## O jogador está atrás da mula (na garupa, ao alcance do coice)?
func atras(p: Vector3) -> bool:
	var to := p - global_position
	to.y = 0.0
	if to.length() > COICE_DIST or to.length() < 0.01:
		return false
	return frente().dot(to.normalized()) < -0.55


func pontos_restantes() -> int:
	var n := 0
	for f in fitas:
		if f.visible:
			n += 1
	return n


func vulneravel() -> bool:
	return estado == "tonto"


## O golpe acerta a mula (no corpo, à frente do jogador); tonta, é a fita.
func alvo_do_golpe(p: Vector3, fwd: Vector3) -> String:
	var d := dist_corpo(p)
	if d > 2.4:
		return ""
	if d >= 1.0:
		var to := global_position - p
		to.y = 0.0
		var f := Vector3(fwd.x, 0.0, fwd.z)
		if f.normalized().dot(to.normalized()) <= 0.3:
			return ""
	return "ponto_fraco" if vulneravel() else "corpo"


# ---------------------------------------------------------------- ações

## No meio da arena, de frente para a trilha (de onde o jogador chega).
func recolher() -> void:
	_limpar_iscas()
	global_position = centro + rumo * 1.5
	rotation.y = atan2(-rumo.x, -rumo.z)
	_assentar()


## A luta começa: o Zé sai da guarda.
func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"
		_pausa = 1.6


## Força um ataque (o autoteste e as capturas). `alvo`: para onde mira.
func forcar(a: String, alvo: Vector3) -> void:
	_entrar_aviso(a)
	_alvo = alvo
	if a != "coice":
		_mirar(alvo)


## A fita do ponto fraco foi golpeada: uma a menos. Devolve quantas sobram.
func acertar_ponto_fraco() -> int:
	for f in fitas:
		if f.visible:
			f.visible = false
			break
	var n := pontos_restantes()
	if n > 0:
		_dizer("fita")
	# A mula acorda do susto: a luta continua.
	_sair_tonto()
	return n


## Perdeu: a sela escorrega, o Zé cai e foge a pé; a mula fica, calma.
func derrotar() -> void:
	_limpar_iscas()
	if estado in ["caindo", "vencido"]:
		return
	_limpar_avisos()
	estado = "caindo"
	_estrelas.visible = false
	_mat_fita.emission_energy_multiplier = 0.0
	for f in fitas:
		f.visible = false
	if mule is MulaZe:
		_derrotar_desmontando()
		return
	var gt := rider.global_transform
	rider.get_parent().remove_child(rider)
	add_child(rider)
	rider.global_transform = gt
	rider.set_riding(false)
	_ze_pe = _criar_ze_a_pe(gt)
	var quem: Node3D = _ze_pe if _ze_pe != null else rider
	_voz().say("Ai! A sela!", 2.5)
	if _ze_pe != null:
		_ze_pe.tocar("reacao_golpe_direita")
	var lado := global_basis.x * 1.3
	var chao := global_position + lado
	chao.y = world.height_at(chao.x, chao.z) if world else global_position.y
	var tw := create_tween()
	tw.tween_property(quem, "global_position", chao, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if _ze_pe == null:
		tw.parallel().tween_property(rider, "rotation:z", -1.45, 0.7)
	tw.tween_interval(1.4)
	if _ze_pe == null:
		tw.tween_property(rider, "rotation:z", 0.0, 0.6)
	else:
		# De pé de novo, olha para o jogador um instante e sai correndo de costas.
		tw.tween_callback(func() -> void: _ze_pe.tocar("parado_olhando"))
		tw.tween_interval(0.6)
	tw.tween_callback(func() -> void:
		estado = "vencido"
		_fuga_t = 8.0
		_voz().say("O Corvo vai saber disso!", 3.0)
		if _ze_pe != null:
			_ze_pe.tocar("correr_de_costas"))
	# As chapas caem da mula.
	for c in _chapas:
		var g := c.global_transform
		c.get_parent().remove_child(c)
		add_child(c)
		c.global_transform = g
		var p := c.global_position
		var y := (world.height_at(p.x, p.z) if world else p.y - 1.0) + 0.04
		var t2 := create_tween()
		t2.tween_property(c, "global_position:y", y, 0.5 + _rng.randf() * 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t2.parallel().tween_property(c, "rotation:x", _rng.randf_range(-1.5, 1.5), 0.5)


## A derrota com o modelo do Blender: o Zé DESMONTA (a animação do .glb) e, quando pisa no chão,
## o Zé a pé entra no lugar dele, olha o jogador e foge correndo de costas.
func _derrotar_desmontando() -> void:
	var mz := mule as MulaZe
	var rg := rider.global_transform
	rider.get_parent().remove_child(rider)
	add_child(rider)
	rider.global_transform = rg
	var dur := mz.ze_desmontar()
	_voz().say("Ai! A sela!", 2.5)
	await mz.ze_no_chao
	var chao := mz.ze_posicao()
	chao.y = world.height_at(chao.x, chao.z) if world else chao.y
	var gt := Transform3D(mz.global_basis, chao)
	_ze_pe = _criar_ze_a_pe(gt)
	mz.esconder_ze()
	if _ze_pe != null:
		_ze_pe.global_position = chao
		_ze_pe.tocar("parado_olhando")
	await get_tree().create_timer(0.8).timeout
	estado = "vencido"
	_fuga_t = 8.0
	_voz().say("O Corvo vai saber disso!", 3.0)
	if _ze_pe != null:
		_ze_pe.tocar("correr_de_costas")


func _entrar_aviso(a: String) -> void:
	_limpar_avisos()
	estado = "aviso"
	ataque = a
	_t = _ataque(a, "aviso", 1.2)
	_acertou_nesta = false
	match a:
		"investida":
			_faixa.visible = true
			_poeira.emitting = true
		"laco":
			_laco_cabeca.visible = true
			_anel.visible = true
			_alvo = player.global_position if player else global_position
		"coice":
			pass


func _limpar_avisos() -> void:
	_faixa.visible = false
	_anel.visible = false
	_laco_cabeca.visible = false
	_corda.visible = false
	_poeira.emitting = false
	if mule:
		mule.body.rotation.x = 0.0


func _sair_tonto() -> void:
	if estado != "tonto":
		return
	estado = "rondando"
	_estrelas.visible = false
	_mat_fita.emission_energy_multiplier = 0.0
	mule.head.rotation.z = 0.0
	_pausa = 1.4
	recarga["investida"] = maxf(float(recarga["investida"]), 2.0)


func _falar(t: String) -> void:
	if rider != null:
		_voz().say(t, 2.8)


func _mirar(p: Vector3) -> void:
	var to := p - global_position
	to.y = 0.0
	if to.length() > 0.05:
		_rumo = to.normalized()
		rotation.y = atan2(-_rumo.x, -_rumo.z)


# ---------------------------------------------------------------- quadro a quadro

func _process(delta: float) -> void:
	if mule == null or pausado:
		return
	_andou = 0.0
	_descontar_recargas(delta)
	if _tempo_sal > 0:
		_tempo_sal -= delta
		if _tempo_sal <= 0:
			_sal.queue_free()
		elif estado == "rondando":
			var dir := (_sal.global_position - global_position).slide(Vector3.UP)
			if dir.length() < 1.4:
				_tempo_sal = 0
				_sal.queue_free()
				_tropecar(-1)
			else:
				_olhar_jogador(delta, 3.0)
				_mover(dir.normalized(), delta * 3.8)
				_assentar()
			return
	match estado:
		"guarda":
			_olhar_jogador(delta, 2.0)
		"rondando":
			_rondar(delta)
		"aviso":
			_avisar(delta)
		"investida":
			_investir(delta)
		"laco":
			_t -= delta
			if _t <= 0.0:
				_corda.visible = false
				_voltar_ronda()
		"coice":
			_t -= delta
			mule.body.rotation.x = lerpf(mule.body.rotation.x, 0.0, clampf(delta * 6.0, 0.0, 1.0))
			if _t <= 0.0:
				_voltar_ronda()
		"tonto":
			_t -= delta
			_estrelas.rotation.y += delta * 4.0
			_mat_fita.emission_energy_multiplier = 1.2 + sin(_t * 9.0) * 0.8
			if _t <= 0.0:
				_sair_tonto()
		"vencido":
			_fugir(delta)
	_assentar()
	mule.animate(_andou, delta, true)
	if estado == "tonto":
		# Cabeça baixa, balançando: a mula está zonza.
		mule.neck.rotation.x -= 0.35
		mule.head.rotation.z = sin(_t * 5.0) * 0.25
	if estado in ["rondando", "investida"] and _fala_t > 0.0:
		_fala_t -= delta
		if _fala_t <= 0.0:
			_fala_t = _rng.randf_range(7.0, 12.0)
			_dizer("luta")


func _olhar_jogador(delta: float, vel: float) -> void:
	if player == null:
		return
	var to := player.global_position - global_position
	to.y = 0.0
	if to.length() < 0.1:
		return
	var alvo := atan2(-to.x, -to.z)
	rotation.y = lerp_angle(rotation.y, alvo, clampf(delta * vel, 0.0, 1.0))


func _mover(dir: Vector3, dist: float) -> void:
	var np := global_position + dir * dist
	var off := np - centro
	off.y = 0.0
	if off.length() > raio - 1.5:
		off = off.normalized() * (raio - 1.5)
		np = Vector3(centro.x + off.x, np.y, centro.z + off.z)
	_andou += Vector2(np.x - global_position.x, np.z - global_position.z).length()
	global_position = np


func _rondar(delta: float) -> void:
	if not ia or player == null:
		_olhar_jogador(delta, 3.0)
		return
	var to := player.global_position - global_position
	to.y = 0.0
	var d := to.length()
	var dir := to / maxf(d, 0.01)
	_lado_t -= delta
	if _lado_t <= 0.0:
		_lado_t = _rng.randf_range(2.5, 4.5)
		_lado = -_lado
	var tan := Vector3(-dir.z, 0, dir.x) * _lado
	var mv := dir * clampf((d - RONDA_DIST) * 0.5, -1.0, 1.0) + tan * 0.7
	if ato == 3:
		var radial := (global_position - centro).slide(Vector3.UP)
		if radial.length() > 0.2:
			mv = radial.normalized().rotated(Vector3.UP, PI * 0.5) + radial.normalized() * clampf((7.0 - radial.length()) * 0.5, -1, 1)
	if mv.length() > 0.01:
		_mover(mv.normalized(), RONDA_VEL * delta * (1.8 if ato == 3 else 1.0))
	_olhar_jogador(delta, 3.0)
	_pausa -= delta
	if _pausa > 0.0:
		return
	# Escolhe o ataque: o coice só para quem está na garupa.
	if atras(player.global_position) and float(recarga["coice"]) <= 0.0:
		_entrar_aviso("coice")
	elif d > 5.0 and float(recarga["investida"]) <= 0.0:
		_entrar_aviso("investida")
	elif d < 11.0 and float(recarga["laco"]) <= 0.0:
		_entrar_aviso("laco")


func _avisar(delta: float) -> void:
	_t -= delta
	var total := _ataque(ataque, "aviso", 1.2)
	match ataque:
		"investida":
			# Segue o jogador até 70% do aviso; depois trava a mira (quem pula
			# para o lado na hora certa escapa).
			if ia and player and _t > total * 0.3 + (0.35 if avisado else 0.0):
				_alvo = player.global_position
				_mirar(_alvo)
			mule.body.rotation.x = sin(_t * 18.0) * 0.05 - 0.06
			_desenhar_faixa()
		"laco":
			if ia and player and _t > total * 0.3 + (0.35 if avisado else 0.0):
				_alvo = player.global_position
			_olhar_jogador(delta, 4.0)
			_laco_cabeca.rotation.y += delta * 14.0
			_desenhar_anel()
		"coice":
			mule.body.rotation.x = lerpf(mule.body.rotation.x, 0.22, clampf(delta * 8.0, 0.0, 1.0))
	if _t > 0.0:
		return
	match ataque:
		"investida":
			estado = "investida"
			_faixa.visible = false
			_t = INVESTIDA_MAX / INVESTIDA_VEL
			mule.body.rotation.x = 0.0
		"laco":
			_arremessar_laco()
		"coice":
			_dar_coice()


func _desenhar_faixa() -> void:
	var f := frente()
	var n := _faixa.get_child_count()
	for k in n:
		var q := _faixa.get_child(k) as Node3D
		var p := global_position + f * (1.5 + k * 1.7)
		var off := p - centro
		off.y = 0.0
		q.visible = off.length() < raio
		p.y = (world.height_at(p.x, p.z) if world else p.y) + 0.06
		q.global_position = p
		q.global_rotation = Vector3(0, rotation.y, 0)


func _desenhar_anel() -> void:
	var p := _alvo
	p.y = (world.height_at(p.x, p.z) if world else p.y) + 0.08
	_anel.global_position = p


func _investir(delta: float) -> void:
	_t -= delta
	var passo := INVESTIDA_VEL * delta
	var antes := global_position
	_mover(_rumo, passo)
	_poeira.emitting = true
	if _outro >= 0:
		var a := troncos[_no].slide(Vector3.UP)
		var b := troncos[_outro].slide(Vector3.UP)
		var p := global_position.slide(Vector3.UP)
		if Geometry3D.get_closest_point_to_segment(p, a, b).distance_to(p) < 0.8:
			_desatar()
			if ato == 1 or _armada_tarde:
				_tropecar(-1)
				return
			_falar("Já vi essa corda!")
			var salto := mule.create_tween()
			salto.tween_property(mule, "position:y", mule.position.y + 0.8, 0.16)
			salto.tween_property(mule, "position:y", mule.position.y, 0.18)
	# Bateu num mourão: a mula fica tonta.
	for i in troncos.size():
		var tp := troncos[i]
		if Vector2(global_position.x - tp.x, global_position.z - tp.z).length() < 1.45:
			global_position = antes
			_tropecar(i)
			return
	# Atropelou o jogador (uma vez por investida).
	if player and not _acertou_nesta and dist_corpo(player.global_position) < 0.95:
		_acertou_nesta = true
		var lado := Vector3(-_rumo.z, 0, _rumo.x)
		if lado.dot(player.global_position - global_position) < 0.0:
			lado = -lado
		acertou.emit("investida", (lado * 0.7 + _rumo * 0.7).normalized() * 9.0 + Vector3.UP * 4.0)
	# Chegou na beira da arena ou acabou o fôlego.
	var parou := Vector2(global_position.x - antes.x, global_position.z - antes.z).length() < passo * 0.5
	if _t <= 0.0 or parou:
		_poeira.emitting = false
		recarga["investida"] = _ataque("investida", "recarga", 4.5)
		_voltar_ronda()


func _arremessar_laco() -> void:
	estado = "laco"
	_t = 0.45
	_laco_cabeca.visible = false
	_anel.visible = false
	recarga["laco"] = _ataque("laco", "recarga", 6.0)
	# A corda vai da mão do Zé até o círculo.
	var de := global_position + Vector3(0, 2.6, 0)
	var ate := _alvo + Vector3(0, 0.6, 0)
	var meio := (de + ate) * 0.5
	var v := ate - de
	_corda.visible = true
	_corda.global_transform = Rig.along(meio, v)
	_corda.scale = Vector3(1, v.length(), 1)
	if player == null:
		return
	var off := player.global_position - _alvo
	off.y = 0.0
	if off.length() < LACO_RAIO and not player.crouching:
		var puxa := global_position - player.global_position
		puxa.y = 0.0
		acertou.emit("laco", puxa.normalized() * 3.5 + Vector3.UP * 1.5)


func _dar_coice() -> void:
	estado = "coice"
	_t = 0.5
	mule.body.rotation.x = -0.35
	recarga["coice"] = _ataque("coice", "recarga", 2.5)
	if player and atras(player.global_position):
		var tras := -frente()
		acertou.emit("coice", tras * 11.0 + Vector3.UP * 4.5)


func _voltar_ronda() -> void:
	_limpar_avisos()
	estado = "rondando"
	ataque = ""
	_pausa = _rng.randf_range(1.0, 1.8)


func _fugir(delta: float) -> void:
	# O Zé, a pé, some no mato; a mula fica, sossegada.
	if _fuga_t <= 0.0:
		return
	_fuga_t -= delta
	if _ze_pe != null:
		_fugir_ze_a_pe(delta)
		return
	_fugir_a_pe(rider, delta, _fuga_t)


## O Zé do modelo novo foge correndo de costas, de frente para a arena.
func _fugir_ze_a_pe(delta: float) -> void:
	if not _ze_pe.visible:
		return
	var fora := _ze_pe.global_position - centro
	fora.y = 0.0
	fora = fora.normalized() if fora.length() > 0.1 else Vector3.FORWARD
	var p := _ze_pe.global_position + fora * 3.4 * delta
	p.y = world.height_at(p.x, p.z) if world else p.y
	_ze_pe.global_position = p
	_ze_pe.global_rotation.y = atan2(fora.x, fora.z)
	if _fuga_t <= 0.0:
		_ze_pe.visible = false


## Troca o Tropeiro por código pelo modelo do Blender, no mesmo lugar. Null se não há .glb.
func _criar_ze_a_pe(onde: Transform3D) -> ZeAPe:
	var z := ZeAPe.new()
	z.name = "ZeEspora_a_pe"
	if not z.build():
		z.free()
		return null
	add_child(z)
	z.global_transform = onde
	rider.visible = false
	return z


## Quem fala: o modelo novo (depois da queda) ou o Tropeiro por código.
func _voz():
	return _ze_pe if _ze_pe != null else rider
