class_name Dimensao
extends Node3D
## A Dimensão dos Puzzles (Documento do Jogo §6.1): o espaço suspenso entre
## eras, com engrenagens de latão flutuando, neblina dourada e fragmentos de
## mapas antigos. Do outro lado da fenda, o tempo da fase fica parado.
##
## A dimensão é montada quando o jogador atravessa a fenda e desfeita quando
## ele volta. Fica longe do mundo (bem no alto), com a câmera e o céu dela.
## Cada fenda carrega seu enigma correspondente.

signal resolvido

const ONDE := Vector3(0, 6000, 0)   ## longe do mundo: a câmera do jogo nunca chega aqui
const OURO := Color(1.0, 0.78, 0.36)

var camera: Camera3D
var enigma: Node3D
var _hud: Control
var _titulo: Label
var _instrucao: Label
var _status: Label
var _engrenagens: Array[Node3D] = []
var _fragmentos: Array[Node3D] = []
var _luz: OmniLight3D
var _t := 0.0
var _festa := 0.0


## Os enigmas que já existem (a fenda de uma fase só aparece se o dela existir).
static func tem_enigma(id: String) -> bool:
	return id in ["bruaca", "trilha_pedras", "pedras_correnteza", "sombras_pedra", "relogio_congelado"]


## Monta a dimensão com o enigma da fenda. `ui_root` é onde entram os textos.
func abrir(dados: Dictionary, ui_root: Control) -> void:
	name = "Dimensao"
	_montar_ceu()
	_montar_plataforma()
	_montar_engrenagens()
	_montar_fragmentos()
	match str(dados.get("enigma", "")):
		"bruaca":
			var e := EnigmaBruaca.new()
			e.resolvido.connect(_on_resolvido)
			add_child(e)
			enigma = e
		"trilha_pedras":
			var e := EnigmaTrilhaPedras.new()
			e.resolvido.connect(_on_resolvido)
			add_child(e)
			enigma = e
		"pedras_correnteza":
			var e := EnigmaPedrasCorrenteza.new()
			e.resolvido.connect(_on_resolvido)
			add_child(e)
			enigma = e
		"sombras_pedra":
			var e := EnigmaSombras.new()
			e.resolvido.connect(_on_resolvido)
			add_child(e)
			enigma = e
		"relogio_congelado":
			var e := EnigmaRelogio.new()
			e.resolvido.connect(_on_resolvido)
			add_child(e)
			enigma = e
	_montar_hud(ui_root, str(dados.get("titulo", "Enigma")), _instrucao_do_enigma())


func _instrucao_do_enigma() -> String:
	if enigma is EnigmaBruaca:
		return EnigmaBruaca.instrucao()
	if enigma is EnigmaTrilhaPedras:
		return EnigmaTrilhaPedras.instrucao()
	if enigma is EnigmaPedrasCorrenteza:
		return EnigmaPedrasCorrenteza.instrucao()
	if enigma is EnigmaSombras:
		return EnigmaSombras.instrucao()
	if enigma is EnigmaRelogio:
		return EnigmaRelogio.instrucao()
	return ""


func _exit_tree() -> void:
	if _hud != null and is_instance_valid(_hud):
		_hud.queue_free()


func _process(delta: float) -> void:
	_t += delta
	var giro := 1.0 + _festa * 4.0
	for k in _engrenagens.size():
		var g := _engrenagens[k]
		g.rotate_object_local(Vector3.FORWARD, delta * (0.25 + 0.08 * (k % 3)) * (1.0 if k % 2 == 0 else -1.0) * giro)
		g.position.y += sin(_t * 0.6 + k) * delta * 0.05
	for k in _fragmentos.size():
		var f := _fragmentos[k]
		f.position.y += sin(_t * 0.8 + k * 1.3) * delta * 0.08
		f.rotate_y(delta * 0.1 * (1.0 if k % 2 == 0 else -1.0))
	if _festa > 0.0:
		_festa = minf(_festa + delta * 0.6, 1.0)
		_luz.light_energy = 2.4 + _festa * 5.0
	if _status != null and enigma is EnigmaBruaca:
		_status.text = (enigma as EnigmaBruaca).status_texto()
	elif _status != null and enigma is EnigmaTrilhaPedras:
		_status.text = (enigma as EnigmaTrilhaPedras).status_texto()
	elif _status != null and enigma is EnigmaPedrasCorrenteza:
		_status.text = (enigma as EnigmaPedrasCorrenteza).status_texto()
	elif _status != null and enigma is EnigmaSombras:
		_status.text = (enigma as EnigmaSombras).status_texto()
	elif _status != null and enigma is EnigmaRelogio:
		_status.text = (enigma as EnigmaRelogio).status_texto()


## Um toque na tela: vai para o enigma.
func clicar(tela: Vector2) -> void:
	if enigma is EnigmaBruaca:
		(enigma as EnigmaBruaca).clicar(tela, camera)
	elif enigma is EnigmaTrilhaPedras:
		(enigma as EnigmaTrilhaPedras).clicar(tela, camera)
	elif enigma is EnigmaPedrasCorrenteza:
		(enigma as EnigmaPedrasCorrenteza).clicar(tela, camera)
	elif enigma is EnigmaSombras:
		(enigma as EnigmaSombras).clicar(tela, camera)
	elif enigma is EnigmaRelogio:
		(enigma as EnigmaRelogio).clicar(tela, camera)


func _on_resolvido() -> void:
	_festa = 0.01   # as engrenagens disparam e a luz dourada sobe
	resolvido.emit()


# ---------------------------------------------------------------- cenário

func _montar_ceu() -> void:
	camera = Camera3D.new()
	camera.name = "CameraDimensao"
	camera.fov = 52.0
	camera.near = 0.05
	camera.far = 80.0
	add_child(camera)
	# Em coordenadas locais (o look_at do Godot é global, e a dimensão fica longe).
	var olho := Vector3(0, 2.15, 3.9)
	camera.transform = Transform3D(Basis.looking_at(Vector3(0, 0.72, 0.35) - olho, Vector3.UP), olho)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.035, 0.07)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.48, 0.4)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.46, 0.22)
	env.fog_density = 0.03
	env.fog_sky_affect = 0.2
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.15
	camera.environment = env
	_luz = OmniLight3D.new()
	_luz.light_color = OURO
	_luz.light_energy = 2.4
	_luz.omni_range = 9.0
	_luz.shadow_enabled = true
	_luz.position = Vector3(0.6, 3.4, 1.8)
	add_child(_luz)
	var fria := OmniLight3D.new()
	fria.light_color = Color(0.45, 0.6, 1.0)
	fria.light_energy = 1.1
	fria.omni_range = 7.0
	fria.position = Vector3(-2.4, 1.4, 1.6)
	add_child(fria)
	# A poeira dourada que flutua no ar.
	var p := Fenda._particulas(OURO, 0.03, 60, 6.0, false)
	p.visibility_aabb = AABB(Vector3(-8, -3, -8), Vector3(16, 8, 16))
	(p.process_material as ParticleProcessMaterial).emission_sphere_radius = 4.0
	(p.process_material as ParticleProcessMaterial).initial_velocity_max = 0.12
	p.position = Vector3(0, 1.4, -0.5)
	p.emitting = true
	add_child(p)


func _montar_plataforma() -> void:
	# A pedra que flutua no vazio, com a borda rachada.
	var b := MeshBuf.new()
	var pedra := Color(0.3, 0.28, 0.27)
	Props.ell(b, Vector3(0, -0.22, 0.2), Vector3(2.35, 0.22, 1.75), pedra)
	Props.ell(b, Vector3(0, -0.7, 0.2), Vector3(1.6, 0.6, 1.2), pedra.darkened(0.25))
	Props.ell(b, Vector3(0, -1.3, 0.2), Vector3(0.7, 0.5, 0.6), pedra.darkened(0.4))
	# o chão de cima, achatado
	Props.ell(b, Vector3(0, -0.02, 0.2), Vector3(2.25, 0.025, 1.65), Color(0.4, 0.36, 0.31))
	add_child(Props._node(b))


func _montar_engrenagens() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1871
	var lat := StandardMaterial3D.new()
	lat.vertex_color_use_as_albedo = true
	lat.metallic = 0.75
	lat.roughness = 0.35
	for k in 14:
		var g := Node3D.new()
		var raio := rng.randf_range(0.35, 1.3)
		var mi := MeshInstance3D.new()
		mi.mesh = _engrenagem(raio, 8 + int(raio * 10.0)).to_mesh(lat)
		g.add_child(mi)
		# Atrás e dos lados da plataforma, nunca na frente da câmera.
		var a := rng.randf_range(-2.4, 2.4)
		var d := rng.randf_range(3.5, 9.0)
		g.position = Vector3(sin(a) * d, rng.randf_range(-1.5, 4.0), -cos(a) * d * 0.9)
		# Nada atrás do título (no alto, no meio): a engrenagem atrapalha a leitura.
		if absf(g.position.x) < 3.2 and g.position.y > 1.6:
			g.position.y = rng.randf_range(-1.5, 0.2)
			g.position.z = minf(g.position.z, -7.5)   # e bem atrás da cangalha
		g.rotation = Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(-0.8, 0.8), 0)
		add_child(g)
		_engrenagens.append(g)


static func _engrenagem(raio: float, dentes: int) -> MeshBuf:
	var b := MeshBuf.new()
	var latao := Color(0.78, 0.6, 0.3)
	var aro := PackedVector3Array()
	var n := maxi(dentes * 2, 16)
	for k in n + 1:
		var a := TAU * k / n
		aro.append(Vector3(cos(a), sin(a), 0) * raio)
	Props.tube(b, aro, raio * 0.1, latao, 6)
	for k in dentes:
		var a := TAU * k / dentes
		Props.box(b, Vector3(cos(a), sin(a), 0) * raio * 1.1, Vector3(raio * 0.08, raio * 0.07, raio * 0.06), latao.darkened(0.1), Basis(Vector3.BACK, a))
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		Props.tube(b, PackedVector3Array([Vector3.ZERO, Vector3(cos(a), sin(a), 0) * raio]), raio * 0.05, latao, 5)
	Props.ell(b, Vector3.ZERO, Vector3(raio * 0.18, raio * 0.18, raio * 0.12), latao.darkened(0.2))
	return b


func _montar_fragmentos() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1730
	for k in 9:
		var b := MeshBuf.new()
		var papel := Color(0.85, 0.76, 0.56).darkened(rng.randf_range(0.0, 0.25))
		var w := rng.randf_range(0.25, 0.55)
		var h := rng.randf_range(0.2, 0.42)
		Props.box(b, Vector3.ZERO, Vector3(w, h, 0.004), papel)
		# os traços do mapa: um caminho e uns rios
		for t in 3:
			var y := rng.randf_range(-h * 0.7, h * 0.7)
			Props.box(b, Vector3(rng.randf_range(-w * 0.3, w * 0.3), y, 0.006), Vector3(w * rng.randf_range(0.3, 0.6), 0.008, 0.002),
				Color(0.45, 0.2, 0.12) if t == 0 else Color(0.25, 0.35, 0.5), Basis(Vector3.BACK, rng.randf_range(-0.6, 0.6)))
		var n := Props._node(b)
		var a := rng.randf_range(-2.2, 2.2)
		var d := rng.randf_range(2.6, 6.5)
		n.position = Vector3(sin(a) * d, rng.randf_range(0.0, 3.2), -cos(a) * d * 0.8)
		n.rotation = Vector3(rng.randf_range(-0.4, 0.4), rng.randf_range(-1.0, 1.0), rng.randf_range(-0.5, 0.5))
		add_child(n)
		_fragmentos.append(n)


# ---------------------------------------------------------------- textos

func _montar_hud(ui_root: Control, titulo: String, instrucao: String) -> void:
	_hud = Control.new()
	_hud.name = "HudDimensao"
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ui_root != null:
		ui_root.add_child(_hud)
	else:
		add_child(_hud)
	_titulo = _rotulo(titulo, 40, OURO)
	_titulo.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_titulo.offset_top = 24
	_hud.add_child(_titulo)
	_instrucao = _rotulo(instrucao, 21, Color(0.93, 0.88, 0.78))
	_instrucao.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_instrucao.offset_top = 82
	_hud.add_child(_instrucao)
	_status = _rotulo("", 24, Color(1.0, 0.95, 0.85))
	_status.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_status.offset_top = -92
	_status.offset_bottom = -52
	_hud.add_child(_status)
	var sair := _rotulo("[Esc]  Voltar para a trilha (a fenda continua lá)", 18, Color(0.75, 0.7, 0.62))
	sair.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	sair.offset_top = -40
	sair.offset_bottom = -14
	_hud.add_child(sair)


static func _rotulo(texto: String, tam: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
