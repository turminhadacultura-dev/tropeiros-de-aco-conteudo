class_name Perigos
extends Node3D
## Perigos do caminho:
## - jararacas enroladas no capim e na mata (avisam com um chiado; quem chega
##   perto demais leva um bote);
## - casas de marimbondo penduradas em galhos secos (perto delas, o enxame ataca
##   e persegue; correndo ou pulando na água dá para escapar);
## - vigias do bando do Corvo rondando as tocas ainda não achadas (se virem o
##   jogador por tempo bastante, ele é pego e levado de volta para a estrada;
##   agachado [C], longe da luz da lanterna e atrás das árvores, ele passa);
## - salteadores do Corvo na beira da estrada, a partir do vau do Iapó (quem
##   eles pegam leva um tombo e volta um pedaço da estrada);
## - onças-pintadas na mata fechada: de dia dormem e fogem de gente; de noite
##   esturram e vêm por trás. Quem se vira e as encara (de lanterna acesa vê de
##   longe) as faz desistir; de costas, leva o bote.

signal ferido(dano: int, causa: String)
signal pego(site: int)
signal vigia_desconfiou
signal assaltado(site: int)
signal onca_espreita
signal onca_fugiu

const SNAKE_WARN := 6.0
const SNAKE_BITE := 1.7
const NEST_TRIGGER := 3.6
const SWARM_SPEED := 6.2
const SWARM_GIVE_UP := 30.0
const VIGIA_FOV := 0.6          # cosseno do meio-ângulo de visão (~53°)
const VIGIA_RANGE_DAY := 19.0
const VIGIA_RANGE_NIGHT := 9.0
const ONCA_STALK := 30.0        # distância em que a onça começa a seguir
const ONCA_BOTE := 3.2
const ONCA_GAZE := 1.2          # s encarando para ela desistir

var world: WorldGen
var player: Player
var day: DayCycle
var vegetation: Vegetation
var enabled := true
var cobras: Array[Dictionary] = []
var ninhos: Array[Dictionary] = []
var ruido_passos := 1.0
var vigias: Array[Dictionary] = []
var oncas: Array[Dictionary] = []
## Maior desconfiança entre os vigias (0..1), para o HUD.
var detect := 0.0
var investigando := false
var _rng := RandomNumberGenerator.new()
var _hiss: AudioStreamWAV
var _buzz: AudioStreamWAV
var _esturro: AudioStreamWAV
var _eye_mat: StandardMaterial3D
var _t := 0.0


func build(w: WorldGen, p: Player, d: DayCycle, seed_value: int, sites: Array[CampSite], avoid: Array[Vector3]) -> void:
	world = w
	player = p
	day = d
	_rng.seed = seed_value
	_hiss = Ambience.make_hiss()
	_buzz = Ambience.make_buzz_loop()
	# Jararacas: uma no meio do rastro de algumas tocas, outras espalhadas.
	for i in range(1, sites.size()):
		if i % 2 == 0:
			continue
		var path := world.site_path[i]
		var k := int(path.size() * _rng.randf_range(0.4, 0.7))
		var fwd := path[mini(k + 1, path.size() - 1)] - path[maxi(k - 1, 0)]
		var side := Vector3(-fwd.z, 0, fwd.x).normalized() * _rng.randf_range(1.2, 2.2) * (1.0 if _rng.randf() < 0.5 else -1.0)
		_add_snake(path[k] + side)
	# A vila abre uma faixa sem mata de 107 m de cada lado do vale.
	# Procure também na mata além das ruas, mantendo as restrições de habitat.
	var limite_cobras := 160.0 if world.forma == "vila" else 60.0
	var limite_ninhos := 160.0 if world.forma == "vila" else 45.0
	var tries := 0
	while cobras.size() < 18 and tries < 4000:
		tries += 1
		var c := Vector3(_rng.randf_range(-WorldGen.HALF_X + 40.0, WorldGen.HALF_X - 40.0), 0, _rng.randf_range(-WorldGen.HALF_Z + 80.0, WorldGen.HALF_Z - 80.0))
		var td := world.trail_dist_at(c.x, c.z)
		var fo := world.sample(world.forest, c.x, c.z)
		if td < 7.0 or td > limite_cobras or fo < 0.15 or fo > 0.7 or world.height_at(c.x, c.z) < world.water_level + 0.5:
			continue
		if not _far(c, avoid, 30.0) or not _far_d(c, cobras, 60.0):
			continue
		_add_snake(c)
	# Marimbondos: perto do rastro de algumas tocas e na beira da mata.
	for i in range(2, sites.size(), 3):
		var path := world.site_path[i]
		var k := int(path.size() * _rng.randf_range(0.3, 0.6))
		var fwd := path[mini(k + 1, path.size() - 1)] - path[maxi(k - 1, 0)]
		var side := Vector3(-fwd.z, 0, fwd.x).normalized() * _rng.randf_range(3.5, 5.0) * (1.0 if _rng.randf() < 0.5 else -1.0)
		_add_nest(path[k] + side)
	tries = 0
	while ninhos.size() < 10 and tries < 4000:
		tries += 1
		var c := Vector3(_rng.randf_range(-WorldGen.HALF_X + 40.0, WorldGen.HALF_X - 40.0), 0, _rng.randf_range(-WorldGen.HALF_Z + 80.0, WorldGen.HALF_Z - 80.0))
		var td := world.trail_dist_at(c.x, c.z)
		var fo := world.sample(world.forest, c.x, c.z)
		if td < 9.0 or td > limite_ninhos or fo < 0.3 or world.height_at(c.x, c.z) < world.water_level + 0.8:
			continue
		if not _far(c, avoid, 35.0) or not _far_d(c, ninhos, 120.0) or not _far_d(c, cobras, 15.0):
			continue
		_add_nest(c)
	# Vigias do bando nas tocas mais adiantadas da história.
	for i in range(3, sites.size()):
		_add_vigia(i, sites[i])
	# Salteadores na beira da estrada: começam logo depois do vau do Iapó.
	# Cada um some quando a toca seguinte a ele é achada.
	var fcum := world.trail_cum[world.ford_index()]
	var site_cum: Array[float] = []
	for i in sites.size():
		site_cum.append(world.trail_cum[world.nearest_trail_index(world.site_access[i])])
	var total := world.trail_length()
	for s_cum: float in [fcum + 55.0, total * 0.47, total * 0.67, total * 0.9]:
		var c_ok := s_cum
		for _try in 12:
			var near_pouso := false
			for pc in world.pouso_cum:
				if absf(pc - c_ok) < 70.0:
					near_pouso = true
			if not near_pouso:
				break
			c_ok += 25.0
		var site := sites.size() - 1
		for i in range(3, sites.size()):
			if site_cum[i] > c_ok:
				site = i
				break
		_add_salteador(c_ok, site)
	# Onças-pintadas: no fundo da mata fechada, longe do começo da estrada.
	_esturro = Ambience.chamado("esturro_onca", Ambience.make_esturro()) as AudioStreamWAV
	_eye_mat = StandardMaterial3D.new()
	_eye_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_eye_mat.albedo_color = Color(0.85, 1.0, 0.45)
	tries = 0
	while oncas.size() < 4 and tries < 6000:
		tries += 1
		var c := Vector3(_rng.randf_range(-WorldGen.HALF_X + 50.0, WorldGen.HALF_X - 50.0), 0, _rng.randf_range(-WorldGen.HALF_Z + 100.0, WorldGen.HALF_Z - 100.0))
		var td := world.trail_dist_at(c.x, c.z)
		if td < 30.0 or td > 140.0 or world.sample(world.forest, c.x, c.z) < 0.55:
			continue
		if world.height_at(c.x, c.z) < world.water_level + 0.6 or world.normal_at(c.x, c.z).y < 0.9:
			continue
		if world.trail_cum[world.nearest_trail_index(c)] < 260.0:
			continue
		if not _far(c, avoid, 90.0) or not _far_d(c, oncas, 380.0):
			continue
		_add_onca(c)


func _far(p: Vector3, list: Array[Vector3], d: float) -> bool:
	for q in list:
		if Vector2(p.x - q.x, p.z - q.z).length() < d:
			return false
	return true


func _far_d(p: Vector3, list: Array[Dictionary], d: float) -> bool:
	for q in list:
		var qp: Vector3 = q["home"]
		if Vector2(p.x - qp.x, p.z - qp.z).length() < d:
			return false
	return true


func _ground(p: Vector3) -> Vector3:
	return Vector3(p.x, world.height_at(p.x, p.z), p.z)


# ---------------------------------------------------------------- jararaca

func _add_snake(p: Vector3) -> void:
	p = _ground(p)
	var root := Node3D.new()
	root.name = "Jararaca%d" % cobras.size()
	add_child(root)
	root.global_position = p
	root.rotation.y = _rng.randf() * TAU
	# Modelo do Blender (art/modelos/bichos/jararaca.glb): corpo enrolado e
	# cabeça ("cabeca") à parte, presa no pescoço, que sobe quando ela chia.
	var mod := Modelos.criar("bichos/jararaca")
	if mod != null:
		var corpo := mod.find_child("corpo", true, false) as Node3D
		var cabeca := mod.find_child("cabeca", true, false) as Node3D
		if corpo != null and cabeca != null:
			root.add_child(mod)
			var cx := Modelos.transformo(mod, "corpo")
			var hx := Modelos.transformo(mod, "cabeca")
			corpo.owner = null
			cabeca.owner = null
			(corpo.get_parent() as Node3D).remove_child(corpo)
			mod.add_child(corpo)
			corpo.transform = cx
			var neck := Node3D.new()
			neck.position = Vector3(0, 0.08, 0)
			mod.add_child(neck)
			(cabeca.get_parent() as Node3D).remove_child(cabeca)
			neck.add_child(cabeca)
			cabeca.transform = Transform3D(Basis(), Vector3(0, -0.08, 0)) * hx
			neck.scale = Vector3(1, 0.35, 1)
			for node: Node in mod.find_children("*", "GeometryInstance3D", true, false):
				(node as GeometryInstance3D).visibility_range_end = 30.0
			var snd := AudioStreamPlayer3D.new()
			snd.bus = "Efeitos"
			snd.stream = _hiss
			snd.unit_size = 3.0
			snd.max_distance = 18.0
			mod.add_child(snd)
			cobras.append({"n": mod, "neck": neck, "snd": snd, "home": p, "alert": 0.0, "bite_cd": 0.0, "lunge": 0.0, "hiss_cd": 0.0})
			return
		mod.free()
	var b := MeshBuf.new()
	var base := Color(0.46, 0.36, 0.22)
	var dark := Color(0.2, 0.14, 0.08)
	# Corpo enrolado em espiral, com as manchas em "V" escuras alternadas.
	var turns := 2.3
	var segs := 26
	var prev := Vector3.ZERO
	for k in segs + 1:
		var u := float(k) / segs
		var a := u * turns * TAU
		var r := lerpf(0.24, 0.06, u)
		var pt := Vector3(cos(a) * r, 0.035 + u * 0.05, sin(a) * r)
		if k > 0:
			Props.tube(b, PackedVector3Array([prev, pt]), lerpf(0.035, 0.03, u), dark if k % 3 == 0 else base, 6)
		prev = pt
	Props.tube(b, PackedVector3Array([Vector3(0.24, 0.03, 0), Vector3(0.3, 0.02, 0.12), Vector3(0.28, 0.015, 0.2)]), 0.018, base.darkened(0.2), 5)
	var body := MeshInstance3D.new()
	body.mesh = b.to_mesh(Props.vc_mat())
	body.visibility_range_end = 30.0
	root.add_child(body)
	# Pescoço e cabeça (ficam baixos; levantam em S quando ela se assusta).
	var neck := Node3D.new()
	neck.position = Vector3(0, 0.08, 0)
	root.add_child(neck)
	var hb := MeshBuf.new()
	Props.tube(hb, PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0.1, 0.04), Vector3(0, 0.2, -0.02), Vector3(0, 0.24, -0.1)]), 0.028, base, 6)
	Props.ell(hb, Vector3(0, 0.25, -0.15), Vector3(0.045, 0.024, 0.065), base.darkened(0.1))
	Props.ell(hb, Vector3(0, 0.258, -0.15), Vector3(0.03, 0.012, 0.05), dark)
	for sx in [-1.0, 1.0]:
		Props.ell(hb, Vector3(sx * 0.035, 0.26, -0.18), Vector3(0.008, 0.008, 0.008), Color(0.75, 0.6, 0.1))
	var head := MeshInstance3D.new()
	head.mesh = hb.to_mesh(Props.vc_mat())
	head.visibility_range_end = 30.0
	neck.add_child(head)
	neck.scale = Vector3(1, 0.35, 1)
	var snd := AudioStreamPlayer3D.new()
	snd.bus = "Efeitos"
	snd.stream = _hiss
	snd.unit_size = 3.0
	snd.max_distance = 18.0
	root.add_child(snd)
	cobras.append({"n": root, "neck": neck, "snd": snd, "home": p, "alert": 0.0, "bite_cd": 0.0, "lunge": 0.0, "hiss_cd": 0.0})


func _snakes(dt: float, pp: Vector3) -> void:
	for c in cobras:
		var n: Node3D = c["n"]
		var d := Vector2(n.global_position.x - pp.x, n.global_position.z - pp.z).length()
		c["bite_cd"] = maxf(float(c["bite_cd"]) - dt, 0.0)
		c["hiss_cd"] = maxf(float(c["hiss_cd"]) - dt, 0.0)
		if d > 25.0 and float(c["alert"]) <= 0.0:
			continue
		var neck: Node3D = c["neck"]
		var near := d < SNAKE_WARN and not player.riding
		c["alert"] = clampf(float(c["alert"]) + (dt * 3.0 if near else -dt * 0.6), 0.0, 1.0)
		var al := float(c["alert"])
		neck.scale.y = lerpf(0.35, 1.0, al)
		if al > 0.05:
			var to := pp - n.global_position
			neck.global_rotation.y = lerp_angle(neck.global_rotation.y, atan2(-to.x, -to.z), clampf(dt * 6.0, 0.0, 1.0))
			if near and float(c["hiss_cd"]) <= 0.0:
				(c["snd"] as AudioStreamPlayer3D).play()
				c["hiss_cd"] = 2.6
		# Bote: o pescoço estica para a frente e volta.
		var lunge := maxf(float(c["lunge"]) - dt, 0.0)
		c["lunge"] = lunge
		neck.position = Vector3(0, 0.08, 0) + (-neck.global_basis.z * sin(lunge / 0.35 * PI) * 0.45 if lunge > 0.0 else Vector3.ZERO)
		if enabled and d < SNAKE_BITE and al > 0.5 and float(c["bite_cd"]) <= 0.0 and not player.riding:
			c["bite_cd"] = 4.0
			c["lunge"] = 0.35
			ferido.emit(1, "jararaca")


# ---------------------------------------------------------------- marimbondos

func _add_nest(p: Vector3) -> void:
	p = _ground(p)
	var root := Node3D.new()
	root.name = "Marimbondos%d" % ninhos.size()
	add_child(root)
	root.global_position = p
	root.rotation.y = _rng.randf() * TAU
	# Modelo do Blender (art/modelos/bichos/casa_marimbondo.glb): galho seco com
	# a casa de papel pendurada (a boca fica embaixo, no mesmo lugar do código).
	var mod := Modelos.criar("bichos/casa_marimbondo")
	if mod != null:
		for node: Node in mod.find_children("*", "GeometryInstance3D", true, false):
			(node as GeometryInstance3D).visibility_range_end = 70.0
		root.add_child(mod)
		var nest_pos := root.global_transform * Vector3(0.62, 1.95, 0.07)
		_marimbondos(root, nest_pos, p)
		return
	var b := MeshBuf.new()
	var wood := Color(0.35, 0.27, 0.19)
	# Galho seco espetado, com um braço de onde pende a casa de papel.
	Props.tube(b, PackedVector3Array([Vector3(0, -0.2, 0), Vector3(0.05, 1.3, 0), Vector3(0.02, 2.6, 0.05)]), 0.07, wood, 7)
	Props.tube(b, PackedVector3Array([Vector3(0.03, 2.25, 0), Vector3(0.5, 2.45, 0.05), Vector3(0.9, 2.5, 0.1)]), 0.035, wood, 6)
	Props.tube(b, PackedVector3Array([Vector3(0.04, 1.6, 0), Vector3(-0.35, 1.9, -0.1)]), 0.025, wood, 5)
	# Casa de papel cinza-pardo, em camadas (faixas mais escuras), com a boca embaixo.
	var paper := Color(0.58, 0.54, 0.46)
	Props.ell(b, Vector3(0.62, 2.14, 0.07), Vector3(0.17, 0.27, 0.17), paper)
	for k in 4:
		var y := 2.3 - k * 0.1
		var r := 0.17 * sqrt(maxf(1.0 - pow((y - 2.14) / 0.27, 2.0), 0.05)) + 0.006
		Props.ell(b, Vector3(0.62, y, 0.07), Vector3(r, 0.018, r), paper.darkened(0.25))
	Props.ell(b, Vector3(0.62, 1.95, 0.07), Vector3(0.12, 0.08, 0.12), paper.darkened(0.12))
	Props.ell(b, Vector3(0.62, 1.88, 0.07), Vector3(0.045, 0.02, 0.045), Color(0.1, 0.09, 0.08))
	Props.tube(b, PackedVector3Array([Vector3(0.62, 2.38, 0.07), Vector3(0.63, 2.5, 0.09)]), 0.025, wood, 5)
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	mi.visibility_range_end = 70.0
	root.add_child(mi)
	var nest_pos := root.global_transform * Vector3(0.62, 2.0, 0.07)
	_marimbondos(root, nest_pos, p)


## Enxame em volta da casa de papel: os marimbondos zanzam e vêm na direção do
## peito de quem chega perto demais.
func _marimbondos(root: Node3D, nest_pos: Vector3, p: Vector3) -> void:
	# Enxame: 28 marimbondos (MultiMesh), poucos em volta da casa quando calmo.
	var bug := MeshBuf.new()
	Props.ell(bug, Vector3(0, 0, 0.012), Vector3(0.012, 0.012, 0.022), Color(0.15, 0.12, 0.05))
	Props.ell(bug, Vector3(0, 0, -0.018), Vector3(0.009, 0.009, 0.012), Color(0.75, 0.55, 0.1))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bug.to_mesh(Props.vc_mat())
	mm.instance_count = 28
	var swarm := MultiMeshInstance3D.new()
	swarm.multimesh = mm
	swarm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	swarm.extra_cull_margin = 4.0
	swarm.top_level = true
	root.add_child(swarm)
	var snd := AudioStreamPlayer3D.new()
	snd.bus = "Efeitos"
	snd.stream = _buzz
	snd.unit_size = 2.0
	snd.max_distance = 22.0
	snd.volume_db = -8.0
	snd.autoplay = true
	snd.top_level = true
	root.add_child(snd)
	snd.global_position = nest_pos
	var seeds: Array[Vector3] = []
	for k in 28:
		seeds.append(Vector3(_rng.randf() * TAU, _rng.randf_range(0.6, 1.6), _rng.randf()))
	ninhos.append({"n": root, "home": p, "nest": nest_pos, "swarm": swarm, "snd": snd, "seeds": seeds,
		"state": "calmo", "c": nest_pos, "t": 0.0, "sting_cd": 0.0})


func _wasps(dt: float, pp: Vector3) -> void:
	var chest := pp + Vector3(0, 1.3 if not player.riding else 2.1, 0)
	for w in ninhos:
		var nest: Vector3 = w["nest"]
		var dn := Vector2(nest.x - pp.x, nest.z - pp.z).length()
		var st: String = w["state"]
		if st == "calmo" and dn > 60.0:
			continue
		var c: Vector3 = w["c"]
		var snd: AudioStreamPlayer3D = w["snd"]
		w["sting_cd"] = maxf(float(w["sting_cd"]) - dt, 0.0)
		match st:
			"calmo":
				c = nest
				var trigger := NEST_TRIGGER * (1.8 if player.is_running() else (0.7 if player.crouching else 1.0))
				if enabled and dn < trigger:
					w["state"] = "ataque"
					w["t"] = 0.0
					snd.volume_db = 2.0
			"ataque":
				w["t"] = float(w["t"]) + dt
				var to := chest - c
				c += to.normalized() * minf(SWARM_SPEED * dt, to.length())
				var in_water := pp.y < world.water_level - 0.25
				if float(w["t"]) > 14.0 or dn > SWARM_GIVE_UP or in_water or not enabled:
					w["state"] = "volta"
				elif c.distance_to(chest) < 1.3 and float(w["sting_cd"]) <= 0.0:
					w["sting_cd"] = 1.8
					ferido.emit(1, "marimbondo")
			"volta":
				var to := nest - c
				c += to.normalized() * minf(4.0 * dt, to.length())
				if to.length() < 0.2:
					w["state"] = "calmo"
					snd.volume_db = -8.0
		w["c"] = c
		snd.global_position = c
		# Cada marimbondo zanza em volta do centro do enxame.
		var active: bool = w["state"] != "calmo"
		var mm := (w["swarm"] as MultiMeshInstance3D).multimesh
		var seeds: Array = w["seeds"]
		var spread := 0.9 if active else 0.35
		for k in mm.instance_count:
			var s: Vector3 = seeds[k]
			if not active and k >= 7:
				mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3.ZERO), nest))
				continue
			var a := _t * s.y * 3.0 + s.x
			var off := Vector3(cos(a) * spread * (0.5 + s.z), sin(_t * 5.0 * s.y + s.x) * 0.4 * spread, sin(a * 1.3) * spread * (0.5 + s.z))
			var pos := c + off
			mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, a), pos))


# ---------------------------------------------------------------- vigias do Corvo

func _add_vigia(i: int, site: CampSite) -> void:
	var sp := site.global_position
	var gate: Vector3 = world.site_gate[i]
	var base := atan2(gate.z - sp.z, gate.x - sp.x)
	var pts: Array[Vector3] = []
	for k in 3:
		var a := base + (k - 1) * 0.85
		var r := _rng.randf_range(15.0, 19.0)
		var c := sp + Vector3(cos(a), 0, sin(a)) * r
		if world.height_at(c.x, c.z) < world.water_level + 0.3:
			c = sp + Vector3(cos(a), 0, sin(a)) * 12.0
		pts.append(_ground(c))
	var t := Tropeiro.new()
	t.name = "Vigia%d" % (i + 1)
	t.poncho_override = Color(0.09, 0.08, 0.08)
	t.hat_override = Color(0.06, 0.05, 0.05)
	t.modelo_nome = "corvo_vigia"
	add_child(t)
	t.build(900 + i * 37)
	t.global_position = pts[0]
	vigias.append({"n": t, "site": i, "center": sp, "pts": pts, "k": 0, "wait": _rng.randf_range(1.0, 4.0),
		"meter": 0.0, "active": true, "said": false, "seen": false})


## O jogo avisa quais tocas já foram achadas: ali o vigia some.
func set_vigia_active(site: int, on: bool) -> void:
	for v in vigias:
		if int(v["site"]) == site and bool(v["active"]) != on:
			v["active"] = on
			v["busca"] = 0.0
			v["meter"] = 0.0
			v["said"] = false
			var t: Tropeiro = v["n"]
			if on:
				t.visible = true
			else:
				t.say("Eita! Vou avisar o Corvo!", 2.0)
				var tw := t.create_tween()
				tw.tween_interval(2.0)
				tw.tween_callback(func() -> void:
					if not v["active"]:
						t.visible = false)


## Raio em que o vigia enxerga o jogador agora.
func vigia_range() -> float:
	var r := lerpf(VIGIA_RANGE_DAY, VIGIA_RANGE_NIGHT, day.night if day else 0.0)
	if player.lantern_on():
		r = maxf(r, 28.0)
	if player.crouching:
		r *= 0.5
	elif player.riding:
		r *= 1.3
	return r


## O ouvido dá uma direção, mas só uma confirmação visual permite capturar.
## Ao perder o contato, o vigia varre o último setor em vez de seguir Chico.
func _lembrar(v: Dictionary, visto: bool, ouvido: bool, pos: Vector3, dt: float) -> void:
	if visto or ouvido:
		v["ultimo"] = pos
		v["busca"] = 2.6
	else:
		v["busca"] = maxf(0.0, float(v.get("busca", 0.0)) - dt)


func _vigias(dt: float, pp: Vector3) -> void:
	detect = 0.0
	investigando = false
	var head := player.camera.global_position
	var space := get_world_3d().direct_space_state
	for v in vigias:
		var t: Tropeiro = v["n"]
		if not bool(v["active"]):
			continue
		if v.get("ofuscado", 0.0) > 0:
			v.ofuscado -= dt
			v.meter = 0.0
			v.seen = false
			v.busca = 0.0
			continue
		var tp := t.global_position
		var d := tp.distance_to(pp)
		t.set_lantern(day != null and day.night > 0.5)
		if d > 70.0:
			v["busca"] = 0.0
			v["meter"] = 0.0
			v["said"] = false
			v["seen"] = false
			v["cool"] = maxf(0.0, float(v.get("cool", 0.0)) - dt)
			t.animate(0.0, dt, false)
			continue
		# Vê? (dentro do cone, do alcance e sem árvore no meio)
		var eye := tp + Vector3(0, 1.6, 0)
		var to := head - eye
		var fwd := -t.global_basis.z
		var seen := false
		var rng := vigia_range()
		if enabled and to.length() < rng and fwd.dot(to.normalized()) > VIGIA_FOV:
			var q := PhysicsRayQueryParameters3D.create(eye, head)
			q.exclude = [player.get_rid()]
			var hit := space.intersect_ray(q)
			seen = hit.is_empty() and not (vegetation != null and vegetation.bush_blocks(eye, head))
		# Ouve? (correndo perto, ou esbarrando nele)
		var heard := enabled and ((player.is_running() and d < 8.0 * ruido_passos) or (not player.crouching and d < 2.5 * ruido_passos))
		v["seen"] = seen
		var m := float(v["meter"])
		var road := v.has("road")
		var cool := maxf(float(v.get("cool", 0.0)) - dt, 0.0)
		v["cool"] = cool
		if cool > 0.0 or not enabled:
			v["busca"] = 0.0
		else:
			_lembrar(v, seen, heard, pp, dt)
		var rate := 0.6 if road else 1.0
		if cool > 0.0:
			m -= dt * 0.5
		elif seen:
			m += dt * (0.55 + 1.6 * (1.0 - to.length() / rng)) * rate
		elif heard:
			m = maxf(m, minf(0.72, m + dt * 0.9 * rate))
		else:
			m -= dt * 0.3
		m = clampf(m, 0.0, 1.0)
		v["meter"] = m
		if m > detect:
			detect = m
			investigando = not seen and float(v.get("busca", 0.0)) > 0.0
		if m >= 1.0:
			v["meter"] = 0.0
			v["said"] = false
			if road:
				v["cool"] = 45.0
				t.say("Alto lá! Essa estrada é do Corvo!", 3.0)
				# O Capanga saca o revólver e o guarda depois de um tempo.
				t.sacar_arma()
				get_tree().create_timer(4.5).timeout.connect(func() -> void:
					if is_instance_valid(t):
						t.guardar_arma())
				assaltado.emit(int(v["site"]))
			else:
				t.say("Te peguei, xereta! Volta pra estrada!", 3.0)
				pego.emit(int(v["site"]))
			continue
		var moved := 0.0
		var busca := float(v.get("busca", 0.0))
		if busca > 0.0 and (m > 0.3 or heard or (not seen and bool(v["said"]))):
			var ultimo: Vector3 = v["ultimo"]
			var dir := ultimo - tp
			var yaw := atan2(-dir.x, -dir.z)
			if not seen and not heard:
				yaw += 0.75 * sin((2.6 - busca) * 3.0)
			t.rotation.y = lerp_angle(t.rotation.y, yaw, clampf(dt * (3.0 if seen else 1.5), 0.0, 1.0))
			t.look_at_world(ultimo + Vector3.UP * 1.4, seen or heard)
			if not bool(v["said"]) and m > 0.35:
				v["said"] = true
				if road:
					t.say(["Ô de lá! Quem vem pela estrada?", "Tem alguém vindo...", "Hum... chegue mais, viajante."][_rng.randi() % 3], 2.5)
				else:
					t.say(["Hein? Quem tá aí?", "Ouvi alguma coisa...", "Apareça, se for homem!"][_rng.randi() % 3], 2.5)
				vigia_desconfiou.emit()
		else:
			if m <= 0.05:
				v["said"] = false
			t.look_at_world(head, false)
			moved = _patrol(v, dt)
		t.animate(moved, dt, d < 40.0)


func _patrol(v: Dictionary, dt: float) -> float:
	var t: Tropeiro = v["n"]
	var pts: Array = v["pts"]
	if float(v["wait"]) > 0.0:
		v["wait"] = float(v["wait"]) - dt
		# Parado, olhando para fora da toca (vigiando a mata), virando devagar.
		var c: Vector3 = v["center"]
		var out := t.global_position - c
		if v.has("road"):
			out = -out   # o salteador vigia a estrada
		var yaw := atan2(-out.x, -out.z) + sin(_t * 0.5 + float(v["site"])) * 0.7
		if v.has("face"):
			yaw = float(v["face"])   # testes e capturas: olhando para um ponto fixo
		t.rotation.y = lerp_angle(t.rotation.y, yaw, clampf(dt * 1.5, 0.0, 1.0))
		return 0.0
	var target: Vector3 = pts[int(v["k"])]
	var to := target - t.global_position
	to.y = 0.0
	if to.length() < 0.4:
		v["k"] = (int(v["k"]) + 1) % pts.size()
		v["wait"] = _rng.randf_range(3.0, 6.0)
		return 0.0
	var step := minf(1.1 * dt, to.length())
	var np := t.global_position + to.normalized() * step
	np.y = world.height_at(np.x, np.z)
	t.global_position = np
	t.rotation.y = lerp_angle(t.rotation.y, atan2(-to.x, -to.z), clampf(dt * 4.0, 0.0, 1.0))
	return step


func _add_salteador(cum: float, site: int) -> void:
	var k := 0
	while k < world.trail.size() - 1 and world.trail_cum[k] < cum:
		k += 1
	var p := world.trail[k]
	var tan := world.trail_direction(k)
	var nrm := Vector3(-tan.z, 0, tan.x)
	var side := 1.0
	var best_f := -1.0
	for sd: float in [1.0, -1.0]:
		var c := p + nrm * sd * 12.0
		var f := world.sample(world.forest, c.x, c.z)
		if world.height_at(c.x, c.z) > world.water_level + 0.4 and f > best_f:
			best_f = f
			side = sd
	var center := p + nrm * side * 12.0
	var pts: Array[Vector3] = []
	for o: float in [-9.0, 0.0, 9.0, 0.0]:
		var q := center + tan * o
		if world.height_at(q.x, q.z) < world.water_level + 0.3:
			q = center
		pts.append(_ground(q))
	var t := Tropeiro.new()
	t.name = "Salteador%d" % (vigias.size() + 1)
	t.poncho_override = Color(0.32, 0.07, 0.06)
	t.hat_override = Color(0.06, 0.05, 0.05)
	# O Capanga e o Mateiro se revezam entre os salteadores.
	t.modelo_nome = "corvo_capanga" if vigias.size() % 2 == 0 else "corvo_mateiro"
	add_child(t)
	t.build(1300 + vigias.size() * 41)
	t.global_position = pts[1]
	vigias.append({"n": t, "site": site, "center": _ground(p), "pts": pts, "k": 1, "wait": _rng.randf_range(1.0, 4.0),
		"meter": 0.0, "active": true, "said": false, "seen": false, "road": true, "cum": cum})


# ---------------------------------------------------------------- onça-pintada

func _add_onca(home: Vector3) -> void:
	home = _ground(home)
	var root := Node3D.new()
	root.name = "Onca%d" % (oncas.size() + 1)
	add_child(root)
	root.global_position = home
	root.rotation.y = _rng.randf() * TAU
	var pivot := Node3D.new()
	root.add_child(pivot)
	# Modelo do Blender (art/modelos/bichos/onca.glb): corpo, quatro patas
	# (perna_fd, perna_fe, perna_td, perna_te) e os olhos, à parte.
	var mod := Modelos.criar("bichos/onca")
	if mod != null:
		var o := _onca_de_modelo(mod, pivot, root, home)
		if not o.is_empty():
			oncas.append(o)
			_onca_pose(o, 0.0, 0.0)
			return
		mod.free()
	var gold := Color(0.86, 0.6, 0.22)
	var cream := Color(0.93, 0.86, 0.7)
	var dark := Color(0.1, 0.08, 0.06)
	var b := MeshBuf.new()
	Props.ell(b, Vector3(0, 0.6, 0.05), Vector3(0.26, 0.27, 0.62), gold)
	Props.ell(b, Vector3(0, 0.5, 0.05), Vector3(0.22, 0.18, 0.55), cream)
	Props.ell(b, Vector3(0, 0.68, -0.52), Vector3(0.17, 0.17, 0.2), gold)    # peito / pescoço
	Props.ell(b, Vector3(0, 0.74, -0.74), Vector3(0.17, 0.15, 0.17), gold)   # cabeça
	Props.ell(b, Vector3(0, 0.67, -0.87), Vector3(0.1, 0.075, 0.08), cream)  # focinho
	Props.ell(b, Vector3(0, 0.72, -0.94), Vector3(0.035, 0.025, 0.02), Color(0.35, 0.18, 0.15))
	for sx: float in [-1.0, 1.0]:
		Props.ell(b, Vector3(sx * 0.11, 0.87, -0.7), Vector3(0.05, 0.05, 0.025), gold.darkened(0.1))
		Props.ell(b, Vector3(sx * 0.11, 0.87, -0.705), Vector3(0.03, 0.03, 0.02), dark)
	# Rosetas: anel escuro com o miolo mais fosco, espalhadas pelo lombo e flancos.
	for k in 58:
		var u := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.3, 1), _rng.randf_range(-1, 1)).normalized()
		var pt := Vector3(0, 0.6, 0.05) + u * Vector3(0.26, 0.27, 0.62)
		var nrm := (u / Vector3(0.26, 0.27, 0.62)).normalized()
		var up := Vector3.UP if absf(nrm.y) < 0.95 else Vector3.FORWARD
		var bs := Basis.looking_at(nrm, up)
		var r := _rng.randf_range(0.045, 0.07)
		Props.ell(b, pt, Vector3(r, r * 0.85, 0.015), dark, bs, 4, 8)
		Props.ell(b, pt + nrm * 0.006, Vector3(r * 0.55, r * 0.45, 0.015), gold.darkened(0.18), bs, 4, 8)
	for k in 14:
		var u := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(0.0, 1), _rng.randf_range(-1, 0.2)).normalized()
		var pt := Vector3(0, 0.74, -0.74) + u * Vector3(0.17, 0.15, 0.17)
		Props.ell(b, pt, Vector3(0.018, 0.018, 0.018), dark, Basis(), 3, 6)
	# Rabo comprido, com anéis pretos na ponta.
	var tail := PackedVector3Array([Vector3(0, 0.66, 0.62), Vector3(0, 0.5, 0.9), Vector3(0, 0.32, 1.15), Vector3(0, 0.3, 1.4), Vector3(0, 0.38, 1.55)])
	for k in tail.size() - 1:
		Props.tube(b, PackedVector3Array([tail[k], tail[k + 1]]), 0.05 - k * 0.006, dark if k >= 2 and k % 2 == 1 else gold, 6)
	var body := MeshInstance3D.new()
	body.mesh = b.to_mesh(Props.vc_mat())
	body.visibility_range_end = 120.0
	pivot.add_child(body)
	var legs: Array[Node3D] = []
	for z: float in [-0.4, 0.42]:
		for sx: float in [-1.0, 1.0]:
			var leg := Node3D.new()
			leg.position = Vector3(sx * 0.15, 0.58, z)
			pivot.add_child(leg)
			var lb := MeshBuf.new()
			Props.tube(lb, PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, -0.28, 0.02 if z < 0.0 else 0.06), Vector3(0, -0.52, 0)]), 0.075 if z < 0.0 else 0.068, gold, 7)
			Props.ell(lb, Vector3(0, -0.54, -0.04), Vector3(0.08, 0.045, 0.1), cream)
			Props.ell(lb, Vector3(0.04, -0.2, 0.0), Vector3(0.03, 0.03, 0.03), dark, Basis(), 3, 6)
			var lm := MeshInstance3D.new()
			lm.mesh = lb.to_mesh(Props.vc_mat())
			lm.visibility_range_end = 120.0
			leg.add_child(lm)
			legs.append(leg)
	# Olhos que brilham na luz (de noite dá para vê-los no escuro).
	var eb := MeshBuf.new()
	for sx: float in [-1.0, 1.0]:
		Props.ell(eb, Vector3(sx * 0.068, 0.775, -0.875), Vector3(0.022, 0.016, 0.012), Color.WHITE, Basis(), 4, 8)
	var eyes := MeshInstance3D.new()
	eyes.mesh = eb.to_mesh(_eye_mat)
	eyes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivot.add_child(eyes)
	var snd := AudioStreamPlayer3D.new()
	snd.bus = "Efeitos"
	snd.stream = _esturro
	snd.unit_size = 14.0
	snd.max_distance = 110.0
	root.add_child(snd)
	var o := {"n": root, "pivot": pivot, "legs": legs, "eyes": eyes, "snd": snd, "home": home,
		"state": "dorme", "d": ONCA_STALK, "cd": 0.0, "calm": 0.0, "gaze": 0.0, "phase": 0.0,
		"off": _rng.randf() * TAU, "goal": home, "goal_t": 0.0, "jump": 0.0, "from": home, "ride_t": 0.0}
	oncas.append(o)
	_onca_pose(o, 0.0, 0.0)


## Monta a onça com o modelo do Blender: o corpo fica no pivô e cada pata tem o
## seu pivô no quadril, para o jogo poder mover as patas e agachar o bicho.
func _onca_de_modelo(mod: Node3D, pivot: Node3D, root: Node3D, home: Vector3) -> Dictionary:
	var corpo := mod.find_child("corpo", true, false) as Node3D
	var olhos := mod.find_child("olhos", true, false) as Node3D
	if corpo == null or olhos == null:
		return {}
	# As peças do modelo vêm em coordenadas do modelo: sobe para o pivô.
	var cx := Modelos.transformo(mod, "corpo")
	corpo.owner = null
	(corpo.get_parent() as Node3D).remove_child(corpo)
	pivot.add_child(corpo)
	corpo.transform = cx
	var legs: Array[Node3D] = []
	# Ordem do código: dianteira direita, dianteira esquerda, traseira direita, traseira esquerda.
	for nome in ["perna_fd", "perna_fe", "perna_td", "perna_te"]:
		var peca := mod.find_child(nome, true, false) as Node3D
		if peca == null:
			return {}
		var px := Modelos.transformo(mod, nome)
		peca.owner = null
		var box := Modelos.caixa_da_peca(mod, nome)
		var frente := box.position.z < -0.1
		var lado := 1.0 if box.position.x > 0.0 else -1.0
		var quadril := Vector3(lado * 0.15, 0.58, -0.4 if frente else 0.42)
		var pv := Node3D.new()
		pv.position = quadril
		pivot.add_child(pv)
		(peca.get_parent() as Node3D).remove_child(peca)
		pv.add_child(peca)
		peca.transform = Transform3D(Basis(), -quadril) * px
		legs.append(pv)
	# Olhos que brilham na luz (de noite dá para vê-los no escuro).
	var ox := Modelos.transformo(mod, "olhos")
	olhos.owner = null
	(olhos.get_parent() as Node3D).remove_child(olhos)
	pivot.add_child(olhos)
	olhos.transform = ox
	var om := olhos as MeshInstance3D
	if om:
		om.material_override = _eye_mat
		om.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for node: Node in pivot.find_children("*", "GeometryInstance3D", true, false):
		if node != olhos:
			(node as GeometryInstance3D).visibility_range_end = 120.0
	var snd := AudioStreamPlayer3D.new()
	snd.bus = "Efeitos"
	snd.stream = _esturro
	snd.unit_size = 14.0
	snd.max_distance = 110.0
	root.add_child(snd)
	# O modelo em si já não serve: as peças foram para o pivô.
	mod.free()
	return {"n": root, "pivot": pivot, "legs": legs, "eyes": olhos, "snd": snd, "home": home,
		"state": "dorme", "d": ONCA_STALK, "cd": 0.0, "calm": 0.0, "gaze": 0.0, "phase": 0.0,
		"off": _rng.randf() * TAU, "goal": home, "goal_t": 0.0, "jump": 0.0, "from": home, "ride_t": 0.0}


## Postura: deitada (dormendo de dia), em pé, agachada (espreitando) e passada das patas.
func _onca_pose(o: Dictionary, moved: float, dt: float) -> void:
	var pivot: Node3D = o["pivot"]
	var st: String = o["state"]
	var low := 0.0
	if st == "dorme":
		low = 1.0
	elif st == "espreita":
		low = 0.3
	pivot.position.y = lerpf(pivot.position.y, -0.32 * low, clampf(dt * 3.0, 0.0, 1.0)) if dt > 0.0 else -0.32 * low
	o["phase"] = float(o["phase"]) + moved * 3.4
	var ph := float(o["phase"])
	var amp := clampf(moved / maxf(dt, 0.001) / 3.0, 0.0, 1.0) * 0.55
	var legs: Array = o["legs"]
	for i in legs.size():
		var leg: Node3D = legs[i]
		var off: float = [0.0, PI, PI * 0.5, PI * 1.5][i]
		leg.rotation.x = sin(ph + float(off)) * amp
		leg.scale.y = lerpf(1.0, 0.45, low)
		leg.rotation.z = 0.0
	(o["eyes"] as Node3D).visible = day != null and day.night > 0.3 and st != "dorme"


func _onca_move(o: Dictionary, goal: Vector3, speed: float, dt: float) -> float:
	var n: Node3D = o["n"]
	var to := goal - n.global_position
	to.y = 0.0
	if to.length() < 0.2:
		return 0.0
	var step := minf(speed * dt, to.length())
	var np := n.global_position + to.normalized() * step
	np.y = world.height_at(np.x, np.z)
	n.global_position = np
	n.rotation.y = lerp_angle(n.rotation.y, atan2(-to.x, -to.z), clampf(dt * 6.0, 0.0, 1.0))
	return step


func _onca_flee(o: Dictionary, calm: float) -> void:
	var n: Node3D = o["n"]
	var away := n.global_position - player.global_position
	away.y = 0.0
	if away.length() < 0.1:
		away = Vector3.FORWARD
	o["goal"] = _ground(n.global_position + away.normalized() * 55.0)
	o["state"] = "foge"
	o["calm"] = calm
	o["gaze"] = 0.0


func _near_fire(pp: Vector3) -> bool:
	for q in world.pouso_points:
		if Vector2(q.x - pp.x, q.z - pp.z).length() < 30.0:
			return true
	return false


func _oncas(dt: float, pp: Vector3) -> void:
	var night := day.night if day else 0.0
	var cam := player.camera.global_position
	var fwd := -player.camera.global_basis.z
	var fwd_h := Vector3(fwd.x, 0, fwd.z).normalized()
	for o in oncas:
		var n: Node3D = o["n"]
		var np := n.global_position
		var dist := Vector2(np.x - pp.x, np.z - pp.z).length()
		o["calm"] = maxf(float(o["calm"]) - dt, 0.0)
		o["cd"] = maxf(float(o["cd"]) - dt, 0.0)
		var home: Vector3 = o["home"]
		var home_d := Vector2(home.x - pp.x, home.z - pp.z).length()
		if dist > 200.0 and home_d > 200.0:
			continue
		var moved := 0.0
		match str(o["state"]):
			"dorme":
				if night > 0.45:
					o["state"] = "ronda"
				elif dist < 11.0 and not player.crouching or dist < 5.0:
					# Acordada de dia: a onça foge de gente.
					_onca_flee(o, 30.0)
					o["home"] = o["goal"]
			"ronda":
				if night < 0.3:
					o["state"] = "volta"
				elif enabled and float(o["calm"]) <= 0.0 and home_d < 90.0 and not _near_fire(pp):
					o["state"] = "espreita"
					o["d"] = clampf(dist, 18.0, ONCA_STALK)
					o["gaze"] = 0.0
					o["ride_t"] = 0.0
					o["cd"] = 0.0
					onca_espreita.emit()
				else:
					o["goal_t"] = float(o["goal_t"]) - dt
					if float(o["goal_t"]) <= 0.0:
						var a := _rng.randf() * TAU
						o["goal"] = _ground(home + Vector3(cos(a), 0, sin(a)) * _rng.randf_range(5.0, 25.0))
						o["goal_t"] = _rng.randf_range(8.0, 16.0)
					moved = _onca_move(o, o["goal"], 1.2, dt)
			"espreita":
				if not enabled or night < 0.3 or home_d > 170.0 or _near_fire(pp):
					o["state"] = "volta"
				else:
					var to := np + Vector3(0, 0.75, 0) - cam
					var dd := to.length()
					var dot := fwd.dot(to / dd)
					var in_view := dot > 0.55 and dd < 45.0
					var watched := dot > 0.86 and (player.lantern_on() or dd < 16.0)
					if watched:
						o["gaze"] = float(o["gaze"]) + dt
						n.rotation.y = lerp_angle(n.rotation.y, atan2(-(pp.x - np.x), -(pp.z - np.z)), clampf(dt * 4.0, 0.0, 1.0))
						if float(o["gaze"]) >= ONCA_GAZE:
							_onca_flee(o, 150.0)
							onca_fugiu.emit()
					else:
						o["gaze"] = maxf(float(o["gaze"]) - dt * 0.5, 0.0)
						var dd2 := float(o["d"])
						if player.riding:
							# A mula pressente a onça e bufa: ela não chega perto.
							o["ride_t"] = float(o["ride_t"]) + dt
							dd2 = maxf(dd2, 12.0)
							if float(o["ride_t"]) > 15.0:
								_onca_flee(o, 90.0)
						if in_view:
							dd2 -= dt * 0.3
						else:
							dd2 -= dt * (0.45 if player.lantern_on() else 1.0)
						o["d"] = maxf(dd2, 0.0)
						# A fase aleatória desloca a oscilação no tempo. Somá-la ao
						# ângulo levava a onça para a frente, cruzando o jogador.
						var desvio := sin(_t * 0.25 + float(o["off"])) * 0.3
						var goal := pp - fwd_h.rotated(Vector3.UP, desvio) * float(o["d"])
						moved = _onca_move(o, _ground(goal), 2.2 if in_view else 5.0, dt)
						if dist < ONCA_BOTE + 0.6 and not player.riding:
							o["state"] = "bote"
							o["jump"] = 0.0
							o["from"] = n.global_position
							(o["snd"] as AudioStreamPlayer3D).play()
					if float(o["cd"]) <= 0.0 and str(o["state"]) == "espreita":
						(o["snd"] as AudioStreamPlayer3D).play()
						o["cd"] = _rng.randf_range(6.0, 9.0) if float(o["d"]) < 12.0 else _rng.randf_range(11.0, 16.0)
			"bote":
				var j := float(o["jump"]) + dt / 0.45
				o["jump"] = j
				var from: Vector3 = o["from"]
				var tgt := pp - (pp - from).normalized() * 0.8
				var p := from.lerp(tgt, minf(j, 1.0))
				p.y = world.height_at(p.x, p.z) + sin(minf(j, 1.0) * PI) * 0.9
				n.global_position = p
				var to := pp - from
				n.rotation.y = atan2(-to.x, -to.z)
				if j >= 1.0:
					if enabled:
						ferido.emit(2, "onca")
					_onca_flee(o, 150.0)
			"foge":
				moved = _onca_move(o, o["goal"], 8.5, dt)
				if moved <= 0.0:
					o["state"] = "ronda" if night > 0.45 else "dorme"
			"volta":
				moved = _onca_move(o, home, 2.0, dt)
				if moved <= 0.0:
					o["state"] = "ronda" if night > 0.45 else "dorme"
		_onca_pose(o, moved, dt)


# ---------------------------------------------------------------- laço

func _process(dt: float) -> void:
	if player == null:
		return
	_t += dt
	var pp := player.global_position
	_snakes(dt, pp)
	_wasps(dt, pp)
	_vigias(dt, pp)
	_oncas(dt, pp)


## Há perigo em cima do jogador agora? (Para a trilha sonora: um vigia
## desconfiando, um enxame atrás dele ou a onça na espreita.)
func ameaca() -> bool:
	if detect > 0.35:
		return true
	for w in ninhos:
		if w["state"] == "ataque":
			return true
	for o in oncas:
		if o["state"] == "espreita" or o["state"] == "bote":
			return true
	return false


## Depois de um desmaio ou de ser pego: enxames voltam, vigias se acalmam.
func calm_down() -> void:
	for w in ninhos:
		if w["state"] == "ataque":
			w["state"] = "volta"
	for v in vigias:
		v["meter"] = 0.0
		v["said"] = false
		v["busca"] = 0.0
		v["seen"] = false
	for o in oncas:
		if o["state"] == "espreita" or o["state"] == "bote":
			_onca_flee(o, 120.0)
	detect = 0.0
