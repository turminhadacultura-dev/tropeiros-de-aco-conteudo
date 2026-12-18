class_name MulaV5
extends Mule
## As mulas V5 do Blender (16/12/2026): corpo contínuo com esqueleto e passo de quatro tempos (1,375 s em laço),
## um `.glb` por mula, todos feitos por `exportar_nova_pasta.py -- mula_v5:<nome>`.
##   madrinha  -> 4 pelagens (mula_v5_madrinha, _baia, _castanha, _tordilha), com coleira e cincerro
##   carga     -> 4 cargas (mula_v5_carga_balaios, _barril, _bruacas, _fardos)
##   sela      -> mula_v5_adulta (a que leva o tropeiro montado)
## Tem a mesma cara do `Mule` (body, saddle_xf, attach_rider, animate); `MulaV5.nova()` devolve a do Blender e,
## se o `.glb` não existir, a mula de peças de sempre.

const MADRINHAS := ["mula_v5_madrinha", "mula_v5_madrinha_baia", "mula_v5_madrinha_castanha", "mula_v5_madrinha_tordilha"]
const CARGAS := ["mula_v5_carga_balaios", "mula_v5_carga_barril", "mula_v5_carga_bruacas", "mula_v5_carga_fardos"]
const SELA := "mula_v5_adulta"
## A mula do jogador: a madrinha castanha, com cincerro (a 3ª fenda a faz guiar a tropa).
const MONTARIA := "mula_v5_madrinha_castanha"

## Com `gestos` ligado (a mula do jogador) o passo é avançado à mão, e por cima dele a cabeça e as orelhas
## obedecem a `cabeca_alvo` e `orelhas_alvo`. Desligado, nada muda: o passo anda sozinho.
var gestos := false
## x = quanto a cabeça desce (rad, positivo = para baixo), y = quanto vira para o lado (rad).
var cabeca_alvo := Vector2.ZERO
## -1 = orelhas coladas para trás (nervosa), 0 = soltas, 1 = em pé e à frente (alerta).
var orelhas_alvo := 0.0
var _passo: AnimationPlayer
var _osso_nuca := -1
var _skel: Skeleton3D
var _no_nuca: Node3D
var _orelhas: Array[Node3D] = []
var _orelhas_base: Array[Basis] = []
var _cab := Vector2.ZERO
var _orelha := 0.0
var _tique := 0.0


## O modelo (sem a pasta) que vale para o tipo e a semente.
static func modelo_de(p_kind: String, seed_value: int) -> String:
	var lista: Array
	match p_kind:
		"madrinha":
			lista = MADRINHAS
		"sela":
			return SELA
		"montaria":
			return MONTARIA
		_:
			lista = CARGAS
	return lista[absi(seed_value) % lista.size()]


## A mula do Blender para o tipo, ou a mula de peças se faltar o `.glb`. Chame `build` depois.
static func nova(p_kind: String, seed_value: int) -> Mule:
	if Modelos.tem("personagens/" + modelo_de(p_kind, seed_value)):
		return MulaV5.new()
	return Mule.new()


func build(p_kind: String, seed_value: int, sounds: Dictionary) -> void:
	kind = p_kind
	_rng.seed = seed_value
	_sounds = sounds
	var I := Transform3D()
	body = piv(self, I, I)
	neck = piv(body, I, I)
	head = piv(neck, I, I)
	var mula := Modelos.criar("personagens/" + modelo_de(kind, seed_value))
	body.add_child(mula)
	_achar_gestos(mula)
	_passo = mula.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _passo != null and _passo.has_animation("Animation"):
		_passo.get_animation("Animation").loop_mode = Animation.LOOP_LINEAR
		_passo.play("Animation")
		_passo.speed_scale = 0.0
		_passo.seek(_rng.randf() * 1.375, true)   # cada mula começa num ponto do passo
	saddle_xf = Transform3D(Basis(), Vector3(0, 1.6, 0.05))
	hoof_player = AudioStreamPlayer3D.new()
	hoof_player.bus = "Efeitos"
	hoof_player.unit_size = 3.0
	hoof_player.max_distance = 28.0
	hoof_player.volume_db = -10.0
	add_child(hoof_player)
	if kind == "madrinha" or kind == "montaria":
		bell_player = AudioStreamPlayer3D.new()
		bell_player.bus = "Efeitos"
		bell_player.stream = sounds["bell"]
		bell_player.unit_size = 6.0
		bell_player.max_distance = 70.0
		bell_player.volume_db = -6.0
		bell_player.position = Vector3(0, 1.0, -0.9)
		add_child(bell_player)


func animate(dist: float, dt: float, detail: bool) -> void:
	_t += dt
	var moving := clampf(dist / maxf(dt, 0.0001) / 1.2, 0.0, 1.0)
	_move = lerpf(_move, moving, clampf(dt * 4.0, 0.0, 1.0))
	if advance(dist, STRIDE) and _move > 0.3 and detail:
		_play_hoof()
		if bell_player and _quarter % 2 == 0:
			bell_player.pitch_scale = _rng.randf_range(0.96, 1.04)
			bell_player.play()
	if rider and rider.has_method("animate_riding"):
		rider.call("animate_riding", _move, phase, dt)
	if _passo != null:
		var veloc := _move * 1.1 if detail else 0.0
		if gestos:
			# Passo à mão (sempre um tiquinho, para a pose ser reescrita) e os gestos por cima.
			_passo.speed_scale = 1.0
			_passo.advance(dt * veloc + 0.0001)
			_aplicar_gestos(dt)
		else:
			_passo.speed_scale = veloc


## Acha o esqueleto, o nó rígido da cabeça (`Nuca`) e as duas orelhas do `.glb`.
func _achar_gestos(mula: Node3D) -> void:
	for sk: Skeleton3D in mula.find_children("*", "Skeleton3D", true, false):
		_skel = sk
	if _skel != null:
		# O importador renomeia o osso (Nuca_2) porque já existe um nó Nuca (a cabeça rígida).
		for i in _skel.get_bone_count():
			if _skel.get_bone_name(i).begins_with("Nuca"):
				_osso_nuca = i
	_no_nuca = mula.find_child("Nuca", true, false) as Node3D
	for nome in ["Orelha E", "Orelha D"]:
		var o := mula.find_child(nome, true, false) as Node3D
		if o != null:
			_orelhas.append(o)
			_orelhas_base.append(o.basis)


## Liga os gestos: o passo passa a ser avançado por `animate`.
func ativar_gestos() -> void:
	gestos = true
	if _passo != null:
		_passo.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL


## Tem cabeça e orelhas para mexer (o `.glb` novo)?
func tem_gestos() -> bool:
	return _no_nuca != null and _osso_nuca >= 0 and _orelhas.size() == 2


func _aplicar_gestos(dt: float) -> void:
	_tique += dt
	_cab = _cab.lerp(cabeca_alvo, clampf(dt * 3.5, 0.0, 1.0))
	_orelha = lerpf(_orelha, orelhas_alvo, clampf(dt * 8.0, 0.0, 1.0))
	if _no_nuca != null and _osso_nuca >= 0:
		# Um respirar de leve (o pescoço sobe e desce) por cima do que o gesto pede.
		var resp := sin(_tique * 1.7) * 0.012
		var giro := Basis(Vector3.UP, _cab.y) * Basis(Vector3.RIGHT, _cab.x + resp)
		_no_nuca.basis = giro * _no_nuca.basis
		var pose := _skel.get_bone_pose(_osso_nuca)
		pose.basis = giro * pose.basis
		_skel.set_bone_pose_rotation(_osso_nuca, pose.basis.get_rotation_quaternion())
	for i in _orelhas.size():
		var lado := 1.0 if i == 0 else -1.0   # a E está em +X (a esquerda da mula), a D em -X
		# Alerta: em pé e um pouco à frente. Nervosa: para trás e abertas. Mais um tremelique de vez em quando.
		var tremer := maxf(0.0, sin(_tique * 1.3 + float(i) * 2.1) - 0.93) * 6.0
		var p := _orelha * 0.28 + tremer * 0.35
		var abre := -lado * (0.12 + 0.2 * maxf(0.0, -_orelha))
		_orelhas[i].basis = _orelhas_base[i] * Basis(Vector3.BACK, abre) * Basis(Vector3.RIGHT, p if _orelha >= 0.0 else p * 1.6)
