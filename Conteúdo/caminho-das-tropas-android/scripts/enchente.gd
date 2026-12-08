class_name Enchente
extends Node3D
## Enchente do rio Iapó, ligada à história (pedido do usuário, 04/12/2026): a chuva
## começa um pouco antes do Pouso de Santana do Iapó (`start_storm`), a água sobe e o
## vau fica intransponível até o jogador dormir uma noite no pouso (`recede_now`).
## Durante a cheia, uma barreira invisível segue o leito do rio (a ponte rio acima
## também fica debaixo d'água) e as tropas param antes do vau.

signal changed(state: String)

const RISE := 40.0                   # s para subir (e para baixar)
const CALM_MIN := 300.0              # 5 a 10 min de rio calmo
const CALM_MAX := 600.0
const FULL_MIN := 150.0              # 2,5 a 4 min de cheia
const FULL_MAX := 240.0
const HEIGHT := 1.25                 # quanto a água sobe (m)
const BLOCK_AT := 0.55               # nível a partir do qual não se passa
const HALF_Z := 70.0                 # faixa do vale coberta pela água da cheia

var world: WorldGen
var player: Node3D
var state := "calmo"                 # calmo, subindo, cheio, baixando
var level := 0.0                     # 0 = rio normal, 1 = cheia
var timer := 0.0
var water: MeshInstance3D
var barrier: StaticBody3D
var _rng := RandomNumberGenerator.new()


func setup(w: WorldGen, p_player: Node3D, water_mat: ShaderMaterial, seed_value: int) -> void:
	world = w
	player = p_player
	_rng.seed = seed_value
	timer = _rng.randf_range(CALM_MIN * 0.6, CALM_MAX * 0.8)
	# Água barrenta da cheia (mesmo shader da água, outra cor).
	var mat := water_mat.duplicate() as ShaderMaterial
	mat.set_shader_parameter("shallow", Color(0.38, 0.28, 0.17))
	mat.set_shader_parameter("deep", Color(0.17, 0.11, 0.06))
	var plane := PlaneMesh.new()
	plane.size = Vector2(WorldGen.SIZE_X, HALF_Z * 2.0)
	plane.subdivide_width = 12
	plane.subdivide_depth = 6
	plane.material = mat
	water = MeshInstance3D.new()
	water.name = "AguaDaCheia"
	water.mesh = plane
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water.position = Vector3(0, w.water_level, w.stream_z)
	water.visible = false
	add_child(water)
	# Barreira ao longo do leito (o mesmo traçado de WorldGen.gen_stream).
	barrier = StaticBody3D.new()
	barrier.name = "Correnteza"
	add_child(barrier)
	var x := -WorldGen.HALF_X
	while x < WorldGen.HALF_X:
		var x1 := x + 8.0
		var a := Vector3(x, 0, stream_center(x))
		var b := Vector3(x1, 0, stream_center(x1))
		var mid := (a + b) * 0.5
		var seg := b - a
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(seg.length() + 0.6, 12.0, 2.5)
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, -atan2(seg.z, seg.x)), Vector3(mid.x, w.water_level + 2.0, mid.z))
		barrier.add_child(cs)
		x = x1
	_set_blocked(false)


func stream_center(x: float) -> float:
	return world.stream_z + sin(x * 0.025) * 14.0 + sin(x * 0.07 + 1.0) * 4.0


func blocked() -> bool:
	return level >= BLOCK_AT


func flooding() -> bool:
	return state != "calmo"


## A chuva começou: o rio sobe e fica cheio até `recede_now`.
func start_storm() -> void:
	if state == "calmo":
		state = "subindo"
		changed.emit(state)


## Passou a noite: de manhã a água já baixou.
func recede_now() -> void:
	force("calmo")


## Força um estado (autoteste e capturas): "cheio" ou "calmo".
func force(s: String) -> void:
	state = s
	level = 1.0 if s == "cheio" else 0.0
	timer = _rng.randf_range(FULL_MIN, FULL_MAX) if s == "cheio" else _rng.randf_range(CALM_MIN, CALM_MAX)
	_apply()
	changed.emit(state)


func _set_blocked(on: bool) -> void:
	barrier.collision_layer = 1 if on else 0
	barrier.collision_mask = 0


func _apply() -> void:
	water.visible = level > 0.01
	water.position.y = world.water_level + level * HEIGHT
	_set_blocked(blocked())


func _process(dt: float) -> void:
	if world == null:
		return
	var prev := state
	match state:
		"subindo":
			level = minf(level + dt / RISE, 1.0)
			if level >= 1.0:
				state = "cheio"
		"baixando":
			level = maxf(level - dt / RISE, 0.0)
			if level <= 0.0:
				state = "calmo"
				timer = _rng.randf_range(CALM_MIN, CALM_MAX)
	_apply()
	if state != prev:
		changed.emit(state)


## Distância do jogador ao leito (para avisos).
func player_dist() -> float:
	var pp := player.global_position
	return absf(pp.z - stream_center(pp.x))
