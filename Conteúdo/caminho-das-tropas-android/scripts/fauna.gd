class_name Fauna
extends Node3D
## Aves dos Campos Gerais, com comportamento:
## - garça-branca: pesca parada na beira d'água; voa para outra margem quando
##   alguém chega perto;
## - curucaca: anda em bando no campo; levanta voo gritando "curucacá" e avisa
##   o campo inteiro;
## - quero-quero: casal com ninho no capim; grita quando alguém se aproxima e
##   dá rasantes (e bicadas) em quem chega perto demais do ninho.

signal revoada(kind: String, pos: Vector3)
signal aviso_ninho          # primeiro rasante do quero-quero (só passa raspando)
signal bicada               # o quero-quero acertou o jogador

const NOMES := {"garca": "Garça-branca", "curucaca": "Curucaca", "queroquero": "Quero-quero"}
const FLUSH := {"garca": 15.0, "curucaca": 19.0}
const NEST_ALERT := 32.0
const NEST_ATTACK := 13.0
const NEST_CALM := 21.0

var world: WorldGen
var player: Player
var birds: Array[Dictionary] = []
var nests: Array[Vector3] = []
var _shore: Array[Vector3] = []
var _campo: Array[Vector3] = []
var _sounds := {}
var _rng := RandomNumberGenerator.new()
var _t := 0.0


func build(w: WorldGen, p: Player, seed_value: int, avoid: Array[Vector3]) -> void:
	world = w
	player = p
	_rng.seed = seed_value
	_sounds = {
		"garca": Ambience.chamado("garca", Ambience.make_heron_call()),
		"curucaca": Ambience.chamado("curucaca", Ambience.make_curucaca_call()),
		"queroquero": Ambience.chamado("quero_quero", Ambience.make_queroquero_call()),
	}
	_find_spots(avoid)
	# Garças: espalhadas pelas beiras de lagoa e do riacho.
	var used: Array[Vector3] = []
	for s in _shore:
		if used.size() >= 9:
			break
		if _far_from(s, used, 32.0):
			used.append(s)
			_add_bird("garca", s, -1, Vector3.INF)
	# Curucacas: bandos de 3 no campo aberto.
	var flocks: Array[Vector3] = []
	for s in _campo:
		if flocks.size() >= 5:
			break
		if world.trail_dist_at(s.x, s.z) > 14.0 and _far_from(s, flocks, 220.0):
			flocks.append(s)
			for k in 3:
				var off := Vector3(_rng.randf_range(-3.5, 3.5), 0, _rng.randf_range(-3.5, 3.5))
				_add_bird("curucaca", _ground(s + off), flocks.size() - 1, Vector3.INF)
	# Quero-queros: casais com ninho no capim, perto do caminho.
	for s in _campo:
		if nests.size() >= 6:
			break
		var td := world.trail_dist_at(s.x, s.z)
		if td > 9.0 and td < 34.0 and _far_from(s, nests, 260.0) and _far_from(s, flocks, 40.0):
			nests.append(s)
			_add_nest(s)
			for k in 2:
				var a := _rng.randf() * TAU
				var bp := _ground(s + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(3.0, 6.0))
				_add_bird("queroquero", bp, nests.size() - 1, s)


# ---------------------------------------------------------------- lugares

func _find_spots(avoid: Array[Vector3]) -> void:
	var wl := world.water_level
	var step := 3.0
	var x := -WorldGen.HALF_X + 30.0
	while x < WorldGen.HALF_X - 30.0:
		var z := -WorldGen.HALF_Z + 60.0
		while z < WorldGen.HALF_Z - 60.0:
			var jx := x + _rng.randf_range(-2.0, 2.0)
			var jz := z + _rng.randf_range(-2.0, 2.0)
			var h := world.height_at(jx, jz)
			var td := world.trail_dist_at(jx, jz)
			var p := Vector3(jx, h, jz)
			if h > wl - 0.6 and h < wl + 0.1 and td > 9.0:
				_shore.append(p)
			elif fmod(absf(jx * 5.1 + jz * 2.3), 4.0) >= 1.0:
				pass
			elif h > wl + 0.8 and td > 7.0 and td < 95.0 and world.sample(world.forest, jx, jz) < 0.06 \
					and world.normal_at(jx, jz).y > 0.96 and world.path_dist_at(jx, jz) > 10.0 and _far_from(p, avoid, 45.0):
				_campo.append(p)
			z += step
		x += step
	_shuffle(_shore)
	_shuffle(_campo)


func _shuffle(a: Array[Vector3]) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var tmp := a[i]
		a[i] = a[j]
		a[j] = tmp


func _far_from(p: Vector3, list: Array[Vector3], d: float) -> bool:
	for q in list:
		if Vector2(p.x - q.x, p.z - q.z).length() < d:
			return false
	return true


func _ground(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z), p.z)


# ---------------------------------------------------------------- modelos

func _add_bird(kind: String, pos: Vector3, group: int, nest: Vector3) -> void:
	var m := _model(kind)
	var root: Node3D = m["root"]
	add_child(root)
	root.global_position = pos
	root.rotation.y = _rng.randf() * TAU
	var snd := AudioStreamPlayer3D.new()
	snd.bus = "Efeitos"
	snd.stream = _sounds[kind]
	snd.unit_size = 14.0 if kind == "curucaca" else 9.0
	snd.max_distance = 160.0 if kind == "curucaca" else 90.0
	snd.volume_db = 2.0 if kind == "curucaca" else -2.0
	root.add_child(snd)
	birds.append({
		"kind": kind, "n": root, "body": m["body"], "wl": m["wl"], "wr": m["wr"], "snd": snd,
		"group": group, "nest": nest, "state": "chao", "pos": pos, "yaw": root.rotation.y,
		"from": pos, "to": pos, "ft": 0.0, "fdur": 1.0, "fh": 6.0, "flap": _rng.randf() * TAU,
		"walk": Vector3.INF, "idle": _rng.randf_range(1.0, 6.0), "peck": 0.0, "call_cd": _rng.randf_range(0.0, 1.5),
		"warned": false, "orbit": _rng.randf() * TAU, "swoop": -1.0, "swoop_cd": _rng.randf_range(1.2, 2.4),
		"calm_t": 0.0, "sw_from": Vector3.ZERO, "sw_to": Vector3.ZERO,
	})
	_fold(birds[birds.size() - 1])


func _model(kind: String) -> Dictionary:
	# Modelo do Blender (art/modelos/bichos/<kind>.glb): corpo e asa (a direita;
	# a esquerda é a mesma espelhada). O jogo bate as asas em torno do ombro.
	var mod := Modelos.criar("bichos/" + kind)
	if mod != null:
		var d := _modelo_ave(mod)
		if not d.is_empty():
			return d
		mod.free()
	var b := MeshBuf.new()
	var wing := MeshBuf.new()
	var shoulder := Vector3.ZERO
	match kind:
		"garca":
			var white := Color(0.97, 0.97, 0.95)
			for sx in [-0.05, 0.05]:
				Props.tube(b, PackedVector3Array([Vector3(sx, 0, 0.02), Vector3(sx, 0.48, 0.04)]), 0.012, Color(0.08, 0.08, 0.07), 5)
			Props.ell(b, Vector3(0, 0.6, 0.06), Vector3(0.1, 0.11, 0.23), white, Basis(Vector3.RIGHT, 0.3))
			Props.ell(b, Vector3(0, 0.55, 0.3), Vector3(0.06, 0.04, 0.12), white.darkened(0.05), Basis(Vector3.RIGHT, 0.5))
			Props.tube(b, PackedVector3Array([Vector3(0, 0.64, -0.12), Vector3(0, 0.8, -0.09), Vector3(0, 0.9, -0.17), Vector3(0, 0.98, -0.16)]), 0.03, white, 6)
			Props.ell(b, Vector3(0, 1.0, -0.19), Vector3(0.035, 0.035, 0.05), white)
			Props.ell(b, Vector3(0, 0.995, -0.3), Vector3(0.012, 0.012, 0.085), Color(0.95, 0.78, 0.18))
			for sx in [-1.0, 1.0]:
				Props.ell(b, Vector3(sx * 0.028, 1.01, -0.21), Vector3(0.007, 0.007, 0.007), Color(0.9, 0.8, 0.2))
			Props.ell(wing, Vector3(0.3, 0, 0.06), Vector3(0.32, 0.02, 0.14), white)
			shoulder = Vector3(0.07, 0.66, 0.0)
		"curucaca":
			var grey := Color(0.48, 0.47, 0.42)
			var buff := Color(0.86, 0.7, 0.44)
			for sx in [-0.045, 0.045]:
				Props.tube(b, PackedVector3Array([Vector3(sx, 0, 0.02), Vector3(sx, 0.32, 0.03)]), 0.012, Color(0.78, 0.33, 0.28), 5)
			Props.ell(b, Vector3(0, 0.42, 0.05), Vector3(0.11, 0.12, 0.22), grey, Basis(Vector3.RIGHT, 0.25))
			Props.ell(b, Vector3(0, 0.36, 0.0), Vector3(0.09, 0.07, 0.14), Color(0.1, 0.1, 0.1))
			Props.ell(b, Vector3(0, 0.38, 0.3), Vector3(0.05, 0.03, 0.1), Color(0.12, 0.12, 0.12), Basis(Vector3.RIGHT, 0.4))
			Props.tube(b, PackedVector3Array([Vector3(0, 0.47, -0.1), Vector3(0, 0.58, -0.14), Vector3(0, 0.65, -0.13)]), 0.05, buff, 7)
			Props.ell(b, Vector3(0, 0.68, -0.15), Vector3(0.05, 0.05, 0.06), buff.darkened(0.1))
			Props.ell(b, Vector3(0, 0.675, -0.19), Vector3(0.035, 0.03, 0.03), Color(0.15, 0.13, 0.12))
			Props.tube(b, PackedVector3Array([Vector3(0, 0.68, -0.2), Vector3(0, 0.665, -0.3), Vector3(0, 0.61, -0.38)]), 0.012, Color(0.08, 0.08, 0.08), 5)
			for sx in [-1.0, 1.0]:
				Props.ell(b, Vector3(sx * 0.04, 0.69, -0.17), Vector3(0.008, 0.008, 0.008), Color(0.8, 0.2, 0.1))
			Props.ell(wing, Vector3(0.3, 0, 0.04), Vector3(0.31, 0.02, 0.15), grey.lightened(0.15))
			Props.ell(wing, Vector3(0.56, 0, 0.06), Vector3(0.12, 0.024, 0.12), Color(0.08, 0.08, 0.08))
			shoulder = Vector3(0.08, 0.47, 0.0)
		_:
			var brown := Color(0.56, 0.53, 0.46)
			for sx in [-0.03, 0.03]:
				Props.tube(b, PackedVector3Array([Vector3(sx, 0, 0.01), Vector3(sx, 0.16, 0.02)]), 0.008, Color(0.85, 0.45, 0.45), 5)
			Props.ell(b, Vector3(0, 0.22, 0.03), Vector3(0.07, 0.075, 0.14), brown, Basis(Vector3.RIGHT, 0.15))
			Props.ell(b, Vector3(0, 0.235, -0.07), Vector3(0.066, 0.06, 0.05), Color(0.05, 0.05, 0.05))
			Props.ell(b, Vector3(0, 0.18, 0.02), Vector3(0.06, 0.05, 0.1), Color(0.96, 0.96, 0.94))
			Props.ell(b, Vector3(0, 0.32, -0.09), Vector3(0.04, 0.042, 0.045), Color(0.6, 0.6, 0.58))
			Props.ell(b, Vector3(0, 0.3, -0.125), Vector3(0.028, 0.038, 0.02), Color(0.05, 0.05, 0.05))
			Props.tube(b, PackedVector3Array([Vector3(0, 0.35, -0.08), Vector3(0, 0.385, -0.02), Vector3(0, 0.39, 0.04)]), 0.006, Color(0.05, 0.05, 0.05), 4)
			Props.ell(b, Vector3(0, 0.318, -0.145), Vector3(0.01, 0.01, 0.03), Color(0.85, 0.5, 0.5))
			for sx in [-1.0, 1.0]:
				Props.ell(b, Vector3(sx * 0.035, 0.33, -0.11), Vector3(0.008, 0.008, 0.008), Color(0.85, 0.1, 0.08))
			Props.ell(wing, Vector3(0.17, 0, 0.03), Vector3(0.18, 0.014, 0.075), brown.lightened(0.1))
			Props.ell(wing, Vector3(0.14, 0.005, 0.07), Vector3(0.12, 0.012, 0.03), Color(0.95, 0.95, 0.93))
			Props.ell(wing, Vector3(0.32, 0, 0.04), Vector3(0.06, 0.016, 0.06), Color(0.06, 0.06, 0.06))
			shoulder = Vector3(0.055, 0.25, 0.0)
	var root := Node3D.new()
	root.name = "Ave_" + kind
	var body := MeshInstance3D.new()
	body.mesh = b.to_mesh(Props.vc_mat())
	root.add_child(body)
	var wing_mesh := wing.to_mesh(Props.vc_mat())
	var pivots: Array[Node3D] = []
	for sx in [1.0, -1.0]:
		var pv := Node3D.new()
		pv.position = Vector3(shoulder.x * sx, shoulder.y, shoulder.z)
		var wm := MeshInstance3D.new()
		wm.mesh = wing_mesh
		wm.scale = Vector3(sx, 1, 1)
		pv.add_child(wm)
		root.add_child(pv)
		pivots.append(pv)
	for c in root.get_children():
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).visibility_range_end = 260.0
	var scl := 1.2 if kind == "queroquero" else 1.0
	root.scale = Vector3.ONE * scl
	return {"root": root, "body": body, "wl": pivots[1], "wr": pivots[0]}


## Monta a ave com o modelo do Blender: o corpo fica na raiz, as asas em dois
## pivôs no ombro (o direito é a peça do modelo, o esquerdo é a mesma espelhada).
func _modelo_ave(mod: Node3D) -> Dictionary:
	var corpo := mod.find_child("corpo", true, false) as Node3D
	var asa := mod.find_child("asa", true, false) as Node3D
	if corpo == null or asa == null:
		return {}
	var cbox := Modelos.caixa_da_peca(mod, "corpo")
	var abox := Modelos.caixa_da_peca(mod, "asa")
	var axf := Modelos.transformo(mod, "asa")
	# O pivô fica na borda do corpo, na altura da asa.
	var ombro := Vector3(cbox.end.x - 0.02, (abox.position.y + abox.end.y) * 0.5, (abox.position.z + abox.end.z) * 0.5)
	var dx := axf.origin.x - ombro.x
	# O corpo sobe para a raiz.
	var cx := Modelos.transformo(mod, "corpo")
	corpo.owner = null
	(corpo.get_parent() as Node3D).remove_child(corpo)
	mod.add_child(corpo)
	corpo.transform = cx
	var mesh := (asa as MeshInstance3D).mesh
	asa.owner = null
	# Asa direita.
	var wr := Node3D.new()
	wr.position = ombro
	mod.add_child(wr)
	var wmr := MeshInstance3D.new()
	wmr.mesh = mesh
	wmr.transform = Transform3D(Basis(), Vector3(dx, 0, 0))
	wr.add_child(wmr)
	# Asa esquerda: a mesma, espelhada.
	var wl := Node3D.new()
	wl.position = Vector3(-ombro.x, ombro.y, ombro.z)
	mod.add_child(wl)
	var wml := MeshInstance3D.new()
	wml.mesh = mesh
	wml.transform = Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)), Vector3(-dx, 0, 0))
	wl.add_child(wml)
	# A asa do modelo some (a do jogo é a de cima).
	(asa.get_parent() as Node3D).remove_child(asa)
	asa.queue_free()
	for node: Node in mod.find_children("*", "GeometryInstance3D", true, false):
		(node as GeometryInstance3D).visibility_range_end = 260.0
	return {"root": mod, "body": corpo, "wl": wl, "wr": wr}


func _add_nest(p: Vector3) -> void:
	# Modelo do Blender (art/modelos/bichos/ninho.glb), se existir.
	var mod := Modelos.criar("bichos/ninho")
	if mod != null:
		mod.name = "Ninho"
		add_child(mod)
		mod.global_position = p
		for node: Node in mod.find_children("*", "GeometryInstance3D", true, false):
			(node as GeometryInstance3D).visibility_range_end = 40.0
		return
	var b := MeshBuf.new()
	Props.ell(b, Vector3(0, 0.01, 0), Vector3(0.22, 0.03, 0.22), Color(0.42, 0.36, 0.22))
	for k in 3:
		var a := TAU * k / 3.0
		Props.ell(b, Vector3(cos(a) * 0.055, 0.045, sin(a) * 0.055), Vector3(0.03, 0.028, 0.042), Color(0.55, 0.52, 0.3), Basis(Vector3.UP, a))
		for d in 3:
			Props.ell(b, Vector3(cos(a) * 0.055 + (d - 1) * 0.012, 0.07, sin(a) * 0.055 + (d % 2) * 0.01), Vector3(0.006, 0.004, 0.006), Color(0.12, 0.1, 0.06))
	var mi := MeshInstance3D.new()
	mi.name = "Ninho"
	mi.mesh = b.to_mesh(Props.vc_mat())
	mi.visibility_range_end = 40.0
	add_child(mi)
	mi.global_position = p


# ---------------------------------------------------------------- comportamento

func _process(dt: float) -> void:
	if player == null:
		return
	_t += dt
	var pp := player.global_position
	var noise := player.noise_mult()
	var flushed_groups := {}
	for b in birds:
		var n: Node3D = b["n"]
		var pos: Vector3 = n.global_position
		var d := Vector2(pos.x - pp.x, pos.z - pp.z).length()
		var st: String = b["state"]
		b["call_cd"] = float(b["call_cd"]) - dt
		if st == "chao" and d > 170.0:
			continue
		match str(b["kind"]):
			"garca":
				if st == "chao" and d < FLUSH["garca"] * noise:
					_take_off(b, _pick_shore(pos, pp), 7.0)
			"curucaca":
				if st == "chao" and d < FLUSH["curucaca"] * noise:
					flushed_groups[b["group"]] = pos
			"queroquero":
				_nest_logic(b, pp, dt)
		st = b["state"]
		if st == "chao" or st == "alerta":
			_ground_anim(b, dt, pp)
		elif st == "voo":
			_fly(b, dt)
		elif st == "ataque":
			_attack(b, dt, pp)
	# O bando de curucacas levanta voo junto, gritando.
	for g: int in flushed_groups:
		var gp: Vector3 = flushed_groups[g]
		var target := _pick_campo(gp, pp)
		var first := true
		for b in birds:
			if b["kind"] == "curucaca" and int(b["group"]) == g and b["state"] == "chao":
				var off := Vector3(_rng.randf_range(-4.0, 4.0), 0, _rng.randf_range(-4.0, 4.0))
				_take_off(b, _ground(target + off), _rng.randf_range(9.0, 13.0), first)
				first = false
		revoada.emit("curucaca", gp)


func _take_off(b: Dictionary, to: Vector3, height: float, call: bool = true) -> void:
	var n: Node3D = b["n"]
	b["state"] = "voo"
	b["from"] = n.global_position
	b["to"] = to
	b["ft"] = 0.0
	var dist := Vector2(to.x - n.global_position.x, to.z - n.global_position.z).length()
	b["fdur"] = maxf(dist / 12.0, 1.5)
	b["fh"] = height
	if call:
		(b["snd"] as AudioStreamPlayer3D).pitch_scale = _rng.randf_range(0.94, 1.06)
		(b["snd"] as AudioStreamPlayer3D).play()
	if b["kind"] == "garca":
		revoada.emit("garca", n.global_position)


func _fly(b: Dictionary, dt: float) -> void:
	var n: Node3D = b["n"]
	var ft := minf(float(b["ft"]) + dt / float(b["fdur"]), 1.0)
	b["ft"] = ft
	var from: Vector3 = b["from"]
	var to: Vector3 = b["to"]
	# Sobe rápido, plana e desce devagar.
	var lift := sin(PI * pow(ft, 0.8))
	var p := from.lerp(to, smoothstep(0.0, 1.0, ft)) + Vector3.UP * float(b["fh"]) * lift
	var dir := to - from
	dir.y = 0.0
	if dir.length() > 0.1:
		n.rotation.y = lerp_angle(n.rotation.y, atan2(-dir.x, -dir.z), clampf(dt * 5.0, 0.0, 1.0))
	n.global_position = p
	_flap(b, dt, 1.0 if ft < 0.85 else 0.4)
	if ft >= 1.0:
		b["state"] = "chao"
		b["idle"] = _rng.randf_range(2.0, 5.0)
		b["walk"] = Vector3.INF
		_fold(b)


func _flap(b: Dictionary, dt: float, strength: float) -> void:
	var speed := 9.0 if b["kind"] != "queroquero" else 13.0
	b["flap"] = float(b["flap"]) + dt * speed
	var a := sin(float(b["flap"])) * 0.75 * strength + 0.15
	var wl: Node3D = b["wl"]
	var wr: Node3D = b["wr"]
	wr.rotation = Vector3(0, 0, a)
	wl.rotation = Vector3(0, 0, -a)
	(b["body"] as Node3D).rotation.x = 0.0


func _fold(b: Dictionary) -> void:
	var wl: Node3D = b["wl"]
	var wr: Node3D = b["wr"]
	# Asas dobradas junto ao corpo, apontando para trás.
	wr.rotation = Vector3(0, -1.45, -0.15)
	wl.rotation = Vector3(0, 1.45, 0.15)


## No chão: bica, anda um pouco, olha em volta.
func _ground_anim(b: Dictionary, dt: float, pp: Vector3) -> void:
	var n: Node3D = b["n"]
	var body: Node3D = b["body"]
	if (b["wr"] as Node3D).rotation.y > -1.0:
		_fold(b)
	if b["state"] == "alerta":
		var to := pp - n.global_position
		n.rotation.y = lerp_angle(n.rotation.y, atan2(-to.x, -to.z), clampf(dt * 4.0, 0.0, 1.0))
		body.rotation.x = 0.0
		return
	var walk: Vector3 = b["walk"]
	if walk != Vector3.INF:
		var to := walk - n.global_position
		to.y = 0.0
		var spd := 0.35 if b["kind"] == "garca" else 0.6
		if to.length() < 0.2:
			b["walk"] = Vector3.INF
		else:
			var step := to.normalized() * minf(spd * dt, to.length())
			var np := n.global_position + step
			np.y = world.height_at(np.x, np.z)
			n.global_position = np
			n.rotation.y = lerp_angle(n.rotation.y, atan2(-to.x, -to.z), clampf(dt * 3.0, 0.0, 1.0))
			body.rotation.x = sin(_t * 7.0) * 0.03
		return
	b["peck"] = maxf(float(b["peck"]) - dt, 0.0)
	body.rotation.x = -sin(float(b["peck"]) * PI / 0.6) * 0.45 if float(b["peck"]) > 0.0 else 0.0
	b["idle"] = float(b["idle"]) - dt
	if float(b["idle"]) <= 0.0:
		b["idle"] = _rng.randf_range(2.0, 6.0)
		if _rng.randf() < 0.5:
			b["peck"] = 0.6
		else:
			var home: Vector3 = b["nest"] if b["nest"] != Vector3.INF else n.global_position
			var r := 1.5 if b["kind"] == "garca" else 3.0
			var cand := home + Vector3(_rng.randf_range(-r, r), 0, _rng.randf_range(-r, r))
			var ch := world.height_at(cand.x, cand.z)
			var wl := world.water_level
			# Garça só anda no raso; as outras, só no seco.
			if (b["kind"] == "garca" and ch > wl - 0.6 and ch < wl + 0.3) or (b["kind"] != "garca" and ch > wl + 0.2):
				b["walk"] = cand


func _pick_shore(from: Vector3, pp: Vector3) -> Vector3:
	var best := from
	var best_s := -INF
	for k in 30:
		var s: Vector3 = _shore[_rng.randi() % _shore.size()]
		var d := s.distance_to(from)
		if d < 50.0 or d > 180.0:
			continue
		var score := s.distance_to(pp) - absf(d - 120.0) * 0.3
		if score > best_s:
			best_s = score
			best = s
	return best


func _pick_campo(from: Vector3, pp: Vector3) -> Vector3:
	var best := from
	var best_s := -INF
	for k in 30:
		var s: Vector3 = _campo[_rng.randi() % _campo.size()]
		var d := s.distance_to(from)
		if d < 60.0 or d > 200.0:
			continue
		var score := s.distance_to(pp) + _rng.randf() * 30.0
		if score > best_s:
			best_s = score
			best = s
	return best


# ---------------------------------------------------------------- quero-quero

func _nest_logic(b: Dictionary, pp: Vector3, dt: float) -> void:
	var nest: Vector3 = b["nest"]
	var dn := Vector2(nest.x - pp.x, nest.z - pp.z).length()
	var st: String = b["state"]
	var riding_or_noise := player.noise_mult()
	if st == "chao" or st == "alerta":
		if dn < NEST_ATTACK * minf(riding_or_noise, 1.2):
			b["state"] = "ataque"
			b["swoop"] = -1.0
			b["swoop_cd"] = _rng.randf_range(0.8, 2.0)
			b["orbit"] = atan2(b["n"].global_position.z - pp.z, b["n"].global_position.x - pp.x)
			_call(b)
		elif dn < NEST_ALERT:
			b["state"] = "alerta"
			if float(b["call_cd"]) <= 0.0:
				_call(b)
				b["call_cd"] = _rng.randf_range(1.4, 2.4)
		else:
			b["state"] = "chao"
	elif st == "ataque":
		if dn > NEST_CALM:
			b["calm_t"] = float(b["calm_t"]) + dt
			if float(b["calm_t"]) > 1.5 and float(b["swoop"]) < 0.0:
				var a := _rng.randf() * TAU
				_take_off(b, _ground(nest + Vector3(cos(a), 0, sin(a)) * 4.0), 2.5, false)
				b["calm_t"] = 0.0
				b["warned"] = false
		else:
			b["calm_t"] = 0.0


func _call(b: Dictionary) -> void:
	var s: AudioStreamPlayer3D = b["snd"]
	s.pitch_scale = _rng.randf_range(0.95, 1.08)
	s.play()


## Voa em círculo sobre o jogador e dá rasantes; o primeiro só passa raspando.
func _attack(b: Dictionary, dt: float, pp: Vector3) -> void:
	var n: Node3D = b["n"]
	var head := pp + Vector3(0, 1.7 if not player.riding else 2.5, 0)
	_flap(b, dt, 1.0)
	var sw := float(b["swoop"])
	if sw < 0.0:
		b["orbit"] = float(b["orbit"]) + dt * 1.5
		var a := float(b["orbit"])
		var target := pp + Vector3(cos(a) * 7.0, 5.0, sin(a) * 7.0)
		var gp := n.global_position.lerp(target, clampf(dt * 2.5, 0.0, 1.0))
		var mv := target - n.global_position
		n.rotation.y = atan2(-mv.x, -mv.z)
		n.global_position = gp
		b["swoop_cd"] = float(b["swoop_cd"]) - dt
		if float(b["swoop_cd"]) <= 0.0:
			b["swoop"] = 0.0
			b["sw_from"] = n.global_position
			var across := head - n.global_position
			across.y = 0.0
			b["sw_to"] = head + across.normalized() * 7.0 + Vector3(0, 3.0, 0)
			_call(b)
		return
	sw += dt / 0.9
	b["swoop"] = sw
	var from: Vector3 = b["sw_from"]
	var to: Vector3 = b["sw_to"]
	var aim := head + Vector3(0, 0.55 if not bool(b["warned"]) else 0.0, 0)
	# Curva de Bézier: do alto, passando na cabeça do jogador, subindo do outro lado.
	var u := minf(sw, 1.0)
	var ctrl := aim * 2.0 - (from + to) * 0.5   # faz a curva passar em `aim` no meio
	var p := from * (1.0 - u) * (1.0 - u) + ctrl * 2.0 * u * (1.0 - u) + to * u * u
	var mv := p - n.global_position
	if mv.length() > 0.01:
		n.rotation.y = atan2(-mv.x, -mv.z)
	n.global_position = p
	if sw >= 0.5 and float(b.get("hit_checked", 0.0)) < 0.5:
		b["hit_checked"] = 1.0
		var nest: Vector3 = b["nest"]
		var dn := Vector2(nest.x - pp.x, nest.z - pp.z).length()
		if dn < NEST_CALM:
			if not bool(b["warned"]):
				b["warned"] = true
				aviso_ninho.emit()
			else:
				bicada.emit()
	if sw >= 1.0:
		b["swoop"] = -1.0
		b["hit_checked"] = 0.0
		b["orbit"] = atan2(n.global_position.z - pp.z, n.global_position.x - pp.x)
		b["swoop_cd"] = _rng.randf_range(2.2, 3.4)


# ---------------------------------------------------------------- para o jogo

## Aves que dá para observar (cabeça de cada uma, para o olhar do jogador).
func observables() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for b in birds:
		var n: Node3D = b["n"]
		var h := 0.95 if b["kind"] == "garca" else (0.6 if b["kind"] == "curucaca" else 0.3)
		out.append({"kind": b["kind"], "pos": n.global_position + Vector3(0, h * 0.75, 0)})
	return out


func count(kind: String, state: String = "") -> int:
	var c := 0
	for b in birds:
		if b["kind"] == kind and (state == "" or b["state"] == state):
			c += 1
	return c
