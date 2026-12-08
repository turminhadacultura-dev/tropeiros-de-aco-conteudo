extends Node3D
## Tropeiros de Aço: O Caminho das Tropas — orquestra a geração do mundo,
## o estado do jogo, a interação com as obras, o salvamento e o modo de
## captura de tela.

enum State { LOADING, TITLE, PLAYING, VIEWER, JOURNAL, PAUSED, ENDING, NARRATION, REWARD, SORT, SALTO }

const SEED := 1771
## A fase que o jogo está mostrando. A Etapa 13+: `data/fases.json` é a fonte
## da verdade (semente, paleta, clima, densidade); aqui só se escolhe qual.
const FASE_ATUAL := 1
const SAVE_PATH := "user://progresso.cfg"
var save_path := SAVE_PATH
## Raio e espaço do capim: mudam com o perfil de qualidade (ver scripts/qualidade.gd).
var GRASS_RADIUS := 36.0
var GRASS_SPACING := 0.38
## Perfil de qualidade em uso: "baixa", "media" ou "alta".
var _nivel := Qualidade.ALTA
## O que o jogador escolheu na pausa: "auto" (o jogo decide) ou um nível fixo.
var _nivel_escolhido := "auto"
## Onde o perfil escolhido fica guardado (fora do progresso do jogo).
const QUALIDADE_PATH := "user://qualidade.cfg"
## Medição de quadros por segundo, para o jogo baixar a qualidade sozinho se não der conta.
var _fps_soma := 0.0
var _fps_quadros := 0
var _fps_timer := 0.0
var _fps_observado := 0.0
var _ja_baixou_sozinho := false
const ARRIVE_DIST := 11.0
const SAVE_VERSION := 4   # 4: as fases foram renumeradas (o salvamento antigo aponta a fase errada)

var state := State.LOADING
var world: WorldGen
## A fase atual (de `data/fases.json`): o mundo, a paleta e o clima saem dela.
var _fase: Fase
## A fase chove? (lido uma vez do `fases.json`, não a cada quadro)
var _fase_chuva := false
## A semente do mundo desta fase (vem do `fases.json`).
var _semente := SEED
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
## 2 = desafio completo, 3 = página do diário achada (a pintura é a ilustração dela).
var stage: Array[int] = []
var challenges: Array[Challenge] = []

var _noise_tex: NoiseTexture2D
var _mats := {}
var _grass: MultiMeshInstance3D
var _grass_mat: ShaderMaterial
var _fireflies: GPUParticles3D
var _env: Environment
var _sun: DirectionalLight3D
var _focus: CampSite
var _viewer_return := State.PLAYING
var _lantern_hint_shown := false
var _save_timer := 0.0
var _args := {}
## O jogo está no autoteste? (`_args` perde a marca no meio da corrida, e
## o salto temporal precisa saber que não pode recarregar a cena.)
var _em_teste := false
var _focus_kind := ""
var _focus_target: Dictionary = {}
var _focus_ch: Challenge
var _rest_need := ""
var _current := -1
var _sfx: AudioStreamPlayer
## O som do salto temporal (o relógio e o apito): tem player próprio porque o
## do mundo pode estar tocando outra coisa quando o pulso dispara.
var _sfx_salto: AudioStreamPlayer
var _chime: AudioStreamWAV
var _fanfare: AudioStreamWAV
var _voice := true
var _tts_voice := ""
var _sparkle_hint_shown := false
var _fitas: Array[Node3D] = []
var montaria: Montaria
var _npc_sounds := {}
var _reward_index := -1

## Acampamento cujo desafio libera a mula (o 3º).
const MULE_CAMP := 2

## Caminho de Viamão: os pousos de tropeiros deste trecho, de sul a norte
## (o jogador vem de Viamão e segue rumo a Sorocaba). O do vau é Santana do Iapó.
const POUSOS := [
	{"nome": "Pouso de Ponta Grossa", "frac": 0.09},
	{"nome": "Pouso de Santana do Iapó", "ford": true},
	{"nome": "Pouso do Piraí", "frac": 0.55},
	{"nome": "Pouso de Jaguariaíva", "frac": 0.84},
]
var ranchos: Array[Rancho] = []
var enchente: Enchente
var chuva: Chuva
## A chuva do Iapó começa quando o jogador chega a esta distância (pela trilha) do pouso.
const CHUVA_ANTES := 260.0
var _dormir_em: Rancho
var esperas: Array[Espera] = []
var _flood_warn_t := 0.0
## Quanto tempo o jogador está procurando o esconderijo da pista atual.
var _search_t := 0.0
var _search_for := -1
var _search_hint_given := false
## A folha de rota já foi acesa? (a abertura: o clique no título acende a folha)
var _folha_aberta := false
## De quanto em quanto tempo a bússola refaz a conta das léguas.
var _bussola_t := 0.0

# Etapa 7: fauna, perigos, vida e caderno de campo.
const VIDA_MAX := 5
const OBS_TIME := 1.5
const CADERNO := {
	"garca": ["Garça-branca", "Pesca parada na beira d'água, imóvel, e dá um bote rápido com o bico. Voa com o pescoço dobrado em S. Chega perto demais e ela vai embora para outra margem."],
	"curucaca": ["Curucaca", "Anda em bando pelo campo, comendo insetos, minhocas e até cobras pequenas. O grito alto, \"curucacá\", acorda o campo de manhã e avisa todo mundo quando chega gente."],
	"queroquero": ["Quero-quero", "Faz o ninho no chão do campo e o defende com gritos e rasantes. Tem um esporão vermelho na dobra da asa. Os gaúchos o chamam de sentinela dos pampas."],
	"jararaca": ["Jararaca", "Cobra venenosa que se esconde no capim e na mata. Antes do bote ela se enrola e chia: dê a volta, de longe. Picada de cobra é caso de hospital: o soro antiofídico do Instituto Butantan (Vital Brazil, 1901) salva vidas até hoje."],
	"marimbondo": ["Marimbondo", "Vespas que fazem a casa de papel, mastigando fibra de madeira. Defendem a casa em enxame. Se atacarem, saia correndo e não fique abanando os braços."],
	"onca": ["Onça-pintada", "O maior felino das Américas. Caça sozinha, de noite, e esturra (um ronco rouco, 'uh-uh-uh') para marcar o território. Cada onça tem as rosetas diferentes, como uma impressão digital. Hoje está ameaçada de extinção: quase sumiu do Paraná por causa da caça e da derrubada da mata."],
}
var fauna: Fauna
## Bilhetes do Corvo pregados a faca nas tocas 4, 6 e 8: a ameaça aumenta.
const BILHETES := {
	3: "Quem anda farejando o meu rastro: volte para a estrada enquanto pode. A mata não devolve xereta.

— C.",
	5: "Achou a cuia do velho? Ele é esperto, mas eu sou mais. Para cada fita tua que tu desamarra, eu amarro outras duas.

— C.",
	7: "Já sei quem tu és: o aprendiz do Joaquim. O velho fala de ti dormindo. Pois vem, então. A minha toca é a mais funda de todas, e eu estou esperando.

— C.",
}
var bilhetes := {}
var _corvo_snd: AudioStreamPlayer3D
var _corvo_t := 60.0
## Os outros testes passam perto das tocas: lá os bilhetes ficam desligados.
var _bilhetes_on := true
## Final: levar o Joaquim, solto, até o Pouso de Jaguariaíva antes do Corvo.
var joaquim: Tropeiro
var _escort := false
var _escort_done := false
## O salto temporal está em curso (não dá para começar outro por cima).
var _salto_rodando := false
var _escort_said := 0.0
var _roda_final: Espera
const ESCORT_GOAL := "Jaguaria"
var vegetation: Vegetation
var perigos: Perigos
var vida := VIDA_MAX
var dangers_on := true
var _invuln := 0.0
var _poison_t := 0.0
var _since_hurt := 99.0
var _regen_t := 0.0
var _fainting := false
var _obs_kind := ""
var _obs_t := 0.0
var _hurt_snd: AudioStreamWAV

## Pistas do diário: marcos de pedra a cada MARCO_STEP metros de trilha,
## fitas verdadeiras (entrada da picada) e fitas falsas do bando do Corvo.
const MARCO_STEP := 100.0
const DECOYS := 14
var marcos: Array[Node3D] = []
var decoys: Array[Vector3] = []
var _gate_cum: Array[float] = []
var _stream_cum := -1.0
## Qual painel de papel está aberto: "carta", "camp" (chegada) ou "page" (diário).
var _story_kind := ""
## Página do diário que aparece quando o visualizador da página fecha.
var _pending_page := -1
const RUMORES := [
	"Faz uma semana que ninguém vê o velho Joaquim.",
	"Dizem que o Corvo pegou o Joaquim e leva ele de toca em toca.",
	"Viu um homem de poncho preto? Se vir, não pare pra prosear.",
	"O bando do Corvo amarra fita vermelha na beira do caminho pra enganar os outros.",
	"Marca de facão em mourão, mato adentro? É trilha do bando. Cuidado.",
	"Saímos de Viamão faz quase dois meses. Até Sorocaba, mais um tanto.",
	"Na feira de Sorocaba mula boa vale dinheiro. Por isso tem tanto ladrão no caminho.",
	"No Registro cobram imposto por cabeça de animal. Ninguém escapa.",
	"Dormir no rancho de pouso é mais seguro. No mato, só o bando dorme.",
	"Em Santana do Iapó tem rancho bom e água boa. Quando o rio deixa.",
	"O Joaquim conta o caminho pelos marcos de pedra. Velho teimoso.",
	"Cuidado com a jararaca no capim: ela chia antes do bote. Ouviu chiado, dê a volta.",
	"Quero-quero gritando no campo é ninho por perto. Passe longe, que ele bica.",
	"Os vigias do Corvo enxergam longe de dia. De noite, só quem anda de lanterna acesa.",
	"Marimbondo atrás de você? Corra, ou pule no rio. Abanar os braços só piora.",
	"Do Iapó pra cima a estrada é do bando do Corvo. Tem salteador de poncho vermelho na beira do mato.",
	"Ouvi esturro de onça na mata fechada. Se ela vier atrás, vire e encare, que ela desiste.",
	"Onça não gosta de fogo nem de gente acordada. Durma no pouso, nunca na mata.",
]


## Trava de "um jogo aberto por vez" (fica viva também quando a cena recomeça).
static var _trava: TCPServer

## Dois jogos abertos ao mesmo tempo disputam o mouse (a tela pisca e trava).
## O segundo percebe que a porta já está ocupada e fecha sozinho.
func _ja_aberto() -> bool:
	if _trava != null or OS.has_feature("mobile"):
		return false
	for k in ["selftest", "shot", "bench", "so"]:
		if _args.has(k):
			return false
	_trava = TCPServer.new()
	if _trava.listen(47171, "127.0.0.1") != OK:
		_trava = null
		return true
	return false


func _ready() -> void:
	_parse_args()
	_em_teste = _args.has("selftest")
	if _em_teste:
		save_path = "user://autoteste.cfg"
	if _args.has("shot"):
		# A captura não mexe no salvamento do jogador.
		save_path = "user://captura.cfg"
	_escolher_qualidade()
	# Aplica o perfil já no começo: o capim e a vegetação são montados com os
	# números do perfil (num PC básico o campo de capim tem que ser bem menor).
	_aplicar_qualidade(_nivel)
	if _ja_aberto():
		push_warning("O Tropeiros de Aço já está aberto; esta segunda janela vai fechar.")
		OS.alert("O Tropeiros de Aço já está aberto em outra janela.", "Tropeiros de Aço")
		get_tree().quit()
		return
	_setup_input()
	ui = GameUI.new()
	add_child(ui)
	# O som do salto tem player próprio: o do mundo (`_sfx`) pode estar
	# tocando outra coisa quando o pulso dispara.
	_sfx_salto = AudioStreamPlayer.new()
	_sfx_salto.volume_db = -4.0
	add_child(_sfx_salto)
	ui.start_pressed.connect(_start_game)
	ui.folha_closed.connect(_start_game)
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
	ui.quality_changed.connect(_on_qualidade)
	ui.set_qualidade(_nivel_escolhido)
	_setup_voice()
	await _generate()


# ================================================================ qualidade

## Os ajustes do perfil em uso (grama, vegetação, sombras, resolução...).
func _perfil_qualidade() -> Dictionary:
	return Qualidade.perfil(_nivel)


## O perfil que o jogo vai usar: o que o jogador escolheu, senão o que o
## renderizador permite (OpenGL já entra no mais leve), senão "alta".
func _escolher_qualidade() -> void:
	_nivel_escolhido = _ler_qualidade_escolhida()
	if _nivel_escolhido != "auto":
		_nivel = Qualidade.normalizar(_nivel_escolhido)
	else:
		_nivel = Qualidade.nivel_do_renderizador()
	# No OpenGL o mais leve é o teto: o renderizador não dá conta do resto.
	_nivel = _nivel_permitido(_nivel)


func _ler_qualidade_escolhida() -> String:
	# A linha de comando vence (para testes): --qualidade=baixa|media|alta|auto
	var por_linha := str(_args.get("qualidade", ""))
	if por_linha != "":
		if por_linha == "auto":
			return "auto"
		return Qualidade.normalizar(por_linha)
	var cfg := ConfigFile.new()
	if cfg.load(QUALIDADE_PATH) != OK:
		return "auto"
	return str(cfg.get_value("qualidade", "nivel", "auto"))


func _salvar_qualidade_escolhida(nivel: String) -> void:
	_nivel_escolhido = nivel
	var cfg := ConfigFile.new()
	cfg.set_value("qualidade", "nivel", nivel)
	cfg.save(QUALIDADE_PATH)


## O nível que o jogo aceita de verdade. No OpenGL (Compatibility) o renderizador
## não dá conta do resto, então "baixa" é o teto: mesmo se o jogador escolher
## "alta" na pausa, o jogo fica no leve (e avisa).
func _nivel_permitido(nivel: String) -> String:
	var n := Qualidade.normalizar(nivel)
	if Qualidade.compat() and n != Qualidade.BAIXA:
		return Qualidade.BAIXA
	return n


## Aplica o perfil na cena: sombras, oclusão de ambiente, brilho e resolução.
func _aplicar_qualidade(nivel: String) -> void:
	_nivel = _nivel_permitido(nivel)
	var p := _perfil_qualidade()
	# O capim: menos tufo e mais espacado = menos instâncias na tela.
	GRASS_RADIUS = float(p["grama_raio"])
	GRASS_SPACING = float(p["grama_espacamento"])
	if _grass != null and is_instance_valid(_grass) and world != null:
		_build_grass()   # o número de instâncias depende do perfil
	# As plantas mais distantes somem antes no perfil leve.
	if vegetation != null and is_instance_valid(vegetation):
		vegetation.ajustar_alcance(float(p["veg_perto"]), float(p["veg_far"]))
	Qualidade.aplicar_no_cena(_nivel, _env, _sun, get_viewport())
	# O dia precisa saber do novo ambiente (a cor ambiente do OpenGL).
	if day:
		day.apply()


## Mede os quadros por segundo e, se o PC não dá conta, baixa a qualidade
## sozinho. Pode baixar mais de um degrau (de "alta" até "baixa"), mas nunca
## volta sozinho: subir e descer a qualidade o tempo todo fica ruim.
func _medir_fps(delta: float) -> void:
	if state != State.PLAYING or _ja_baixou_sozinho:
		return
	_fps_timer += delta
	_fps_soma += delta
	_fps_quadros += 1
	if _fps_timer < Qualidade.TEMPO_DE_TESTE:
		return
	_fps_observado = float(_fps_quadros) / maxf(_fps_soma, 0.001)
	_fps_timer = 0.0
	_fps_soma = 0.0
	_fps_quadros = 0
	if _fps_observado >= Qualidade.FPS_MINIMO:
		return
	# Não dá conta: um degrau abaixo.
	var novo := Qualidade.abaixo(_nivel)
	if novo == _nivel:
		_ja_baixou_sozinho = true   # já está no mais leve
		return
	_aplicar_qualidade(novo)
	ui.show_toast("Este computador está pesando: qualidade baixada para %s." % novo, 5.0)


# ================================================================ geração

func _step(text: String) -> void:
	ui.set_loading(text)
	await get_tree().process_frame
	await get_tree().process_frame


func _generate() -> void:
	# TESTE: forçar o viewport a refazer o alvo 3D depois da recriação da cena.
	if _args.has("escala_reset"):
		get_viewport().scaling_3d_scale = 1.0
		await get_tree().process_frame
		get_viewport().scaling_3d_scale = float(_perfil_qualidade()["escala"])
		await get_tree().process_frame
	# O autoteste apaga a marca "selftest" de `_args` no meio da corrida: o
	# salto precisa saber que está no teste antes disso aconteça.
	_em_teste = _args.has("selftest")
	# O salto pendente manda na fase: a cena que está nascendo é a da era
	# nova (o destino atravessa a recriação da cena).
	_salto_destino = Fase.salto_para
	Fase.salto_para = 0
	_chegou_pelo_salto = _salto_destino > 0
	var destino := _fase_de_entrada()
	var has_save := await _gerar_mundo(destino)
	if _args.has("shot"):
		await _run_shot()
		return
	if _args.has("selftest"):
		await _run_selftest()
		return
	if _args.has("bench"):
		await _run_bench()
		return
	ui.hide_loading()
	if _chegou_pelo_salto:
		# A cena nasceu por causa de um salto: o jogador entra direto na era
		# nova, sem a tela de título.
		_set_flag("carta_lida", true)
		_set_state(State.PLAYING)
		ui.show_toast("%s · %d — o tempo virou outra vez." % [
			_fase.titulo_da(_fase.id_atual), _fase.ano_da(_fase.id_atual)], 6.0)
		return
	if has_save and bool(_get_flag("escolta")) and bool(_get_flag("ending_seen")):
		# O jogador já terminou a escolta antes: o salto recomeça logo.
		_iniciar_salto()
		return
	state = State.TITLE
	ui.show_title(has_save)


## Gera o mundo de uma fase. É separado de `_generate()` porque o salto
## temporal recria a cena: a cena nova acorda já na era de destino, e quem
## chama isto é a própria cena, com a fase que o salto mandou.
func _gerar_mundo(fase_id: int) -> bool:
	var t0 := Time.get_ticks_msec()
	_load_obras()
	_load_story()
	# A fase: `data/fases.json` é a fonte da verdade do mundo, da paleta e do clima.
	_fase = Fase.new(fase_id)
	# A tela de carregamento diz que era está nascendo.
	ui.set_loading_fase("%s · %d" % [
		_fase.titulo_da(_fase.id_atual), _fase.ano_da(_fase.id_atual)])
	_semente = int(_fase.atual().get("semente", SEED))
	# O clima é fixo na fase: lê uma vez, não a cada quadro.
	_fase_chuva = _fase.clima_bool("chuva")
	ui.set_loading_fase("%s · %d" % [_fase.titulo_da(_fase.id_atual), _fase.ano_da(_fase.id_atual)])
	await _step("Erguendo as coxilhas...")
	world = WorldGen.new(_semente, _fase.mundo())
	world.gen_layout()
	world.gen_heights()
	await _step("Enchendo as lagoas e abrindo a trilha dos tropeiros...")
	world.gen_water()
	world.gen_stream()
	world.gen_trail()
	world.gen_sites(obras.size())
	world.gen_pousos(POUSOS)
	await _step("Moldando o terreno...")
	_make_materials()
	_aplicar_vegetacao()
	var terrain := Node3D.new()
	terrain.name = "Terrain"
	add_child(terrain)
	TerrainBuilder.build(world, terrain, _mats["terrain"])
	TerrainBuilder.build_water(world, terrain, _mats["water"])
	await _step("Plantando araucárias...")
	var veg := Vegetation.new()
	veg.name = "Vegetation"
	add_child(veg)
	# A fase decide quanta arvore e quanta moita tem (a dobra da mata fechada).
	veg.densidade = float(_perfil_qualidade()["vegetacao"]) * _fase.densidade("arvores", 1.0)
	veg.arbustos = _fase.densidade("arbustos", 1.0)
	veg.near_end = float(_perfil_qualidade()["veg_perto"])
	veg.far_end = float(_perfil_qualidade()["veg_far"])
	veg.build(world, _mats)
	vegetation = veg
	await _step("Acendendo as fogueiras...")
	# O céu espera a textura de ruído ficar pronta: sem isso, o cubemap do céu
	# nasce com lixo na tela (e a luz do ambiente, que vem do céu, vem junto).
	await _build_sky()
	_build_player()
	_build_grass()
	_build_fireflies()
	_build_sites()
	_build_start_sign()
	_build_pousos()
	_build_challenges()
	_build_clues()
	_build_paisagem()
	await _step("Arreando as tropas...")
	_build_caravans()
	_build_enchente()
	_build_fauna()
	_build_corvo()
	ambience = Ambience.new()
	add_child(ambience)
	var has_save := _load_progress()
	if has_save and bool(_get_flag("tela_cheia")) and not _args.has("shot") and not _args.has("bench"):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	_update_plumes()
	if has_save and bool(_get_flag("escolta")) and not bool(_get_flag("ending_seen")):
		_start_escort(false)
	print("Mundo gerado em %d ms" % (Time.get_ticks_msec() - t0))
	print("Renderizador: %s | qualidade: %s" % [
		RenderingServer.get_current_rendering_method(), _nivel])
	return has_save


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


## Os materiais que recebem a cor de folhagem da fase e os que recebem a de
## casca. A lista é do material, não da fase: quem muda de fase é o `fases.json`.
const MATS_FOLHAGEM := [
	"leaves", "young_leaves", "leaves_b", "imbuia_copa", "bracatinga_copa", "erva_copa",
	"bush", "bush_b", "bush_c", "bush_outono", "bush_dourado", "fern",
	"palm_leaves", "palm_dead", "capao_outono", "capao_verde", "capim_dourado",
	"liquen", "musgo",
]
const MATS_CASCA := [
	"bark", "young_bark", "dead_bark", "palm_bark", "capao_bark", "bush_twig",
]


func _make_materials() -> void:
	_noise_tex = _noise(7, 0.012)
	var terrain := ShaderMaterial.new()
	terrain.shader = load("res://shaders/terrain.gdshader")
	terrain.set_shader_parameter("noise_tex", _noise_tex)
	terrain.set_shader_parameter("water_level", world.water_level)
	_mats["terrain"] = terrain

	var water := ShaderMaterial.new()
	# A água completa lê a textura de profundidade da tela (cor do fundo e espuma na
	# margem). O renderizador Compatibility (OpenGL) não tem essa textura, então lá
	# entra a versão simples, que só usa as ondas.
	if bool(_perfil_qualidade()["agua_simples"]):
		water.shader = load("res://shaders/water_simples.gdshader")
	else:
		water.shader = load("res://shaders/water.gdshader")
	water.set_shader_parameter("normal_a", _noise(21, 0.02, 256, true))
	water.set_shader_parameter("normal_b", _noise(33, 0.03, 256, true))
	_mats["water"] = water

	_mats["bark"] = _tree_mat(Color(0.47, 0.36, 0.29), Color(0.4, 0.31, 0.25), 0.22, 11.0, 10.0, 0.95, 0.0, Vector2(3.0, 0.7))
	_mats["leaves"] = _tree_mat(Color(0.2, 0.31, 0.12), Color(0.29, 0.37, 0.14), 0.22, 11.0, 10.0, 0.8, 0.5, Vector2(2.0, 2.0))
	_mats["young_bark"] = _tree_mat(Color(0.45, 0.35, 0.27), Color(0.4, 0.31, 0.24), 0.1, 2.0, 8.0, 0.95, 0.0, Vector2(3.0, 0.7))
	_mats["young_leaves"] = _tree_mat(Color(0.24, 0.37, 0.14), Color(0.32, 0.43, 0.17), 0.1, 2.0, 8.0, 0.8, 0.5, Vector2(2.0, 2.0))
	_mats["dead_bark"] = _tree_mat(Color(0.6, 0.57, 0.52), Color(0.5, 0.48, 0.44), 0.12, 9.0, 10.0, 0.95, 0.0, Vector2(3.0, 0.7))
	# Plantas do capão (desenho caminho.jpg, modelos do Blender): cada grupo com o mesmo vento.
	_mats["bush_outono"] = _tree_mat(Color(0.48, 0.25, 0.1), Color(0.56, 0.34, 0.13), 0.05, 0.0, 2.0, 0.8, 0.45, Vector2(2.0, 2.0))
	_mats["bush_dourado"] = _tree_mat(Color(0.46, 0.38, 0.14), Color(0.54, 0.46, 0.19), 0.05, 0.0, 2.0, 0.8, 0.45, Vector2(2.0, 2.0))
	_mats["bush_twig"] = _tree_mat(Color(0.33, 0.24, 0.16), Color(0.3, 0.22, 0.15), 0.05, 0.0, 2.0, 0.95, 0.0, Vector2(3.0, 0.7))
	_mats["fern"] = _tree_mat(Color(0.36, 0.45, 0.17), Color(0.46, 0.5, 0.2), 0.08, 0.0, 1.0, 0.8, 0.5, Vector2(2.0, 2.0))
	_mats["palm_bark"] = _tree_mat(Color(0.52, 0.47, 0.4), Color(0.45, 0.41, 0.35), 0.18, 4.0, 8.0, 0.95, 0.0, Vector2(3.0, 0.7))
	_mats["palm_leaves"] = _tree_mat(Color(0.47, 0.48, 0.18), Color(0.58, 0.56, 0.24), 0.18, 4.0, 8.0, 0.8, 0.5, Vector2(2.0, 2.0))
	_mats["palm_dead"] = _tree_mat(Color(0.56, 0.4, 0.19), Color(0.5, 0.36, 0.17), 0.18, 4.0, 8.0, 0.9, 0.3, Vector2(2.0, 2.0))
	_mats["capao_bark"] = _tree_mat(Color(0.38, 0.29, 0.22), Color(0.33, 0.26, 0.2), 0.12, 2.5, 6.0, 0.95, 0.0, Vector2(3.0, 0.7))
	_mats["capao_outono"] = _tree_mat(Color(0.52, 0.27, 0.1), Color(0.6, 0.37, 0.14), 0.12, 2.5, 6.0, 0.8, 0.45, Vector2(2.0, 2.0))
	_mats["capao_verde"] = _tree_mat(Color(0.24, 0.34, 0.13), Color(0.34, 0.42, 0.17), 0.12, 2.5, 6.0, 0.8, 0.45, Vector2(2.0, 2.0))
	# Tons diferentes de folhagem (pedido do usuário, 04/12/2026): cada árvore nova com o seu verde,
	# e uma segunda copa de araucária um pouco mais azulada.
	_mats["leaves_b"] = _tree_mat(Color(0.17, 0.29, 0.15), Color(0.25, 0.35, 0.17), 0.22, 11.0, 10.0, 0.8, 0.5, Vector2(2.0, 2.0))
	_mats["imbuia_copa"] = _tree_mat(Color(0.2, 0.3, 0.12), Color(0.28, 0.37, 0.15), 0.1, 4.0, 6.0, 0.8, 0.45, Vector2(2.0, 2.0))
	_mats["bracatinga_copa"] = _tree_mat(Color(0.32, 0.4, 0.2), Color(0.4, 0.45, 0.24), 0.16, 5.0, 5.0, 0.8, 0.5, Vector2(2.0, 2.0))
	_mats["erva_copa"] = _tree_mat(Color(0.15, 0.26, 0.1), Color(0.21, 0.32, 0.12), 0.08, 2.0, 3.0, 0.8, 0.45, Vector2(2.0, 2.0))
	_mats["bush_b"] = _tree_mat(Color(0.26, 0.36, 0.14), Color(0.35, 0.44, 0.18), 0.05, 0.0, 2.0, 0.8, 0.45, Vector2(2.0, 2.0))
	_mats["bush_c"] = _tree_mat(Color(0.28, 0.35, 0.15), Color(0.34, 0.4, 0.17), 0.06, 0.0, 2.5, 0.8, 0.45, Vector2(2.0, 2.0))
	_mats["capim_dourado"] = _tree_mat(Color(0.62, 0.47, 0.2), Color(0.72, 0.56, 0.26), 0.12, 0.0, 1.0, 0.9, 0.5, Vector2(2.0, 2.0))
	_mats["liquen"] = _tree_mat(Color(0.66, 0.64, 0.48), Color(0.6, 0.6, 0.44), 0.0, 0.0, 1.0, 1.0, 0.0, Vector2(1.5, 1.5))
	_mats["musgo"] = _tree_mat(Color(0.27, 0.37, 0.14), Color(0.32, 0.4, 0.16), 0.0, 0.0, 1.0, 1.0, 0.0, Vector2(1.5, 1.5))
	_mats["bush"] = _tree_mat(Color(0.22, 0.33, 0.12), Color(0.36, 0.42, 0.16), 0.05, 0.0, 2.0, 0.8, 0.45, Vector2(2.0, 2.0))
	_mats["rock"] = _tree_mat(Color(0.5, 0.48, 0.45), Color(0.42, 0.41, 0.39), 0.0, 0.0, 1.0, 0.95, 0.0, Vector2(1.5, 1.5))

	_mats["wood"] = _std(Color(0.33, 0.25, 0.18))
	_mats["dark_wood"] = _std(Color(0.1, 0.07, 0.05))
	_mats["stone"] = _std(Color(0.42, 0.4, 0.38))
	_mats["canvas"] = _std(Color(0.7, 0.62, 0.48), 0.95, true)
	_mats["cloth"] = _std(Color(0.6, 0.52, 0.4), 0.95, true)


## O `fases.json` carregou? (se o arquivo sumiu ou está corrompido, o jogo
## segue no visual antigo, como estava antes da Etapa 13).
func _fase_carregada() -> bool:
	return _fase != null and _fase.carregada()


## O ceu de antes da Etapa 13 (o mesmo que está no `sky.gdshader`): é o que o
## jogo usa quando a fase não traz a cor dela.
const CEU_PADRAO := {
	"ceu_dia": Color(0.16, 0.34, 0.70),
	"ceu_horizonte": Color(0.58, 0.72, 0.86),
	"ceu_crepusculo_topo": Color(0.13, 0.12, 0.33),
	"ceu_crepusculo_horizonte": Color(0.98, 0.46, 0.24),
	"ceu_noite_topo": Color(0.004, 0.007, 0.022),
	"ceu_noite_horizonte": Color(0.02, 0.03, 0.065),
	"nuvem_clara": Color(1.0, 0.98, 0.95),
	"nuvem_escura": Color(0.62, 0.66, 0.72),
}


## A paleta do ceu da fase (vem de `data/fases.json`).
## As cores vao como `Vector3`: o shader do ceu usa `vec3` sem `source_color`,
## entao os numeros entram crus - igual ao ceu de antes.
func _aplicar_ceu(sky_mat: ShaderMaterial) -> void:
	if not _fase_carregada():
		return
	sky_mat.set_shader_parameter("day_zen", _fase.cor_crua("ceu_dia", CEU_PADRAO["ceu_dia"]))
	sky_mat.set_shader_parameter("day_hor", _fase.cor_crua("ceu_horizonte", CEU_PADRAO["ceu_horizonte"]))
	sky_mat.set_shader_parameter("dusk_zen", _fase.cor_crua("ceu_crepusculo_topo", CEU_PADRAO["ceu_crepusculo_topo"]))
	sky_mat.set_shader_parameter("dusk_hor", _fase.cor_crua("ceu_crepusculo_horizonte", CEU_PADRAO["ceu_crepusculo_horizonte"]))
	sky_mat.set_shader_parameter("night_zen", _fase.cor_crua("ceu_noite_topo", CEU_PADRAO["ceu_noite_topo"]))
	sky_mat.set_shader_parameter("night_hor", _fase.cor_crua("ceu_noite_horizonte", CEU_PADRAO["ceu_noite_horizonte"]))
	sky_mat.set_shader_parameter("cloud_lit", _fase.cor_crua("nuvem_clara", CEU_PADRAO["nuvem_clara"]))
	sky_mat.set_shader_parameter("cloud_shade", _fase.cor_crua("nuvem_escura", CEU_PADRAO["nuvem_escura"]))
	# O quanto de ceu coberto de nuvem a fase tem.
	sky_mat.set_shader_parameter("cloud_cover", _fase.num("clima", "nuvens", 0.42))


## As cores do dia da fase: a nevoa (claro e escuro) e o sol.
func _paleta_dia() -> Dictionary:
	if not _fase_carregada():
		return DayCycle.PALETA_PADRAO.duplicate() as Dictionary
	return {
		"neblina": _fase.cor_paleta("neblina", DayCycle.PALETA_PADRAO["neblina"]),
		"neblina_noite": _fase.cor_paleta("neblina_noite", DayCycle.PALETA_PADRAO["neblina_noite"]),
		"sol": _fase.cor_paleta("sol", DayCycle.PALETA_PADRAO["sol"]),
		"neblina_densidade": _fase.num("clima", "neblina", 1.0),
	}


## A tinta da fase na vegetacao: a folhagem e a casca da era.
## O branco (a Fase 1) deixa tudo como estava.
func _aplicar_vegetacao() -> void:
	if not _fase_carregada():
		return
	var vento := _fase.num("clima", "vento", 1.0)
	_tintar_grupo(MATS_FOLHAGEM, _fase.tint("folhagem"), vento)
	_tintar_grupo(MATS_CASCA, _fase.tint("casca"), vento)


## Pinta um grupo de materiais com a cor da fase e escala o balanço com o vento.
func _tintar_grupo(nomes: Array, tinta: Color, vento: float) -> void:
	for nome in nomes:
		_tintar_material(nome, tinta, vento)


## Pinta um material da arvore com a cor da fase e escala o balanço com o vento.
## A tinta é um multiplicador em espaço linear (é onde o shader multiplica),
## então a cor do material é convertida antes e depois da conta.
func _tintar_material(nome: String, tinta: Color, vento: float) -> void:
	var m := _mats.get(nome, null) as ShaderMaterial
	if m == null:
		return
	# O branco é a fase sem cor propria: o material fica como esta, intacto.
	if tinta != Color.WHITE:
		for chave in ["albedo", "albedo2"]:
			var v: Variant = m.get_shader_parameter(chave)
			if v is Color:
				m.set_shader_parameter(chave, _mistura(v as Color, tinta))
	var sway: Variant = m.get_shader_parameter("sway")
	if sway is float:
		m.set_shader_parameter("sway", (sway as float) * vento)


## Multiplica duas cores em espaço linear (e volta para sRGB, que é como o
## material guarda a cor).
func _mistura(a: Color, b: Color) -> Color:
	var la := a.srgb_to_linear()
	var r := Color(la.r * b.r, la.g * b.g, la.b * b.b, la.a)
	return r.linear_to_srgb()


## Espera uma textura de ruído ficar pronta (ela é gerada em segundo plano).
## Devolve `true` se ficou pronta a tempo.
func _esperar_ruido(tex: NoiseTexture2D) -> bool:
	if tex == null:
		return true
	var t := 0.0
	while t < 10.0:
		if tex.get_image() != null:
			return true
		await get_tree().process_frame
		t += get_process_delta_time()
	return false


func _build_sky() -> void:
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/sky.gdshader")
	sky_mat.set_shader_parameter("cloud_noise", _noise(99, 0.008))
	_aplicar_ceu(sky_mat)
	# A textura de ruído das nuvens é montada em segundo plano. O cubemap do
	# céu é desenhado uma vez só: se ele for desenhado antes da textura ficar
	# pronta, o céu da era nova nasce com lixo na tela (e a luz do ambiente,
	# que vem do céu, vem quebrada junto).
	await _esperar_ruido(sky_mat.get_shader_parameter("cloud_noise") as NoiseTexture2D)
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
	# Névoa volumétrica DESLIGADA: no notebook do usuário ela se corrompia em retângulos chapados
	# da cor da névoa ao virar o mouse ("tela branca", 04/12/2026; capturas da tela confirmaram).
	# A névoa comum (fog_density, mais forte em day_cycle) faz o papel. Para comparar: --nevoa_volumetrica.
	_env.volumetric_fog_enabled = OS.get_cmdline_user_args().has("--nevoa_volumetrica")
	_env.volumetric_fog_length = 140.0
	_env.volumetric_fog_anisotropy = 0.3   # 0.6 estourava de branco olhando para o sol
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
	_sun = sun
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
	day.paleta = _paleta_dia()
	day.setup(sun, moon, _env, sky_mat)
	# No OpenGL a sombra direcional sai errada (manchas escuras no chão), então
	# ela fica desligada lá também — a lua idem.
	if Qualidade.compat():
		moon.shadow_enabled = false
	# O perfil de qualidade manda nas sombras, no brilho e na resolução interna.
	Qualidade.aplicar_no_cena(_nivel, _env, sun, get_viewport())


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
	# Se o capim já existe (a qualidade mudou no meio do jogo), tira o antigo:
	# o número de instâncias depende do perfil, então ele é refeito.
	if _grass != null and is_instance_valid(_grass):
		remove_child(_grass)
		_grass.queue_free()
	_grass_mat = ShaderMaterial.new()
	_grass_mat.shader = load("res://shaders/grass.gdshader")
	_grass_mat.set_shader_parameter("heightmap", ImageTexture.create_from_image(world.height_image()))
	_grass_mat.set_shader_parameter("maskmap", ImageTexture.create_from_image(world.mask_image()))
	_grass_mat.set_shader_parameter("half_size", Vector2(WorldGen.HALF_X, WorldGen.HALF_Z))
	_grass_mat.set_shader_parameter("cell_res", WorldGen.RES)
	_grass_mat.set_shader_parameter("grid_n", Vector2(WorldGen.NX, WorldGen.NZ))
	_grass_mat.set_shader_parameter("spacing", GRASS_SPACING)
	_grass_mat.set_shader_parameter("radius", GRASS_RADIUS)
	# A fase: o quanto de capim e a cor dele.
	if _fase_carregada():
		_grass_mat.set_shader_parameter("grama", _fase.densidade("grama", 1.0))
		_grass_mat.set_shader_parameter("vento", _fase.num("clima", "vento", 1.0))
		_grass_mat.set_shader_parameter("tint", _fase.tint_capim_crua())
	_grass_mat.set_shader_parameter("water_level", world.water_level)
	_grass_mat.set_shader_parameter("noise_tex", _noise_tex)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	# O capim do campo continua com o tufo fino por código: o modelo do Blender
	# (vegetacao/capim) é um tufo de lâminas largas, bonito de perto (é o que o
	# jogo usa no "vento" e no capim dourado), mas no campo inteiro fica pesado.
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
		s.setup(i, obras[i] as Dictionary, shared)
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
		c.rumor = _rumor
		c.ford_cum = world.trail_cum[world.ford_index()]
		for r in world.pouso_points.size():
			c.ranchos.append({"cum": world.pouso_cum[r], "pos": world.pouso_points[r], "facing": world.pouso_facing[r]})
		caravans.append(c)


## Enchente do Iapó e os tropeiros que se juntam nas duas margens esperando.
func _build_enchente() -> void:
	enchente = Enchente.new()
	enchente.name = "Enchente"
	add_child(enchente)
	enchente.setup(world, player, _mats["water"], _semente + 5)
	enchente.changed.connect(_on_flood_changed)
	chuva = Chuva.new()
	chuva.name = "Chuva"
	add_child(chuva)
	chuva.setup(day, day.sky_mat)
	var fire_res := _fire_resources()
	var crackle := Ambience.make_crackle(11)
	var fk := world.ford_index()
	# Todos se juntam no terreiro de Santana do Iapó, logo antes do vau: uma
	# roda grande ao lado da casa (as tropas que chegam pousam no meio) e outra
	# menor do outro lado do galpão.
	var spots: Array[Transform3D] = []
	for r in ranchos:
		if r.nome.contains("Iapó"):
			spots.append(r.global_transform * Transform3D(Basis(), Vector3(6.5, 0, 8.0)))
			spots.append(r.global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(-7.0, 0, 9.0)))
	for i in spots.size():
		var e := Espera.new()
		e.name = "Espera%d" % (i + 1)
		add_child(e)
		var xf := spots[i]
		xf.origin.y = world.height_at(xf.origin.x, xf.origin.z)
		e.global_transform = xf
		e.build(7 if i == 0 else 4, 5 if i == 0 else 3, 700 + i * 29, _npc_sounds, fire_res, crackle)
		e.player = player
		e.news = _rumor
		esperas.append(e)


func _on_flood_changed(s: String) -> void:
	for e in esperas:
		e.set_active(s != "calmo")
	if state != State.PLAYING:
		return
	var near := enchente.player_dist() < 260.0
	match s:
		"subindo":
			if near:
				ui.show_toast("O rio Iapó está subindo depressa!\nSaia da beira da água.", 5.0)
		"cheio":
			if near:
				ui.show_toast("O Iapó encheu. O vau está intransponível.\nAs tropas vão esperar em Santana do Iapó.", 6.0)
		"calmo":
			if near:
				ui.show_toast("A água do Iapó baixou. O vau está livre de novo.", 4.0)


func _rancho_iapo() -> Rancho:
	for r in ranchos:
		if r.nome.contains("Iapó"):
			return r
	return null


## A chuva do Iapó: começa um pouco antes do pouso de Santana e só para depois que o
## jogador dorme lá uma noite (aí o rio baixa).
func _update_chuva() -> void:
	if chuva == null or enchente == null:
		return
	# Uma fase de chuva (a dos Trilhos) chove o tempo todo: nao ha Iapo nela.
	if _fase_chuva:
		chuva.alvo = 1.0
		return
	if bool(_get_flag("iapo_dormiu")):
		chuva.alvo = 0.0
		return
	if not bool(_get_flag("chuva_iapo")):
		var r := _rancho_iapo()
		if r == null or state != State.PLAYING or _args.has("shot") or _args.has("selftest"):
			return
		var pp := player.global_position
		var ri := ranchos.find(r)
		var cum := world.trail_cum[world.nearest_trail_index(pp)]
		var ao_sul := pp.z > enchente.stream_center(pp.x)
		if ao_sul and cum > world.pouso_cum[ri] - CHUVA_ANTES:
			_set_flag("chuva_iapo", true)
			enchente.start_storm()
			ui.show_toast("Começou a chover forte. Nesse ritmo, o rio Iapó vai encher.
O Pouso de Santana do Iapó fica logo adiante.", 6.0)
		else:
			return
	chuva.alvo = 1.0


## Dormir numa casa de pouso: a noite passa e o dia raia.
func _dormir(r: Rancho) -> void:
	player.enabled = false
	var tw := create_tween()
	tw.tween_property(ui.fade, "color:a", 1.0, 1.0)
	await tw.finished
	day.hour = 6.0
	day.apply()
	vida = VIDA_MAX
	_poison_t = 0.0
	ui.set_vida(vida, VIDA_MAX)
	var msg := "Você dormiu no %s. O dia está raiando." % r.nome
	if r == _rancho_iapo() and bool(_get_flag("chuva_iapo")) and not bool(_get_flag("iapo_dormiu")):
		_set_flag("iapo_dormiu", true)
		chuva.agora(0.0)
		enchente.recede_now()
		msg = "Choveu a noite inteira, mas de madrugada o tempo abriu.
O Iapó baixou: o vau está livre de novo."
	_save_progress()
	await get_tree().create_timer(0.8).timeout
	var tw2 := create_tween()
	tw2.tween_property(ui.fade, "color:a", 0.0, 1.4)
	ui.show_toast(msg, 6.0)
	if state == State.PLAYING:
		player.enabled = true


## O jogador está preso deste lado do Iapó, esperando a água baixar?
func _preso_na_cheia() -> bool:
	return enchente != null and bool(_get_flag("chuva_iapo")) and not bool(_get_flag("iapo_dormiu"))


# ================================================================ fauna e perigos

func _build_fauna() -> void:
	var avoid: Array[Vector3] = []
	for s in sites:
		avoid.append(s.global_position)
	for p in world.pouso_points:
		avoid.append(p)
	fauna = Fauna.new()
	fauna.name = "Fauna"
	add_child(fauna)
	fauna.build(world, player, _semente + 21, avoid)
	fauna.bicada.connect(func() -> void: _hurt(1, "queroquero"))
	fauna.aviso_ninho.connect(func() -> void:
		if state == State.PLAYING:
			ui.show_toast("Um quero-quero passou raspando na sua cabeça!\nEle está defendendo o ninho: saia de perto.", 4.0))
	fauna.revoada.connect(func(kind: String, _p: Vector3) -> void:
		if kind == "curucaca" and state == State.PLAYING and not bool(_get_flag("dica_curucaca")):
			_set_flag("dica_curucaca", true)
			ui.show_toast("Curucacá! Curucacá!\nAs curucacas levantam voo gritando e avisam o campo inteiro que chegou gente.", 5.0))
	perigos = Perigos.new()
	perigos.name = "Perigos"
	add_child(perigos)
	perigos.vegetation = vegetation
	perigos.build(world, player, day, _semente + 33, sites, avoid)
	perigos.ferido.connect(_hurt)
	perigos.pego.connect(_on_pego)
	perigos.assaltado.connect(_on_assalto)
	perigos.onca_espreita.connect(func() -> void:
		if state == State.PLAYING and not bool(_get_flag("dica_onca")):
			_set_flag("dica_onca", true)
			ui.show_toast("Um esturro na mata escura... é uma onça-pintada, e ela está te seguindo!
Vire-se e encare a onça: de lanterna acesa você a vê de longe. De costas, ela dá o bote.", 8.0))
	perigos.onca_fugiu.connect(func() -> void:
		if state == State.PLAYING and not bool(_get_flag("dica_onca_fugiu")):
			_set_flag("dica_onca_fugiu", true)
			ui.show_toast("Você encarou a onça e ela desistiu, sumindo no mato.", 4.0))
	perigos.vigia_desconfiou.connect(func() -> void:
		if state == State.PLAYING and not bool(_get_flag("dica_agachar")):
			_set_flag("dica_agachar", true)
			ui.show_toast("Um vigia do bando do Corvo desconfiou de algo!\nAgache com [C] e saia da vista dele. De lanterna acesa, ele te vê de longe.", 6.0))
	_hurt_snd = Ambience.make_hurt()
	ui.set_vida(vida, VIDA_MAX)
# ================================================================ o final: resgate e escolta

func _escort_rancho() -> Rancho:
	for r in ranchos:
		if r.nome.contains(ESCORT_GOAL):
			return r
	return ranchos[ranchos.size() - 1] if ranchos.size() > 0 else null


## Todas as páginas achadas: o Joaquim está amarrado atrás da barraca da última toca.
func _start_resgate() -> void:
	var rs := historia.get("resgate", {}) as Dictionary
	ui.show_story("O fim da busca", str(rs.get("titulo", "Joaquim")), str(rs.get("texto", "")),
		"Agora:", str(rs.get("objetivo", "Leve o Joaquim até o Pouso de Jaguariaíva.")), "Vamos, Joaquim!   [E]")
	_story_kind = "resgate"
	_set_state(State.NARRATION)
	_play(_fanfare)
	_say(str(rs.get("texto", "")))


## O Joaquim, solto, passa a seguir o jogador. `at_camp`: aparece na última toca;
## senão (jogo carregado no meio da escolta), ao lado do jogador.
func _start_escort(at_camp: bool) -> void:
	_set_flag("escolta", true)
	_escort = true
	_escort_done = false
	if joaquim == null:
		joaquim = Tropeiro.new()
		joaquim.name = "Joaquim"
		joaquim.poncho_override = Color(0.52, 0.5, 0.46)
		joaquim.hat_override = Color(0.38, 0.3, 0.22)
		joaquim.modelo_nome = "joaquim"
		add_child(joaquim)
		joaquim.build(1871)
	var p := player.global_position + player.global_basis.x * 1.6
	if at_camp:
		var last := sites[sites.size() - 1]
		p = last.global_transform * Vector3(-2.5, 0, 3.0)
	joaquim.global_position = Vector3(p.x, world.height_at(p.x, p.z), p.z)
	joaquim.visible = true
	# A tropa da Dona Firmina pousada em Jaguariaíva, sem saber de nada.
	var r := _escort_rancho()
	if _roda_final == null and r != null:
		_roda_final = Espera.new()
		_roda_final.name = "RodaJaguariaiva"
		add_child(_roda_final)
		var xf := r.global_transform * Transform3D(Basis(), Vector3(6.5, 0, 8.0))
		xf.origin.y = world.height_at(xf.origin.x, xf.origin.z)
		_roda_final.global_transform = xf
		_roda_final.build(5, 4, 977, _npc_sounds, _fire_resources(), Ambience.make_crackle(17))
		_roda_final.player = player
		_roda_final.news = func() -> String: return "Boa noite, vivente! Pouso tranquilo hoje, graças a Deus."
	if _roda_final:
		_roda_final.set_active(true)
	_save_progress()
	_escort_said = 20.0
	joaquim.say("Por aqui. E de olho na beira da estrada.", 3.0)


func _update_escort(delta: float) -> void:
	if joaquim == null or _escort_done:
		return
	var pp := player.global_position
	var jp := joaquim.global_position
	var to := pp - jp
	to.y = 0.0
	var d := to.length()
	var moved := 0.0
	if d > 35.0:
		# Ficou muito para trás (mula, desmaio): alcança o jogador por um atalho.
		var back := pp - (-player.global_basis.z) * 4.0
		joaquim.global_position = Vector3(back.x, world.height_at(back.x, back.z), back.z)
	elif d > 2.6 and state == State.PLAYING:
		var step := minf(clampf((d - 2.0) * 1.6, 0.0, 9.0) * delta, d - 2.2)
		var np := jp + to.normalized() * step
		np.y = world.height_at(np.x, np.z)
		joaquim.global_position = np
		joaquim.rotation.y = lerp_angle(joaquim.rotation.y, atan2(-to.x, -to.z), clampf(delta * 6.0, 0.0, 1.0))
		moved = step
	joaquim.look_at_world(player.camera.global_position, d < 6.0)
	joaquim.set_lantern(day.night > 0.5)
	joaquim.animate(moved, delta, true)
	# Comentários pelo caminho.
	_escort_said -= delta
	if _escort_said <= 0.0 and state == State.PLAYING:
		_escort_said = randf_range(25.0, 40.0)
		var falas := [
			"Esse marco aí fui eu que ajudei a fincar, faz uns vinte anos.",
			"Tu leu o caminho direitinho. Eu sabia que tinhas olho bom.",
			"O moço do bando... tomara que ele saia dessa vida.",
			"Ouviu? Nada de grilo. Tem gente no mato.",
			"A Dona Firmina é teimosa, mas escuta um velho amigo.",
		]
		joaquim.say(str(falas[randi() % falas.size()]), 3.5)
	var r := _escort_rancho()
	if r != null and state == State.PLAYING:
		var rp := r.global_position
		if Vector2(pp.x - rp.x, pp.z - rp.z).length() < 16.0 and Vector2(joaquim.global_position.x - rp.x, joaquim.global_position.z - rp.z).length() < 22.0:
			_escort_done = true
			_finish_escort()


func _finish_escort() -> void:
	joaquim.say("Firmina! Apaga esse fogo e esconde a carga, que o Corvo vem aí!", 4.0)
	_play(_chime)
	await get_tree().create_timer(3.0).timeout
	_iniciar_salto()


# ================================================================ o Corvo

func _build_corvo() -> void:
	for i: int in BILHETES:
		if i >= sites.size():
			continue
		var sp := sites[i].global_position
		var to_gate := world.site_gate[i] - sp
		to_gate.y = 0.0
		var p := sp + to_gate.normalized() * 6.5
		var n := Props.bilhete_faca(i)
		add_child(n)
		n.global_position = Vector3(p.x, world.height_at(p.x, p.z), p.z)
		n.rotation.y = atan2(-to_gate.x, -to_gate.z)   # o papel virado para quem chega
		bilhetes[i] = n
	_corvo_snd = AudioStreamPlayer3D.new()
	_corvo_snd.stream = Ambience.make_corvo_whistle()
	_corvo_snd.unit_size = 30.0
	_corvo_snd.max_distance = 160.0
	add_child(_corvo_snd)


## Bilhetes: lidos ao chegar perto (depois de achar a toca). De noite, depois da
## 4ª toca, o assobio do Corvo chamando os homens dele ecoa na mata.
func _update_corvo(delta: float) -> void:
	for i: int in bilhetes:
		var n: Node3D = bilhetes[i]
		var lido := bool(_get_flag("bilhete_%d" % i))
		var paper := n.get_node_or_null("Papel") as Node3D
		if paper:
			paper.visible = not lido
		if lido or state != State.PLAYING or stage[i] < 1 or not _bilhetes_on:
			continue
		if n.global_position.distance_to(player.global_position) < 3.0:
			_set_flag("bilhete_%d" % i, true)
			_play(_chime)
			ui.show_story("Um bilhete pregado com faca", "Para quem vem atrás", str(BILHETES[i]), "", "", "Arrancar o bilhete   [E]")
			_story_kind = "bilhete"
			_set_state(State.NARRATION)
			_say(str(BILHETES[i]).replace("— C.", "Assinado: C."))
			return
	if state != State.PLAYING or stage.size() < 4 or stage[3] < 1 or stage[stage.size() - 1] >= 1:
		return
	if day.night < 0.6:
		return
	_corvo_t -= delta
	if _corvo_t > 0.0:
		return
	_corvo_t = randf_range(90.0, 170.0)
	for r in ranchos:
		if r.global_position.distance_to(player.global_position) < 40.0:
			return
	var a := randf() * TAU
	var pp := player.global_position
	_corvo_snd.global_position = pp + Vector3(cos(a), 0.0, sin(a)) * 55.0 + Vector3(0, 3, 0)
	_corvo_snd.play()
	if not bool(_get_flag("dica_assobio")):
		_set_flag("dica_assobio", true)
		ui.show_toast("Um assobio longo e grave atravessa a mata escura...
O Joaquim dizia: é assim que o Corvo chama os homens dele.", 7.0)


func _hurt(n: int, causa: String) -> void:
	if not dangers_on or state != State.PLAYING or _fainting or _invuln > 0.0:
		return
	vida = maxi(vida - n, 0)
	_invuln = 1.2
	_since_hurt = 0.0
	ui.set_vida(vida, VIDA_MAX)
	ui.flash_hurt()
	_play(_hurt_snd)
	var first := not bool(_get_flag("ferido_" + causa))
	if first:
		_set_flag("ferido_" + causa, true)
	match causa:
		"jararaca":
			_poison_t = 25.0
			ui.show_toast("Uma jararaca deu o bote! O veneno deixa você lento por um tempo.\nNa mata, olhe onde pisa e escute: ela chia antes de atacar." if first else "Picada de jararaca! Você está lento.", 6.0 if first else 3.0)
		"marimbondo":
			ui.show_toast("Marimbondos! Corra para longe, ou pule na água, até o enxame desistir." if first else "Ai! Mais uma ferroada!", 4.5 if first else 2.0)
		"queroquero":
			ui.show_toast("Bicada de quero-quero! Saia de perto do ninho.", 3.0)
		"onca":
			ui.show_toast("A onça deu o bote pelas suas costas!
Na mata escura, quando ouvir o esturro, vire-se e encare." if first else "O bote da onça! Saia da mata escura.", 6.0 if first else 3.0)
	if vida <= 0:
		_desmaio()


## Sem vida: tropeiros acham o jogador e o levam para o rancho mais perto.
func _desmaio() -> void:
	if _fainting:
		return
	_fainting = true
	player.enabled = false
	var tw := create_tween()
	tw.tween_property(ui.fade, "color:a", 1.0, 1.2)
	await tw.finished
	var pp := player.global_position
	var best: Rancho = null
	for r in ranchos:
		if best == null or r.global_position.distance_to(pp) < best.global_position.distance_to(pp):
			best = r
	if montaria != null and montaria.ridden():
		montaria.dismount()
	if best != null:
		var dest := best.global_transform * Vector3(2.5, 0, -4.0)
		dest.y = world.height_at(dest.x, dest.z) + 0.1
		player.global_position = dest
		player.velocity = Vector3.ZERO
		var to := best.global_position - dest
		player.rotation.y = atan2(-to.x, -to.z)
		if montaria != null:
			montaria.place(best.global_transform * Vector3(5.0, 0, -3.0), -best.global_basis.z)
	day.hour = fmod(day.hour + 3.0, 24.0)
	day.apply()
	vida = VIDA_MAX
	_poison_t = 0.0
	player.speed_mult = 1.0
	player.set_crouching(false)
	perigos.calm_down()
	ui.set_vida(vida, VIDA_MAX)
	await get_tree().create_timer(0.8).timeout
	var tw2 := create_tween()
	tw2.tween_property(ui.fade, "color:a", 0.0, 1.4)
	var nome := best.nome if best != null else "pouso"
	ui.show_toast("Você desmaiou...\nUns tropeiros te acharam e te trouxeram para o %s." % nome, 6.0)
	_fainting = false
	if state == State.PLAYING:
		player.enabled = true
	_save_progress()


## Pego por um vigia: é arrastado de volta até a fita, na beira da estrada.
func _on_pego(i: int) -> void:
	if not dangers_on or state != State.PLAYING or _fainting:
		return
	_fainting = true
	player.enabled = false
	var tw := create_tween()
	tw.tween_property(ui.fade, "color:a", 1.0, 0.8)
	await tw.finished
	if montaria != null and montaria.ridden():
		montaria.dismount()
	var g: Vector3 = world.site_gate[i]
	var k := world.nearest_trail_index(g)
	var tp := world.trail[k]
	var dest := g.lerp(tp, 0.5)
	dest.y = world.height_at(dest.x, dest.z) + 0.1
	player.global_position = dest
	player.velocity = Vector3.ZERO
	var dir := world.trail_direction(k)
	player.rotation.y = atan2(-dir.x, -dir.z)
	player.set_crouching(false)
	if montaria != null:
		montaria.place(dest + Vector3(-dir.z, 0, dir.x) * 2.5, dir)
	perigos.calm_down()
	await get_tree().create_timer(0.5).timeout
	var tw2 := create_tween()
	tw2.tween_property(ui.fade, "color:a", 0.0, 1.0)
	_fainting = false
	if state == State.PLAYING:
		player.enabled = true
	if not bool(_get_flag("ferido_vigia")):
		_set_flag("ferido_vigia", true)
		ui.show_toast("O vigia do Corvo te pegou e te arrastou de volta para a estrada.\nAgache [C], fique atrás das árvores e longe da vista dele.", 7.0)
	else:
		ui.show_toast("Pego pelo vigia! De volta à estrada.", 3.0)
	_hurt(1, "vigia")


## Pego por salteadores na estrada: um empurrão, uma ameaça e um coração a menos.
## O jogador não volta pela estrada (caminhar de novo o mesmo trecho só irrita);
## quem estava montado cai da mula, que se assusta e corre para longe.
func _on_assalto(_site: int) -> void:
	if not dangers_on or state != State.PLAYING or _fainting:
		return
	if montaria != null and montaria.ridden():
		montaria.dismount()
		var pp := player.global_position
		var k := world.nearest_trail_index(pp)
		var back := k
		while back > 0 and world.trail_cum[k] - world.trail_cum[back] < 30.0:
			back -= 1
		var mp := world.trail[back]
		montaria.place(Vector3(mp.x, world.height_at(mp.x, mp.z), mp.z), world.trail_direction(back))
	player.set_crouching(false)
	perigos.calm_down()
	if not bool(_get_flag("ferido_salteador")):
		_set_flag("ferido_salteador", true)
		ui.show_toast("Salteadores do Corvo! \"Some daqui, que essa estrada tem dono.\"
Perto deles, passe agachado [C] ou dê a volta longe da estrada. Montado, eles te veem de longe.", 8.0)
	else:
		ui.show_toast("Os salteadores te derrubaram de novo! \"Da próxima vez não tem conversa.\"", 3.5)
	_hurt(1, "salteador")


func _update_dangers(delta: float) -> void:
	_invuln = maxf(_invuln - delta, 0.0)
	_since_hurt += delta
	if _poison_t > 0.0:
		_poison_t = maxf(_poison_t - delta, 0.0)
		player.speed_mult = 0.6
		ui.set_poison((0.1 + 0.05 * sin(Time.get_ticks_msec() * 0.004)) * minf(_poison_t / 4.0, 1.0))
	else:
		player.speed_mult = 1.0
		ui.set_poison(0.0)
	# Vida volta devagar; no rancho de pouso volta depressa.
	if vida < VIDA_MAX and _since_hurt > 15.0:
		var fast := false
		for r in ranchos:
			if r.global_position.distance_to(player.global_position) < 18.0:
				fast = true
		_regen_t += delta
		if _regen_t > (4.0 if fast else 45.0):
			_regen_t = 0.0
			vida += 1
			ui.set_vida(vida, VIDA_MAX)
	else:
		_regen_t = 0.0
	perigos.enabled = dangers_on and state == State.PLAYING and not _fainting
	# Atravessou o vau do Iapó rumo ao norte: começa a terra do bando.
	if state == State.PLAYING and not bool(_get_flag("dica_salteadores")) and dangers_on:
		var ppos := player.global_position
		if ppos.z < world.stream_z - 15.0 and ppos.z > world.stream_z - 200.0 and world.trail_dist_at(ppos.x, ppos.z) < 12.0:
			_set_flag("dica_salteadores", true)
			ui.show_toast("Você atravessou o Iapó. Daqui para a frente, o Caminho é terra do bando do Corvo:
salteadores vigiam a beira da estrada. Ande agachado [C] perto deles, ou dê a volta.", 8.0)
	for v in perigos.vigias:
		var si := int(v["site"])
		perigos.set_vigia_active(si, stage[si] == 0 or (_escort and not _escort_done and v.has("road")))
	ui.set_detect(perigos.detect if state == State.PLAYING else 0.0)


## Observar bichos (aves, cobra, casa de marimbondo) para o caderno de campo.
func _update_observation(delta: float, cam: Vector3, fwd: Vector3) -> Dictionary:
	var known := _caderno()
	var cands: Array[Dictionary] = []
	for o in fauna.observables():
		cands.append(o)
	for c in perigos.cobras:
		cands.append({"kind": "jararaca", "pos": (c["n"] as Node3D).global_position + Vector3(0, 0.1, 0)})
	for w in perigos.ninhos:
		cands.append({"kind": "marimbondo", "pos": w["nest"]})
	for o in perigos.oncas:
		cands.append({"kind": "onca", "pos": (o["n"] as Node3D).global_position + Vector3(0, 0.6, 0)})
	var best := ""
	var best_d := INF
	for o in cands:
		var kind: String = o["kind"]
		if known.has(kind):
			continue
		var to: Vector3 = o["pos"] - cam
		var d := to.length()
		var max_d := 12.0 if kind == "jararaca" else (25.0 if kind == "marimbondo" else (35.0 if kind == "onca" else 55.0))
		if d > max_d or d < 0.5:
			continue
		var ang := clampf(0.9 / d, 0.03, 0.25)   # quanto mais longe, mais preciso o olhar
		var tol := ang * ang * 0.5
		if 1.0 - fwd.dot(to / d) < tol and d < best_d:
			best = kind
			best_d = d
	if best == "":
		_obs_t = maxf(_obs_t - delta * 2.0, 0.0)
		if _obs_t <= 0.0:
			_obs_kind = ""
		return {}
	if best != _obs_kind:
		_obs_kind = best
		_obs_t = 0.0
	_obs_t += delta
	var nome: String = CADERNO[best][0]
	if _obs_t >= OBS_TIME:
		_obs_t = 0.0
		_obs_kind = ""
		var list := _caderno()
		list.append(best)
		_set_flag("caderno", list)
		_play(_chime)
		var msg := "Caderno de campo: %s  (%d/%d)\n%s" % [nome, list.size(), CADERNO.size(), CADERNO[best][1]]
		if list.size() == CADERNO.size():
			msg += "\nCaderno completo! Conquista: Naturalista 🪶"
		ui.show_toast(msg, 9.0)
		return {}
	return {"label": nome, "progress": _obs_t / OBS_TIME}


func _caderno() -> Array:
	var c: Variant = _flags.get("caderno", [])
	return (c as Array).duplicate() if c is Array else []


func _caderno_text() -> String:
	var list := _caderno()
	var names := PackedStringArray()
	for k: String in CADERNO:
		names.append(str(CADERNO[k][0]) if list.has(k) else "?")
	return "Meu caderno de campo (%d/%d):  %s      Olhe fixo para um bicho para anotá-lo." % [list.size(), CADERNO.size(), "  ·  ".join(names)]


func _build_start_sign() -> void:
	# As placas do "Caminho de Viamão" só existem na fase que tem esse prop.
	# (Se o `fases.json` não carregar, o jogo segue como estava.)
	if _fase_carregada() and not _fase.tem_prop("placas"):
		return
	_trail_sign(2, "Caminho de Viamão\n↓ Viamão     Sorocaba ↑", 1.0)
	_trail_sign(world.trail.size() - 8, "Caminho de Viamão\nRumo a Itararé e Sorocaba ↑", -1.0)


## Peças grandes do cenário: a ponte velha sobre o riacho, a gruta no barranco
## e a placa de setas no começo do caminho.
func _build_paisagem() -> void:
	_ponte_no_vau()
	_gruta_no_barranco()
	_placa_de_setas()


## A correnteza do riacho num ponto x (mesma conta do Enchente).
func _correnteza(x: float) -> float:
	return 14.0 * 0.025 * cos(x * 0.025) + 4.0 * 0.07 * cos(x * 0.07 + 1.0)


## Onde o leito do riacho passa nesse x.
func _leito(x: float) -> float:
	return world.stream_z + sin(x * 0.025) * 14.0 + sin(x * 0.07 + 1.0) * 4.0


## Ponte velha de tábuas sobre o riacho, ao lado do vau. É cenário: a travessia
## continua pelo vau, e na cheia a ponte some debaixo d'água.
func _ponte_no_vau() -> void:
	var m := Modelos.criar("cenario/ponte")
	if m == null:
		return
	var k := _trail_index_at(maxf(_stream_cum, 0.0))
	var p := world.trail[k]
	# A ponte atravessa o riacho: fica de perpendicular ao leito.
	var dir := Vector3(-_correnteza(p.x), 0.0, 1.0).normalized()
	var meio := p + Vector3(dir.x, 0.0, dir.z) * 0.0 + Vector3(6.0, 0.0, 0.0)
	var a := meio - dir * 4.2
	var b := meio + dir * 4.2
	var h := (world.height_at(a.x, a.z) + world.height_at(b.x, b.z)) * 0.5
	add_child(m)
	m.global_position = Vector3(meio.x, h - 0.9, meio.z)
	m.basis = Basis.looking_at(dir, Vector3.UP)


## Gruta no barranco, com o sol pintado na pedra: a marca que dá para ver de longe.
func _gruta_no_barranco() -> void:
	var m := Modelos.criar("cenario/gruta")
	if m == null:
		return
	var k := _trail_index_at(maxf(_stream_cum, 0.0))
	var p := world.trail[k]
	# Longe do leito do riacho: a gruta fica no barranco, em terra seca.
	var x := p.x + 20.0
	var sc := _leito(x)
	var alto := -1.0e9
	var z_gruta := sc
	for dz: float in [-26.0, 26.0]:
		var zz: float = sc + dz
		var hh := world.height_at(x, zz)
		if hh > alto:
			alto = hh
			z_gruta = zz
	var pos := Vector3(x, alto - 0.2, z_gruta)
	add_child(m)
	m.global_position = pos
	# A boca da gruta olha para o caminho.
	m.basis = Basis.looking_at(Vector3(p.x - pos.x, 0.0, p.z - pos.z), Vector3.UP)


## Placa de setas no começo do caminho: as duas setas apontam para o norte e o sul.
func _placa_de_setas() -> void:
	var m := Modelos.criar("cenario/placa_seta")
	if m == null:
		return
	var k := _trail_index_at(24.0)
	var p := world.trail[k]
	var dir := world.trail_direction(k)
	var side := Vector3(-dir.z, 0.0, dir.x)
	var pos := p + side * 4.6 + dir * 2.0
	pos.y = world.height_at(pos.x, pos.z)
	add_child(m)
	m.global_position = pos
	m.basis = Basis(Vector3.UP, PI * 0.5)


## Ranchos de pouso ao longo do caminho (posições escolhidas no WorldGen).
func _build_pousos() -> void:
	for i in world.pouso_points.size():
		var r := Rancho.new()
		r.name = "Rancho%d" % (i + 1)
		add_child(r)
		r.global_position = world.pouso_points[i]
		r.basis = Basis.looking_at(world.pouso_facing[i], Vector3.UP)
		r.build(world.pouso_names[i], 300 + i * 11)
		ranchos.append(r)


var placas: Array[Node3D] = []


## Placa de madeira na beira da trilha, de frente para quem vem do sul.
func _trail_sign(k: int, text: String, side_sign: float) -> void:
	var p := world.trail[k]
	var dir := world.trail_direction(k)
	var side := Vector3(-dir.z, 0, dir.x) * side_sign
	var pos := p + side * 3.2 + dir * 3.0
	pos.y = world.height_at(pos.x, pos.z)
	# Modelo do Blender (art/modelos/cenario/placa_trilha), se existir; senão, por código.
	var mi: Node3D = Modelos.criar("cenario/placa_trilha")
	if mi == null:
		var buf := MeshBuf.new()
		buf.box(Vector3(0, 0.9, 0), Vector3(0.07, 0.9, 0.07), Basis())
		buf.box(Vector3(0, 1.6, 0), Vector3(0.85, 0.28, 0.04), Basis())
		var m := MeshInstance3D.new()
		m.mesh = buf.to_mesh(_mats["wood"])
		mi = m
	add_child(mi)
	placas.append(mi)
	mi.global_position = pos
	mi.basis = Basis.looking_at(-dir, Vector3.UP)
	var label := Label3D.new()
	label.text = text
	label.font_size = 40
	label.modulate = Color(0.12, 0.07, 0.03)
	label.outline_size = 0
	label.pixel_size = 0.0045
	label.position = Vector3(0, 1.6, -0.1)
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
		ch.hint_sparkle.connect(func(_c: Challenge) -> void:
			if state == State.PLAYING:
				ui.show_toast("Você já procura faz tempo... Repare: alguma coisa reflete a luz ali perto.", 5.0))
		challenges.append(ch)
	day.sky_mat.set_shader_parameter("cross_dir", Challenge.CROSS_DIR.normalized())
	# O player de som sobrevive ao salto (o mundo é refeito no lugar): só
	# nasce um se ainda não existe.
	if _sfx == null or not is_instance_valid(_sfx):
		_sfx = AudioStreamPlayer.new()
		_sfx.volume_db = -4.0
		add_child(_sfx)
	_chime = Ambience.make_chime()
	_fanfare = Ambience.make_fanfare()


# ================================================================ pistas

## Índice do ponto da trilha a `cum` metros do começo.
func _trail_index_at(cum: float) -> int:
	var lo := 0
	var hi := world.trail_cum.size() - 1
	while lo < hi:
		var mid := (lo + hi) / 2
		if world.trail_cum[mid] < cum:
			lo = mid + 1
		else:
			hi = mid
	return lo


func _place_fita(pos: Vector3, into: Vector3) -> Node3D:
	var fita := Props.fita()
	add_child(fita)
	fita.global_position = pos
	into.y = 0.0
	fita.rotation.y = atan2(into.x, into.z)
	_fitas.append(fita)
	return fita


## Lado da trilha (+1 = leste/nascente, -1 = oeste/poente) de um ponto fora dela.
func _side_of(p: Vector3, trail_pt: Vector3) -> int:
	return 1 if p.x > trail_pt.x else -1


## Trecho entre marcos onde fica a fita do acampamento i, e de que lado.
func _gate_key(i: int) -> Vector2i:
	return Vector2i(int(_gate_cum[i] / MARCO_STEP), _side_of(sites[i].global_position, world.site_access[i]))


func _build_clues() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _semente + 77
	var best_d := INF
	for k in world.trail.size():
		var dd := absf(world.trail[k].z - world.stream_z)
		if dd < best_d:
			best_d = dd
			_stream_cum = world.trail_cum[k]
	# Fitas verdadeiras, na entrada de cada picada.
	var real_keys: Array[Vector2i] = []
	for i in sites.size():
		var g := world.site_gate[i]
		_gate_cum.append(world.trail_cum[world.nearest_trail_index(g)])
		_place_fita(g, sites[i].global_position - g)
		real_keys.append(_gate_key(i))
	# Marcos de pedra numerados, do lado direito de quem segue viagem.
	var n := 1
	while n * MARCO_STEP < world.trail_length() - 20.0:
		var k := _trail_index_at(n * MARCO_STEP)
		var placed := false
		for shift in [0, 3, -3, 6, -6, 10, -10]:
			var kk := clampi(k + int(shift), 0, world.trail.size() - 1)
			var dir := world.trail_direction(kk)
			var pos := world.trail[kk] + Vector3(-dir.z, 0.0, dir.x) * 4.2
			pos.y = world.height_at(pos.x, pos.z)
			var near_gate := false
			for g in world.site_gate:
				if Vector2(g.x - pos.x, g.z - pos.z).length() < 4.0:
					near_gate = true
			if pos.y < world.water_level + 0.15 or near_gate:
				continue
			var m := Props.marco_trilha(n)
			m.name = "Marco%02d" % n
			add_child(m)
			m.global_position = pos
			m.rotation.y = atan2(-dir.x, -dir.z)
			marcos.append(m)
			placed = true
			break
		if not placed:
			push_warning("marco %d sem lugar seco" % n)
		n += 1
	# Fitas falsas do Corvo: iguais às verdadeiras, mas sem picada. Nunca no
	# mesmo trecho e lado de uma fita verdadeira, para a pista do diário decidir.
	var tries := 0
	var decoy_cum: Array[float] = []
	while decoys.size() < DECOYS and tries < 400:
		tries += 1
		var cum := rng.randf_range(60.0, world.trail_length() - 60.0)
		var side := 1 if rng.randf() < 0.5 else -1
		var key := Vector2i(int(cum / MARCO_STEP), side)
		if key in real_keys:
			continue
		var ok := true
		for gc in _gate_cum:
			if absf(gc - cum) < 45.0:
				ok = false
		for dc in decoy_cum:
			if absf(dc - cum) < 60.0:
				ok = false
		if not ok:
			continue
		var k := _trail_index_at(cum)
		var tp := world.trail[k]
		var dir := world.trail_direction(k)
		var east := Vector3(-dir.z, 0.0, dir.x)
		if east.x < 0.0:
			east = -east
		var pos := tp + east * 3.4 * side
		pos.y = world.height_at(pos.x, pos.z)
		if pos.y < world.water_level + 0.15:
			continue
		_place_fita(pos, east * side)
		decoys.append(pos)
		decoy_cum.append(cum)
		# Rastro falso: duas ou três marcas mato adentro, que não levam a nada.
		var into := east * side
		into = into.rotated(Vector3.UP, rng.randf_range(-0.6, 0.6))
		var p := pos
		for m in rng.randi_range(2, 3):
			p += into * rng.randf_range(10.0, 14.0)
			into = into.rotated(Vector3.UP, rng.randf_range(-0.4, 0.4))
			_place_marca(p, into, decoys.size() * 7 + m)
	# Rastro verdadeiro: marcas de facão ao longo da linha do esconderijo.
	for i in sites.size():
		var path := world.site_path[i]
		var walked := 0.0
		var step := clampf((_path_len(i) - 18.0) / 4.0, 7.0, 12.0)
		var next_at := step * 0.8
		var n_m := 0
		for k in range(1, path.size()):
			walked += path[k].distance_to(path[k - 1])
			if walked >= next_at and path[k].distance_to(sites[i].global_position) > 12.0:
				var fwd := path[mini(k + 1, path.size() - 1)] - path[k - 1]
				fwd.y = 0.0
				var off := Vector3(-fwd.z, 0, fwd.x).normalized() * (1.1 if n_m % 2 == 0 else -1.1)
				_place_marca(path[k] + off, fwd, i * 31 + n_m)
				n_m += 1
				next_at = walked + step
		marcas_por_pouso.append(n_m)


var marcas: Array[Node3D] = []
var marcas_por_pouso: Array[int] = []


func _place_marca(p: Vector3, facing: Vector3, seed_value: int) -> void:
	if not world.in_bounds(p.x, p.z, 20.0):
		return
	var m := Props.marca_facao(seed_value)
	add_child(m)
	m.global_position = Vector3(p.x, world.height_at(p.x, p.z), p.z)
	facing.y = 0.0
	if facing.length() > 0.01:
		m.rotation.y = atan2(-facing.x, -facing.z)
	marcas.append(m)


## O acampamento i já tem pista: o 1º pela carta, os outros pela página anterior.
func _clue_known(i: int) -> bool:
	if i == 0:
		return bool(_get_flag("carta_lida"))
	return stage[i - 1] >= 3


## Próximo acampamento ainda não visitado cuja pista o jogador já tem.
func _next_clue() -> int:
	for i in sites.size():
		if stage[i] == 0 and _clue_known(i):
			return i
	return -1


func _path_len(i: int) -> float:
	var path := world.site_path[i]
	var total := 0.0
	for k in range(1, path.size()):
		total += path[k].distance_to(path[k - 1])
	return total + 6.0


func _clue_parts(i: int) -> Dictionary:
	var key := _gate_key(i)
	var a := key.x
	var trecho := "entre o começo da trilha e o marco 1"
	if a >= marcos.size():
		trecho = "depois do marco %d" % a
	elif a > 0:
		trecho = "entre o marco %d e o marco %d" % [a, a + 1]
	var vau := ""
	if _stream_cum > 0.0:
		vau = "antes do vau do Iapó" if _gate_cum[i] < _stream_cum else "depois do vau do Iapó"
	var to := sites[i].global_position - world.site_gate[i]
	var rumo := _rumo(atan2(to.x, -to.z))
	return {
		"a": a, "trecho": trecho, "vau": vau,
		"lado": "nascente (leste)" if key.y > 0 else "poente (oeste)",
		"lado_curto": "leste (L)" if key.y > 0 else "oeste (O)",
		"lado_prosa": "nascente" if key.y > 0 else "poente",
		"rumo": rumo[0], "rumo_curto": rumo[1],
		"passos": maxi(int(round(_path_len(i) / 0.75 / 10.0)) * 10, 30),
	}


## Rumo da bússola (0 = norte, sentido horário): [por extenso, sigla].
func _rumo(bearing: float) -> Array:
	var nomes := [["norte", "N"], ["nordeste", "NE"], ["leste", "L"], ["sudeste", "SE"], ["sul", "S"], ["sudoeste", "SO"], ["oeste", "O"], ["noroeste", "NO"]]
	var k := int(round(fposmod(rad_to_deg(bearing), 360.0) / 45.0)) % 8
	return nomes[k]


## Como a pista diz o rumo: pela bússola (tocas 1–5), pelo sol (6–9, depois de o
## jogador aprender a se orientar pelo Sol na toca 5) e pelo Cruzeiro do Sul (10,
## depois de aprender a achar o sul pelas estrelas na toca 9).
const RUMO_SOL_DESDE := 5
const RUMO_ESTRELA_DESDE := 9


func _clue_mode(i: int) -> String:
	if i >= RUMO_ESTRELA_DESDE:
		return "estrela"
	if i >= RUMO_SOL_DESDE:
		return "sol"
	return "bussola"


## Onde fica uma referência em relação a quem anda no rumo dado.
func _relativo(ref_bearing: float, rumo_bearing: float) -> String:
	var rel := fposmod(rad_to_deg(ref_bearing - rumo_bearing), 360.0)
	var k := int(round(rel / 45.0)) % 8
	return ["bem à sua frente", "à frente, do lado direito", "do seu lado direito", "atrás de você, do lado direito",
		"bem às suas costas", "atrás de você, do lado esquerdo", "do seu lado esquerdo", "à frente, do lado esquerdo"][k]


## O rumo mata adentro dito pelo céu, como um tropeiro diria.
func _rumo_ceu(i: int) -> String:
	var to := sites[i].global_position - world.site_gate[i]
	var b := atan2(to.x, -to.z)
	if _clue_mode(i) == "estrela":
		return "de noite, ache o Cruzeiro do Sul e ande com ele %s" % _relativo(PI, b)
	var nasc := _relativo(PI * 0.5, b)
	return "ande com o sol do meio-dia %s (o sol nasce %s)" % [_relativo(0.0, b), nasc]


## A pista por extenso, como o Joaquim escreveria.
func _clue_long(i: int) -> String:
	if i < 0 or i >= sites.size():
		return ""
	var p := _clue_parts(i)
	var onde := str(p["trecho"])
	if str(p["vau"]) != "":
		onde += ", " + str(p["vau"])
	var rumo := "rumo ao %s" % p["rumo"]
	match _clue_mode(i):
		"sol":
			rumo = "sem olhar a bússola, que o Corvo anda de olho nela: %s" % _rumo_ceu(i)
		"estrela":
			rumo = "%s, como te ensinei" % _rumo_ceu(i)
	return "A entrada do próximo esconderijo fica %s, do lado do %s: uma fita vermelha na beira da trilha. Dali, entre na mata %s, uns %d passos, seguindo as marcas de facão nos mourões." % [onde, p["lado"], rumo, p["passos"]]


## A pista no painel do HUD: uma linha só, com a origem entre parênteses e o
## verbo primeiro — o formato da nota do KRZ (roteiro §6.3).
func _clue_lines(i: int) -> Array[String]:
	var p := _clue_parts(i)
	var onde := str(p["trecho"])
	if str(p["vau"]) != "":
		onde += ", " + str(p["vau"])
	var rumo := ""
	if _clue_mode(i) == "bussola" or (_search_for == i and _search_t > 300.0):
		# A bússola, e também quando o jogador já está há muito tempo procurando.
		rumo = "rumo ao %s (%s)" % [p["rumo"], p["rumo_curto"]]
	else:
		match _clue_mode(i):
			"sol":
				rumo = "%s (sem olhar a bússola)" % _rumo_curto(i)
			"estrela":
				rumo = _rumo_curto(i)
	return ["(%s) Procure a fita vermelha %s, do lado do %s; entre na mata %s, uns %d passos, e siga as marcas de facão." % [_fonte_pista(i), onde, p["lado"], rumo, p["passos"]]]


## De onde veio a pista (a fonte entre parênteses, como no diário).
func _fonte_pista(i: int) -> String:
	if i <= 0:
		return "Da carta do Joaquim"
	return "Da página %d do Joaquim" % i


## O rumo pelo céu, curto, para a linha do HUD.
func _rumo_curto(i: int) -> String:
	var to := sites[i].global_position - world.site_gate[i]
	var b := atan2(to.x, -to.z)
	if _clue_mode(i) == "estrela":
		return "de noite, com o Cruzeiro do Sul %s" % _relativo(PI, b)
	return "com o sol do meio-dia %s" % _relativo(0.0, b)


## Esconderijo não achado: só brasa, nada visível de longe. Achado: o fogo
## acende e a fumaça alta sobe (serve de referência para voltar).
func _update_plumes() -> void:
	for i in sites.size():
		var c := sites[i].get_node_or_null("Coluna") as GPUParticles3D
		if c:
			c.emitting = stage[i] >= 1
		if sites[i].lit != (stage[i] >= 1):
			sites[i].set_found(stage[i] >= 1)


## Conta o tempo de busca do esconderijo atual (as notícias ficam mais certeiras)
## e avisa quem chega na beira do Iapó cheio.
func _update_search(delta: float, flood_block: bool) -> void:
	if state != State.PLAYING:
		return
	var k := _next_clue()
	if k != _search_for:
		_search_for = k
		_search_t = 0.0
		_search_hint_given = false
	elif k >= 0:
		_search_t += delta
		if _search_t > 600.0 and not _search_hint_given:
			_search_hint_given = true
			ui.show_toast("Releia a pista do diário [Tab]: conte os marcos de pedra,\nache a fita do lado certo e siga as marcas de facão.\nOs tropeiros da trilha também sabem das coisas.", 8.0)
	_flood_warn_t -= delta
	if flood_block and _flood_warn_t <= 0.0 and enchente.player_dist() < 22.0:
		_flood_warn_t = 12.0
		ui.show_toast("A correnteza do Iapó não deixa passar.\nEspere a água baixar no pouso de Santana do Iapó.", 5.0)


## Notícias dos tropeiros. Quanto mais tempo o jogador procura o esconderijo
## da pista atual, mais certeira fica a notícia (ninguém fica perdido).
func _rumor() -> String:
	if enchente != null and enchente.flooding():
		var cheia := [
			"O Iapó encheu de madrugada. Já são três tropas esperando aqui.",
			"Com o rio assim, nem a madrinha atravessa. É esperar baixar.",
			"Toda cheia é isso: junta tropeiro de tudo quanto é lado em Santana.",
			"Já vi o Iapó levar mula com carga e tudo. Respeite o rio, vivente.",
		]
		if randf() < 0.6:
			return cheia[randi() % cheia.size()]
	var k := _next_clue()
	if k >= 0:
		var p := _clue_parts(k)
		var r := randf()
		if _search_t > 420.0 and r < 0.8:
			var mk := clampi(int(p["a"]), 1, maxi(marcos.size(), 1))
			return "Vi o rastro do bando: entraram na mata perto do marco %d, do lado do %s, rumo ao %s." % [mk, p["lado_prosa"], p["rumo"]]
		if _search_t > 180.0 and r < 0.6:
			return "Ouvi gente no mato do lado do %s, depois do marco %d. Não era tropeiro, não." % [p["lado_prosa"], maxi(int(p["a"]), 1)]
		if r < 0.35:
			return "Vi uns homens entrarem na mata do lado do %s. Gente do Corvo, aposto." % p["lado_prosa"]
	var fala := _fala_progresso()
	if fala != "" and randf() < 0.35:
		return fala
	return RUMORES[randi() % RUMORES.size()]


## O que os tropeiros comentam sobre o jogador: muda conforme ele acha as tocas.
func _fala_progresso() -> String:
	var achadas := 0
	for s in stage:
		if s >= 1:
			achadas += 1
	var falas: Array = []
	if achadas >= sites.size():
		falas = ["Então foi você que trouxe o velho Joaquim de volta! Santana inteira fala disso.",
			"O Joaquim contou tudo no pouso. Bebi um mate em sua homenagem, vivente."]
	elif achadas >= 7:
		falas = ["O Corvo anda perguntando por você, vivente. Cuidado à noite.",
			"Dizem que o bando trocou de toca duas vezes numa noite só. Estão com medo de você.",
			"Um moço do bando, novinho, passou aqui pedindo água. Perguntou se o velho ainda tinha amigos."]
	elif achadas >= 4:
		falas = ["Andam dizendo que o Corvo está nervoso: alguém está achando as tocas dele.",
			"Um homem de poncho preto perguntou por você no pouso. Não disse o nome, nem precisava.",
			"Você que é o aprendiz do Joaquim? O velho sempre dizia que você tinha olho bom."]
	elif achadas >= 1:
		falas = ["Você é quem anda atrás do velho Joaquim? Tem coragem, hein.",
			"Se precisar de pouso, Santana do Iapó tem lugar pra você. Todo mundo quer o Joaquim de volta."]
	if falas.is_empty():
		return ""
	return str(falas[randi() % falas.size()])


# ================================================================ história

func _setup_voice() -> void:
	if not ProjectSettings.get_setting("audio/general/text_to_speech", false):
		return
	var voices := DisplayServer.tts_get_voices_for_language("pt")
	if voices.size() > 0:
		_tts_voice = voices[0]


func _say(text: String) -> void:
	if not _voice or _tts_voice == "" or _args.has("shot") or _args.has("selftest") or _args.has("notts"):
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
	_update_plumes()
	_save_progress()
	var c := _camp(i)
	var ch := _challenge_spec(i)
	ui.show_story("Esconderijo %d de %d" % [i + 1, sites.size()], str(c.get("title", "")), str(c.get("narration", "")),
		"Desafio: " + str(ch.get("title", "")), str(ch.get("instruction", "")), "Vamos lá   [E]")
	_story_kind = "camp"
	_set_state(State.NARRATION)
	_say(str(c.get("narration", "")) + " " + str(ch.get("instruction", "")))


## A carta do Joaquim, no começo de um jogo novo: traz a pista do 1º pouso.
func _show_letter() -> void:
	var carta := historia.get("carta", {}) as Dictionary
	var text := str(carta.get("texto", "{pista}")).replace("{pista}", _clue_long(0))
	ui.show_story("Carta", str(carta.get("titulo", "Uma carta")), text, "", "", "Pegar a trilha   [E]")
	_story_kind = "carta"
	_set_state(State.NARRATION)
	_say(text)


## Página do diário achada no pouso i: conta a história e
## traz a pista do pouso seguinte.
func _show_page(i: int) -> void:
	var d := _camp(i).get("diario", {}) as Dictionary
	var text := str(d.get("texto", "{pista}")).replace("{pista}", _clue_long(i + 1))
	ui.show_story("Página %d do Joaquim" % (i + 1), str(d.get("titulo", "Uma página do Joaquim")), text, "", "", "Guardar a página   [E]")
	_story_kind = "page"
	_set_state(State.NARRATION)
	_say(text)


func _close_story() -> void:
	if state != State.NARRATION:
		return
	_stop_voice()
	var kind := _story_kind
	_story_kind = ""
	_set_state(State.PLAYING)
	if kind == "carta":
		_set_flag("carta_lida", true)
		ui.show_toast("Siga a trilha para o norte e conte os marcos de pedra.\nA pista fica no canto da tela e na aba Pistas do diário [Tab].", 6.0)
		return
	if kind == "page":
		_check_ending()
		return
	if kind == "bilhete":
		return
	if kind == "resgate":
		_start_escort(true)
		return
	if _current >= 0 and challenges[_current].type == "sort_images" and _missing_before(_current) == 0:
		_open_sorter()
		return
	if _current >= 0 and not _sparkle_hint_shown:
		var t := challenges[_current]
		for tg in t.targets:
			if tg["kind"] != "gaze":
				_sparkle_hint_shown = true
				ui.show_toast("Procure com atenção em volta da toca. Chegue perto, olhe e aperte [E].", 5.0)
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
	# Sem obras (pedido do usuário, 04/12/2026): vencer o desafio já entrega a página do
	# diário que o Joaquim escondeu na toca, com a pista da toca seguinte.
	stage[i] = 3
	collected[i] = true
	if i < sites.size() - 1 and c.has("diario"):
		_pending_page = i
	_save_progress()
	var next := "Você achou a página do diário que o Joaquim escondeu aqui: ela diz onde fica a próxima toca."
	if bool(r.get("certificate_unlock", false)):
		next = ""
	if i == MULE_CAMP and montaria == null:
		next = "Os tropeiros de Santana do Iapó mandaram uma mula para a busca. " + next
	# A página educativa não é despejada aqui: fica guardada no diário [Tab].
	var aviso := {}
	if page.has("title"):
		aviso = {"title": str(page["title"]), "text": "Página nova no diário: leia quando quiser [Tab]."}
	ui.show_reward(str(b.get("icon", "🏅")), str(b.get("title", "")), str(c.get("completion_text", "")), aviso, next)
	_set_state(State.REWARD)
	_say(str(c.get("completion_text", "")))


func _close_reward() -> void:
	if state != State.REWARD:
		return
	_stop_voice()
	_set_state(State.PLAYING)
	if _reward_index == MULE_CAMP and montaria == null:
		_present_mule()
	if _pending_page >= 0:
		var pi := _pending_page
		_pending_page = -1
		_show_page(pi)
		return
	_check_ending()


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
	out.append("🪶" if _caderno().size() >= CADERNO.size() else "")
	return out


func _missing_before(i: int) -> int:
	var n := 0
	for k in sites.size():
		if k != i and stage[k] < 3:
			n += 1
	return n


func _open_sorter() -> void:
	# Só as imagens, sem os títulos: é a memória da viagem que conta.
	var titles: Array = []
	var vazias: Array = []
	for k in sites.size():
		titles.append(str(_camp(k).get("title", "")))
		vazias.append(null)
	ui.open_sorter(vazias, titles)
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
	vida = VIDA_MAX
	_poison_t = 0.0
	ui.set_vida(vida, VIDA_MAX)
	await get_tree().create_timer(0.6).timeout
	var tw2 := create_tween()
	tw2.tween_property(ui.fade, "color:a", 0.0, 1.2)
	ui.show_toast("Você descansou junto ao fogo..." + (" A noite chegou." if need == "night" else " O Sol voltou."), 3.5)
	if state == State.PLAYING:
		player.enabled = true


## Fitas (verdadeiras e falsas) balançando ao vento.
func _update_clues() -> void:
	var t := Time.get_ticks_msec() * 0.001
	for k in _fitas.size():
		var rib := _fitas[k].get_node_or_null("Fita") as Node3D
		if rib:
			rib.rotation = Vector3(sin(t * 2.3 + k) * 0.25, sin(t * 1.7 + k * 2.0) * 0.5, 0.0)


## A bússola aponta o destino e a distância em léguas (roteiro §6.2).
const LEGUAS_A_JAGUARIAIVA := 9.0


func _atualizar_bussola() -> void:
	var ri := -1
	for i in world.pouso_names.size():
		if world.pouso_names[i].contains("Jaguariaíva"):
			ri = i
			break
	if ri < 0 or world.trail_cum.size() < 2:
		ui.compass.destino = ""
		return
	# A distância é contada pela trilha, de Viamão até Jaguariaíva: nove léguas.
	var destino_cum := world.pouso_cum[ri]
	var unidade := maxf(destino_cum / LEGUAS_A_JAGUARIAIVA, 1.0)
	var aqui := world.trail_cum[world.nearest_trail_index(player.global_position)]
	var faltam := int(round(absf(destino_cum - aqui) / unidade))
	if faltam <= 0:
		ui.compass.destino = "Jaguariaíva — chegando"
	else:
		ui.compass.destino = "Jaguariaíva — %d %s" % [faltam, "légua" if faltam == 1 else "léguas"]


func _update_objective() -> void:
	if state == State.LOADING:
		ui.set_objective("", [])
		return
	if _escort and not _escort_done:
		var goal := _escort_rancho()
		var dist := int(goal.global_position.distance_to(player.global_position)) if goal else 0
		ui.set_objective("", ["(Da toca do Corvo) Leve o Joaquim até o Pouso de Jaguariaíva, de volta pela estrada (~%d m)." % dist,
			"Salteadores na beira da estrada: passe agachado [C]. Não deixe o Joaquim para trás."] as Array[String])
		return
	if _preso_na_cheia() and not (_current >= 0 and _current < sites.size() and stage[_current] == 1):
		var lines: Array[String] = ["(Do Pouso de Santana do Iapó) Espere a cheia baixar.", "☐  Durma no Pouso de Santana do Iapó (na porta da casa) para a água baixar"]
		ui.set_objective("", lines)
		return
	if _current < 0 or _current >= sites.size() or stage[_current] >= 3:
		var k := _next_clue()
		if k >= 0:
			ui.set_objective("", _clue_lines(k))
		else:
			ui.set_objective("", [])
		return
	var i := _current
	var ch := challenges[i]
	if stage[i] == 2:
		ui.set_objective("", [] as Array[String])
		return
	var spec := _challenge_spec(i)
	var lines := ch.checklist()
	if ch.type == "sort_images":
		var miss := _missing_before(i)
		lines = ["☐  Organize as tocas na ordem da viagem (junto ao fogo)"] as Array[String]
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
		"dormir":
			if _preso_na_cheia() and _dormir_em == _rancho_iapo():
				return "[E]  Dormir no pouso: de manhã a água deve baixar"
			return "[E]  Dormir no pouso até o dia raiar"
		"fire":
			return "[E]  Descansar junto ao fogo até anoitecer" if _rest_need == "night" else "[E]  Descansar junto ao fogo até o Sol voltar"
		"sort":
			var i := _focus.index
			match stage[i]:
				1:
					if challenges[i].type == "sort_images":
						var miss := _missing_before(i)
						return "[E]  Organizar as tocas na ordem da viagem" if miss == 0 else "Ainda faltam %d tocas antes desta" % miss
					return ""
	return ""


# ================================================================ jogo

func _setup_input() -> void:
	var map := {
		"move_forward": [KEY_W, KEY_UP], "move_back": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"jump": [KEY_SPACE], "sprint": [KEY_SHIFT], "interact": [KEY_E],
		"journal": [KEY_TAB, KEY_J], "lantern": [KEY_F], "pause": [KEY_ESCAPE],
		"whistle": [KEY_R], "crouch": [KEY_C, KEY_CTRL],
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
	if not bool(_get_flag("carta_lida")):
		_show_letter()
		return
	ui.show_toast("De volta à trilha. %d de %d páginas do diário recuperadas." % [collected.count(true), obras.size()], 4.0)


## A abertura: a folha de rota é a primeira coisa que o jogador lê. O clique no
## título acende a folha; da folha em diante, o jogo começa.
func _abrir_folha() -> void:
	if state != State.TITLE:
		return
	if _folha_aberta:
		_start_game()
		return
	_folha_aberta = true
	ui.show_folha(historia.get("folha_rota", {}) as Dictionary)


func _restart() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	get_tree().reload_current_scene()


func _resume() -> void:
	_set_state(State.PLAYING)


## O jogador escolheu um nível de qualidade na pausa.
## "auto" deixa o jogo decidir (o renderizador manda; se o PC engasgar, baixa sozinho).
func _on_qualidade(nivel: String) -> void:
	_salvar_qualidade_escolhida(nivel)
	if nivel == "auto":
		_aplicar_qualidade(Qualidade.nivel_do_renderizador())
	else:
		_aplicar_qualidade(Qualidade.normalizar(nivel))
	ui.set_qualidade(nivel)
	_set_state(State.PLAYING)
	if _nivel != Qualidade.normalizar(nivel) and nivel != "auto":
		# Pediu mais do que o renderizador deste PC aguenta.
		ui.show_toast("Este PC está no OpenGL: a qualidade fica em %s." % _nivel, 5.0)
	else:
		ui.show_toast("Qualidade dos gráficos: %s." % _nivel, 4.0)


func _quit() -> void:
	_save_progress()
	get_tree().quit()


## F11 (ou Alt+Enter): tela cheia de verdade. Evita a tela piscando no Windows
## quando a janela do jogo é composta junto com as outras (notebook com NVIDIA).
func _alternar_tela_cheia() -> void:
	var cheia := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if cheia else DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	_set_flag("tela_cheia", not cheia)
	_save_progress()


func _input(event: InputEvent) -> void:
	# Durante o salto o mundo está sendo refeito: o jogador (e as coisas que
	# dependem dele) podem não existir por um instante.
	if player == null or not is_instance_valid(player):
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_F11 or (ke.keycode == KEY_ENTER and ke.alt_pressed):
			_alternar_tela_cheia()
			get_viewport().set_input_as_handled()
			return
	match state:
		State.TITLE:
			if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
				var mb := event as InputEventMouseButton
				if ui.restart_btn.visible and ui.restart_btn.get_global_rect().has_point(mb.position):
					return
				_abrir_folha()
				get_viewport().set_input_as_handled()
			elif event.is_action_pressed("interact"):
				_abrir_folha()
		State.PLAYING:
			if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			elif event.is_action_pressed("pause"):
				_set_state(State.PAUSED)
			elif event.is_action_pressed("journal"):
				ui.fill_journal(_dados_diario())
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
		"dormir":
			await _dormir(_dormir_em)
			return
		"sort":
			pass
		_:
			return
	var s := _focus
	var i := s.index
	if stage[i] == 1:
		if challenges[i].type == "sort_images" and _missing_before(i) == 0:
			_open_sorter()
		elif challenges[i].type == "sort_images":
			ui.show_toast("Encontre as outras tocas primeiro.", 3.0)
		else:
			ui.show_toast("Primeiro, complete o desafio: %s" % str(_challenge_spec(i).get("title", "")), 3.0)
		return
	_open_viewer(i, State.PLAYING)


func _open_viewer(i: int, return_to: State) -> void:
	_viewer_return = return_to
	_set_flag("lida_%d" % i, true)
	var r := _camp(i).get("reward", {}) as Dictionary
	var page := {}
	if stage[i] >= 2:
		page = (r.get("educational_page", r.get("story_unlock", {}))) as Dictionary
	# A página que dá a pista do esconderijo seguinte tem a tinta mais fresca.
	if i == _pagina_atual() and i < sites.size() - 1:
		page = page.duplicate()
		page["dica"] = "Tem mais pra descer aqui."
	var d := _camp(i).get("diario", {}) as Dictionary
	var texto := str(d.get("texto", str(_camp(i).get("completion_text", "")))).replace("{pista}", _clue_long(i + 1) if i + 1 < sites.size() else "")
	# A pintura da viagem é a ilustração da página; a legenda é o texto dela.
	var legenda := ""
	if i < obras.size():
		var o := obras[i] as Dictionary
		legenda = "%s\n%s" % [str(o.get("titulo", "")), str(o.get("texto", ""))]
	var tex: Texture2D = textures[i] if i < textures.size() else null
	ui.open_viewer(i, obras.size(), {"titulo": str(d.get("titulo", _camp(i).get("title", ""))), "texto": texto.strip_edges(), "legenda": legenda}, tex, page)
	_set_state(State.VIEWER)


func _close_viewer() -> void:
	if _viewer_return == State.JOURNAL:
		_set_state(State.JOURNAL)
		return
	if _pending_page >= 0:
		var pi := _pending_page
		_pending_page = -1
		_show_page(pi)
		return
	_check_ending()


## As direções que o Chico recebeu, na ordem em que chegaram (aba Pistas
## do diário): a carta primeiro, depois cada página do Joaquim.
func _pistas_lista() -> Array:
	var out: Array = []
	if bool(_get_flag("carta_lida")):
		out.append({"fonte": "Da carta do Joaquim", "texto": _clue_long(0)})
	for k in sites.size():
		if k < sites.size() - 1 and collected[k]:
			out.append({"fonte": "Da página %d do Joaquim" % (k + 1), "texto": _clue_long(k + 1)})
	return out


## O bordo do Chico: as anotações que ele vai escrevendo conforme a
## caminhada anda (roteiro §6.4).
func _bordo_lista() -> Array:
	var out: Array = []
	var paginas := collected.count(true)
	for e in historia.get("bordo", []) as Array:
		var ent := e as Dictionary
		var quando := str(ent.get("quando", ""))
		var mostrar := false
		if quando == "carta":
			mostrar = bool(_get_flag("carta_lida"))
		elif quando == "escolta":
			mostrar = bool(_get_flag("escolta"))
		elif quando.begins_with("paginas:"):
			mostrar = paginas >= int(quando.substr(8))
		if mostrar:
			out.append(ent)
	return out


## Depois da última página, o final da jornada.
func _check_ending() -> void:
	if collected.count(false) == 0 and not bool(_get_flag("ending_seen")):
		if not bool(_get_flag("escolta")):
			_start_resgate()
			return
		_set_state(State.PLAYING)
		return
	_set_state(State.PLAYING)


## O certificado e a mensagem final (quando não há mais era para onde saltar:
## o fim da jornada, na Fase 10).
## O certificado do Tropeiro de Aço: o fim da jornada (Fase 10). Desde a
## Etapa 14 o certificado não vem no fim de Viamão — o fim de Viamão é o
## salto temporal para a Fase 2 (Caminho dos Trilhos).
func _show_final() -> void:
	if not bool(_get_flag("ending_seen")):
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


# ================================================================ o salto temporal

## A fase para onde o primeiro salto leva (Fase 2 — Caminho dos Trilhos).
## O certificado do Tropeiro de Aço fica para o fim do caminho (Fase 10).
const FASE_SALTO := 2

## O mundo está nascendo por causa de um salto: o jogador entra direto na
## era nova, sem a tela de título.
var _chegou_pelo_salto := false
## Para onde o salto está levando (0 = nenhum salto pendente). Vive no
## `Fase.salto_para` enquanto a cena é recriada e passa para cá quando a
## cena nova acorda.
var _salto_destino := 0
## A tela do salto (o clarão, a frase do Chico e o contador).
var _transicao: Transicao


## O salto temporal (roteiro §7.1, Documento do Jogo §5.2): o clarão engole
## o cenário, a frase curta do Chico entra e o contador gira até travar no
## ano da era nova. A virada acontece no escuro: a cena é recriada e o
## jogador acorda na outra época.
func _iniciar_salto() -> void:
	if _salto_rodando:
		return
	var destino := FASE_SALTO
	if not _fase.existe(destino):
		# A era de destino não existe no arquivo: o jogo continua onde está.
		_set_state(State.PLAYING)
		return
	_salto_rodando = true
	_set_flag("ending_seen", true)
	_set_state(State.SALTO)
	var frase := _fase.frase_salto(_fase.id_atual)
	if frase == "":
		frase = "O tempo se rasga e o mundo vira do avesso..."
	var tr := Transicao.new()
	ui.root.add_child(tr)
	_transicao = tr
	tr.terminou.connect(_trocar_fase)
	tr.tocar(frase, _fase.ano_da(destino), _fase.titulo_da(destino), _fase.epoca_da(destino))
	# O relógio dispara: o pulso da máquina antes de o tempo virar.
	_sfx_salto.stream = Ambience.make_clock_rush()
	_sfx_salto.play()
	if player != null and is_instance_valid(player):
		player.tremor(1.0, 1.4)
	# O apito do trem: a era nova tem cheiro de ferro.
	await get_tree().create_timer(1.2).timeout
	if _sfx_salto != null and is_instance_valid(_sfx_salto):
		_sfx_salto.stream = Ambience.make_train_whistle()
		_sfx_salto.play()


## O clarão acabou: a era nova vai nascer. No jogo, a cena é recriada; no
## autoteste e na captura, o mundo continua onde está (o teste não pode
## perder a cena).
func _trocar_fase() -> void:
	_salto_rodando = false
	var tr := _transicao
	_transicao = null
	if _em_teste:
		# No autoteste a cena não recomeça (o teste continua no mesmo mundo):
		# o que se confere aqui é o pulso, a frase e o contador.
		if tr != null and is_instance_valid(tr):
			tr.desvanecer()
		_set_state(State.PLAYING)
		return
	if _args.has("shot") and not _args.has("saltoera"):
		# A captura é da tela do salto: a cena não recomeça (a imagem sai
		# antes do fim da cortina).
		return
	# O salto se apaga no escuro: só depois a era nova nasce.
	if tr != null and is_instance_valid(tr):
		tr.escurecer()
	# A virada espera a cortina escurecer: depois a cena recomeça.
	get_tree().create_timer(0.8).timeout.connect(_recomecar_cena)


## A cena nasce de novo, na era de destino: é a cena nova que acorda lá.
func _recomecar_cena() -> void:
	_salvar_para_salto(FASE_SALTO)
	Fase.salto_para = FASE_SALTO
	get_tree().reload_current_scene()


## Grava o salvamento da era que vem: a fase nova e o progresso limpo (as
## páginas da fase que ficou para trás são zeradas; a carta continua lida).
## O progresso da fase antiga não se perde: ele fica guardado na seção
## "fase_anterior" do mesmo arquivo.
func _salvar_para_salto(destino: int) -> void:
	if _args.has("shot") or _em_teste:
		return
	var cfg := ConfigFile.new()
	if cfg.load(save_path) == OK:
		for k in cfg.get_section_keys("progresso"):
			cfg.set_value("fase_anterior", k, cfg.get_value("progresso", k))
	var flags := _flags.duplicate(true)
	flags["carta_lida"] = true
	flags["ending_seen"] = false
	flags.erase("escolta")
	cfg.set_value("progresso", "coletadas", [])
	cfg.set_value("progresso", "etapas", [])
	cfg.set_value("progresso", "achados", {})
	cfg.set_value("progresso", "atual", -1)
	cfg.set_value("progresso", "fase", destino)
	cfg.set_value("progresso", "voz", _voice)
	cfg.set_value("progresso", "versao", SAVE_VERSION)
	cfg.set_value("progresso", "flags", flags)
	cfg.save(save_path)


## Em que fase o jogador está (é o salvamento que guarda a fase do salto).
func _fase_do_save() -> int:
	if _args.has("shot") or _em_teste:
		return FASE_ATUAL
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK:
		return FASE_ATUAL
	return int(cfg.get_value("progresso", "fase", FASE_ATUAL))


## De que fase o jogo começa: o salto pendente primeiro, depois o salvamento.
func _fase_de_entrada() -> int:
	if _salto_destino > 0:
		return _salto_destino
	if _args.has("fase"):
		return int(_args["fase"])
	return _fase_do_save()


## Os dados das cinco abas do diário do tropeiro.
func _dados_diario() -> Dictionary:
	return {
		"obras": _journal_cards(),
		"texturas": textures,
		"coletadas": collected,
		"medalhas": _badges(),
		"bordo": _bordo_lista(),
		"pistas": _pistas_lista(),
		"campo": _caderno_text(),
		"lidas": _paginas_lidas(),
		"atual": _pagina_atual(),
		"fase": _fase.linha() if _fase_carregada() else "",
	}


## Quais páginas o jogador já abriu (o "!" verde some depois de lida).
func _paginas_lidas() -> Array:
	var out: Array = []
	for k in sites.size():
		out.append(bool(_get_flag("lida_%d" % k)))
	return out


## A página que dá a pista do esconderijo atual (é a que leva o asterisco).
func _pagina_atual() -> int:
	var k := _next_clue()
	if k <= 0:
		return -1
	return k - 1


## Cartões do diário: uma página por toca. Cada página leva a ilustração da
## pintura da viagem (a obra que o Joaquim deixou) e a legenda dela.
func _journal_cards() -> Array:
	var out: Array = []
	for k in sites.size():
		var legenda := ""
		if k < obras.size():
			var o := obras[k] as Dictionary
			legenda = "%s\n%s" % [str(o.get("titulo", "")), str(o.get("texto", ""))]
		var dia := _camp(k).get("diario", {}) as Dictionary
		var titulo := str(dia.get("titulo", _camp(k).get("title", "")))
		out.append({"titulo": "Página %d\n%s" % [k + 1, titulo], "legenda": legenda})
	return out


func _on_journal_pick(i: int) -> void:
	_open_viewer(i, State.JOURNAL)


func _process(delta: float) -> void:
	if state == State.LOADING or player == null:
		return
	_medir_fps(delta)
	var pp := player.global_position
	_grass.global_position = Vector3(snappedf(pp.x, GRASS_SPACING), 0.0, snappedf(pp.z, GRASS_SPACING))
	_grass_mat.set_shader_parameter("player_pos", pp)
	_fireflies.global_position = pp + Vector3(0, 1.5, 0)
	_fireflies.emitting = day.night > 0.55
	ambience.night = day.night
	var flood_block := enchente != null and enchente.blocked()
	for c in caravans:
		c.night = day.night
		c.hour = day.hour
		c.flood = flood_block
	for r in ranchos:
		r.set_night(day.night)
	_update_search(delta, flood_block)
	_update_chuva()
	if perigos != null:
		_update_dangers(delta)
		_update_corvo(delta)
	if _escort:
		_update_escort(delta)
	ui.clock.text = day.clock_text()
	ui.counter.text = "Páginas  %d / %d" % [collected.count(true), obras.size()]

	# Bússola: o destino em léguas, e a tira de pontos cardeais do instrumento.
	var fwd := player.forward()
	ui.compass.heading = atan2(fwd.x, -fwd.z)
	ui.compass.has_target = false
	_bussola_t -= delta
	if _bussola_t <= 0.0:
		_bussola_t = 0.4
		_atualizar_bussola()
	_update_clues()

	# Chegada a um acampamento: narração e começo do desafio.
	if state == State.PLAYING and not _args.has("shot"):
		for i in sites.size():
			if stage[i] == 0 and Vector2(sites[i].global_position.x - pp.x, sites[i].global_position.z - pp.z).length() < ARRIVE_DIST:
				_arrive(i)
				return

	# O que está em foco para o [E]: alvo de desafio, memórias da viagem ou fogueira.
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
				if stage[s.index] != 1 or challenges[s.index].type != "sort_images":
					continue
				var d := cam.distance_to(s.foco_global)
				if d < closest and (s.foco_global - cam).normalized().dot(fwd) > 0.5:
					closest = d
					_focus = s
					_focus_kind = "sort"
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
		if _focus_kind == "" and not (montaria != null and montaria.ridden()):
			for r in ranchos:
				var porta := r.global_transform * Vector3(0, 1.2, 7.2)
				if cam.distance_to(porta) < 5.0 and (porta - cam).normalized().dot(fwd) > 0.55:
					_focus_kind = "dormir"
					_dormir_em = r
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
		if gz.is_empty() and _focus_kind == "" and fauna != null and not str(_args.get("sem", "")).contains("obs") and not _args.has("shot"):
			gz = _update_observation(delta, cam, fwd)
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
	# A memória da fase que ficou para trás (seção "fase_anterior") continua
	# guardada: o salto não apaga a viagem.
	var anterior := ConfigFile.new()
	if anterior.load(save_path) == OK and anterior.has_section("fase_anterior"):
		for k in anterior.get_section_keys("fase_anterior"):
			cfg.set_value("fase_anterior", k, anterior.get_value("fase_anterior", k))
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
	cfg.set_value("progresso", "fase", _fase.id_atual)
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
	if _preso_na_cheia():
		enchente.force("cheio")
		chuva.agora(1.0)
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
	_bilhetes_on = false
	var all_ok := true
	dangers_on = false   # perigos só no teste próprio (não atrapalham os outros)
	print("Autoteste:")
	state = State.TITLE
	_start_game()
	var letter_ok := state == State.NARRATION and _story_kind == "carta" and _clue_long(0) != "" and ui.story.visible
	all_ok = _check(letter_ok, "jogo novo abre com a carta do Joaquim e a 1ª pista") and all_ok
	all_ok = _check(_next_clue() == -1, "sem pista antes de ler a carta") and all_ok
	_close_story()
	# --so=final|melhorias|perigos|fauna: roda só um teste (para depurar depressa).
	if _args.has("so"):
		var only := str(_args["so"])
		var r := false
		match only:
			"final": r = await _test_final()
			"melhorias": r = await _test_melhorias()
			"perigos": r = await _test_perigos()
			"fauna": r = await _test_fauna()
		print("RESULTADO: " + ("TUDO OK" if r else "HÁ FALHAS"))
		await _frames(30)
		get_tree().quit(0 if r else 1)
		return
	all_ok = _check(state == State.PLAYING and player.enabled and _next_clue() == 0, "carta lida -> jogando, com pista do 1º pouso") and all_ok
	all_ok = _check(not ui.compass.has_target, "bússola sem marcador do acampamento") and all_ok
	var plume0 := sites[0].get_node_or_null("Coluna") as GPUParticles3D
	all_ok = _check(plume0 != null and not plume0.emitting, "sem fumaça alta em pouso ainda não encontrado") and all_ok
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
	var stand := s.foco_global + (-s.global_transform.basis.z) * 2.2
	stand.y = world.height_at(stand.x, stand.z) + 0.1
	player.global_position = stand
	for f in 5:
		await get_tree().process_frame
	all_ok = _check(state == State.NARRATION and stage[0] == 1, "narração da história ao chegar") and all_ok
	_close_story()
	all_ok = _check(state == State.PLAYING and challenges[0].active, "desafio começou") and all_ok
	all_ok = _check(not collected[0], "página ainda não achada antes do desafio") and all_ok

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
	all_ok = _check(state == State.REWARD and stage[0] == 3 and collected[0], "medalha e página ao completar o desafio (sem obra)") and all_ok
	all_ok = _check(plume0.emitting, "fumaça sobe do pouso depois de encontrado") and all_ok
	_close_reward()
	var page_text := (_story_labels_text())
	all_ok = _check(state == State.NARRATION and _story_kind == "page" and page_text.contains("marco"), "página 1 do diário com a pista do 2º pouso") and all_ok
	_close_story()
	all_ok = _check(state == State.PLAYING and _next_clue() == 1, "voltou a jogar, pista agora aponta o 2º pouso") and all_ok
	all_ok = await _test_clues() and all_ok

	# Todos os desafios da história montados e alcançáveis.
	var built := true
	var reach_ok := true
	for i in challenges.size():
		var ch := challenges[i]
		if ch.type != "sort_images" and ch.targets.is_empty():
			built = false
			print("    desafio sem alvos: ", i + 1, " ", ch.type)
		for t in ch.targets:
			if t["kind"] == "gaze" or t["id"] == "pegada":
				continue   # pegadas ficam na trilha, na entrada da toca (teste próprio)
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

	# Todos os pousos alcançáveis: acima da água e com página ilustrada.
	var dry := true
	for site in sites:
		if site.global_position.y < world.water_level + 0.5:
			dry = false
	all_ok = _check(dry and textures.size() >= sites.size(), "%d pousos em terra firme, cada um com página ilustrada" % sites.size()) and all_ok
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
		if world.trail_dist_at(sp.x, sp.z) < 35.0 or Vector2(sp.x - world.site_access[i].x, sp.z - world.site_access[i].z).length() < 36.0:
			hidden = false
			print("    esconderijo %d perto da trilha" % (i + 1))
		if i > 0 and sp.z > sites[i - 1].global_position.z:
			ordered = false
	all_ok = _check(hidden, "esconderijos fundo na mata, longe da trilha") and all_ok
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
		if world.sample(world.trail_mask, mid.x, mid.z) > 0.15:
			clues_ok = false
			print("    rastro visível no chão no esconderijo ", i + 1)
		if marcas_por_pouso[i] < 3:
			clues_ok = false
			print("    só %d marcas de facão no esconderijo %d" % [marcas_por_pouso[i], i + 1])
		if sites[i].get_node_or_null("Coluna") == null or i >= _fitas.size():
			clues_ok = false
	all_ok = _check(clues_ok, "cada esconderijo: fita na trilha, rastro sem picada aberta, 3+ marcas de facão") and all_ok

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

	all_ok = await _test_caminho() and all_ok
	all_ok = await _test_pouso() and all_ok
	all_ok = await _test_mule() and all_ok
	all_ok = await _test_fauna() and all_ok
	all_ok = await _test_perigos() and all_ok
	all_ok = await _test_melhorias() and all_ok
	all_ok = await _test_final() and all_ok

	var trail_len := 0.0
	for k in range(1, world.trail.size()):
		trail_len += world.trail[k].distance_to(world.trail[k - 1])
	print("  info  trilha com %.0f m, nível da água %.1f m" % [trail_len, world.water_level])
	print("RESULTADO: " + ("TUDO OK" if all_ok else "HÁ FALHAS"))
	get_tree().quit(0 if all_ok else 1)


## Desempenho: percorre a trilha inteira (de dia, ~40 s) e mede o FPS.
## Uso: godot --path . -- --bench [--hour=10] [--secs=40]
func _run_bench() -> void:
	ui.loading.visible = false
	dangers_on = false
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_set_state(State.PLAYING)
	player.enabled = false
	player.set_physics_process(false)
	day.running = false
	day.hour = float(_args.get("hour", "10.0"))
	day.apply()
	for f in 60:
		await get_tree().process_frame
	var secs := float(_args.get("secs", "40"))
	var times: Array[float] = []
	var t := 0.0
	var last := Time.get_ticks_usec()
	while t < secs:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		var dt := (now - last) / 1000000.0
		last = now
		t += dt
		times.append(dt)
		var cum := clampf(t / secs, 0.0, 1.0) * (world.trail_length() - 10.0)
		var k := _trail_index_at(cum)
		var tp := world.trail[k]
		var td := world.trail_direction(k)
		player.global_position = Vector3(tp.x, world.height_at(tp.x, tp.z), tp.z)
		if _args.has("giro"):
			# Como quem vira o mouse depressa: uma volta inteira a cada 1,5 s, olhando um pouco para cima e para baixo.
			player.rotation.y = t * TAU / 1.5
			player.head.rotation.x = sin(t * 2.0) * 0.5
		else:
			player.rotation.y = atan2(-td.x, -td.z) + sin(t * 0.7) * 0.6
		if dt > 0.1:
			print("  TRAVADA de %d ms aos %.1f s (trecho %.0f m)" % [int(dt * 1000.0), t, cum])
		if _args.has("luz") and times.size() % 4 == 0:
			_medir_luz(t, cum)
	if _args.has("luz"):
		print("LUZ  quadros medidos=%d  brancos=%d  mais claro=%.2f  maior parte branca=%d%%" % [_luz_n, _luz_brancos, _luz_max, _luz_pior_branco])
	times.sort()
	var total := 0.0
	for x in times:
		total += x
	var avg := times.size() / total
	var p99 := 1.0 / times[int(times.size() * 0.99)]
	var worst := 1.0 / times[times.size() - 1]
	print("BENCH  quadros=%d  FPS médio=%.1f  1%% pior=%.1f  pior quadro=%.1f  GPU=%s" % [times.size(), avg, p99, worst, RenderingServer.get_video_adapter_name()])
	get_tree().quit()


var _luz_n := 0
var _luz_brancos := 0
var _luz_max := 0.0
var _luz_pior_branco := 0


## Diagnóstico da "tela branca": mede o brilho médio do quadro e a fração de pontos quase brancos;
## se a tela estourou, avisa e guarda o quadro (--luz, junto com --bench [--giro]).
func _medir_luz(t: float, cum: float) -> void:
	var img := get_viewport().get_texture().get_image()
	img.resize(64, 36, Image.INTERPOLATE_BILINEAR)
	var soma := 0.0
	var brancos := 0
	for y in 36:
		for x in 64:
			var c := img.get_pixel(x, y)
			var l := (c.r + c.g + c.b) / 3.0
			soma += l
			if l > 0.92:
				brancos += 1
	_luz_pior_branco = maxi(_luz_pior_branco, brancos * 100 / (64 * 36))
	var media := soma / (64.0 * 36.0)
	_luz_n += 1
	_luz_max = maxf(_luz_max, media)
	if media > 0.8 or brancos > 64 * 36 / 2:
		_luz_brancos += 1
		print("  BRANCA aos %.1f s (trecho %.0f m): média %.2f, %d%% branco, giro %.0f°, cabeça %.0f°" % [t, cum, media, brancos * 100 / (64 * 36), rad_to_deg(fposmod(player.rotation.y, TAU)), rad_to_deg(player.head.rotation.x)])
		if _luz_brancos <= 5:
			get_viewport().get_texture().get_image().save_png(OS.get_user_data_dir() + "/branca_%d.png" % _luz_brancos)


func _story_labels_text() -> String:
	return (ui._story_labels["text"] as Label).text


## Pistas: marcos numerados em ordem na beira da trilha, cada pista aponta o
## trecho certo, e as fitas falsas nunca ocupam o trecho e o lado de uma verdadeira.
func _test_clues() -> bool:
	var ok := true
	var expected := int((world.trail_length() - 20.0) / MARCO_STEP)
	var cums: Array[float] = []
	var marcos_ok := marcos.size() == expected
	for m in marcos:
		var mp := m.global_position
		if mp.y < world.water_level + 0.1 or world.trail_dist_at(mp.x, mp.z) > 7.0:
			marcos_ok = false
		cums.append(world.trail_cum[world.nearest_trail_index(mp)])
	for k in range(1, cums.size()):
		if cums[k] <= cums[k - 1]:
			marcos_ok = false
	ok = _check(marcos_ok, "%d marcos de pedra em ordem, na beira da trilha e no seco" % marcos.size()) and ok
	var clue_ok := true
	for i in sites.size():
		var a := _gate_key(i).x
		var lo := cums[a - 1] if a >= 1 and a - 1 < cums.size() else 0.0
		var hi := cums[a] if a < cums.size() else INF
		if _gate_cum[i] < lo - 12.0 or _gate_cum[i] > hi + 12.0 or not _clue_long(i).contains("fita"):
			clue_ok = false
			print("    pista errada no pouso ", i + 1, ": ", _clue_long(i))
	ok = _check(clue_ok, "pista de cada pouso aponta o trecho certo entre os marcos") and ok
	var real_keys: Array[Vector2i] = []
	for i in sites.size():
		real_keys.append(_gate_key(i))
	var decoy_ok := decoys.size() >= DECOYS - 4
	for d in decoys:
		var k := world.nearest_trail_index(d)
		var key := Vector2i(int(world.trail_cum[k] / MARCO_STEP), _side_of(d, world.trail[k]))
		if key in real_keys or world.path_dist_at(d.x, d.z) < 3.0:
			decoy_ok = false
			print("    fita falsa confundível: ", d)
	ok = _check(decoy_ok, "%d fitas falsas, nenhuma no trecho e lado de uma verdadeira" % decoys.size()) and ok
	var rumor_ok := true
	for k in 20:
		if _rumor() == "":
			rumor_ok = false
	ok = _check(rumor_ok and caravans.size() > 0 and caravans[0].rumor.is_valid(), "tropeiros contam boatos sobre o Joaquim") and ok
	return ok


## Caminho de Viamão: ranchos de pouso, esconderijos sem nada visível de
## longe, e a enchente do Iapó (bloqueia o vau, tropas esperam, gente junta).
func _test_caminho() -> bool:
	var ok := true
	var ranchos_ok := ranchos.size() == POUSOS.size()
	for i in world.pouso_points.size():
		var rp := world.pouso_points[i]
		var tq := world.trail[world.nearest_trail_index(rp)]
		var td := Vector2(tq.x - rp.x, tq.z - rp.z).length()
		if td < 10.0 or td > 24.0 or rp.y < world.water_level + 1.5:
			ranchos_ok = false
			print("    rancho fora do lugar: ", world.pouso_names[i], " trilha a %.1f m" % td)
		for sp in world.site_points:
			if sp.distance_to(rp) < 50.0:
				ranchos_ok = false
	ok = _check(ranchos_ok, "%d ranchos de pouso na beira do Caminho de Viamão" % ranchos.size()) and ok
	var iapo := -1
	for i in world.pouso_names.size():
		if world.pouso_names[i].contains("Santana do Iapó"):
			iapo = i
	var fcum := world.trail_cum[world.ford_index()]
	ok = _check(iapo >= 0 and fcum - world.pouso_cum[iapo] > 25.0 and fcum - world.pouso_cum[iapo] < 110.0, "Santana do Iapó fica na margem, antes do vau") and ok
	# Esconderijos ainda não achados: só brasa, sem chama, e não aparecem de longe.
	var unlit := true
	for i in range(1, sites.size()):
		if stage[i] == 0:
			var fl := sites[i].get_node_or_null("Chamas") as GPUParticles3D
			if sites[i].lit or fl == null or fl.emitting:
				unlit = false
	ok = _check(unlit and sites[0].lit, "esconderijo não achado: sem chama; achado: fogo aceso") and ok
	# Enchente: força a cheia.
	enchente.force("cheio")
	await get_tree().physics_frame
	var esp_ok := esperas.size() >= 2
	for e in esperas:
		if not e.visible:
			esp_ok = false
	ok = _check(enchente.blocked() and enchente.barrier.collision_layer == 1 and enchente.water.visible, "cheia do Iapó: água alta e vau bloqueado") and ok
	var iapo_cum := -1.0
	for i in world.pouso_names.size():
		if world.pouso_names[i].contains("Iapó"):
			iapo_cum = world.pouso_cum[i]
	var fcum0 := world.trail_cum[world.ford_index()]
	ok = _check(iapo_cum > 0.0 and fcum0 - iapo_cum > 10.0 and fcum0 - iapo_cum < 55.0, "pouso de Santana do Iapó fica logo antes do vau (%.0f m)" % (fcum0 - iapo_cum)) and ok
	var esp_near := true
	for e in esperas:
		if world.trail_cum[world.nearest_trail_index(e.global_position)] > fcum0:
			esp_near = false
	ok = _check(esp_ok and esp_near, "na cheia, os tropeiros se juntam no pouso do Iapó (%d rodas)" % esperas.size()) and ok
	# O jogador não atravessa: anda reto pelo vau e para antes do meio do rio.
	var fk := world.ford_index()
	var kb := maxi(fk - 12, 0)
	var tp := world.trail[kb]
	player.global_position = Vector3(tp.x, world.height_at(tp.x, tp.z) + 0.2, tp.z)
	var to := world.trail[mini(fk + 12, world.trail.size() - 1)] - tp
	player.rotation.y = atan2(-to.x, -to.z)
	player.velocity = Vector3.ZERO
	Input.action_press("move_forward")
	Input.action_press("sprint")
	for f in 720:
		await get_tree().physics_frame
	Input.action_release("move_forward")
	Input.action_release("sprint")
	var gap := player.global_position.z - enchente.stream_center(player.global_position.x)
	ok = _check(gap > 0.0 and gap < 5.0, "na cheia o jogador chega na correnteza e não atravessa (%.1f m do leito)" % gap) and ok
	# Tropa que vem para o vau para antes e espera.
	var c := caravans[0]
	c.end_camp_now()
	c.dir = 1.0   # vindo de Viamão, rumo ao norte
	var dir0 := c.dir
	var start := fcum - dir0 * (Caravan.FORD_HOLD + 25.0)
	c.place_at(start / world.trail_length())
	player.global_position = _far_point(c.leader().global_position)
	day.hour = 12.0
	day.apply()
	for f in 1500:
		await get_tree().physics_frame
	for f in 1500:
		if c.is_camped():
			break
		await get_tree().physics_frame
	var lead_cum := world.trail_cum[world.nearest_trail_index(c.leader().global_position)]
	var held := (fcum - lead_cum) * dir0 > Caravan.FORD_HOLD - 15.0 and c.speed < 0.1
	ok = _check(held and c.flood_camp and c.is_camped(), "tropa para no pouso do Iapó e espera a água baixar") and ok
	enchente.force("calmo")
	await get_tree().physics_frame
	for f in 1500:
		await get_tree().physics_frame
	var lead_cum2 := world.trail_cum[world.nearest_trail_index(c.leader().global_position)]
	ok = _check(not enchente.blocked() and enchente.barrier.collision_layer == 0 and (lead_cum2 - lead_cum) * dir0 > 3.0 and not esperas[0].visible, "água baixou: vau livre, tropa segue, roda se desfaz") and ok
	var news_ok := true
	for k in 10:
		if _rumor() == "":
			news_ok = false
	ok = _check(news_ok, "tropeiros sempre trazem notícia") and ok
	return ok


func _frames(n: int) -> void:
	for f in n:
		await get_tree().physics_frame


func _put_player(p: Vector3) -> void:
	if montaria != null and montaria.ridden():
		montaria.dismount()
	player.global_position = Vector3(p.x, world.height_at(p.x, p.z) + 0.1, p.z)
	player.velocity = Vector3.ZERO


## Garças, curucacas e quero-queros: onde ficam e como reagem ao jogador.
func _test_fauna() -> bool:
	var ok := true
	state = State.PLAYING
	player.set_crouching(false)
	var shore_ok := fauna.count("garca") >= 6
	for b in fauna.birds:
		if b["kind"] == "garca" and b["state"] == "chao":
			var gp: Vector3 = (b["n"] as Node3D).global_position
			if absf(gp.y - world.water_level) > 0.7:
				shore_ok = false
				print("    garça fora da beira: y=%.2f água=%.2f" % [gp.y, world.water_level])
	ok = _check(shore_ok, "%d garças na beira d'água" % fauna.count("garca")) and ok
	ok = _check(fauna.count("curucaca") >= 9, "%d curucacas em bandos no campo" % fauna.count("curucaca")) and ok
	ok = _check(fauna.nests.size() >= 4 and fauna.count("queroquero") == fauna.nests.size() * 2, "%d casais de quero-quero com ninho" % fauna.nests.size()) and ok
	# Garça: voa quando o jogador chega perto, e pousa em outra beira d'água.
	var g: Dictionary = {}
	for b in fauna.birds:
		if b["kind"] == "garca" and b["state"] == "chao":
			g = b
			break
	var g0: Vector3 = (g["n"] as Node3D).global_position
	var dirg := Vector3(1, 0, 0)
	var stand := g0 + dirg * 30.0
	_put_player(stand)
	await _frames(20)
	var calm: bool = g["state"] == "chao"
	_put_player(g0 + dirg * 7.0)
	await _frames(20)
	var flew: bool = g["state"] == "voo"
	_put_player(_far_point(g0))
	await _frames(1200)
	var g1: Vector3 = (g["n"] as Node3D).global_position
	ok = _check(calm and flew and g["state"] == "chao" and g0.distance_to(g1) > 40.0 and absf(g1.y - world.water_level) < 0.6,
		"garça voa quando o jogador chega perto e pousa em outra margem (%.0f m)" % g0.distance_to(g1)) and ok
	# Curucacas: o bando inteiro levanta voo junto.
	var grp := -1
	var cp := Vector3.ZERO
	for b in fauna.birds:
		if b["kind"] == "curucaca" and b["state"] == "chao":
			grp = int(b["group"])
			cp = (b["n"] as Node3D).global_position
			break
	var flushed := [false]
	var cb := func(kind: String, _p: Vector3) -> void:
		if kind == "curucaca":
			flushed[0] = true
	fauna.revoada.connect(cb)
	_put_player(cp + Vector3(6, 0, 0))
	await _frames(10)
	var all_up := true
	for b in fauna.birds:
		if b["kind"] == "curucaca" and int(b["group"]) == grp and b["state"] != "voo":
			all_up = false
	fauna.revoada.disconnect(cb)
	ok = _check(all_up and flushed[0], "bando de curucacas levanta voo junto, gritando") and ok
	# Quero-quero: grita de longe, dá rasante e bica quem fica perto do ninho.
	var nest: Vector3 = fauna.nests[0]
	_put_player(nest + Vector3(24, 0, 0))
	await _frames(30)
	var alert := false
	for b in fauna.birds:
		if b["kind"] == "queroquero" and b["nest"] == nest and b["state"] == "alerta":
			alert = true
	ok = _check(alert, "quero-quero fica alerta e grita quando o jogador se aproxima do ninho") and ok
	dangers_on = true
	vida = VIDA_MAX
	var warned := [false]
	var wcb := func() -> void: warned[0] = true
	fauna.aviso_ninho.connect(wcb)
	_put_player(nest + Vector3(2, 0, 0))
	var hit := false
	for f in 900:
		await get_tree().physics_frame
		_put_player(nest + Vector3(2, 0, 0))
		if vida < VIDA_MAX:
			hit = true
			break
	fauna.aviso_ninho.disconnect(wcb)
	ok = _check(warned[0] and hit, "rasante de aviso e depois bicada de quero-quero (vida %d/%d)" % [vida, VIDA_MAX]) and ok
	_put_player(nest + Vector3(60, 0, 0))
	await _frames(900)
	var back := true
	for b in fauna.birds:
		if b["kind"] == "queroquero" and b["nest"] == nest:
			var bp: Vector3 = (b["n"] as Node3D).global_position
			if b["state"] == "ataque" or Vector2(bp.x - nest.x, bp.z - nest.z).length() > 9.0:
				back = false
	ok = _check(back, "longe do ninho, os quero-queros voltam para ele") and ok
	dangers_on = false
	vida = VIDA_MAX
	# Caderno de campo: olhar fixo para uma garça a 20 m, agachado (ela não foge).
	var gg: Dictionary = {}
	for b in fauna.birds:
		if b["kind"] == "garca" and b["state"] == "chao":
			gg = b
	var gpos: Vector3 = (gg["n"] as Node3D).global_position
	var spot := gpos + Vector3(14, 0, 14)
	player.set_crouching(true)
	await _frames(20)
	_put_player(spot)
	var before := _caderno().size()
	for f in 1200:
		if _caderno().has("garca"):
			break
		var eye := player.camera.global_position
		var target := gpos + Vector3(0, 0.71, 0)
		var look := target - eye
		player.rotation.y = atan2(-look.x, -look.z)
		player.head.rotation.x = atan2(look.y, Vector2(look.x, look.z).length())
		await get_tree().process_frame
	player.set_crouching(false)
	if not _caderno().has("garca"):
		print("    obs: kind=%s t=%.2f foco=%s dist=%.1f estado=%s caderno=%s" % [_obs_kind, _obs_t, _focus_kind, player.camera.global_position.distance_to(gpos), gg["state"], str(_caderno())])
	ok = _check(_caderno().has("garca") and _caderno().size() == before + 1 and gg["state"] == "chao", "olhar fixo para a garça anota no caderno de campo (agachado, ela não foge)") and ok
	return ok


## Final jogável: soltar o Joaquim e levá-lo ao Pouso de Jaguariaíva.
func _test_final() -> bool:
	var ok := true
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	for k in collected.size():
		collected[k] = true
		stage[k] = 3
	_set_flag("escolta", false)
	_set_flag("ending_seen", false)
	_set_state(State.PLAYING)
	_put_player(sites[sites.size() - 1].global_transform * Vector3(2.0, 0, 4.0))
	await _frames(3)
	_check_ending()
	ok = _check(state == State.NARRATION and _story_kind == "resgate", "todas as páginas: o Joaquim é achado amarrado (cena do resgate)") and ok
	_close_story()
	await _frames(5)
	var last := sites[sites.size() - 1].global_position
	ok = _check(_escort and joaquim != null and joaquim.global_position.distance_to(last) < 12.0 and state == State.PLAYING,
		"solto, o Joaquim aparece na toca do Corvo e a escolta começa") and ok
	# Segue o jogador.
	_put_player(joaquim.global_position + Vector3(10, 0, 0))
	var t_end := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
		if joaquim.global_position.distance_to(player.global_position) < 3.5:
			break
	ok = _check(joaquim.global_position.distance_to(player.global_position) < 3.5, "o Joaquim segue o jogador (%.1f m)" % joaquim.global_position.distance_to(player.global_position)) and ok
	var roads_on := true
	for v in perigos.vigias:
		if v.has("road") and not bool(v["active"]):
			roads_on = false
	ok = _check(roads_on, "na escolta, os salteadores voltam a vigiar a estrada") and ok
	# Chega ao Pouso de Jaguariaíva: o Joaquim avisa e vem o final.
	var r := _escort_rancho()
	var r_cum := world.trail_cum[world.nearest_trail_index(r.global_position)]
	var s_cum := world.trail_cum[world.nearest_trail_index(world.site_access[sites.size() - 1])]
	ok = _check(r_cum < s_cum, "o Pouso de Jaguariaíva fica ao sul da toca do Corvo (%.0f m antes, na estrada)" % (s_cum - r_cum)) and ok
	_put_player(r.global_transform * Vector3(2.5, 0, -6.0))
	t_end = Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
		if state == State.SALTO:
			break
	ok = _check(state == State.SALTO and bool(_get_flag("ending_seen")) and _transicao != null and is_instance_valid(_transicao),
		"com o Joaquim no Pouso de Jaguariaíva, o tempo pulsa e a tela do salto aparece") and ok
	# O contador gira até travar no ano da era nova (Fase 2 — Caminho dos Trilhos).
	var tr: Transicao = null
	t_end = Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
		for c in ui.root.get_children():
			if c is Transicao:
				tr = c as Transicao
		if tr != null and tr.ano_travado() == 1901:
			break
	ok = _check(tr != null and tr.ano_travado() == 1901 and tr.titulo.text == "Caminho dos Trilhos",
		"o contador do salto trava no ano da era nova (1901 · Caminho dos Trilhos)") and ok
	# O salto acaba e o jogador volta ao jogo (no autoteste a cena não recomeça).
	t_end = Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
		if state == State.PLAYING:
			break
	ok = _check(state == State.PLAYING, "o salto acaba e o jogador volta ao jogo") and ok
	# Desfaz.
	_set_state(State.PLAYING)
	_salto_rodando = false
	_fase.definir(FASE_ATUAL)
	for c in ui.root.get_children():
		if c is Transicao:
			c.queue_free()
	_escort = false
	_escort_done = false
	joaquim.visible = false
	_roda_final.set_active(false)
	for k in collected.size():
		collected[k] = saved_col[k]
		stage[k] = saved_stage[k]
	_flags = saved_flags
	await _frames(5)
	return ok


## Etapa 8: brilho só como dica, pistas pelo sol e pelas estrelas, bilhetes do Corvo.
func _test_melhorias() -> bool:
	var ok := true
	state = State.PLAYING
	# Brilho dourado: não aparece ao ativar o desafio; só depois de muito procurar.
	var ch: Challenge = null
	for c in challenges:
		for tg in c.targets:
			if tg.has("sparkle") and not tg["found"]:
				ch = c
		if ch != null:
			break
	var sp_ok := ch != null
	if ch != null:
		var was := ch.active
		ch.activate()
		var off := true
		for tg in ch.targets:
			if tg.has("sparkle") and (tg["sparkle"] as GPUParticles3D).emitting:
				off = false
		ch.search_t = Challenge.SPARKLE_DELAY - 0.01
		await _frames(5)
		var on := false
		for tg in ch.targets:
			if tg.has("sparkle") and not tg["found"] and (tg["sparkle"] as GPUParticles3D).emitting:
				on = true
		sp_ok = off and on and ch.sparkling
		ch.deactivate()
		if was:
			ch.activate()
	ok = _check(sp_ok, "objetos não brilham de cara; o brilho só aparece como dica depois de %d s procurando" % int(Challenge.SPARKLE_DELAY)) and ok
	# Pistas: bússola no começo, sol no meio, Cruzeiro do Sul no fim.
	var c1 := _clue_long(1)
	var c6 := _clue_long(6)
	var c9 := _clue_long(9)
	if not (c1.contains("rumo ao") and c6.contains("sol do meio-dia") and c9.contains("Cruzeiro do Sul")):
		print("    pistas: ", c1, " | ", c6, " | ", c9)
	ok = _check(c1.contains("rumo ao") and c6.contains("sol do meio-dia") and c9.contains("Cruzeiro do Sul"),
		"pistas evoluem: bússola, depois o sol, e no fim o Cruzeiro do Sul") and ok
	# Rumo pelo céu: andando para o norte, o sol do meio-dia fica à frente e o Cruzeiro às costas.
	ok = _check(_relativo(0.0, 0.0) == "bem à sua frente" and _relativo(PI, 0.0) == "bem às suas costas" and _relativo(0.0, PI * 0.5) == "do seu lado esquerdo",
		"referências do céu do lado certo") and ok
	# Bilhete do Corvo: lido ao chegar perto de uma toca já achada.
	_bilhetes_on = true
	var bi: int = BILHETES.keys()[0]
	var old_stage := stage[bi]
	stage[bi] = maxi(old_stage, 1)
	_set_flag("bilhete_%d" % bi, false)
	var bn: Node3D = bilhetes[bi]
	_put_player(bn.global_position + Vector3(1.2, 0, 0))
	await _frames(10)
	var read_ok := state == State.NARRATION and _story_kind == "bilhete" and bool(_get_flag("bilhete_%d" % bi))
	_close_story()
	await _frames(3)
	var paper := bn.get_node("Papel") as Node3D
	ok = _check(read_ok and state == State.PLAYING and not paper.visible, "bilhete do Corvo: lido ao chegar perto e arrancado do mourão") and ok
	stage[bi] = old_stage
	_bilhetes_on = false
	# Falas dos tropeiros mudam com o progresso.
	var saved := stage.duplicate()
	for k in stage.size():
		stage[k] = 1 if k < 5 else 0
	var f_mid := _fala_progresso()
	for k in stage.size():
		stage[k] = 0
	var f_none := _fala_progresso()
	for k in stage.size():
		stage[k] = saved[k]
	ok = _check(f_mid != "" and f_none == "", "tropeiros comentam o progresso do jogador") and ok
	return ok


## Jararaca, marimbondos, vigias do Corvo e o desmaio (volta no rancho).
func _test_perigos() -> bool:
	var ok := true
	state = State.PLAYING
	day.running = false
	day.hour = 12.0
	day.apply()
	var n_road := 0
	var road_ok := true
	var fcum := world.trail_cum[world.ford_index()]
	var first_road := INF
	for v in perigos.vigias:
		if v.has("road"):
			n_road += 1
			first_road = minf(first_road, float(v["cum"]))
			if float(v["cum"]) < fcum:
				road_ok = false
	ok = _check(perigos.cobras.size() >= 12 and perigos.ninhos.size() >= 8 and perigos.vigias.size() - n_road == sites.size() - 3 and perigos.oncas.size() >= 3,
		"%d jararacas, %d casas de marimbondo, %d vigias, %d onças" % [perigos.cobras.size(), perigos.ninhos.size(), perigos.vigias.size() - n_road, perigos.oncas.size()]) and ok
	ok = _check(n_road >= 3 and road_ok and first_road - fcum < 90.0, "%d salteadores na estrada, o primeiro %.0f m depois do vau, nenhum antes" % [n_road, first_road - fcum]) and ok
	var td_ok := true
	for c in perigos.cobras:
		var cpos: Vector3 = (c["n"] as Node3D).global_position
		if world.trail_dist_at(cpos.x, cpos.z) < 6.0:
			td_ok = false
	ok = _check(td_ok, "nenhuma cobra em cima da estrada") and ok
	# Moita esconde: a linha que passa por dentro dela é bloqueada; por cima, não.
	var sp0 := sites[4].global_position
	var bush := Vector4.ZERO
	var perto: Array[Vector4] = []
	for key in vegetation._bushes:
		for bu: Vector4 in vegetation._bushes[key]:
			if Vector2(bu.x - sp0.x, bu.y - sp0.z).length() < 40.0:
				perto.append(bu)
	for bu in perto:   # uma moita grande sem outra colada (a vizinha poderia tapar a linha de cima)
		var sozinha := true
		for o in perto:
			if o != bu and Vector2(o.x - bu.x, o.y - bu.y).length() < 4.0:
				sozinha = false
		if bu.z > 1.4 and sozinha and Vector2(bu.x - sp0.x, bu.y - sp0.z).length() < 30.0:
			bush = bu
	var base_y := world.height_at(bush.x, bush.y)
	var through := vegetation.bush_blocks(Vector3(bush.x - 6.0, base_y + 0.7, bush.y), Vector3(bush.x + 6.0, base_y + 0.7, bush.y))
	var over := vegetation.bush_blocks(Vector3(bush.x - 1.0, bush.w + 0.5, bush.y), Vector3(bush.x + 1.0, bush.w + 0.5, bush.y))
	if not (bush.z > 0.0 and through and not over):
		print("    moita: %s base=%.2f através=%s por cima=%s células=%d" % [str(bush), base_y, str(through), str(over), vegetation._bushes.size()])
	ok = _check(bush.z > 0.0 and through and not over, "moitas tapam a visão dos vigias (por cima, não)") and ok
	dangers_on = true
	# Jararaca: avisa (chia) e, bem perto, dá o bote; o veneno deixa lento.
	vida = VIDA_MAX
	var sn: Dictionary = perigos.cobras[0]
	var spos: Vector3 = (sn["n"] as Node3D).global_position
	_put_player(spos + Vector3(4.5, 0, 0))
	await _frames(40)
	var warned := float(sn["alert"]) > 0.5 and vida == VIDA_MAX
	_put_player(spos + Vector3(1.0, 0, 0))
	await _frames(60)
	ok = _check(warned and vida == VIDA_MAX - 1 and _poison_t > 0.0, "jararaca chia de perto e dá o bote em quem chega demais (vida %d)" % vida) and ok
	await _frames(5)
	ok = _check(player.speed_mult < 0.7, "picada deixa o jogador lento") and ok
	_poison_t = 0.0
	_put_player(_far_point(spos))
	await _frames(10)
	# Marimbondos: o enxame ataca e persegue; correndo para longe, ele desiste.
	vida = VIDA_MAX
	_invuln = 0.0
	var w: Dictionary = perigos.ninhos[0]
	var npos: Vector3 = w["nest"]
	_put_player(npos + Vector3(2.0, 0, 0))
	await _frames(240)
	ok = _check(w["state"] == "ataque" and vida < VIDA_MAX, "enxame de marimbondos ataca quem chega perto (vida %d)" % vida) and ok
	_put_player(npos + Vector3(45, 0, 0))
	await _frames(400)
	ok = _check(w["state"] != "ataque", "longe da casa, o enxame desiste") and ok
	# Vigia do Corvo: de dia vê o jogador de pé a 8 m e o leva de volta à estrada.
	vida = VIDA_MAX
	_invuln = 0.0
	var cv := _clear_vigia(8.0)
	ok = _check(not cv.is_empty(), "vigia com visão livre para o teste") and ok
	if not cv.is_empty():
		var v: Dictionary = cv["v"]
		var vt: Tropeiro = v["n"]
		var si := int(v["site"])
		var caught := [false]
		var pcb := func(_i: int) -> void: caught[0] = true
		perigos.pego.connect(pcb)
		player.set_crouching(false)
		await _frames(15)
		_put_player(cv["pos"])
		for f in 300:
			await get_tree().physics_frame
			if caught[0]:
				break
		await _frames(150)
		var gate: Vector3 = world.site_gate[si]
		ok = _check(caught[0] and Vector2(player.global_position.x - gate.x, player.global_position.z - gate.z).length() < 15.0 and vida == VIDA_MAX - 1,
			"vigia vê o jogador de pé e o arrasta de volta para a fita na estrada") and ok
		# Agachado a 12 m, de dia: passa sem ser visto.
		caught[0] = false
		var cv2 := _clear_vigia(12.0)
		var crouch_ok := false
		if not cv2.is_empty():
			v = cv2["v"]
			player.set_crouching(true)
			await _frames(15)
			_put_player(cv2["pos"])
			await _frames(240)
			crouch_ok = not caught[0] and float(v["meter"]) < 0.3
			player.set_crouching(false)
		ok = _check(crouch_ok, "agachado [C] a 12 m, o vigia não vê") and ok
		# De noite: no escuro passa a 14 m; de lanterna acesa, é visto.
		day.hour = 23.0
		day.apply()
		var cv3 := _clear_vigia(14.0)
		var night_ok := false
		if not cv3.is_empty():
			v = cv3["v"]
			player.set_lantern(false)
			_put_player(cv3["pos"])
			await _frames(150)
			var dark_ok: bool = not caught[0] and float(v["meter"]) < 0.2
			player.set_lantern(true)
			for f in 300:
				await get_tree().physics_frame
				if caught[0]:
					break
			player.set_lantern(false)
			night_ok = dark_ok and caught[0]
		ok = _check(night_ok, "de noite, no escuro passa; de lanterna acesa, o vigia vê") and ok
		perigos.pego.disconnect(pcb)
		await _frames(150)
		day.hour = 12.0
		day.apply()
		v = cv["v"]
		vt = v["n"]
		# Toca achada: o vigia some.
		var old := stage[si]
		stage[si] = 1
		await _frames(150)
		ok = _check(not bool(v["active"]) and not vt.visible, "quando a toca é achada, o vigia foge") and ok
		stage[si] = old
		await _frames(2)
	# Salteador na estrada: quem passa de pé é pego e volta um pedaço do caminho.
	var sal: Dictionary = {}
	var space := get_world_3d().direct_space_state
	for v in perigos.vigias:
		if not v.has("road") or not bool(v["active"]):
			continue
		var veye := (v["n"] as Node3D).global_position + Vector3(0, 1.6, 0)
		var vc: Vector3 = v["center"]
		var vt_ := Vector3(vc.x, world.height_at(vc.x, vc.z) + 1.6, vc.z)
		var q := PhysicsRayQueryParameters3D.create(veye, vt_)
		q.exclude = [player.get_rid()]
		if space.intersect_ray(q).is_empty() and not vegetation.bush_blocks(veye, vt_):
			sal = v
			break
	ok = _check(not sal.is_empty(), "algum salteador enxerga a estrada") and ok
	if not sal.is_empty():
		var st: Tropeiro = sal["n"]
		var rp: Vector3 = sal["center"]
		var to_r := rp - st.global_position
		sal["wait"] = 1000.0
		sal["face"] = atan2(-to_r.x, -to_r.z)
		st.rotation.y = sal["face"]
		vida = VIDA_MAX
		_invuln = 0.0
		var caught := [false]
		var acb := func(_i: int) -> void: caught[0] = true
		perigos.assaltado.connect(acb)
		# Agachado na estrada, passa.
		player.set_crouching(true)
		await _frames(15)
		_put_player(rp)
		await _frames(240)
		var crouch_pass: bool = not caught[0]
		player.set_crouching(false)
		var p0 := player.global_position
		for f in 400:
			await get_tree().physics_frame
			if caught[0]:
				break
		await _frames(30)
		var moved := Vector2(player.global_position.x - p0.x, player.global_position.z - p0.z).length()
		ok = _check(crouch_pass and caught[0] and moved < 3.0 and vida == VIDA_MAX - 1,
			"salteador: agachado passa; de pé é derrubado (−1), sem voltar pela estrada") and ok
		perigos.assaltado.disconnect(acb)
		sal.erase("face")
		sal["wait"] = 2.0
	# Onça-pintada: de noite segue por trás; encarada, desiste; de costas, dá o bote.
	var on: Dictionary = perigos.oncas[0]
	var onode: Node3D = on["n"]
	day.hour = 23.0
	day.apply()
	vida = VIDA_MAX
	_invuln = 0.0
	player.set_lantern(true)
	var ohome: Vector3 = on["home"]
	_put_player(ohome + Vector3(14, 0, 0))
	await _frames(30)
	player.head.rotation.x = 0.0
	var stalk := false
	var d_start := -1.0
	var t_end := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
		if on["state"] == "espreita":
			if d_start < 0.0:
				d_start = float(on["d"])
				stalk = true
			if d_start - float(on["d"]) > 2.0:
				break
	var closer := stalk and float(on["d"]) < d_start
	# Vira e encara.
	var to_o := onode.global_position - player.global_position
	player.rotation.y = atan2(-to_o.x, -to_o.z)
	for f in 300:
		await get_tree().physics_frame
		to_o = onode.global_position - player.global_position
		player.rotation.y = atan2(-to_o.x, -to_o.z)
		if on["state"] == "foge":
			break
	ok = _check(stalk and closer and on["state"] == "foge" and vida == VIDA_MAX, "onça: de noite segue por trás e chega perto; encarada, foge") and ok
	# De costas, sem olhar, leva o bote (2 corações).
	on["calm"] = 0.0
	on["state"] = "ronda"
	player.set_lantern(false)
	_put_player(ohome + Vector3(-10, 0, 6))
	var bote := false
	t_end = Time.get_ticks_msec() + 70000
	while Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
		to_o = onode.global_position - player.global_position
		player.rotation.y = atan2(to_o.x, to_o.z)   # sempre de costas para ela
		if vida <= VIDA_MAX - 2:
			bote = true
			break
	ok = _check(bote, "onça: de costas, ela chega e dá o bote (vida %d)" % vida) and ok
	await _frames(60)
	day.hour = 12.0
	day.apply()
	await _frames(30)
	_put_player(onode.global_position + Vector3(8, 0, 0))
	await _frames(240)
	ok = _check(on["state"] == "dorme" or on["state"] == "foge", "onça: de dia dorme e foge de gente (%s)" % on["state"]) and ok
	# Desmaio: sem vida, acorda no rancho mais perto, com a vida cheia.
	_invuln = 0.0
	vida = 1
	_put_player(world.trail[world.trail.size() / 3] + Vector3(5, 0, 0))
	_hurt(1, "marimbondo")
	await get_tree().create_timer(4.5).timeout
	var near_r := INF
	for r in ranchos:
		near_r = minf(near_r, r.global_position.distance_to(player.global_position))
	ok = _check(vida == VIDA_MAX and near_r < 12.0 and not _fainting and player.enabled, "sem vida: desmaia e acorda no rancho mais perto (%.1f m)" % near_r) and ok
	dangers_on = false
	day.running = true
	return ok


## Um vigia ativo e um ponto a `dist` metros dele com chão firme e visão livre
## (sem tronco nem moita no meio). O vigia fica parado, olhando para o ponto.
## Devolve {"v": vigia, "pos": ponto} ou {} se nenhum serve.
func _clear_vigia(dist: float) -> Dictionary:
	var space := get_world_3d().direct_space_state
	for v in perigos.vigias:
		if not bool(v["active"]) or stage[int(v["site"])] != 0 or v.has("road"):
			continue
		var vt: Tropeiro = v["n"]
		var eye := vt.global_position + Vector3(0, 1.6, 0)
		for k in 16:
			var a := TAU * k / 16.0
			var p := vt.global_position + Vector3(cos(a), 0, sin(a)) * dist
			var gh := world.height_at(p.x, p.z)
			if gh < world.water_level + 0.2:
				continue
			var target := Vector3(p.x, gh + 1.0, p.z)
			var q := PhysicsRayQueryParameters3D.create(eye, target)
			q.exclude = [player.get_rid()]
			if space.intersect_ray(q).is_empty() and not vegetation.bush_blocks(eye, target):
				var to := p - vt.global_position
				v["wait"] = 1000.0
				v["meter"] = 0.0
				v["face"] = atan2(-to.x, -to.z)
				vt.rotation.y = v["face"]
				return {"v": v, "pos": p}
	return {}


## Pouso noturno: à noite a tropa sai da trilha, acende o fogo, senta,
## e depois de pouco tempo apaga e segue.
func _test_pouso() -> bool:
	var ok := true
	var c := caravans[0]
	# Começa uns 20 m antes do rancho do Piraí (no sentido em que a tropa anda).
	var ri := 2
	var rcum := world.pouso_cum[ri]
	c.place_at((rcum - c.dir * 20.0) / world.trail_length())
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
	var at_rancho := camped and Vector2(c.camp_center.x - world.pouso_points[ri].x, c.camp_center.z - world.pouso_points[ri].z).length() < 1.0
	ok = _check(at_rancho, "a tropa pousa no terreiro do rancho (%s)" % world.pouso_names[ri]) and ok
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
	var t_mula := Time.get_ticks_msec() + 45000
	while Time.get_ticks_msec() < t_mula:
		await get_tree().physics_frame
		if montaria.estado == "parada" and montaria.mule.global_position.distance_to(player.global_position) < 4.0:
			came = true
			break
	if not came:
		print("    mula: estado=%s dist=%.1f pos=%s jogador=%s" % [montaria.estado, montaria.mule.global_position.distance_to(player.global_position), montaria.mule.global_position, player.global_position])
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


## Um material vermelho chapado: serve para descobrir se a malha está sendo
## desenhada (vê-se vermelho) ou se o problema é o material.
func _vermelho() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.0, 0.0)
	return m


func _run_shot() -> void:
	ui.loading.visible = false
	_set_state(State.PLAYING)
	player.enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	day.running = false
	day.hour = float(_args.get("hour", "17.0"))
	day.apply()
	if _args.has("toca"):
		# A toca inteira (fogueira, barraca, caixote), vista de quem chega da trilha.
		var st := sites[int(_args["toca"])]
		st.set_found(true)
		var xf := st.global_transform
		var cp := xf * Vector3(float(_args.get("lado", "1.5")), 0, -float(_args.get("dist", "7.5")))
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, xf * Vector3(-0.6, 0.6, 1.4))
	if _args.has("site"):
		var s := sites[int(_args["site"])]
		if _args.has("reveal"):
			collected[s.index] = true
		var fwd := -s.global_transform.basis.z
		var cam_pos := s.foco_global + fwd * 3.0 + s.global_transform.basis.x * -1.0
		cam_pos.y = world.height_at(cam_pos.x, cam_pos.z)
		player.global_position = cam_pos
		var look := s.foco_global - (cam_pos + Vector3(0, Player.EYE, 0))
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
	dangers_on = _args.has("perigo")
	if _args.has("bicho"):
		# --bicho=garca|curucaca|queroquero|ninho|jararaca|marimbondo|vigia|salteador|onca [--dist=m] [--n=i]
		# (--onca=dorme|espreita escolhe a pose da onça)
		var kind := str(_args["bicho"])
		var nth := int(_args.get("n", "0"))
		var tgt := Vector3.INF
		var look_h := 0.5
		var list: Array[Vector3] = []
		match kind:
			"jararaca":
				for c in perigos.cobras:
					list.append((c["n"] as Node3D).global_position)
				look_h = 0.1
			"marimbondo":
				for w in perigos.ninhos:
					list.append((w["home"] as Vector3))
				look_h = 1.8
			"vigia", "salteador":
				for v in perigos.vigias:
					if v.has("road") == (kind == "salteador"):
						list.append((v["n"] as Node3D).global_position)
				look_h = 1.3
			"onca":
				for o in perigos.oncas:
					o["state"] = str(_args.get("onca", "ronda"))
					perigos._onca_pose(o, 0.0, 0.0)
					list.append((o["n"] as Node3D).global_position)
				look_h = 0.6
			"ninho":
				list.append_array(fauna.nests)
				look_h = 0.0
			_:
				for b in fauna.birds:
					if b["kind"] == kind:
						list.append((b["n"] as Node3D).global_position)
				look_h = 0.9 if kind == "garca" else (0.5 if kind == "curucaca" else 0.3)
		if list.size() > 0:
			tgt = list[nth % list.size()]
			var dist := float(_args.get("dist", "4"))
			var ang := float(_args.get("ang", "0.6"))
			var cp := tgt + Vector3(cos(ang), 0, sin(ang)) * dist
			if kind == "onca":
				var space := get_world_3d().direct_space_state
				for k in 24:
					var a2 := ang + TAU * k / 24.0
					var c2 := tgt + Vector3(cos(a2), 0, sin(a2)) * dist
					var e2 := Vector3(c2.x, world.height_at(c2.x, c2.z) + 1.6, c2.z)
					var t2 := tgt + Vector3(0, 0.6, 0)
					var q := PhysicsRayQueryParameters3D.create(e2, t2)
					if space.intersect_ray(q).is_empty() and not vegetation.bush_blocks(e2 - Vector3(0, 1.0, 0), t2, 1.5) and not vegetation.bush_blocks(e2, t2, 1.5) and world.height_at(c2.x, c2.z) > world.water_level:
						cp = c2
						break
			if kind == "vigia":
				var cvs := _clear_vigia(dist)
				if not cvs.is_empty():
					cp = cvs["pos"]
					tgt = (cvs["v"]["n"] as Node3D).global_position
			cp.y = world.height_at(cp.x, cp.z)
			if fauna:
				fauna.set_process(false)   # parados para a foto
			player.global_position = cp
			_look_from(cp, tgt + Vector3(0, look_h, 0))
			if kind == "vigia" or kind == "salteador" or kind == "onca":
				perigos.set_process(false)
			if kind == "onca":
				# Vira a onça para a câmera.
				var on: Node3D = perigos.oncas[nth % perigos.oncas.size()]["n"]
				var tc := cp - on.global_position
				on.rotation.y = atan2(-tc.x, -tc.z) + float(_args.get("vira", "0.9"))
	if _args.has("hud"):
		vida = int(_args["hud"])
		ui.set_vida(vida, VIDA_MAX)
		ui.set_detect(0.6)
		_flags["carta_lida"] = true
	if _args.has("cheio"):
		enchente.force("cheio")
		_on_flood_changed("cheio")
	if _args.has("rancho"):
		# Da trilha, olhando o rancho i (--dist, --side para afastar/virar).
		var r := ranchos[int(_args["rancho"])]
		var cp := r.global_transform * Vector3(float(_args.get("side", "-6")), 0, -float(_args.get("dist", "16")))
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, r.global_transform * Vector3(0, 1.5, 4.0))
	if _args.has("carta"):
		_show_letter()
		ui.story.visible = true
	if _args.has("page"):
		_show_page(int(_args["page"]))
		ui.story.visible = true
	if _args.has("marco"):
		# Na trilha, alguns metros antes do marco n, olhando para ele.
		var mk := marcos[clampi(int(_args["marco"]) - 1, 0, marcos.size() - 1)]
		var k0 := maxi(world.nearest_trail_index(mk.global_position) - int(_args.get("back", "4")), 0)
		var cp := world.trail[k0]
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, mk.global_position + Vector3(0, 0.5, 0))
	if _args.has("placa"):
		# De frente para a placa da trilha n (1 = começo, 2 = fim), a alguns passos.
		var pl := placas[clampi(int(_args["placa"]) - 1, 0, placas.size() - 1)]
		var fw := -pl.global_basis.z
		var cp := pl.global_position + fw * float(_args.get("dist", "4.0")) + pl.global_basis.x * 1.0
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, pl.global_position + Vector3(0, 1.2, 0))
	if _args.has("escolta"):
		# O Joaquim solto, na toca do Corvo, olhando para o jogador.
		var last := sites[sites.size() - 1]
		var cp := last.global_transform * Vector3(2.5, 0, 6.0)
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_start_escort(true)
		joaquim.rotation.y = atan2(-(cp.x - joaquim.global_position.x), -(cp.z - joaquim.global_position.z))
		_look_from(cp, joaquim.global_position + Vector3(0, 1.3, 0))
	if _args.has("bilhete"):
		# De frente para o bilhete do Corvo da toca indicada (3, 5 ou 7).
		var bn: Node3D = bilhetes.get(int(_args["bilhete"]), bilhetes.values()[0])
		var fw := -bn.global_basis.z
		var cp := bn.global_position + fw * float(_args.get("dist", "1.8"))
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, bn.global_position + Vector3(0, 1.2, 0))
	if _args.has("pista"):
		# Painel do HUD com a pista do pouso indicado.
		_set_flag("carta_lida", true)
		var pk := int(_args["pista"])
		for k in pk:
			stage[k] = 3
		_update_objective()
	if _args.has("reward"):
		var ri := int(_args["reward"])
		stage[ri] = 2
		var r := _camp(ri).get("reward", {}) as Dictionary
		var b := _badge(ri)
		ui.show_reward(str(b.get("icon", "")), str(b.get("title", "")), str(_camp(ri).get("completion_text", "")), r.get("educational_page", r.get("story_unlock", {})) as Dictionary, "A página do diário ficou guardada no diário [Tab].")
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
	if _args.has("pagina"):
		# A página do diário como o jogador a vê: a pintura é a ilustração dela.
		var pi := clampi(int(_args["pagina"]), 0, sites.size() - 1)
		collected[pi] = true
		_open_viewer(pi, State.JOURNAL)
	if _args.has("journal"):
		for i in collected.size():
			collected[i] = i % 3 != 2
		_flags["carta_lida"] = true
		ui.fill_journal(_dados_diario())
		ui.journal.visible = true
	if _args.has("title"):
		ui.hud.visible = false
		ui.show_title(false)
	if _args.has("folha"):
		ui.hud.visible = false
		ui.show_folha(historia.get("folha_rota", {}) as Dictionary, true)
	if _args.has("aba"):
		ui.selecionar_aba(int(_args["aba"]))
	# O salto: a captura mostra a tela do pulso (`--salto`) ou a era nova que
	# nasceu (`--salto --saltoera`, que deixa a cena se refazer).
	# (na cena que já nasceu pelo salto, o salto não repete)
	if _args.has("salto") and not _chegou_pelo_salto:
		_iniciar_salto()
		if _args.has("saltoera"):
			# Quem tira a foto é a cena nova (a que acorda na era nova).
			return
	# A espera da captura: em segundos (`--espera`) ou em quadros (`--frames`).
	if _args.has("espera"):
		await get_tree().create_timer(float(_args["espera"])).timeout
	else:
		var frames := int(_args.get("frames", "120"))
		for f in frames:
			await get_tree().process_frame
	# A imagem sai depois do quadro ter sido desenhado: sem isso, uma cena
	# recriada (o salto) pode sair com o buffer velho em cima.
	for c in get_children():
		if c is Node3D:
			for g in c.get_children():
				if g is MeshInstance3D:
					if _args.has("semagua") and "water" in g.name.to_lower():
						g.visible = false
					if _args.has("semterreno") and c.name == "Terrain" and g.name != "Water":
						g.visible = false
					if _args.has("matvermelho") and c.name == "Terrain" and g.name != "Water":
						(g as MeshInstance3D).set_surface_override_material(0, _vermelho())
	if _args.has("matvermelho") and _grass != null:
		_grass.material_override = _vermelho()
	if _args.has("escala1"):
		# A escala 3D (0,72 no perfil leve) e a cópia da textura de tela: depois
		# de recriar a cena, o desenho 3D sai torto. Teste: escala 1,0.
		get_viewport().scaling_3d_scale = 1.0
	if _args.has("redimensiona"):
		# Redimensionar a janela força o renderizador a refazer o quadro inteiro
		# (teste da teoria do "quadro velho na tela").
		var w := get_window().size
		get_window().size = Vector2i(w.x + 2, w.y + 2)
		for _i in 4:
			await get_tree().process_frame
		get_window().size = w
		for _i in 4:
			await get_tree().process_frame
	if _args.has("aguasimples") and _mats.has("water"):
		# A água simples não usa a textura de profundidade da tela.
		var wm := ShaderMaterial.new()
		wm.shader = load("res://shaders/water_simples.gdshader")
		wm.set_shader_parameter("normal_a", _noise(21, 0.02, 256, true))
		wm.set_shader_parameter("normal_b", _noise(33, 0.03, 256, true))
		_mats["water"] = wm
		for c in get_children():
			if c is Node3D:
				for g in c.get_children():
					if g is MeshInstance3D and "water" in g.name.to_lower():
						(g as MeshInstance3D).set_surface_override_material(0, wm)
	# Se a cena foi mexida (material trocado, nó escondido), a foto tem que
	# sair de um quadro DEPOIS da mudança: a imagem do viewport é a do último
	# quadro desenhado.
	if _args.has("matvermelho") or _args.has("semagua") or _args.has("semterreno") 			or _args.has("escala1") or _args.has("aguasimples") or _args.has("redimensiona"):
		for _i in 6:
			await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(str(_args["shot"]))
	print("Captura salva: ", _args["shot"], "  FPS: ", Engine.get_frames_per_second())
	# --- depuração ---
	if _grass_mat != null:
		print("DEBUGCAPIM tint=", _grass_mat.get_shader_parameter("tint"),
			" grama=", _grass_mat.get_shader_parameter("grama"),
			" vento=", _grass_mat.get_shader_parameter("vento"),
			" noise=", _grass_mat.get_shader_parameter("noise_tex"),
			" player=", _grass_mat.get_shader_parameter("player_pos"),
			" water=", _grass_mat.get_shader_parameter("water_level"),
			" half=", _grass_mat.get_shader_parameter("half_size"),
			" cell=", _grass_mat.get_shader_parameter("cell_res"),
			" grid=", _grass_mat.get_shader_parameter("grid_n"),
			" spacing=", _grass_mat.get_shader_parameter("spacing"),
			" radius=", _grass_mat.get_shader_parameter("radius"))
	if _mats.has("terrain"):
		print("DEBUGTERRENO noise=", (_mats["terrain"] as ShaderMaterial).get_shader_parameter("noise_tex"),
			" water=", (_mats["terrain"] as ShaderMaterial).get_shader_parameter("water_level"))
	if _noise_tex != null:
		var ni := _noise_tex.get_image()
		print("DEBUGRUIDO pronto=", ni != null,
			" larg=", _noise_tex.get_width(), " alt=", _noise_tex.get_height(),
			" seamless=", _noise_tex.seamless)
		if ni != null:
			var px := ni.get_pixel(int(ni.get_width() / 2), int(ni.get_height() / 2))
			print("DEBUGRUIDO pixel=", px)
	var n_chunks := 0
	var n_superficies := 0
	for c in get_children():
		if c is Node3D and c.name == "Terrain":
			for g in c.get_children():
				if g is MeshInstance3D:
					n_chunks += 1
					n_superficies += (g as MeshInstance3D).mesh.get_surface_count() if (g as MeshInstance3D).mesh else -1
	var vp := get_viewport()
	var arvore := 0
	var nomes := ""
	for child in get_tree().root.get_children():
		arvore += 1
		nomes += child.name + "/" + child.get_class() + " "
	print("DEBUGARVORE raiz=", arvore, " ", nomes)
	var cam := player.camera
	print("DEBUGCAM campos=", cam.global_position, " xf=", cam.global_transform.basis,
		" rot=", cam.global_rotation, " proj=", cam.projection,
		" fov=", cam.fov, " keep=", cam.keep_aspect, " near=", cam.near, " far=", cam.far)
	var chao := Vector3(player.global_position.x, world.height_at(player.global_position.x, player.global_position.z), player.global_position.z)
	print("DEBUGPROJ chao=", chao, " -> tela=", cam.unproject_position(chao),
		" frente=", cam.unproject_position(cam.global_position + cam.global_transform.basis.z * -10.0),
		" atras=", cam.unproject_position(cam.global_position + cam.global_transform.basis.z * 10.0),
		" atras_e_baixo=", cam.unproject_position(cam.global_position + cam.global_transform.basis.z * 10.0 - Vector3.UP * 10.0))
	print("DEBUGPLAYER rot=", player.rotation, " head=", player.head.rotation, " headpos=", player.head.position)
	var cam2 := player.camera
	var visiveis := 0
	var total := 0
	for c in get_children():
		if c is Node3D and c.name == "Terrain":
			for g in c.get_children():
				if g is MeshInstance3D:
					total += 1
					var mi := g as MeshInstance3D
					var ctr := mi.global_transform * mi.mesh.get_aabb().get_center()
					if cam2.is_position_visible(ctr):
						visiveis += 1
	print("DEBUGFRUSTUM visiveis=", visiveis, " de ", total)
	for c in get_children():
		if c is Node3D and c.name == "Terrain":
			var k := 0
			for g in c.get_children():
				if g is MeshInstance3D and k < 4:
					var mi2 := g as MeshInstance3D
					var ctr2 := mi2.global_transform * mi2.mesh.get_aabb().get_center()
					print("DEBUGBLOCO ", mi2.global_position, " aabb=", mi2.mesh.get_aabb(),
						" visivel=", cam2.is_position_visible(ctr2))
					k += 1
	print("DEBUGTAM vp=", vp.size, " visrect=", vp.get_visible_rect(),
		" janela=", DisplayServer.window_get_size(), " tela=", get_window().size,
		" escala3d=", vp.scaling_3d_scale, " modo3d=", vp.scaling_3d_mode,
		" posjanela=", DisplayServer.window_get_position(),
		" content=", get_window().content_scale_size, " contentm=", get_window().content_scale_mode)
	print("DEBUGCHUNKS ", n_chunks, " superficies=", n_superficies,
		" jogador=", player.global_position, " altura=", world.height_at(player.global_position.x, player.global_position.z))
	if _env != null:
		print("DEBUGENV bg=", _env.background_mode, " bgenergy=", _env.background_energy_multiplier,
			" fog=", _env.fog_enabled, " fcor=", _env.fog_light_color,
			" fdens=", _env.fog_density, " fsky=", _env.fog_sky_affect,
			" faer=", _env.fog_aerial_perspective, " fheight=", _env.fog_height,
			" fhdens=", _env.fog_height_density, " fogmode=", _env.fog_mode,
			" amb=", _env.ambient_light_source, " ambsky=", _env.ambient_light_sky_contribution,
			" ambener=", _env.ambient_light_energy, " ambcor=", _env.ambient_light_color,
			" tone=", _env.tonemap_exposure, " bri=", _env.adjustment_brightness,
			" sat=", _env.adjustment_saturation, " glow=", _env.glow_enabled,
			" ssao=", _env.ssao_enabled)
	for l in get_children():
		if l is DirectionalLight3D:
			print("DEBUGLUZ ", l.name, " energia=", l.light_energy,
				" cor=", l.light_color, " sombra=", l.shadow_enabled,
				" dir=", l.global_transform.basis.z)
	get_tree().quit()
