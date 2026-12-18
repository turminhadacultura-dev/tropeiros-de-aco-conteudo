class_name ChefeGuardiao
extends Chefe
## O Guardião de Pedra do Peabiru (Etapa 18): um golem das ruínas, chefão da
## Fase 3, na clareira da última toca. Na clareira restam de pé **4 pilares**
## antigos, feitos de tambores de pedra empilhados.
##
## Três ataques, cada um com aviso:
## - **tremor**: ergue os dois punhos e soca o chão; uma onda de choque corre em
##   anel pela clareira (é preciso **pular** quando ela passa);
## - **raízes**: marcas vermelhas correm do golem até o jogador; as raízes
##   brotam do chão nessa linha, uma atrás da outra (é preciso sair da linha;
##   quem é pego fica enredado, lento);
## - **pedra**: arranca um bloco do chão e o arremessa; um círculo marca a queda.
##
## Como se vence (decisão do usuário, "pilar que cai nele"): quando o jogador fica
## junto de um pilar, o golem vai até ele e **soca o pilar** para pegá-lo. O
## jogador sai na hora H; o pilar cai em cima do golem, que fica **atordoado**, de
## joelhos, com as **runas das costas** à mostra: um golpe apaga uma. Depois os
## tambores do pilar flutuam de volta para o lugar (a ruína se refaz). Três runas
## apagadas, o golem desmorona.

const PILARES := 4
const PILAR_R := 8.0
const PILAR_ALTURA := 3.6
const TAMBORES := 4
## Jogador "no pilar": perto dele o bastante para o golem querer socá-lo.
const PILAR_PERTO := 2.6
## Quem fica perto da base quando o pilar cai leva a pancada.
const PILAR_QUEDA := 2.0
const SOCO_DIST := 2.2
## Quanto antes de `parar` o andar já conta como chegada (ver `_andar_para`).
const CHEGOU_FOLGA := 0.02
const PASSO_VEL := 1.9
const ATORDOADO := 4.5
const ONDA_VEL := 8.0
const ONDA_MAX := 15.0
const RAIZES := 9
const RAIZ_PASSO := 1.5
const RAIZ_RAIO := 1.0
const PEDRA_RAIO := 1.6
const CORPO_RAIO := 1.0

const PEDRA := Color(0.33, 0.32, 0.28)
const PEDRA_ESCURA := Color(0.21, 0.2, 0.18)
const MUSGO := Color(0.16, 0.26, 0.1)
const RUNA := Color(0.25, 0.95, 0.85)

var pilares: Array[Dictionary] = []
var corpo: Node3D
var cabeca: Node3D
var bracos: Array[Node3D] = []
var pernas: Array[Node3D] = []
var runas: Array[MeshInstance3D] = []
var _mat_runa: StandardMaterial3D
var _mat_runa_apagada: StandardMaterial3D
var _mat_olho: StandardMaterial3D
var _mat_aviso: StandardMaterial3D
var _col: AnimatableBody3D
var _fala: Label3D
var _fala_t := 0.0
var _snd: AudioStreamPlayer3D

## Avisos e efeitos.
var _anel_pilar: MeshInstance3D
var _onda: MeshInstance3D
var _onda_r := 0.0
var _onda_centro := Vector3.ZERO
var _marcas: Array[MeshInstance3D] = []
var _raizes: Array[Node3D] = []
var _raiz_pts: Array[Vector3] = []
var _raiz_k := 0
var _anel_pedra: MeshInstance3D
var _pedra_alvo := Vector3.ZERO
var _bloco: Node3D

var _passo := 0.0
var _pausa := 1.5
var _acertou_nesta := false
var _fala_luta := 6.0
var _alvo_pilar := -1
var _eco := false
var _pilar_caido := -1


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"tremor": 2.0, "raizes": 3.5, "pedra": 4.5, "soco": 0.0}
	_rng.seed = 1500
	_mat_aviso = Chefe.mat_aviso()
	_mat_runa = StandardMaterial3D.new()
	_mat_runa.albedo_color = RUNA
	_mat_runa.emission_enabled = true
	_mat_runa.emission = RUNA
	_mat_runa.emission_energy_multiplier = 1.2
	_mat_runa_apagada = Rig.mat(PEDRA_ESCURA.darkened(0.3), 0.9)
	_mat_olho = StandardMaterial3D.new()
	_mat_olho.albedo_color = RUNA
	_mat_olho.emission_enabled = true
	_mat_olho.emission = RUNA
	_mat_olho.emission_energy_multiplier = 2.0
	_build_pilares()
	_build_pedras_caidas()
	_build_corpo()
	_build_avisos()
	_snd = AudioStreamPlayer3D.new()
	_snd.bus = "Efeitos"
	_snd.unit_size = 12.0
	_snd.max_distance = 200.0
	add_child(_snd)
	recolher()


# ---------------------------------------------------------------- montagem

func _chao(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z) if world else p.y, p.z)


func _pos_pilares() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for k in PILARES:
		var a := TAU * (float(k) + 0.5) / PILARES + 0.3
		out.append(_chao(centro + rumo.rotated(Vector3.UP, a) * PILAR_R))
	return out


func _build_pilares() -> void:
	var mat := Props.vc_mat()
	for p in _pos_pilares():
		var no := Node3D.new()
		no.name = "Pilar%d" % pilares.size()
		no.top_level = true
		add_child(no)
		no.global_position = p
		var eixo := Node3D.new()
		no.add_child(eixo)
		var b := MeshBuf.new()
		var h := PILAR_ALTURA / TAMBORES
		for k in TAMBORES:
			var y := h * (k + 0.5)
			var dx := _rng.randf_range(-0.05, 0.05)
			var dz := _rng.randf_range(-0.05, 0.05)
			Props.tube(b, PackedVector3Array([Vector3(dx, y - h * 0.48, dz), Vector3(dx, y + h * 0.48, dz)]),
				0.5 - k * 0.02, PEDRA if k % 2 == 0 else PEDRA.darkened(0.08), 10)
			# A faixa entalhada (os desenhos dos antigos) em cada tambor.
			Props.tube(b, PackedVector3Array([Vector3(dx, y - 0.05, dz), Vector3(dx, y + 0.05, dz)]),
				0.52 - k * 0.02, PEDRA_ESCURA, 10)
		Props.box(b, Vector3(0, PILAR_ALTURA + 0.1, 0), Vector3(0.6, 0.1, 0.6), PEDRA_ESCURA)
		Props.box(b, Vector3(0.25, 0.4, 0.4), Vector3(0.18, 0.3, 0.06), MUSGO)
		var mi := MeshInstance3D.new()
		mi.mesh = b.to_mesh(mat)
		eixo.add_child(mi)
		var corpo_pilar := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var cs := CylinderShape3D.new()
		cs.radius = 0.5
		cs.height = PILAR_ALTURA
		col.shape = cs
		col.position.y = PILAR_ALTURA * 0.5
		corpo_pilar.add_child(col)
		no.add_child(corpo_pilar)
		pilares.append({"no": no, "eixo": eixo, "col": col, "pos": p, "em_pe": true})


## A clareira tem alguns blocos caídos, restos da ruína (sem colisão: enfeite).
func _build_pedras_caidas() -> void:
	var b := MeshBuf.new()
	for k in 6:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(4.0, raio - 2.0)
		var p := _chao(centro + Vector3(cos(a), 0, sin(a)) * r) - global_position
		var s := Vector3(_rng.randf_range(0.3, 0.6), _rng.randf_range(0.2, 0.35), _rng.randf_range(0.3, 0.5))
		Props.box(b, p + Vector3(0, s.y * 0.7, 0), s, PEDRA.darkened(_rng.randf() * 0.15),
			Basis(Vector3.UP, _rng.randf() * TAU) * Basis(Vector3.RIGHT, _rng.randf_range(-0.2, 0.2)))
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	mi.top_level = true
	add_child(mi)
	mi.global_position = global_position


func _peca(pai: Node3D, b: MeshBuf, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	pai.add_child(n)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	n.add_child(mi)
	return n


## O golem: ~3,3 m, blocos de pedra com musgo; a frente é -Z (como as mulas).
func _build_corpo() -> void:
	corpo = Node3D.new()
	corpo.name = "Corpo"
	add_child(corpo)
	# Tronco e quadril.
	var b := MeshBuf.new()
	Props.box(b, Vector3(0, 1.35, 0), Vector3(0.62, 0.22, 0.42), PEDRA_ESCURA)
	Props.ell(b, Vector3(0, 2.15, 0), Vector3(0.95, 0.75, 0.62), PEDRA)
	Props.box(b, Vector3(0, 2.25, -0.5), Vector3(0.55, 0.4, 0.14), PEDRA.lightened(0.05), Basis(Vector3.RIGHT, 0.1))
	Props.box(b, Vector3(-0.5, 2.7, 0.1), Vector3(0.35, 0.12, 0.3), MUSGO)
	Props.box(b, Vector3(0.3, 1.7, -0.55), Vector3(0.22, 0.12, 0.06), MUSGO)
	var tronco := _peca(corpo, b, Vector3.ZERO)
	tronco.name = "Tronco"
	# As 3 runas nas costas (+Z): o ponto fraco.
	for p in [Vector3(-0.32, 2.35, 0.6), Vector3(0.32, 2.35, 0.6), Vector3(0.0, 1.85, 0.62)]:
		var r := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.26, 0.34, 0.06)
		r.mesh = bm
		r.material_override = _mat_runa
		r.position = p
		tronco.add_child(r)
		runas.append(r)
	# Cabeça, com os olhos acesos.
	var bc := MeshBuf.new()
	Props.box(bc, Vector3(0, 0.25, 0), Vector3(0.36, 0.3, 0.32), PEDRA)
	Props.box(bc, Vector3(0, 0.5, 0.05), Vector3(0.3, 0.06, 0.26), MUSGO)
	cabeca = _peca(corpo, bc, Vector3(0, 2.8, -0.05))
	cabeca.name = "Cabeca"
	for sd in [-1.0, 1.0]:
		var o := MeshInstance3D.new()
		var om := BoxMesh.new()
		om.size = Vector3(0.12, 0.06, 0.04)
		o.mesh = om
		o.material_override = _mat_olho
		o.position = Vector3(0.14 * sd, 0.3, -0.33)
		cabeca.add_child(o)
	# Braços: pivô no ombro, o punho embaixo.
	for sd in [-1.0, 1.0]:
		var ba := MeshBuf.new()
		Props.ell(ba, Vector3(0, -0.1, 0), Vector3(0.38, 0.34, 0.36), PEDRA_ESCURA)
		Props.box(ba, Vector3(0, -0.75, 0), Vector3(0.24, 0.45, 0.24), PEDRA)
		Props.box(ba, Vector3(0, -1.45, -0.05), Vector3(0.36, 0.32, 0.36), PEDRA.darkened(0.05))
		var braco := _peca(corpo, ba, Vector3(1.12 * sd, 2.55, 0))
		bracos.append(braco)
	# Pernas: pivô no quadril.
	for sd in [-1.0, 1.0]:
		var bp := MeshBuf.new()
		Props.box(bp, Vector3(0, -0.55, 0), Vector3(0.28, 0.6, 0.3), PEDRA)
		Props.box(bp, Vector3(0, -1.15, -0.1), Vector3(0.32, 0.12, 0.42), PEDRA_ESCURA)
		var perna := _peca(corpo, bp, Vector3(0.42 * sd, 1.25, 0))
		pernas.append(perna)
	# O modelo do Blender (guardiao_pedra.glb) cobre o golem de código; as runas (o ponto fraco) ficam.
	var modelo := ChefeCorpo.novo("guardiao_pedra", 1.0)
	if modelo != null:
		ChefeCorpo.esconder_codigo(corpo, runas)
		corpo.add_child(modelo)
	# O corpo que o jogador não atravessa.
	_col = AnimatableBody3D.new()
	_col.sync_to_physics = false
	var c := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = CORPO_RAIO
	cap.height = 3.2
	c.shape = cap
	c.position.y = 1.6
	_col.add_child(c)
	add_child(_col)
	# A fala (o golem não tem um Tropeiro: um letreiro sobre a cabeça).
	_fala = Label3D.new()
	_fala.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_fala.font_size = 44
	_fala.outline_size = 10
	_fala.modulate = Color(0.85, 1.0, 0.95)
	_fala.position = Vector3(0, 3.9, 0)
	_fala.no_depth_test = true
	_fala.visible = false
	add_child(_fala)


func _build_avisos() -> void:
	_anel_pilar = _anel(PILAR_QUEDA)
	_onda = _anel(1.0)
	_anel_pedra = _anel(PEDRA_RAIO)
	for k in RAIZES:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(1.4, 1.4)
		qm.orientation = PlaneMesh.FACE_Y
		q.mesh = qm
		q.material_override = _mat_aviso
		q.top_level = true
		q.visible = false
		add_child(q)
		_marcas.append(q)
		var raiz := Node3D.new()
		raiz.top_level = true
		raiz.visible = false
		add_child(raiz)
		var rb := MeshBuf.new()
		for j in 3:
			var a := TAU * j / 3.0 + _rng.randf() * 0.6
			var base := Vector3(cos(a) * 0.3, 0, sin(a) * 0.3)
			var ponta := base * 0.4 + Vector3(0, _rng.randf_range(1.1, 1.6), 0) + Vector3(cos(a), 0, sin(a)) * 0.25
			Props.tube(rb, PackedVector3Array([base, (base + ponta) * 0.5 + Vector3(cos(a), 0, sin(a)) * 0.15, ponta]),
				0.11, Color(0.33, 0.22, 0.12), 6)
		var mi := MeshInstance3D.new()
		mi.mesh = rb.to_mesh(Props.vc_mat())
		raiz.add_child(mi)
		_raizes.append(raiz)


func _anel(r: float) -> MeshInstance3D:
	var a := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = r - 0.18
	tor.outer_radius = r
	tor.rings = 40
	tor.ring_segments = 4
	a.mesh = tor
	a.material_override = _mat_aviso
	a.top_level = true
	a.visible = false
	add_child(a)
	return a


# ---------------------------------------------------------------- consultas

func recolher() -> void:
	_eco = false
	global_position = centro + rumo * 1.5
	rotation.y = atan2(-rumo.x, -rumo.z)
	_assentar()
	_limpar_avisos()
	_pose_normal()
	for k in pilares.size():
		if not bool(pilares[k]["em_pe"]):
			_refazer_pilar(k, 0.01)


func _plano(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)


func alvo_do_golpe(p: Vector3, fwd: Vector3) -> String:
	var to := global_position - p
	to.y = 0.0
	if to.length() > CORPO_RAIO + 1.6:
		return ""
	var f := Vector3(fwd.x, 0.0, fwd.z)
	if to.length() > 0.6 and f.length() > 0.01 and f.normalized().dot(to.normalized()) < 0.3:
		return ""
	return "ponto_fraco" if vulneravel() else "corpo"


func vulneravel() -> bool:
	return estado == "atordoado"


func pontos_restantes() -> int:
	var n := 0
	for r in runas:
		if r.material_override == _mat_runa:
			n += 1
	return n


func acertar_ponto_fraco() -> int:
	for r in runas:
		if r.material_override == _mat_runa:
			r.material_override = _mat_runa_apagada
			break
	var n := pontos_restantes()
	if n > 0:
		_dizer("runa")
		_levantar()
	return n


## O pilar de pé mais perto de `p` (e a distância), ou -1.
func pilar_perto(p: Vector3) -> int:
	var melhor := -1
	var dm := 1e9
	for k in pilares.size():
		if not bool(pilares[k]["em_pe"]):
			continue
		var d := _plano(p).distance_to(_plano(pilares[k]["pos"]))
		if d < dm:
			dm = d
			melhor = k
	return melhor if dm < PILAR_PERTO else -1


# ---------------------------------------------------------------- ações

func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"
		_pausa = 1.6
		_tocar(_som_estrondo(), 0.8)


func forcar(a: String, alvo: Vector3) -> void:
	if a == "soco":
		# O pilar mais perto do alvo; o golem vai para junto dele, do lado do centro.
		var melhor := 0
		for k in pilares.size():
			if _plano(alvo).distance_to(_plano(pilares[k]["pos"])) < _plano(alvo).distance_to(_plano(pilares[melhor]["pos"])):
				melhor = k
		if not bool(pilares[melhor]["em_pe"]):
			_refazer_pilar(melhor, 0.01)
		var pp: Vector3 = pilares[melhor]["pos"]
		var lado := (centro - pp)
		lado.y = 0.0
		global_position = _chao(pp + lado.normalized() * SOCO_DIST)
		_virar_para(pp)
		_alvo_pilar = melhor
		_entrar_aviso("soco", alvo)
		return
	_entrar_aviso(a, alvo)


func derrotar() -> void:
	if estado in ["caindo", "vencido"]:
		return
	_limpar_avisos()
	estado = "caindo"
	_mat_olho.emission_energy_multiplier = 0.0
	_mat_olho.albedo_color = PEDRA_ESCURA
	_dizer("derrota")
	_tocar(_som_estrondo(), 0.6)
	# Desmorona: cada bloco cai para um lado e fica no chão.
	var pecas: Array[Node3D] = [cabeca, bracos[0], bracos[1]]
	var k := 0
	for p in pecas:
		var destino := p.position
		destino.y = 0.35 + k * 0.1
		destino.x += _rng.randf_range(-1.2, 1.2)
		destino.z += _rng.randf_range(-1.2, 1.2)
		var tw := create_tween()
		tw.tween_interval(0.15 * k)
		tw.tween_property(p, "position", destino, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(p, "rotation", Vector3(_rng.randf_range(-1.4, 1.4), _rng.randf() * 3.0, _rng.randf_range(-1.4, 1.4)), 0.55)
		k += 1
	var tc := create_tween()
	tc.tween_interval(0.35)
	tc.tween_property(corpo.get_node("Tronco"), "position", Vector3(0, -1.2, 0.3), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tc.parallel().tween_property(corpo.get_node("Tronco"), "rotation:x", 0.5, 0.7)
	for p in pernas:
		tc.parallel().tween_property(p, "rotation:x", 1.3, 0.7)
	tc.tween_callback(func() -> void:
		estado = "vencido"
		_col.process_mode = Node.PROCESS_MODE_DISABLED
		(_col.get_child(0) as CollisionShape3D).disabled = true)


func _entrar_aviso(a: String, alvo: Vector3) -> void:
	_limpar_avisos()
	estado = "aviso"
	ataque = a
	_t = _ataque(a, "aviso", 1.4 if a == "soco" else 1.2)
	_acertou_nesta = false
	match a:
		"soco":
			_anel_pilar.visible = true
			_anel_pilar.global_position = (pilares[_alvo_pilar]["pos"] as Vector3) + Vector3(0, 0.1, 0)
			_dizer("soco")
		"tremor":
			_onda_centro = _chao(global_position)
			_onda.visible = true
			_onda.scale = Vector3(2.2, 1.0, 2.2)
			_onda.global_position = _onda_centro + Vector3(0, 0.1, 0)
		"raizes":
			_mirar_raizes(alvo if alvo != Vector3.ZERO else (player.global_position if player else centro))
		"pedra":
			_pedra_alvo = _chao(alvo if alvo != Vector3.ZERO else (player.global_position if player else centro))
			_anel_pedra.visible = true
			_anel_pedra.global_position = _pedra_alvo + Vector3(0, 0.1, 0)
			_arrancar_bloco()


func _mirar_raizes(alvo: Vector3) -> void:
	_raiz_pts.clear()
	var de := _chao(global_position)
	var dir := alvo - de
	dir.y = 0.0
	if dir.length() < 0.5:
		dir = -global_basis.z
	dir = dir.normalized()
	for k in RAIZES:
		var p := _chao(de + dir * (1.6 + k * RAIZ_PASSO))
		_raiz_pts.append(p)
		_marcas[k].visible = true
		_marcas[k].global_position = p + Vector3(0, 0.12, 0)
		_marcas[k].global_rotation = Vector3(0, atan2(dir.x, dir.z), 0)


func _arrancar_bloco() -> void:
	if _bloco and is_instance_valid(_bloco):
		_bloco.queue_free()
	_bloco = Node3D.new()
	_bloco.top_level = true
	add_child(_bloco)
	var b := MeshBuf.new()
	Props.box(b, Vector3.ZERO, Vector3(0.55, 0.45, 0.5), PEDRA)
	Props.box(b, Vector3(0.1, 0.46, 0.0), Vector3(0.3, 0.05, 0.3), MUSGO)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	_bloco.add_child(mi)
	_bloco.global_position = global_position + Vector3(0, 3.7, 0)


func _limpar_avisos() -> void:
	if _anel_pilar == null:
		return
	_anel_pilar.visible = false
	_onda.visible = false
	_anel_pedra.visible = false
	for m in _marcas:
		m.visible = false


func _tocar(s: AudioStream, pitch: float = 1.0) -> void:
	_snd.stream = s
	_snd.pitch_scale = pitch
	_snd.global_position = global_position + Vector3(0, 2, 0)
	_snd.play()


func _falar(t: String) -> void:
	_fala.text = t
	_fala.visible = true
	_fala_t = 2.8


## Um estrondo grave de pedra (o tremor, o desmoronar).
static func _som_estrondo() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var n := int(1.1 * Ambience.RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	for k in n:
		var u := float(k) / n
		var t := float(k) / Ambience.RATE
		lp += ((rng.randf() * 2.0 - 1.0) - lp) * 0.03
		lp2 += (lp - lp2) * 0.1
		s[k] = (lp2 * 3.2 + sin(TAU * lerpf(70.0, 38.0, u) * t) * 0.6) * pow(1.0 - u, 1.6) * 0.9
	return Ambience._wav(s, false)


# ---------------------------------------------------------------- pose

func _pose_normal() -> void:
	if corpo == null:
		return
	corpo.position = Vector3.ZERO
	corpo.rotation = Vector3.ZERO
	for b in bracos:
		b.rotation = Vector3.ZERO
	for p in pernas:
		p.rotation = Vector3.ZERO


func _virar_para(p: Vector3) -> void:
	var d := p - global_position
	d.y = 0.0
	if d.length() > 0.05:
		rotation.y = atan2(-d.x, -d.z)


func _andar_para(alvo: Vector3, delta: float, parar: float) -> bool:
	var d := alvo - global_position
	d.y = 0.0
	# A folga de 2 cm: o último passo cai em cima de `parar`, e o arredondamento do
	# float (as coordenadas do mundo passam de mil metros) pode deixá-lo um fio
	# acima — sem ela o golem nunca "chegava" ao pilar e a luta travava.
	if d.length() <= parar + CHEGOU_FOLGA:
		return true
	var passo := minf(PASSO_VEL * delta, d.length() - parar)
	var novo := global_position + d.normalized() * passo
	# Fica dentro da clareira.
	var off := novo - centro
	off.y = 0.0
	if off.length() > raio - 1.5:
		novo = centro + off.normalized() * (raio - 1.5)
	global_position = _chao(novo)
	_virar_para(alvo)
	_passo += passo
	var s := sin(_passo * 2.4)
	pernas[0].rotation.x = s * 0.45
	pernas[1].rotation.x = -s * 0.45
	bracos[0].rotation.x = -s * 0.3
	bracos[1].rotation.x = s * 0.3
	corpo.position.y = absf(s) * 0.06
	return false


# ---------------------------------------------------------------- quadro a quadro

func _process(delta: float) -> void:
	if corpo == null:
		return
	if _fala_t > 0.0:
		_fala_t -= delta
		if _fala_t <= 0.0:
			_fala.visible = false
	if pausado:
		return
	_descontar_recargas(delta)
	match estado:
		"rondando":
			_rondar(delta)
		"indo_pilar":
			_ir_ao_pilar(delta)
		"aviso":
			_avisar(delta)
		"tremor":
			_correr_onda(delta)
		"raizes":
			_brotar_raizes(delta)
		"pedra":
			_t -= delta
			if _t <= 0.0:
				_pedra_cai()
		"soco":
			_t -= delta
			if _t <= 0.0:
				_pilar_cai()
		"atordoado":
			_t -= delta
			for r in runas:
				if r.material_override == _mat_runa:
					_mat_runa.emission_energy_multiplier = 2.2 + sin(_t * 8.0) * 1.0
			if _t <= 0.0:
				_levantar()
		"levantando":
			_t -= delta
			corpo.position.y = lerpf(corpo.position.y, 0.0, clampf(delta * 4.0, 0.0, 1.0))
			corpo.rotation.x = lerpf(corpo.rotation.x, 0.0, clampf(delta * 4.0, 0.0, 1.0))
			for pe in pernas:
				pe.rotation.x = lerpf(pe.rotation.x, 0.0, clampf(delta * 4.0, 0.0, 1.0))
			if _t <= 0.0:
				_pose_normal()
				_voltar_ronda()
	if estado == "rondando" and _fala_luta > 0.0:
		_fala_luta -= delta
		if _fala_luta <= 0.0:
			_fala_luta = _rng.randf_range(8.0, 13.0)
			_dizer("luta")


func _rondar(delta: float) -> void:
	if not ia or player == null:
		return
	var pp := player.global_position
	var d := _plano(pp).distance_to(_plano(global_position))
	_pausa -= delta
	if _pausa <= 0.0:
		# O jogador junto de um pilar: o golem vai socá-lo (o ponto fraco do golem).
		var k := pilar_perto(pp)
		if k >= 0 and float(recarga["soco"]) <= 0.0:
			_alvo_pilar = k
			estado = "indo_pilar"
			return
		if d < 6.5 and float(recarga["tremor"]) <= 0.0:
			_entrar_aviso("tremor", Vector3.ZERO)
			return
		if float(recarga["raizes"]) <= 0.0:
			_entrar_aviso("raizes", pp)
			return
		if d > 5.0 and float(recarga["pedra"]) <= 0.0:
			_entrar_aviso("pedra", pp)
			return
	if not _andar_para(pp, delta, 3.4):
		return
	_virar_para(pp)


func dica_arena() -> String:
	if ato >= 2 and ataque == "tremor":
		return "Os pilares firmes protegem do tremor."
	return "O som chamou o Guardião. Afaste-se!" if _eco else "Estale o rebenque [Q] perto de um pilar para atraí-lo."


func golpe_cenario(pos: Vector3, frente: Vector3) -> bool:
	if estado != "rondando" or recarga.soco > 0:
		return false
	var k := pilar_perto(pos)
	if k < 0:
		return false
	var d: Vector3 = pilares[k].pos - pos
	if d.length() > 3.6 or d.normalized().dot(frente) < 0.35:
		return false
	_tocar(_som_estrondo(), 0.78 + 0.16 * k)
	_alvo_pilar = k
	_eco = true
	estado = "indo_pilar"
	return true


func _ir_ao_pilar(delta: float) -> void:
	var pp: Vector3 = pilares[_alvo_pilar]["pos"]
	# O jogador saiu de perto do pilar: o golem desiste.
	if not _eco and player and _plano(player.global_position).distance_to(_plano(pp)) > PILAR_PERTO + 2.5:
		_voltar_ronda()
		return
	if _andar_para(pp, delta, SOCO_DIST):
		_virar_para(pp)
		_entrar_aviso("soco", Vector3.ZERO)


func _avisar(delta: float) -> void:
	_t -= delta
	var total := _ataque(ataque, "aviso", 1.4 if ataque == "soco" else 1.2)
	var u := clampf(1.0 - _t / maxf(total, 0.01), 0.0, 1.0)
	match ataque:
		"soco":
			# Os dois punhos para trás; o pilar treme.
			bracos[0].rotation.x = lerpf(0.0, 2.4, u)
			bracos[1].rotation.x = lerpf(0.0, 2.4, u)
			var eixo: Node3D = pilares[_alvo_pilar]["eixo"]
			eixo.rotation.z = sin(_t * 50.0) * 0.012 * u
		"tremor":
			bracos[0].rotation.x = lerpf(0.0, 3.0, u)
			bracos[1].rotation.x = lerpf(0.0, 3.0, u)
			_onda.scale = Vector3.ONE * (2.2 + sin(_t * 18.0) * 0.15)
			_onda.scale.y = 1.0
		"raizes":
			# Os braços enterrados no chão; até 60% do aviso as marcas seguem o jogador.
			bracos[0].rotation.x = lerpf(0.0, -0.9, u)
			bracos[1].rotation.x = lerpf(0.0, -0.9, u)
			corpo.position.y = -0.25 * u
			if u < 0.6 and player:
				_mirar_raizes(player.global_position)
		"pedra":
			bracos[0].rotation.x = lerpf(0.0, 2.9, u)
			bracos[1].rotation.x = lerpf(0.0, 2.9, u)
			if u < 0.7 and player:
				_pedra_alvo = _chao(player.global_position)
				_anel_pedra.global_position = _pedra_alvo + Vector3(0, 0.1, 0)
	if _t > 0.0:
		return
	match ataque:
		"soco":
			estado = "soco"
			_t = 0.25
			bracos[0].rotation.x = -0.5
			bracos[1].rotation.x = -0.5
			_tocar(Combate._som_tronco(), 0.8)
		"tremor":
			estado = "tremor"
			bracos[0].rotation.x = -0.3
			bracos[1].rotation.x = -0.3
			_onda_r = 1.0
			_tocar(_som_estrondo(), 1.0)
			if player:
				player.tremor(0.8, 0.5)
		"raizes":
			estado = "raizes"
			_raiz_k = 0
			_t = 0.0
		"pedra":
			estado = "pedra"
			_t = 0.7
			bracos[0].rotation.x = 0.2
			bracos[1].rotation.x = 0.2
			_anel_pedra.visible = true
			var tw := create_tween()
			var meio := (_bloco.global_position + _pedra_alvo) * 0.5 + Vector3(0, 3.0, 0)
			tw.tween_property(_bloco, "global_position", meio, 0.35).set_ease(Tween.EASE_OUT)
			tw.tween_property(_bloco, "global_position", _pedra_alvo + Vector3(0, 0.45, 0), 0.35).set_ease(Tween.EASE_IN)
			tw.parallel().tween_property(_bloco, "rotation", Vector3(2.0, 1.0, 0.5), 0.7)


func _correr_onda(delta: float) -> void:
	var antes := _onda_r
	_onda_r += ONDA_VEL * delta
	_onda.scale = Vector3(_onda_r, 1.0, _onda_r)
	if player and not _acertou_nesta:
		var d := _plano(player.global_position).distance_to(_plano(_onda_centro))
		# A onda passou pelo jogador neste quadro, e ele estava no chão.
		if d > antes - 0.4 and d <= _onda_r + 0.2 and player.is_on_floor() and (ato == 1 or pilar_perto(player.global_position) < 0):
			_acertou_nesta = true
			var fora := player.global_position - _onda_centro
			fora.y = 0.0
			acertou.emit("tremor", fora.normalized() * 5.0 + Vector3.UP * 4.5)
	if _onda_r >= ONDA_MAX:
		_onda.visible = false
		recarga["tremor"] = _ataque("tremor", "recarga", 5.0)
		_voltar_ronda()


func _brotar_raizes(delta: float) -> void:
	_t -= delta
	while _t <= 0.0 and _raiz_k < _raiz_pts.size():
		var k := _raiz_k
		var p := _raiz_pts[k]
		_marcas[k].visible = false
		var raiz := _raizes[k]
		raiz.visible = true
		raiz.global_position = p + Vector3(0, -1.6, 0)
		var tw := create_tween()
		tw.tween_property(raiz, "global_position", p, 0.12).set_ease(Tween.EASE_OUT)
		tw.tween_interval(0.6)
		tw.tween_property(raiz, "global_position", p + Vector3(0, -1.6, 0), 0.4)
		tw.tween_callback(func() -> void: raiz.visible = false)
		if player and not _acertou_nesta and _plano(player.global_position).distance_to(_plano(p)) < RAIZ_RAIO:
			_acertou_nesta = true
			var dir := p - _chao(global_position)
			dir.y = 0.0
			acertou.emit("raizes", dir.normalized() * 2.0 + Vector3.UP * 3.0)
		_raiz_k += 1
		_t += 0.09
	if _raiz_k >= _raiz_pts.size() and _t <= -0.4:
		corpo.position.y = 0.0
		bracos[0].rotation.x = 0.0
		bracos[1].rotation.x = 0.0
		recarga["raizes"] = _ataque("raizes", "recarga", 6.0)
		_voltar_ronda()


func _pedra_cai() -> void:
	_anel_pedra.visible = false
	_tocar(Combate._som_tronco(), 1.2)
	if player and _plano(player.global_position).distance_to(_plano(_pedra_alvo)) < PEDRA_RAIO:
		var fora := player.global_position - _pedra_alvo
		fora.y = 0.0
		acertou.emit("pedra", fora.normalized() * 4.0 + Vector3.UP * 3.0)
	var bloco := _bloco
	_bloco = null
	get_tree().create_timer(5.0).timeout.connect(func() -> void:
		if is_instance_valid(bloco):
			bloco.queue_free())
	recarga["pedra"] = _ataque("pedra", "recarga", 5.0)
	bracos[0].rotation.x = 0.0
	bracos[1].rotation.x = 0.0
	_voltar_ronda()


## O soco acertou o pilar: ele tomba para cima do golem.
func _pilar_cai() -> void:
	_eco = false
	_anel_pilar.visible = false
	var k := _alvo_pilar
	var pil := pilares[k]
	var pp: Vector3 = pil["pos"]
	var eixo: Node3D = pil["eixo"]
	eixo.rotation = Vector3.ZERO
	var d := global_position - pp
	d.y = 0.0
	d = d.normalized() if d.length() > 0.05 else Vector3.FORWARD
	var axis := Vector3.UP.cross(d).normalized()
	pil["em_pe"] = false
	(pil["col"] as CollisionShape3D).disabled = true
	var tw := create_tween()
	tw.tween_method(func(a: float) -> void: eixo.basis = Basis(axis, a), 0.0, 1.42, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_pilar_caido = k
	recarga["soco"] = _ataque("soco", "recarga", 3.0)
	# Quem ficou junto do pilar leva a pancada.
	if player and _plano(player.global_position).distance_to(_plano(pp)) < PILAR_QUEDA:
		var fora := player.global_position - pp
		fora.y = 0.0
		acertou.emit("soco", (fora.normalized() if fora.length() > 0.05 else -d) * 6.0 + Vector3.UP * 3.5)
	# O golem, atingido: de joelhos, as runas das costas à mostra.
	estado = "atordoado"
	ataque = ""
	_t = ATORDOADO
	bracos[0].rotation.x = 0.9
	bracos[1].rotation.x = 0.9
	var tc := create_tween()
	tc.tween_interval(0.45)
	tc.tween_property(corpo, "position:y", -0.45, 0.2)
	tc.parallel().tween_property(corpo, "rotation:x", -0.35, 0.2)
	tc.parallel().tween_property(pernas[0], "rotation:x", 1.1, 0.2)
	tc.parallel().tween_property(pernas[1], "rotation:x", 1.1, 0.2)
	tc.tween_callback(func() -> void:
		_tocar(_som_estrondo(), 1.3)
		if player:
			player.tremor(0.5, 0.3))
	travou.emit(-1)
	_dizer("atordoado")


func _refazer_pilar(k: int, dur: float) -> void:
	var pil := pilares[k]
	var eixo: Node3D = pil["eixo"]
	var b0 := eixo.basis
	var tw := create_tween()
	tw.tween_method(func(u: float) -> void: eixo.basis = b0.slerp(Basis(), u), 0.0, 1.0, dur)
	tw.tween_callback(func() -> void:
		eixo.basis = Basis()
		pil["em_pe"] = true
		(pil["col"] as CollisionShape3D).disabled = false)


## Acaba o atordoamento: o golem se levanta e a ruína se refaz.
func _levantar() -> void:
	if estado in ["caindo", "vencido"]:
		return
	estado = "levantando"
	_t = 1.0
	_mat_runa.emission_energy_multiplier = 1.2
	if _pilar_caido >= 0:
		_refazer_pilar(_pilar_caido, 1.6)
		_pilar_caido = -1


func _voltar_ronda() -> void:
	_limpar_avisos()
	estado = "rondando"
	ataque = ""
	_pausa = _rng.randf_range(1.0, 1.8)
