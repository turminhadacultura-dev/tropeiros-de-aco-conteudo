class_name Challenge
extends Node3D
## O desafio de um acampamento, lido da história (data/historia.json).
## Cria os alvos no mundo (objetos para pegar, bichos para olhar, sons para
## escutar, coisas no céu para observar), guarda o que já foi achado e
## responde ao olhar e ao [E] do jogador.
##
## Tipos de alvo:
##   pick   – chegar perto, olhar e apertar [E]
##   listen – seguir o som até a fonte e apertar [E]
##   gaze   – olhar fixo por um instante (Sol, Lua, Cruzeiro do Sul, nuvem, árvore)

signal found(ch: Challenge, target: Dictionary)
## O jogador procura há muito tempo sem achar nada: os brilhos dourados aparecem como dica.
signal hint_sparkle(ch: Challenge)

## Direção do Cruzeiro do Sul no céu (ao sul, +Z, a meia altura).
const CROSS_DIR := Vector3(0.12, 0.55, 0.83)
const GAZE_TIME := 1.2
## Segundos procurando sem achar nada até os objetos brilharem (a dica).
const SPARKLE_DELAY := 150.0

const NAMES := {
	"sela": "Sela", "ferradura": "Ferradura", "saco_de_mantimentos": "Saco de mantimentos",
	"pegada": "Pegadas", "sapo": "Sapo", "libelula": "Libélula", "peixe": "Peixe",
	"pinhao": "Pinhões", "nuvem": "Uma nuvem", "sol": "O Sol", "araucaria_gigante": "A araucária gigante",
	"cuia": "Cuia", "lampiao": "Lampião", "panela": "Panela",
	"vento": "O vento", "grilo": "O grilo", "passaro": "O pássaro",
	"pedra_empilhada": "Pedras empilhadas", "marco_antigo": "Marco antigo",
	"lua": "A Lua", "cruzeiro_do_sul": "O Cruzeiro do Sul", "vaga_lume": "Vaga-lumes",
	# Fase 3 (o Peabiru): as ruinas e os objetos dos antigos.
	"cabaca": "Cabaça", "pedra_de_figura": "Pedra de figura",
	"fibra_trancada": "Fibra trançada", "tijolo_bolado": "Tijolo boleado",
	"ceramica_fragmento": "Caco de cerâmica", "pedra_de_lava": "Pedra de lava",
	"raiz": "Raiz", "vestigio": "Vestígio",
	"ruina_muro": "Muro de pedra", "ruina_circulo": "Círculo de pedras",
	"ruina_laje": "Laje caída", "ruina_altar": "Altar de pedra",
	# Fase 4 (as Furnas do Espelho): os cristais e as peças do reflexo.
	"cristal": "Cristal", "cristal_azul": "Cristal azul",
	"espelho_quebrado": "Espelho quebrado", "moldura_ouro": "Moldura de ouro",
	"bussola_cravada": "Bússola cravada", "frasco_de_eco": "Frasco de eco",
	"cantil_pequeno": "Cantil amassado", "chave_torta": "Chave torta",
	"ampulheta": "Ampulheta", "cantil_metal": "Cantil de metal",
	# Fase 5 (as Corredeiras do Iapó): marcas da monção e da travessia.
	"folha_rota": "Folha de rota molhada", "corda_tropeiro": "Corda de tropeiro",
	"berrante_joaquim": "Berrante do Joaquim", "madeira_rio": "Madeira arrastada",
	"marco_iapo": "Marco do Iapó", "pedra_correnteza": "Pedra da correnteza",
	# Fase 6 (Muros de Capão Alto): sinais da fazenda e da fuga.
	"lampiao_apagado": "Lampião apagado", "estribo_fazenda": "Estribo da fazenda",
	"pegada_taipa": "Pegada na taipa", "chave_portao": "Chave do portão",
	"lenha_fazenda": "Lenha da fazenda", "feito_taipa": "Feito de taipa",
	# Fase 7 (Arenitos de Vila Velha): escalada e sinais de pedra.
	"pena_metal": "Pena de metal", "croqui_arenito": "Croqui no arenito",
	"risco_arenito": "Risco vertical", "cristal_dourado": "Cristal dourado",
	"espelho_pedra": "Espelho de pedra", "corda_tropa": "Corda da tropa",
	"valvula_aco": "Válvula de aço",
	# Fase 8 (Vila Nova de Castro): sinais urbanos da noite.
	"lacre_preto": "Lacre preto", "jornal_circulado": "Jornal circulado",
	"marca_telha": "Marca de telha", "sino_fora_hora": "Sino fora de hora",
	"relogio_vila": "Relógio da vila", "paralelepipedo": "Paralelepípedo",
	# Fase 9 (Geada Negra): gelo e a fera da cerração.
	"pinhao_gelo": "Pinhão no gelo", "pegada_geada": "Pegada na geada",
	"cristal_gelo": "Cristal de gelo", "pedra_gelo": "Pedra grossa",
	"poncho_lobo": "Poncho rasgado",
	# Fase 10 (Guartelá): cânion e máquina final.
	"pintura_rupestre": "Pintura rupestre", "nucleo_maquina": "Núcleo da máquina",
	"refletor_dourado": "Refletor dourado", "fissura": "Fissura temporal",
}

## Dicas de onde olhar, mostradas na lista enquanto o alvo não foi achado.
const HINTS := {
	"sol": "no céu", "nuvem": "no céu, para o norte", "araucaria_gigante": "a mais alta de todas",
	"lua": "no céu", "cruzeiro_do_sul": "no céu, para o sul",
}

var index := -1
var type := ""
var spec: Dictionary = {}
var targets: Array[Dictionary] = []
var active := false
var water_spot := Vector3.INF
var fish_spot := Vector3.INF
var fly_spot := Vector3.INF

var world: WorldGen
var site: CampSite
var day: DayCycle
var _ctx: Dictionary = {}
var _rng := RandomNumberGenerator.new()
var _t := 0.0
var _gaze_idx := -1
var _gaze_t := 0.0
## Tempo desde o último achado com o desafio ativo; passou de SPARKLE_DELAY, brilha.
var search_t := 0.0
var sparkling := false


static func label_for(id: String) -> String:
	var key := "pedra_empilhada" if id.begins_with("pedra_empilhada") else id
	return str(NAMES.get(key, key.capitalize()))


func build(w: WorldGen, s: CampSite, d: DayCycle, i: int, challenge: Dictionary, ctx: Dictionary) -> void:
	world = w
	site = s
	day = d
	index = i
	spec = challenge
	type = str(challenge.get("type", ""))
	_ctx = ctx
	_rng.seed = 900 + i * 31
	match type:
		"find_objects":
			for id in _list("required_items"):
				_add_pick(id, id, _spot(4.5, 10.0), "Pegar", true)
		"collect_items":
			var item := str(spec.get("item", "pinhao"))
			for k in int(spec.get("required_count", 5)):
				_add_pick(item, item, _spot(6.0, 12.0), "Pegar", true)
		"find_tracks":
			_build_tracks(int(spec.get("required_count", 5)))
		"find_animals":
			_build_animals(_list("required_animals"))
		"observe_objects":
			for id in _list("required_targets"):
				_build_observe(id)
		"identify_sounds":
			# Os sons podem vir em "required_sounds" (a Fase 1) ou em
			# "required_targets" (as fases novas, que usam a mesma chave dos
			# objetos a observar).
			var sons := _list("required_sounds")
			if sons.is_empty():
				sons = _list("required_targets")
			for id in sons:
				var t := _add_pick(id, id, _spot(6.0, 13.0), "Escutar", false)
				t["kind"] = "listen"
				t["reach"] = 4.0
				_add_sound(t)
		"find_landmarks":
			for id in _list("required_landmarks"):
				var group := "pedra_empilhada" if id.begins_with("pedra_empilhada") else id
				_add_pick(id, group, _spot(8.0, 16.0), "Examinar", false)
		"find_night_elements":
			for id in _list("required_targets"):
				if id == "lua":
					_add_gaze(id, "moon", Vector3.ZERO, 0.13, "night")
				elif id == "cruzeiro_do_sul":
					_add_gaze(id, "cross", Vector3.ZERO, 0.15, "night")
			for k in int(spec.get("required_fireflies", 0)):
				var t := _add_pick("vaga_lume", "vaga_lume", _spot(4.0, 11.0) + Vector3(0, 1.1, 0), "Pegar", false)
				t["anim"] = "firefly"
				t["focus_h"] = 0.0
		_:
			pass   # sort_images e tipos desconhecidos: tratados pelo jogo


func _list(key: String) -> Array[String]:
	var out: Array[String] = []
	for v in spec.get(key, []) as Array:
		out.append(str(v))
	return out


# ---------------------------------------------------------------- montagem

func _new_target(id: String, group: String, kind: String) -> Dictionary:
	var n := 0
	for t in targets:
		if t["id"] == id:
			n += 1
	var t := {
		"id": id, "key": "%s#%d" % [id, n], "group": group, "label": label_for(group),
		"kind": kind, "node": null, "found": false, "reach": 3.2, "focus_h": 0.3,
		"verb": "Pegar", "hide": false, "anim": "", "base": Vector3.ZERO,
		"dir": "", "point": Vector3.ZERO, "tol": 0.15, "needs": "", "phase": _rng.randf() * TAU,
	}
	targets.append(t)
	return t


func _add_pick(id: String, group: String, pos: Vector3, verb: String, hide: bool) -> Dictionary:
	var t := _new_target(id, group, "pick")
	t["verb"] = verb
	t["hide"] = hide
	var node := Props.make(id)
	if node.name == "CaixoteGenerico":
		# Não há peça própria para esta coisa da era: fica a marca (o poste
		# com o nome), para o alvo existir e o desafio poder ser cumprido.
		node.free()
		node = Props.marca_observacao()
		var lb := Label3D.new()
		lb.text = label_for(id)
		lb.font_size = 36
		lb.outline_size = 10
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.no_depth_test = true
		node.add_child(lb)
		lb.position = Vector3(0, 1.5, 0)
	add_child(node)
	node.global_position = pos
	node.rotation.y = _rng.randf() * TAU
	t["yaw"] = node.rotation.y
	t["node"] = node
	t["base"] = pos
	match id:
		"sapo": t["anim"] = "hop"
		"libelula": t["anim"] = "hover"
		"vento": t["anim"] = "sway"
		"passaro":
			t["anim"] = "bird"
			t["focus_h"] = 1.4
			t["reach"] = 4.5
		"lampiao", "panela", "saco_de_mantimentos": t["focus_h"] = 0.25
		"sela", "ferradura", "cuia": t["focus_h"] = 0.6
		"marco_antigo": t["focus_h"] = 1.0
		"pegada", "pinhao": t["focus_h"] = 0.05
	_add_sparkle(t)
	return t


func _add_gaze(id: String, dir: String, point: Vector3, tol: float, needs: String) -> Dictionary:
	var t := _new_target(id, id, "gaze")
	t["dir"] = dir
	t["point"] = point
	t["tol"] = tol
	t["needs"] = needs
	return t


func _add_sparkle(t: Dictionary) -> void:
	if not _ctx.has("sparkle_pm"):
		return
	var p := GPUParticles3D.new()
	p.name = "Brilho"
	p.amount = 7
	p.lifetime = 1.4
	p.process_material = _ctx["sparkle_pm"]
	p.draw_pass_1 = _ctx["sparkle_quad"]
	p.visibility_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 3, 2))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position = Vector3(0, float(t["focus_h"]) + 0.15, 0)
	p.emitting = false
	(t["node"] as Node3D).add_child(p)
	t["sparkle"] = p


func _add_sound(t: Dictionary) -> void:
	var sounds: Dictionary = _ctx.get("sounds", {})
	if not sounds.has(t["id"]):
		return
	var a := AudioStreamPlayer3D.new()
	a.bus = "Efeitos"
	a.stream = sounds[t["id"]]
	a.unit_size = 5.0
	a.max_distance = 55.0
	a.volume_db = 2.0
	(t["node"] as Node3D).add_child(a)
	t["audio"] = a


## Pegadas de bota na trilha, perto do ponto onde se entra para o acampamento.
func _build_tracks(count: int) -> void:
	var k0 := world.nearest_trail_index(world.site_access[index])
	for j in count:
		var k := clampi(k0 - count * 2 + j * 4, 0, world.trail.size() - 1)
		var p := world.trail[k]
		var dir := world.trail_direction(k)
		var side := Vector3(-dir.z, 0, dir.x)
		var pos := p + side * (0.45 if j % 2 == 0 else -0.35) + dir * _rng.randf_range(-0.5, 0.5)
		pos.y = world.height_at(pos.x, pos.z) + 0.015
		var t := _add_pick("pegada", "pegada", pos, "Achei uma pegada", false)
		var node: Node3D = t["node"]
		var up := world.normal_at(pos.x, pos.z)
		var fwd := (-dir).slide(up).normalized()
		node.basis = Basis.looking_at(fwd, up).scaled(node.scale)
		t["reach"] = 3.6


## Sapo na margem, libélula sobre a água e peixe pulando no riacho.
func _build_animals(ids: Array[String]) -> void:
	water_spot = _find_water(site.global_position, 60.0)
	var has_water := water_spot != Vector3.INF
	var bank := site.global_position
	if has_water:
		# Caminha da água para o acampamento até achar terra seca.
		var to := site.global_position - water_spot
		to.y = 0.0
		var dir := to.normalized()
		var p := water_spot
		for step in 60:
			p += dir * 0.5
			if world.height_at(p.x, p.z) > world.water_level + 0.15:
				break
		bank = p + dir * 0.6
		bank.y = world.height_at(bank.x, bank.z)
		# Peixe e libélula ao lado, ao longo da margem (não na mesma linha do sapo).
		var side := Vector3(-dir.z, 0.0, dir.x)
		fish_spot = water_spot
		for cand in [water_spot + side * 4.5, water_spot - side * 4.5, water_spot + side * 2.5, water_spot - side * 2.5]:
			var cv: Vector3 = cand
			if world.height_at(cv.x, cv.z) < world.water_level - 0.35:
				fish_spot = cv
				break
		fly_spot = water_spot + (water_spot - fish_spot).normalized() * 3.0 if fish_spot != water_spot else water_spot
	for id in ids:
		match id:
			"sapo":
				_add_pick(id, id, bank if has_water else _spot(5.0, 10.0), "Olhar", false)
			"libelula":
				var hp := (fly_spot if has_water else _spot(5.0, 10.0)) + Vector3(0, 1.0, 0)
				if has_water:
					hp.y = world.water_level + 1.0
				var t := _add_pick(id, id, hp, "Olhar", false)
				t["reach"] = 5.5
				t["focus_h"] = 0.0
			"peixe":
				var fp := fish_spot if has_water else _spot(5.0, 10.0)
				if has_water:
					fp.y = world.water_level - 0.25
				var t := _add_pick(id, id, fp, "Olhar", false)
				t["anim"] = "jump" if has_water else ""
				t["reach"] = 7.5
				t["focus_h"] = 0.3
			_:
				_add_pick(id, id, _spot(5.0, 10.0), "Olhar", false)


func _build_observe(id: String) -> void:
	match id:
		"sol":
			_add_gaze(id, "sun", Vector3.ZERO, 0.16, "day")
		"nuvem":
			var cloud := Props.nuvem()
			add_child(cloud)
			var c := site.global_position + Vector3(35.0, 90.0, -230.0)
			cloud.global_position = c
			_add_gaze(id, "point", c, 0.22, "")
			_ctx["cloud_node"] = cloud
		"araucaria_gigante":
			var mats: Dictionary = _ctx.get("mats", {})
			var p := _spot(16.0, 26.0, 0.6)
			if mats.has("bark"):
				var mi := MeshInstance3D.new()
				mi.mesh = Flora.araucaria_adult(4242, true, mats["bark"], mats["leaves"])
				add_child(mi)
				mi.global_position = p
				mi.scale = Vector3.ONE * 1.7
				var body := StaticBody3D.new()
				var cs := CollisionShape3D.new()
				var cyl := CylinderShape3D.new()
				cyl.radius = 0.7
				cyl.height = 12.0
				cs.shape = cyl
				cs.position = Vector3(0, 6.0, 0)
				body.add_child(cs)
				add_child(body)
				body.global_position = p
			_add_gaze(id, "point", p + Vector3(0, 14.0, 0), 0.24, "")
		_:
			# Uma coisa da era que o jogo ainda não conhece peça: a peça
			# (quando existe) fica perto do acampamento, e, quando não
			# existe, fica um poste com o nome do que se observa. Assim o
			# desafio sempre tem alvo — sem ele a fase não termina nunca.
			var p2 := _spot(5.0, 11.0)
			var obj := Props.make(id)
			var tem_peca := obj.name != "CaixoteGenerico"
			if not tem_peca:
				obj.free()
				obj = Props.marca_observacao()
			add_child(obj)
			obj.global_position = p2
			if not tem_peca:
				var lb := Label3D.new()
				lb.text = label_for(id)
				lb.font_size = 40
				lb.outline_size = 12
				lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				lb.no_depth_test = true
				obj.add_child(lb)
				lb.position = Vector3(0, 1.55, 0)
			_add_gaze(id, "point", p2 + Vector3(0, 1.25, 0), 0.2, "")


## Ponto de água mais próximo de `c` (fundo abaixo do nível, com folga).
func _find_water(c: Vector3, radius: float) -> Vector3:
	var best := Vector3.INF
	var bd := INF
	var x := -radius
	while x <= radius:
		var z := -radius
		while z <= radius:
			var px := c.x + x
			var pz := c.z + z
			if world.in_bounds(px, pz, 5.0) and world.height_at(px, pz) < world.water_level - 0.4:
				var d := x * x + z * z
				if d < bd:
					bd = d
					best = Vector3(px, world.water_level, pz)
			z += 1.0
		x += 1.0
	return best


## Lugar seco, plano, fora da mata e longe da fogueira e da barraca.
func _spot(rmin: float, rmax: float, max_forest: float = 0.3) -> Vector3:
	var c := site.global_position
	for attempt in 60:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(rmin, rmax)
		var p := c + Vector3(cos(a) * r, 0.0, sin(a) * r)
		if not world.in_bounds(p.x, p.z, 30.0):
			continue
		var h := world.height_at(p.x, p.z)
		if h < world.water_level + 0.4:
			continue
		if 1.0 - world.normal_at(p.x, p.z).y > 0.12:
			continue
		if world.sample(world.forest, p.x, p.z) > max_forest and attempt < 45:
			continue
		p.y = h
		if _blocked(p):
			continue
		return p
	var f := c + site.global_basis.x * rmin
	f.y = world.height_at(f.x, f.z)
	return f


func _blocked(p: Vector3) -> bool:
	var l := site.to_local(p)
	var l2 := Vector2(l.x, l.z)
	var keep := [[Vector2(0, 0), 2.8], [Vector2(-3.4, 3.0), 2.6], [Vector2(2.6, -3.0), 1.8], [Vector2(2.6, 2.2), 1.2], [Vector2(-1.5, -6.0), 1.0]]
	for k in keep:
		if l2.distance_to(k[0] as Vector2) < float(k[1]):
			return true
	for t in targets:
		if t["node"] != null and (t["base"] as Vector3).distance_to(p) < 2.2:
			return true
	return false


# ---------------------------------------------------------------- jogo

func activate() -> void:
	active = true
	search_t = 0.0
	sparkling = false
	for t in targets:
		if t.has("audio") and not t["found"]:
			(t["audio"] as AudioStreamPlayer3D).play()


func deactivate() -> void:
	active = false
	sparkling = false
	for t in targets:
		if t.has("sparkle"):
			(t["sparkle"] as GPUParticles3D).emitting = false
		if t.has("audio"):
			(t["audio"] as AudioStreamPlayer3D).stop()


func focus_point(t: Dictionary) -> Vector3:
	if t["anim"] == "jump":
		return (t["base"] as Vector3) + Vector3(0, 0.3, 0)
	var n: Node3D = t["node"]
	return n.global_position + Vector3(0, float(t["focus_h"]), 0)


## Alvo de [E] (pick/listen) para onde o jogador está olhando, ou {}.
func best_focus(cam: Vector3, fwd: Vector3) -> Dictionary:
	if not active:
		return {}
	var best: Dictionary = {}
	var best_score := -INF
	for t in targets:
		if t["found"] or t["kind"] == "gaze":
			continue
		var to := focus_point(t) - cam
		var d := to.length()
		if d > float(t["reach"]):
			continue
		var dot := to.normalized().dot(fwd)
		if dot < 0.8:
			continue
		var score := dot * 3.0 - d * 0.03
		if score > best_score:
			best_score = score
			best = t
	return best


func prompt_for(t: Dictionary) -> String:
	if t["id"] == "pegada":
		return "[E]  Achei uma pegada!"
	if t["id"] == "vaga_lume":
		return "[E]  Pegar o vaga-lume (e soltar de novo)"
	return "[E]  %s: %s" % [t["verb"], t["label"]]


func _gaze_dir(t: Dictionary, cam: Vector3) -> Vector3:
	match str(t["dir"]):
		"sun": return day.sun_dir
		"moon": return day.moon_dir
		"cross": return CROSS_DIR.normalized()
		"point":
			var to := (t["point"] as Vector3) - cam
			if to.length() > 500.0:
				return Vector3.ZERO
			return to.normalized()
	return Vector3.ZERO


func need_met(t: Dictionary) -> bool:
	match str(t["needs"]):
		"day": return day.sun_dir.y > 0.02
		"night": return day.night > 0.5
	return true


## "night" ou "day" se algum alvo ainda pendente precisa de outra hora do dia.
func pending_need() -> String:
	if not active:
		return ""
	for t in targets:
		if not t["found"] and not need_met(t):
			return str(t["needs"])
	return ""


## Atualiza o olhar fixo. Devolve {} ou {"label", "progress", "hint"}.
func update_gaze(cam: Vector3, fwd: Vector3, dt: float) -> Dictionary:
	if not active:
		return {}
	var cur := -1
	for k in targets.size():
		var t := targets[k]
		if t["found"] or t["kind"] != "gaze":
			continue
		var dir := _gaze_dir(t, cam)
		if dir == Vector3.ZERO:
			continue
		if acos(clampf(fwd.dot(dir), -1.0, 1.0)) < float(t["tol"]):
			cur = k
			break
	if cur < 0:
		_gaze_idx = -1
		_gaze_t = 0.0
		return {}
	var t := targets[cur]
	if not need_met(t):
		_gaze_t = 0.0
		var hint := "Ainda está claro... volte quando anoitecer." if t["needs"] == "night" else "O Sol já se escondeu... volte quando ele aparecer."
		return {"label": str(t["label"]), "progress": 0.0, "hint": hint}
	if cur != _gaze_idx:
		_gaze_idx = cur
		_gaze_t = 0.0
	_gaze_t += dt
	var prog := _gaze_t / GAZE_TIME
	if prog >= 1.0:
		_gaze_idx = -1
		_gaze_t = 0.0
		mark_found(t, true)
		return {"label": str(t["label"]), "progress": 1.0, "hint": ""}
	return {"label": str(t["label"]), "progress": prog, "hint": ""}


func mark_found(t: Dictionary, animate: bool) -> void:
	if t["found"]:
		return
	t["found"] = true
	search_t = 0.0
	if t.has("sparkle"):
		(t["sparkle"] as GPUParticles3D).emitting = false
	if t.has("audio") and animate:
		# deixa o som tocar mais um pouco e silencia
		var a: AudioStreamPlayer3D = t["audio"]
		create_tween().tween_property(a, "volume_db", -40.0, 3.0)
	elif t.has("audio"):
		(t["audio"] as AudioStreamPlayer3D).stop()
	if t["hide"] and t["node"] != null:
		var n: Node3D = t["node"]
		if animate:
			var tw := create_tween()
			tw.tween_property(n, "scale", n.scale * 1.25, 0.12)
			tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.25)
			tw.tween_callback(func() -> void: n.visible = false)
		else:
			n.visible = false
	if animate:
		found.emit(self, t)


func is_done() -> bool:
	if targets.is_empty():
		return false
	for t in targets:
		if not t["found"]:
			return false
	return true


func found_keys() -> Array[String]:
	var out: Array[String] = []
	for t in targets:
		if t["found"]:
			out.append(str(t["key"]))
	return out


func restore(keys: Array) -> void:
	for t in targets:
		if keys.has(t["key"]):
			mark_found(t, false)


## Quantos do grupo do alvo já foram achados (para "Pinhões 3/5").
func group_count(group: String) -> Vector2i:
	var n := 0
	var f := 0
	for t in targets:
		if t["group"] == group:
			n += 1
			if t["found"]:
				f += 1
	return Vector2i(f, n)


## Linhas da lista de tarefas: "✓ Sela", "☐ Pegadas 2/5".
func checklist() -> Array[String]:
	var out: Array[String] = []
	var seen: Array[String] = []
	for t in targets:
		var g := str(t["group"])
		if seen.has(g):
			continue
		seen.append(g)
		var c := group_count(g)
		var mark := "✓" if c.x == c.y else "☐"
		var line := "%s  %s" % [mark, t["label"]]
		if c.y > 1:
			line += "  %d/%d" % [c.x, c.y]
		elif c.x < c.y and HINTS.has(g):
			line += "  (%s)" % str(HINTS[g])
		out.append(line)
	return out


## Liga os brilhos dourados dos objetos ainda não achados (dica).
func start_sparkles() -> void:
	sparkling = true
	for t in targets:
		if t.has("sparkle") and not t["found"]:
			(t["sparkle"] as GPUParticles3D).emitting = true


func _process(delta: float) -> void:
	_t += delta
	if active and not sparkling and not is_done():
		var has_pick := false
		for t in targets:
			if t.has("sparkle") and not t["found"]:
				has_pick = true
		if has_pick:
			search_t += delta
			if search_t >= SPARKLE_DELAY:
				start_sparkles()
				hint_sparkle.emit(self)
	for t in targets:
		var n: Node3D = t["node"]
		if n == null or not n.visible:
			continue
		var ph: float = t["phase"]
		var base: Vector3 = t["base"]
		match str(t["anim"]):
			"hop":
				var c := fmod(_t + ph, 4.0)
				var u := clampf(c / 0.45, 0.0, 1.0)
				var dx := sin(floorf((_t + ph) / 4.0) * 1.7) * 0.4
				n.global_position = base + Vector3(dx * u, sin(PI * u) * 0.25, 0)
			"hover":
				var w := _t * 0.6 + ph
				n.global_position = base + Vector3(sin(w) * 0.9, sin(_t * 2.7) * 0.12, sin(w * 2.0) * 0.45)
				n.rotation.y = -w + PI * 0.5
				var wings := n.get_node_or_null("Asas") as Node3D
				if wings:
					wings.rotation.z = sin(_t * 55.0) * 0.2
			"jump":
				var c := fmod(_t + ph, 3.5)
				var u := c / 0.8
				n.visible = true
				if u <= 1.0:
					n.global_position = base + Vector3(0.0, sin(PI * u) * 0.9, (u - 0.5) * 0.9)
					n.rotation.x = lerpf(-0.9, 0.9, u)
					var pm := Props.malha(n)
					if pm:
						pm.visible = true
				else:
					n.global_position = base + Vector3(0, -0.4, 0)
					var pf := Props.malha(n)
					if pf:
						pf.visible = false
			"sway":
				n.rotation.z = sin(_t * 1.7 + ph) * 0.09 + sin(_t * 3.3) * 0.04
				n.rotation.x = sin(_t * 1.3 + ph) * 0.06
			"bird":
				if fmod(_t + ph, 2.2) < 0.05:
					n.rotation.y = float(t["yaw"]) + _rng.randf_range(-0.6, 0.6)
			"firefly":
				var w := _t * 0.35 + ph
				n.global_position = base + Vector3(sin(w) * 1.2, sin(w * 1.7) * 0.4, cos(w * 0.8) * 1.2)
				var l := Props.luz(n)
				if l:
					l.light_energy = 0.3 + 0.5 * maxf(sin(_t * 2.5 + ph * 3.0), 0.0)
