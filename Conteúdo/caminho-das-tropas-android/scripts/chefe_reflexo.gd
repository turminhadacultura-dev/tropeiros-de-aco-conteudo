class_name ChefeReflexo
extends Chefe
## O Reflexo de Aço (Etapa 19b): a cópia sombria do Chico, chefão da Fase 4
## (Furnas do Espelho). É uma figura de aço polido com a silhueta do tropeiro:
## chapéu de aba larga, poncho, botas. No peito, uma chapa de espelho com
## **3 rachaduras** — o ponto fraco.
##
## Como se vence (decisão do usuário, "O Espelho do Ar"): o Reflexo **copia os
## movimentos do jogador**. Quando o jogador pula, o Reflexo pula (0,18 s
## depois). As rachaduras do peito **só abrem enquanto ele está no alto** — e o
## rebenque só alcança o peito se o **jogador também estiver no alto**, o que
## só acontece quando o ar está leve (a gravidade que oscila na era). Pula na
## hora certa e acerte o peito dele no ar, três vezes.
##
## Três ataques, cada um com aviso visível:
## - **cópia**: ele corre em linha reta atrás de você (faixa vermelha no chão);
## - **estilhaço**: 3 cacos de cristal caem do céu (círculos no chão);
## - **flutuação**: a gravidade invertida o faz levitar e descer em cima de você.

const RONDA_DIST := 6.5
const RONDA_VEL := 2.8
const COPIA_VEL := 12.0
const COPIA_MAX := 22.0
const COPIA_RAIO := 1.05
const ESTILHACO := 3
const ESTILHACO_RAIO := 1.55
const FLUTU_ALTURA := 2.1
const FLUTU_VEL := 4.4
const FLUTU_RAIO := 1.7
## O peito (o espelho) fica a esta altura acima dos pés do Reflexo.
const PEITO_ALTURA := 1.32
## O rebenque não alcança o peito de longe.
const ALCANCE := 2.7
## Para acertar o peito, o jogador precisa estar no alto: os pés deste tanto
## acima do chão. Só dá quando o ar está leve (o pulo vai 2 m).
const PESO_ALTO := 1.15
## O Reflexo demora este tanto a pular depois que o jogador pula.
const ESPELHO_DELAY := 0.18
const CORPO_RAIO := 0.45
## O chest (o espelho) só conta como aberto acima desta altura.
const VOO_MIN := 0.7

const ACO := Color(0.22, 0.21, 0.28)
const ACO_CLARO := Color(0.44, 0.43, 0.5)
const PRATEADO := Color(0.78, 0.8, 0.86)
const RAQUADURA := Color(0.52, 0.44, 1.0)

var corpo: Node3D
var peito: Node3D
var cabeca: Node3D
var bracos: Array[Node3D] = []
var pernas: Array[Node3D] = []
var rachaduras: Array[MeshInstance3D] = []

var _mat_aco: StandardMaterial3D
var _mat_espelho: StandardMaterial3D
var _mat_rachadura: StandardMaterial3D
var _mat_rachadura_apagada: StandardMaterial3D
var _mat_olho: StandardMaterial3D
var _mat_aviso: StandardMaterial3D
var _mat_caco: StandardMaterial3D
var _col: AnimatableBody3D
var _fala: Label3D
var _fala_t := 0.0
var _snd: AudioStreamPlayer3D

# Os avisos (no chão e no ar): top-level, não giram com o chefe.
var _faixa: Node3D
var _circulos: Array[MeshInstance3D] = []
var _cacos: Array[Node3D] = []
var _anel_flutua: MeshInstance3D

# O movimento.
var _alt := 0.0      # a altura acima do chão
var _vy := 0.0       # a velocidade vertical
var _pausa := 1.5
var _andou := 0.0
var _acertou_nesta := false
var _fala_luta := 6.0
var _alvo := Vector3.ZERO
var _rumo := Vector3.FORWARD
var _espelho_pendente := false
var _chamada_salto := 4.0
var _imitar := 0.0


func dica_arena() -> String:
	if _imitar > 0:
		return "Agora é você! Pule e golpeie o peito [Q]."
	if ato == 3:
		return "Ele salta primeiro. Imite o salto no ar leve."
	return "Ar leve · pule perto dele." if _grav() < 1 else "Espere o ar ficar leve."
var _espelho_aguardando := false
var _espelho_t := 0.0
## A tampa do peito fica fechada logo depois de uma rachadura (uma por pulo).
var _coberto := false
var _caco_k := 0
var _caco_t := 0.0


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"copia": 2.0, "estilhaco": 3.5, "flutuacao": 5.0}
	_rng.seed = 1884
	_mat_aviso = Chefe.mat_aviso()
	_mat_aco = StandardMaterial3D.new()
	_mat_aco.albedo_color = ACO
	_mat_aco.metallic = 0.8
	_mat_aco.roughness = 0.22
	_mat_espelho = StandardMaterial3D.new()
	_mat_espelho.albedo_color = PRATEADO
	_mat_espelho.metallic = 0.95
	_mat_espelho.roughness = 0.12
	_mat_rachadura = StandardMaterial3D.new()
	_mat_rachadura.albedo_color = RAQUADURA
	_mat_rachadura.emission_enabled = true
	_mat_rachadura.emission = RAQUADURA
	_mat_rachadura.emission_energy_multiplier = 0.0
	_mat_rachadura_apagada = Rig.mat(Color(0.07, 0.06, 0.09), 0.6)
	_mat_olho = StandardMaterial3D.new()
	_mat_olho.albedo_color = Color(0.78, 0.74, 1.0)
	_mat_olho.emission_enabled = true
	_mat_olho.emission = Color(0.6, 0.5, 1.0)
	_mat_olho.emission_energy_multiplier = 2.2
	_mat_caco = StandardMaterial3D.new()
	_mat_caco.albedo_color = Color(0.62, 0.52, 0.95)
	_mat_caco.emission_enabled = true
	_mat_caco.emission = Color(0.45, 0.35, 0.9)
	_mat_caco.emission_energy_multiplier = 1.6
	_build_corpo()
	_build_avisos()
	_snd = AudioStreamPlayer3D.new()
	_snd.bus = "Efeitos"
	_snd.unit_size = 12.0
	_snd.max_distance = 220.0
	add_child(_snd)
	recolher()


# ---------------------------------------------------------------- montagem

## A figura de aço: a silhueta do Chico (chapéu de aba larga, poncho, botas),
## com a chapa de espelho no peito.
func _build_corpo() -> void:
	corpo = Node3D.new()
	corpo.name = "Corpo"
	add_child(corpo)
	# Pernas e botas.
	for sd in [-1.0, 1.0]:
		var bp := MeshBuf.new()
		Props.box(bp, Vector3(0, -0.26, 0), Vector3(0.085, 0.26, 0.1), ACO)
		Props.box(bp, Vector3(0, -0.54, -0.04), Vector3(0.11, 0.08, 0.16), ACO_CLARO)
		var perna := _peca(corpo, bp, Vector3(0.13 * sd, 0.86, 0))
		pernas.append(perna)
	# O poncho: um cone de seis lados, como o do tropeiro.
	var poncho := MeshInstance3D.new()
	poncho.mesh = Rig.cyl(0.19, 0.4, 0.62, ACO, 6)
	poncho.material_override = _mat_aco
	poncho.position = Vector3(0, 1.16, 0)
	corpo.add_child(poncho)
	# A cintura e o lenço de aço.
	var cint := MeshInstance3D.new()
	cint.mesh = Rig.cyl(0.21, 0.21, 0.05, ACO_CLARO, 8)
	cint.material_override = _mat_aco
	cint.position = Vector3(0, 0.88, 0)
	corpo.add_child(cint)
	# Os braços: só as mãos de aço saem do poncho.
	for sd in [-1.0, 1.0]:
		var ba := MeshBuf.new()
		Props.box(ba, Vector3(0, -0.34, -0.02), Vector3(0.055, 0.2, 0.055), ACO_CLARO)
		Props.ell(ba, Vector3(0, -0.52, -0.02), Vector3(0.07, 0.08, 0.07), ACO)
		var braco := _peca(corpo, ba, Vector3(0.24 * sd, 1.34, 0))
		bracos.append(braco)
	# A cabeça e o chapéu de aba larga.
	cabeca = Node3D.new()
	cabeca.position = Vector3(0, 1.44, 0)
	corpo.add_child(cabeca)
	var cab := MeshInstance3D.new()
	cab.mesh = Rig.sphere(0.22, 0.4, ACO, 14)
	cab.material_override = _mat_aco
	cab.position = Vector3(0, 0.16, -0.02)
	cabeca.add_child(cab)
	var aba := MeshInstance3D.new()
	aba.mesh = Rig.cyl(0.36, 0.36, 0.03, ACO, 16)
	aba.material_override = _mat_aco
	aba.position = Vector3(0, 0.37, 0)
	cabeca.add_child(aba)
	var copa := MeshInstance3D.new()
	copa.mesh = Rig.cyl(0.13, 0.16, 0.18, ACO, 12)
	copa.material_override = _mat_aco
	copa.position = Vector3(0, 0.46, 0.01)
	cabeca.add_child(copa)
	# Os olhos: duas fendas de luz violeta.
	for sd in [-1.0, 1.0]:
		var o := MeshInstance3D.new()
		var om := BoxMesh.new()
		om.size = Vector3(0.1, 0.05, 0.03)
		o.mesh = om
		o.material_override = _mat_olho
		o.position = Vector3(0.09 * sd, 0.18, -0.2)
		cabeca.add_child(o)
	# O peito: a chapa de espelho (com a tampa que abre) e as 3 rachaduras.
	peito = Node3D.new()
	peito.position = Vector3(0, PEITO_ALTURA, -0.14)
	corpo.add_child(peito)
	var chapa := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.46, 0.56, 0.05)
	chapa.mesh = bm
	chapa.material_override = _mat_espelho
	peito.add_child(chapa)
	for k in 3:
		var r := MeshInstance3D.new()
		var rm := BoxMesh.new()
		rm.size = Vector3(0.04, 0.5, 0.03)
		r.mesh = rm
		r.material_override = _mat_rachadura
		r.position = Vector3(-0.14 + k * 0.14, 0.0, -0.04)
		peito.add_child(r)
		rachaduras.append(r)
	# O modelo do Blender (reflexo_aco.glb) cobre a figura de código; o peito de espelho (o ponto fraco) fica.
	var modelo := ChefeCorpo.novo("reflexo_aco", 1.8)
	if modelo != null:
		ChefeCorpo.esconder_codigo(corpo, [peito])
		corpo.add_child(modelo)
	# O corpo que o jogador não atravessa.
	_col = AnimatableBody3D.new()
	_col.sync_to_physics = false
	var c := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = CORPO_RAIO
	cap.height = 1.75
	c.shape = cap
	c.position.y = 0.88
	_col.add_child(c)
	add_child(_col)
	# A fala (o Reflexo não tem um Tropeiro: um letreiro sobre a cabeça).
	_fala = Label3D.new()
	_fala.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_fala.font_size = 40
	_fala.outline_size = 10
	_fala.modulate = Color(0.85, 0.8, 1.0)
	_fala.position = Vector3(0, 2.45, 0)
	_fala.no_depth_test = true
	_fala.visible = false
	add_child(_fala)


func _build_avisos() -> void:
	# A faixa da Cópia: pedaços que seguem o relevo.
	_faixa = Node3D.new()
	_faixa.top_level = true
	add_child(_faixa)
	for k in 12:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(1.4, 1.6)
		qm.orientation = PlaneMesh.FACE_Y
		q.mesh = qm
		q.material_override = _mat_aviso
		_faixa.add_child(q)
	_faixa.visible = false
	# Os círculos do Estilhaço e o da Flutuação.
	for k in ESTILHACO:
		var c := _anel(ESTILHACO_RAIO)
		_circulos.append(c)
	_anel_flutua = _anel(FLUTU_RAIO)
	# Os cacos de cristal.
	for k in ESTILHACO:
		var caco := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.16
		sm.height = 0.62
		sm.radial_segments = 4
		sm.rings = 2
		caco.mesh = sm
		caco.material_override = _mat_caco
		caco.top_level = true
		caco.visible = false
		add_child(caco)
		_cacos.append(caco)


func _anel(r: float) -> MeshInstance3D:
	var a := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = r - 0.18
	tor.outer_radius = r
	tor.rings = 36
	tor.ring_segments = 4
	a.mesh = tor
	a.material_override = _mat_aviso
	a.top_level = true
	a.visible = false
	add_child(a)
	return a


func _peca(pai: Node3D, b: MeshBuf, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = pos
	pai.add_child(n)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	mi.material_override = _mat_aco
	n.add_child(mi)
	return n


# ---------------------------------------------------------------- consultas

## O chão em `p` (a altura do mundo).
func _chao(p: Vector3) -> float:
	return world.height_at(p.x, p.z) if world else p.y


## O peso do ar agora: o Reflexo obedece à mesma gravidade que o jogador
## (é uma cópia: cai e sobe como tu).
func _grav() -> float:
	return player.gravity_mult if player != null and is_instance_valid(player) else 1.0


## O Reflexo está no alto (e o peito, aberto)?
func no_ar() -> bool:
	return _alt > VOO_MIN and not _coberto


## O jogador está no alto o bastante para o rebenque alcançar o peito?
func _jogador_alto(p: Vector3) -> bool:
	return p.y - _chao(p) >= PESO_ALTO


func vulneravel() -> bool:
	return no_ar()


func pontos_restantes() -> int:
	var n := 0
	for r in rachaduras:
		if r.material_override == _mat_rachadura:
			n += 1
	return n


## O golpe acertou o peito: uma rachadura a menos. Devolve quantas sobram.
func acertar_ponto_fraco() -> int:
	for r in rachaduras:
		if r.material_override == _mat_rachadura:
			r.material_override = _mat_rachadura_apagada
			break
	var n := pontos_restantes()
	if n > 0:
		_dizer("rachadura")
		# O aço range: ele recua e a tampa fecha (uma rachadura por pulo).
		_coberto = true
		estado = "recuo"
		_t = 1.2
		_recuar()
	return n


## O que o golpe do jogador acerta: o peito (ponto fraco), o corpo de aço ou nada.
func alvo_do_golpe(p: Vector3, fwd: Vector3) -> String:
	var to := global_position - p
	to.y = 0.0
	if to.length() > ALCANCE:
		return ""
	if to.length() > 0.6:
		var f := Vector3(fwd.x, 0.0, fwd.z)
		if f.length() > 0.01 and f.normalized().dot(to.normalized()) < 0.3:
			return ""
	if not no_ar():
		return "corpo"
	# O peito só é alcançado de baixo para cima: quem está no chão não alcança.
	if not _jogador_alto(p):
		_dizer("baixo")
		return ""
	return "ponto_fraco"


# ---------------------------------------------------------------- ações

func recolher() -> void:
	_imitar = 0
	_chamada_salto = 4.0
	global_position = centro + rumo * 1.5
	rotation.y = atan2(-rumo.x, -rumo.z)
	_alt = 0.0
	_vy = 0.0
	_assentar()
	_limpar_avisos()
	_fechar_peito()
	_pose_normal()
	_espelho_pendente = false
	_espelho_aguardando = false
	_coberto = false


func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"
		_pausa = 1.6
		_tocar(_som_aco(), 1.0)


## Força um ataque (o autoteste e as capturas). `alvo`: para onde mira.
func forcar(a: String, alvo: Vector3) -> void:
	_entrar_aviso(a, alvo)


func derrotar() -> void:
	if estado in ["caindo", "vencido"]:
		return
	_limpar_avisos()
	estado = "caindo"
	_mat_olho.emission_energy_multiplier = 0.0
	_mat_olho.albedo_color = ACO_CLARO
	_dizer("rachadura")
	_tocar(_som_aco(), 0.6)
	# O aço se abre: a chapa do peito cai e a figura desmorona.
	var chapa := peito.get_child(0) as Node3D
	var g := chapa.global_transform
	chapa.get_parent().remove_child(chapa)
	add_child(chapa)
	chapa.global_transform = g
	var p := chapa.global_position
	var tw := create_tween()
	tw.tween_property(chapa, "global_position", Vector3(p.x + 0.7, _chao(p), p.z + 0.4), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(chapa, "rotation", Vector3(1.4, 0.6, 0.3), 0.8)
	for b in bracos:
		var gb := b.global_transform
		b.get_parent().remove_child(b)
		add_child(b)
		b.global_transform = gb
		var tw2 := create_tween()
		tw2.tween_property(b, "global_position:y", _chao(b.global_position) + 0.15, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw2.parallel().tween_property(b, "rotation:x", 1.5, 0.6)
	var tc := create_tween()
	tc.tween_interval(0.2)
	tc.tween_property(corpo, "position:y", -0.5, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tc.parallel().tween_property(corpo, "rotation:x", 0.4, 0.7)
	tc.tween_callback(func() -> void:
		estado = "vencido"
		_col.process_mode = Node.PROCESS_MODE_DISABLED
		(_col.get_child(0) as CollisionShape3D).disabled = true)


func _entrar_aviso(a: String, alvo: Vector3) -> void:
	_limpar_avisos()
	estado = "aviso"
	ataque = a
	_t = _ataque(a, "aviso", 1.3)
	_acertou_nesta = false
	match a:
		"copia":
			_alvo = alvo if alvo != Vector3.ZERO else (player.global_position if player else global_position)
			_mirar(_alvo)
			_faixa.visible = true
		"estilhaco":
			_alvo = alvo if alvo != Vector3.ZERO else (player.global_position if player else global_position)
			_marcar_esticacos(_alvo)
		"flutuacao":
			_alvo = alvo if alvo != Vector3.ZERO else (player.global_position if player else global_position)
			_anel_flutua.visible = true
			_anel_flutua.global_position = Vector3(_alvo.x, _chao(_alvo) + 0.1, _alvo.z)
			_dizer("flutua")


## Os 3 círculos do Estilhaço: o primeiro em cima do jogador, os outros ao redor.
func _marcar_esticacos(alvo: Vector3) -> void:
	for k in ESTILHACO:
		var p := Vector3(alvo.x, 0.0, alvo.z)
		if k > 0:
			var a := TAU * float(k) / ESTILHACO + _rng.randf() * 0.6
			var r := ESTILHACO_RAIO * 2.2
			p = Vector3(alvo.x + cos(a) * r, 0.0, alvo.z + sin(a) * r)
		p.y = _chao(p) + 0.08
		_circulos[k].visible = true
		_circulos[k].global_position = p
		_cacos[k].global_position = p + Vector3(0, 9.0, 0)
		_cacos[k].visible = true


func _limpar_avisos() -> void:
	if _faixa == null:
		return
	_faixa.visible = false
	for c in _circulos:
		c.visible = false
	for c in _cacos:
		c.visible = false
	_anel_flutua.visible = false


func _falar(t: String) -> void:
	_fala.text = t
	_fala.visible = true
	_fala_t = 3.0


func _tocar(s: AudioStream, pitch: float = 1.0) -> void:
	_snd.stream = s
	_snd.pitch_scale = pitch
	_snd.global_position = global_position + Vector3(0, 2, 0)
	_snd.play()


## O rangido do aço (o corpo, o peito aberto).
static func _som_aco() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var n := int(0.8 * Ambience.RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for k in n:
		var t := float(k) / Ambience.RATE
		var u := float(k) / n
		lp += ((rng.randf() * 2.0 - 1.0) - lp) * 0.12
		s[k] = (sin(TAU * lerpf(520.0, 240.0, u) * t) * 0.5 + lp * 0.9) * exp(-t * 2.4) * 0.8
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


## Abre (ou fecha) a tampa do espelho do peito.
func _abrir_peito(aberto: bool, delta: float) -> void:
	if peito == null:
		return
	var alvo := -1.15 if aberto else 0.0
	peito.rotation.x = lerpf(peito.rotation.x, alvo, clampf(delta * 9.0, 0.0, 1.0))
	_mat_rachadura.emission_energy_multiplier = 2.4 if aberto else 0.0


func _fechar_peito() -> void:
	if peito == null:
		return
	peito.rotation.x = 0.0
	_mat_rachadura.emission_energy_multiplier = 0.0


func _virar_para(p: Vector3) -> void:
	var d := p - global_position
	d.y = 0.0
	if d.length() > 0.05:
		rotation.y = atan2(-d.x, -d.z)


func _andar_para(alvo: Vector3, delta: float, parar: float) -> bool:
	var d := alvo - global_position
	d.y = 0.0
	# A folga de 2 cm: o último passo cai em cima de `parar`, e o arredondamento
	# do float (coordenadas de mais de mil metros) pode deixá-lo um fio acima.
	if d.length() <= parar + 0.02:
		return true
	var passo := minf(RONDA_VEL * delta, d.length() - parar)
	var novo := global_position + d.normalized() * passo
	# Fica dentro da clareira.
	var off := novo - centro
	off.y = 0.0
	if off.length() > raio - 1.5:
		novo = centro + off.normalized() * (raio - 1.5)
	global_position = Vector3(novo.x, global_position.y, novo.z)
	_assentar()
	_virar_para(alvo)
	_andou += passo
	var s := sin(_andou * 3.0)
	pernas[0].rotation.x = s * 0.5
	pernas[1].rotation.x = -s * 0.5
	bracos[0].rotation.x = -s * 0.35
	bracos[1].rotation.x = s * 0.35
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
	_andou = 0.0
	_imitar = maxf(0, _imitar - delta)
	if ia and ato >= 2 and estado == "rondando" and _grav() < 1 and not _espelho_pendente:
		_chamada_salto -= delta
		if _chamada_salto <= 0:
			_chamada_salto = 3.0 if ato == 3 else 5.0
			_imitar = 1.65 + aviso_mate
			_pular()
			_falar("Agora copia eu!")
	_gravidade(delta)
	_espelhar_o_jogador(delta)
	match estado:
		"guarda":
			_olhar_jogador(delta, 2.0)
		"rondando":
			_rondar(delta)
		"aviso":
			_avisar(delta)
		"copia":
			_copiar(delta)
		"estilhaco":
			_esticar(delta)
		"flutuacao":
			_flutuar(delta)
		"recuo":
			# O aço range depois de uma rachadura: a tampa fecha e ele se recompõe.
			_t -= delta
			if _t <= 0.0:
				_coberto = false
				estado = "pulando" if _alt > 0.05 else "rondando"
	if estado == "rondando" and _fala_luta > 0.0:
		_fala_luta -= delta
		if _fala_luta <= 0.0:
			_fala_luta = _rng.randf_range(8.0, 13.0)
			_dizer("luta")
	# A tampa do peito: aberta só enquanto ele está no alto.
	_abrir_peito(no_ar() and estado not in ["caindo", "vencido"], delta)


## A gravidade do ar (que oscila na Fase 4) leva o Reflexo para cima e para baixo.
func _gravidade(delta: float) -> void:
	# Na flutuação a gravidade está invertida: ela não puxa o Reflexo.
	if estado == "flutuacao":
		return
	if _alt <= 0.0 and _vy <= 0.0:
		return
	if _imitar > 0 and _vy <= 0 and _alt > VOO_MIN:
		return
	_vy -= Player.GRAVITY * _grav() * delta
	_alt += _vy * delta
	if _alt <= 0.0:
		_alt = 0.0
		_vy = 0.0
		if estado == "pulando":
			estado = "rondando"
			_pausa = _rng.randf_range(0.8, 1.4)
	global_position.y = _chao(global_position) + _alt


## O Reflexo copia o pulo do jogador: quando tu saltas, ele salta.
func _espelhar_o_jogador(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	# O pulo já marcado conta primeiro (o jogador pode já ter aterrissado).
	if _espelho_pendente:
		_espelho_t -= delta
		if _espelho_t <= 0.0:
			_espelho_pendente = false
			_espelho_aguardando = true
			_pular()
		return
	if player.is_on_floor():
		_espelho_aguardando = false
		return
	if estado != "rondando" or _espelho_aguardando:
		return
	if player.velocity.y > 0.6:
		_espelho_pendente = true
		_espelho_t = ESPELHO_DELAY


## O pulo do Reflexo: o mesmo impulso do jogador, na mesma gravidade.
func _pular() -> void:
	if _alt > 0.05:
		return
	_vy = Player.JUMP
	estado = "pulando"
	_tocar(_som_aco(), 1.4)


func _olhar_jogador(delta: float, vel: float) -> void:
	if player == null:
		return
	var to := player.global_position - global_position
	to.y = 0.0
	if to.length() < 0.1:
		return
	var alvo := atan2(-to.x, -to.z)
	rotation.y = lerp_angle(rotation.y, alvo, clampf(delta * vel, 0.0, 1.0))


func _rondar(delta: float) -> void:
	if not ia or player == null:
		_olhar_jogador(delta, 3.0)
		return
	var pp := player.global_position
	var d := Vector2(pp.x - global_position.x, pp.z - global_position.z).length()
	_pausa -= delta
	if _pausa <= 0.0:
		if d > 5.0 and float(recarga["copia"]) <= 0.0:
			_entrar_aviso("copia", pp)
			return
		if float(recarga["estilhaco"]) <= 0.0:
			_entrar_aviso("estilhaco", pp)
			return
		if d < 11.0 and float(recarga["flutuacao"]) <= 0.0:
			_entrar_aviso("flutuacao", pp)
			return
	if not _andar_para(pp, delta, RONDA_DIST):
		return
	_virar_para(pp)


func _avisar(delta: float) -> void:
	_t -= delta
	var total := _ataque(ataque, "aviso", 1.3)
	var u := clampf(1.0 - _t / maxf(total, 0.01), 0.0, 1.0)
	match ataque:
		"copia":
			# Segue o jogador até 70% do aviso; depois trava a mira.
			if ia and player and _t > total * 0.3 + (0.35 if avisado else 0.0):
				_alvo = player.global_position
				_mirar(_alvo)
			corpo.position.y = -0.12 * u
			_desenhar_faixa()
		"estilhaco":
			# Os braços para cima: os cacos vão cair.
			bracos[0].rotation.x = lerpf(0.0, 2.4, u)
			bracos[1].rotation.x = lerpf(0.0, 2.4, u)
		"flutuacao":
			# Ele começa a se soltar do chão.
			corpo.position.y = lerpf(0.0, 0.35, u)
			bracos[0].rotation.x = lerpf(0.0, -1.1, u)
			bracos[1].rotation.x = lerpf(0.0, -1.1, u)
	if _t > 0.0:
		return
	match ataque:
		"copia":
			estado = "copia"
			_t = COPIA_MAX / COPIA_VEL
			_faixa.visible = false
			corpo.position.y = 0.0
			_tocar(_som_aco(), 0.8)
		"estilhaco":
			estado = "estilhaco"
			_caco_k = 0
			_caco_t = 0.0
			recarga["estilhaco"] = _ataque("estilhaco", "recarga", 5.0)
		"flutuacao":
			estado = "flutuacao"
			_t = 2.6
			recarga["flutuacao"] = _ataque("flutuacao", "recarga", 6.0)


func _desenhar_faixa() -> void:
	var f := -global_basis.z
	f.y = 0.0
	f = f.normalized()
	var n := _faixa.get_child_count()
	for k in n:
		var q := _faixa.get_child(k) as Node3D
		var p := global_position + f * (1.4 + k * 1.6)
		var off := p - centro
		off.y = 0.0
		q.visible = off.length() < raio
		p.y = _chao(p) + 0.06
		q.global_position = p
		q.global_rotation = Vector3(0, rotation.y, 0)


func _mirar(p: Vector3) -> void:
	var to := p - global_position
	to.y = 0.0
	if to.length() > 0.05:
		_rumo = to.normalized()
		rotation.y = atan2(-_rumo.x, -_rumo.z)


## A Cópia: ele corre em linha reta e atropela quem estiver na frente.
func _copiar(delta: float) -> void:
	_t -= delta
	var passo := COPIA_VEL * delta
	var antes := global_position
	global_position = Vector3(antes.x + _rumo.x * passo, antes.y, antes.z + _rumo.z * passo)
	_assentar()
	_virar_para(global_position + _rumo)
	var s := sin(_andou * 3.0)
	pernas[0].rotation.x = s * 0.7
	pernas[1].rotation.x = -s * 0.7
	# Bateu no jogador?
	if player and not _acertou_nesta:
		var d := Vector2(player.global_position.x - global_position.x, player.global_position.z - global_position.z).length()
		if d < COPIA_RAIO:
			_acertou_nesta = true
			var lado := Vector3(-_rumo.z, 0, _rumo.x)
			if lado.dot(player.global_position - global_position) < 0.0:
				lado = -lado
			acertou.emit("copia", (lado * 0.7 + _rumo * 0.7).normalized() * 9.0 + Vector3.UP * 4.0)
	# Chegou na beira da clareira?
	var off := global_position - centro
	off.y = 0.0
	if _t <= 0.0 or off.length() > raio - 1.0:
		recarga["copia"] = _ataque("copia", "recarga", 4.5)
		_voltar_ronda()


## O Estilhaço: os cacos caem um depois do outro.
func _esticar(delta: float) -> void:
	_caco_t -= delta
	while _caco_t <= 0.0 and _caco_k < ESTILHACO:
		var k := _caco_k
		_caco_k += 1
		_caco_t += 0.35
		var c := _cacos[k]
		var p := c.global_position
		c.visible = true
		_circulos[k].visible = true
		var tw := create_tween()
		tw.tween_property(c, "global_position", Vector3(p.x, _chao(p) + 0.2, p.z), 0.55).set_ease(Tween.EASE_IN)
		tw.tween_callback(func() -> void:
			c.visible = false
			_circulos[k].visible = false
			_tocar(Combate._som_tronco(), 1.6)
			if player:
				var d := Vector2(player.global_position.x - p.x, player.global_position.z - p.z).length()
				if d < ESTILHACO_RAIO:
					var fora := player.global_position - p
					fora.y = 0.0
					acertou.emit("estilhaco", (fora.normalized() if fora.length() > 0.05 else Vector3.UP) * 4.0 + Vector3.UP * 3.0))
	if _caco_k >= ESTILHACO and _caco_t <= -0.5:
		bracos[0].rotation.x = 0.0
		bracos[1].rotation.x = 0.0
		_voltar_ronda()


## A Flutuação: a gravidade invertida o levanta e ele desce em cima do jogador.
func _flutuar(delta: float) -> void:
	_t -= delta
	var d := _alvo - global_position
	d.y = 0.0
	if d.length() > 0.6:
		# Ainda não chegou: sobe e arrasta-se até o alvo.
		if _alt < FLUTU_ALTURA:
			_alt = minf(_alt + FLUTU_VEL * delta, FLUTU_ALTURA)
			_vy = 0.0
		global_position = Vector3(global_position.x + d.normalized().x * FLUTU_VEL * delta, global_position.y, global_position.z + d.normalized().z * FLUTU_VEL * delta)
		_virar_para(_alvo)
	else:
		# Desce em cima do alvo.
		_alt = maxf(_alt - FLUTU_VEL * delta, 0.0)
		if _alt <= 0.0:
			_anel_flutua.visible = false
			_tocar(_som_aco(), 0.7)
			if player:
				var dd := Vector2(player.global_position.x - _alvo.x, player.global_position.z - _alvo.z).length()
				if dd < FLUTU_RAIO:
					var fora := player.global_position - _alvo
					fora.y = 0.0
					acertou.emit("flutuacao", (fora.normalized() if fora.length() > 0.05 else Vector3.UP) * 6.0 + Vector3.UP * 4.0)
			corpo.position.y = 0.0
			bracos[0].rotation.x = 0.0
			bracos[1].rotation.x = 0.0
			_voltar_ronda()
			return
	global_position.y = _chao(global_position) + _alt


## O aço range: ele recua de quem acertou o peito.
func _recuar() -> void:
	var d := Vector3.ZERO
	if player != null and is_instance_valid(player):
		d = global_position - player.global_position
		d.y = 0.0
	if d.length() < 0.2:
		d = -_rumo
	global_position += d.normalized() * 0.8
	_assentar()


func _voltar_ronda() -> void:
	_limpar_avisos()
	estado = "rondando"
	ataque = ""
	_pausa = _rng.randf_range(0.9, 1.6)
