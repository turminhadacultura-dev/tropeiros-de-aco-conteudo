class_name ChefeCaldeira
extends Chefe
## O Maquinista Caldeira (Etapa 18): o engenheiro rebelde do Corvo, numa
## locomotiva blindada. Chefão da Fase 2, na arena da última toca, onde o bando
## assentou um **ramal**: uma linha reta atravessando a clareira e, saindo dela
## na diagonal, um **desvio morto** que acaba num **para-choque**.
##
## Três ataques, cada um com aviso:
## - **arrancada**: o apito soa, uma faixa vermelha marca o trilho e a máquina
##   dispara de uma ponta à outra (é preciso sair de cima da linha);
## - **jato de vapor**: as válvulas chiam e retângulos vermelhos marcam os dois
##   lados da máquina; o vapor escaldante sai para os lados;
## - **sucata**: o Caldeira arremessa porcas e engrenagens; círculos marcam onde
##   elas vão cair.
##
## Como se vence (decisão do usuário): na arrancada que sai da ponta A, o
## jogador puxa a **chave de desvio** [E] e a máquina entra no ramal morto e bate
## no para-choque. Travada, soltando vapor, ela deixa as **válvulas** à mostra:
## um golpe fecha uma. Três válvulas fechadas, a caldeira apaga.

## O comprimento da linha reta e onde fica a chave (a partir da ponta A).
const LINHA := 28.0
const S_CHAVE := 16.0
const RAMAL := 9.0
const ESCALA := 0.75
## Meio comprimento da locomotiva (11 m no modelo, na escala do ramal).
const MEIA := 11.0 * 0.5 * ESCALA
const PARADA := MEIA + 1.0
const VELOCIDADE := 10.0
const TRAVADO_TEMPO := 4.5
const VOLTA_VEL := 3.0
const VAPOR_LADO := 5.5
const SUCATA_RAIO := 1.3

var lado := Vector3.RIGHT
## Os pontos do ramal (no chão).
var ponta_a := Vector3.ZERO
var ponta_b := Vector3.ZERO
var chave_pos := Vector3.ZERO
var fim_ramal := Vector3.ZERO
var alavanca_pos := Vector3.ZERO
## A chave de desvio puxada: a arrancada que sai da ponta A entra no ramal morto.
var chave := false
## Onde a máquina está parada: "A" ou "B".
var ponta := "A"

var loco: Node3D
var maquinista: Tropeiro
var valvulas: Array[MeshInstance3D] = []
var _caminho := PackedVector3Array()
var _u := PARADA
## +1: o nariz da máquina olha para onde o caminho cresce; -1: ela anda de ré.
var _nariz := 1.0
var _corpo: AnimatableBody3D
var _alavanca: Node3D
var _alavanca_braco: Node3D
var _mat_valvula: StandardMaterial3D
var _mat_aviso: StandardMaterial3D
var _faixa: Node3D
var _lados_vapor: Array[MeshInstance3D] = []
var _aneis: Array[MeshInstance3D] = []
var _alvos_sucata: Array[Vector3] = []
var _pecas: Array[Node3D] = []
var _fumaca: GPUParticles3D
var _jatos: Array[GPUParticles3D] = []
var _vazamento: GPUParticles3D
var _snd: AudioStreamPlayer3D
var _snd_vapor: AudioStreamPlayer3D
var _pausa := 1.5
var _acertou_nesta := false
var _fala_t := 5.0
var _fuga_t := 0.0
var _vel := 0.0


func build(p_world: WorldGen, p_player: Player, p_dados: Dictionary, _sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	dados = p_dados
	recarga = {"arrancada": 2.0, "vapor": 3.0, "sucata": 4.0}
	_rng.seed = 1901
	lado = Vector3(-rumo.z, 0.0, rumo.x)
	ponta_a = centro - lado * (LINHA * 0.5)
	ponta_b = centro + lado * (LINHA * 0.5)
	chave_pos = ponta_a + lado * S_CHAVE
	var dr := (lado * 0.85 + rumo * 0.53).normalized()
	fim_ramal = chave_pos + dr * RAMAL
	alavanca_pos = chave_pos - rumo * 2.4 - lado * 1.2
	_mat_aviso = Chefe.mat_aviso()
	_build_ramal()
	_build_alavanca()
	_build_loco()
	_build_avisos()
	_snd = AudioStreamPlayer3D.new()
	_snd.bus = "Efeitos"
	_snd.unit_size = 12.0
	_snd.max_distance = 200.0
	add_child(_snd)
	_snd_vapor = AudioStreamPlayer3D.new()
	_snd_vapor.bus = "Efeitos"
	_snd_vapor.unit_size = 8.0
	_snd_vapor.volume_db = -6.0
	add_child(_snd_vapor)
	recolher()


# ---------------------------------------------------------------- montagem

func _chao(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z) if world else p.y, p.z)


## O trilho de `de` até `ate`: lastro, dormentes e os dois trilhos, seguindo o chão.
func _trilho(b: MeshBuf, de: Vector3, ate: Vector3) -> void:
	var d := ate - de
	d.y = 0.0
	var n := int(d.length() / Ferrovia.DORMENTE_PASSO)
	var dir := d.normalized()
	var trav := Vector3(-dir.z, 0.0, dir.x)
	var base := Basis(trav, Vector3.UP, -dir)
	var anterior: Array[Vector3] = []
	for k in n + 1:
		var p := _chao(de + dir * (k * Ferrovia.DORMENTE_PASSO))
		Props.box(b, p + Vector3(0, 0.04, 0), Vector3(1.25, 0.06, 0.4), Ferrovia.BRITA, base)
		Props.box(b, p + Vector3(0, 0.12, 0), Vector3(0.95, 0.05, 0.11), Ferrovia.DORMENTE, base)
		var trilhos: Array[Vector3] = []
		for sd in [-1.0, 1.0]:
			trilhos.append(p + trav * (Ferrovia.BITOLA * 0.5 * sd) + Vector3(0, 0.22, 0))
		if anterior.size() == 2:
			for r in 2:
				var a := anterior[r]
				var c := trilhos[r]
				var meio := (a + c) * 0.5
				var seg := c - a
				Props.box(b, meio, Vector3(0.04, 0.05, seg.length() * 0.5 + 0.02), Ferrovia.TRILHO_TOPO,
					Basis.looking_at(seg.normalized(), Vector3.UP))
		anterior = trilhos


func _build_ramal() -> void:
	var b := MeshBuf.new()
	_trilho(b, ponta_a, ponta_b)
	_trilho(b, chave_pos, fim_ramal)
	# O para-choque no fim do ramal: dois postes e a travessa listrada.
	var dr := (fim_ramal - chave_pos).normalized()
	var trav := Vector3(-dr.z, 0.0, dr.x)
	var pc := _chao(fim_ramal + dr * 0.4)
	var base := Basis(trav, Vector3.UP, -dr)
	for sd in [-1.0, 1.0]:
		Props.box(b, pc + trav * (0.6 * sd) + Vector3(0, 0.55, 0), Vector3(0.12, 0.55, 0.12), Ferrovia.DORMENTE, base)
	for k in 4:
		var cor := Color(0.85, 0.12, 0.08) if k % 2 == 0 else Color(0.92, 0.9, 0.85)
		Props.box(b, pc + trav * (-0.6 + 0.4 * k) + Vector3(0, 0.95, 0), Vector3(0.2, 0.16, 0.14), cor, base)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	mi.name = "Ramal"
	add_child(mi)
	mi.top_level = true
	mi.global_transform = Transform3D()


## A alavanca da chave de desvio: o poste, o braço e o disco do sinal.
func _build_alavanca() -> void:
	_alavanca = Node3D.new()
	_alavanca.name = "ChaveDesvio"
	_alavanca.top_level = true
	add_child(_alavanca)
	_alavanca.global_position = _chao(alavanca_pos)
	_alavanca.rotation.y = atan2(-lado.x, -lado.z)
	var ferro := Rig.mat(Ferrovia.FERRO, 0.5)
	var base := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.5, 0.3, 0.7)
	base.mesh = bm
	base.material_override = ferro
	base.position.y = 0.15
	_alavanca.add_child(base)
	_alavanca_braco = Node3D.new()
	_alavanca_braco.position = Vector3(0, 0.3, 0)
	_alavanca.add_child(_alavanca_braco)
	var braco := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.035
	cm.bottom_radius = 0.045
	cm.height = 1.2
	braco.mesh = cm
	braco.material_override = ferro
	braco.position.y = 0.6
	_alavanca_braco.add_child(braco)
	var punho := MeshInstance3D.new()
	var pm := SphereMesh.new()
	pm.radius = 0.08
	pm.height = 0.16
	punho.mesh = pm
	punho.material_override = Rig.mat(Color(0.85, 0.12, 0.08), 0.6)
	punho.position.y = 1.2
	_alavanca_braco.add_child(punho)
	# O disco do sinal: vermelho de frente com a chave puxada, branco com ela normal.
	var disco := MeshInstance3D.new()
	var dm := CylinderMesh.new()
	dm.top_radius = 0.28
	dm.bottom_radius = 0.28
	dm.height = 0.04
	disco.mesh = dm
	disco.material_override = Rig.mat(Color(0.92, 0.9, 0.85), 0.6)
	disco.name = "Disco"
	disco.position = Vector3(0, 1.55, 0)
	disco.rotation.x = PI * 0.5
	_alavanca.add_child(disco)
	var poste := MeshInstance3D.new()
	var pcm := CylinderMesh.new()
	pcm.top_radius = 0.03
	pcm.bottom_radius = 0.03
	pcm.height = 1.3
	poste.mesh = pcm
	poste.material_override = ferro
	poste.position = Vector3(0, 0.75, 0.0)
	_alavanca.add_child(poste)
	_mostrar_chave()


func _build_loco() -> void:
	loco = Node3D.new()
	loco.name = "Locomotiva"
	loco.top_level = true
	add_child(loco)
	var modelo := Node3D.new()
	modelo.scale = Vector3.ONE * ESCALA
	loco.add_child(modelo)
	# A mesma locomotiva do trem da Fase 2, com as chapas de guerra do Corvo.
	var b := MeshBuf.new()
	var molde := Locomotiva.new()
	molde._loco(b, 11.0)
	molde.free()
	var chapa := Color(0.36, 0.37, 0.39)
	for sd in [-1.0, 1.0]:
		Props.box(b, Vector3(1.0 * sd, 2.0, 1.4), Vector3(0.05, 0.55, 2.6), chapa, Basis(Vector3.FORWARD, 0.18 * sd))
		for q in 5:
			Props.box(b, Vector3(1.06 * sd, 2.35, -0.6 + q * 1.0), Vector3(0.03, 0.04, 0.04), Color(0.2, 0.18, 0.16))
	# O estribo de trás da cabine, com o guarda-corpo: o posto do Caldeira.
	Props.box(b, Vector3(0, 1.0, -6.1), Vector3(1.1, 0.08, 0.6), chapa)
	for sd in [-1.0, 1.0]:
		Props.box(b, Vector3(1.05 * sd, 1.55, -6.1), Vector3(0.04, 0.55, 0.04), chapa)
	Props.box(b, Vector3(0, 2.1, -6.65), Vector3(1.1, 0.04, 0.04), chapa)
	# O aríete na frente, sobre o limpa-trilhos.
	Props.box(b, Vector3(0, 1.35, 5.75), Vector3(1.0, 0.35, 0.1), chapa, Basis(Vector3.RIGHT, -0.35))
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	modelo.add_child(mi)
	# As três válvulas de vapor em cima da caldeira (o ponto fraco).
	_mat_valvula = StandardMaterial3D.new()
	_mat_valvula.albedo_color = Locomotiva.LATAO
	_mat_valvula.metallic = 0.6
	_mat_valvula.roughness = 0.35
	_mat_valvula.emission_enabled = true
	_mat_valvula.emission = Color(1.0, 0.25, 0.08)
	_mat_valvula.emission_energy_multiplier = 0.0
	for z in [-1.45, 1.6, 2.65]:
		var v := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.2
		tm.outer_radius = 0.3
		tm.rings = 16
		tm.ring_segments = 6
		v.mesh = tm
		v.material_override = _mat_valvula
		v.position = Vector3(0, 3.3, z)
		modelo.add_child(v)
		var haste := MeshInstance3D.new()
		var hm := CylinderMesh.new()
		hm.top_radius = 0.05
		hm.bottom_radius = 0.07
		hm.height = 0.4
		haste.mesh = hm
		haste.material_override = Rig.mat(Locomotiva.COBRE, 0.5)
		haste.position = Vector3(0, -0.2, 0)
		v.add_child(haste)
		valvulas.append(v)
	# O Caldeira, de pé na cabine (o modelo olha para -Z; a frente da máquina é +Z).
	maquinista = Tropeiro.new()
	maquinista.name = "Caldeira"
	maquinista.poncho_override = Color(0.2, 0.22, 0.28)
	maquinista.hat_override = Color(0.06, 0.06, 0.07)
	maquinista.build(1901)
	loco.add_child(maquinista)
	maquinista.position = Vector3(0, 1.08 * ESCALA, -6.1 * ESCALA)
	maquinista.rotation.y = 0.0
	# A fumaça da chaminé e o vapor.
	_fumaca = _particulas(Color(0.25, 0.24, 0.24, 0.6), 0.5, 2.2, Vector3(0, 1, 0), 30.0, 1.2, 2.4)
	_fumaca.position = Vector3(0, 4.4, 3.9) * ESCALA
	_fumaca.local_coords = false
	_fumaca.emitting = true
	loco.add_child(_fumaca)
	for sd in [-1.0, 1.0]:
		var j := _particulas(Color(0.95, 0.95, 0.97, 0.7), 0.45, 0.7, Vector3(sd, 0.08, 0), 14.0, 7.0, 10.0)
		j.amount = 70
		j.position = Vector3(1.0 * sd, 0.9, 2.3) * ESCALA
		j.emitting = false
		loco.add_child(j)
		_jatos.append(j)
	_vazamento = _particulas(Color(0.95, 0.95, 0.97, 0.6), 0.3, 1.2, Vector3(0, 1, 0), 35.0, 1.5, 3.0)
	_vazamento.position = Vector3(0, 3.3, 1.0) * ESCALA
	_vazamento.emitting = false
	loco.add_child(_vazamento)
	# O corpo que o jogador não atravessa (e que o empurra na arrancada).
	_corpo = AnimatableBody3D.new()
	_corpo.sync_to_physics = false
	var col := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2.0, 3.0, MEIA * 2.0)
	col.shape = bx
	col.position.y = 1.5
	_corpo.add_child(col)
	loco.add_child(_corpo)


func _particulas(cor: Color, tam: float, vida_s: float, dir: Vector3, espalho: float, v0: float, v1: float) -> GPUParticles3D:
	var g := GPUParticles3D.new()
	g.amount = 40
	g.lifetime = vida_s
	var pm := ParticleProcessMaterial.new()
	pm.direction = dir
	pm.spread = espalho
	pm.initial_velocity_min = v0
	pm.initial_velocity_max = v1
	pm.gravity = Vector3(0, 0.6, 0)
	pm.scale_min = 0.7
	pm.scale_max = 1.6
	pm.color = cor
	g.process_material = pm
	var dm := SphereMesh.new()
	dm.radius = tam
	dm.height = tam * 2.0
	dm.radial_segments = 8
	dm.rings = 4
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	dm.material = mat
	g.draw_pass_1 = dm
	g.visibility_aabb = AABB(Vector3(-20, -5, -20), Vector3(40, 30, 40))
	return g


func _build_avisos() -> void:
	_faixa = Node3D.new()
	_faixa.top_level = true
	add_child(_faixa)
	for k in 16:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(2.2, 1.7)
		qm.orientation = PlaneMesh.FACE_Y
		q.mesh = qm
		q.material_override = _mat_aviso
		_faixa.add_child(q)
	_faixa.visible = false
	for sd in [-1.0, 1.0]:
		var r := MeshInstance3D.new()
		var qm2 := QuadMesh.new()
		qm2.size = Vector2(VAPOR_LADO - 1.0, MEIA * 1.6)
		qm2.orientation = PlaneMesh.FACE_Y
		r.mesh = qm2
		r.material_override = _mat_aviso
		r.top_level = true
		r.visible = false
		add_child(r)
		_lados_vapor.append(r)
	for k in 3:
		var a := MeshInstance3D.new()
		var tor := TorusMesh.new()
		tor.inner_radius = SUCATA_RAIO - 0.15
		tor.outer_radius = SUCATA_RAIO
		tor.rings = 28
		tor.ring_segments = 4
		a.mesh = tor
		a.material_override = _mat_aviso
		a.top_level = true
		a.visible = false
		add_child(a)
		_aneis.append(a)


# ---------------------------------------------------------------- o caminho

func _caminho_principal(de_a: bool) -> PackedVector3Array:
	return PackedVector3Array([ponta_a, ponta_b]) if de_a else PackedVector3Array([ponta_b, ponta_a])


func _caminho_desvio() -> PackedVector3Array:
	return PackedVector3Array([ponta_a, chave_pos, fim_ramal])


static func _comprimento(c: PackedVector3Array) -> float:
	var t := 0.0
	for k in range(1, c.size()):
		t += Vector2(c[k].x - c[k - 1].x, c[k].z - c[k - 1].z).length()
	return t


## O ponto do caminho a `u` metros do começo (além das pontas, segue reto).
static func _ponto(c: PackedVector3Array, u: float) -> Vector3:
	var resto := u
	for k in range(1, c.size()):
		var a := c[k - 1]
		var b := c[k]
		var seg := Vector2(b.x - a.x, b.z - a.z).length()
		if resto <= seg or k == c.size() - 1:
			var d := (b - a)
			d.y = 0.0
			return Vector3(a.x, 0.0, a.z) + d.normalized() * resto
		resto -= seg
	return c[0]


## Põe a máquina no caminho, com o meio em `_u`: o nariz e a traseira seguem o trilho.
func _posicionar() -> void:
	var f := _chao(_ponto(_caminho, _u + MEIA))
	var r := _chao(_ponto(_caminho, _u - MEIA))
	var meio := (f + r) * 0.5 + Vector3(0, 0.12, 0)
	var dir := (f - r) * _nariz
	if dir.length() < 0.01:
		return
	loco.global_transform = Transform3D(Basis.looking_at(-dir.normalized(), Vector3.UP), meio)
	global_position = meio


func recolher() -> void:
	_sinal = 0.0
	_freio = false
	ponta = "A"
	_caminho = _caminho_principal(true)
	_u = PARADA
	_nariz = 1.0
	_vel = 0.0
	if loco:
		_posicionar()


# ---------------------------------------------------------------- consultas

func dist_corpo(p: Vector3) -> float:
	var f := _ponto(_caminho, _u + MEIA)
	var r := _ponto(_caminho, _u - MEIA)
	var ab := Vector2(f.x - r.x, f.z - r.z)
	var ap := Vector2(p.x - r.x, p.z - r.z)
	var t := clampf(ap.dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return (ap - ab * t).length()


func alvo_do_golpe(p: Vector3, fwd: Vector3) -> String:
	var d := dist_corpo(p)
	if d > 2.6:
		return ""
	if d >= 1.4:
		var to := global_position - p
		to.y = 0.0
		var f := Vector3(fwd.x, 0.0, fwd.z)
		# A máquina é comprida: basta olhar para o lado dela.
		var lado_loco := (loco.global_basis.z * Vector3(1, 0, 1)).normalized()
		var perp := to - lado_loco * to.dot(lado_loco)
		if perp.length() > 0.01 and f.normalized().dot(perp.normalized()) <= 0.2:
			return ""
	return "ponto_fraco" if vulneravel() else "corpo"


func vulneravel() -> bool:
	return estado == "travado"


func pontos_restantes() -> int:
	var n := 0
	for v in valvulas:
		if not bool(v.get_meta("fechada", false)):
			n += 1
	return n


func acertar_ponto_fraco() -> int:
	for v in valvulas:
		if not bool(v.get_meta("fechada", false)):
			v.set_meta("fechada", true)
			v.material_override = Rig.mat(Locomotiva.LATAO.darkened(0.3), 0.6)
			var tw := create_tween()
			tw.tween_property(v, "rotation:y", v.rotation.y + PI * 1.5, 0.4)
			break
	var n := pontos_restantes()
	if n > 0:
		_dizer("valvula")
		_voltar()
	return n


# ---------------------------------------------------------------- a chave de desvio

var _sinal := 0.0
var _freio := false


func dica_arena() -> String:
	if ato == 3:
		return "O Caldeira cortou o sinal! Use a chave de desvio."
	if _sinal > 0:
		return "Vermelho · freando" if _freio else "Verde · acelerando"
	return "Mire na locomotiva e sinalize [E]. O laço puxa a chave [U]."


func ferramenta(id: String, alcance: float) -> bool:
	var d := alavanca_pos - player.camera.global_position
	if id != "laco" or d.length() > alcance or d.normalized().dot(player.forward()) < 0.85:
		return false
	_mudar_chave()
	return true


func foco(cam: Vector3, fwd: Vector3) -> String:
	var chave_perto := _foco_chave(cam, fwd)
	if chave_perto != "":
		return chave_perto
	if ato < 3 and estado in ["arrancada", "aviso"] and ataque == "arrancada" and _sinal <= 0 and (global_position - cam).normalized().dot(fwd) > 0.65:
		return "[E] Lampião verde · acelerar" if _freio else "[E] Lampião vermelho · frear"
	return ""


func _foco_chave(cam: Vector3, fwd: Vector3) -> String:
	if estado in ["caindo", "vencido"]:
		return ""
	var to := alavanca_pos - cam
	to.y = 0.0
	if to.length() > 2.6:
		return ""
	var f := Vector3(fwd.x, 0.0, fwd.z).normalized()
	if to.length() > 0.8 and f.dot(to.normalized()) < 0.45:
		return ""
	return "[E]  Voltar a chave de desvio" if chave else "[E]  Puxar a chave de desvio (para o ramal morto)"


func interagir() -> void:
	if _foco_chave(player.camera.global_position, player.forward()) != "":
		_mudar_chave()
	elif ato < 3 and _sinal <= 0 and ataque == "arrancada":
		_freio = not _freio
		_sinal = 1.8
		_tocar(Ambience.make_bell(), 0.75 if _freio else 1.35)
		_falar("Freio!" if _freio else "A todo vapor!")


func _mudar_chave() -> void:
	chave = not chave
	_mostrar_chave()
	_tocar(Ambience.make_bell(), 1.6)


func _mostrar_chave() -> void:
	if _alavanca_braco == null:
		return
	var tw := create_tween()
	tw.tween_property(_alavanca_braco, "rotation:x", -0.7 if chave else 0.7, 0.2)
	var disco := _alavanca.get_node_or_null("Disco") as MeshInstance3D
	if disco:
		disco.material_override = Rig.mat(Color(0.85, 0.12, 0.08) if chave else Color(0.92, 0.9, 0.85), 0.6)


# ---------------------------------------------------------------- ações

func comecar() -> void:
	if estado == "guarda":
		estado = "rondando"
		_pausa = 1.6
		_tocar(Ambience.make_train_whistle(), 1.0)


func forcar(a: String, alvo: Vector3) -> void:
	_entrar_aviso(a)
	if a == "sucata":
		_mirar_sucata(alvo)


func derrotar() -> void:
	if estado in ["caindo", "vencido"]:
		return
	_limpar_avisos()
	estado = "caindo"
	_fumaca.emitting = false
	_vazamento.emitting = false
	for j in _jatos:
		j.emitting = false
	_mat_valvula.emission_energy_multiplier = 0.0
	_snd_vapor.stop()
	maquinista.say("A minha caldeira!", 2.5)
	# O Caldeira pula da cabine.
	var gt := maquinista.global_transform
	loco.remove_child(maquinista)
	add_child(maquinista)
	maquinista.global_transform = gt
	var fora := _chao(maquinista.global_position + loco.global_basis.x * 2.2)
	var tw := create_tween()
	tw.tween_property(maquinista, "global_position", fora + Vector3(0, 0.6, 0), 0.35).set_ease(Tween.EASE_OUT)
	tw.tween_property(maquinista, "global_position", fora, 0.3).set_ease(Tween.EASE_IN)
	tw.tween_interval(0.8)
	tw.tween_callback(func() -> void:
		estado = "vencido"
		_fuga_t = 8.0
		maquinista.say("Isso não acaba aqui, tropeiro!", 3.0))


func _entrar_aviso(a: String) -> void:
	_limpar_avisos()
	estado = "aviso"
	ataque = a
	_t = _ataque(a, "aviso", 1.2)
	_acertou_nesta = false
	match a:
		"arrancada":
			_faixa.visible = true
			_tocar(Ambience.make_train_whistle(), 1.15)
		"vapor":
			for r in _lados_vapor:
				r.visible = true
			_vazamento.emitting = true
			_tocar_vapor(Ambience.make_hiss())
		"sucata":
			_mirar_sucata(player.global_position if player else centro)
			maquinista.arms[1].rotation.x = -2.4


func _mirar_sucata(alvo: Vector3) -> void:
	_alvos_sucata.clear()
	var offs := [Vector3.ZERO, lado * 2.6 + rumo * 0.8, -lado * 2.4 - rumo * 1.0]
	for k in 3:
		var p := _chao(alvo + (offs[k] as Vector3))
		_alvos_sucata.append(p)
		_aneis[k].visible = true
		_aneis[k].global_position = p + Vector3(0, 0.08, 0)


func _limpar_avisos() -> void:
	_faixa.visible = false
	for r in _lados_vapor:
		r.visible = false
	for a in _aneis:
		a.visible = false
	if maquinista and maquinista.arms.size() > 1:
		maquinista.arms[1].rotation.x = 0.0


func _tocar(s: AudioStream, pitch: float = 1.0) -> void:
	_snd.stream = s
	_snd.pitch_scale = pitch
	_snd.global_position = global_position + Vector3(0, 3, 0)
	_snd.play()


func _tocar_vapor(s: AudioStream) -> void:
	_snd_vapor.stream = s
	_snd_vapor.global_position = global_position + Vector3(0, 1.5, 0)
	_snd_vapor.play()


func _falar(t: String) -> void:
	if maquinista != null:
		maquinista.say(t, 2.8)


# ---------------------------------------------------------------- quadro a quadro

func _process(delta: float) -> void:
	if loco == null or pausado:
		return
	_descontar_recargas(delta)
	_sinal = maxf(0, _sinal - delta)
	match estado:
		"rondando":
			_rondar(delta)
		"aviso":
			_avisar(delta)
		"arrancada":
			_arrancar(delta)
		"vapor":
			_soltar_vapor(delta)
		"sucata":
			_cair_sucata(delta)
		"travado":
			_t -= delta
			_mat_valvula.emission_energy_multiplier = 1.4 + sin(_t * 9.0) * 0.9
			if _t <= 0.0:
				_voltar()
		"voltando":
			_dar_re(delta)
		"vencido":
			if _fuga_t > 0.0:
				_fuga_t -= delta
				_fugir_a_pe(maquinista, delta, _fuga_t)
	if estado in ["rondando", "aviso"] and maquinista and player:
		maquinista.look_at_world(player.global_position + Vector3(0, 1.5, 0), true)
	if estado == "rondando" and _fala_t > 0.0:
		_fala_t -= delta
		if _fala_t <= 0.0:
			_fala_t = _rng.randf_range(7.0, 12.0)
			_dizer("luta")


func _rondar(delta: float) -> void:
	if not ia or player == null:
		return
	_pausa -= delta
	if _pausa > 0.0:
		return
	var d := dist_corpo(player.global_position)
	if d < VAPOR_LADO and float(recarga["vapor"]) <= 0.0:
		_entrar_aviso("vapor")
	elif float(recarga["arrancada"]) <= 0.0:
		_entrar_aviso("arrancada")
	elif d > 4.0 and float(recarga["sucata"]) <= 0.0:
		_entrar_aviso("sucata")


func _avisar(delta: float) -> void:
	_t -= delta
	match ataque:
		"arrancada":
			# A faixa mostra para onde a máquina vai: com a chave puxada, o ramal.
			_escolher_caminho()
			_posicionar()
			_desenhar_faixa()
		"vapor":
			_desenhar_lados()
	if _t > 0.0:
		return
	match ataque:
		"arrancada":
			estado = "arrancada"
			_faixa.visible = false
			_vel = 0.0
		"vapor":
			estado = "vapor"
			_t = 0.9
			for r in _lados_vapor:
				r.visible = false
			for j in _jatos:
				j.emitting = true
		"sucata":
			estado = "sucata"
			_t = 0.45
			for a in _aneis:
				a.visible = false
			_lancar_pecas()


## Saindo da ponta A, até o nariz passar da chave, a chave decide o caminho.
func _escolher_caminho() -> void:
	if ponta != "A" or _u + MEIA > S_CHAVE:
		return
	_caminho = _caminho_desvio() if chave else _caminho_principal(true)


func _desenhar_faixa() -> void:
	var fim := _comprimento(_caminho)
	var n := _faixa.get_child_count()
	for k in n:
		var q := _faixa.get_child(k) as Node3D
		var u := _u + MEIA + 0.9 + k * 1.7
		q.visible = u < fim + 0.5
		var p := _chao(_ponto(_caminho, u)) + Vector3(0, 0.3, 0)
		var dd := _ponto(_caminho, u + 0.5) - _ponto(_caminho, u - 0.5)
		q.global_position = p
		q.global_rotation = Vector3(0, atan2(dd.x, dd.z), 0)


func _desenhar_lados() -> void:
	var b := loco.global_basis
	var x := (b.x * Vector3(1, 0, 1)).normalized()
	for k in 2:
		var sd := -1.0 if k == 0 else 1.0
		var r := _lados_vapor[k]
		var p := _chao(global_position + x * sd * (1.0 + (VAPOR_LADO - 1.0) * 0.5))
		r.global_position = p + Vector3(0, 0.1, 0)
		var zf := (b.z * Vector3(1, 0, 1)).normalized()
		r.global_rotation = Vector3(0, atan2(zf.x, zf.z), 0)


func _arrancar(delta: float) -> void:
	_escolher_caminho()
	_vel = minf(_vel + 16.0 * delta, VELOCIDADE)
	_u += _vel * delta * ((0.28 if _freio else 1.45) if _sinal > 0 else 1.0)
	var fim := _comprimento(_caminho)
	var no_ramal := ponta == "A" and _caminho.size() == 3
	var limite := fim - MEIA - 0.3 if no_ramal else fim - PARADA
	if _u >= limite:
		_u = limite
		_posicionar()
		if no_ramal:
			# Bateu no para-choque: travada, soltando vapor pelas válvulas.
			estado = "travado"
			ataque = ""
			_t = TRAVADO_TEMPO + (2.0 if _sinal > 0 and not _freio else 0.0)
			_vazamento.emitting = true
			recarga["arrancada"] = _ataque("arrancada", "recarga", 5.0)
			travou.emit(-1)
			_dizer("travado")
			return
		# Chegou na outra ponta da linha.
		ponta = "B" if ponta == "A" else "A"
		_caminho = _caminho_principal(ponta == "A")
		_u = PARADA
		_nariz = -_nariz
		recarga["arrancada"] = _ataque("arrancada", "recarga", 5.0)
		_voltar_ronda()
		return
	_posicionar()
	if player and not _acertou_nesta and dist_corpo(player.global_position) < 1.3:
		_acertou_nesta = true
		var dir := _ponto(_caminho, _u + 1.0) - _ponto(_caminho, _u)
		dir = dir.normalized()
		var ld := Vector3(-dir.z, 0, dir.x)
		if ld.dot(player.global_position - global_position) < 0.0:
			ld = -ld
		acertou.emit("arrancada", (ld * 0.8 + dir * 0.6).normalized() * 10.0 + Vector3.UP * 4.0)


func _soltar_vapor(delta: float) -> void:
	_t -= delta
	if player and not _acertou_nesta:
		var local := loco.global_transform.affine_inverse() * player.global_position
		if absf(local.x) > 0.7 and absf(local.x) < VAPOR_LADO and absf(local.z) < MEIA * 0.85:
			_acertou_nesta = true
			var x := (loco.global_basis.x * Vector3(1, 0, 1)).normalized() * signf(local.x)
			acertou.emit("vapor", x * 7.0 + Vector3.UP * 2.5)
	if _t <= 0.0:
		for j in _jatos:
			j.emitting = false
		_vazamento.emitting = false
		recarga["vapor"] = _ataque("vapor", "recarga", 4.0)
		_voltar_ronda()


func _lancar_pecas() -> void:
	maquinista.arms[1].rotation.x = 0.6
	for p in _alvos_sucata:
		var peca := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.28
		cm.bottom_radius = 0.28
		cm.height = 0.1
		cm.radial_segments = 9
		peca.mesh = cm
		peca.material_override = Rig.mat(Ferrovia.FERRUGEM, 0.8)
		peca.top_level = true
		add_child(peca)
		var de := global_position + Vector3(0, 3.5, 0)
		peca.global_position = de
		var tw := create_tween()
		tw.tween_property(peca, "global_position", p + Vector3(0, 0.08, 0), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(peca, "rotation", Vector3(_rng.randf() * 6.0, _rng.randf() * 6.0, 0), 0.45)
		_pecas.append(peca)


func _cair_sucata(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	# As peças chegaram ao chão: quem estava num círculo leva.
	if player:
		for p in _alvos_sucata:
			var off := player.global_position - p
			off.y = 0.0
			if off.length() < SUCATA_RAIO:
				acertou.emit("sucata", -off.normalized() * 3.0 + Vector3.UP * 2.0)
				break
	_tocar(Combate._som_ferro(), 0.7)
	recarga["sucata"] = _ataque("sucata", "recarga", 5.0)
	# A sucata fica no chão um tempo e some.
	var pecas := _pecas.duplicate()
	_pecas.clear()
	get_tree().create_timer(6.0).timeout.connect(func() -> void:
		for pc in pecas:
			if is_instance_valid(pc):
				(pc as Node).queue_free())
	_voltar_ronda()


## Do ramal (ou do fim do travado), a máquina volta de ré até a ponta A.
func _voltar() -> void:
	estado = "voltando"
	_vazamento.emitting = false
	_mat_valvula.emission_energy_multiplier = 0.0
	chave = false
	_mostrar_chave()


func _dar_re(delta: float) -> void:
	_u -= VOLTA_VEL * delta
	if _u <= PARADA:
		_u = PARADA
		ponta = "A"
		_caminho = _caminho_principal(true)
		_nariz = 1.0
		_posicionar()
		_voltar_ronda()
		return
	_posicionar()


func _voltar_ronda() -> void:
	_limpar_avisos()
	estado = "rondando"
	ataque = ""
	_pausa = _rng.randf_range(1.0, 1.8)
