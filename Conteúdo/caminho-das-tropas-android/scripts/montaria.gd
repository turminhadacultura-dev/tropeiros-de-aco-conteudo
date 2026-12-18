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

## A vida da madrinha (só com o item da 3ª fenda): ela segue o Chico de longe, sem virar obrigação.
const SEGUE_LONGE := 10.0          # passou disso, ela vem
const SEGUE_PERTO := 5.0           # e para a esta distância
const SEGUE_FERIDO := 2.6          # com o Chico machucado, ela chega mais perto
const RELINCHA_LONGE := 19.0       # o Chico se afastou demais: ela chama
const SOME_LONGE := 85.0           # longe demais (salto, fenda): ela aparece atrás dele
const POUSO_RAIO := 26.0           # perto de um pouso, ela descansa
const SEGUE_VEL_MIN := 2.4
const SEGUE_VEL_MAX := 5.4

## Com a mula madrinha (3ª fenda) a mula atende de mais longe e vem mais depressa.
var come_speed := COME_SPEED
var far_call := FAR_CALL
## Ligado pela 3ª fenda: a madrinha segue o jogador e reage a ele.
var segue := false
## O jogo liga em chefões, cenas e tempo parado: ela fica onde está.
var quieta := false
## A fração de vida do Chico (1 = inteiro). O main atualiza.
var vida_frac := 1.0
## Os pousos da fase (ela descansa neles).
var pousos: Array[Node3D] = []
## `func(p: Vector3) -> bool`: o main diz se o ponto é perigoso (a linha do trem, a cheia, o abismo).
var perigo_em := Callable()

signal relinchou   ## ela chamou o Chico (o som entra aqui)
signal recusou     ## ela parou diante de um perigo
signal afagada(vezes: int)

var mule: Mule
var world: WorldGen
var player: Player
var estado := "parada"

var _last_pos := Vector3.ZERO
var _whistle: AudioStreamPlayer3D
var _sounds := {}
var _acao := "livre"        ## livre | seguir | beber | descansar | recusar | afago
var _acao_t := 0.0
var _alerta := 0.0          ## orelhas em pé (um perigo, um barulho)
var _relincho_cd := 0.0
var _beber_cd := 25.0
var _ocioso := 0.0
var _agua := Vector3.ZERO   ## o ponto da margem onde ela vai beber
var _agua_olhar := Vector3.ZERO
var _afagos := 0
var _milho_cd := 0.0
var _t := 0.0
## Só para as capturas (`--gesto=`): trava a cabeça (x desce, y vira) e as orelhas (z).
var gesto_fixo := Vector3.INF


## A madrinha guia a mula do jogador.
func com_madrinha(on: bool = true) -> void:
	come_speed = COME_SPEED * (1.6 if on else 1.0)
	far_call = FAR_CALL * (1.8 if on else 1.0)
	segue = on


func setup(w: WorldGen, p: Player, sounds: Dictionary) -> void:
	world = w
	player = p
	_sounds = sounds
	# A mula do jogador é a madrinha castanha, com cincerro (se o .glb faltar, cai na mula de sela de antes).
	var tipo := "montaria" if Modelos.tem("personagens/" + MulaV5.MONTARIA) else "sela"
	mule = MulaV5.nova(tipo, 3303)
	mule.name = "MulaDoJogador"
	add_child(mule)
	mule.build(tipo, 3303, sounds)
	if mule is MulaV5 and (mule as MulaV5).tem_gestos():
		(mule as MulaV5).ativar_gestos()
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
	if d > far_call:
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
			_gesto(Vector2.ZERO, 0.5)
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
			var step := minf(come_speed * delta, d - COME_STOP)
			var dir := to / d
			var np := mule.global_position + dir * step
			np.y = world.height_at(np.x, np.z)
			mule.global_basis = mule.global_basis.slerp(Basis.looking_at(dir, Vector3.UP), clampf(delta * 5.0, 0.0, 1.0)).orthonormalized()
			mule.global_position = np
			_gesto(Vector2(-0.06, 0.0), 0.6)
			mule.animate(step, delta, true)
		_:
			var near := mule.global_position.distance_to(player.global_position) < 90.0
			var passo := _vida(delta) if near else 0.0
			mule.animate(passo, delta, near)


# ---------------------------------------------------------------------------------------------------------
# A vida da madrinha
# ---------------------------------------------------------------------------------------------------------

## Pede a cabeça e as orelhas (só vale com o `.glb` novo, que tem cabeça e orelhas soltas).
func _gesto(cabeca: Vector2, orelhas: float) -> void:
	if mule is MulaV5 and (mule as MulaV5).gestos:
		(mule as MulaV5).cabeca_alvo = cabeca
		(mule as MulaV5).orelhas_alvo = orelhas


## Um perigo ou um barulho: as orelhas ficam em pé por `segundos`.
func alertar(segundos: float = 4.0) -> void:
	_alerta = maxf(_alerta, segundos)


func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _perto_de_pouso(p: Vector3) -> bool:
	for r in pousos:
		if is_instance_valid(r) and _plano(r.global_position, p) < POUSO_RAIO:
			return true
	return false


## A água mais próxima da mula (até 8 m): o ponto da margem para ficar e o ponto da água para olhar.
func _achar_agua(de: Vector3) -> bool:
	var melhor := 99.0
	for k in 16:
		var a := TAU * float(k) / 16.0
		var dir := Vector3(cos(a), 0.0, sin(a))
		for dist in [2.5, 4.0, 5.5, 7.0]:
			var q: Vector3 = de + dir * float(dist)
			if world.height_at(q.x, q.z) < world.water_level - 0.05:
				if dist < melhor:
					melhor = dist
					var margem: Vector3 = de + dir * (float(dist) - 1.4)
					margem.y = world.height_at(margem.x, margem.z)
					_agua = margem
					_agua_olhar = q
				break
	return melhor < 99.0


## Anda `passo` m em direção a `alvo` (sem entrar na água, sem pular abismo). Devolve quanto andou.
func _andar(alvo: Vector3, vel: float, delta: float, parar_a: float) -> float:
	var to := alvo - mule.global_position
	to.y = 0.0
	var d := to.length()
	if d <= parar_a + 0.05:
		return 0.0
	var passo := minf(vel * delta, d - parar_a)
	var dir := to / d
	var np := mule.global_position + dir * passo
	np.y = world.height_at(np.x, np.z)
	# Água funda, ladeira brusca ou o perigo que o jogo apontou: ela não passa.
	var ahead := mule.global_position + dir * 1.6
	ahead.y = world.height_at(ahead.x, ahead.z)
	var perigoso := ahead.y < world.water_level - 0.15 or absf(ahead.y - mule.global_position.y) > 1.1
	if not perigoso and perigo_em.is_valid():
		perigoso = bool(perigo_em.call(ahead))
	if perigoso:
		return -1.0
	mule.global_basis = mule.global_basis.slerp(Basis.looking_at(dir, Vector3.UP), clampf(delta * 5.0, 0.0, 1.0)).orthonormalized()
	mule.global_position = np
	return passo


func _olhar_para(alvo: Vector3, delta: float) -> void:
	var to := alvo - mule.global_position
	to.y = 0.0
	if to.length() > 0.1:
		mule.global_basis = mule.global_basis.slerp(Basis.looking_at(to.normalized(), Vector3.UP), clampf(delta * 3.0, 0.0, 1.0)).orthonormalized()


## O que a madrinha faz parada (ou seguindo o Chico). Devolve a distância andada neste quadro.
func _vida(delta: float) -> float:
	_t += delta
	if gesto_fixo.is_finite():
		_gesto(Vector2(gesto_fixo.x, gesto_fixo.y), gesto_fixo.z)
		return 0.0
	_alerta = maxf(0.0, _alerta - delta)
	_relincho_cd = maxf(0.0, _relincho_cd - delta)
	_beber_cd = maxf(0.0, _beber_cd - delta)
	_milho_cd = maxf(0.0, _milho_cd - delta)
	var mp := mule.global_position
	var pp := player.global_position
	var d := _plano(mp, pp)
	var ferido := vida_frac < 0.45
	var cab := Vector2.ZERO
	var orelhas := 0.0
	var andou := 0.0

	# Fora de cena: ela fica onde está, só olha e mexe as orelhas.
	if not segue or quieta:
		_ocioso += delta
		_acao = "livre"
		_ocioso_gestos(d)
		return 0.0

	# Longe demais (o jogador saltou no tempo, entrou numa fenda): ela reaparece atrás dele.
	if d > SOME_LONGE:
		var back := (mp - pp)
		back.y = 0.0
		back = back.normalized() if back.length() > 0.1 else Vector3.BACK
		var start := pp + back * 14.0
		if world.height_at(start.x, start.z) > world.water_level + 0.1 and world.in_bounds(start.x, start.z, 30.0):
			place(start, pp - start)
			return 0.0

	if _acao_t > 0.0:
		_acao_t -= delta

	match _acao:
		"seguir":
			var parar := SEGUE_FERIDO if ferido else SEGUE_PERTO
			var vel := lerpf(SEGUE_VEL_MIN, SEGUE_VEL_MAX, clampf((d - SEGUE_LONGE) / 14.0, 0.0, 1.0))
			var r := _andar(pp, vel, delta, parar)
			if d > RELINCHA_LONGE and _relincho_cd <= 0.0:
				_relinchar()
			if r < 0.0:
				_acao = "recusar"
				_acao_t = 0.0
				_alerta = 3.0
				recusou.emit()
				_relinchar()
			else:
				andou = r
				orelhas = 0.5 if ferido else 0.2
				if d <= parar + 0.1:
					_acao = "livre"
					_ocioso = 0.0
		"recusar":
			# Planta os cascos: cabeça erguida, orelhas em pé. Quando o Chico volta para perto, ela sossega.
			cab = Vector2(-0.12, 0.0)
			orelhas = 1.0
			_olhar_para(pp, delta)
			if d < SEGUE_LONGE * 0.7 or d > SOME_LONGE:
				_acao = "livre"
		"beber":
			var ate := _plano(mp, _agua)
			if d > 15.0 or ferido:
				_acao = "seguir"
			elif ate > 0.4 and _acao_t > 4.0:
				var r2 := _andar(_agua, 1.9, delta, 0.3)
				andou = maxf(r2, 0.0)
				if r2 < 0.0:
					_acao = "livre"
				else:
					orelhas = 0.2
			else:
				# Na margem: a cabeça desce até a água, devagar.
				_olhar_para(_agua_olhar, delta)
				cab = Vector2(1.15 if _acao_t > 0.8 else 0.3, 0.0)
				orelhas = -0.15
				if _acao_t <= 0.0:
					_acao = "livre"
					_beber_cd = randf_range(70.0, 150.0)
					_ocioso = 0.0
		"descansar":
			cab = Vector2(0.5, 0.0)
			orelhas = -0.35
			if not _perto_de_pouso(pp) or d > 20.0:
				_acao = "livre"
		"afago":
			cab = Vector2(0.38, 0.0)
			orelhas = -0.1
			_olhar_para(pp, delta)
			if _acao_t <= 0.0:
				_acao = "livre"
		_:
			# Livre: olha o que acontece e decide.
			_ocioso += delta
			if d > RELINCHA_LONGE and _relincho_cd <= 0.0:
				_relinchar()
				_alerta = 2.5
			if d > SEGUE_LONGE or (ferido and d > SEGUE_FERIDO + 2.0):
				_acao = "seguir"
			elif _perto_de_pouso(pp) and d < 16.0:
				_acao = "descansar"
			elif _ocioso > 7.0 and _beber_cd <= 0.0 and d < 9.0 and not ferido and _achar_agua(mp):
				_acao = "beber"
				_acao_t = randf_range(10.0, 14.0)
				_som("mula_bebendo", -8.0)
			else:
				_ocioso_gestos(d)
				return 0.0

	if _alerta > 0.0:
		orelhas = 1.0
		cab.x = minf(cab.x, 0.0) - 0.05
	_gesto(cab, orelhas)
	return andou


## Parada e à toa: as orelhas viram para o Chico, e a cabeça acompanha de leve quando ele fala perto.
func _ocioso_gestos(d: float) -> void:
	var orelhas := 0.0
	if _alerta > 0.0:
		orelhas = 1.0
	elif d < 7.0:
		orelhas = 0.35   # presta atenção no dono
	else:
		orelhas = -0.1
	_gesto(Vector2(-0.04 if _alerta > 0.0 else 0.0, 0.0), orelhas)


func _relinchar() -> void:
	if _relincho_cd > 0.0:
		return
	_relincho_cd = 40.0
	_som("relincho_mula")
	relinchou.emit()


## Um som gravado de `audio/efeitos/` na mula (se o arquivo ainda não está lá, fica quieto).
func _som(nome: String, db: float = -3.0) -> void:
	var st := Ambience.efeito(nome)
	if st == null or mule == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.bus = "Efeitos"
	p.stream = st
	p.unit_size = 8.0
	p.max_distance = 70.0
	p.volume_db = db
	mule.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


## Chico estende a mão. Devolve o texto para a tela (vazio se ela não está ao alcance).
func afagar() -> String:
	if estado == "montada" or mule == null:
		return ""
	_acao = "afago"
	_acao_t = 2.6
	_som("mula_bufo", -6.0)
	_afagos += 1
	afagada.emit(_afagos)
	if _milho_cd <= 0.0 and _afagos % 3 == 0:
		_milho_cd = 240.0
		return "Você estende um punhado de milho do embornal. A madrinha aceita, mansa."
	return "Você afaga o pescoço da madrinha. Ela encosta a cabeça no seu ombro."
