class_name Caravan
extends Node3D
## Uma tropa percorrendo a trilha: o guia segue uma "cenoura" que corre
## pela trilha (com mão de direção, para tropas que se cruzam passarem lado a lado);
## os demais seguem o rastro do guia, como uma fila de verdade.
## Nas pontas da trilha a tropa descansa e volta pelo outro lado.

const STEP := 0.25
const LANE := 1.5
const LOOK := 3.5
const TURN_RATE := 0.9         # rad/s
const ANIM_DIST := 160.0
const HIDE_DIST := 480.0

const FALAS := [
	"Ôôô, tropa! Devagar, que o caminho é comprido.",
	"O Pouso do Iapó fica mais adiante, vivente.",
	"Cuidado no vau, que a água sobe ligeiro.",
	"Essa madrinha conhece o caminho melhor do que eu.",
	"Já achou as histórias que deixaram nos pousos?",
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

var members: Array[Dictionary] = []
var tropeiros: Array[Tropeiro] = []
var dir := 1.0
var cs := 0.0
var lead_pos := Vector2.ZERO
var lead_yaw := 0.0
var speed := 0.0
var rest := 0.0
var blocked := false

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
			var mu := Mule.new()
			add_child(mu)
			var kind := "sela" if tipo == "sela_cavaleiro" else tipo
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
			_add_body(mu, BoxShape3D.new(), 0.0, 0.0)
		if not members.is_empty():
			d += (float(members[members.size() - 1]["gap"]) + float(m["gap"])) * 0.5
		m["D"] = d
		m["prev"] = Vector2.INF
		members.append(m)

	_whistle = AudioStreamPlayer3D.new()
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
	return p + Vector2(-t.y, t.x) * LANE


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

	# Avança a cenoura; nas pontas da trilha, descansa e inverte.
	var c := _carrot(cs)
	var guard := 0
	while lead_pos.distance_to(c) < LOOK and guard < 64:
		guard += 1
		var ncs := cs + dir * 0.5
		if ncs <= 0.0 or ncs >= _total:
			dir = -dir
			rest = 14.0
			break
		cs = ncs
		c = _carrot(cs)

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
		node.global_transform = Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0.0)), Vector3(center.x, (hf + hb) * 0.5, center.y))
		var prev: Vector2 = m["prev"]
		var moved := 0.0 if (first or prev == Vector2.INF) else center.distance_to(prev)
		m["prev"] = center
		if first or not show:
			continue
		var detail := Vector2(pp.x, pp.z).distance_to(center) < ANIM_DIST
		node.call("animate", moved, dt, detail)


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
	if blocked:
		return "Arreda um pouquinho, que a tropa vai passar!"
	return FALAS[_rng.randi() % FALAS.size()]


func leader() -> Node3D:
	return members[0]["node"]
