class_name PousoFendas
extends Node3D
## O pouso escondido na mata, perto da largada de cada fase que tem fenda (1, 3, 5, 7
## e 9): é o sinal de que há uma fenda ali. O Seu Bento e a Dona Firmina ficam junto da
## mula, da barraca e da fogueira (modelo `cenario/pouso_fendas`, feito no Blender com a
## animação "Introdução às Fendas", 12 s em laço). Sempre em tom misterioso, o Seu Bento
## dá a pista de ONDE está a fenda e a Dona Firmina, a do ENIGMA dela. Depois que a fenda
## é resolvida, o Seu Bento entrega o presente da fase. Falas: `data/pouso_fendas.json`.

signal entregou(id: String)

const MODELO := "cenario/pouso_fendas"
const DADOS := "res://data/pouso_fendas.json"
const FALA_DE := 7.5       ## a que distância eles puxam conversa
const PECAS := ["corpo", "cabeca", "braco_e", "braco_d", "coxa_e", "coxa_d", "canela_e", "canela_d"]
const ANEXOS := ["pe_e", "pe_d", "punho", "cajado"]   ## peças que o modelo novo já traz dentro das outras
static var _dados := {}
const CLAREIRA := 6.0
const LADO_MIN := 20.0
const LADO_MAX := 30.0
## A que distância da largada (ao longo da trilha, em metros) o pouso fica.
const ALONGO_MIN := 40.0
const ALONGO_MAX := 90.0

var _luz: OmniLight3D
var _player: Node3D
var _pessoas := []        ## [{nome, balao, linhas, i, cd}]
var _fase := 0
var presente := {}
var resolvida: Callable
var ja_tem: Callable


## Onde fica o pouso: {"pos", "rumo"} (o rumo olha para a trilha), ou {} se não
## achou lugar. Abre a clareirinha: chame ANTES de a mata nascer.
static func lugar(world: WorldGen, semente: int, evitar: Array[Vector3]) -> Dictionary:
	if not Modelos.tem(MODELO) or world.trail.size() < 20:
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = semente * 17 + 4242
	var inicio := 4   # a largada do jogador (`_build_player`)
	for tentativa in 120:
		var alvo := rng.randf_range(ALONGO_MIN, ALONGO_MAX)
		var idx := inicio
		var andado := 0.0
		while idx < world.trail.size() - 2 and andado < alvo:
			andado += world.trail[idx].distance_to(world.trail[idx + 1])
			idx += 1
		var dir := world.trail_direction(idx)
		var lado := Vector3(-dir.z, 0.0, dir.x)
		var sinal := 1.0 if rng.randf() < 0.5 else -1.0
		var p := world.trail[idx] + lado * sinal * rng.randf_range(LADO_MIN, LADO_MAX)
		p.y = world.height_at(p.x, p.z)
		if not _lugar_bom(world, p, evitar):
			continue
		var rumo := world.trail[idx] - p
		rumo.y = 0.0
		world._stamp_clearing(p, CLAREIRA)
		return {"pos": p, "rumo": rumo.normalized()}
	push_warning("PousoFendas: não achei lugar para o pouso escondido")
	return {}


static func _lugar_bom(world: WorldGen, p: Vector3, evitar: Array[Vector3]) -> bool:
	if p.y < world.water_level + 0.8:
		return false
	for d in [Vector3(5, 0, 0), Vector3(-5, 0, 0), Vector3(0, 0, 5), Vector3(0, 0, -5)]:
		var q: Vector3 = p + d
		var h := world.height_at(q.x, q.z)
		if h < world.water_level + 0.6 or absf(h - p.y) > 1.4:
			return false
	if absf(p.z - world.stream_z) < 30.0:
		return false
	if world.trail_dist_at(p.x, p.z) < LADO_MIN * 0.8:
		return false   # a trilha faz curva e passa perto: o pouso não ficaria escondido
	if world.path_dist_at(p.x, p.z) < 12.0:
		return false
	for e in evitar:
		if Vector2(p.x - e.x, p.z - e.z).length() < 40.0:
			return false
	return true


## Os dados do arquivo de falas (vazio se não existir).
static func dados() -> Dictionary:
	if _dados.is_empty():
		var f := FileAccess.open(DADOS, FileAccess.READ)
		if f:
			var p: Variant = JSON.parse_string(f.get_as_text())
			if p is Dictionary:
				_dados = p as Dictionary
	return _dados


## O rumo (N, NE, L...) e a distância em passos (arredondada a 50) de `de` até `para`.
static func rumo_e_passos(de: Vector3, para: Vector3) -> Dictionary:
	var d := para - de
	var graus := fposmod(rad_to_deg(atan2(d.x, -d.z)), 360.0)   # N = −Z, L = +X (como a bússola)
	var nomes := ["N", "NE", "L", "SE", "S", "SO", "O", "NO"]
	var passos := int(roundf(Vector2(d.x, d.z).length() / 0.8 / 50.0)) * 50
	return {"rumo": nomes[int(roundf(graus / 45.0)) % 8], "passos": maxi(passos, 50)}


## Define o que cada um fala. `fenda`: onde está a fenda ({} se já foi resolvida ou não há).
func configurar(fase: int, tipo: String, rumo: String, passos: int) -> void:
	_fase = fase
	var d := dados()
	var onde := str((d.get("esconderijos", {}) as Dictionary).get(tipo, "um lugar escondido"))
	var bento: Array = []
	for l: String in d.get("bento_pista", []):
		bento.append(l.replace("{onde}", onde).replace("{passos}", str(passos)).replace("{rumo}", rumo))
	var firmina: Array = (d.get("enigmas", {}) as Dictionary).get(str(fase), []).duplicate()
	var bd: Array = d.get("bento_depois", [])
	var fd: Array = d.get("firmina_depois", [])
	for k in _pessoas.size():
		var p: Dictionary = _pessoas[k]
		p["antes"] = bento if k == 0 else firmina
		p["depois"] = bd if k == 0 else fd


## Troca as peças de uma pessoa do pouso pelas do modelo do jogo (Seu Bento / Dona Firmina).
## As juntas da animação ficam; só as malhas mudam. `sufixo`: "" (o tropeiro) ou "_001" (a tropeira).
func _trocar_pessoa(m: Node3D, sufixo: String, modelo: String) -> void:
	var fonte := Modelos.criar(modelo)
	if fonte == null:
		return
	for nome in PECAS + ANEXOS:
		var junta := m.find_child(nome + sufixo, true, false) as Node3D
		if junta == null:
			continue
		for c in junta.get_children():
			if c is MeshInstance3D:
				c.queue_free()
		if ANEXOS.has(nome):
			continue
		var peca := fonte.find_child(nome, true, false) as MeshInstance3D
		if peca == null:
			continue
		var nova := peca.duplicate() as MeshInstance3D
		nova.transform = Transform3D.IDENTITY
		junta.add_child(nova)
	fonte.free()
	var cab := m.find_child("cabeca" + sufixo, true, false) as Node3D
	var balao := Label3D.new()
	balao.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	balao.font_size = 44
	balao.pixel_size = 0.0035
	balao.outline_size = 14
	balao.modulate = Color(1.0, 0.95, 0.85)
	balao.outline_modulate = Color(0.08, 0.05, 0.03, 0.9)
	balao.width = 600.0
	balao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	balao.visible = false
	balao.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM   # o texto cresce para cima, longe da cabeça
	add_child(balao)
	balao.position = (to_local(cab.global_position) if cab != null else Vector3(0, 1.5, 0)) + Vector3(0, 0.85, 0)
	_pessoas.append({"nome": "Seu Bento" if sufixo == "" else "Dona Firmina", "balao": balao,
			"antes": [], "depois": [], "i": 0, "cd": 1.5 + 4.0 * float(_pessoas.size()), "tw": null})


## Monta o pouso: o modelo com a animação em laço, a luz da fogueira e o fogo.
func build(player: Node3D, fire_res: Dictionary, crackle: AudioStream) -> void:
	_player = player
	var m := Modelos.criar(MODELO)
	if m == null:
		return
	add_child(m)
	# O .glb traz o "Chão do pouso" (200 m x 200 m, cor de areia) do estúdio do Blender: no jogo ele cobriria o mato.
	for chao: Node in m.find_children("Chão do pouso*", "MeshInstance3D", true, false):
		(chao as MeshInstance3D).visible = false
	_trocar_pessoa(m, "", "personagens/seu_bento")
	_trocar_pessoa(m, "_001", "personagens/dona_firmina")
	for ap: Node in m.find_children("*", "AnimationPlayer", true, false):
		var anim := ap as AnimationPlayer
		for nome in anim.get_animation_list():
			if nome == "RESET":
				continue
			anim.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
			anim.play(nome)
			break
	# A fogueira fica no (0, -0.67) do Blender; no jogo a frente é −Z e o modelo gira meia volta.
	var fogo := Vector3(0.0, 0.0, 0.67)
	_luz = OmniLight3D.new()
	_luz.light_color = Color(1.0, 0.55, 0.22)
	_luz.omni_range = 9.0
	_luz.light_energy = 0.0
	_luz.distance_fade_enabled = true
	_luz.distance_fade_begin = 70.0
	_luz.distance_fade_length = 20.0
	_luz.position = fogo + Vector3(0, 0.8, 0)
	add_child(_luz)
	for spec in [["flame", 36, 0.9, 0.15, 5.0], ["smoke", 10, 5.0, 0.8, 12.0]]:
		var gp := GPUParticles3D.new()
		gp.amount = int(spec[1])
		gp.lifetime = float(spec[2])
		gp.position = fogo + Vector3(0, float(spec[3]), 0)
		gp.process_material = fire_res[str(spec[0]) + "_pm"]
		gp.draw_pass_1 = fire_res[str(spec[0]) + "_quad"]
		var h := float(spec[4])
		gp.visibility_aabb = AABB(Vector3(-h * 0.5, -1, -h * 0.5), Vector3(h, h, h))
		gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gp.emitting = true
		add_child(gp)
	var snd := AudioStreamPlayer3D.new()
	snd.bus = "Efeitos"
	snd.stream = crackle
	snd.unit_size = 3.0
	snd.max_distance = 25.0
	snd.volume_db = -8.0
	snd.autoplay = true
	snd.position = fogo
	add_child(snd)


func _process(dt: float) -> void:
	if _luz == null or _player == null:
		return
	var d := global_position.distance_to(_player.global_position)
	var t := Time.get_ticks_msec() * 0.001
	_luz.light_energy = (1.4 + sin(t * 9.0) * 0.1 + sin(t * 23.0) * 0.08) if d < 90.0 else 0.0
	if d > FALA_DE:
		return
	var feita := resolvida.is_valid() and bool(resolvida.call())
	var alguem_fala := false
	for p: Dictionary in _pessoas:
		if (p["balao"] as Label3D).visible:
			alguem_fala = true
	for k in _pessoas.size():
		var p: Dictionary = _pessoas[k]
		p["cd"] = float(p["cd"]) - dt
		if float(p["cd"]) > 0.0 or alguem_fala:
			continue
		var texto := ""
		if k == 0 and feita and not presente.is_empty() and ja_tem.is_valid() and not bool(ja_tem.call()):
			texto = str(presente.get("fala", ""))
			entregou.emit(str(presente.get("id", "")))
		else:
			var linhas: Array = p["depois"] if feita else p["antes"]
			if linhas.is_empty():
				continue
			texto = str(linhas[int(p["i"]) % linhas.size()])
			p["i"] = int(p["i"]) + 1
		_falar(p, "%s: %s" % [p["nome"], texto], 6.5)
		p["cd"] = 3.0   # a próxima fala vem logo depois; quem fala em seguida é o outro
		for q: Dictionary in _pessoas:
			if q != p:
				q["cd"] = 0.5
		alguem_fala = true


func _falar(p: Dictionary, texto: String, segundos: float) -> void:
	var b := p["balao"] as Label3D
	b.text = texto
	b.visible = true
	b.modulate.a = 0.0
	b.outline_modulate.a = 0.0
	if p["tw"] != null:
		(p["tw"] as Tween).kill()
	var tw := create_tween()
	p["tw"] = tw
	tw.set_parallel(true)
	tw.tween_property(b, "modulate:a", 1.0, 0.3)
	tw.tween_property(b, "outline_modulate:a", 0.9, 0.3)
	tw.chain().tween_interval(segundos)
	tw.chain().tween_property(b, "modulate:a", 0.0, 0.6)
	tw.parallel().tween_property(b, "outline_modulate:a", 0.0, 0.6)
	tw.chain().tween_callback(func() -> void: b.visible = false)
