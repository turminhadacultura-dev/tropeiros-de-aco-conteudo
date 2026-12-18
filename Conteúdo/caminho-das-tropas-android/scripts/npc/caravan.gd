class_name Caravan
extends Node3D
## Uma tropa percorrendo a trilha: o guia segue uma "cenoura" que corre
## pela trilha (com mão de direção, para tropas que se cruzam passarem lado a lado);
## os demais seguem o rastro do guia, como uma fila de verdade.
## Nas pontas da trilha a tropa descansa e volta pelo outro lado.
## À noite a tropa faz um pouso curto: sai da trilha para um lugar plano,
## amarra as mulas, acende o fogo, os tropeiros sentam em volta e, pouco
## depois, apagam o fogo e seguem viagem.

const STEP := 0.25
const LANE := 1.5
## A "mão" da tropa: na Fase 2 ela anda na beira da linha do trem, longe dos trilhos.
var lane := LANE
const LOOK := 3.5
const TURN_RATE := 0.9         # rad/s
const ANIM_DIST := 160.0
const HIDE_DIST := 480.0

## Pouso noturno.
const CAMP_TIME := 75.0        # s de jogo acampado (≈ 45 min do relógio)
const CAMP_BLEND := 8.0        # s para sair da fila até o pouso (e voltar)
const CAMP_OFF := 10.0         # distância do fogo até o meio da trilha
const CAMP_NIGHT := 0.7

const FALAS_POUSO := [
	"Senta aí, vivente! O café já está passando.",
	"Tropeiro descansa pouco: logo, logo a gente segue.",
	"Ouviu a coruja? É noite calma.",
	"Fogo de pouso esquenta o corpo e a prosa.",
	"As mulas também precisam de um descanso.",
	"Rancho de pouso é sagrado: aqui todo mundo divide o fogo.",
]

const FALAS := [
	"Ôôô, tropa! Devagar, que o caminho é comprido.",
	"Santana do Iapó fica logo ali, na beira do rio.",
	"Cuidado no vau, que a água sobe ligeiro.",
	"Essa madrinha conhece o caminho melhor do que eu.",
	"Procurando o velho Joaquim? Você e mais um monte de gente.",
	"Daqui até Sorocaba é chão que não acaba mais.",
	"Arreda um pouquinho, que a tropa vai passar!",
	"Fogo aceso no pouso é sinal de gente boa por perto.",
]

var world: WorldGen
var player: Node3D
var hour := 17.0
var night := 0.0
var label := ""
var base_speed := 1.15
## Notícias do caminho (dadas pelo jogo; às vezes trazem parte da pista).
var rumor: Callable
## Pousos (ranchos) do Caminho de Viamão: [{"cum", "pos": Vector3, "facing": Vector3}].
## À noite a tropa segue até o próximo rancho e pousa lá.
var ranchos: Array = []
## Enchente do Iapó: com o rio cheio, a tropa para antes do vau e espera.
var flood := false
var ford_cum := -1.0
const FORD_HOLD := 38.0
const RANCHO_REACH := 32.0
var holding := false
## Pousou no rancho de Santana do Iapó para esperar a cheia passar.
var flood_camp := false

var members: Array[Dictionary] = []
var tropeiros: Array[Tropeiro] = []
var dir := 1.0
var cs := 0.0
var lead_pos := Vector2.ZERO
var lead_yaw := 0.0
var speed := 0.0
var rest := 0.0
var blocked := false

## "" (viajando), "indo" (saindo da fila), "acampado", "saindo" (voltando à fila)
var pouso_state := ""
var camp_time := CAMP_TIME
var camp_blend := 0.0
var camp_timer := 0.0
var camped_tonight := false
var pouso: Node3D
var camp_center := Vector3.ZERO

var _riders: Array[Dictionary] = []
var _camp_retry := 0.0
var _ember_t := 0.0
var _fire_light: OmniLight3D
var _fire_fx: Array[GPUParticles3D] = []
var _crackle: AudioStreamPlayer3D
var _local_slots_t: Array[Transform3D] = []
var _local_slots_m: Array[Transform3D] = []

var _trail := PackedVector2Array()
var _cum := PackedFloat32Array()
var _total := 0.0
var _hist := PackedVector2Array()
var _max_hist := 0
var _talk_cd := {}
var _greeted := false
var _whistle: AudioStreamPlayer3D
var _rng := RandomNumberGenerator.new()


## composição: lista de {"tipo": "tropeiro"|"madrinha"|"carga"|"sela_cavaleiro", ...}
func setup(w: WorldGen, p_player: Node3D, composition: Array, start_frac: float, p_dir: float, seed_value: int, sounds: Dictionary) -> void:
	world = w
	player = p_player
	dir = p_dir
	_rng.seed = seed_value
	_trail.resize(w.trail.size())
	_cum.resize(w.trail.size())
	for k in w.trail.size():
		_trail[k] = Vector2(w.trail[k].x, w.trail[k].z)
		if k > 0:
			_total += _trail[k].distance_to(_trail[k - 1])
		_cum[k] = _total

	var d := 0.0
	var seed_k := seed_value * 31
	for c in composition:
		var tipo := str(c)
		var m := {"tipo": tipo}
		seed_k += 7
		if tipo == "tropeiro":
			var t := Tropeiro.new()
			add_child(t)
			t.build(seed_k)
			tropeiros.append(t)
			m["node"] = t
			m["half"] = 0.2
			m["gap"] = 1.6
			_add_body(t, CapsuleShape3D.new(), 0.3, 1.7)
		else:
			var kind := "sela" if tipo == "sela_cavaleiro" else tipo
			var mu := MulaV5.nova(kind, seed_k)
			add_child(mu)
			mu.build(kind, seed_k, sounds)
			m["node"] = mu
			m["half"] = 0.75
			m["gap"] = 2.7
			if tipo == "sela_cavaleiro":
				var r := Tropeiro.new()
				r.build(seed_k + 3)
				mu.attach_rider(r)
				r.set_riding()
				tropeiros.append(r)
				m["rider"] = r
				_riders.append({"node": r, "m": m, "prev": Vector2.INF})
			_add_body(mu, BoxShape3D.new(), 0.0, 0.0)
		if not members.is_empty():
			d += (float(members[members.size() - 1]["gap"]) + float(m["gap"])) * 0.5
		m["D"] = d
		m["prev"] = Vector2.INF
		members.append(m)

	_whistle = AudioStreamPlayer3D.new()

	_whistle.bus = "Efeitos"
	_whistle.stream = sounds["whistle"]
	_whistle.unit_size = 5.0
	_whistle.max_distance = 60.0
	_whistle.volume_db = -8.0
	tropeiros[0].add_child(_whistle)
	_whistle.position = Vector3(0, 1.6, 0)

	_max_hist = int((d + 10.0) / STEP) + 20
	place_at(start_frac)


## Coloca a tropa num ponto da trilha (fração 0..1), com a fila já formada atrás.
func place_at(frac: float) -> void:
	end_camp_now()
	var span := (_max_hist + 1) * STEP
	cs = clampf(frac * _total, span * (1.0 if dir > 0.0 else 0.0) + 1.0, _total - span * (0.0 if dir > 0.0 else 1.0) - 1.0)
	lead_pos = _carrot(cs)
	var ahead := _carrot(cs + dir * 2.0) - lead_pos
	lead_yaw = atan2(-ahead.x, -ahead.y)
	speed = 0.0
	rest = 0.0
	_hist.clear()
	for k in range(_max_hist, 0, -1):
		_hist.append(_carrot(cs - dir * k * STEP))
	_hist.append(lead_pos)
	for m in members:
		m["prev"] = Vector2.INF
	_place_members(0.0, true)


func _add_body(node: Node3D, shape: Shape3D, r: float, h: float) -> void:
	var body := AnimatableBody3D.new()
	var cs_node := CollisionShape3D.new()
	if shape is CapsuleShape3D:
		(shape as CapsuleShape3D).radius = r
		(shape as CapsuleShape3D).height = h
		cs_node.position.y = h * 0.5
	else:
		(shape as BoxShape3D).size = Vector3(0.75, 1.6, 2.0)
		cs_node.position = Vector3(0, 0.9, -0.1)
	cs_node.shape = shape
	body.add_child(cs_node)
	node.add_child(body)


# ---------------------------------------------------------------- trilha

func _trail_at(s: float) -> Vector2:
	s = clampf(s, 0.0, _total)
	var lo := 0
	var hi := _cum.size() - 1
	while hi - lo > 1:
		var mid := (lo + hi) >> 1
		if _cum[mid] < s:
			lo = mid
		else:
			hi = mid
	var seg := _cum[hi] - _cum[lo]
	var f := 0.0 if seg < 0.0001 else (s - _cum[lo]) / seg
	return _trail[lo].lerp(_trail[hi], f)


## Ponto-alvo na trilha, deslocado para a "mão" (lado direito de quem anda).
func _carrot(s: float) -> Vector2:
	var p := _trail_at(s)
	var t := (_trail_at(s + 1.5) - _trail_at(s - 1.5)) * dir
	if t.length() < 0.001:
		return p
	t = t.normalized()
	return p + Vector2(-t.y, t.x) * lane


func _hist_at(D: float) -> Vector2:
	var fwd := Vector2(-sin(lead_yaw), -cos(lead_yaw))
	if D <= 0.0:
		return lead_pos + fwd * -D
	var last := _hist.size() - 1
	var d0 := lead_pos.distance_to(_hist[last])
	if D <= d0:
		return lead_pos.lerp(_hist[last], D / d0)
	var k := (D - d0) / STEP
	var i := last - int(k)
	if i <= 0:
		return _hist[0]
	return _hist[i].lerp(_hist[i - 1], k - int(k))


# ---------------------------------------------------------------- simulação

func _physics_process(dt: float) -> void:
	if world == null:
		return
	var pp := player.global_position
	var pxz := Vector2(pp.x, pp.z)

	# O guia para se o jogador estiver na frente de alguém da tropa.
	blocked = false
	if pxz.distance_to(lead_pos) < 40.0:
		for m in members:
			var node: Node3D = m["node"]
			var c := Vector2(node.global_position.x, node.global_position.z)
			var f := Vector2(-node.global_basis.z.x, -node.global_basis.z.z).normalized()
			var to := pxz - c
			if to.length() < float(m["half"]) + 1.4 and to.dot(f) > 0.0:
				blocked = true
				break

	var target := base_speed
	if rest > 0.0:
		rest -= dt
		target = 0.0
	if blocked:
		target = 0.0
	_update_pouso(dt)
	if pouso_state != "":
		target = 0.0

	# Avança a cenoura; nas pontas da trilha, descansa e inverte.
	# Com o Iapó cheio, a cenoura não passa do ponto de espera antes do vau.
	var c := _carrot(cs)
	var guard := 0
	holding = false
	while lead_pos.distance_to(c) < LOOK and guard < 64:
		guard += 1
		var ncs := cs + dir * 0.5
		if ncs <= 0.0 or ncs >= _total:
			dir = -dir
			rest = 14.0
			break
		if flood and _would_enter_ford(ncs):
			holding = true
			break
		cs = ncs
		c = _carrot(cs)
	if holding and lead_pos.distance_to(c) < LOOK * 0.7:
		target = 0.0

	var to_c := c - lead_pos
	var desired := atan2(-to_c.x, -to_c.y)
	var err := wrapf(desired - lead_yaw, -PI, PI)
	if speed > 0.05 or rest <= 0.0:
		lead_yaw += clampf(err, -TURN_RATE * dt, TURN_RATE * dt)
	var align := clampf(cos(err), 0.2, 1.0)
	speed = move_toward(speed, target * align, dt * 1.2)
	lead_pos += Vector2(-sin(lead_yaw), -cos(lead_yaw)) * speed * dt

	# Grava o rastro a passos fixos.
	var last := _hist[_hist.size() - 1]
	while lead_pos.distance_to(last) >= STEP:
		last = last + (lead_pos - last).normalized() * STEP
		_hist.append(last)
	if _hist.size() > _max_hist + 40:
		_hist = _hist.slice(_hist.size() - _max_hist)

	var dist_player := pxz.distance_to(lead_pos)
	_place_members(dt, false)
	_social(pp, dist_player, dt)


func _place_members(dt: float, first: bool) -> void:
	var pp := player.global_position if player else Vector3.ZERO
	var far := Vector2(pp.x, pp.z).distance_to(lead_pos)
	var show := far < HIDE_DIST
	for m in members:
		var node: Node3D = m["node"]
		node.visible = show
		var D: float = m["D"]
		var hl: float = m["half"]
		var front := _hist_at(D - hl)
		var back := _hist_at(D + hl)
		var center := (front + back) * 0.5
		var fwd := front - back
		var yaw := lead_yaw if fwd.length() < 0.001 else atan2(-fwd.x, -fwd.y)
		var hf := world.height_at(front.x, front.y)
		var hb := world.height_at(back.x, back.y)
		var pitch := atan2(hf - hb, hl * 2.0) if hl > 0.3 else 0.0
		var y := (hf + hb) * 0.5
		m["line"] = Vector3(center.x, yaw, center.y)
		if camp_blend > 0.0 and m.has("slot"):
			# Entre a fila e o lugar no pouso.
			var f := smoothstep(0.0, 1.0, camp_blend)
			var sx: Transform3D = m["slot"]
			var sp := Vector2(sx.origin.x, sx.origin.z)
			center = center.lerp(sp, f)
			yaw = lerp_angle(yaw, sx.basis.get_euler().y, f)
			pitch *= 1.0 - f
			y = lerpf(y, world.height_at(center.x, center.y), f)
		node.global_transform = Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), Vector3(center.x, y, center.y))
		var prev: Vector2 = m["prev"]
		var moved := 0.0 if (first or prev == Vector2.INF) else center.distance_to(prev)
		m["prev"] = center
		if first or not show:
			continue
		var detail := Vector2(pp.x, pp.z).distance_to(center) < ANIM_DIST
		node.call("animate", moved, dt, detail)
	_place_riders(dt, first, show)


## Quem vinha montado desce ao lado da mula e caminha até o fogo.
func _place_riders(dt: float, first: bool, show: bool) -> void:
	for rd in _riders:
		var r: Tropeiro = rd["node"]
		if r.riding:
			rd["prev"] = Vector2.INF
			continue
		var m: Dictionary = rd["m"]
		var line: Vector3 = m.get("line", Vector3.ZERO)
		var lyaw := line.y
		var lp := Vector2(line.x, line.z) + Vector2(cos(lyaw), -sin(lyaw)) * 0.9
		var p := lp
		var yaw := lyaw
		if rd.has("slot"):
			var f := smoothstep(0.0, 1.0, camp_blend)
			var sx: Transform3D = rd["slot"]
			p = lp.lerp(Vector2(sx.origin.x, sx.origin.z), f)
			yaw = lerp_angle(lyaw, sx.basis.get_euler().y, f)
		r.global_transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, world.height_at(p.x, p.y), p.y))
		var prev: Vector2 = rd["prev"]
		var moved := 0.0 if (first or prev == Vector2.INF) else p.distance_to(prev)
		rd["prev"] = p
		r.visible = show
		if show and not first:
			r.animate(moved, dt, true)


func _social(pp: Vector3, dist_player: float, dt: float) -> void:
	var lamps := night > 0.35
	for k in tropeiros.size():
		var t := tropeiros[k]
		if k == 0 or k == tropeiros.size() - 1:
			t.set_lantern(lamps)
		var d := t.global_position.distance_to(pp)
		t.look_at_world(pp + Vector3(0, 1.4, 0), d < 9.0)
		var cd: float = _talk_cd.get(k, 0.0)
		cd -= dt
		if d < 6.5 and cd <= 0.0 and not t.is_speaking():
			t.say(_fala(k))
			cd = _rng.randf_range(14.0, 22.0)
			if not _greeted:
				t.gesto("aceno")   # o primeiro cumprimento da tropa vem com um aceno
				_greeted = true
				_whistle.play()
		_talk_cd[k] = cd
	if dist_player > 60.0:
		_greeted = false


func _fala(k: int) -> String:
	if not _greeted or _rng.randf() < 0.3:
		if hour >= 18.0 or hour < 5.0:
			return "Boa noite, vivente!" if k == 0 else "Noite boa pra viajar, com essa lua."
		elif hour >= 12.0:
			return "Boa tarde! Vai pro pouso também?" if k == 0 else "Boa tarde, moço!"
		return "Bom dia! Tempo bom pra tropear."
	if pouso_state == "acampado" and (_rng.randf() < 0.35 or not rumor.is_valid()):
		return FALAS_POUSO[_rng.randi() % FALAS_POUSO.size()]
	if blocked and _rng.randf() < 0.3:
		return "Arreda um pouquinho, que a tropa vai passar!"
	if holding:
		return "O Iapó encheu. Daqui ninguém passa até a água baixar."
	if rumor.is_valid():
		return str(rumor.call())
	return FALAS[_rng.randi() % FALAS.size()]


func leader() -> Node3D:
	return members[0]["node"]


# ---------------------------------------------------------------- pouso noturno

## Monta (escondido) o fogo do pouso: pedras, lenha, chamas, luz e troncos
## para sentar. `res` são os recursos de partículas da fogueira.
func set_fire(res: Dictionary, crackle: AudioStream) -> void:
	pouso = Node3D.new()
	pouso.name = "Pouso"
	pouso.visible = false
	add_child(pouso)
	var stone := Color(0.42, 0.4, 0.37)
	for k in 9:
		var a := TAU * k / 9.0
		var st := MeshInstance3D.new()
		st.mesh = Rig.sphere(0.13, 0.17, stone.darkened(0.1 * (k % 3)), 8)
		st.position = Vector3(cos(a) * 0.52, 0.05, sin(a) * 0.52)
		pouso.add_child(st)
	for k in 3:
		var lg := MeshInstance3D.new()
		lg.mesh = Rig.cyl(0.06, 0.07, 0.8, Color(0.3, 0.2, 0.12), 7)
		lg.transform = Transform3D(Basis(Vector3.UP, k * TAU / 3.0) * Basis(Vector3.RIGHT, 1.15), Vector3(0, 0.16, 0))
		pouso.add_child(lg)
	var embers := MeshInstance3D.new()
	embers.mesh = Rig.sphere(0.22, 0.1, Color(1.0, 0.35, 0.08), 8)
	(embers.mesh as SphereMesh).material = Rig.mat(Color(1.0, 0.35, 0.08), 0.6, 2.0)
	embers.position = Vector3(0, 0.04, 0)
	pouso.add_child(embers)

	_fire_light = OmniLight3D.new()
	_fire_light.light_color = Color(1.0, 0.55, 0.22)
	_fire_light.light_energy = 0.0
	_fire_light.omni_range = 11.0
	_fire_light.omni_attenuation = 1.4
	_fire_light.shadow_enabled = true
	_fire_light.distance_fade_enabled = true
	_fire_light.distance_fade_begin = 90.0
	_fire_light.distance_fade_length = 30.0
	_fire_light.position = Vector3(0, 0.8, 0)
	pouso.add_child(_fire_light)
	for spec in [["flame", 40, 0.9, 0.15, 5.0], ["spark", 12, 2.0, 0.3, 8.0], ["smoke", 10, 5.0, 0.8, 12.0]]:
		var gp := GPUParticles3D.new()
		gp.amount = int(spec[1])
		gp.lifetime = float(spec[2])
		gp.position = Vector3(0, float(spec[3]), 0)
		gp.process_material = res[str(spec[0]) + "_pm"]
		gp.draw_pass_1 = res[str(spec[0]) + "_quad"]
		var h := float(spec[4])
		gp.visibility_aabb = AABB(Vector3(-h * 0.5, -1, -h * 0.5), Vector3(h, h, h))
		gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gp.emitting = false
		pouso.add_child(gp)
		_fire_fx.append(gp)
	_crackle = AudioStreamPlayer3D.new()
	_crackle.bus = "Efeitos"
	_crackle.stream = crackle
	_crackle.unit_size = 4.0
	_crackle.max_distance = 40.0
	_crackle.volume_db = -6.0
	_crackle.position = Vector3(0, 0.4, 0)
	pouso.add_child(_crackle)

	# Lugares no referencial do pouso: -Z aponta para longe da trilha.
	# Tropeiros em arco do lado de lá do fogo, de frente para ele (e para a trilha).
	var n := tropeiros.size()
	for k in n:
		var a := (k - (n - 1) * 0.5) * 1.15
		var d := Vector3(sin(a), 0, -cos(a))
		var yaw := PI - a
		var xf := Transform3D(Basis(Vector3.UP, yaw), d * 1.7)
		_local_slots_t.append(xf)
		var seat := MeshInstance3D.new()
		seat.mesh = Rig.cyl(0.17, 0.17, 0.75, Color(0.36, 0.25, 0.15), 8)
		seat.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, PI * 0.5), d * 1.75 + Vector3(0, 0.17, 0))
		pouso.add_child(seat)
	# Mulas amarradas dos dois lados, de cabeça para o mato.
	var nm := 0
	for m in members:
		if str(m["tipo"]) != "tropeiro":
			var side := 1.0 if nm % 2 == 0 else -1.0
			_local_slots_m.append(Transform3D(Basis(), Vector3(side * (2.7 + floorf(nm / 2.0) * 1.3), 0, -0.7)))
			nm += 1
	# Estacas da corda de amarrar.
	for sd in [-1.0, 1.0]:
		var side: float = sd
		var x0 := side * 2.0
		var x1 := side * (2.7 + floorf((nm - 1) / 2.0) * 1.3)
		for x in [x0, x1]:
			var stake := MeshInstance3D.new()
			stake.mesh = Rig.cyl(0.035, 0.045, 1.2, Color(0.3, 0.2, 0.12), 6)
			stake.position = Vector3(x, 0.55, -1.9)
			pouso.add_child(stake)
		var rope := MeshInstance3D.new()
		rope.mesh = Rig.box(Vector3(absf(x1 - x0), 0.02, 0.02), Color(0.55, 0.47, 0.33))
		rope.position = Vector3((x0 + x1) * 0.5, 1.05, -1.9)
		pouso.add_child(rope)


func _update_pouso(dt: float) -> void:
	if pouso == null:
		return
	if night < 0.2:
		camped_tonight = false
	match pouso_state:
		"":
			if _ember_t > 0.0:
				_ember_t -= dt
				if _ember_t <= 0.0:
					pouso.visible = false
			_camp_retry -= dt
			# Rio cheio: a tropa que chega ao vau pousa no rancho do Iapó e espera.
			if flood and holding and _try_rancho():
				flood_camp = true
				return
			if not camped_tonight and night > CAMP_NIGHT and rest <= 0.0 and _camp_retry <= 0.0:
				# Pousa no rancho onde estiver; se não houver rancho pela frente,
				# acampa na beira da trilha mesmo.
				if not _try_rancho() and _next_rancho() < 0 and not _try_camp():
					_camp_retry = 6.0
				elif pouso_state == "":
					_camp_retry = 1.0
		"indo":
			if speed < 0.1:
				camp_blend = minf(camp_blend + dt / CAMP_BLEND, 1.0)
			if camp_blend >= 1.0:
				pouso_state = "acampado"
				camp_timer = camp_time
				for t in tropeiros:
					t.set_sitting(true)
				_light(true)
		"acampado":
			camp_timer -= dt
			if flood_camp:
				if not flood:
					flood_camp = false
					_leave_camp()
			elif camp_timer <= 0.0 or night < 0.3:
				_leave_camp()
		"saindo":
			camp_blend = maxf(camp_blend - dt / CAMP_BLEND, 0.0)
			if camp_blend <= 0.0:
				_remount()
				pouso_state = ""
				_ember_t = 25.0
	if _fire_light and _fire_light.light_energy > 0.01 and pouso_state == "acampado":
		var t := Time.get_ticks_msec() * 0.001
		_fire_light.light_energy = 1.6 * (0.85 + sin(t * 9.0) * 0.06 + sin(t * 23.0 + 1.3) * 0.05 + sin(t * 3.1) * 0.05)


func _would_enter_ford(ncs: float) -> bool:
	if ford_cum < 0.0:
		return false
	if dir > 0.0:
		var a := ford_cum - FORD_HOLD
		return cs <= a and ncs > a
	var b := ford_cum + FORD_HOLD
	return cs >= b and ncs < b


## Índice do próximo rancho no sentido da viagem (ou -1).
func _next_rancho() -> int:
	var best := -1
	var bd := INF
	for i in ranchos.size():
		var d := (float(ranchos[i]["cum"]) - cs) * dir
		if d > -RANCHO_REACH and d < bd:
			bd = d
			best = i
	return best


## Chegou a um rancho: a tropa pousa no terreiro dele.
func _try_rancho() -> bool:
	var i := _next_rancho()
	if i < 0 or absf(float(ranchos[i]["cum"]) - cs) > RANCHO_REACH:
		return false
	var p: Vector3 = ranchos[i]["pos"]
	var away := -(ranchos[i]["facing"] as Vector3)
	_start_camp(Vector2(p.x, p.z), atan2(-away.x, -away.z))
	return true


## Procura um lugar plano, seco e aberto ao lado da trilha, perto do meio da tropa.
func _try_camp() -> bool:
	if cs < 60.0 or cs > _total - 60.0:
		return false
	for off in [6.0, 16.0, -2.0, 26.0, -12.0, 36.0]:
		var s: float = cs - dir * off
		var p := _trail_at(s)
		var t := (_trail_at(s + 2.0) - _trail_at(s - 2.0)) * dir
		if t.length() < 0.001:
			continue
		t = t.normalized()
		for side in [1.0, -1.0]:
			var nrm: Vector2 = Vector2(-t.y, t.x) * side
			var c: Vector2 = p + nrm * CAMP_OFF
			var yaw := atan2(-nrm.x, -nrm.y)
			if _camp_ok(c, yaw):
				_start_camp(c, yaw)
				return true
	return false


func _camp_ok(c: Vector2, yaw: float) -> bool:
	if not world.in_bounds(c.x, c.y, 30.0):
		return false
	if world.trail_dist_at(c.x, c.y) < CAMP_OFF * 0.7:
		return false
	for sp in world.site_points:
		if Vector2(sp.x - c.x, sp.z - c.y).length() < 35.0:
			return false
	var hc := world.height_at(c.x, c.y)
	var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(c.x, 0, c.y))
	var pts: Array[Vector3] = [Vector3.ZERO]
	for sx in _local_slots_t:
		pts.append(sx.origin)
	for sx in _local_slots_m:
		pts.append(sx.origin)
		pts.append(sx.origin + Vector3(0, 0, -1.0))
		pts.append(sx.origin + Vector3(0, 0, 1.0))
	for lp in pts:
		var g := xf * lp
		var h := world.height_at(g.x, g.z)
		if h < world.water_level + 0.35 or absf(h - hc) > 1.1:
			return false
		if world.sample(world.forest, g.x, g.z) > 0.45:
			return false
		if world.trail_dist_at(g.x, g.z) < 3.0:
			return false
	return true


func _start_camp(c: Vector2, yaw: float) -> void:
	pouso_state = "indo"
	camped_tonight = true
	camp_blend = 0.0
	_ember_t = 0.0
	camp_center = Vector3(c.x, world.height_at(c.x, c.y), c.y)
	pouso.global_transform = Transform3D(Basis(Vector3.UP, yaw), camp_center)
	pouso.visible = true
	_light(false)
	var gx := pouso.global_transform
	var ti := 0
	var mi := 0
	for m in members:
		if str(m["tipo"]) == "tropeiro":
			m["slot"] = gx * _local_slots_t[ti]
			ti += 1
		else:
			m["slot"] = gx * _local_slots_m[mi]
			mi += 1
	for rd in _riders:
		var r: Tropeiro = rd["node"]
		rd["slot"] = gx * _local_slots_t[ti]
		ti += 1
		# Desce da mula.
		r.reparent(self, true)
		r.set_riding(false)
		rd["prev"] = Vector2.INF


func _leave_camp() -> void:
	pouso_state = "saindo"
	for t in tropeiros:
		t.set_sitting(false)
	_light(false)
	if _whistle:
		_whistle.play()


func _light(on: bool) -> void:
	for gp in _fire_fx:
		gp.emitting = on
	if on:
		_fire_light.light_energy = 1.6
		_crackle.play()
	else:
		var tw := create_tween()
		tw.tween_property(_fire_light, "light_energy", 0.12 if pouso_state == "saindo" else 0.0, 2.5)
		_crackle.stop()


func _remount() -> void:
	for rd in _riders:
		var r: Tropeiro = rd["node"]
		if r.riding:
			continue
		var mu: Mule = (rd["m"] as Dictionary)["node"]
		r.get_parent().remove_child(r)
		mu.attach_rider(r)
		r.set_riding(true)
		r.visible = true
	for m in members:
		m.erase("slot")
	for rd in _riders:
		rd.erase("slot")


## Acampa já, com todos nos lugares e o fogo aceso (para capturas de tela).
func camp_now() -> bool:
	if not _try_camp():
		return false
	camp_blend = 1.0
	pouso_state = "acampado"
	camp_timer = camp_time
	for t in tropeiros:
		t.set_sitting(true)
	_light(true)
	return true


## Desfaz o pouso na hora (usado ao reposicionar a tropa).
func end_camp_now() -> void:
	flood_camp = false
	if pouso_state == "" and camp_blend <= 0.0:
		return
	for t in tropeiros:
		t.set_sitting(false)
	camp_blend = 0.0
	pouso_state = ""
	_remount()
	if pouso:
		for gp in _fire_fx:
			gp.emitting = false
		_fire_light.light_energy = 0.0
		_crackle.stop()
		pouso.visible = false


func is_camped() -> bool:
	return pouso_state == "acampado"
