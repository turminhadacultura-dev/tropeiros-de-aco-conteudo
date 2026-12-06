extends Node3D
## Caminho das Tropas: orquestra a geração do mundo, o estado do jogo,
## a interação com as obras, o salvamento e o modo de captura de tela.

enum State { LOADING, TITLE, PLAYING, VIEWER, JOURNAL, PAUSED, ENDING, NARRATION, REWARD, SORT }

const SEED := 1771
const SAVE_PATH := "user://progresso.cfg"
var save_path := SAVE_PATH
const GRASS_RADIUS := 36.0
const GRASS_SPACING := 0.38
const ARRIVE_DIST := 11.0
const SAVE_VERSION := 2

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
## História (data/historia.json): um capítulo por acampamento.
var historia: Dictionary = {}
var camps: Array = []
## Etapa de cada acampamento: 0 = não visitado, 1 = desafio em andamento,
## 2 = desafio completo (obra pode ser descoberta), 3 = obra descoberta.
var stage: Array[int] = []
var challenges: Array[Challenge] = []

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
var _focus_kind := ""
var _focus_target: Dictionary = {}
var _focus_ch: Challenge
var _rest_need := ""
var _current := -1
var _sfx: AudioStreamPlayer
var _chime: AudioStreamWAV
var _fanfare: AudioStreamWAV
var _voice := true
var _tts_voice := ""
var _sparkle_hint_shown := false
var _fitas: Array[Node3D] = []
var _missed_hint: Array[bool] = []
var _trail_k := 0
var _trail_timer := 0.0
var _clue_hint_shown := false
var montaria: Montaria
var _npc_sounds := {}
var _reward_index := -1
## Acampamento cujo desafio libera a mula (o 3º).
const MULE_CAMP := 2
## Distância em que a bússola começa a "sentir" o próximo acampamento.
const SENSE_DIST := 110.0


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
	ui.story_closed.connect(_close_story)
	ui.reward_closed.connect(_close_reward)
	ui.sort_done.connect(_on_sort_done)
	ui.ending_closed.connect(func() -> void: _set_state(State.PLAYING))
	ui.voice_toggled.connect(func(on: bool) -> void:
		_voice = on
		if not on:
			_stop_voice())
	_setup_voice()
	await _generate()


# ================================================================ geração

func _step(text: String) -> void:
	ui.set_loading(text)
	await get_tree().process_frame
	await get_tree().process_frame


func _generate() -> void:
	var t0 := Time.get_ticks_msec()
	_load_obras()
	_load_story()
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
	_build_challenges()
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
		stage.append(0)


func _load_story() -> void:
	var f := FileAccess.open("res://data/historia.json", FileAccess.READ)
	if f:
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			historia = parsed as Dictionary
			camps = historia.get("acampamentos", []) as Array
	if camps.size() != obras.size():
		push_warning("historia.json tem %d acampamentos e obras.json tem %d obras" % [camps.size(), obras.size()])
	while camps.size() < obras.size():
		camps.append({"title": str((obras[camps.size()] as Dictionary).get("titulo", "")), "narration": "", "challenge": {}})


func _camp(i: int) -> Dictionary:
	return camps[i] as Dictionary


func _challenge_spec(i: int) -> Dictionary:
	return _camp(i).get("challenge", {}) as Dictionary


func _badge(i: int) -> Dictionary:
	return (_camp(i).get("reward", {}) as Dictionary).get("badge", {}) as Dictionary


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

	var plume := ParticleProcessMaterial.new()
	plume.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	plume.emission_sphere_radius = 0.6
	plume.direction = Vector3(0, 1, 0)
	plume.spread = 3.0
	plume.initial_velocity_min = 3.4
	plume.initial_velocity_max = 4.0
	plume.gravity = Vector3(0.22, 0.0, -0.1)
	plume.damping_min = 0.0
	plume.damping_max = 0.0
	plume.angular_velocity_min = -8.0
	plume.angular_velocity_max = 8.0
	plume.scale_min = 0.8
	plume.scale_max = 1.2
	plume.scale_curve = _curve([Vector2(0, 0.35), Vector2(0.5, 0.75), Vector2(1, 1.0)])
	plume.color_ramp = _ramp([0.0, 0.08, 0.6, 1.0], [Color(0.25, 0.24, 0.23, 0), Color(0.28, 0.27, 0.26, 0.62), Color(0.38, 0.38, 0.4, 0.45), Color(0.5, 0.5, 0.53, 0)])

	return {
		"plume_pm": plume, "plume_quad": _particle_quad(10.0, Color(1, 1, 1), false, false),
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
	_npc_sounds = sounds
	var fire_res := _fire_resources()
	var crackle := Ambience.make_crackle(7)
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
		c.set_fire(fire_res, crackle)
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


func _build_challenges() -> void:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.25
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 40.0
	pm.initial_velocity_min = 0.15
	pm.initial_velocity_max = 0.45
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.5
	pm.scale_max = 1.2
	pm.color_ramp = _ramp([0.0, 0.3, 1.0], [Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var ctx := {
		"mats": _mats,
		"sparkle_pm": pm,
		"sparkle_quad": _particle_quad(0.09, Color(3.5, 2.8, 1.2), true, true),
		"sounds": {"vento": Ambience.make_wind_loop(8), "grilo": Ambience.make_cricket_loop(), "passaro": Ambience.make_bird_loop()},
	}
	for i in sites.size():
		var ch := Challenge.new()
		ch.name = "Desafio%02d" % (i + 1)
		add_child(ch)
		ch.build(world, sites[i], day, i, _challenge_spec(i), ctx)
		ch.found.connect(_on_target_found)
		challenges.append(ch)
		_missed_hint.append(false)
		# Fita vermelha na beira da trilha, onde começa a picada.
		var fita := Props.fita()
		add_child(fita)
		var g := world.site_gate[i]
		fita.global_position = g
		var into := sites[i].global_position - g
		into.y = 0.0
		fita.rotation.y = atan2(into.x, into.z)
		_fitas.append(fita)
	day.sky_mat.set_shader_parameter("cross_dir", Challenge.CROSS_DIR.normalized())
	_sfx = AudioStreamPlayer.new()
	_sfx.volume_db = -4.0
	add_child(_sfx)
	_chime = Ambience.make_chime()
	_fanfare = Ambience.make_fanfare()


# ================================================================ história

func _setup_voice() -> void:
	if not ProjectSettings.get_setting("audio/general/text_to_speech", false):
		return
	var voices := DisplayServer.tts_get_voices_for_language("pt")
	if voices.size() > 0:
		_tts_voice = voices[0]


func _say(text: String) -> void:
	if not _voice or _tts_voice == "" or _args.has("shot") or _args.has("selftest"):
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, _tts_voice, 80)


func _stop_voice() -> void:
	if _tts_voice != "":
		DisplayServer.tts_stop()


func _play(s: AudioStream) -> void:
	_sfx.stream = s
	_sfx.play()


func _arrive(i: int) -> void:
	stage[i] = 1
	_current = i
	challenges[i].activate()
	_save_progress()
	var c := _camp(i)
	var ch := _challenge_spec(i)
	ui.show_story("Acampamento %d de %d" % [i + 1, sites.size()], str(c.get("title", "")), str(c.get("narration", "")),
		str(ch.get("title", "")), str(ch.get("instruction", "")))
	_set_state(State.NARRATION)
	_say(str(c.get("narration", "")) + " " + str(ch.get("instruction", "")))


func _close_story() -> void:
	if state != State.NARRATION:
		return
	_stop_voice()
	_set_state(State.PLAYING)
	if _current >= 0 and not _sparkle_hint_shown:
		var t := challenges[_current]
		for tg in t.targets:
			if tg["kind"] != "gaze":
				_sparkle_hint_shown = true
				ui.show_toast("Procure os brilhos dourados. Chegue perto, olhe e aperte [E].", 5.0)
				break


func _on_target_found(ch: Challenge, t: Dictionary) -> void:
	_play(_chime)
	var c := ch.group_count(str(t["group"]))
	var msg := "Você achou: %s!" % str(t["label"])
	if c.y > 1:
		msg = "Você achou: %s  (%d de %d)" % [str(t["label"]), c.x, c.y]
	ui.show_toast(msg, 2.5)
	_save_progress()
	if ch.is_done() and stage[ch.index] == 1:
		await get_tree().create_timer(0.9).timeout
		_complete(ch.index)


func _complete(i: int) -> void:
	if stage[i] >= 2:
		return
	stage[i] = 2
	_reward_index = i
	challenges[i].deactivate()
	_save_progress()
	_play(_fanfare)
	var c := _camp(i)
	var r := c.get("reward", {}) as Dictionary
	var b := _badge(i)
	var page := {}
	if r.has("educational_page"):
		page = r["educational_page"] as Dictionary
	elif r.has("story_unlock"):
		page = r["story_unlock"] as Dictionary
	var next := "Agora descubra a obra no cavalete!"
	if bool(r.get("certificate_unlock", false)):
		next = "Descubra a última obra no cavalete e receba o seu certificado!"
	if i == MULE_CAMP and montaria == null:
		next = "Os tropeiros têm uma surpresa para você: uma mula para a viagem! Depois, descubra a obra no cavalete."
	ui.show_reward(str(b.get("icon", "🏅")), str(b.get("title", "")), str(c.get("completion_text", "")), page, next)
	_set_state(State.REWARD)
	_say(str(c.get("completion_text", "")) + " " + str(page.get("text", "")))


func _close_reward() -> void:
	if state != State.REWARD:
		return
	_stop_voice()
	_set_state(State.PLAYING)
	if _reward_index == MULE_CAMP and montaria == null:
		_present_mule()


# ---------------------------------------------------------------- mula

func _mule_unlocked() -> bool:
	return stage.size() > MULE_CAMP and stage[MULE_CAMP] >= 2


## Cria a mula (uma vez só) parada em `p`, olhando para `facing`.
func _spawn_mule(p: Vector3, facing: Vector3) -> void:
	if montaria == null:
		montaria = Montaria.new()
		montaria.name = "Montaria"
		add_child(montaria)
		montaria.setup(world, player, _npc_sounds)
	montaria.place(p, facing)


## Os tropeiros do 3º acampamento emprestam a mula, ao lado do jogador.
func _present_mule() -> void:
	var f := player.forward()
	f.y = 0.0
	f = f.normalized()
	var right := Vector3(-f.z, 0.0, f.x)
	_spawn_mule(player.global_position + f * 2.6 + right * 1.6, -right)
	_set_flag("mula_apresentada", true)
	var msg := "Você ganhou uma mula para a viagem!
Olhe para ela e aperte [E] para montar.  [R] assobia para ela vir."
	ui.show_toast(msg, 7.0)
	_say("Você ganhou uma mula para a viagem! Olhe para ela e aperte E para montar. Se ela ficar para trás, aperte R para assobiar.")


func _whistle_mule() -> void:
	if not _mule_unlocked() or montaria == null:
		ui.show_toast("Você ainda não tem uma mula.
Complete o desafio do 3º acampamento e os tropeiros vão te ajudar.", 4.0)
		return
	if montaria.ridden():
		return
	if montaria.call_to(player.global_position, player.forward()):
		ui.show_toast("Fiiiu!  A mula está vindo.", 2.5)
	else:
		ui.show_toast("A mula já está aqui do seu lado.", 2.0)


func _badges() -> Array[String]:
	var out: Array[String] = []
	for i in sites.size():
		out.append(str(_badge(i).get("icon", "🏅")) if stage[i] >= 2 else "")
	return out


func _missing_before(i: int) -> int:
	var n := 0
	for k in sites.size():
		if k != i and stage[k] < 3:
			n += 1
	return n


func _open_sorter() -> void:
	var titles: Array = []
	for o in obras:
		titles.append(str((o as Dictionary).get("titulo", "")))
	ui.open_sorter(textures, titles)
	_set_state(State.SORT)


func _on_sort_done() -> void:
	await get_tree().create_timer(1.4).timeout
	var i := sites.size() - 1
	for k in sites.size():
		if str(_challenge_spec(k).get("type", "")) == "sort_images":
			i = k
	if state == State.SORT:
		_set_state(State.PLAYING)
	_complete(i)


## Passa o tempo junto ao fogo até a hora que o desafio pede.
func _rest(need: String) -> void:
	player.enabled = false
	var tw := create_tween()
	tw.tween_property(ui.fade, "color:a", 1.0, 0.9)
	await tw.finished
	day.hour = 20.0 if need == "night" else 15.5
	day.apply()
	await get_tree().create_timer(0.6).timeout
	var tw2 := create_tween()
	tw2.tween_property(ui.fade, "color:a", 0.0, 1.2)
	ui.show_toast("Você descansou junto ao fogo..." + (" A noite chegou." if need == "night" else " O Sol voltou."), 3.5)
	if state == State.PLAYING:
		player.enabled = true


## Fitas balançando ao vento e o aviso de "passou do acampamento".
func _update_clues(delta: float, pp: Vector3) -> void:
	var t := Time.get_ticks_msec() * 0.001
	for k in _fitas.size():
		var rib := _fitas[k].get_node_or_null("Fita") as Node3D
		if rib:
			rib.rotation = Vector3(sin(t * 2.3 + k) * 0.25, sin(t * 1.7 + k * 2.0) * 0.5, 0.0)
	if state != State.PLAYING:
		return
	_trail_timer -= delta
	if _trail_timer > 0.0:
		return
	_trail_timer = 0.5
	# Onde o jogador está ao longo da trilha (busca local, a partir da última posição).
	var best := _trail_k
	var bd := INF
	for k in range(maxi(_trail_k - 80, 0), mini(_trail_k + 80, world.trail.size())):
		var d := Vector2(world.trail[k].x - pp.x, world.trail[k].z - pp.z).length_squared()
		if d < bd:
			bd = d
			best = k
	if bd > 40.0 * 40.0:
		best = world.nearest_trail_index(pp)
		bd = Vector2(world.trail[best].x - pp.x, world.trail[best].z - pp.z).length_squared()
	_trail_k = best
	if bd > 15.0 * 15.0:
		return
	for i in sites.size():
		if stage[i] != 0 or _missed_hint[i]:
			continue
		var ak := world.nearest_trail_index(world.site_access[i]) if not sites[i].has_meta("ak") else int(sites[i].get_meta("ak"))
		sites[i].set_meta("ak", ak)
		var past := world.trail_cum[best] - world.trail_cum[ak]
		if past > 70.0 and past < 260.0:
			_missed_hint[i] = true
			ui.show_toast("Hmm... cheiro de fumaça lá atrás.\nVocê passou por um acampamento! Volte e procure a fita vermelha na beira da trilha.", 6.0)
			break
		if not _clue_hint_shown and past > -45.0 and past < 0.0:
			_clue_hint_shown = true
			ui.show_toast("Está vendo fumaça subindo da mata?\nOs acampamentos ficam escondidos. Uma fita vermelha marca a entrada.", 6.0)


func _update_objective() -> void:
	if _current < 0 or _current >= sites.size() or stage[_current] >= 3 or state == State.LOADING:
		ui.set_objective("", [])
		return
	var i := _current
	var ch := challenges[i]
	if stage[i] == 2:
		ui.set_objective("Descubra a obra no cavalete", [] as Array[String])
		return
	var spec := _challenge_spec(i)
	var lines := ch.checklist()
	if ch.type == "sort_images":
		var miss := _missing_before(i)
		lines = ["☐  Organize as imagens (no cavalete)"] as Array[String]
		if miss > 0:
			lines = ["Faltam %d acampamentos antes" % miss] as Array[String]
	ui.set_objective(str(spec.get("title", "Desafio")), lines)


func _prompt_text() -> String:
	match _focus_kind:
		"target":
			return _focus_ch.prompt_for(_focus_target)
		"mule":
			return "[E]  Montar na mula"
		"dismount":
			return "[E]  Descer da mula      [Shift]  Galopar"
		"fire":
			return "[E]  Descansar junto ao fogo até anoitecer" if _rest_need == "night" else "[E]  Descansar junto ao fogo até o Sol voltar"
		"painting":
			var i := _focus.index
			match stage[i]:
				1:
					if challenges[i].type == "sort_images":
						var miss := _missing_before(i)
						return "[E]  Montar as memórias da viagem" if miss == 0 else "Ainda faltam %d acampamentos para montar as memórias" % miss
					return "Complete o desafio para descobrir a obra"
				2:
					return "[E]  Descobrir a obra"
				3:
					return "[E]  Ver a obra de novo"
	return ""


# ================================================================ jogo

func _setup_input() -> void:
	var map := {
		"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"jump": [KEY_SPACE], "sprint": [KEY_SHIFT], "interact": [KEY_E],
		"journal": [KEY_TAB, KEY_J], "lantern": [KEY_F], "pause": [KEY_ESCAPE],
		"whistle": [KEY_R],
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
	ui.hud.visible = s in [State.PLAYING, State.VIEWER, State.JOURNAL, State.PAUSED, State.NARRATION, State.REWARD]
	ui.viewer.visible = s == State.VIEWER
	ui.journal.visible = s == State.JOURNAL
	ui.pause.visible = s == State.PAUSED
	ui.ending.visible = s == State.ENDING
	ui.story.visible = s == State.NARRATION
	ui.reward.visible = s == State.REWARD
	ui.sorter.visible = s == State.SORT
	if s != State.TITLE:
		ui.title.visible = false
	day.running = s != State.PAUSED and s != State.TITLE


func _start_game() -> void:
	if state != State.TITLE:
		return
	_set_state(State.PLAYING)
	var found := collected.count(true)
	if found == 0:
		ui.show_toast("Siga a trilha de terra vermelha para o norte.\nOs acampamentos estão escondidos na mata: procure fumaça e fitas vermelhas.", 6.0)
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
				ui.fill_journal(obras, textures, collected, _badges())
				_set_state(State.JOURNAL)
			elif event.is_action_pressed("interact"):
				_interact()
			elif event.is_action_pressed("lantern"):
				player.set_lantern(not player.lantern_on())
			elif event.is_action_pressed("whistle"):
				_whistle_mule()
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
		State.NARRATION:
			if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
				_close_story()
				get_viewport().set_input_as_handled()
		State.REWARD:
			if event.is_action_pressed("interact") or event.is_action_pressed("pause"):
				_close_reward()
				get_viewport().set_input_as_handled()
		State.SORT:
			if event.is_action_pressed("pause"):
				_set_state(State.PLAYING)
				get_viewport().set_input_as_handled()


func _interact() -> void:
	match _focus_kind:
		"target":
			_focus_ch.mark_found(_focus_target, true)
			return
		"fire":
			await _rest(_rest_need)
			return
		"mule":
			montaria.mount()
			_play(_chime)
			if not bool(_get_flag("dica_montaria")):
				_set_flag("dica_montaria", true)
				ui.show_toast("Em cima da mula: [W] anda, [A]/[D] vira, [Shift] galopa.
Para descer, aperte [E].", 6.0)
			return
		"dismount":
			montaria.dismount()
			return
		"painting":
			pass
		_:
			return
	var s := _focus
	var i := s.index
	if stage[i] == 1:
		if challenges[i].type == "sort_images" and _missing_before(i) == 0:
			_open_sorter()
		elif challenges[i].type == "sort_images":
			ui.show_toast("Encontre as obras dos outros acampamentos primeiro.", 3.0)
		else:
			ui.show_toast("Primeiro, complete o desafio: %s" % str(_challenge_spec(i).get("title", "")), 3.0)
		return
	if stage[i] == 2:
		s.reveal(true)
		stage[i] = 3
		collected[i] = true
		_save_progress()
		var found := collected.count(true)
		ui.show_toast("História encontrada: %s   (%d/%d)" % [str(s.data.get("titulo", "")), found, obras.size()], 3.5)
		player.enabled = false
		await get_tree().create_timer(1.1).timeout
	_open_viewer(i, State.PLAYING)


func _open_viewer(i: int, return_to: State) -> void:
	_viewer_return = return_to
	var r := _camp(i).get("reward", {}) as Dictionary
	var page := {}
	if stage[i] >= 2:
		page = (r.get("educational_page", r.get("story_unlock", {}))) as Dictionary
	ui.open_viewer(i, obras.size(), obras[i] as Dictionary, textures[i], page)
	_set_state(State.VIEWER)


func _close_viewer() -> void:
	if _viewer_return == State.JOURNAL:
		_set_state(State.JOURNAL)
		return
	if collected.count(false) == 0 and not bool(_get_flag("ending_seen")):
		_set_flag("ending_seen", true)
		var fin := historia.get("final_completion", {}) as Dictionary
		var icons: Array[String] = []
		for b in _badges():
			if b != "":
				icons.append(b)
		ui.show_certificate(str(fin.get("title", "Tropeiro Mirim")), str(fin.get("message", "")), icons)
		_set_state(State.ENDING)
		_play(_fanfare)
		_say(str(fin.get("message", "")))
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

	# Bússola: rumo atual. O acampamento só aparece quando está perto,
	# e o losango treme mais quanto mais longe (fica certeiro no fim).
	var fwd := player.forward()
	ui.compass.heading = atan2(fwd.x, -fwd.z)
	var best: CampSite = null
	var best_d := INF
	for s in sites:
		if stage[s.index] >= 3:
			continue
		var d := Vector2(s.global_position.x - pp.x, s.global_position.z - pp.z).length()
		if d < best_d:
			best_d = d
			best = s
	ui.compass.has_target = best != null and best_d < SENSE_DIST
	if ui.compass.has_target:
		var to := best.global_position - pp
		var t := Time.get_ticks_msec() * 0.001
		var fuzz := clampf((best_d - 15.0) / (SENSE_DIST - 15.0), 0.0, 1.0)
		var wobble := (sin(t * 1.3 + best.index) * 0.6 + sin(t * 3.7) * 0.4) * deg_to_rad(45.0) * fuzz
		ui.compass.target_bearing = atan2(to.x, -to.z) + wobble
		ui.compass.target_alpha = clampf(1.15 - best_d / SENSE_DIST, 0.25, 1.0)
	_update_clues(delta, pp)

	# Chegada a um acampamento: narração e começo do desafio.
	if state == State.PLAYING and not _args.has("shot"):
		for i in sites.size():
			if stage[i] == 0 and Vector2(sites[i].global_position.x - pp.x, sites[i].global_position.z - pp.z).length() < ARRIVE_DIST:
				_arrive(i)
				return

	# O que está em foco para o [E]: alvo de desafio, obra ou fogueira.
	_focus = null
	_focus_kind = ""
	_focus_target = {}
	_focus_ch = null
	var gz := {}
	if state == State.PLAYING:
		var cam := player.camera.global_position
		for ch in challenges:
			if ch.active:
				var t := ch.best_focus(cam, fwd)
				if not t.is_empty():
					_focus_kind = "target"
					_focus_target = t
					_focus_ch = ch
					break
		if _focus_kind == "":
			var closest := 3.6
			for s in sites:
				var d := cam.distance_to(s.painting_global)
				if d < closest and (s.painting_global - cam).normalized().dot(fwd) > 0.5:
					closest = d
					_focus = s
					_focus_kind = "painting"
		if _focus_kind == "":
			for i in sites.size():
				var need := challenges[i].pending_need()
				if need == "":
					continue
				var fp := sites[i].global_position + Vector3(0, 0.4, 0)
				if cam.distance_to(fp) < 4.0 and (fp - cam).normalized().dot(fwd) > 0.6:
					_focus = sites[i]
					_focus_kind = "fire"
					_rest_need = need
					break
		if _focus_kind == "" and montaria != null:
			if montaria.ridden():
				_focus_kind = "dismount"
			elif montaria.can_mount(cam, fwd):
				_focus_kind = "mule"
		ui.prompt.text = _prompt_text()
		for ch in challenges:
			if ch.active:
				gz = ch.update_gaze(cam, fwd, delta)
				if not gz.is_empty():
					break
	if gz.is_empty():
		ui.set_gaze("", 0.0)
	elif str(gz.get("hint", "")) != "":
		ui.set_gaze("%s\n%s" % [str(gz["label"]), str(gz["hint"])], 0.0)
	else:
		ui.set_gaze("Observando: %s" % str(gz["label"]), float(gz["progress"]))
	_update_objective()
	if state == State.PLAYING:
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
	cfg.set_value("progresso", "versao", SAVE_VERSION)
	cfg.set_value("progresso", "etapas", stage)
	var achados := {}
	for i in challenges.size():
		achados[str(i)] = challenges[i].found_keys()
	cfg.set_value("progresso", "achados", achados)
	cfg.set_value("progresso", "atual", _current)
	cfg.set_value("progresso", "voz", _voice)
	if montaria != null:
		var mp := montaria.mule.global_position
		cfg.set_value("progresso", "mula", {"pos": mp, "rumo": montaria.mule.global_rotation.y, "montado": montaria.ridden()})
	cfg.save(save_path)


func _load_progress() -> bool:
	if _args.has("selftest"):
		save_path = "user://autoteste.cfg"
	if _args.has("shot") or _args.has("selftest"):
		return false
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return false
	if int(cfg.get_value("progresso", "versao", 1)) != SAVE_VERSION:
		return false   # salvamento do mundo antigo: começa do zero
	var etapas: Array = cfg.get_value("progresso", "etapas", [])
	var achados: Dictionary = cfg.get_value("progresso", "achados", {})
	for k in mini(etapas.size(), stage.size()):
		stage[k] = clampi(int(etapas[k]), 0, 3)
		challenges[k].restore(achados.get(str(k), []) as Array)
		if stage[k] == 1:
			challenges[k].activate()
		if stage[k] == 3:
			collected[k] = true
			sites[k].reveal(false)
	_current = int(cfg.get_value("progresso", "atual", -1))
	_voice = bool(cfg.get_value("progresso", "voz", true))
	ui.voice_check.set_pressed_no_signal(_voice)
	day.hour = float(cfg.get_value("progresso", "hora", day.hour))
	day.apply()
	player.global_position = cfg.get_value("progresso", "posicao", player.global_position)
	player.rotation.y = float(cfg.get_value("progresso", "rumo", player.rotation.y))
	if bool(cfg.get_value("progresso", "lanterna", false)):
		player.set_lantern(true)
	_flags = cfg.get_value("progresso", "flags", {})
	if montaria != null and montaria.ridden():
		montaria.dismount()
	if _mule_unlocked():
		var m: Dictionary = cfg.get_value("progresso", "mula", {})
		var pp := player.global_position
		var mpos: Vector3 = m.get("pos", pp + Vector3(2.0, 0, 0))
		var yaw := float(m.get("rumo", 0.0))
		_spawn_mule(mpos, Vector3(-sin(yaw), 0, -cos(yaw)))
		if bool(m.get("montado", false)):
			player.global_position = pp
			montaria.mount()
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

	# Chega ao primeiro acampamento: narração da história e começo do desafio.
	var s := sites[0]
	var stand := s.painting_global + (-s.global_transform.basis.z) * 2.2
	stand.y = world.height_at(stand.x, stand.z) + 0.1
	player.global_position = stand
	for f in 5:
		await get_tree().process_frame
	all_ok = _check(state == State.NARRATION and stage[0] == 1, "narração da história ao chegar") and all_ok
	_close_story()
	all_ok = _check(state == State.PLAYING and challenges[0].active, "desafio começou") and all_ok
	_look_from(stand, s.painting_global)
	for f in 5:
		await get_tree().process_frame
	all_ok = _check(_focus == s and _focus_kind == "painting", "obra em foco ao olhar para o cavalete") and all_ok
	await _interact()
	all_ok = _check(not s.collected, "obra continua coberta antes do desafio") and all_ok

	# Acha os objetos como uma criança: chega perto, olha e aperta [E].
	var ch0 := challenges[0]
	var looked := true
	for t in ch0.targets:
		var fp := ch0.focus_point(t)
		var away := s.global_position - fp
		away.y = 0.0
		var pos := fp + away.normalized() * 1.7
		pos.y = world.height_at(pos.x, pos.z) + 0.05
		player.global_position = pos
		player.velocity = Vector3.ZERO
		_look_from(pos, fp)
		for f in 4:
			await get_tree().process_frame
		if _focus_kind == "target" and str(_focus_target.get("key", "")) == str(t["key"]):
			await _interact()
		else:
			looked = false
			print("    sem foco em ", t["key"], " (", _focus_kind, ")")
			ch0.mark_found(t, true)
	all_ok = _check(looked, "olhou e pegou os %d objetos do desafio" % ch0.targets.size()) and all_ok
	await get_tree().create_timer(1.3).timeout
	all_ok = _check(state == State.REWARD and stage[0] == 2, "medalha ao completar o desafio") and all_ok
	_close_reward()
	player.global_position = stand
	_look_from(stand, s.painting_global)
	for f in 5:
		await get_tree().process_frame
	await _interact()
	all_ok = _check(collected[0] and s.collected and stage[0] == 3, "obra descoberta depois do desafio") and all_ok
	all_ok = _check(state == State.VIEWER, "visualizador aberto") and all_ok
	_close_viewer()
	all_ok = _check(state == State.PLAYING, "voltou a jogar") and all_ok

	# Todos os desafios da história montados e alcançáveis.
	var built := true
	var reach_ok := true
	for i in challenges.size():
		var ch := challenges[i]
		if ch.type != "sort_images" and ch.targets.is_empty():
			built = false
			print("    desafio sem alvos: ", i + 1, " ", ch.type)
		for t in ch.targets:
			if t["kind"] == "gaze":
				continue
			var b: Vector3 = t["base"]
			var far := Vector2(b.x - sites[i].global_position.x, b.z - sites[i].global_position.z).length()
			var wet: bool = world.height_at(b.x, b.z) < world.water_level - 0.05 and t["id"] != "peixe" and t["id"] != "libelula"
			if far > 75.0 or wet or not world.in_bounds(b.x, b.z, 20.0):
				reach_ok = false
				print("    alvo fora do lugar: ", i + 1, " ", t["key"], " dist %.0f" % far)
	all_ok = _check(built, "10 desafios da história montados") and all_ok
	all_ok = _check(reach_ok, "objetos dos desafios em terra firme, perto do acampamento") and all_ok
	all_ok = _check(challenges[2].water_spot != Vector3.INF, "acampamento do riacho tem água por perto") and all_ok
	var tracks_ok := true
	for t in challenges[1].targets:
		var b: Vector3 = t["base"]
		if world.trail_dist_at(b.x, b.z) > 2.5:
			tracks_ok = false
	all_ok = _check(tracks_ok and challenges[1].targets.size() == 5, "5 pegadas na trilha") and all_ok
	var gaze_ok := true
	var night_ch := challenges[8]
	night_ch.activate()
	day.hour = 22.0
	day.apply()
	var cam0 := player.camera.global_position
	for t in night_ch.targets:
		if t["kind"] != "gaze":
			continue
		var dir := night_ch._gaze_dir(t, cam0)
		night_ch.update_gaze(cam0, dir, 0.7)
		night_ch.update_gaze(cam0, dir, 0.7)
		if not t["found"]:
			gaze_ok = false
	all_ok = _check(gaze_ok, "à noite, olhar para a Lua e o Cruzeiro do Sul") and all_ok
	night_ch.deactivate()
	var sort_flag := [false]
	ui.sort_done.disconnect(_on_sort_done)
	var on_done := func() -> void: sort_flag[0] = true
	ui.sort_done.connect(on_done)
	_open_sorter()
	ui.sort_pick(ui.sort_button_for(3))
	var wrong_ok := not ui.sort_button_for(3).disabled
	for k in obras.size():
		ui.sort_pick(ui.sort_button_for(k))
	all_ok = _check(wrong_ok and bool(sort_flag[0]), "montar as memórias: erra, tenta de novo e completa") and all_ok
	ui.sort_done.disconnect(on_done)
	ui.sort_done.connect(_on_sort_done)
	_set_state(State.PLAYING)

	# Salvamento real em arquivo temporário.
	_args.erase("selftest")
	var cfg_path := save_path
	_save_progress()
	var cfg := ConfigFile.new()
	all_ok = _check(cfg.load(cfg_path) == OK and (cfg.get_value("progresso", "coletadas", []) as Array).has(0), "progresso salvo") and all_ok
	var st_before := stage.duplicate()
	var keys_before := challenges[0].found_keys()
	stage[0] = 0
	var loaded := _load_progress()
	all_ok = _check(loaded and stage == st_before and challenges[0].found_keys() == keys_before, "progresso recarregado (etapas e objetos achados)") and all_ok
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

	# Pistas: picada da trilha até o acampamento, fita na entrada e fumaça.
	var clues_ok := true
	for i in sites.size():
		var path := world.site_path[i]
		var gate := world.site_gate[i]
		if path.size() < 5 or world.trail_dist_at(gate.x, gate.z) > 5.0 or path[path.size() - 1].distance_to(sites[i].global_position) > 9.0:
			clues_ok = false
			print("    picada ruim no acampamento ", i + 1)
		var mid := path[path.size() / 2]
		if world.sample(world.forest, mid.x, mid.z) > 0.25 or world.sample(world.trail_mask, mid.x, mid.z) < 0.2:
			clues_ok = false
			print("    picada fechada no acampamento ", i + 1)
		if sites[i].get_node_or_null("Coluna") == null or i >= _fitas.size():
			clues_ok = false
	all_ok = _check(clues_ok, "cada acampamento tem picada, fita vermelha e coluna de fumaça") and all_ok
	# Bússola: muda longe, sente o acampamento quando está perto.
	var ka := world.nearest_trail_index(world.site_access[5])
	var kb := world.nearest_trail_index(world.site_access[6])
	var tm := world.trail[(ka + kb) / 2]
	player.global_position = Vector3(tm.x, world.height_at(tm.x, tm.z) + 0.1, tm.z)
	for f in 3:
		await get_tree().process_frame
	var far_quiet := not ui.compass.has_target
	var near_pt := world.site_gate[6]
	player.global_position = Vector3(near_pt.x, world.height_at(near_pt.x, near_pt.z) + 0.1, near_pt.z)
	for f in 3:
		await get_tree().process_frame
	all_ok = _check(far_quiet and ui.compass.has_target, "bússola só sente o acampamento de perto") and all_ok
	# Passou direto por um acampamento: aviso para voltar.
	var kp := mini(world.nearest_trail_index(world.site_access[6]) + 55, world.trail.size() - 1)
	var tp2 := world.trail[kp]
	player.global_position = Vector3(tp2.x, world.height_at(tp2.x, tp2.z) + 0.1, tp2.z)
	_trail_timer = 0.0
	for f in 10:
		await get_tree().process_frame
	all_ok = _check(_missed_hint[6], "aviso ao passar direto por um acampamento") and all_ok

	# Tropas: andam pela trilha, mantêm a fila e param diante do jogador (de dia).
	day.hour = 12.0
	day.apply()
	for c in caravans:
		c.end_camp_now()
		c.camped_tonight = false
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

	all_ok = await _test_pouso() and all_ok
	all_ok = await _test_mule() and all_ok

	var trail_len := 0.0
	for k in range(1, world.trail.size()):
		trail_len += world.trail[k].distance_to(world.trail[k - 1])
	print("  info  trilha com %.0f m, nível da água %.1f m" % [trail_len, world.water_level])
	print("RESULTADO: " + ("TUDO OK" if all_ok else "HÁ FALHAS"))
	get_tree().quit(0 if all_ok else 1)


## Pouso noturno: à noite a tropa sai da trilha, acende o fogo, senta,
## e depois de pouco tempo apaga e segue.
func _test_pouso() -> bool:
	var ok := true
	var c := caravans[0]
	c.place_at(0.45)
	c.camped_tonight = false
	player.global_position = _far_point(c.leader().global_position)
	c.camp_time = 20.0
	day.hour = 21.0
	day.apply()
	var camped := false
	for f in 1800:
		await get_tree().physics_frame
		if c.is_camped():
			camped = true
			break
	ok = _check(camped, "à noite a tropa para num pouso") and ok
	if not camped:
		day.hour = 12.0
		day.apply()
		return false
	await get_tree().physics_frame
	var lit := c.pouso.visible and c._fire_light.light_energy > 0.5 and c._fire_fx[0].emitting
	var placed := true
	var mules: Array[Vector3] = []
	for m in c.members:
		var n: Node3D = m["node"]
		var gp := n.global_position
		if world.trail_dist_at(gp.x, gp.z) < 3.0 or absf(gp.y - world.height_at(gp.x, gp.z)) > 0.3:
			placed = false
			print("    fora do lugar: ", m["tipo"], " ", gp)
		if str(m["tipo"]) != "tropeiro":
			mules.append(gp)
	for a in mules.size():
		for b in range(a + 1, mules.size()):
			if mules[a].distance_to(mules[b]) < 1.0:
				placed = false
	var seated := true
	for t in c.tropeiros:
		if not t.sitting or t.riding or t.global_position.distance_to(c.camp_center) > 2.5:
			seated = false
	ok = _check(lit, "fogo aceso no pouso") and ok
	ok = _check(placed, "mulas amarradas fora da trilha, no chão, sem se encostar") and ok
	ok = _check(seated, "tropeiros (até quem vinha montado) sentados em volta do fogo") and ok
	var left := false
	for f in 3000:
		await get_tree().physics_frame
		if c.pouso_state == "":
			left = true
			break
	var remounted := true
	for rd in c._riders:
		var r: Tropeiro = rd["node"]
		if not r.riding or not (r.get_parent().get_parent() is Mule):
			remounted = false
	var cs0 := c.cs
	for f in 300:
		await get_tree().physics_frame
	var moved := absf(c.cs - cs0)
	ok = _check(left and remounted and moved > 1.0, "pouso curto: apaga o fogo, monta e segue viagem (%.1f m)" % moved) and ok
	ok = _check(not c.is_camped() and c.camped_tonight, "só um pouso por noite") and ok
	c.camp_time = Caravan.CAMP_TIME
	day.hour = 12.0
	day.apply()
	return ok


## Mula: bloqueada antes do 3º acampamento; depois monta, anda, desce,
## atende ao assobio e fica salva.
func _test_mule() -> bool:
	var ok := true
	_set_state(State.PLAYING)
	var st2 := stage[MULE_CAMP]
	stage[MULE_CAMP] = 1
	_whistle_mule()
	ok = _check(montaria == null and not _mule_unlocked(), "sem mula antes do 3º acampamento") and ok
	stage[MULE_CAMP] = 2
	var k0 := world.trail.size() / 2
	var tp := world.trail[k0]
	var td := world.trail_direction(k0)
	player.global_position = Vector3(tp.x, world.height_at(tp.x, tp.z) + 0.1, tp.z)
	player.rotation.y = atan2(-td.x, -td.z)
	player.head.rotation.x = 0.0
	_reward_index = MULE_CAMP
	state = State.REWARD
	_close_reward()
	ok = _check(montaria != null and state == State.PLAYING, "ganhou a mula ao completar o 3º acampamento") and ok
	if montaria == null:
		return false
	for f in 5:
		await get_tree().process_frame
	_look_from(player.global_position, montaria.body_point())
	for f in 3:
		await get_tree().process_frame
	ok = _check(_focus_kind == "mule", "olhar para a mula mostra [E] Montar") and ok
	await _interact()
	for f in 20:
		await get_tree().physics_frame
	ok = _check(player.riding and montaria.ridden() and player.head.position.y > 2.2, "montou na mula (olhos mais altos)") and ok
	# Cavalga pela trilha.
	player.global_position = Vector3(tp.x, world.height_at(tp.x, tp.z) + 0.1, tp.z)
	player.rotation.y = atan2(-td.x, -td.z)
	for f in 10:
		await get_tree().physics_frame
	var r0 := player.global_position
	Input.action_press("move_forward")
	Input.action_press("sprint")
	for f in 120:
		await get_tree().physics_frame
	Input.action_release("move_forward")
	Input.action_release("sprint")
	var rode := Vector2(player.global_position.x - r0.x, player.global_position.z - r0.z).length()
	var gdif := player.global_position.y - world.height_at(player.global_position.x, player.global_position.z)
	ok = _check(rode > 15.0 and absf(gdif) < 0.6, "galopou %.1f m em 2 s, no chão" % rode) and ok
	# Desce (olhando para o céu, sem nada em foco).
	player.head.rotation.x = deg_to_rad(60.0)
	for f in 30:
		await get_tree().physics_frame
	ok = _check(_focus_kind == "dismount", "montado: [E] Descer da mula") and ok
	await _interact()
	var mp := montaria.mule.global_position
	var off := Vector2(player.global_position.x - mp.x, player.global_position.z - mp.z).length()
	ok = _check(not player.riding and not montaria.ridden() and absf(mp.y - world.height_at(mp.x, mp.z)) < 0.15 and off > 0.8, "desceu: mula parada no chão, ao lado") and ok
	# Anda para longe e assobia.
	var kf := mini(k0 + 70, world.trail.size() - 1)
	var fp := world.trail[kf]
	player.global_position = Vector3(fp.x, world.height_at(fp.x, fp.z) + 0.1, fp.z)
	for f in 5:
		await get_tree().physics_frame
	_whistle_mule()
	var came := false
	for f in 720:
		await get_tree().physics_frame
		if montaria.estado == "parada" and montaria.mule.global_position.distance_to(player.global_position) < 4.0:
			came = true
			break
	ok = _check(came, "assobio [R]: a mula vem até o jogador") and ok
	# Salva montado e recarrega.
	_look_from(player.global_position, montaria.body_point())
	for f in 3:
		await get_tree().process_frame
	await _interact()
	_save_progress()
	montaria.dismount()
	montaria.place(player.global_position + Vector3(30, 0, 0), Vector3.FORWARD)
	_load_progress()
	ok = _check(montaria.ridden() and player.riding, "mula salva e recarregada (montado)") and ok
	montaria.dismount()
	stage[MULE_CAMP] = maxi(st2, 2)
	return ok


func _look_from(from: Vector3, target: Vector3) -> void:
	var look := target - (from + Vector3(0, Player.EYE, 0))
	player.rotation.y = atan2(-look.x, -look.z)
	player.head.rotation.x = atan2(look.y, Vector2(look.x, look.z).length())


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
	if _args.has("active"):
		var ai := int(_args.get("site", "0"))
		stage[ai] = 1
		_current = ai
		challenges[ai].activate()
	if _args.has("target"):
		# Câmera olhando para o alvo k do desafio i (ex.: --target=2,0).
		var tp := str(_args["target"]).split(",")
		var ci := int(tp[0])
		var ch := challenges[ci]
		stage[ci] = 1
		_current = ci
		ch.activate()
		var t := ch.targets[int(tp[1])]
		var fp := ch.focus_point(t)
		var away := sites[ci].global_position - fp
		away.y = 0.0
		var cp := fp + away.normalized() * float(_args.get("dist", "2.6"))
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, fp)
	if _args.has("story"):
		var si := int(_args["story"])
		var c := _camp(si)
		var chs := _challenge_spec(si)
		ui.show_story("Acampamento %d de %d" % [si + 1, sites.size()], str(c.get("title", "")), str(c.get("narration", "")), str(chs.get("title", "")), str(chs.get("instruction", "")))
		ui.story.visible = true
	if _args.has("reward"):
		var ri := int(_args["reward"])
		stage[ri] = 2
		var r := _camp(ri).get("reward", {}) as Dictionary
		var b := _badge(ri)
		ui.show_reward(str(b.get("icon", "")), str(b.get("title", "")), str(_camp(ri).get("completion_text", "")), r.get("educational_page", r.get("story_unlock", {})) as Dictionary, "Agora descubra a obra no cavalete!")
		ui.reward.visible = true
	if _args.has("sorter"):
		_open_sorter()
		for k in 3:
			ui.sort_pick(ui.sort_button_for(k))
		ui.sort_pick(ui.sort_button_for(6))
	if _args.has("cert"):
		for k in stage.size():
			stage[k] = 3
		var fin := historia.get("final_completion", {}) as Dictionary
		ui.show_certificate(str(fin.get("title", "")), str(fin.get("message", "")), _badges())
		ui.ending.visible = true
	if _args.has("picada"):
		# Em pé na fita, olhando picada adentro.
		var pi := int(_args["picada"])
		var pth := world.site_path[pi]
		var g0 := world.site_gate[pi]
		g0.y = world.height_at(g0.x, g0.z)
		player.global_position = g0
		_look_from(g0, pth[mini(int(_args.get("ahead", "12")), pth.size() - 1)] + Vector3(0, 0.6, 0))
	if _args.has("gate"):
		# Na trilha, um pouco antes da entrada da picada, olhando para a fita.
		var gi := int(_args["gate"])
		var ak := world.nearest_trail_index(world.site_access[gi])
		var k0 := maxi(ak - int(_args.get("back", "8")), 0)
		var cp := world.trail[k0]
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		var aim := world.site_gate[gi].lerp(sites[gi].global_position, float(_args.get("aim", "0.3"))) + Vector3(0, float(_args.get("up", "1.0")), 0)
		_look_from(cp, aim)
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
	if _args.has("pouso"):
		# A tropa i acampada; câmera do lado da trilha olhando o fogo.
		var c := caravans[int(_args["pouso"])]
		c.place_at(float(_args.get("frac", "0.45")))
		for f in 5:
			await get_tree().physics_frame
		if c.camp_now():
			for f in 10:
				await get_tree().physics_frame
			var cam := c.pouso.global_transform * Vector3(float(_args.get("cx", "2.5")), 0, float(_args.get("cz", "6.5")))
			cam.y = world.height_at(cam.x, cam.z)
			player.global_position = cam
			_look_from(cam, c.camp_center + Vector3(0, 0.7, 0))
		else:
			print("Sem lugar para o pouso aqui.")
	if _args.has("mula") or _args.has("montado"):
		# --mula: a mula parada à frente; --montado: o jogador em cima dela.
		stage[MULE_CAMP] = 2
		var mf := player.forward()
		mf.y = 0.0
		mf = mf.normalized()
		if _args.has("montado"):
			_spawn_mule(player.global_position, mf)
			var pitch := player.head.rotation.x
			montaria.mount()
			player.head.rotation.x = pitch
			for f in 30:
				await get_tree().physics_frame
			if _args.has("walk"):
				Input.action_press("move_forward")
				for f in int(_args["walk"]):
					await get_tree().physics_frame
				Input.action_release("move_forward")
		else:
			var right := Vector3(-mf.z, 0, mf.x)
			_spawn_mule(player.global_position + mf * float(_args.get("dist", "4.0")), right)
			_look_from(player.global_position, montaria.body_point() - Vector3(0, 0.4, 0))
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
