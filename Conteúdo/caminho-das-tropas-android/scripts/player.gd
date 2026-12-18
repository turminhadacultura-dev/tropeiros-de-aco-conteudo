class_name Player
extends CharacterBody3D
## Jogador em primeira pessoa: caminhar, correr, pular, lanterna,
## balanço da cabeça e passos com som conforme o chão (trilha, capim ou água).

const WALK := 4.0
const RUN := 7.5
const JUMP := 4.4
const GRAVITY := 14.0
const EYE := 1.6
## Montado na mula: olhos mais altos e passo mais largo.
const EYE_RIDE := 2.4
const RIDE_WALK := 6.5
const RIDE_RUN := 11.0
const RIDE_TURN := 1.9
## Agachado: olhos baixos e passo lento (para passar sem ser visto).
const EYE_CROUCH := 0.95
const CROUCH := 2.0
## Nadar (a Fase 5, o Iapó): o passo é curto e a água segura o corpo.
const SWIM := 3.0
## A profundidade em que o corpo passa a boiar na superfície.
const PROFUNDIDADE_NADO := 1.0

var enabled := false
## Congelado: o corpo para de obedecer à física (a travessia da linha mexe na
## posição do jogador por tween — sem isso, a gravidade briga com o tween).
var frozen := false
var mouse_sens := 0.0022
var world: WorldGen
var head: Node3D
var camera: Camera3D
var lantern: SpotLight3D
var steps: Dictionary = {}

var riding := false
var crouching := false
## Multiplica a velocidade (o veneno da jararaca deixa o passo lento).
var ritmo_viagem := 1.0
var speed_mult := 1.0
## As botas de morro (3ª fenda): a subida cansa bem menos.
var botas := false
## Multiplica a gravidade (a Fase 4: o ar oscila entre leve e pesada).
var gravity_mult := 1.0
## Nadar: o corpo boia na água funda (a corredeira do Iapó).
var nado := false
## A fase pode ter água funda para nadar (só a Fase 5, a corredeira do Iapó):
## nas outras fases o corpo nunca boia, mesmo onde o rio é fundo.
var pode_nadar := false
## O empurrao da correnteza (m/s): só vale enquanto o corpo está na água.
var correnteza := Vector3.ZERO
var subida := 0.0   # inclinação da subida sob os pés (0 = plano; 0,3 = 30%)
var _running := false
var _eye := EYE
var _body_col: CollisionShape3D
var _lantern_on := false
var _bob := 0.0
var _last_step_phase := 0.0
var _step_player: AudioStreamPlayer3D
var _rng := RandomNumberGenerator.new()
var reduzir_movimento := false
var _tremor := 0.0
var _tremor_forca := 0.0


func _ready() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.75
	col.shape = cap
	col.position.y = 0.875
	add_child(col)
	# Corpo da mula (só ativo quando montado): cápsula deitada, à frente e acima do chão.
	_body_col = CollisionShape3D.new()
	var body_cap := CapsuleShape3D.new()
	body_cap.radius = 0.3
	body_cap.height = 2.1
	_body_col.shape = body_cap
	_body_col.transform = Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.3, -0.35))
	_body_col.disabled = true
	add_child(_body_col)
	floor_snap_length = 0.5
	floor_max_angle = deg_to_rad(50.0)

	head = Node3D.new()
	head.position.y = EYE
	add_child(head)
	camera = Camera3D.new()
	camera.fov = 72.0
	camera.near = 0.06
	camera.far = 1600.0
	camera.current = true
	head.add_child(camera)

	lantern = SpotLight3D.new()
	lantern.light_color = Color(1.0, 0.82, 0.55)
	lantern.light_energy = 0.0
	lantern.spot_range = 30.0
	lantern.spot_angle = 34.0
	lantern.spot_attenuation = 1.2
	lantern.shadow_enabled = true
	lantern.light_volumetric_fog_energy = 0.6
	lantern.position = Vector3(0.25, -0.25, -0.1)
	camera.add_child(lantern)

	_step_player = AudioStreamPlayer3D.new()

	_step_player.bus = "Efeitos"
	_step_player.unit_size = 6.0
	_step_player.volume_db = -6.0
	add_child(_step_player)


func set_lantern(on: bool) -> void:
	_lantern_on = on
	var tw := create_tween()
	tw.tween_property(lantern, "light_energy", 3.2 if on else 0.0, 0.25)


func set_riding(on: bool) -> void:
	riding = on
	crouching = false
	_body_col.disabled = not on
	var tw := create_tween()
	tw.tween_property(self, "_eye", EYE_RIDE if on else EYE, 0.35).set_trans(Tween.TRANS_SINE)


func lantern_on() -> bool:
	return _lantern_on


func set_crouching(on: bool) -> void:
	if on == crouching:
		return
	crouching = on and not riding
	var tw := create_tween()
	var target := EYE_RIDE if riding else (EYE_CROUCH if crouching else EYE)
	tw.tween_property(self, "_eye", target, 0.22).set_trans(Tween.TRANS_SINE)


## Correndo de verdade (Shift e andando, de pé).
func is_running() -> bool:
	return _running and Vector2(velocity.x, velocity.z).length() > 5.0


## Quanto o jogador chama atenção: agachado 0,55; correndo ou montado, mais.
func noise_mult() -> float:
	if riding:
		return 1.4
	if crouching:
		return 0.55
	return 1.5 if is_running() else 1.0


func forward() -> Vector3:
	return -camera.global_transform.basis.z


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		var m := event as InputEventMouseMotion
		rotate_y(-m.relative.x * mouse_sens)
		head.rotation.x = clampf(head.rotation.x - m.relative.y * mouse_sens, deg_to_rad(-88), deg_to_rad(88))


func _physics_process(delta: float) -> void:
	if frozen:
		# O tween manda na posição: a física não mexe (nem na gravidade).
		velocity = Vector3.ZERO
		return
	if not is_on_floor():
		velocity.y -= GRAVITY * gravity_mult * delta

	var input := Vector2.ZERO
	var running := false
	if enabled:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		running = Input.is_action_pressed("sprint")
		if Input.is_action_just_pressed("crouch") and not riding:
			set_crouching(not crouching)
		if Input.is_action_just_pressed("jump") and is_on_floor() and not riding:
			if crouching:
				set_crouching(false)
			else:
				velocity.y = JUMP
		if running and crouching and input.length() > 0.1:
			set_crouching(false)

	var in_water := world != null and global_position.y < world.water_level - 0.15
	# Nadar: na água funda o corpo boia na superfície (a corredeira do Iapó).
	# A profundidade é a do leito (não a do corpo, que boia na tona).
	var profundidade := 0.0
	if world != null:
		profundidade = world.water_level - world.height_at(global_position.x, global_position.z)
	nado = pode_nadar and profundidade > PROFUNDIDADE_NADO
	var speed := RUN if running else WALK
	if riding:
		# A mula não anda de lado: A/D viram, W/S andam (de ré, devagar).
		rotate_y(-input.x * RIDE_TURN * delta)
		input.x = 0.0
		speed = RIDE_RUN if running else RIDE_WALK
		if input.y > 0.0:
			input.y *= 0.35
	if crouching and not riding:
		speed = CROUCH
	if in_water and not nado:
		speed *= 0.8 if riding else 0.55
	if nado:
		# Na água não se corre: o passo é de nadador.
		speed = SWIM
		running = false
	# Subida forte cansa (pedido do usuário, 04/12/2026): quanto mais íngreme, mais
	# devagar; a pé sofre mais que montado na mula. Na descida, um pouco mais leve.
	subida = 0.0
	if is_on_floor() and input.length() > 0.1:
		var n := get_floor_normal()
		var mv := (transform.basis * Vector3(input.x, 0.0, input.y))
		mv.y = 0.0
		if mv.length() > 0.01 and n.y > 0.2:
			subida = -Vector2(n.x, n.z).dot(Vector2(mv.x, mv.z).normalized()) / n.y
			if subida > 0.06:
				var cansaco := 1.1 if riding else 2.2
				var piso := 0.4 if riding else 0.32
				if botas:
					cansaco *= 0.35
					piso = 0.75
				speed *= clampf(1.0 - (subida - 0.06) * cansaco, piso, 1.0)
	speed *= speed_mult * ritmo_viagem
	_running = running and input.length() > 0.1 and not crouching
	var dir := (transform.basis * Vector3(input.x, 0.0, input.y))
	dir.y = 0.0
	dir = dir.normalized() * minf(input.length(), 1.0)
	# A correnteza empurra quem nada: para chegar à outra margem o tropeiro
	# nada na diagonal, contra a água.
	var alvo := dir * speed
	if nado:
		alvo += correnteza
	var accel := 10.0 if is_on_floor() else 3.0
	if world != null and world.forma == "bosque_gelo" and global_position.y < world.water_level + 0.3 and is_on_floor() and not crouching:
		accel = 1.65
	if nado:
		# A água arrasta: o corpo entra devagar na velocidade nova.
		accel = 2.5
		velocity.y = 0.0
	velocity.x = lerpf(velocity.x, alvo.x, clampf(accel * delta, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, alvo.z, clampf(accel * delta, 0.0, 1.0))
	# Nadando, o corpo fica na superfície em vez de andar no leito. Isto
	# acontece ANTES do movimento: escrever a posicao depois passaria por
	# cima da colisao (o corpo entrava na margem).
	if nado and world != null:
		var superficie := world.water_level - 0.75
		var alvo_y := lerpf(global_position.y, superficie, clampf(delta * 6.0, 0.0, 1.0))
		global_position.y = maxf(alvo_y, world.height_at(global_position.x, global_position.z) + 0.35)
		velocity.y = 0.0
	move_and_slide()

	# Limite do mundo.
	global_position.x = clampf(global_position.x, -WorldGen.HALF_X + 25.0, WorldGen.HALF_X - 25.0)
	global_position.z = clampf(global_position.z, -WorldGen.HALF_Z + 40.0, WorldGen.HALF_Z - 40.0)
	if world and global_position.y < world.height_at(global_position.x, global_position.z) - 2.0:
		global_position.y = world.height_at(global_position.x, global_position.z) + 0.5
		velocity = Vector3.ZERO

	# Balanço da cabeça e passos.
	var hspeed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and hspeed > 0.5:
		_bob += delta * hspeed * (0.75 if riding else 1.7)
		var phase := sin(_bob)
		if _last_step_phase > -0.95 and phase <= -0.95 and not riding:
			_play_step(in_water, running)
		_last_step_phase = phase
	else:
		_bob = lerpf(_bob, roundf(_bob / PI) * PI, clampf(delta * 6.0, 0.0, 1.0))
	var amp := 0.045 if hspeed > 5.0 else 0.03
	var ref := WALK
	if riding:
		# No lombo o balanço é mais lento e suave.
		amp = 0.035
		ref = RIDE_WALK * 1.6
	head.position.y = _eye + sin(_bob) * amp * clampf(hspeed / ref, 0.0, 1.3)
	head.position.x = cos(_bob * 0.5) * amp * 0.6 * clampf(hspeed / ref, 0.0, 1.3)
	_tremor_camera(delta)


## Vibra a câmera por um instante: é o pulso do salto temporal (roteiro §7.1).
func tremor(forca: float, duracao: float) -> void:
	_tremor_forca = forca
	_tremor = duracao


func _tremor_camera(delta: float) -> void:
	if _tremor > 0.0:
		_tremor -= delta
		var amp := _tremor_forca * (0.2 if reduzir_movimento else 1.0) * clampf(_tremor / 0.35, 0.0, 1.0)
		camera.position = Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * amp * 0.05
		camera.rotation.z = randf_range(-1.0, 1.0) * amp * 0.03
		return
	if _tremor_forca > 0.0:
		camera.position = Vector3.ZERO
		camera.rotation.z = 0.0
		_tremor_forca = 0.0


func _play_step(in_water: bool, running: bool) -> void:
	if steps.is_empty():
		return
	var key := "grass"
	if in_water:
		key = "water"
	elif world and world.sample(world.trail_mask, global_position.x, global_position.z) > 0.4:
		key = "dirt"
	var list: Array = steps[key]
	_step_player.stream = list[_rng.randi() % list.size()]
	_step_player.pitch_scale = _rng.randf_range(0.88, 1.12)
	_step_player.volume_db = -3.0 if running else -7.0
	_step_player.play()
