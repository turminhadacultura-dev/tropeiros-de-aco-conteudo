class_name Espera
extends Node3D
## Tropeiros esperando o rio baixar: sentados em volta de um fogo, com as
## mulas amarradas ao lado. Só aparecem durante a enchente do Iapó.
## Conversam com o jogador quando ele chega perto (notícias do caminho).

var tropeiros: Array[Tropeiro] = []
var mules: Array[Mule] = []
var player: Node3D
var news: Callable
var active := false
var _fx: Array[GPUParticles3D] = []
var _light: OmniLight3D
var _cd := {}
var _rng := RandomNumberGenerator.new()


## `n_t` tropeiros e `n_m` mulas; o fogo fica na origem.
func build(n_t: int, n_m: int, seed_value: int, sounds: Dictionary, fire_res: Dictionary, crackle: AudioStream) -> void:
	_rng.seed = seed_value
	for k in 7:
		var a := TAU * k / 7.0
		var st := MeshInstance3D.new()
		st.mesh = Rig.sphere(0.13, 0.16, Color(0.4, 0.38, 0.35), 8)
		st.position = Vector3(cos(a) * 0.5, 0.05, sin(a) * 0.5)
		add_child(st)
	for k in n_t:
		var a := TAU * k / n_t + _rng.randf_range(-0.15, 0.15)
		var d := Vector3(sin(a), 0, cos(a))
		var t := Tropeiro.new()
		# A tropeira e o tropeiro de espera (modelos do Blender) se revezam em volta do fogo.
		t.modelo_nome = "tropeira_espera" if k % 2 == 0 else "tropeiro_espera"
		add_child(t)
		t.build(seed_value * 13 + k * 7)
		t.position = d * 1.8
		t.rotation.y = atan2(d.x, d.z)   # de frente para o fogo
		t.set_sitting(true)
		tropeiros.append(t)
		var seat := MeshInstance3D.new()
		seat.mesh = Rig.cyl(0.17, 0.17, 0.75, Color(0.36, 0.25, 0.15), 8)
		seat.transform = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.BACK, PI * 0.5), d * 1.85 + Vector3(0, 0.17, 0))
		add_child(seat)
	for k in n_m:
		var tipo := "carga" if k % 3 != 0 else "madrinha"
		var mu := MulaV5.nova(tipo, seed_value * 17 + k * 5)
		add_child(mu)
		mu.build(tipo, seed_value * 17 + k * 5, sounds)
		mu.position = Vector3(4.0 + floorf(k / 2.0) * 1.4, 0, -2.0 + (k % 2) * 4.0)
		mu.rotation.y = PI * 0.5 + _rng.randf_range(-0.3, 0.3)
		mules.append(mu)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.55, 0.22)
	_light.omni_range = 10.0
	_light.light_energy = 0.0
	_light.distance_fade_enabled = true
	_light.distance_fade_begin = 80.0
	_light.distance_fade_length = 20.0
	_light.position = Vector3(0, 0.8, 0)
	add_child(_light)
	for spec in [["flame", 36, 0.9, 0.15, 5.0], ["smoke", 10, 5.0, 0.8, 12.0]]:
		var gp := GPUParticles3D.new()
		gp.amount = int(spec[1])
		gp.lifetime = float(spec[2])
		gp.position = Vector3(0, float(spec[3]), 0)
		gp.process_material = fire_res[str(spec[0]) + "_pm"]
		gp.draw_pass_1 = fire_res[str(spec[0]) + "_quad"]
		var h := float(spec[4])
		gp.visibility_aabb = AABB(Vector3(-h * 0.5, -1, -h * 0.5), Vector3(h, h, h))
		gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gp.emitting = false
		add_child(gp)
		_fx.append(gp)
	var snd := AudioStreamPlayer3D.new()
	snd.bus = "Efeitos"
	snd.stream = crackle
	snd.unit_size = 4.0
	snd.max_distance = 35.0
	snd.volume_db = -6.0
	snd.autoplay = true
	add_child(snd)
	set_active(false)


func set_active(on: bool) -> void:
	active = on
	visible = on
	for gp in _fx:
		gp.emitting = on
	set_process(on)


func _process(dt: float) -> void:
	if player == null:
		return
	var pp := player.global_position
	var near := global_position.distance_to(pp) < 40.0
	var t := Time.get_ticks_msec() * 0.001
	_light.light_energy = (1.5 + sin(t * 9.0) * 0.1 + sin(t * 23.0) * 0.08) if near or global_position.distance_to(pp) < 90.0 else 0.0
	if not near:
		return
	for k in tropeiros.size():
		var tr := tropeiros[k]
		var d := tr.global_position.distance_to(pp)
		tr.look_at_world(pp + Vector3(0, 1.4, 0), d < 8.0)
		tr.animate(0.0, dt, d < 30.0)
		var cd: float = _cd.get(k, _rng.randf_range(0.0, 3.0))
		cd -= dt
		if d < 6.5 and cd <= 0.0 and not tr.is_speaking():
			var text := str(news.call()) if news.is_valid() else "O rio encheu. Agora é esperar."
			tr.say(text, 5.5)
			cd = _rng.randf_range(10.0, 18.0)
		_cd[k] = cd
	for mu in mules:
		mu.animate(0.0, dt, true)
