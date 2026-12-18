class_name MulaZe
extends Mule
## A mula blindada do Zé Espora feita no Blender (Mula-V5-Blindada-Ze-Espora.blend: corpo contínuo
## com esqueleto e passo de quatro tempos) e o Zé Espora montado nela (Ze-Espora-Montar-e-Desmontar.blend).
## Dois .glb com a mesma origem, que se encaixam: `personagens/mula_v5_blindada` (animação "Animation",
## o passo, 1,375 s em laço) e `personagens/ze_montaria` (animação "Animation", 5,33 s: de 0 a 2,2 s ele
## monta; de 2,2 s a 3,33 s fica montado; de 3,33 s ao fim desmonta).
##
## Tem a mesma cara do `Mule` (body, neck, head, saddle_xf, attach_rider, animate), então o chefão
## usa uma ou outra sem mudar. `neck` e `head` aqui são vazios (o modelo não tem pescoço solto).

const MULA := "personagens/mula_v5_blindada"
const ZE := "personagens/ze_montaria"
const T_MONTADO := 53.0 / 24.0      ## o quadro 54 do Blender ("Montado")
const T_DESMONTAR := 80.0 / 24.0    ## o quadro 81 ("Desmontar")

signal ze_no_chao   ## acabou de desmontar

var _passo: AnimationPlayer
var _ze: Node3D
var _ze_anim: AnimationPlayer
var _ze_para_em := -1.0
var _desmontando := false


## Os dois modelos existem?
static func disponivel() -> bool:
	return Modelos.tem(MULA) and Modelos.tem(ZE)


func build(p_kind: String, seed_value: int, sounds: Dictionary) -> void:
	kind = p_kind
	_rng.seed = seed_value
	_sounds = sounds
	var I := Transform3D()
	body = piv(self, I, I)
	neck = piv(body, I, I)
	head = piv(neck, I, I)
	var mula := Modelos.criar(MULA)
	body.add_child(mula)
	_passo = mula.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _passo != null and _passo.has_animation("Animation"):
		_passo.get_animation("Animation").loop_mode = Animation.LOOP_LINEAR
		_passo.play("Animation")
		_passo.speed_scale = 0.0
	_ze = Modelos.criar(ZE)
	body.add_child(_ze)
	_ze_anim = _ze.find_child("AnimationPlayer", true, false) as AnimationPlayer
	ze_montado()
	saddle_xf = Transform3D(Basis(), Vector3(0, 1.6, 0.05))
	hoof_player = AudioStreamPlayer3D.new()
	hoof_player.bus = "Efeitos"
	hoof_player.unit_size = 3.0
	hoof_player.max_distance = 28.0
	hoof_player.volume_db = -10.0
	add_child(hoof_player)


## O cavaleiro procedural (Tropeiro) só empresta o balão de fala: o corpo dele some.
func attach_rider(r: Node3D) -> void:
	rider = r
	body.add_child(r)
	r.transform = saddle_xf * Transform3D(Basis(), Vector3(0, -Tropeiro.HIP_Y, 0))
	var pelve: Variant = r.get("pelvis")
	if pelve is Node3D:
		(pelve as Node3D).visible = false


func animate(dist: float, dt: float, _detail: bool) -> void:
	_t += dt
	var moving := clampf(dist / maxf(dt, 0.0001) / 1.2, 0.0, 1.0)
	_move = lerpf(_move, moving, clampf(dt * 4.0, 0.0, 1.0))
	if advance(dist, STRIDE) and _move > 0.3:
		_play_hoof()
	if _passo != null:
		_passo.speed_scale = _move * 1.1


func _process(_delta: float) -> void:
	if _ze_anim == null or _ze_para_em < 0.0:
		return
	if _ze_anim.current_animation_position >= _ze_para_em - 0.001:
		var t := _ze_para_em
		_ze_para_em = -1.0
		_ze_anim.pause()
		_ze_anim.seek(t, true)
		if _desmontando:
			_desmontando = false
			ze_no_chao.emit()


## Zé montado e parado na sela (o quadro "Montado").
func ze_montado() -> void:
	if _ze_anim == null:
		return
	_ze_anim.play("Animation")
	_ze_anim.seek(T_MONTADO, true)
	_ze_anim.pause()
	_ze_para_em = -1.0


## Toca o Zé montando (do chão até a sela). Devolve os segundos.
func ze_montar() -> float:
	if _ze_anim == null:
		return 0.0
	_ze_anim.play("Animation")
	_ze_anim.seek(0.0, true)
	_ze_para_em = T_MONTADO
	return T_MONTADO


## Toca o Zé desmontando; `ze_no_chao` sai quando ele pisa no chão. Devolve os segundos.
func ze_desmontar() -> float:
	if _ze_anim == null:
		ze_no_chao.emit()
		return 0.0
	var fim := _ze_anim.get_animation("Animation").length
	_ze_anim.play("Animation")
	_ze_anim.seek(T_DESMONTAR, true)
	_ze_para_em = fim
	_desmontando = true
	return fim - T_DESMONTAR


## Onde o Zé está agora (a posição do osso do quadril, no mundo): serve para o Zé a pé entrar no lugar.
func ze_posicao() -> Vector3:
	var esq := _ze.find_child("Skeleton3D", true, false) as Skeleton3D
	if esq == null:
		return global_position
	var osso := esq.find_bone("mixamorig:Hips")
	if osso < 0:
		return global_position
	return (esq.global_transform * esq.get_bone_global_pose(osso)).origin


func esconder_ze() -> void:
	if _ze != null:
		_ze.visible = false
