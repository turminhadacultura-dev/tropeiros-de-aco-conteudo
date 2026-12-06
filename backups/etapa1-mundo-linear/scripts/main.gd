extends Node3D
## Caminho das Tropas: orquestra a geração do mundo, o estado do jogo,
## a interação com as obras, o salvamento e o modo de captura de tela.

enum State { LOADING, TITLE, PLAYING, VIEWER, JOURNAL, PAUSED, ENDING }

const SEED := 1771
const SAVE_PATH := "user://progresso.cfg"
var save_path := SAVE_PATH
const GRASS_RADIUS := 36.0
const GRASS_SPACING := 0.38

var state := State.LOADING
var world: WorldGen
var ui: GameUI
var player: Player
var day: DayCycle
var ambience: Ambience
var sites: Array[CampSite] = []
var caravans: Array[Caravan] = []
var obras: Array = []
var textures: Array[Texture2D] = []
var collected: Array[bool] = []

var _noise_tex: NoiseTexture2D
var _mats := {}
var _grass: MultiMeshInstance3D
var _grass_mat: ShaderMaterial
var _fireflies: GPUParticles3D
var _env: Environment
var _focus: CampSite
var _viewer_return := State.PLAYING
var _lantern_hint_shown := false
var _save_timer := 0.0
var _args := {}


func _ready() -> void:
	_parse_args()
	_setup_input()
	ui = GameUI.new()
	add_child(ui)
	ui.start_pressed.connect(_start_game)
	ui.restart_pressed.connect(_restart)
	ui.resume_pressed.connect(_resume)
	ui.quit_pressed.connect(_quit)
	ui.sensitivity_changed.connect(func(v: float) -> void: player.mouse_sens = v)
	ui.volume_changed.connect(func(v: float) -> void: AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.0001))))
	ui.journal_pick.connect(_on_journal_pick)
	await _generate()


# ================================================================ geração

func _step(text: String) -> void:
	ui.set_loading(text)
	await get_tree().process_frame
	await get_tree().process_frame


func _generate() -> void:
	var t0 := Time.get_ticks_msec()
	_load_obras()
	await _step("Erguendo as coxilhas...")
	world = WorldGen.new(SEED)
	world.gen_layout()
	world.gen_heights()
	await _step("Enchendo as lagoas e abrindo a trilha dos tropeiros...")
	world.gen_water()
	world.gen_stream()
	world.gen_trail()
	world.gen_sites(obras.size())
	await _step("Moldando o terreno...")
	_make_materials()
	var terrain := Node3D.new()
	terrain.name = "Terrain"
	add_child(terrain)
	TerrainBuilder.build(world, terrain, _mats["terrain"])
	TerrainBuilder.build_water(world, terrain, _mats["water"])
	await _step("Plantando araucárias...")
	var veg := Vegetation.new()
	veg.name = "Vegetation"
	add_child(veg)
	veg.build(world, _mats)
	await _step("Acendendo as fogueiras...")
	_build_sky()
	_build_player()
	_build_grass()
	_build_fireflies()
	_build_sites()
	_build_start_sign()
	await _step("Arreando as tropas...")
	_build_caravans()
	ambience = Ambience.new()
	add_child(ambience)
	var has_save := _load_progress()
	print("Mundo gerado em %d ms" % (Time.get_ticks_msec() - t0))

	if _args.has("shot"):
		await _run_shot()
		return
	if _args.has("selftest"):
		await _run_selftest()
		return
	state = State.TITLE
	ui.show_title(has_save)


func _load_obras() -> void:
	var f := FileAccess.open("res://data/obras.json", FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	obras = parsed as Array
	for o in obras:
		var d := o as Dictionary
		textures.append(load(str(d["arquivo"])) as Texture2D)
		collected.append(false)


func _noise(seed_value: int, freq: float, size: int = 512, normal_map: bool = false) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.seed = seed_value
	n.frequency = freq
	n.fractal_octaves = 4
	var t := NoiseTexture2D.new()
	t.width = size
	t.height = size
	t.seamless = true
	t.noise = n
	if normal_map:
		t.as_normal_map = true
		t.bump_strength = 3.0
	return t


func _tree_mat(a: Color, b: Color, sway: float, start: float, span: float, rough: float, back: float, detail: Vector2) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/tree.gdshader")
	m.set_shader_parameter("albedo", a)
	m.set_shader_parameter("albedo2", b)
	m.set_shader_parameter("sway", sway)
	m.set_shader_parameter("sway_start", start)
	m.set_shader_parameter("sway_span", span)
	m.set_shader_parameter("roughness", rough)
	m.set_shader_parameter("backlight", back)
	m.set_shader_parameter("detail_scale", detail)
	m.set_shader_parameter("noise_tex", _noise_tex)
	return m


func _std(color: Color, rough: float = 0.9, double_sided: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.vertex_color_use_as_albedo = false
	if double_sided:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _make_materials() -> void:
	_noise_tex = _noise(7, 0.012)
	var terrain := ShaderMaterial.new()
	terrain.shader = load("res://shaders/terrain.gdshader")
	terrain.set_shader_parameter("noise_tex", _noise_tex)
	terrain.set_shader_parameter("water_level", world.water_level)
	_mats["terrain"] = terrain

	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/water.gdshader")
	water.set_shader_parameter("normal_a", _noise(21, 0.02, 256, true))
	water.set_shader_parameter("normal_b", _noise(33, 0.03, 256, true))
	_mats["water"] = water

	_mats["bark"] = _tree_mat(Color(0.47, 0.36, 0.29), Color(0.4, 0.31, 0.25), 0.22, 11.0, 10.0, 0.95, 0.0, Vector2(3.0, 0.7))
	_mats["leaves"] = _tree_mat(Color(0.2, 0.31, 0.12), Color(0.29, 0.37, 0.14), 0.22, 11.0, 10.0, 0.8, 0.5, Vector2(2.0, 2.0))
	_mats["young_bark"] = _tree_mat(Color(0.45, 0.35, 0.27), Color(0.4, 0.31, 0.24), 0.1, 2.0, 8.0, 0.95, 0.0, Vector2(3.0, 0.7))
	_mats["young_leaves"] = _tree_mat(Color(0.24, 0.37, 0.14), Color(0.32, 0.43, 0.17), 0.1, 2.0, 8.0, 0.8, 0.5, Vector2(2.0, 2.0))
	_mats["bush"] = _tree_mat(Color(0.22, 0.33, 0.12), Color(0.36, 0.42, 0.16), 0.05, 0.0, 2.0, 0.8, 0.45, Vector2(2.0, 2.0))
	_mats["rock"] = _tree_mat(Color(0.5, 0.48, 0.45), Color(0.42, 0.41, 0.39), 0.0, 0.0, 1.0, 0.95, 0.0, Vector2(1.5, 1.5))

	_mats["wood"] = _std(Color(0.33, 0.25, 0.18))
	_mats["dark_wood"] = _std(Color(0.1, 0.07, 0.05))
	_mats["stone"] = _std(Color(0.42, 0.4, 0.38))
	_mats["canvas"] = _std(Color(0.7, 0.62, 0.48), 0.95, true)
	_mats["cloth"] = _std(Color(0.6, 0.52, 0.4), 0.95, true)


func _build_sky() -> void:
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/sky.gdshader")
	sky_mat.set_shader_parameter("cloud_noise", _noise(99, 0.008))
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.process_mode = Sky.PROCESS_MODE_REALTIME
	sky.radiance_size = Sky.RADIANCE_SIZE_256

	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.ssao_enabled = true
	_env.ssao_radius = 1.6
	_env.ssao_intensity = 1.6
	_env.glow_enabled = true
	_env.glow_intensity = 0.7
	_env.glow_bloom = 0.04
	_env.glow_hdr_threshold = 1.1
	_env.fog_enabled = true
	_env.fog_sky_affect = 0.25
	_env.fog_aerial_perspective = 0.35
	_env.volumetric_fog_enabled = true
	_env.volumetric_fog_length = 140.0
	_env.volumetric_fog_anisotropy = 0.6
	_env.volumetric_fog_ambient_inject = 0.25
	_env.adjustment_enabled = true
	_env.adjustment_saturation = 1.08
	_env.adjustment_contrast = 1.04
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 220.0
	sun.light_angular_distance = 0.6
	sun.shadow_blur = 1.2
	add_child(sun)
	var moon := DirectionalLight3D.new()
	moon.name = "Moon"
	moon.light_color = Color(0.62, 0.72, 1.0)
	moon.shadow_enabled = true
	moon.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	moon.directional_shadow_max_distance = 120.0
	moon.light_volumetric_fog_energy = 1.5
	add_child(moon)

	day = DayCycle.new()
	add_child(day)
	day.setup(sun, moon, _env, sky_mat)


func _build_player() -> void:
	player = Player.new()
	player.world = world
	add_child(player)
	player.steps = Ambience.make_steps(5)
	var k := 4
	var p := world.trail[k]
	var dir := world.trail_direction(k + 6)
	player.global_position = Vector3(p.x, world.height_at(p.x, p.z) + 0.3, p.z)
	player.rotation.y = atan2(-dir.x, -dir.z)


func _build_grass() -> void:
	_grass_mat = ShaderMaterial.new()
	_grass_mat.shader = load("res://shaders/grass.gdshader")
	_grass_mat.set_shader_parameter("heightmap", ImageTexture.create_from_image(world.height_image()))
	_grass_mat.set_shader_parameter("maskmap", ImageTexture.create_from_image(world.mask_image()))
	_grass_mat.set_shader_parameter("half_size", Vector2(WorldGen.HALF_X, WorldGen.HALF_Z))
	_grass_mat.set_shader_parameter("cell_res", WorldGen.RES)
	_grass_mat.set_shader_parameter("grid_n", Vector2(WorldGen.NX, WorldGen.NZ))
	_grass_mat.set_shader_parameter("spacing", GRASS_SPACING)
	_grass_mat.set_shader_parameter("radius", GRASS_RADIUS)
	_grass_mat.set_shader_parameter("water_level", world.water_level)
	_grass_mat.set_shader_parameter("noise_tex", _noise_tex)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = Flora.grass_clump(_grass_mat)
	var cells := int(GRASS_RADIUS * 2.0 / GRASS_SPACING)
	mm.instance_count = cells * cells
	var k := 0
	for j in cells:
		for i in cells:
			var x := -GRASS_RADIUS + i * GRASS_SPACING
			var z := -GRASS_RADIUS + j * GRASS_SPACING
			mm.set_instance_transform(k, Transform3D(Basis(), Vector3(x, 0, z)))
			k += 1
	_grass = MultiMeshInstance3D.new()
	_grass.name = "Grass"
	_grass.multimesh = mm
	_grass.custom_aabb = AABB(Vector3(-GRASS_RADIUS - 2, -100, -GRASS_RADIUS - 2), Vector3(GRASS_RADIUS * 2 + 4, 300, GRASS_RADIUS * 2 + 4))
	_grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_grass)


func _radial_tex() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t


func _particle_quad(size: float, color: Color, additive: bool, unshaded: bool) -> QuadMesh:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_color = color
	m.albedo_texture = _radial_tex()
	m.disable_receive_shadows = true
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.material = m
	return q


func _ramp(offsets: Array, colors: Array) -> GradientTexture1D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offsets)
	g.colors = PackedColorArray(colors)
	var t := GradientTexture1D.new()
	t.gradient = g
	return t


func _curve(points: Array[Vector2]) -> CurveTexture:
	var c := Curve.new()
	for p in points:
		c.add_point(p)
	var t := CurveTexture.new()
	t.curve = c
	return t


func _fire_resources() -> Dictionary:
	var flame := ParticleProcessMaterial.new()
	flame.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	flame.emission_sphere_radius = 0.22
	flame.direction = Vector3(0, 1, 0)
	flame.spread = 10.0
	flame.initial_velocity_min = 0.5
	flame.initial_velocity_max = 1.1
	flame.gravity = Vector3(0, 1.4, 0)
	flame.scale_min = 0.6
	flame.scale_max = 1.1
	flame.scale_curve = _curve([Vector2(0, 0.5), Vector2(0.25, 1.0), Vector2(1, 0.1)])
	flame.color_ramp = _ramp([0.0, 0.2, 0.55, 1.0], [Color(1, 0.85, 0.45, 1), Color(1, 0.5, 0.12, 1), Color(0.8, 0.18, 0.04, 0.6), Color(0.2, 0.04, 0.01, 0)])

	var spark := ParticleProcessMaterial.new()
	spark.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	spark.emission_sphere_radius = 0.3
	spark.direction = Vector3(0, 1, 0)
	spark.spread = 25.0
	spark.initial_velocity_min = 1.2
	spark.initial_velocity_max = 3.0
	spark.gravity = Vector3(0, -0.6, 0)
	spark.turbulence_enabled = true
	spark.turbulence_noise_strength = 1.5
	spark.color_ramp = _ramp([0.0, 0.7, 1.0], [Color(1, 0.75, 0.3, 1), Color(1, 0.35, 0.05, 0.8), Color(1, 0.2, 0, 0)])

	var smoke := ParticleProcessMaterial.new()
	smoke.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	smoke.emission_sphere_radius = 0.2
	smoke.direction = Vector3(0, 1, 0)
	smoke.spread = 8.0
	smoke.initial_velocity_min = 0.5
	smoke.initial_velocity_max = 0.9
	smoke.gravity = Vector3(0.12, 0.15, 0.05)
	smoke.scale_curve = _curve([Vector2(0, 0.3), Vector2(1, 1.0)])
	smoke.color_ramp = _ramp([0.0, 0.2, 1.0], [Color(0.3, 0.3, 0.3, 0), Color(0.32, 0.31, 0.3, 0.28), Color(0.4, 0.4, 0.4, 0)])

	return {
		"flame_pm": flame, "flame_quad": _particle_quad(0.5, Color(3.0, 2.4, 1.8), true, true),
		"spark_pm": spark, "spark_quad": _particle_quad(0.05, Color(4.0, 3.0, 2.0), true, true),
		"smoke_pm": smoke, "smoke_quad": _particle_quad(1.6, Color(1, 1, 1), false, false),
	}


func _build_fireflies() -> void:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(24, 2.5, 24)
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 180.0
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.3
	pm.gravity = Vector3.ZERO
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.6
	pm.turbulence_noise_scale = 4.0
	pm.color_ramp = _ramp([0.0, 0.15, 0.3, 0.45, 0.6, 0.8, 1.0],
		[Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.1), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0)])
	_fireflies = GPUParticles3D.new()
	_fireflies.amount = 180
	_fireflies.lifetime = 7.0
	_fireflies.preprocess = 7.0
	_fireflies.local_coords = false
	_fireflies.process_material = pm
	_fireflies.draw_pass_1 = _particle_quad(0.07, Color(2.6, 3.4, 0.9), true, true)
	_fireflies.visibility_aabb = AABB(Vector3(-40, -10, -40), Vector3(80, 30, 80))
	_fireflies.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fireflies.emitting = false
	add_child(_fireflies)


func _build_sites() -> void:
	var shared := _fire_resources()
	shared["wood"] = _mats["wood"]
	shared["dark_wood"] = _mats["dark_wood"]
	shared["stone"] = _mats["stone"]
	shared["canvas"] = _mats["canvas"]
	shared["cloth"] = _mats["cloth"]
	shared["crackle"] = Ambience.make_crackle(3)
	for i in obras.size():
		var s := CampSite.new()
		s.name = "Pouso%02d" % (i + 1)
		add_child(s)
		var c := world.site_points[i]
		s.global_position = c
		s.basis = Basis.looking_at(world.site_facing[i], Vector3.UP)
		s.setup(i, obras[i] as Dictionary, textures[i], shared)
		sites.append(s)


func _build_caravans() -> void:
	var steps: Dictionary = player.steps
	var sounds := {"bell": Ambience.make_bell(), "whistle": Ambience.make_whistle(), "hooves": steps["dirt"]}
	var tropas := [
		{"nome": "Tropa do Seu Bento", "comp": ["tropeiro", "madrinha", "carga", "carga", "carga", "carga", "sela_cavaleiro"], "ini": 0.33, "dir": 1.0},
		{"nome": "Tropa da Dona Firmina", "comp": ["sela_cavaleiro", "madrinha", "carga", "carga", "carga", "tropeiro"], "ini": 0.78, "dir": -1.0},
	]
	for i in tropas.size():
		var t: Dictionary = tropas[i]
		var c := Caravan.new()
		c.name = "Tropa%d" % (i + 1)
		c.label = str(t["nome"])
		add_child(c)
		c.setup(world, player, t["comp"], float(t["ini"]), float(t["dir"]), 40 + i * 13, sounds)
		caravans.append(c)


func _build_start_sign() -> void:
	var p := world.trail[2]
	var dir := world.trail_direction(2)
	var side := Vector3(-dir.z, 0, dir.x)
	var pos := p + side * 3.2 + dir * 3.0
	pos.y = world.height_at(pos.x, pos.z)
	var buf := MeshBuf.new()
	buf.box(Vector3(0, 0.9, 0), Vector3(0.07, 0.9, 0.07), Basis())
	buf.box(Vector3(0, 1.6, 0), Vector3(0.85, 0.28, 0.04), Basis())
	var mi := MeshInstance3D.new()
	mi.mesh = buf.to_mesh(_mats["wood"])
	add_child(mi)
	mi.global_position = pos
	mi.basis = Basis.looking_at(-dir, Vector3.UP)
	var label := Label3D.new()
	label.text = "Caminho das Tropas\nPouso do Iapó →"
	label.font_size = 44
	label.modulate = Color(0.12, 0.07, 0.03)
	label.outline_size = 0
	label.pixel_size = 0.0045
	label.position = Vector3(0, 1.6, -0.05)
	label.rotation.y = PI
	label.double_sided = false
	mi.add_child(label)


# ================================================================ jogo

func _setup_input() -> void:
	var map := {
		"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"jump": [KEY_SPACE], "sprint": [KEY_SHIFT], "interact": [KEY_E],
		"journal": [KEY_TAB, KEY_J], "lantern": [KEY_F], "pause": [KEY_ESCAPE],
	}
	for action: String in map:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in map[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)


func _set_state(s: State) -> void:
	state = s
	var playing := s == State.PLAYING
	player.enabled = playing
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if playing else Input.MOUSE_MODE_VISIBLE
	ui.hud.visible = s in [State.PLAYING, State.VIEWER, State.JOURNAL, State.PAUSED]
	ui.viewer.visible = s == State.VIEWER
	ui.journal.visible = s == State.JOURNAL
	ui.pause.visible = s == State.PAUSED
	ui.ending.visible = s == State.ENDING
	if s != State.TITLE:
		ui.title.visible = false
	day.running = s != State.PAUSED and s != State.TITLE


func _start_game() -> void:
	if state != State.TITLE:
		return
	_set_state(State.PLAYING)
	var found := collected.count(true)
	if found == 0:
		ui.show_toast("Siga a trilha de terra vermelha.\nHá pousos abandonados pelo caminho, cada um guarda uma história.", 6.0)
	else:
		ui.show_toast("Bem-vindo de volta. %d de %d histórias encontradas." % [found, obras.size()], 4.0)


func _restart() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	get_tree().reload_current_scene()


func _resume() -> void:
	_set_state(State.PLAYING)


func _quit() -> void:
	_save_progress()
	get_tree().quit()


func _input(event: InputEvent) -> void:
	match state:
		State.TITLE:
			if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
				var mb := event as InputEventMouseButton
				if ui.restart_btn.visible and ui.restart_btn.get_global_rect().has_point(mb.position):
					return
				_start_game()
				get_viewport().set_input_as_handled()
			elif event.is_action_pressed("interact"):
				_start_game()
		State.PLAYING:
			if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			elif event.is_action_pressed("pause"):
				_set_state(State.PAUSED)
			elif event.is_action_pressed("journal"):
				ui.fill_journal(obras, textures, collected)
				_set_state(State.JOURNAL)
			elif event.is_action_pressed("interact"):
				_interact()
			elif event.is_action_pressed("lantern"):
				player.set_lantern(not player.lantern_on())
			else:
				return
			get_viewport().set_input_as_handled()
		State.VIEWER:
			if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
				_close_viewer()
				get_viewport().set_input_as_handled()
		State.JOURNAL:
			if event.is_action_pressed("journal") or event.is_action_pressed("pause"):
				_set_state(State.PLAYING)
				get_viewport().set_input_as_handled()
		State.PAUSED:
			if event.is_action_pressed("pause"):
				_set_state(State.PLAYING)
				get_viewport().set_input_as_handled()
		State.ENDING:
			if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
				_set_state(State.PLAYING)
				get_viewport().set_input_as_handled()


func _interact() -> void:
	if _focus == null:
		return
	var s := _focus
	if not s.collected:
		s.reveal(true)
		collected[s.index] = true
		_save_progress()
		var found := collected.count(true)
		ui.show_toast("História encontrada: %s   (%d/%d)" % [str(s.data.get("titulo", "")), found, obras.size()], 3.5)
		player.enabled = false
		await get_tree().create_timer(1.1).timeout
	_open_viewer(s.index, State.PLAYING)


func _open_viewer(i: int, return_to: State) -> void:
	_viewer_return = return_to
	ui.open_viewer(i, obras.size(), obras[i] as Dictionary, textures[i])
	_set_state(State.VIEWER)


func _close_viewer() -> void:
	if _viewer_return == State.JOURNAL:
		_set_state(State.JOURNAL)
		return
	if collected.count(false) == 0 and not bool(_get_flag("ending_seen")):
		_set_flag("ending_seen", true)
		_set_state(State.ENDING)
		return
	_set_state(State.PLAYING)


func _on_journal_pick(i: int) -> void:
	_open_viewer(i, State.JOURNAL)


func _process(delta: float) -> void:
	if state == State.LOADING or player == null:
		return
	var pp := player.global_position
	_grass.global_position = Vector3(snappedf(pp.x, GRASS_SPACING), 0.0, snappedf(pp.z, GRASS_SPACING))
	_grass_mat.set_shader_parameter("player_pos", pp)
	_fireflies.global_position = pp + Vector3(0, 1.5, 0)
	_fireflies.emitting = day.night > 0.55
	ambience.night = day.night
	for c in caravans:
		c.night = day.night
		c.hour = day.hour
	ui.clock.text = day.clock_text()
	ui.counter.text = "Histórias  %d / %d" % [collected.count(true), obras.size()]

	# Bússola: rumo atual e pouso mais próximo ainda não descoberto.
	var fwd := player.forward()
	ui.compass.heading = atan2(fwd.x, -fwd.z)
	var best: CampSite = null
	var best_d := INF
	for s in sites:
		if s.collected:
			continue
		var d := Vector2(s.global_position.x - pp.x, s.global_position.z - pp.z).length()
		if d < best_d:
			best_d = d
			best = s
	ui.compass.has_target = best != null
	if best:
		var to := best.global_position - pp
		ui.compass.target_bearing = atan2(to.x, -to.z)
		ui.compass.target_alpha = clampf(1.2 - best_d / 600.0, 0.35, 1.0)

	# Obra em foco para interação.
	_focus = null
	if state == State.PLAYING:
		var cam := player.camera.global_position
		var closest := 3.6
		for s in sites:
			var d := cam.distance_to(s.painting_global)
			if d < closest and (s.painting_global - cam).normalized().dot(fwd) > 0.5:
				closest = d
				_focus = s
		if _focus:
			ui.prompt.text = "[E]  Descobrir a obra" if not _focus.collected else "[E]  Ver a obra de novo"
		else:
			ui.prompt.text = ""
		if not _lantern_hint_shown and day.night > 0.6 and not player.lantern_on():
			_lantern_hint_shown = true
			ui.show_toast("A noite chegou. Aperte [F] para acender a lanterna.", 4.0)
		_save_timer += delta
		if _save_timer > 30.0:
			_save_timer = 0.0
			_save_progress()


# ================================================================ salvamento

var _flags := {}

func _get_flag(k: String) -> Variant:
	return _flags.get(k, false)


func _set_flag(k: String, v: Variant) -> void:
	_flags[k] = v
	_save_progress()


func _save_progress() -> void:
	if _args.has("shot") or player == null:
		return
	var cfg := ConfigFile.new()
	var idx: Array[int] = []
	for i in collected.size():
		if collected[i]:
			idx.append(i)
	cfg.set_value("progresso", "coletadas", idx)
	cfg.set_value("progresso", "hora", day.hour)
	cfg.set_value("progresso", "posicao", player.global_position)
	cfg.set_value("progresso", "rumo", player.rotation.y)
	cfg.set_value("progresso", "lanterna", player.lantern_on())
	cfg.set_value("progresso", "flags", _flags)
	cfg.save(save_path)


func _load_progress() -> bool:
	if _args.has("selftest"):
		save_path = "user://autoteste.cfg"
	if _args.has("shot") or _args.has("selftest"):
		return false
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return false
	var idx: Array = cfg.get_value("progresso", "coletadas", [])
	for i in idx:
		var k := int(i)
		if k >= 0 and k < collected.size():
			collected[k] = true
			sites[k].reveal(false)
	day.hour = float(cfg.get_value("progresso", "hora", day.hour))
	day.apply()
	player.global_position = cfg.get_value("progresso", "posicao", player.global_position)
	player.rotation.y = float(cfg.get_value("progresso", "rumo", player.rotation.y))
	if bool(cfg.get_value("progresso", "lanterna", false)):
		player.set_lantern(true)
	_flags = cfg.get_value("progresso", "flags", {})
	return true


# ================================================================ autoteste
# Uso: godot --headless --path . -- --selftest

func _check(ok: bool, what: String) -> bool:
	print(("  OK    " if ok else "  FALHA ") + what)
	return ok


func _run_selftest() -> void:
	var all_ok := true
	print("Autoteste:")
	state = State.TITLE
	_start_game()
	all_ok = _check(state == State.PLAYING and player.enabled, "título -> jogando") and all_ok
	for f in 30:
		await get_tree().physics_frame
	all_ok = _check(player.is_on_floor(), "jogador apoiado no terreno") and all_ok
	var p0 := player.global_position
	Input.action_press("move_forward")
	for f in 120:
		await get_tree().physics_frame
	Input.action_release("move_forward")
	var moved := Vector2(player.global_position.x - p0.x, player.global_position.z - p0.z).length()
	all_ok = _check(moved > 5.0, "andou %.1f m em 2 s" % moved) and all_ok
	var ground := world.height_at(player.global_position.x, player.global_position.z)
	all_ok = _check(absf(player.global_position.y - ground) < 0.6, "acompanha o relevo (dif. %.2f m)" % (player.global_position.y - ground)) and all_ok

	# Vai até o primeiro pouso, olha para a obra e interage.
	var s := sites[0]
	var stand := s.painting_global + (-s.global_transform.basis.z) * 2.2
	stand.y = world.height_at(stand.x, stand.z) + 0.1
	player.global_position = stand
	var look := s.painting_global - (stand + Vector3(0, Player.EYE, 0))
	player.rotation.y = atan2(-look.x, -look.z)
	player.head.rotation.x = atan2(look.y, Vector2(look.x, look.z).length())
	for f in 10:
		await get_tree().process_frame
	all_ok = _check(_focus == s, "obra em foco ao olhar para o cavalete") and all_ok
	await _interact()
	all_ok = _check(collected[0] and s.collected, "obra descoberta") and all_ok
	all_ok = _check(state == State.VIEWER, "visualizador aberto") and all_ok
	_close_viewer()
	all_ok = _check(state == State.PLAYING, "voltou a jogar") and all_ok

	# Salvamento real em arquivo temporário.
	_args.erase("selftest")
	var cfg_path := save_path
	_save_progress()
	var cfg := ConfigFile.new()
	all_ok = _check(cfg.load(cfg_path) == OK and (cfg.get_value("progresso", "coletadas", []) as Array).has(0), "progresso salvo") and all_ok
	DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))

	# Todos os pousos alcançáveis: acima da água e com obra.
	var dry := true
	for site in sites:
		if site.global_position.y < world.water_level + 0.5 or site.texture == null:
			dry = false
	all_ok = _check(dry, "%d pousos em terra firme, com obra" % sites.size()) and all_ok
	# Mundo linear: vale de ponta a ponta, vau no riacho, pousos escondidos e em ordem.
	var t0p := world.trail[0]
	var t1p := world.trail[world.trail.size() - 1]
	all_ok = _check(t0p.z > WorldGen.HALF_Z - 150.0 and t1p.z < -WorldGen.HALF_Z + 150.0, "trilha atravessa o vale de sul a norte (%.0f m)" % world.trail_length()) and all_ok
	var inside := true
	for tp in world.trail:
		if not world.in_bounds(tp.x, tp.z, 40.0):
			inside = false
	all_ok = _check(inside, "trilha inteira dentro do vale") and all_ok
	var ford := false
	for tp in world.trail:
		if absf(tp.z - world.stream_z) < 60.0 and tp.y <= world.water_level - 0.05:
			ford = true
	all_ok = _check(ford, "trilha cruza o riacho a vau") and all_ok
	var hidden := true
	var ordered := true
	for i in sites.size():
		var sp := sites[i].global_position
		if world.trail_dist_at(sp.x, sp.z) < 16.0:
			hidden = false
		if i > 0 and sp.z > sites[i - 1].global_position.z:
			ordered = false
	all_ok = _check(hidden, "pousos afastados da trilha (escondidos)") and all_ok
	all_ok = _check(ordered, "pousos em ordem ao longo da viagem") and all_ok

	# Tropas: andam pela trilha, mantêm a fila e param diante do jogador.
	player.global_position = _far_point(caravans[0].leader().global_position)
	var c0 := caravans[0]
	var l0 := c0.leader().global_position
	for f in 180:
		await get_tree().physics_frame
	var walked := l0.distance_to(c0.leader().global_position)
	all_ok = _check(walked > 2.0, "tropa andou %.1f m em 3 s" % walked) and all_ok
	var spacing_ok := true
	for k in range(1, c0.members.size()):
		var a: Node3D = c0.members[k - 1]["node"]
		var b: Node3D = c0.members[k]["node"]
		var gap := a.global_position.distance_to(b.global_position)
		if gap < 1.0 or gap > 4.0:
			spacing_ok = false
	all_ok = _check(spacing_ok, "fila da tropa com espaçamento coerente") and all_ok
	var on_ground := true
	for m in c0.members:
		var n: Node3D = m["node"]
		if absf(n.global_position.y - world.height_at(n.global_position.x, n.global_position.z)) > 0.3:
			on_ground = false
	all_ok = _check(on_ground, "tropa pisa no chão") and all_ok
	var ld := c0.leader()
	player.global_position = ld.global_position - ld.global_basis.z * 1.6 + Vector3(0, 0.2, 0)
	for f in 120:
		await get_tree().physics_frame
	all_ok = _check(c0.blocked and c0.speed < 0.1, "tropa para diante do jogador") and all_ok
	var spoke := false
	for t in c0.tropeiros:
		if t.is_speaking():
			spoke = true
	all_ok = _check(spoke, "tropeiro cumprimenta") and all_ok
	# Simula 20 min de viagem (passos grandes) para testar a volta na ponta da trilha.
	player.global_position = _far_point(caravans[0].leader().global_position)
	var dir0 := c0.dir
	c0.place_at(1.0 if dir0 > 0.0 else 0.0)
	var flipped := false
	for f in 1800:
		await get_tree().physics_frame
		if c0.dir != dir0:
			flipped = true
			break
	all_ok = _check(flipped, "tropa chega ao fim da trilha e descansa") and all_ok
	var cs_rest := c0.cs
	for f in 2400:
		await get_tree().physics_frame
	var back := (c0.cs - cs_rest) * c0.dir
	all_ok = _check(back > 3.0, "depois do descanso, volta pelo caminho (%.1f m)" % back) and all_ok

	var trail_len := 0.0
	for k in range(1, world.trail.size()):
		trail_len += world.trail[k].distance_to(world.trail[k - 1])
	print("  info  trilha com %.0f m, nível da água %.1f m" % [trail_len, world.water_level])
	print("RESULTADO: " + ("TUDO OK" if all_ok else "HÁ FALHAS"))
	get_tree().quit(0 if all_ok else 1)


## Um ponto no alto da encosta, bem longe de `from` (para testes e capturas).
func _far_point(from: Vector3) -> Vector3:
	var z := clampf(from.z + (700.0 if from.z < 0.0 else -700.0), -WorldGen.HALF_Z + 80.0, WorldGen.HALF_Z - 80.0)
	var x := WorldGen.HALF_X - 30.0
	return Vector3(x, world.height_at(x, z) + 0.2, z)


# ================================================================ capturas
# Uso: godot --path . -- --shot=C:/caminho/foto.png --hour=17.5 --site=2
#      [--pos=x,z] [--yaw=graus] [--pitch=graus] [--height=m] [--frames=n] [--reveal]

func _parse_args() -> void:
	for a in OS.get_cmdline_user_args():
		var s := a.trim_prefix("--")
		var eq := s.find("=")
		if eq >= 0:
			_args[s.substr(0, eq)] = s.substr(eq + 1)
		else:
			_args[s] = "1"


func _run_shot() -> void:
	ui.loading.visible = false
	_set_state(State.PLAYING)
	player.enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	day.running = false
	day.hour = float(_args.get("hour", "17.0"))
	day.apply()
	if _args.has("site"):
		var s := sites[int(_args["site"])]
		if _args.has("reveal"):
			s.reveal(false)
			collected[s.index] = true
		var fwd := -s.global_transform.basis.z
		var cam_pos := s.painting_global + fwd * 3.0 + s.global_transform.basis.x * -1.0
		cam_pos.y = world.height_at(cam_pos.x, cam_pos.z)
		player.global_position = cam_pos
		var look := s.painting_global - (cam_pos + Vector3(0, Player.EYE, 0))
		player.rotation.y = atan2(-look.x, -look.z)
		player.head.rotation.x = atan2(look.y, Vector2(look.x, look.z).length())
	if _args.has("tropa"):
		# Deixa a tropa andar um pouco e enquadra pela lateral.
		var c := caravans[int(_args["tropa"])]
		player.global_position = _far_point(caravans[0].leader().global_position)
		for f in int(_args.get("walk", "240")):
			await get_tree().physics_frame
		var mid_i := int(_args.get("member", "2"))
		var mid: Node3D = c.members[mini(mid_i, c.members.size() - 1)]["node"]
		var side := mid.global_basis.x
		var dist := float(_args.get("dist", "6.0"))
		var cam := mid.global_position + side * dist - mid.global_basis.z * float(_args.get("ahead", "2.5"))
		cam.y = world.height_at(cam.x, cam.z)
		player.global_position = cam
		var look := mid.global_position + Vector3(0, 0.6, 0) - (cam + Vector3(0, Player.EYE, 0))
		player.rotation.y = atan2(-look.x, -look.z)
		player.head.rotation.x = atan2(look.y, Vector2(look.x, look.z).length())
	if _args.has("trail"):
		# Na trilha, numa fração da viagem (0 = início, 1 = Pouso do Iapó), olhando adiante.
		var target := float(_args["trail"]) * world.trail_length()
		var k := 0
		while k < world.trail_cum.size() - 1 and world.trail_cum[k] < target:
			k += 1
		var tp := world.trail[k]
		var td := world.trail_direction(k)
		player.global_position = Vector3(tp.x, world.height_at(tp.x, tp.z), tp.z)
		player.rotation.y = atan2(-td.x, -td.z)
	if _args.has("stream"):
		# Na trilha, um pouco antes de cruzar o riacho, olhando para ele.
		var best_k := 0
		var best_d := INF
		for k in world.trail.size():
			var dd := absf(world.trail[k].z - world.stream_z)
			if dd < best_d:
				best_d = dd
				best_k = k
		var k0 := maxi(best_k - 12, 0)
		var sp := world.trail[k0]
		var to := world.trail[best_k] - sp
		player.global_position = Vector3(sp.x, world.height_at(sp.x, sp.z), sp.z)
		player.rotation.y = atan2(-to.x, -to.z)
		player.head.rotation.x = deg_to_rad(-8.0)
	if _args.has("pos"):
		var parts := str(_args["pos"]).split(",")
		var x := float(parts[0])
		var z := float(parts[1])
		player.global_position = Vector3(x, world.height_at(x, z), z)
	if _args.has("height"):
		player.set_physics_process(false)
		player.global_position.y += float(_args["height"])
	if _args.has("yaw"):
		player.rotation.y = deg_to_rad(float(_args["yaw"]))
	if _args.has("pitch"):
		player.head.rotation.x = deg_to_rad(float(_args["pitch"]))
	if _args.has("lantern"):
		player.set_lantern(true)
	if _args.has("view"):
		var vi := int(_args["view"])
		ui.open_viewer(vi, obras.size(), obras[vi] as Dictionary, textures[vi])
	if _args.has("journal"):
		for i in collected.size():
			collected[i] = i % 3 != 2
		ui.fill_journal(obras, textures, collected)
		ui.journal.visible = true
	if _args.has("title"):
		ui.hud.visible = false
		ui.show_title(false)
	var frames := int(_args.get("frames", "120"))
	for f in frames:
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	img.save_png(str(_args["shot"]))
	print("Captura salva: ", _args["shot"], "  FPS: ", Engine.get_frames_per_second())
	get_tree().quit()
