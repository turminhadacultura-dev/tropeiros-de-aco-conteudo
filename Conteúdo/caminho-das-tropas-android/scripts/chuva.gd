class_name Chuva
extends Node3D
## Chuva que cai em volta do jogador: gotas (partículas), barulho de chuva e
## céu fechado. `alvo` vai de 0 (sem chuva) a 1 (temporal); a intensidade
## acompanha devagar.

var alvo := 0.0
var forca := 0.0
var day: DayCycle
var sky_mat: ShaderMaterial
var _gotas: GPUParticles3D
var _som: AudioStreamPlayer
var _cover0 := 0.42


## `som` é o efeito gravado da chuva (`audio/efeitos/<som>.ogg`): "chuva" é o
## temporal, "moncao" a chuva fina da Fase 5. Sem o arquivo, a chuva é sintetizada.
func setup(p_day: DayCycle, p_sky: ShaderMaterial, som := "chuva") -> void:
	day = p_day
	sky_mat = p_sky
	if sky_mat and sky_mat.get_shader_parameter("cloud_cover") != null:
		_cover0 = float(sky_mat.get_shader_parameter("cloud_cover"))
	_gotas = GPUParticles3D.new()
	_gotas.name = "Gotas"
	_gotas.amount = 2600
	_gotas.lifetime = 1.1
	_gotas.local_coords = false
	_gotas.emitting = false
	_gotas.visibility_aabb = AABB(Vector3(-30, -30, -30), Vector3(60, 60, 60))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(22, 1, 22)
	pm.direction = Vector3(0.08, -1, 0.04)
	pm.spread = 2.0
	pm.initial_velocity_min = 20.0
	pm.initial_velocity_max = 25.0
	pm.gravity = Vector3.ZERO
	_gotas.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(0.018, 0.55)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.78, 0.82, 0.9, 0.32)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = m
	_gotas.draw_pass_1 = q
	_gotas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_gotas)
	_som = AudioStreamPlayer.new()
	_som.bus = "Efeitos"
	_som.name = "Som"
	_som.stream = Ambience.efeito(som)
	if _som.stream == null:
		_som.stream = _som_de_chuva()
	_som.volume_db = -80.0
	add_child(_som)


func _process(dt: float) -> void:
	if _gotas == null:
		return
	forca = move_toward(forca, alvo, dt * 0.12)
	var cam := get_viewport().get_camera_3d()
	if cam:
		_gotas.global_position = cam.global_position + Vector3(0, 9, 0)
	_gotas.emitting = forca > 0.05
	_gotas.amount_ratio = clampf(forca, 0.0, 1.0)
	if forca > 0.01:
		if not _som.playing:
			_som.play()
		_som.volume_db = linear_to_db(forca * 0.55)
	elif _som.playing:
		_som.stop()
	if day:
		day.rain = forca
	if sky_mat:
		sky_mat.set_shader_parameter("cloud_cover", lerpf(_cover0, 0.95, forca))


## Força a intensidade na hora (carregar o jogo, autoteste).
func agora(v: float) -> void:
	alvo = v
	forca = v


static func _som_de_chuva() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var n := int(5.0 * Ambience.RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var b1 := 0.0
	var prev := 0.0
	var pingo := 0.0
	for k in n:
		var w := rng.randf() * 2.0 - 1.0
		var hp := w - prev          # chiado agudo (água caindo nas folhas)
		prev = w
		b1 = (b1 + 0.08 * w) / 1.08  # ronco grave do temporal
		if rng.randf() < 0.0016:
			pingo = rng.randf_range(0.3, 0.7)
		pingo *= 0.993
		s[k] = hp * 0.22 + b1 * 1.6 + w * pingo * 0.25
	return Ambience._fade_loop(s)
