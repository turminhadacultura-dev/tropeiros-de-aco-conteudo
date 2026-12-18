class_name Mule
extends Rig
## Mula montada por peças, com passo de quatro tempos procedural.
## Tipos: "madrinha" (guia da tropa, com cincerro), "carga" (cangalha com
## balaios, barril ou fardos) e "sela" (leva um tropeiro montado).

const STRIDE := 1.7
const HIP_Y := 0.95

const COATS := [Color(0.36, 0.25, 0.17), Color(0.27, 0.2, 0.15), Color(0.46, 0.37, 0.28), Color(0.21, 0.17, 0.15), Color(0.4, 0.3, 0.22)]

var kind := "carga"
## Modelo próprio no lugar do mula.glb (o do chefão: "personagens/mula_blindada"). Ponha ANTES do `build`.
## Com ele, vale a sela do modelo (a de código não é montada) e as cores do Blender.
var modelo_proprio := ""
var body: Node3D
var legs: Array[Node3D] = []
var knees: Array[Node3D] = []
var neck: Node3D
var head: Node3D
var tail: Node3D
var saddle_xf := Transform3D()
var rider: Node3D
var hoof_player: AudioStreamPlayer3D
var bell_player: AudioStreamPlayer3D
var _t := 0.0
var _move := 0.0
var _rng := RandomNumberGenerator.new()

const NECK_TILT := -0.75
const HEAD_TILT := -1.35


func build(p_kind: String, seed_value: int, sounds: Dictionary) -> void:
	kind = p_kind
	_rng.seed = seed_value
	var coat: Color = COATS[_rng.randi() % COATS.size()]
	var dark := coat.darkened(0.45)
	var muzzle := coat.lightened(0.25)
	var I := Transform3D()

	body = piv(self, I, I)

	# Tronco
	part(body, I, capsule(0.41, 1.6, coat), Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.08, 0)), Vector3(0.85, 1, 1))
	part(body, I, sphere(0.39, 0.74, coat), Transform3D(Basis(), Vector3(0, 1.1, -0.52)), Vector3(0.88, 1, 1))
	part(body, I, sphere(0.41, 0.78, coat), Transform3D(Basis(), Vector3(0, 1.12, 0.55)), Vector3(0.9, 1, 1))

	# Pernas: 0 = dianteira esq., 1 = dianteira dir., 2 = traseira esq., 3 = traseira dir.
	var hips := [Vector3(-0.19, HIP_Y, -0.52), Vector3(0.19, HIP_Y, -0.52), Vector3(-0.19, HIP_Y, 0.55), Vector3(0.19, HIP_Y, 0.55)]
	for k in 4:
		var h: Vector3 = hips[k]
		var hip_xf := Transform3D(Basis(), h)
		var hip := piv(body, I, hip_xf)
		var upper_r := 0.11 if k < 2 else 0.13
		part(hip, hip_xf, capsule(upper_r, 0.6, coat), Transform3D(Basis(), h + Vector3(0, -0.18, 0)), Vector3(0.85, 1, 1.15))
		var knee_xf := Transform3D(Basis(), h + Vector3(0, -0.47, 0))
		var knee := piv(hip, hip_xf, knee_xf)
		part(knee, knee_xf, capsule(0.065, 0.5, coat.darkened(0.15)), Transform3D(Basis(), h + Vector3(0, -0.68, 0)))
		part(knee, knee_xf, cyl(0.065, 0.08, 0.1, Color(0.1, 0.08, 0.07), 8), Transform3D(Basis(), h + Vector3(0, -0.9, -0.01)))
		legs.append(hip)
		knees.append(knee)

	# Pescoço e cabeça
	var neck_base := Vector3(0, 1.22, -0.72)
	var neck_xf := Transform3D(Basis(Vector3.RIGHT, NECK_TILT), neck_base)
	neck = piv(body, I, neck_xf)
	var neck_dir := neck_xf.basis.y
	part(neck, neck_xf, capsule(0.15, 0.85, coat), Rig.along(neck_base + neck_dir * 0.33, neck_dir), Vector3(0.85, 1, 1.1))
	part(neck, neck_xf, box(Vector3(0.05, 0.62, 0.07), dark), Transform3D(neck_xf.basis, neck_base + neck_dir * 0.36 + neck_xf.basis.z * 0.13))
	var head_base := neck_base + neck_dir * 0.7
	var head_xf := Transform3D(Basis(Vector3.RIGHT, NECK_TILT + HEAD_TILT), head_base)
	head = piv(neck, neck_xf, head_xf)
	var hd := head_xf.basis.y            # direção do focinho
	var hup := head_xf.basis.z           # "topo" da cabeça
	part(head, head_xf, capsule(0.14, 0.62, coat), Rig.along(head_base + hd * 0.22, hd), Vector3(0.85, 1, 1))
	part(head, head_xf, sphere(0.12, 0.22, muzzle), Transform3D(Basis(), head_base + hd * 0.46))
	for s in [-1.0, 1.0]:
		var eye := head_base + hd * 0.08 + hup * 0.07 + Vector3(s * 0.12, 0, 0)
		part(head, head_xf, sphere(0.028, 0.056, Color(0.03, 0.02, 0.02), 8), Transform3D(Basis(), eye))
		# Orelhas compridas de mula.
		var ear_base := head_base - hd * 0.04 + hup * 0.08 + Vector3(s * 0.09, 0, 0)
		var ear_dir := Vector3(s * 0.75, 0.85, 0.15)
		part(head, head_xf, cyl(0.015, 0.065, 0.36, coat.darkened(0.1), 6), Rig.along(ear_base + ear_dir.normalized() * 0.18, ear_dir), Vector3(1, 1, 0.55))
	# Cabresto
	part(head, head_xf, cyl(0.15, 0.15, 0.035, Color(0.25, 0.12, 0.06), 10), Rig.along(head_base + hd * 0.32, hd))

	# Cauda
	var tail_base := Vector3(0, 1.22, 0.86)
	var tail_xf := Transform3D(Basis(), tail_base)
	tail = piv(body, I, tail_xf)
	var td := Vector3(0, -0.92, 0.38)
	part(tail, tail_xf, cyl(0.05, 0.035, 0.4, coat, 6), Rig.along(tail_base + td.normalized() * 0.2, td))
	part(tail, tail_xf, cyl(0.04, 0.11, 0.45, dark, 7), Rig.along(tail_base + td.normalized() * 0.58, td))

	# Modelo do Blender (art/modelos/personagens/mula.glb, em peças por junta): troca as peças simples
	# acima pelas do modelo, presas nas mesmas juntas (o passo continua o mesmo).
	var juntas := [["corpo", body, I], ["pescoco", neck, neck_xf], ["cabeca", head, head_xf], ["cauda", tail, tail_xf]]
	var nomes := ["de", "dd", "te", "td"]
	for k in 4:
		juntas.append(["perna_" + nomes[k], legs[k], Transform3D(Basis(), hips[k])])
		juntas.append(["canela_" + nomes[k], knees[k], Transform3D(Basis(), (hips[k] as Vector3) + Vector3(0, -0.47, 0))])
	var blanket_col: Color = [Color(0.55, 0.14, 0.1), Color(0.18, 0.25, 0.45), Color(0.5, 0.4, 0.2), Color(0.3, 0.35, 0.18)][_rng.randi() % 4]
	# A mula de carga tem modelo próprio (mula_carga: a mesma mula com manta, cangalha, bruacas e fardo).
	var modelo := "personagens/mula"
	if kind != "madrinha" and kind != "sela" and Modelos.tem("personagens/mula_carga"):
		modelo = "personagens/mula_carga"
	# O chefão (a mula blindada do Zé Espora) tem o modelo dele, com as cores e a sela do Blender.
	var com_proprio := modelo_proprio != "" and _usar_modelo(modelo_proprio, juntas, {})
	var com_carga := not com_proprio and modelo == "personagens/mula_carga" 			and _usar_modelo(modelo, juntas, {"pelo_escuro": dark, "pelo": coat, "focinho": muzzle, "manta": blanket_col})
	if not com_carga and not com_proprio:
		_usar_modelo("personagens/mula", juntas, {"pelo_escuro": dark, "pelo": coat, "focinho": muzzle})

	# Arreios e carga
	if not com_carga and not com_proprio:
		part(body, I, box(Vector3(0.86, 0.05, 0.85), blanket_col), Transform3D(Basis(), Vector3(0, 1.47, 0.0)))
	match kind:
		"madrinha":
			part(body, I, box(Vector3(0.5, 0.12, 0.55), Color(0.28, 0.16, 0.08)), Transform3D(Basis(), Vector3(0, 1.54, 0)))
			# Peiteira com cincerro.
			part(neck, neck_xf, cyl(0.2, 0.2, 0.05, Color(0.25, 0.12, 0.06)), Rig.along(neck_base + neck_dir * 0.12, neck_dir))
			part(neck, neck_xf, cyl(0.03, 0.07, 0.13, Color(0.75, 0.6, 0.3), 8), Transform3D(Basis(), neck_base + neck_dir * 0.1 + Vector3(0, -0.25, -0.12)))
			for s in [-1.0, 1.0]:
				part(head, head_xf, sphere(0.04, 0.08, Color(0.85, 0.2, 0.15), 6), Transform3D(Basis(), head_base + hup * 0.17 + Vector3(s * 0.05, 0, 0)))
		"sela":
			if not com_proprio:
				part(body, I, box(Vector3(0.48, 0.14, 0.62), Color(0.3, 0.17, 0.08)), Transform3D(Basis(), Vector3(0, 1.54, 0.02)))
				part(body, I, box(Vector3(0.12, 0.16, 0.1), Color(0.3, 0.17, 0.08)), Transform3D(Basis(), Vector3(0, 1.64, -0.26)))
			saddle_xf = Transform3D(Basis(), Vector3(0, 1.6, 0.05))
		_:
			if not com_carga:
				_build_load()

	hoof_player = AudioStreamPlayer3D.new()

	hoof_player.bus = "Efeitos"
	hoof_player.unit_size = 3.0
	hoof_player.max_distance = 28.0
	hoof_player.volume_db = -10.0
	add_child(hoof_player)
	if kind == "madrinha":
		bell_player = AudioStreamPlayer3D.new()
		bell_player.bus = "Efeitos"
		bell_player.stream = sounds["bell"]
		bell_player.unit_size = 6.0
		bell_player.max_distance = 70.0
		bell_player.volume_db = -6.0
		bell_player.position = Vector3(0, 1.0, -0.9)
		add_child(bell_player)
	_sounds = sounds


var _sounds: Dictionary = {}


func _build_load() -> void:
	var I := Transform3D()
	var wood := Color(0.32, 0.22, 0.13)
	# Cangalha (armação de madeira em X sobre o lombo).
	for z in [-0.25, 0.25]:
		for s in [-1.0, 1.0]:
			part(body, I, box(Vector3(0.05, 0.5, 0.05), wood), Transform3D(Basis(Vector3.FORWARD, s * 0.5), Vector3(s * 0.1, 1.64, z)))
	var variant := _rng.randi() % 3
	for s in [-1.0, 1.0]:
		if variant == 0:
			# Balaios de taquara.
			part(body, I, cyl(0.24, 0.2, 0.48, Color(0.6, 0.47, 0.27), 10), Transform3D(Basis(), Vector3(s * 0.56, 1.18, 0)))
			part(body, I, cyl(0.25, 0.25, 0.04, Color(0.45, 0.33, 0.18), 10), Transform3D(Basis(), Vector3(s * 0.56, 1.42, 0)))
		elif variant == 1:
			# Bruacas de couro.
			part(body, I, box(Vector3(0.26, 0.5, 0.6), Color(0.38, 0.22, 0.12)), Transform3D(Basis(Vector3.FORWARD, s * -0.12), Vector3(s * 0.54, 1.2, 0)))
		else:
			# Barris.
			part(body, I, cyl(0.2, 0.2, 0.6, Color(0.42, 0.28, 0.15), 10), Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(s * 0.54, 1.22, 0)))
			for z in [-0.2, 0.2]:
				part(body, I, cyl(0.205, 0.205, 0.035, Color(0.2, 0.2, 0.2), 10), Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(s * 0.54, 1.22, z)))
	# Carga por cima: fardo de couro ou caixote.
	if _rng.randf() < 0.5:
		part(body, I, capsule(0.17, 0.75, Color(0.55, 0.5, 0.4)), Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0, 1.76, 0)))
	else:
		part(body, I, box(Vector3(0.45, 0.3, 0.4), Color(0.4, 0.29, 0.17)), Transform3D(Basis(Vector3.UP, 0.1), Vector3(0, 1.8, 0)))
	# Cordas.
	part(body, I, box(Vector3(1.1, 0.025, 0.03), Color(0.5, 0.42, 0.3)), Transform3D(Basis(), Vector3(0, 1.53, 0.12)))


## Peças do modelo: nome da peça -> [malha, transformação no espaço do corpo]. Lido uma vez só.
static var _pecas := {}


static func _ler_modelo(nome: String) -> Dictionary:
	if _pecas.has(nome):
		return _pecas[nome]
	var pecas := {}
	_pecas[nome] = pecas
	var raiz := Modelos.criar(nome)
	if raiz == null:
		return pecas
	for node: Node in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var xf := Transform3D()
		var n: Node = mi
		while n != null and n != raiz:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		pecas[String(mi.name).to_lower()] = [mi.mesh, xf]
	raiz.free()
	return pecas


## juntas: [nome da peça, nó da junta, transformação da junta no espaço do corpo]. Devolve se usou o modelo.
func _usar_modelo(nome_modelo: String, juntas: Array, cores: Dictionary) -> bool:
	var pecas := _ler_modelo(nome_modelo)
	if pecas.is_empty():
		return false
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		node.free()
	for j in juntas:
		var peca: Variant = pecas.get(j[0])
		if peca == null:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = peca[0]
		mi.transform = (j[2] as Transform3D).affine_inverse() * (peca[1] as Transform3D)
		(j[1] as Node3D).add_child(mi)
		var mesh: Mesh = peca[0]
		for s in mesh.get_surface_count():
			var m0 := mesh.surface_get_material(s)
			var nome := m0.resource_name.to_lower() if m0 else ""
			for chave: String in cores:
				if nome.begins_with(chave):
					mi.set_surface_override_material(s, Rig.mat(cores[chave], 0.8))
					break
	return true


func attach_rider(r: Node3D) -> void:
	rider = r
	body.add_child(r)
	r.transform = saddle_xf * Transform3D(Basis(), Vector3(0, -Tropeiro.HIP_Y, 0))


## dist: quanto andou neste quadro; detail: false quando longe (só posição).
func animate(dist: float, dt: float, detail: bool) -> void:
	_t += dt
	var moving := clampf(dist / maxf(dt, 0.0001) / 1.2, 0.0, 1.0)
	_move = lerpf(_move, moving, clampf(dt * 4.0, 0.0, 1.0))
	var step := advance(dist, STRIDE)
	if step and _move > 0.3 and detail:
		_play_hoof()
		if bell_player and _quarter % 2 == 0:
			bell_player.pitch_scale = _rng.randf_range(0.96, 1.04)
			bell_player.play()
	if rider and rider.has_method("animate_riding"):
		rider.call("animate_riding", _move, phase, dt)
	if not detail:
		return
	# Passo lateral de quatro tempos: TE, DE, TD, DD.
	var offs := [PI * 0.5, PI * 1.5, 0.0, PI]
	for k in 4:
		var p: float = phase + offs[k]
		var swing := sin(p) * 0.36 * _move
		var lift := maxf(0.0, cos(p)) * _move
		legs[k].rotation.x = swing
		knees[k].rotation.x = -lift * (0.75 if k < 2 else 0.45)
	body.position.y = (sin(phase * 2.0) * 0.025 - 0.01) * _move
	body.rotation.z = sin(phase) * 0.015 * _move
	var idle := sin(_t * 0.7) * 0.06 * (1.0 - _move)
	neck.rotation.x = NECK_TILT + sin(phase * 2.0 + 0.6) * 0.06 * _move + idle
	head.rotation.x = HEAD_TILT + sin(phase * 2.0 + 1.2) * 0.05 * _move
	tail.rotation.z = sin(_t * 1.3) * 0.25 + sin(_t * 3.1) * 0.08
	tail.rotation.x = 0.1 + sin(phase) * 0.06 * _move


func _play_hoof() -> void:
	var list: Array = _sounds.get("hooves", [])
	if list.is_empty():
		return
	hoof_player.stream = list[_rng.randi() % list.size()]
	hoof_player.pitch_scale = _rng.randf_range(0.55, 0.7)
	hoof_player.play()
