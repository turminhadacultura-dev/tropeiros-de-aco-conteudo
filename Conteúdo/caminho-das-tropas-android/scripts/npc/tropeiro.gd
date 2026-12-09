class_name Tropeiro
extends Rig
## Tropeiro sapo (no estilo da Turminha da Cultura): chapéu de aba larga,
## poncho, lenço no pescoço e botas. Anda, monta, vira a cabeça para o
## jogador, fala (balão) e carrega lampião à noite.

## As juntas do sapo baixinho e troncudo (desenho tropeiro_folha.png, 08/12/2026). AS MESMAS
## MEDIDAS ESTÃO NA RECEITA art/blender/oficina/receitas/personagens/tropeiro.py.
const HIP_Y := 0.5
const HIP_X := 0.12
const KNEE_Y := 0.26
const SHOULDER_Y := 1.04
const SHOULDER_X := 0.3
const NECK_Y := 1.12
## O braço pendurado (x vezes o lado) e a distância do ombro até a mão.
const ARM_DIR := Vector3(0.34, -1.0, -0.08)
const HAND_DIST := 0.41
## Altura do assento quando senta no tronco junto ao fogo (o tronco não mudou).
const SEAT_Y := 0.42
## Balão de fala: de pé, montado (a raiz fica HIP_Y abaixo da sela) e sentado.
const BUBBLE_Y := 2.05
const BUBBLE_RIDING_Y := 1.95
const BUBBLE_SITTING_Y := 1.75
const STRIDE := 0.95

const PONCHOS := [Color(0.17, 0.32, 0.52), Color(0.13, 0.22, 0.42), Color(0.55, 0.14, 0.1), Color(0.22, 0.3, 0.2), Color(0.42, 0.24, 0.12)]
const HATS := [Color(0.45, 0.28, 0.15), Color(0.35, 0.22, 0.12), Color(0.12, 0.1, 0.09), Color(0.55, 0.42, 0.26)]
const SKINS := [Color(0.36, 0.62, 0.2), Color(0.3, 0.54, 0.22), Color(0.42, 0.62, 0.28)]

var pelvis: Node3D
var hips: Array[Node3D] = []
var knees: Array[Node3D] = []
var arms: Array[Node3D] = []
var head: Node3D
var lantern_light: OmniLight3D
var lantern_mesh: MeshInstance3D
var bubble: Label3D
var riding := false
var sitting := false
var name_tag := ""
## Cores forçadas (alfa > 0): o bando do Corvo veste poncho e chapéu pretos.
var poncho_override := Color(0, 0, 0, 0)
var hat_override := Color(0, 0, 0, 0)
## Qual modelo do Blender usar: "tropeiro", "joaquim" ou "bando_corvo".
var modelo_nome := "tropeiro"

var _move := 0.0
var _t := 0.0
var _look_yaw := 0.0
var _look_target := 0.0
var _bubble_tw: Tween
var _rng := RandomNumberGenerator.new()


func build(seed_value: int) -> void:
	_rng.seed = seed_value
	var skin: Color = SKINS[_rng.randi() % SKINS.size()]
	var poncho: Color = PONCHOS[_rng.randi() % PONCHOS.size()]
	var hat: Color = HATS[_rng.randi() % HATS.size()]
	if poncho_override.a > 0.0:
		poncho = poncho_override
	if hat_override.a > 0.0:
		hat = hat_override
	var pants := Color(0.4, 0.33, 0.22).darkened(_rng.randf_range(0.0, 0.3))
	var boots := Color(0.16, 0.1, 0.06)
	var scarf: Color = [Color(0.75, 0.2, 0.15), Color(0.85, 0.7, 0.3), Color(0.25, 0.35, 0.6)][_rng.randi() % 3]
	var I := Transform3D()

	var pel_xf := Transform3D(Basis(), Vector3(0, HIP_Y, 0))
	pelvis = piv(self, I, pel_xf)

	var thigh := HIP_Y - KNEE_Y
	for s in [-1.0, 1.0]:
		var hp := Vector3(s * HIP_X, HIP_Y, 0)
		var hip_xf := Transform3D(Basis(), hp)
		var hip := piv(pelvis, pel_xf, hip_xf)
		part(hip, hip_xf, capsule(0.1, thigh + 0.1, pants), Transform3D(Basis(), hp + Vector3(0, -thigh * 0.5, 0)))
		var kn_xf := Transform3D(Basis(), Vector3(s * HIP_X, KNEE_Y, 0))
		var knee := piv(hip, hip_xf, kn_xf)
		part(knee, kn_xf, box(Vector3(0.16, KNEE_Y, 0.26), boots), Transform3D(Basis(), Vector3(s * HIP_X, KNEE_Y * 0.5, -0.04)))
		hips.append(hip)
		knees.append(knee)

	# Tronco, poncho e lenço.
	part(pelvis, pel_xf, capsule(0.28, 0.66, pants.lightened(0.15)), Transform3D(Basis(), Vector3(0, 0.8, 0)), Vector3(1.0, 1, 0.85))
	part(pelvis, pel_xf, cyl(0.18, 0.42, 0.24, poncho, 6), Transform3D(Basis(Vector3.UP, PI / 6.0), Vector3(0, NECK_Y - 0.1, 0)), Vector3(1, 1, 0.85))
	part(pelvis, pel_xf, cyl(0.1, 0.42, 0.04, poncho.darkened(0.3), 6), Transform3D(Basis(Vector3.UP, PI / 6.0), Vector3(0, NECK_Y - 0.23, 0)), Vector3(1.01, 1, 0.86))
	part(pelvis, pel_xf, cyl(0.16, 0.2, 0.06, scarf, 8), Transform3D(Basis(), Vector3(0, NECK_Y - 0.02, 0)))

	# Braços (aparecem só as mãos sob o poncho).
	for s in [-1.0, 1.0]:
		var sp := Vector3(s * SHOULDER_X, SHOULDER_Y, 0)
		var sh_xf := Transform3D(Basis(), sp)
		var arm := piv(pelvis, pel_xf, sh_xf)
		var ad := Vector3(s * ARM_DIR.x, ARM_DIR.y, ARM_DIR.z).normalized()
		part(arm, sh_xf, capsule(0.07, HAND_DIST, Color(0.9, 0.86, 0.74)), Rig.along(sp + ad * HAND_DIST * 0.45, ad))
		part(arm, sh_xf, sphere(0.07, 0.13, skin, 8), Transform3D(Basis(), sp + ad * HAND_DIST))
		arms.append(arm)

	# Cabeça de sapo.
	var neck_p := Vector3(0, NECK_Y, 0)
	var head_xf := Transform3D(Basis(), neck_p)
	head = piv(pelvis, pel_xf, head_xf)
	# (as alturas da cabeça abaixo são relativas ao pescoço)
	var hy := NECK_Y
	part(head, head_xf, sphere(0.26, 0.4, skin, 14), Transform3D(Basis(), Vector3(0, hy + 0.19, -0.02)), Vector3(1.2, 1, 1.0))
	part(head, head_xf, sphere(0.22, 0.24, skin.lightened(0.3), 12), Transform3D(Basis(), Vector3(0, hy + 0.09, -0.07)), Vector3(1.3, 0.55, 1.0))
	part(head, head_xf, box(Vector3(0.46, 0.012, 0.02), Color(0.18, 0.12, 0.06)), Transform3D(Basis(), Vector3(0, hy + 0.165, -0.28)))
	for s in [-1.0, 1.0]:
		part(head, head_xf, sphere(0.095, 0.19, skin, 10), Transform3D(Basis(), Vector3(s * 0.15, hy + 0.35, -0.1)))
		part(head, head_xf, sphere(0.074, 0.15, Color(0.88, 0.62, 0.16), 10), Transform3D(Basis(), Vector3(s * 0.15, hy + 0.36, -0.15)))
		part(head, head_xf, sphere(0.035, 0.05, Color(0.03, 0.03, 0.02), 8), Transform3D(Basis(), Vector3(s * 0.145, hy + 0.36, -0.22)))
	# Chapéu de aba larga.
	var tilt := Basis(Vector3.RIGHT, _rng.randf_range(-0.12, 0.05)) * Basis(Vector3.FORWARD, _rng.randf_range(-0.06, 0.06))
	part(head, head_xf, cyl(0.38, 0.38, 0.025, hat, 16), Transform3D(tilt, Vector3(0, hy + 0.43, 0.0)))
	part(head, head_xf, cyl(0.14, 0.17, 0.2, hat, 12), Transform3D(tilt, Vector3(0, hy + 0.53, 0.02)))
	part(head, head_xf, cyl(0.172, 0.172, 0.035, Color(0.12, 0.08, 0.05), 12), Transform3D(tilt, Vector3(0, hy + 0.45, 0.02)))

	# Modelo do Blender (art/modelos/personagens/tropeiro.glb, feito em peças por junta): troca as
	# peças simples acima pelas do modelo, presas nas mesmas juntas (a animação continua a mesma).
	_usar_modelo(skin, poncho, hat)

	# Lampião na mão esquerda (a direita segura o cajado).
	var sh_e := Vector3(-SHOULDER_X, SHOULDER_Y, 0)
	var hand_pos := sh_e + Vector3(-ARM_DIR.x, ARM_DIR.y, ARM_DIR.z).normalized() * (HAND_DIST + 0.05)
	var lamp_xf := Transform3D(Basis(), hand_pos)
	var lamp := piv(arms[0], Transform3D(Basis(), sh_e), lamp_xf)
	lantern_mesh = part(lamp, lamp_xf, box(Vector3(0.1, 0.15, 0.1), Color(1.0, 0.75, 0.4)), Transform3D(Basis(), hand_pos + Vector3(0, -0.12, 0)))
	lantern_mesh.mesh = lantern_mesh.mesh.duplicate()
	(lantern_mesh.mesh as BoxMesh).material = mat(Color(1.0, 0.72, 0.35), 0.5, 3.0)
	lantern_light = OmniLight3D.new()
	lantern_light.light_color = Color(1.0, 0.68, 0.35)
	lantern_light.light_energy = 1.3
	lantern_light.omni_range = 9.0
	lantern_light.distance_fade_enabled = true
	lantern_light.distance_fade_begin = 80.0
	lantern_light.distance_fade_length = 30.0
	lantern_light.position = lantern_mesh.position
	lamp.add_child(lantern_light)
	set_lantern(false)

	bubble = Label3D.new()
	bubble.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	bubble.font_size = 44
	bubble.pixel_size = 0.0035
	bubble.outline_size = 14
	bubble.modulate = Color(1.0, 0.95, 0.85)
	bubble.outline_modulate = Color(0.08, 0.05, 0.03, 0.9)
	bubble.position = Vector3(0, BUBBLE_Y, 0)
	bubble.width = 600.0
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.visible = false
	add_child(bubble)


## Peças do modelo: nome do modelo -> {nome da peça: [malha, transformação]}.
## Lido uma vez só por modelo.
static var _pecas := {}


static func _ler_modelo(nome: String) -> bool:
	if _pecas.has(nome):
		return not (_pecas[nome] as Dictionary).is_empty()
	var d := {}
	var raiz := Modelos.criar("personagens/" + nome)
	if raiz != null:
		for node: Node in raiz.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			var xf := Transform3D()
			var n: Node = mi
			while n != null and n != raiz:
				xf = (n as Node3D).transform * xf
				n = n.get_parent()
			d[String(mi.name).to_lower()] = [mi.mesh, xf]
		raiz.free()
	_pecas[nome] = d
	return not d.is_empty()


func _usar_modelo(skin: Color, poncho: Color, hat: Color) -> void:
	if not _ler_modelo(modelo_nome):
		return
	var pecas: Dictionary = _pecas[modelo_nome]
	for node: Node in pelvis.find_children("*", "MeshInstance3D", true, false):
		node.free()
	var cores := {
		"pele_pinta": skin.darkened(0.3), "pele_clara": skin.lightened(0.3), "pele": skin,
		"poncho_franja": poncho.darkened(0.25), "poncho": poncho,
		"chapeu_fita": hat.darkened(0.45), "chapeu": hat,
	}
	# [nome da peça, junta, posição da junta no espaço do corpo]; índice 0 = esquerda (x < 0).
	# O quarto item, se houver, é um empurrão da peça em relação à junta.
	var juntas := [
		["corpo", pelvis, Vector3(0, HIP_Y, 0)], ["cabeca", head, Vector3(0, NECK_Y, 0)],
		["coxa_e", hips[0], Vector3(-HIP_X, HIP_Y, 0)], ["coxa_d", hips[1], Vector3(HIP_X, HIP_Y, 0)],
		["canela_e", knees[0], Vector3(-HIP_X, KNEE_Y, 0)], ["canela_d", knees[1], Vector3(HIP_X, KNEE_Y, 0)],
		["braco_e", arms[0], Vector3(-SHOULDER_X, SHOULDER_Y, 0)],
		["braco_d", arms[1], Vector3(SHOULDER_X, SHOULDER_Y, 0)],
	]
	for j in juntas:
		var peca: Variant = pecas.get(j[0])
		if peca == null:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = peca[0]
		var empurra: Vector3 = j[3] if j.size() > 3 else Vector3.ZERO
		mi.transform = Transform3D(Basis(), j[2]).affine_inverse() * (Transform3D(Basis(), empurra) * (peca[1] as Transform3D))
		(j[1] as Node3D).add_child(mi)
		var mesh: Mesh = peca[0]
		for s in mesh.get_surface_count():
			var m0 := mesh.surface_get_material(s)
			var nome := m0.resource_name.to_lower() if m0 else ""
			for chave: String in cores:
				if nome.begins_with(chave):
					mi.set_surface_override_material(s, _mat_dupla(cores[chave]))
					break


## Material de cor lisa visto dos dois lados (o lenço-poncho é uma folha só).
static func _mat_dupla(c: Color) -> StandardMaterial3D:
	var key := "dupla" + c.to_html()
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats[key] = m
	return m


func set_lantern(on: bool) -> void:
	lantern_mesh.visible = on
	lantern_light.visible = on


func set_riding(on: bool = true) -> void:
	riding = on
	if not on:
		_reset_pose()
		return
	hips[0].rotation = Vector3(1.25, 0, -0.38)
	hips[1].rotation = Vector3(1.25, 0, 0.38)
	knees[0].rotation.x = -1.35
	knees[1].rotation.x = -1.35
	arms[0].rotation.x = 0.5
	arms[1].rotation.x = 0.5
	bubble.position.y = BUBBLE_RIDING_Y


## Sentado num tronco junto ao fogo, com as mãos estendidas para o calor.
func set_sitting(on: bool) -> void:
	sitting = on
	if not on:
		_reset_pose()
		return
	hips[0].rotation = Vector3(1.35, 0, -0.12)
	hips[1].rotation = Vector3(1.35, 0, 0.12)
	knees[0].rotation.x = -1.3
	knees[1].rotation.x = -1.3
	arms[0].rotation = Vector3(0.75, 0, 0.1)
	arms[1].rotation = Vector3(0.75, 0, -0.1)
	pelvis.position.y = SEAT_Y
	pelvis.rotation = Vector3.ZERO
	bubble.position.y = BUBBLE_SITTING_Y


func _reset_pose() -> void:
	for k in 2:
		hips[k].rotation = Vector3.ZERO
		knees[k].rotation = Vector3.ZERO
		arms[k].rotation = Vector3.ZERO
	pelvis.position = Vector3(0, HIP_Y, 0)
	pelvis.rotation = Vector3.ZERO
	bubble.position.y = BUBBLE_Y


func say(text: String, seconds: float = 4.5) -> void:
	bubble.text = text
	bubble.visible = true
	bubble.modulate.a = 0.0
	bubble.outline_modulate.a = 0.0
	if _bubble_tw:
		_bubble_tw.kill()
	_bubble_tw = create_tween()
	_bubble_tw.set_parallel(true)
	_bubble_tw.tween_property(bubble, "modulate:a", 1.0, 0.3)
	_bubble_tw.tween_property(bubble, "outline_modulate:a", 0.9, 0.3)
	_bubble_tw.chain().tween_interval(seconds)
	_bubble_tw.chain().tween_property(bubble, "modulate:a", 0.0, 0.6)
	_bubble_tw.parallel().tween_property(bubble, "outline_modulate:a", 0.0, 0.6)
	_bubble_tw.chain().tween_callback(func() -> void: bubble.visible = false)


func is_speaking() -> bool:
	return bubble.visible


## Faz a cabeça acompanhar um ponto (em coordenadas do mundo), com limite.
func look_at_world(p: Vector3, active: bool) -> void:
	if not active:
		_look_target = 0.0
		return
	var local := global_transform.affine_inverse() * p
	_look_target = clampf(atan2(-local.x, -local.z), -1.1, 1.1)


func animate(dist: float, dt: float, detail: bool) -> void:
	_t += dt
	var moving := clampf(dist / maxf(dt, 0.0001) / 1.1, 0.0, 1.0)
	_move = lerpf(_move, moving, clampf(dt * 5.0, 0.0, 1.0))
	advance(dist, STRIDE)
	_look_yaw = lerpf(_look_yaw, _look_target, clampf(dt * 3.0, 0.0, 1.0))
	if not detail:
		return
	head.rotation.y = _look_yaw
	head.rotation.x = sin(_t * 0.8) * 0.03
	if riding:
		return
	if sitting:
		# Respira devagar e de vez em quando esfrega as mãos no fogo.
		pelvis.position.y = SEAT_Y + sin(_t * 1.1) * 0.006
		arms[0].rotation.x = 0.75 + sin(_t * 2.3) * 0.08 * maxf(0.0, sin(_t * 0.35))
		arms[1].rotation.x = 0.75 - sin(_t * 2.3) * 0.08 * maxf(0.0, sin(_t * 0.35))
		return
	for k in 2:
		var p := phase + (0.0 if k == 0 else PI)
		hips[k].rotation.x = sin(p) * 0.5 * _move
		knees[k].rotation.x = -maxf(0.0, sin(p + 1.3)) * 0.75 * _move
		arms[k].rotation.x = -sin(p) * 0.3 * _move
	pelvis.position.y = HIP_Y + (absf(sin(phase)) * 0.025 - 0.01) * _move
	pelvis.rotation.y = sin(phase) * 0.06 * _move
	pelvis.rotation.z = sin(_t * 0.6) * 0.015 * (1.0 - _move)


## Chamado pela mula: o cavaleiro balança junto com o passo dela.
func animate_riding(move: float, mule_phase: float, dt: float) -> void:
	_t += dt
	pelvis.position.y = HIP_Y + sin(mule_phase * 2.0 + 0.4) * 0.025 * move
	pelvis.rotation.x = sin(mule_phase * 2.0) * 0.04 * move
	_look_yaw = lerpf(_look_yaw, _look_target, clampf(dt * 3.0, 0.0, 1.0))
	head.rotation.y = _look_yaw
