class_name Montaria
extends Node3D
## A mula do jogador (liberada depois do 3º acampamento).
## Estados: "parada" (amarrada onde ficou), "vindo" (atendeu ao assobio)
## e "montada" (presa ao jogador, que anda mais rápido).

const COME_SPEED := 3.6
const COME_STOP := 2.8
const MOUNT_REACH := 3.4
## Distância do assobio além da qual a mula "aparece" mais perto antes de vir.
const FAR_CALL := 45.0

var mule: Mule
var world: WorldGen
var player: Player
var estado := "parada"

var _last_pos := Vector3.ZERO
var _whistle: AudioStreamPlayer3D


func setup(w: WorldGen, p: Player, sounds: Dictionary) -> void:
	world = w
	player = p
	mule = Mule.new()
	mule.name = "MulaDoJogador"
	add_child(mule)
	mule.build("sela", 3303, sounds)   # pelagem castanho-clara
	_whistle = AudioStreamPlayer3D.new()
	_whistle.bus = "Efeitos"
	_whistle.stream = sounds.get("whistle")
	_whistle.unit_size = 8.0
	_whistle.volume_db = -4.0
	add_child(_whistle)


## Coloca a mula parada num ponto do chão, olhando na direção `facing`.
func place(p: Vector3, facing: Vector3) -> void:
	if estado == "montada":
		return
	estado = "parada"
	p.y = world.height_at(p.x, p.z)
	mule.global_position = p
	facing.y = 0.0
	if facing.length() > 0.01:
		mule.global_basis = Basis.looking_at(facing.normalized(), Vector3.UP)
	_last_pos = p


func ridden() -> bool:
	return estado == "montada"


## Ponto do lombo, para mirar e para medir distância.
func body_point() -> Vector3:
	return mule.global_position + Vector3(0, 1.2, 0)


func can_mount(cam: Vector3, fwd: Vector3) -> bool:
	if estado == "montada":
		return false
	var bp := body_point()
	var to := bp - cam
	if to.length() > MOUNT_REACH:
		# Também vale olhar para a cabeça ou a garupa.
		var near := minf(cam.distance_to(bp - mule.global_basis.z * 0.9), cam.distance_to(bp + mule.global_basis.z * 0.7))
		if near > MOUNT_REACH:
			return false
	return to.normalized().dot(fwd) > 0.45


func mount() -> void:
	if estado == "montada":
		return
	estado = "montada"
	var p := mule.global_position
	p.y = world.height_at(p.x, p.z) + 0.05
	player.global_position = p
	var f := -mule.global_basis.z
	player.rotation.y = atan2(-f.x, -f.z)
	player.head.rotation.x = deg_to_rad(-6.0)
	mule.reparent(player, false)
	mule.transform = Transform3D(Basis(), Vector3(0, 0, -0.05))
	player.set_riding(true)
	_last_pos = player.global_position


func dismount() -> void:
	if estado != "montada":
		return
	var xf := mule.global_transform
	var yaw := player.rotation.y
	mule.reparent(self, false)
	mule.global_transform = Transform3D(Basis(Vector3.UP, yaw), xf.origin)
	mule.global_position.y = world.height_at(xf.origin.x, xf.origin.z)
	estado = "parada"
	player.set_riding(false)
	# O jogador desce pelo lado esquerdo da mula.
	var side := -player.global_basis.x * 1.3
	var p := player.global_position + side
	p.y = world.height_at(p.x, p.z) + 0.1
	player.global_position = p
	player.velocity = Vector3.ZERO
	_last_pos = mule.global_position


## Assobio: a mula vem até o jogador. Devolve false se já está perto.
func call_to(target: Vector3, from_dir: Vector3) -> bool:
	if estado == "montada":
		return false
	_whistle.global_position = target + Vector3(0, 1.6, 0)
	_whistle.play()
	var d := Vector2(mule.global_position.x - target.x, mule.global_position.z - target.z).length()
	if d < COME_STOP + 1.0:
		return false
	if d > FAR_CALL:
		# Longe demais: ela "chega trotando" de trás do jogador.
		var back := -from_dir
		back.y = 0.0
		back = back.normalized()
		var start := target + back * 22.0
		if world.height_at(start.x, start.z) < world.water_level + 0.1 or not world.in_bounds(start.x, start.z, 30.0):
			start = target + back * 8.0
		place(start, target - start)
	estado = "vindo"
	return true


func _process(delta: float) -> void:
	if mule == null or player == null:
		return
	match estado:
		"montada":
			var p := player.global_position
			var dist := Vector2(p.x - _last_pos.x, p.z - _last_pos.z).length()
			_last_pos = p
			# Inclina a mula conforme a ladeira.
			var f := -player.global_basis.z
			var hf := world.height_at(p.x + f.x * 0.9, p.z + f.z * 0.9)
			var hb := world.height_at(p.x - f.x * 0.9, p.z - f.z * 0.9)
			mule.rotation.x = lerpf(mule.rotation.x, clampf(atan2(hf - hb, 1.8), -0.45, 0.45), clampf(delta * 6.0, 0.0, 1.0))
			mule.animate(minf(dist, 1.0), delta, true)
		"vindo":
			var target := player.global_position
			var to := target - mule.global_position
			to.y = 0.0
			var d := to.length()
			if d <= COME_STOP + 0.05:
				estado = "parada"
				mule.animate(0.0, delta, true)
				return
			var step := minf(COME_SPEED * delta, d - COME_STOP)
			var dir := to / d
			var np := mule.global_position + dir * step
			np.y = world.height_at(np.x, np.z)
			mule.global_basis = mule.global_basis.slerp(Basis.looking_at(dir, Vector3.UP), clampf(delta * 5.0, 0.0, 1.0)).orthonormalized()
			mule.global_position = np
			mule.animate(step, delta, true)
		_:
			var near := mule.global_position.distance_to(player.global_position) < 90.0
			mule.animate(0.0, delta, near)
