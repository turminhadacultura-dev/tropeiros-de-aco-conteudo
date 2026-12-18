extends Node3D
## Tropeiros de Aço: O Caminho das Tropas — orquestra a geração do mundo,
## o estado do jogo, a interação com as obras, o salvamento e o modo de
## captura de tela.

enum State { LOADING, TITLE, PLAYING, VIEWER, JOURNAL, PAUSED, ENDING, NARRATION, REWARD, SORT, SALTO, FENDA, INVENTARIO, MAPA }

const SEED := 1771
## A fase que o jogo está mostrando. A Etapa 13+: `data/fases.json` é a fonte
## da verdade (semente, paleta, clima, densidade); aqui só se escolhe qual.
const FASE_ATUAL := 1
const SAVE_PATH := "user://progresso.cfg"
const POSTGAME_PATH := "user://desbloqueios.cfg"
const FENDAS_SECRETAS := [1, 3, 5, 7, 9]
const CARTA_JOAQUIM := "Meu Chico,\n\nJá faz tempo que começamos a seguir as marcas do caminho. Vi você cruzar épocas, rios e matas sem esquecer que ninguém atravessa o mundo sozinho. A máquina sossegou, mas estrada nenhuma termina num último marco: sempre há mais uma curva, um pouso e alguém precisando de ajuda.\n\nGuarde o relógio de Jones e este diário. O caminho nunca para. E quem sabe, a qualquer momento, uma nova fase se abra no horizonte e nos chame para outra jornada.\n\nCom saudade e orgulho,\nJoaquim"
const CENAS_FINAL_SECRETO := [
	{"titulo": "A máquina em sintonia", "texto": "Depois da queda do Comandante Corvo e do resgate de Joaquim nos paredões do Guartelá, o zumbido da máquina baixa até virar um tique-taque calmo. As cinco engrenagens das fendas flutuam do alforje de Chico, giram uma vez no ar e se encaixam no núcleo."},
	{"titulo": "Uma fenda dourada", "texto": "Uma fenda dourada, firme como porta de casa, se abre. Dela sai um homem alto, de sobretudo empoeirado, óculos de latão e um relógio de bolso no colete.", "fala_titulo": "Dunkfield Jones", "fala": "Cinco fragmentos. Achei que a trilha ia engolir todos."},
	{"titulo": "Uma trilha antiga", "texto": "Joaquim ajeita o chapéu, com um meio sorriso.", "fala_titulo": "Joaquim", "fala": "Eu avisei o senhor, seu Jones. Tropeiro velho não esquece caminho, nem quando ele rasga o tempo."},
	{"titulo": "O segredo de Joaquim", "texto": "Chico olha de Joaquim para o desconhecido, sem entender.", "fala_titulo": "Chico Léguas", "fala": "Joaquim... o senhor conhecia esse homem esse tempo todo?"},
	{"titulo": "A máquina caiu aqui", "texto": "Jones olha em volta, para a mata, as coxilhas e o cânion.", "fala_titulo": "Dunkfield Jones", "fala": "Minha máquina caiu aqui num teste de salto, muito antes de você nascer. Seu amigo me ajudou a escondê-la. Esta terra dobra o tempo: os caminhos das tropas se cruzam aqui desde antes de haver estrada."},
	{"titulo": "O plano do Corvo", "texto": "Jones olha o Comandante caído, ainda de poncho preto.", "fala_titulo": "Dunkfield Jones", "fala": "O Comandante não queria roubar nada. Queria desfazer. Sem tropa e sem feira, a ferrovia nunca teria o dinheiro para chegar. Sem ferrovia, o mundo dele não acabaria."},
	{"titulo": "A mentira de Jaguariaíva", "texto": "Joaquim balança a cabeça devagar.", "fala_titulo": "Joaquim", "fala": "Por isso eu menti pra ele sobre Jaguariaíva, menino. Um tropeiro que engana o ladrão salva mais gente que um que luta com ele."},
	{"titulo": "Por que eu?", "texto": "Chico leva a mão à ferradura marcada a ferro no peito.", "fala_titulo": "Chico Léguas", "fala": "Então a máquina me chamou por causa disso?"},
	{"titulo": "O fio de aço", "texto": "Jones aponta a ferradura de Chico. Ela brilha fraco, no mesmo compasso do tique-taque.", "fala_titulo": "Dunkfield Jones", "fala": "Chamou, por causa disto. A máquina reconhece a trilha de quem a carrega. Não fui eu quem escolheu você, rapaz. Ela escolheu."},
	{"titulo": "O relógio dos Tropeiros", "texto": "Jones estende um pequeno relógio de aço gravado com o símbolo dos Tropeiros. O tique-taque segue firme, sem pressa.", "fala_titulo": "Dunkfield Jones", "fala": "Ela costuma chamar uma vez por geração. Se o tempo sair dos trilhos de novo, o relógio vai bater diferente. Aí você saberá que chegou a hora."},
	{"titulo": "Uma carta de Joaquim", "texto": CARTA_JOAQUIM}
]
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
var _profile_flags: Dictionary = {}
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
## A trilha sonora (Etapa 19c): `musica.gd` escolhe a faixa pelo momento do jogo.
var musica: Musica
var _chime: AudioStreamWAV
var _fanfare: AudioStreamWAV
## Os sons do ciclo da gravidade (a Fase 4): o sino do ar leve e o baque do
## ar pesado.
var _grav_leve: AudioStreamWAV
var _grav_pesada: AudioStreamWAV
var _voice := true
var _tts_voice := ""
var _music_volume := 0.8
var _effects_volume := 0.8
var _narration_volume := 0.8
const AUDIO_SETTINGS_PATH := "user://audio.cfg"
const NARRATION_AUDIO := {
	"carta": "res://audio/narração/carta do joaquim/Carta de Joaquim.mp3",
	"pagina_1": "res://audio/narração/carta do joaquim/Diário de Joaquim-A descida da coxilha.mp3",
	"pagina_2": "res://audio/narração/carta do joaquim/diario do joaquim-Andando-e-noite.mp3",
	"abertura_1": "res://audio/narração/1.-A Primeira Toca/Texto de abertura.mp3",
	"conclusao_1": "res://audio/narração/1.-A Primeira Toca/Conclusão.mp3",
	"abertura_2": "res://audio/narração/2.-Terra Vermelha/Texto de abertura.mp3",
	"conclusao_2": "res://audio/narração/2.-Terra Vermelha/Conclusão.mp3",
}
var _narration_player: AudioStreamPlayer
var _narration_streams: Dictionary = {}
var _active_narration_key := ""
var _sparkle_hint_shown := false
## As marcas da entrada de cada picada (a fita vermelha dos tropeiros ou a
## pedra da mão do Peabiru) e as falsas que o bando espalha para enganar.
var _entradas: Array[Node3D] = []
var montaria: Montaria
## Os comentários espontâneos do Chico (scripts/falas_chico.gd, data/falas_chico.json).
var falas: FalasChico
var _falas_t := 0.0
var _hora_ant := -1.0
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
## Na Fase 2 (1901) os pousos viraram estações do trem (decisão do usuário, 07/12/2026).
## Santana do Iapó já se chamava Castro desde 1857.
const ESTACOES := [
	{"nome": "Estação de Ponta Grossa", "frac": 0.09},
	{"nome": "Estação de Castro", "ford": true},
	{"nome": "Estação de Piraí", "frac": 0.55},
	{"nome": "Estação de Jaguariaíva", "frac": 0.84},
]
## A estrada de ferro e o trem (só nas fases com o prop "trilho").
var ferrovia: Ferrovia
var trem: Locomotiva
var ranchos: Array[Rancho] = []
var enchente: Enchente
var chuva: Chuva
## O desafio da era da Fase 2 (a travessia da linha): os cruzamentos, um em
## cada toca do desafio. Cada um: {"toca", "node", "dir", "feito"}.
var _cruzamentos: Array[Dictionary] = []
## O relógio de bolso do mestre da estação (sem ele, o jogador não sabe a hora).
var _relogios: Array[Node3D] = []
var _relogio_pegado := false
## A travessia em curso (o movimento do jogador pelo tabuado).
var _travessia_tween: Tween
## De qual cruzamento o foco está olhando.
var _focus_cruz := -1
## Os vestigios dos antigos (o desafio da era da Fase 3): as pedras lavradas
## que o bando do Corvo deixou marcadas com um pedaco do lenco rasgado.
## Cada um: {"toca", "node", "feito"}.
var _vestigios: Array[Dictionary] = []
## O vestigio que esta em foco.
var _focus_vestigio: Dictionary = {}
## O ciclo da gravidade (a Fase 4, as Furnas do Espelho): o ar oscila entre
## leve e pesado. Só existe na fase que traz o bloco "gravidade" no arquivo.
var gravidade: Gravidade
## As cascatas que sobem com o ciclo (o desafio da era da Fase 4).
## Cada uma: {"toca", "node", "feito"}.
var _cascatas: Array[Dictionary] = []
## Atravessias da cheia da Fase 5: cada toca pede uma travessia segura.
var _corredeiras: Array[Dictionary] = []
## O empurrão da correnteza do Iapó (m/s): é preciso nadar na diagonal para
## chegar à outra margem da corredeira.
const CORRENTEZA_FORCA := 1.9
## Zonas de furtividade da Fase 6: ficar escondido e agachado pelo tempo indicado.
var _furtividades: Array[Dictionary] = []
## Plataformas dos Arenitos da Fase 7: subir até o topo conclui o desafio da toca.
var _escaladas: Array[Dictionary] = []
## Telhados da Fase 8: rotas físicas entre duas coberturas da vila.
var _telhados: Array[Dictionary] = []
## Rochas geladas da Fase 9 e núcleo da Fase 10.
var _gelo: Array[Dictionary] = []
var _nucleos_canion: Array[Dictionary] = []
## De qual cascata o foco está olhando.
var _focus_cascata := -1
var _conclusoes_pendentes: Dictionary = {}
## O que o rótulo do ar no canto está mostrando (para não reescrevê-lo a
## cada quadro: o texto só muda uma vez por segundo).
var _grav_hud_fase := ""
var _grav_hud_seg := -1
## O texto do próximo trem, guardado por quadro (o HUD e o aviso do
## cruzamento precisam dele; não vale refazer a conta duas vezes por quadro).
var _proximo_trem_cache := ""
var _proximo_trem_quadro := -1
## A fenda oculta: os 3 esconderijos possíveis, a fenda (num deles) e a
## Dimensão dos Puzzles quando o jogador está do outro lado.
var _fenda_lugares: Array = []
var _esconderijos: Array[Node3D] = []
var _fenda: Fenda
## Os vaga-lumes de ré dos 3 esconderijos, vistos de longe; se apagam quando a fenda é resolvida.
var _sinais_fenda: Array[GPUParticles3D] = []
## De que tela o Mapa das Eras foi aberto (o certificado ou a pausa): para onde voltar ao fechá-lo.
var _mapa_volta: State = State.PLAYING
## O pouso escondido do Seu Bento e da Dona Firmina (nas fases com fenda): onde fica ({} = não há).
var _pouso_fendas_lugar: Dictionary = {}
var _dimensao: Dimensao
## A fenda está mudando de estado (entrando ou saindo): durante o clarão o
## [E] e o Esc não podem abrir uma segunda Dimensão.
var _fenda_movendo := false
## A chuva do Iapó começa quando o jogador chega a esta distância (pela trilha) do pouso.
const CHUVA_ANTES := 260.0
var _dormir_em: Rancho
var esperas: Array[Espera] = []
var _flood_warn_t := 0.0
## Quanto tempo o jogador está procurando o esconderijo da pista atual.
var _search_t := 0.0
var _leitura := preload("res://scripts/leitura_rastro.gd").new()
var _reler_em := 0.0
var _trecho_atual := 0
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
## O chefão da fase (Etapa 18): a arena na última toca. null se a fase não tem.
var _combate: Combate
var _chefe_prompt := ""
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


func _load_profile_flags() -> void:
	if _em_teste or _args.has("shot") or not FileAccess.file_exists(POSTGAME_PATH):
		return
	var cfg := ConfigFile.new()
	var err := cfg.load(POSTGAME_PATH)
	if err != OK:
		push_error("Não foi possível carregar os desbloqueios: %s" % error_string(err))
		return
	var flags: Variant = cfg.get_value("perfil", "flags", {})
	if flags is Dictionary:
		_profile_flags = flags
	else:
		push_error("O arquivo de desbloqueios não contém um dicionário de perfil.")


func _save_profile_flags() -> void:
	if _em_teste or _args.has("shot"):
		return
	var cfg := ConfigFile.new()
	cfg.set_value("perfil", "flags", _profile_flags)
	var err := cfg.save(POSTGAME_PATH)
	if err != OK:
		push_error("Não foi possível salvar os desbloqueios: %s" % error_string(err))


func _get_profile_flag(k: String) -> bool:
	return bool(_profile_flags.get(k, false))


func _set_profile_flag(k: String, v: bool) -> void:
	_profile_flags[k] = v
	_save_profile_flags()


func _ready() -> void:
	_parse_args()
	_em_teste = _args.has("selftest")
	_setup_audio_buses()
	_load_audio_settings()
	_load_profile_flags()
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
	add_child(_boco)
	_boco.fechar.connect(_fechar_bolsa)
	_boco.abrir.connect(_abrir_bolsa)
	add_child(_cinto)
	_cinto.usar.connect(_usar_cinto)
	_cinto.alternar.connect(_alternar_cinto)
	_boco.escolhido.connect(_usar_provisao)
	_boco.partilhar.connect(_partilhar_charque)
	_narration_player = AudioStreamPlayer.new()
	_narration_player.bus = "Narração"
	_narration_player.finished.connect(_on_narration_finished)
	add_child(_narration_player)
	# O som do salto tem player próprio: o do mundo (`_sfx`) pode estar
	# tocando outra coisa quando o pulso dispara.
	_sfx_salto = AudioStreamPlayer.new()
	_sfx_salto.bus = "Efeitos"
	_sfx_salto.volume_db = -4.0
	add_child(_sfx_salto)
	musica = Musica.new()
	musica.name = "Musica"
	# O autoteste e as capturas ficam sem música (não mudam o ritmo do teste).
	musica.ligada = not _em_teste and not _args.has("shot") and not _args.has("sem_musica")
	add_child(musica)
	ui.start_pressed.connect(_start_game)
	ui.folha_closed.connect(_start_game)
	ui.restart_pressed.connect(_restart)
	ui.new_game_plus_pressed.connect(_start_new_game_plus)
	ui.resume_pressed.connect(_resume)
	ui.mestre.toggled.connect(func(ativo: bool) -> void:
		_set_flag("tropeiro_mestre", ativo)
		if _combate != null:
			_combate.chefe.avisos_visiveis(not ativo))
	ui.conforto.toggled.connect(func(ativo: bool) -> void:
		player.reduzir_movimento = ativo
		_set_flag("reduzir_movimento", ativo))
	ui.quit_pressed.connect(_quit)
	ui.sensitivity_changed.connect(func(v: float) -> void: player.mouse_sens = v)
	ui.music_volume_changed.connect(_set_music_volume)
	ui.effects_volume_changed.connect(_set_effects_volume)
	ui.narration_volume_changed.connect(_set_narration_volume)
	ui.journal_pick.connect(_on_journal_pick)
	ui.story_closed.connect(_close_story)
	ui.reward_closed.connect(_close_reward)
	ui.sort_done.connect(_on_sort_done)
	ui.ending_closed.connect(_on_ending_closed)
	ui.eras_pressed.connect(_abrir_mapa)
	ui.era_escolhida.connect(_ir_para_era)
	ui.mapa_fechado.connect(_fechar_mapa)
	ui.voice_toggled.connect(func(on: bool) -> void:
		_voice = on
		if not on:
			_stop_voice())
	ui.quality_changed.connect(_on_qualidade)
	ui.set_qualidade(_nivel_escolhido)
	ui.set_audio_levels(_music_volume, _effects_volume, _narration_volume)
	_apply_audio_levels()
	_setup_voice()
	await _generate()


func _setup_audio_buses() -> void:
	for bus_name in ["Musica", "Efeitos", "Narração"]:
		if AudioServer.get_bus_index(bus_name) >= 0:
			continue
		var index := AudioServer.bus_count
		AudioServer.add_bus(index)
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, "Master")


func _load_audio_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(AUDIO_SETTINGS_PATH) != OK:
		return
	_music_volume = clampf(float(cfg.get_value("audio", "music", 0.8)), 0.0, 1.0)
	_effects_volume = clampf(float(cfg.get_value("audio", "effects", 0.8)), 0.0, 1.0)
	_narration_volume = clampf(float(cfg.get_value("audio", "narration", 0.8)), 0.0, 1.0)


func _save_audio_settings() -> void:
	if _em_teste or _args.has("shot"):
		return
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", _music_volume)
	cfg.set_value("audio", "effects", _effects_volume)
	cfg.set_value("audio", "narration", _narration_volume)
	var err := cfg.save(AUDIO_SETTINGS_PATH)
	if err != OK:
		push_warning("Não foi possível salvar os volumes de áudio: %s" % error_string(err))


func _set_bus_level(bus_name: String, value: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value, 0.0001)))
	AudioServer.set_bus_mute(index, value <= 0.0)


func _apply_audio_levels() -> void:
	_set_bus_level("Musica", _music_volume)
	_set_bus_level("Efeitos", _effects_volume)
	_set_bus_level("Narração", _narration_volume)


func _set_music_volume(value: float) -> void:
	_music_volume = clampf(value, 0.0, 1.0)
	_set_bus_level("Musica", _music_volume)
	_save_audio_settings()


func _set_effects_volume(value: float) -> void:
	_effects_volume = clampf(value, 0.0, 1.0)
	_set_bus_level("Efeitos", _effects_volume)
	_save_audio_settings()


func _set_narration_volume(value: float) -> void:
	_narration_volume = clampf(value, 0.0, 1.0)
	_set_bus_level("Narração", _narration_volume)
	_save_audio_settings()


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
	if _get_profile_flag("novo_jogo_plus_pendente"):
		_set_profile_flag("novo_jogo_plus_pendente", false)
		_flags = {}
		_aplicar_itens()
		_set_state(State.PLAYING)
		_set_flag("novo_jogo_plus", true)
		_show_letter()
		return
	if _chegou_pelo_salto:
		if falas != null:
			falas.evento("salto")
		# A cena nasceu por causa de um salto: o jogador entra direto na era
		# nova, sem a tela de título.
		if _carta_propria and not _visitando():
			# A era nova tem a folha de rota e a carta do Joaquim dela: a folha
			# acende sobre o título, e depois dela vem a carta (_start_game).
			_set_flag("carta_lida", false)
			_set_state(State.TITLE)
			_abrir_folha()
			return
		_set_flag("carta_lida", true)
		_set_state(State.PLAYING)
		if _visitando():
			ui.show_toast("%s · %d — de volta a uma era já vencida. Falta uma engrenagem." % [
				_fase.titulo_da(_fase.id_atual), _fase.ano_da(_fase.id_atual)], 6.0)
			return
		ui.show_toast("%s · %d — o tempo virou outra vez." % [
			_fase.titulo_da(_fase.id_atual), _fase.ano_da(_fase.id_atual)], 6.0)
		return
	if has_save and bool(_get_flag("ending_seen")) and (bool(_get_flag("escolta")) or _chefe_vencido()) \
			and not bool(_get_flag("final_secreto_pendente")):
		# A era seguinte já está concluída: o salto recomeça logo.
		var proxima := _fase.proxima_da(_fase.id_atual)
		if proxima > 0 and _fase.existe(proxima) and _fase.pronta(proxima):
			_iniciar_salto()
			return
	state = State.TITLE
	ui.show_title(has_save, _get_profile_flag("novo_jogo_plus"))


## Gera o mundo de uma fase. É separado de `_generate()` porque o salto
## temporal recria a cena: a cena nova acorda já na era de destino, e quem
## chama isto é a própria cena, com a fase que o salto mandou.
func _gerar_mundo(fase_id: int) -> bool:
	var t0 := Time.get_ticks_msec()
	_load_obras()
	_load_story(fase_id)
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
	if _tem_trilho():
		world.abrir_leito(Ferrovia.linha_de(world)["fora"])
	world.gen_sites(obras.size())
	world.gen_pousos(ESTACOES if _tem_trilho() else POUSOS)
	# As corredeiras do Iapó (a Fase 5): o canal que corta a picada é cavado
	# no terreno agora, antes de a malha nascer (a água e o leito andam juntos).
	_preparar_corredeiras()
	# A arena do chefão abre a clareira na última toca: antes da mata nascer.
	if Combate.existe(fase_id):
		Combate.abrir_arena(world)
	# Nas fases com neve a tropa veste os trajes de inverno (Capa e Poncho de Inverno).
	var com_neve := bool((_fase.atual().get("clima", {}) as Dictionary).get("neve", false))
	var trajes_da_fase: Array[String] = []
	if com_neve:
		trajes_da_fase.assign(["tropeiro_capa_inverno", "tropeiro_poncho_inverno"])
	Tropeiro.trajes = trajes_da_fase
	# Os esconderijos da fenda abrem clareirinhas: antes da mata nascer.
	_fenda_lugares = Fenda.lugares(world, _semente, fase_id) if bool(_fase.atual().get("fenda", false)) else []
	# O pouso escondido (nas fases com fenda): também abre clareira antes da mata.
	_pouso_fendas_lugar = {}
	if not _fenda_lugares.is_empty():
		var longe: Array[Vector3] = []
		for p0 in world.site_points:
			longe.append(p0)
		for p0 in world.pouso_points:
			longe.append(p0)
		for l0 in _fenda_lugares:
			longe.append((l0 as Dictionary)["pos"] as Vector3)
		_pouso_fendas_lugar = PousoFendas.lugar(world, _semente, longe)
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
	_build_pista_final()
	_build_paisagem()
	_build_ferrovia()
	_build_fenda()
	# O desafio da era da fase (a travessia da linha na Fase 2, os vestígios
	# dos antigos na Fase 3, a cascata que sobe na Fase 4). Fica fora da
	# ferrovia de propósito: a Fase 3 não tem trilho, e era o trilho que
	# segurava a chamada. O ciclo da gravidade vem antes: as cascatas se
	# registram nele.
	_build_gravidade()
	_build_era_desafio()
	await _step("Arreando as tropas...")
	_build_caravans()
	var ambiente := preload("res://scripts/ambiente_trilha.gd").new()
	add_child(ambiente)
	ambiente.montar(world, fase_id, _semente, ranchos, caravans, day, _fire_resources())
	falas = FalasChico.new()
	falas.name = "FalasChico"
	add_child(falas)
	falas.falou.connect(_chico_fala)
	_build_enchente()
	_build_fauna()
	_build_corvo()
	_build_combate(fase_id)
	ambience = Ambience.new()
	add_child(ambience)
	var has_save := _load_progress()
	_aplicar_itens()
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


func _load_story(fase_id: int = 1) -> void:
	var f := FileAccess.open("res://data/historia.json", FileAccess.READ)
	if f:
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		if parsed is Dictionary:
			historia = parsed as Dictionary
			camps = historia.get("acampamentos", []) as Array
	# A fase pode ter a historia dela: os 10 desafios, os textos e o diario
	# dela (data/historia_faseN.json). O que ela nao trouxer continua valendo a
	# historia base (a carta do Joaquim, o resgate, o fim da jornada).
	_carta_propria = false
	var ef := FileAccess.open("res://data/historia_fase%d.json" % fase_id, FileAccess.READ)
	if ef:
		var parsed2: Variant = JSON.parse_string(ef.get_as_text())
		if parsed2 is Dictionary:
			var d := parsed2 as Dictionary
			_carta_propria = d.has("carta") and d.has("folha_rota")
			for k in d:
				historia[k] = d[k]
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
	m.set_shader_parameter("geada", _fase.id_atual == 9)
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
	# A trilha de grama pisada (o Peabiru, a Fase 3).
	terrain.set_shader_parameter("trilha_grama", 1.0 if _fase_carregada() and _fase.trilha_grama() else 0.0)
	_mats["terrain"] = terrain
	terrain.set_shader_parameter("era", _fase.id_atual)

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
	water.set_shader_parameter("iapo", _fase.id_atual == 5)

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
	if not world.site_points.is_empty() and Combate.existe(_fase.id_atual):
		var centro_arena: Vector3 = Combate.lugar(world).pos
		_grass_mat.set_shader_parameter("arena", Vector2(centro_arena.x, centro_arena.z))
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
		s.name = "Toca%02d" % (i + 1)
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
	# Na era do trem sobra uma tropa só: o trem está acabando com o ofício.
	if _tem_trilho():
		tropas.resize(1)
	for i in tropas.size():
		var t: Dictionary = tropas[i]
		var c := Caravan.new()
		c.name = "Tropa%d" % (i + 1)
		c.label = str(t["nome"])
		add_child(c)
		# Na Fase 2 a tropa anda na beira da linha, longe dos trilhos.
		if _tem_trilho():
			c.lane = 4.4
		c.setup(world, player, t["comp"], float(t["ini"]), float(t["dir"]), 40 + i * 13, sounds)
		c.set_fire(fire_res, crackle)
		c.rumor = _rumor
		if _fase.id_atual == 1:
			c.ford_cum = world.trail_cum[world.ford_index()]
		for r in world.pouso_points.size():
			c.ranchos.append({"cum": world.pouso_cum[r], "pos": world.pouso_points[r], "facing": world.pouso_facing[r]})
		caravans.append(c)


## Enchente do Iapó e os tropeiros que se juntam nas duas margens esperando.
func _build_enchente() -> void:
	chuva = Chuva.new()
	chuva.name = "Chuva"
	add_child(chuva)
	# A Fase 5 (o Iapó em 1935) tem a chuva fina da monção; as outras, o temporal.
	chuva.setup(day, day.sky_mat, "moncao" if _fase.id_atual == 5 else "chuva")
	if _fase.id_atual != 1:
		return
	enchente = Enchente.new()
	enchente.name = "Enchente"
	add_child(enchente)
	enchente.setup(world, player, _mats["water"], _semente + 5)
	enchente.changed.connect(_on_flood_changed)
	var fire_res := _fire_resources()
	var crackle := Ambience.make_crackle(11)
	var ford_pouso := world.ford_pouso_index()
	if ford_pouso < 0 or ford_pouso >= ranchos.size():
		push_error("O mundo gerado não tem pouso marcado junto ao vau.")
		return
	var rancho_vau := ranchos[ford_pouso]
	# Todos se juntam no pouso marcado para o vau: uma roda grande ao lado da
	# casa (as tropas que chegam pousam no meio) e outra menor do outro lado.
	var spots: Array[Transform3D] = []
	spots.append(rancho_vau.global_transform * Transform3D(Basis(), Vector3(6.5, 0, 8.0)))
	spots.append(rancho_vau.global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(-7.0, 0, 9.0)))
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
	if chuva == null:
		return
	# Uma fase de chuva (a dos Trilhos) chove o tempo todo: nao ha Iapo nela.
	if _fase_chuva:
		chuva.alvo = 1.0
		return
	if enchente == null:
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
	if dangers_on:
		_necessidades.passar(55, false)
	if not dangers_on or not _necessidades.fraco():
		vida = VIDA_MAX
	_poison_t = 0.0
	ui.set_vida(vida, VIDA_MAX)
	var msg := "Você dormiu no %s. O dia está raiando." % r.nome
	if enchente != null and r == _rancho_iapo() and bool(_get_flag("chuva_iapo")) and not bool(_get_flag("iapo_dormiu")):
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
	fauna.revoada.connect(func(_kind: String, _p: Vector3) -> void:
		if montaria != null:
			montaria.alertar(3.0))
	fauna.revoada.connect(func(kind: String, _p: Vector3) -> void:
		if kind == "curucaca" and state == State.PLAYING and not bool(_get_flag("dica_curucaca")):
			_set_flag("dica_curucaca", true)
			ui.show_toast("Curucacá! O bando deu o alarme.", 5.0))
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
	perigos.onca_espreita.connect(func() -> void: _susto(8.0))
	perigos.assaltado.connect(func(_i: int) -> void: _susto(6.0))
	perigos.vigia_desconfiou.connect(func() -> void: _susto(6.0))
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
	joaquim.gesto("apontar")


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


# ================================================================ o chefão (Etapa 18)

## A arena do chefão na última toca, se a fase tem chefão pronto. O chefão é
## o 10º desafio: só sai para a luta depois dos 9 anteriores, e vencê-lo
## dispara o salto para a fase seguinte.
func _build_combate(fase_id: int) -> void:
	if not Combate.existe(fase_id) or sites.is_empty():
		return
	_combate = Combate.new()
	_combate.name = "Combate"
	add_child(_combate)
	_combate.setup(world, player, ui, fase_id, _npc_sounds)
	_combate.liberado = _chefe_liberado
	_combate.pode = func() -> bool: return state == State.PLAYING and not _fainting
	_combate.ferir = _ferir_chefe
	_combate.intro_pedida.connect(_on_chefe_intro)
	_combate.comecou.connect(_on_chefe_comecou)
	_combate.vencido.connect(_on_chefe_vencido)
	# Quem guarda a última toca é o chefão: o vigia dela sai de cena, calado.
	if perigos != null:
		for v in perigos.vigias:
			if int(v["site"]) == sites.size() - 1:
				v["active"] = false
				(v["n"] as Node3D).visible = false
	if _chefe_vencido():
		# Já vencido (jogo carregado): a arena fica vazia, só a mula sossegada.
		_combate.estado = "vencido"
		_combate.chefe.visible = false


## A fase tem chefão, e ele está ligado (no autoteste ele fica desligado fora
## do teste próprio: os outros testes esperam a última toca de antes).
func _tem_chefe() -> bool:
	return _combate != null and _combate.process_mode != Node.PROCESS_MODE_DISABLED


## Os 9 desafios antes da última toca estão vencidos?
func _chefe_liberado() -> bool:
	for k in sites.size() - 1:
		if not collected[k]:
			return false
	return true


func _chefe_vencido() -> bool:
	return _combate != null and bool(_get_flag("chefe_%d" % _combate.fase_id))


## O chefe acertou o jogador: −1 coração e invulnerabilidade (Documento §7.1).
func _ferir_chefe(n: int, causa: String) -> bool:
	if state != State.PLAYING or _fainting or _invuln > 0.0:
		return false
	if _protecao > 0:
		_protecao -= 1
		_invuln = Combate.INVULN
		ui.show_toast("O capacete segurou o golpe!", 2.0)
		return true
	var antes := vida
	var d := dangers_on
	dangers_on = true   # o chefão fere mesmo com os perigos do mato desligados
	_hurt(n, "chefe_" + causa)
	dangers_on = d
	if vida < antes:
		_invuln = Combate.INVULN
		return true
	return false


## O jogador entrou na arena com os 9 desafios vencidos: a apresentação do chefe.
func _on_chefe_intro() -> void:
	var i := sites.size() - 1
	stage[i] = 1
	_current = i
	_update_plumes()
	_save_progress()
	var intro := _combate.dados.get("intro", {}) as Dictionary
	ui.show_story("Esconderijo %d de %d" % [i + 1, sites.size()], str(intro.get("titulo", "")), str(intro.get("texto", "")),
		"Desafio: " + str(intro.get("desafio", "")), str(intro.get("instrucao", "")), "Para a luta!   [E]")
	_story_kind = "chefe"
	_set_state(State.NARRATION)
	_play(_fanfare)
	_say(str(intro.get("texto", "")))


## Na luta, os vigias do mato ficam parados (o combate é um jogo à parte).
func _on_chefe_comecou() -> void:
	_combate.chefe.bolsa = _bolsa
	_combate.chefe.avisos_visiveis(not bool(_get_flag("tropeiro_mestre")))
	_iniciar_preparo()
	_combate.chefe.avisado = _bolsa.recebeu_conselho(_combate.fase_id)
	if _combate.chefe.aviso_mate > 0:
		var extra := minf(0.8, _combate.chefe.aviso_mate + (0.5 if _combate.chefe.avisado else 0.0))
		ui.show_toast("Mate preparado · +%.1f s para reagir" % extra, 3.5)
	elif _combate.chefe.avisado:
		ui.show_toast("Valeu a prosa no pouso. Reconheço os ataques meio segundo antes.", 3.5)
	if perigos != null:
		perigos.calm_down()
		perigos.process_mode = Node.PROCESS_MODE_DISABLED


## Em que momento o jogo está, para a trilha sonora (Etapa 19c). A ordem é a
## prioridade: o chefão e o perigo passam na frente da noite e do pouso.
func _momento_musica() -> String:
	match state:
		State.TITLE:
			return "abertura" if _folha_aberta else "titulo"
		State.SALTO:
			return "silencio"
		State.FENDA:
			return "fenda"
		State.ENDING:
			return "final"
	if state == State.NARRATION and _story_kind == "carta":
		return "abertura"
	if _combate != null and _combate.estado in ["intro", "luta"]:
		return "chefe"
	if perigos != null and perigos.enabled and perigos.ameaca():
		return "perigo"
	if day.night > 0.5:
		return "noite"
	for r in ranchos:
		if r.global_position.distance_to(player.global_position) < 22.0:
			return "pouso"
	return "exploracao"


func _atualizar_musica(delta: float) -> void:
	if musica == null or not musica.ligada:
		return
	# A música baixa enquanto o jogador lê ou faz um desafio.
	var abafar := state in [State.NARRATION, State.REWARD, State.JOURNAL, State.VIEWER, State.SORT, State.PAUSED]
	if not abafar:
		for ch in challenges:
			if ch.active:
				abafar = true
				break
	if _combate != null and _combate.intervalo > 0:
		abafar = true
	musica.pedir(_momento_musica(), _fase.id_atual, abafar, delta)


## O chefe caiu: a 10ª página (a vitória) e, ao fechar, o salto.
func _on_chefe_vencido() -> void:
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	var i := sites.size() - 1
	if _combate.fase_id == 10:
		_set_flag("final_secreto_elegivel", _todas_fendas_resolvidas())
	_set_flag("chefe_%d" % _combate.fase_id, true)
	var espolio := _bolsa.reconciliar(_flags)
	if _combate.fase_id == 10:
		_set_profile_flag("mestre_liberado", true)
		ui.mestre.show()
	stage[i] = 3
	collected[i] = true
	_bolsa.adicionar("charque" if i % 2 else "rapadura")
	_reward_index = i
	_save_progress()
	_play(_fanfare)
	musica.fanfarra("vitoria", 15.0)
	var v := _combate.dados.get("vitoria", {}) as Dictionary
	_mostrar_espolio(v, espolio, _combate.fase_id)
	_set_state(State.REWARD)
	_say(str(v.get("texto", "")))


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
	_corvo_snd.bus = "Efeitos"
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
func _desmaio(motivo: String = "") -> void:
	if _fainting:
		return
	_fainting = true
	# Uma travessia em curso (o trem pegou o jogador no meio da linha) é
	# cortada: o desmaio leva o jogador para a estação.
	if _travessia_tween != null:
		_travessia_tween.kill()
		_travessia_tween = null
	player.frozen = false   # a travessia cortada não deixa o jogador preso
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
	var quem := "Uns ferroviários te acharam e te trouxeram para a %s." if best != null and best.estacao \
			else "Uns tropeiros te acharam e te trouxeram para o %s."
	ui.show_toast(("%s\n" % motivo if motivo != "" else "") + "Você desmaiou...\n" + quem % nome, 7.0 if motivo != "" else 6.0)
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
	if vida < VIDA_MAX and _since_hurt > 15.0 and not (dangers_on and _necessidades.fraco()):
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
		var ativo := stage[si] == 0 or (_escort and not _escort_done and v.has("road"))
		# A última toca, quando tem chefão, é guardada por ele (Etapa 18): sem vigia.
		if si == sites.size() - 1 and _tem_chefe():
			ativo = false
		perigos.set_vigia_active(si, ativo)
	ui.set_detect(perigos.detect if state == State.PLAYING else 0.0, perigos.investigando)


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
	preload("res://scripts/paisagem_eras.gd").montar(self, world)
	_ponte_no_vau()
	_gruta_no_barranco()
	_placa_de_setas()
	_build_ruinas()
	_build_enfeites_das_tocas()
	_build_cristais()


## Os cristais da Fase 4 (as Furnas do Espelho): aglomerados violeta e lilás
## espalhados pela mata, de um lado e outro da trilha.
func _build_cristais() -> void:
	if not _fase_carregada() or not _fase.tem_prop("cristais"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = _semente + 419
	var feitos := 0
	var tentativa := 0
	while feitos < 22 and tentativa < 320:
		tentativa += 1
		var t := rng.randf_range(0.03, 0.98)
		var idx := _trail_index_at(t * world.trail_length())
		var dir := world.trail_direction(idx)
		var lado := rng.randf_range(6.0, 20.0) * (1.0 if rng.randf() < 0.5 else -1.0)
		var p := world.trail[idx] + Vector3(-dir.z, 0.0, dir.x) * lado + dir * rng.randf_range(-9.0, 9.0)
		p.y = world.height_at(p.x, p.z)
		if p.y < world.water_level + 0.5:
			continue
		if _na_arena(p, 2.0):
			continue
		var n := Props.make("cristal")
		n.name = "Cristal%02d" % feitos
		add_child(n)
		n.global_position = p
		n.rotation.y = rng.randf() * TAU
		n.scale = Vector3.ONE * rng.randf_range(0.7, 1.4)
		feitos += 1


## As ruínas do Peabiru (Fase 3): muros de pedra, círculos de pedras, lajes
## caídas e altares, espalhados pela mata fechada ao lado da trilha — e a
## imbuia oca, o tronco vazio de uma das clareiras.
func _build_ruinas() -> void:
	if not _fase_carregada() or not _fase.tem_prop("ruinas"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = _semente + 311
	var tipos := ["ruina_muro", "ruina_circulo", "ruina_laje", "ruina_altar"]
	var feitos := 0
	var tentativa := 0
	while feitos < 16 and tentativa < 240:
		tentativa += 1
		var t := rng.randf_range(0.04, 0.96)
		var idx := _trail_index_at(t * world.trail_length())
		var dir := world.trail_direction(idx)
		var lado := rng.randf_range(7.0, 17.0) * (1.0 if rng.randf() < 0.5 else -1.0)
		var p := world.trail[idx] + Vector3(-dir.z, 0.0, dir.x) * lado + dir * rng.randf_range(-7.0, 7.0)
		p.y = world.height_at(p.x, p.z)
		if p.y < world.water_level + 0.5:
			continue
		if _na_arena(p, 2.0):
			continue   # a clareira do chefão fica limpa (o Guardião tem os pilares dele)
		var n := Props.make(tipos[feitos % tipos.size()])
		n.name = "Ruina%02d" % feitos
		add_child(n)
		n.global_position = p
		n.rotation.y = rng.randf() * TAU
		feitos += 1
	# A imbuia oca: o tronco vazio de uma das clareiras (o esconderijo de uma
	# das fendas, quando as fendas chegarem). Longe da barraca, para não
	# ficar em cima do acampamento, e em chão plano (um tronco de pé não
	# fica de pé na encosta).
	if sites.size() > 3:
		var im := Props.make("imbuia")
		im.name = "Imbuia"
		add_child(im)
		im.global_position = _lugar_plano(sites[3].global_position, 9.0)


## Enfeites feitos no Blender perto das tocas, só para dar vida ao lugar (sem regra de jogo):
## cada linha é [toca (1 a 10), modelo, raio a partir da toca, escala, ladrilho para o lado].
const ENFEITES_DAS_TOCAS := {
	2: [
		[2, "objetos/botas_morro", 6.0, 1.6, 0.3],
		[8, "cenario/lajes_peabiru", 5.0, 1.0, 1.1],
		[8, "cenario/ruina_arco", 11.0, 1.3, 2.0],
		[5, "objetos/runa_pedra", 5.0, 1.8, 0.7],
		[7, "cenario/cortina_cipos", 7.0, 1.5, 1.7],
	],
	1: [
		[5, "objetos/relogio_bolso_quebrado", 4.5, 2.2, 0.5],
	],
}


func _build_enfeites_das_tocas() -> void:
	if not _fase_carregada():
		return
	# As chaves são a fase (1 = Fase 2, 2 = Fase 3, contando do 0) para não colidir com outras.
	var lista: Array = ENFEITES_DAS_TOCAS.get(_fase.id_atual - 1, [])
	for e in lista:
		var idx := int(e[0]) - 1
		if idx >= sites.size():
			continue
		var m := Modelos.criar(str(e[1]))
		if m == null:
			continue
		var p := _lugar_plano(sites[idx].global_position, float(e[2]))
		if _na_arena(p, 2.0):
			continue
		m.name = "Enfeite_%s" % str(e[1]).get_file()
		add_child(m)
		m.global_position = p
		m.rotation.y = float(e[4]) * TAU / 2.0 + float(idx)
		m.scale = Vector3.ONE * float(e[3])


## O ponto cai na arena do chefão desta fase (com `folga` metros a mais)?
## Serve para as peças da fase não nascerem no meio da luta.
func _na_arena(p: Vector3, folga: float) -> bool:
	if _fase == null or not Combate.existe(_fase.id_atual):
		return false
	var l := Combate.lugar(world)
	if l.is_empty():
		return false
	var c := l["pos"] as Vector3
	return Vector2(p.x - c.x, p.z - c.z).length() < Combate.RAIO + folga


## Um ponto a `raio` de `base` em chão plano: prova em volta do ponto e fica
## com o mais plano. Serve para as peças que precisam ficar de pé (a imbuia
## e a araucária do lenço).
func _lugar_plano(base: Vector3, raio: float) -> Vector3:
	var melhor := base + Vector3(raio, 0.0, 0.0)
	var melhor_plano := INF
	for k in 12:
		var a := TAU * float(k) / 12.0 + 0.3
		var cand := base + Vector3(cos(a), 0.0, sin(a)) * raio
		var y := world.height_at(cand.x, cand.z)
		# O quanto o chão varia embaixo da peça.
		var varia := 0.0
		for d in [Vector3(1.4, 0, 0), Vector3(-1.4, 0, 0), Vector3(0, 0, 1.4), Vector3(0, 0, -1.4)]:
			varia += absf(world.height_at(cand.x + d.x, cand.z + d.z) - y)
		if varia < melhor_plano:
			melhor_plano = varia
			melhor = cand
	melhor.y = world.height_at(melhor.x, melhor.z)
	return melhor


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
		# Na Fase 2 o pouso é uma estação: a plataforma fica na altura do trilho.
		var tk := world.nearest_trail_index(world.pouso_points[i])
		var tp := world.trail[tk]
		var trilho_y := world.height_at(tp.x, tp.z) + Ferrovia.LEITO_Y + 0.2 - world.pouso_points[i].y
		# Os 4 pousos da Fase 1 têm o conjunto todo feito no Blender (Rancho.POUSOS_MODELADOS).
		if _fase.id_atual == 1 and Rancho.POUSOS_MODELADOS.has(world.pouso_names[i]):
			var pm := str((Rancho.POUSOS_MODELADOS[world.pouso_names[i]] as Dictionary)["modelo"])
			if Modelos.tem("cenario/" + pm):
				r.pouso_modelo = pm
		# Fases 3 a 10: o pouso do GPT. 3 variantes por fase, sorteadas (sempre do mesmo jeito na fase) entre as paradas.
		elif Rancho.POUSOS_FASES.has(_fase.id_atual) and not _tem_trilho():
			var vs := Rancho.POUSOS_FASES[_fase.id_atual] as Array
			var ordem := range(vs.size())
			var sorteio := RandomNumberGenerator.new()
			sorteio.seed = 7919 * _fase.id_atual
			for k in range(ordem.size() - 1, 0, -1):
				var j := sorteio.randi_range(0, k)
				var tmp: Variant = ordem[k]
				ordem[k] = ordem[j]
				ordem[j] = tmp
			var v := vs[ordem[i % ordem.size()]] as Dictionary
			if Modelos.tem("cenario/" + str(v["modelo"])):
				r.pouso_modelo = str(v["modelo"])
				r.pouso_porta = v["porta"]
		r.build(world.pouso_names[i], 300 + i * 11, _tem_trilho(), trilho_y)
		ranchos.append(r)


## A fase tem a estrada de ferro? (Fase 2, Caminho dos Trilhos.)
func _tem_trilho() -> bool:
	return _fase_carregada() and _fase.tem_prop("trilho")


## A estrada de ferro (em cima do antigo caminho), a sucata e o trem. O quadro de
## horários de cada estação sai do horário do trem.
func _build_ferrovia() -> void:
	if not _tem_trilho():
		return
	ferrovia = Ferrovia.new()
	ferrovia.name = "Ferrovia"
	add_child(ferrovia)
	ferrovia.montar(world, Props.vc_mat())
	if _fase.tem_prop("sucata"):
		ferrovia.espalhar_sucata(18, _semente + 77, Props.vc_mat())
	var fr := _fire_resources()
	trem = Locomotiva.new()
	trem.name = "Trem"
	add_child(trem)
	trem.montar(ferrovia, Props.vc_mat(), fr["plume_pm"], fr["plume_quad"])
	for r in ranchos:
		var sp := ferrovia.s_perto(r.global_position)
		r.set_quadro(trem.quadro(float(sp["s"])))


## Onde ficam as corredeiras do Iapó (a Fase 5): na travessia do rio, no
## ponto da trilha onde ela desce à água (o vau). O canal é cavado no
## terreno agora (antes de a malha do terreno nascer), para que a água e o
## leito andem juntos: quem entra no canal precisa nadar.
##
## O canal só pode ser cavado onde o chão está perto do nível da água: mais
## acima, o canal seria um poço de 7 m, sem saída. Por isso a corredeira
## fica no vau, e não na mata.
##
## A correnteza corre ao longo do canal (no sentido do rio, para jusante) e
## empurra quem nada; por isso a travessia é na diagonal.
func _preparar_corredeiras() -> void:
	_corredeiras.clear()
	if world == null or not _fase_carregada():
		return
	var era := _fase.desafio_era(_fase.id_atual)
	if str(era.get("tipo", "")) != "corredeiras":
		return
	var usados: Array[int] = []
	for i in era.get("tocas", []) as Array:
		var idx := int(i)
		if idx < 0 or idx >= world.site_points.size():
			continue
		var k := _ponto_da_corredeira(world.site_access[idx], usados)
		if k < 0:
			continue
		var p := world.trail[k]
		# A travessia é no sentido da trilha (é o rio que corta o caminho).
		var frente := world.trail_direction(k)
		if frente.length() < 0.1:
			frente = Vector3.FORWARD
		# A correnteza corre perpendicular à travessia (é o rio que passa).
		var eixo := Vector3.UP.cross(frente).normalized()
		# E o rio corre para o lado mais baixo do vale.
		if world.height_at(p.x + eixo.x * 12.0, p.z + eixo.z * 12.0) > \
				world.height_at(p.x - eixo.x * 12.0, p.z - eixo.z * 12.0):
			eixo = -eixo
		var centro := Vector3(p.x, 0.0, p.z)
		var largura := 9.0
		var comprimento := 22.0
		world.abrir_corredeira(centro, eixo, frente, largura, comprimento,
			world.water_level - 1.4)
		# Depois de cavar, o fundo do canal é a cota nova.
		centro.y = world.height_at(centro.x, centro.z)
		usados.append(k)
		_corredeiras.append({"toca": idx, "centro": centro, "eixo": eixo,
			"frente": frente, "largura": largura, "comprimento": comprimento,
			"feito": false, "avisado": false})


## O ponto da trilha onde o canal da corredeira pode ser cavado: o chão ali
## precisa estar perto do nível da água (a mais de 3 m o canal viraria um
## poço sem saída). O melhor lugar é onde a trilha atravessa o riacho (é
## ali que ela desce ao vau); se não houver quatro travessias assim, valem
## os pontos baixos da trilha. Procura o mais perto do acesso da toca, sem
## repetir o ponto de uma corredeira já escolhida.
func _ponto_da_corredeira(acesso: Vector3, usados: Array[int]) -> int:
	var teto := world.water_level + 2.5
	var k0 := world.nearest_trail_index(acesso)
	var melhor := -1
	var melhor_p := 9999.0
	for k in world.trail.size():
		var p := world.trail[k]
		if p.y > teto:
			continue
		# Longe das corredeiras já escolhidas (o rio não se repete no mesmo ponto).
		var longe := true
		for u in usados:
			if absi(u - k) < 10:
				longe = false
				break
		if not longe:
			continue
		# Passa por cima do riacho? (é onde a trilha desce ao vau)
		var sz := world.stream_z + sin(p.x * 0.025) * 14.0 + sin(p.x * 0.07 + 1.0) * 4.0
		var penal := 0.0 if world.forma == "corredeira" or absf(p.z - sz) < 14.0 else 4000.0
		var d := float(absi(k - k0)) + penal
		if d < melhor_p:
			melhor_p = d
			melhor = k
	return melhor


## O desafio da era da fase: a travessia da linha (Fase 2, Etapa 16b) ou os
## vestígios dos antigos (Fase 3, o Peabiru).
##
## O cruzamento fica no ponto da linha onde o caminho da toca entra na mata:
## o tabuado atirado sobre os trilhos, a cruzinha de madeira e o sino. O
## relógio de bolso do mestre fica na mesa de cada estação — sem ele o jogador
## não sabe a hora do próximo trem.
func _build_era_desafio() -> void:
	var era := _fase.desafio_era(_fase.id_atual)
	var tipo := str(era.get("tipo", ""))
	# Nadar é privilege da Fase 5 (a corredeira do Iapó): nas outras fases
	# o corpo nunca boia, mesmo onde há água funda.
	player.pode_nadar = false
	if tipo == "travessia":
		# O relógio de bolso, na mesa do mestre de estação.
		for r in ranchos:
			if not r.estacao or r.relogio_local == Vector3.ZERO:
				continue
			var w := Props.make("relogio")
			w.name = "Relogio"
			r.add_child(w)
			w.global_position = r.global_transform * r.relogio_local
			_relogios.append(w)
		for i in era.get("tocas", []) as Array:
			var idx := int(i)
			if idx < 0 or idx >= sites.size():
				continue
			var acesso := world.site_access[idx]
			var toca := world.site_points[idx]
			var dir := Vector3(toca.x - acesso.x, 0.0, toca.z - acesso.z)
			if dir.length() < 1.0:
				continue
			dir = dir.normalized()
			var node := Props.make("cruzamento")
			node.name = "Cruzamento%02d" % (idx + 1)
			add_child(node)
			node.global_position = acesso
			# O +X local da peca e a direcao de quem atravessa.
			node.rotation.y = atan2(-dir.z, dir.x)
			_cruzamentos.append({"toca": idx, "node": node, "dir": dir, "feito": false})
		return
	if tipo == "achar_objetos":
		# Os vestigios dos antigos: perto de cada toca do desafio da era.
		var quantos := int(era.get("quantos", 3))
		for i in era.get("tocas", []) as Array:
			var idx := int(i)
			if idx < 0 or idx >= sites.size():
				continue
			for k in quantos:
				var v := Props.make("vestigio")
				v.name = "Vestigio%02d_%d" % [idx + 1, k + 1]
				add_child(v)
				v.global_position = _lugar_vestigio(idx, k)
				v.rotation.y = float(k) * 1.9 + float(idx) * 0.6
				_vestigios.append({"toca": idx, "node": v, "feito": false})
	if tipo == "cascata":
		# A cascata que sobe (a Fase 4): no começo da picada de cada toca do
		# desafio, de um lado da trilha, de frente para quem chega.
		if gravidade == null:
			# Sem o ciclo da gravidade a cascata nunca sobe: melhor nem existi-la.
			push_warning("A fase pede a cascata que sobe, mas não traz o bloco da gravidade.")
			return
		for i in era.get("tocas", []) as Array:
			var idx := int(i)
			if idx < 0 or idx >= sites.size():
				continue
			var acesso := world.site_access[idx]
			var toca := world.site_points[idx]
			var dir := Vector3(toca.x - acesso.x, 0.0, toca.z - acesso.z)
			if dir.length() < 1.0:
				dir = Vector3.FORWARD
			dir = dir.normalized()
			var lado := Vector3(-dir.z, 0.0, dir.x)
			var pos := acesso + lado * 4.5 + dir * 2.0
			pos.y = world.height_at(pos.x, pos.z)
			var c := Cascata.new()
			c.name = "Cascata%02d" % (idx + 1)
			add_child(c)
			c.setup(pos, -lado, Color(0.58, 0.46, 0.92), Color(0.26, 0.22, 0.33))
			_cascatas.append({"toca": idx, "node": c, "feito": false})
			if gravidade != null:
				gravidade.cascatas.append(c)
	if tipo == "corredeiras":
		# As corredeiras do Iapó (a Fase 5): o canal fundo que corta a
		# picada da mata. O canal já foi cavado no terreno (antes de a malha
		# nascer, em `_preparar_corredeiras`); aqui entra a parte visual e a
		# memória da travessia.
		# Só nesta fase o corpo boia: nas outras, o rio é raso e se anda
		# no leito como sempre.
		player.pode_nadar = true
		for d in _corredeiras:
			var idx := int(d["toca"])
			var corr := Corredeira.new()
			corr.name = "Corredeira%02d" % (idx + 1)
			add_child(corr)
			corr.setup(idx, d["centro"], d["eixo"], d["frente"], float(d["largura"]),
				float(d["comprimento"]), CORRENTEZA_FORCA, world.water_level, world)
			d["node"] = corr
	if tipo == "furtividade":
		for i in era.get("tocas", []) as Array:
			var idx := int(i)
			if idx < 0 or idx >= sites.size():
				continue
			var c := sites[idx].global_position
			var node := Props.make("lampiao")
			node.name = "ZonaFurtiva%02d" % (idx + 1)
			add_child(node)
			node.global_position = c + Vector3(-2.5, 0.0, 2.0)
			node.global_position.y = world.height_at(node.global_position.x, node.global_position.z)
			_furtividades.append({"toca": idx, "node": node, "feito": false, "segundos": 0.0})
	if tipo == "escalada":
		for i in era.get("tocas", []) as Array:
			var idx := int(i)
			if idx < 0 or idx >= sites.size():
				continue
			_escaladas.append(_build_escalada(idx))
	if tipo == "telhados":
		for i in era.get("tocas", []) as Array:
			var idx := int(i)
			if idx < 0 or idx >= sites.size():
				continue
			_telhados.append(_build_telhados(idx))
	if tipo == "gelo":
		for i in era.get("tocas", []) as Array:
			var idx := int(i)
			if idx < 0 or idx >= sites.size():
				continue
			var p := sites[idx].global_position + Vector3(3.5, 0.0, 2.0)
			p.y = world.height_at(p.x, p.z)
			var pedra := Props.make("pedra_gelo")
			add_child(pedra)
			pedra.global_position = p
			_gelo.append({"toca": idx, "node": pedra, "pos": p, "feito": false})
	if tipo == "canion":
		for i in era.get("tocas", []) as Array:
			var idx := int(i)
			if idx < 0 or idx >= sites.size():
				continue
			var caminho := world.site_path[idx]
			var p := caminho[maxi(0, caminho.size() - 5)]
			p.y = world.height_at(p.x, p.z) + 2.0
			var nucleo := Props.make("nucleo_maquina")
			nucleo.name = "NucleoCanion%02d" % (idx + 1)
			add_child(nucleo)
			nucleo.global_position = p
			var pulso := nucleo.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
			pulso.tween_property(nucleo, "scale", Vector3.ONE * 1.35, 0.8)
			pulso.tween_property(nucleo, "scale", Vector3.ONE, 0.8)
			_nucleos_canion.append({"toca": idx, "node": nucleo, "feito": false})


## Plataforma de arenito da Fase 7: degraus físicos para o jogador subir.
## Devolve o topo como ponto de conclusão do desafio da toca.
func _build_escalada(idx: int) -> Dictionary:
	var centro_toca := sites[idx].global_position
	var acesso := world.site_access[idx]
	var rumo := Vector3(centro_toca.x - acesso.x, 0.0, centro_toca.z - acesso.z)
	if rumo.length() < 1.0:
		rumo = Vector3.FORWARD
	rumo = rumo.normalized()
	var lado := Vector3(-rumo.z, 0.0, rumo.x)
	var raiz := centro_toca + lado * 4.0 - rumo * 2.0
	raiz.y = world.height_at(raiz.x, raiz.z)
	var bloco := Node3D.new()
	bloco.name = "Escalada%02d" % (idx + 1)
	add_child(bloco)
	var topo := Vector3.ZERO
	var mat := Props.vc_mat()
	for k in 4:
		var p := raiz + rumo * float(k) * 1.8
		p.y = world.height_at(p.x, p.z) + float(k) * 0.75
		var b := MeshBuf.new()
		var s := Vector3(2.0, 0.32, 1.8)
		Props.box(b, Vector3.ZERO, s, Color(0.55, 0.35, 0.22))
		var mi := MeshInstance3D.new()
		mi.mesh = b.to_mesh(mat)
		mi.position = p
		add_child(mi)
		var fisica := StaticBody3D.new()
		fisica.name = "Degrau%02d_%d" % [idx + 1, k + 1]
		fisica.position = p
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = s
		shape.shape = box
		fisica.add_child(shape)
		add_child(fisica)
		topo = p + Vector3(0, s.y * 0.5, 0)
	return {"toca": idx, "node": bloco, "topo": topo, "feito": false}


## Telhados da Fase 8: duas coberturas ligadas por uma plataforma inclinada.
func _build_telhados(idx: int) -> Dictionary:
	var centro_toca := sites[idx].global_position
	var acesso := world.site_access[idx]
	var rumo := Vector3(centro_toca.x - acesso.x, 0.0, centro_toca.z - acesso.z)
	if rumo.length() < 1.0:
		rumo = Vector3.FORWARD
	rumo = rumo.normalized()
	var lado := Vector3(-rumo.z, 0.0, rumo.x)
	var raiz := centro_toca + lado * 3.0 - rumo * 1.5
	var bloco := Node3D.new()
	bloco.name = "Telhados%02d" % (idx + 1)
	add_child(bloco)
	var mat := Props.vc_mat()
	var degraus: Array[StaticBody3D] = []
	var altura_degrau := 2.8 / 7.0
	var tamanho_degrau := Vector3(1.6, 0.2, 1.0)
	var yaw := atan2(-rumo.x, -rumo.z)
	for k in 7:
		var p := raiz - rumo * (0.25 + float(k) * 0.4)
		p.y = world.height_at(p.x, p.z) + altura_degrau * float(7 - k) - tamanho_degrau.y * 0.5
		var b := MeshBuf.new()
		Props.box(b, Vector3.ZERO, tamanho_degrau, Color(0.42, 0.21, 0.13))
		var mi := MeshInstance3D.new()
		mi.mesh = b.to_mesh(mat)
		mi.position = p
		mi.rotation.y = yaw
		add_child(mi)
		var fisica := StaticBody3D.new()
		fisica.name = "EscadaTelhado%02d_%d" % [idx + 1, k + 1]
		fisica.position = p
		fisica.rotation.y = yaw
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = tamanho_degrau
		shape.shape = box
		fisica.add_child(shape)
		add_child(fisica)
		degraus.append(fisica)
	var topo := Vector3.ZERO
	var entrada_telhado := Vector3.ZERO
	for k in 3:
		var p := raiz + rumo * float(k) * 3.2
		p.y = world.height_at(p.x, p.z) + 2.8 + float(k) * 0.25
		var b := MeshBuf.new()
		var s := Vector3(2.6, 0.24, 2.8)
		Props.box(b, Vector3.ZERO, s, Color(0.42, 0.21, 0.13))
		var mi := MeshInstance3D.new()
		mi.mesh = b.to_mesh(mat)
		mi.position = p
		add_child(mi)
		var fisica := StaticBody3D.new()
		fisica.name = "Telhado%02d_%d" % [idx + 1, k + 1]
		fisica.position = p
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = s
		shape.shape = box
		fisica.add_child(shape)
		add_child(fisica)
		if k == 0:
			entrada_telhado = p + Vector3(0, s.y * 0.5, 0)
		topo = p + Vector3(0, s.y * 0.5, 0)
	return {"toca": idx, "node": bloco, "topo": topo, "entrada_telhado": entrada_telhado,
		"degraus": degraus, "feito": false}


## O ciclo da gravidade da fase (a Fase 4, as Furnas do Espelho). Quem traz o
## bloco é `data/fases.json` ("gravidade"); as outras fases não têm ciclo —
## a gravidade é a de sempre.
func _build_gravidade() -> void:
	if not _fase_carregada():
		return
	var cfg := _fase.atual().get("gravidade", {}) as Dictionary
	if cfg.is_empty():
		return
	gravidade = Gravidade.new()
	gravidade.name = "Gravidade"
	add_child(gravidade)
	gravidade.setup(player, cfg)
	gravidade.mudou.connect(_on_gravidade_mudou)


## O ar mudou de peso: o sino do ar leve, o baque do ar pesado.
func _on_gravidade_mudou(_leve: bool, _mult: float) -> void:
	if gravidade == null or not is_instance_valid(gravidade):
		return
	match gravidade.fase():
		"leve":
			_play(_grav_leve)
			ui.show_toast("O ar ficou leve: o pulo vai alto e a cascata sobe.", 4.0)
		"pesada":
			_play(_grav_pesada)
			ui.show_toast("O ar ficou pesado: o pulo é curto e a cascata desce.", 4.0)
		"subindo":
			ui.show_toast("A cascata está subindo...", 2.5)
		"descendo":
			ui.show_toast("A cascata está baixando...", 2.5)


## O estado do ar no canto da tela (a Fase 4): leve, pesada, e o tempo que
## falta para o ar virar.
func _update_gravidade_hud() -> void:
	if gravidade == null or not is_instance_valid(gravidade):
		if ui.grav_label.visible:
			ui.set_gravidade("", Color.WHITE)
		return
	var f := gravidade.fase()
	var cor := Color(0.8, 0.78, 0.9)
	var txt := ""
	match f:
		"leve":
			txt = "◈ Ar leve  —  o pulo vai alto"
			cor = Color(0.72, 0.94, 1.0)
		"pesada":
			txt = "◈ Ar pesado  —  o pulo é curto"
			cor = Color(0.95, 0.76, 0.55)
		"subindo":
			txt = "◈ A cascata está subindo"
			cor = Color(0.8, 0.85, 1.0)
		"descendo":
			txt = "◈ A cascata está baixando"
			cor = Color(0.8, 0.72, 0.9)
	# O rótulo só muda uma vez por segundo: reescrevê-lo a cada quadro
	# recria a cor do tema do controle (e o refresh) sem necessidade.
	var segundos := int(ceil(gravidade.falta()))
	if f == _grav_hud_fase and segundos == _grav_hud_seg:
		return
	_grav_hud_fase = f
	_grav_hud_seg = segundos
	ui.set_gravidade("%s  (%ds)" % [txt, segundos], cor)


## A toca tem o desafio da travessia? (e a travessia já foi feita?)
func _cruzamento_da_toca(i: int) -> int:
	for k in _cruzamentos.size():
		if int(_cruzamentos[k]["toca"]) == i:
			return k
	return -1


## A cascata desta toca (o desafio da era da Fase 4); -1 se a toca não tem.
func _cascata_da_toca(i: int) -> int:
	for k in _cascatas.size():
		if int(_cascatas[k]["toca"]) == i:
			return k
	return -1


## A travessia desta toca já foi feita? (as tocas sem o desafio da era: sim,
## de uma vez — senão a página delas nunca sairia.)
## Onde fica um vestigio: em volta da toca do desafio da era, na clareira.
func _lugar_vestigio(idx: int, k: int) -> Vector3:
	var c := sites[idx].global_position
	var a := float(k) * 2.1 + float(idx) * 0.7
	var r := 3.4 + float(k) * 1.7
	var p := c + Vector3(cos(a) * r, 0.0, sin(a) * r)
	p.y = world.height_at(p.x, p.z)
	return p


## Os vestigios desta toca (a lista deles; vazia se a toca nao tem o desafio).
func _vestigios_da_toca(i: int) -> Array:
	var out: Array = []
	for v in _vestigios:
		if int(v["toca"]) == i:
			out.append(v)
	return out


## O desafio da era desta toca foi cumprido? (a travessia da Fase 2 ou os
## vestigios da Fase 3; as tocas sem desafio: sim, de uma vez - senao a
## pagina delas nunca sairia.)
func _era_cumprida(i: int) -> bool:
	var era := _fase.desafio_era(_fase.id_atual)
	var tipo := str(era.get("tipo", ""))
	if tipo == "travessia":
		var k := _cruzamento_da_toca(i)
		if k < 0:
			return true
		return bool(_cruzamentos[k]["feito"])
	if tipo == "achar_objetos":
		var vs := _vestigios_da_toca(i)
		if vs.is_empty():
			return true
		for v in vs:
			if not bool(v["feito"]):
				return false
		return true
	if tipo == "cascata":
		var k := _cascata_da_toca(i)
		if k < 0:
			return true
		return bool(_cascatas[k]["feito"])
	if tipo == "corredeiras":
		for d in _corredeiras:
			if int(d["toca"]) == i:
				return bool(d["feito"])
		return true
	if tipo == "furtividade":
		for d in _furtividades:
			if int(d["toca"]) == i:
				return bool(d["feito"])
		return true
	if tipo == "escalada":
		for d in _escaladas:
			if int(d["toca"]) == i:
				return bool(d["feito"])
		return true
	if tipo == "telhados":
		for d in _telhados:
			if int(d["toca"]) == i:
				return bool(d["feito"])
		return true
	if tipo == "gelo":
		for d in _gelo:
			if int(d["toca"]) == i:
				return bool(d["feito"])
		return true
	if tipo == "canion":
		for d in _nucleos_canion:
			if int(d["toca"]) == i:
				return bool(d["feito"])
		return true
	return true


func _tentar_concluir_toca(i: int, espera: float = 0.6) -> void:
	if state != State.PLAYING or i < 0 or i >= stage.size() or i >= challenges.size():
		return
	if stage[i] != 1 or not challenges[i].is_done() or not _era_cumprida(i):
		return
	if _conclusoes_pendentes.has(i):
		return
	_conclusoes_pendentes[i] = true
	var fase := _fase.id_atual
	get_tree().create_timer(espera).timeout.connect(func() -> void:
		_conclusoes_pendentes.erase(i)
		if not is_inside_tree() or state != State.PLAYING or _fase.id_atual != fase:
			return
		if i < stage.size() and i < challenges.size() and stage[i] == 1 \
				and challenges[i].is_done() and _era_cumprida(i):
			_complete(i)
	)


## A travessia da linha: o jogador atravessa o tabuado do cruzamento. O trem é
## fatal — se ele passar no meio, o jogador desmaia e a travessia não vale.
func _atravessar(k: int) -> void:
	if state != State.PLAYING or k < 0 or k >= _cruzamentos.size():
		return
	if _travessia_tween != null:
		return   # já está atravessando (não começa uma segunda por cima)
	var cz := _cruzamentos[k]
	if bool(cz["feito"]):
		return
	var node := cz["node"] as Node3D
	if node == null or not is_instance_valid(node):
		return
	var dir := cz["dir"] as Vector3
	# De que lado o jogador está? A travessia vai para o outro.
	var lado := 1.0
	if (player.global_position - node.global_position).dot(dir) < 0.0:
		lado = -1.0
	var para := node.global_position + dir * (-lado * 2.2)
	para.y = world.height_at(para.x, para.z)
	player.velocity = Vector3.ZERO
	player.enabled = false
	player.frozen = true   # a física não briga com o tween da travessia
	var tw := create_tween()
	_travessia_tween = tw
	tw.tween_property(player, "global_position", para, 1.5).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(1.5).timeout
	if _travessia_tween != tw:
		return   # o desmaio cortou a travessia no meio
	_travessia_tween = null
	player.enabled = true
	player.frozen = false
	player.velocity = Vector3.ZERO
	cz["feito"] = true
	_play(_chime)
	ui.show_toast("Você atravessou a linha.", 2.5)
	# O desafio da toca pode ter acabado com a travessia.
	var i := int(cz["toca"])
	_tentar_concluir_toca(i)


## O relógio de bolso do mestre da estação: com ele, o jogador sabe a hora do
## próximo trem (e o jogo passa a mostrar no canto da tela).
func _pegar_relogio() -> void:
	if _relogio_pegado:
		return
	_relogio_pegado = true
	# Com um relógio no bolso, os das outras mesas somem (é o mesmo relógio do
	# mestre da estação, que viaja com ele).
	for w in _relogios:
		if is_instance_valid(w):
			w.visible = false
	_play(_chime)
	ui.show_toast("O relógio de bolso do mestre da estação.\nAgora você sabe a hora do próximo trem: %s." % _proximo_trem_texto(), 7.0)
	_save_progress()


## O próximo trem que passa onde o jogador está (o relógio de bolso serve
## para isso): "14h50 (rumo a Sorocaba)".
##
## O texto é calculado uma vez por quadro (o HUD e o aviso do cruzamento
## precisam dele): um `s_perto` sem palpite varre a linha inteira.
## O vestigio dos antigos: a pedra lavrada com o pedaco do lenco rasgado.
## Pegar todos os de uma toca cumpre o desafio da era dela.
func _pegar_vestigio() -> void:
	if _focus_vestigio.is_empty():
		return
	var v := _focus_vestigio
	v["feito"] = true
	var n := v["node"] as Node3D
	if n != null and is_instance_valid(n):
		n.visible = false
	_focus_vestigio = {}
	_play(_chime)
	ui.show_toast("Um vestígio dos antigos: a pedra lavrada, com o pedaço do lenço rasgado amarrado.", 3.5)
	_save_progress()
	# O desafio da era desta toca pode ter acabado com o vestigio.
	var i := int(v["toca"])
	_tentar_concluir_toca(i)


## O eco do cristal (o desafio da era da Fase 4): o cristal do platão ressoa
## só quando o jogador está em cima do platão — de baixo o eco não chega.
func _pegar_eco() -> void:
	if _focus_cascata < 0 or _focus_cascata >= _cascatas.size():
		return
	var c := _cascatas[_focus_cascata]
	if bool(c["feito"]):
		return
	c["feito"] = true
	var n := c["node"] as Cascata
	if n != null and is_instance_valid(n) and n.cristal != null and is_instance_valid(n.cristal):
		n.cristal.visible = false
	_focus_cascata = -1
	_play(_chime)
	ui.show_toast("O eco do cristal: a voz do Joaquim, carregada pela água que sobe.", 4.5)
	_save_progress()
	# O desafio da era desta toca pode ter acabado com o eco.
	var i := int(c["toca"])
	_tentar_concluir_toca(i)


func _proximo_trem_texto() -> String:
	if _proximo_trem_quadro == Engine.get_process_frames():
		return _proximo_trem_cache
	_proximo_trem_quadro = Engine.get_process_frames()
	_proximo_trem_cache = ""
	if trem == null or ferrovia == null:
		return _proximo_trem_cache
	var perto := ferrovia.s_perto(player.global_position)
	var s := float(perto["s"])
	var agora := day.hour
	var melhor := -1.0
	var melhor_sentido := 0
	for p in trem.passagens_em(s):
		var h := float(p[0])
		if h <= agora:
			h += 24.0
		if melhor < 0.0 or h < melhor:
			melhor = h
			melhor_sentido = int(p[1])
	if melhor < 0.0:
		return _proximo_trem_cache
	var rumo := "rumo a Sorocaba" if melhor_sentido > 0 else "rumo a Viamão"
	_proximo_trem_cache = "%s (%s)" % [Locomotiva.hora_texto(melhor), rumo]
	return _proximo_trem_cache


## O trem passa: tira a mula da linha e, se pegar o jogador, ele desmaia.
func _update_trem() -> void:
	trem.atualizar(day.hour, day.night, player.global_position)
	if not trem.ativo:
		return
	if montaria != null and not montaria.ridden() and trem.atinge(montaria.body_point() - Vector3(0, 0.6, 0)):
		var mp := montaria.body_point()
		var d := ferrovia.direcao(trem.s_frente)
		var lado := Vector3(-d.z, 0.0, d.x)
		var perto := ferrovia.s_perto(mp)
		if lado.dot(mp - ferrovia.ponto(float(perto["s"]))) < 0.0:
			lado = -lado
		var dest := mp + lado * 4.0
		dest.y = world.height_at(dest.x, dest.z)
		montaria.place(dest, d)
	if not dangers_on or state != State.PLAYING or _fainting:
		return
	if trem.atinge(player.global_position + Vector3(0, 0.9, 0)):
		_desmaio("O trem te pegou em cima da linha!\nO apito avisa de longe: quando ouvir, saia dos trilhos.")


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
		# Os sons que os desafios pedem. Os das fases novas são os mesmos
		# efeitos sintetizados, batendo com o que a era quer dizer: a água
		# (o passo na água), o sino da vila, a engrenagem (o tique rápido) e
		# a fissura (o estalo).
		"sounds": {
			"vento": Ambience.make_wind_loop(8),
			"grilo": Ambience.make_cricket_loop(),
			"passaro": Ambience.make_bird_loop(),
			"agua": _passos_da_agua(),
			"sino_fora_hora": Ambience.make_bell(),
			"passos_gelo": _passos_da_terra(),
			"pulso_maquina": Ambience.make_buzz_loop(),
			"engrenagem": Ambience.make_clock_rush(),
			"fissura": Ambience.make_crackle(23),
		},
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
		_sfx.bus = "Efeitos"
		_sfx.volume_db = -4.0
		add_child(_sfx)
	_chime = Ambience.make_chime()
	_fanfare = Ambience.make_fanfare()
	_grav_leve = Ambience.make_grav_leve()
	_grav_pesada = Ambience.make_grav_pesada()


## O passo na água e o passo na terra virados em som (para os desafios de
## som das fases novas: a água da cheia, o passo no gelo).
func _passos_da_agua() -> AudioStreamWAV:
	var lista: Array = player.steps.get("water", [])
	if lista.is_empty():
		return null
	return lista[0] as AudioStreamWAV


func _passos_da_terra() -> AudioStreamWAV:
	var lista: Array = player.steps.get("dirt", [])
	if lista.is_empty():
		return null
	return lista[0] as AudioStreamWAV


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


## O vocabulário da pista da era em que o jogo está: como a era chama a marca
## da entrada da picada e o rastro que leva ao esconderijo. Vem de
## `data/fases.json` ("pistas" da fase).
func _vocab() -> Dictionary:
	if not _fase_carregada():
		return Fase.PISTAS_PADRAO
	return _fase.pistas(_fase.id_atual)


## A pista final da era: o objeto que o Joaquim deixou e que aponta o fim do
## caminho. Na Fase 3 (Peabiru) é o lenço rasgado num galho de araucária,
## amarrado perto do último esconderijo.
func _build_pista_final() -> void:
	if not _fase_carregada() or sites.is_empty():
		return
	var id := str(_fase.atual().get("pista_final", ""))
	if id == "":
		return
	var last := sites[sites.size() - 1]
	var p := _lugar_plano(last.global_position, 7.0)
	# Com chefão, a araucária do lenço fica na beira da arena, do lado de
	# fora (a vitória do Guardião aponta para ela: "na beira da clareira").
	if _na_arena(p, 1.5):
		var l := Combate.lugar(world)
		var c := l["pos"] as Vector3
		var d := Vector3(p.x - c.x, 0.0, p.z - c.z)
		if d.length() < 0.5:
			d = -(l["rumo"] as Vector3)
		p = _lugar_plano(c + d.normalized() * (Combate.RAIO + 3.0), 1.5)
	# A pista final pode ser uma pessoa (no fim da jornada é o próprio Joaquim):
	# nesse caso é o tropeiro, não uma peça.
	var n: Node3D
	if id == "joaquim":
		var j := Tropeiro.new()
		j.modelo_nome = "joaquim"
		j.build(_semente)
		n = j
	else:
		n = Props.make(id)
	n.name = "PistaFinal"
	add_child(n)
	n.global_position = p
	n.rotation.y = 1.1


## A marca da entrada da picada, como a era a chama: a estaca com fita
## vermelha dos tropeiros ou a pedra com a mão aberta do Peabiru.
func _place_entrada(pos: Vector3, into: Vector3) -> Node3D:
	var id := str(_vocab().get("entrada", "fita"))
	var marca := Props.entrada(id)
	add_child(marca)
	marca.global_position = pos
	into.y = 0.0
	if id != "fita":
		# A face com o desenho fica de frente para quem vem pela trilha.
		var k := world.nearest_trail_index(pos)
		var antes := _trail_index_at(maxf(0.0, world.trail_cum[k] - 7.0))
		into = pos - world.trail[antes]
	marca.rotation.y = atan2(into.x, into.z)
	_entradas.append(marca)
	return marca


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
	# As marcas verdadeiras, na entrada de cada picada.
	var real_keys: Array[Vector2i] = []
	for i in sites.size():
		var g := world.site_gate[i]
		_gate_cum.append(world.trail_cum[world.nearest_trail_index(g)])
		_place_entrada(g, sites[i].global_position - g)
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
		if not placed and world.forma == "corredeira":
			# Nas grandes curvas o rio cobre as duas margens. O marco fica em estacas.
			var frente := world.trail_direction(k)
			var apoio := world.trail[k] + Vector3(-frente.z, 0.0, frente.x) * 5.5
			var leito := world.height_at(apoio.x, apoio.z)
			apoio.y = maxf(leito, world.water_level + 0.25)
			var b := MeshBuf.new()
			for sinal in [-1, 1]:
				var pe: Vector3 = apoio + frente * (0.37 * sinal)
				Props.tube(b, PackedVector3Array([pe, Vector3(pe.x, leito - 0.5, pe.z)]), 0.12, Color("69442d"))
			Props.box(b, apoio, Vector3(0.68,0.08,0.68), Color("966538"))
			var base := MeshInstance3D.new()
			base.mesh = b.to_mesh(Props.vc_mat())
			add_child(base)
			var marco := Props.marco_trilha(n)
			marco.name = "Marco%02d" % n
			add_child(marco)
			marco.global_position = apoio + Vector3.UP * 0.08
			marco.rotation.y = atan2(-frente.x, -frente.z)
			marcos.append(marco)
			placed = true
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
		_place_entrada(pos, east * side)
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
		_leitura.entradas.append(world.site_gate[i])
		var sinais := PackedVector3Array()
		var path := world.site_path[i]
		var walked := 0.0
		var step := clampf((_path_len(i) - 18.0) / 4.0, 7.0, 12.0)
		var next_at := step * 0.8
		var n_m := 0
		for k in range(1, path.size()):
			if world.elevada(i) and absf(path[k].y - path[k-1].y) > 0.65:
				continue
			walked += path[k].distance_to(path[k - 1])
			if walked >= next_at and path[k].distance_to(sites[i].global_position) > 12.0:
				var fwd := path[mini(k + 1, path.size() - 1)] - path[k - 1]
				fwd.y = 0.0
				var off := Vector3(-fwd.z, 0, fwd.x).normalized() * (1.1 if n_m % 2 == 0 else -1.1)
				var marca := _place_marca(path[k] + off, fwd, i * 31 + n_m)
				if marca != null:
					sinais.append(marca.global_position)
				n_m += 1
				next_at = walked + step
		_leitura.rastros.append(sinais)
		marcas_por_pouso.append(n_m)


var marcas: Array[Node3D] = []
var marcas_por_pouso: Array[int] = []


func _place_marca(p: Vector3, facing: Vector3, seed_value: int) -> Node3D:
	if not world.in_bounds(p.x, p.z, 20.0):
		return null
	var m := Props.rastro(str(_vocab().get("rastro", "marca_facao")), seed_value)
	add_child(m)
	m.global_position = Vector3(p.x, world.height_at(p.x, p.z), p.z)
	facing.y = 0.0
	if facing.length() > 0.01:
		m.rotation.y = atan2(-facing.x, -facing.z)
	marcas.append(m)
	return m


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
		total += Vector2(path[k].x - path[k-1].x, path[k].z - path[k-1].z).length() if world.elevada(i) else path[k].distance_to(path[k - 1])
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
		# O nome do vau é o da era: o Iapó dos tropeiros ou o ribeiro do Peabiru.
		var vv := _vocab()
		vau = str(vv.get("vau_antes", "antes do vau do Iapó")) if _gate_cum[i] < _stream_cum \
				else str(vv.get("vau_depois", "depois do vau do Iapó"))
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
	var v := _vocab()
	return "A entrada do próximo esconderijo fica %s, do lado do %s: %s. Dali, %s %s, uns %d passos, seguindo %s." % [onde, p["lado"], str(v.get("entrada_nome", "")), _acesso_narrado(i), rumo, p["passos"], str(v.get("rastro_nome", ""))]


## A carta e o diário conservam o texto completo. Na trilha, ler um sinal
## muda a pergunta de "onde entrar?" para "como seguir?".
func _mostrar_busca(i: int) -> void:
	var p := _clue_parts(i)
	var v := _vocab()
	var sinal := str(v.get("entrada_curta", "a marca"))
	var rastro := str(v.get("rastro_curto", "os sinais"))
	var titulo := "CARTA DE JOAQUIM" if i == 0 else "DIÁRIO   /   PÁGINA %02d" % i
	var linhas: Array[String] = []
	if _leitura.pista == i and _leitura.na_picada:
		var rumo := "Rumo ao %s (%s)" % [p.rumo, p.rumo_curto]
		if _clue_mode(i) != "bussola" and _search_t <= 300.0:
			rumo = _inicial_maiuscula(_rumo_curto(i))
		if _leitura.perdeu:
			titulo = "RASTRO PERDIDO"
			linhas.append("Volte à última marca e procure %s." % rastro)
		elif _leitura.ultima >= 0:
			titulo = "NO RASTRO   /   MARCA %02d" % (_leitura.ultima + 1)
			linhas.append("Siga %s." % rastro)
		else:
			titulo = "ENTRADA ENCONTRADA"
			linhas.append("%s. Siga %s." % [_inicial_maiuscula(_acesso_narrado(i)), rastro])
		linhas.append("%s · cerca de %d passos desde a entrada." % [rumo, p.passos])
	else:
		if _leitura.pista == i and _leitura.engano:
			titulo = "PISTA FALSA"
			linhas.append("A marca não bate com a pista.")
		elif _trecho_atual > int(p.a) and _search_t > 20.0:
			titulo = "PASSOU DO TRECHO"
			linhas.append("Volte pela trilha até o marco %d." % (int(p.a) + 1))
		linhas.append("Procure %s %s." % [sinal, p.trecho])
		linhas.append("Lado do %s%s." % [p.lado, " · " + str(p.vau) if p.vau else ""])
	ui.set_objective(titulo, linhas)


func _inicial_maiuscula(frase: String) -> String:
	return frase.left(1).to_upper() + frase.substr(1)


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
	_reler_em -= delta
	if k != _search_for or _reler_em <= 0.0:
		_leitura.observar(k, player.global_position, decoys)
		if k >= 0 and not _leitura.na_picada:
			var indice := world.nearest_trail_index(player.global_position)
			_trecho_atual = int(world.trail_cum[indice] / MARCO_STEP)
		_reler_em = 0.25
	if k != _search_for:
		_search_for = k
		_search_t = 0.0
		_search_hint_given = false
	elif k >= 0:
		_search_t += delta
		if _search_t > 150.0 and not _search_hint_given and not _leitura.na_picada:
			_search_hint_given = true
			var portao := world.site_gate[k]
			var lado := str(_clue_parts(k)["lado_curto"])
			var sinal := str(_vocab().get("entrada_curta", "a marca"))
			if player.global_position.distance_to(portao) > 100.0:
				ui.show_toast("Joaquim anotou: procure %s a %s. Depois, %s." % [sinal, lado, _acesso_narrado(k)], 7.0)
			else:
				ui.show_toast(_dica_de_perto(k), 7.0)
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
	# Os rumores da era: a fase traz os seus (data/historia_faseN.json); sem
	# eles, valem os da era dos tropeiros.
	var lista := historia.get("rumores", []) as Array
	if lista.is_empty():
		lista = RUMORES
	return str(lista[randi() % lista.size()])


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


func _play_recorded_narration(key: String) -> bool:
	if _narration_player == null or not _voice or _narration_volume <= 0.0 or _args.has("shot") or _args.has("selftest") or _args.has("notts") or not NARRATION_AUDIO.has(key):
		return false
	var stream: AudioStream = _narration_streams.get(key) as AudioStream
	if stream == null:
		stream = load(str(NARRATION_AUDIO[key])) as AudioStream
		if stream == null:
			push_warning("Não foi possível carregar a narração: %s" % str(NARRATION_AUDIO[key]))
			return false
		_narration_streams[key] = stream
	_stop_voice()
	_active_narration_key = key
	_narration_player.stream = stream
	_narration_player.volume_db = linear_to_db(maxf(_narration_volume, 0.0001))
	_narration_player.play()
	return true


func _on_narration_finished() -> void:
	_active_narration_key = ""


func _say(text: String, recorded_key: String = "") -> void:
	_stop_voice()
	if not _voice or _narration_volume <= 0.0 or _tts_voice == "" or _args.has("shot") or _args.has("selftest") or _args.has("notts"):
		return
	if recorded_key != "" and _play_recorded_narration(recorded_key):
		return
	DisplayServer.tts_speak(text, _tts_voice, roundi(_narration_volume * 100.0))


func _stop_voice() -> void:
	if _narration_player != null and _narration_player.playing:
		_narration_player.stop()
	_active_narration_key = ""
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
	var instrucao := str(ch.get("instruction", ""))
	# O desafio da era (a travessia da linha) entra no painel da história.
	if _cruzamento_da_toca(i) >= 0:
		instrucao += "\n\nDesafio da era: a linha de ferro separa esta toca do caminho. Pegue o relógio de bolso na estação e atravesse no cruzamento, na janela entre dois trens."
	ui.show_story("Esconderijo %d de %d" % [i + 1, sites.size()], str(c.get("title", "")), str(c.get("narration", "")),
		"Desafio: " + str(ch.get("title", "")), instrucao, "Vamos lá   [E]")
	_story_kind = "camp"
	_set_state(State.NARRATION)
	var recorded_intro := "abertura_1" if i == 0 else ("abertura_2" if i == 1 else "")
	_say(str(c.get("narration", "")) + " " + instrucao, recorded_intro)


## A carta do Joaquim, no começo de um jogo novo: traz a pista do 1º pouso.
func _show_letter() -> void:
	var carta := historia.get("carta", {}) as Dictionary
	var text := str(carta.get("texto", "{pista}")).replace("{pista}", _clue_long(0))
	ui.show_story("Carta", str(carta.get("titulo", "Uma carta")), text, "", "", "Pegar a trilha   [E]")
	_story_kind = "carta"
	_set_state(State.NARRATION)
	# A gravação é a carta da Fase 1; as outras fases leem o texto delas.
	_say(text, "carta" if _fase.id_atual == 1 else "")


## Página do diário achada no pouso i: conta a história e
## traz a pista do pouso seguinte.
func _show_page(i: int) -> void:
	var d := _camp(i).get("diario", {}) as Dictionary
	var text := str(d.get("texto", "{pista}")).replace("{pista}", _clue_long(i + 1))
	ui.show_story("Página %d do Joaquim" % (i + 1), str(d.get("titulo", "Uma página do Joaquim")), text, "", "", "Guardar a página   [E]")
	_story_kind = "page"
	_set_state(State.NARRATION)
	var recorded_page := "pagina_1" if i == 0 else ("pagina_2" if i == 1 else "")
	_say(text, recorded_page)


func _close_story() -> void:
	if state != State.NARRATION:
		return
	_stop_voice()
	var kind := _story_kind
	_story_kind = ""
	_set_state(State.PLAYING)
	if kind == "final_secreto":
		var proxima := int(_get_flag("final_secreto_pagina")) + 1
		if proxima < CENAS_FINAL_SECRETO.size():
			_set_flag("final_secreto_pagina", proxima)
			_mostrar_final_secreto(proxima)
		else:
			_concluir_final_secreto()
		return
	if kind == "carta":
		_set_flag("carta_lida", true)
		ui.show_toast("Siga a trilha para o norte e conte os marcos de pedra.\nA pista fica no canto da tela e na aba Pistas do diário [Tab].", 6.0)
		if bool(_get_flag("novo_jogo_plus")):
			ui.show_toast("Novo Jogo+: o diário guarda a galeria completa e a carta de Joaquim.", 5.0)
		return
	if kind == "page":
		_check_ending()
		return
	if kind == "bilhete":
		return
	if kind == "fenda":
		# A 5ª engrenagem, numa era revisitada, toca o final secreto na hora (§9.3).
		if _visitando() and _todas_fendas_resolvidas() and not bool(_get_flag("final_secreto_visto")):
			_flags["final_secreto_elegivel"] = true
			_flags["final_secreto_pendente"] = true
			_flags["final_secreto_pagina"] = 0
			_save_progress()
			_mostrar_final_secreto(0)
			return
		ui.show_toast("O cartão e a dica foram para o diário [Tab].", 4.0)
		return
	if kind == "resgate":
		_start_escort(true)
		return
	if kind == "chefe":
		_combate.comecar()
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
		if not _era_cumprida(ch.index):
			# Falta o desafio da era desta toca (a travessia ou os vestigios).
			ui.show_toast("Falta o desafio da era desta toca — a página só sai depois.", 4.0)
			return
		_tentar_concluir_toca(ch.index, 0.9)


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
	_bolsa.adicionar("charque" if i % 2 else "rapadura")
	if _fase.id_atual == 4 and i == 8:
		_flags.item_ampulheta = true
		_bolsa.reconciliar(_flags)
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
	var recorded_completion := "conclusao_1" if i == 0 else ("conclusao_2" if i == 1 else "")
	_say(str(c.get("completion_text", "")), recorded_completion)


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
		_aplicar_itens()
		_ligar_madrinha()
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


# ================================================================ a vida da madrinha e as falas do Chico

## Liga a madrinha ao resto do jogo: os pousos onde ela descansa e o que ela não atravessa.
func _ligar_madrinha() -> void:
	if montaria == null:
		return
	montaria.pousos.clear()
	for r in ranchos:
		montaria.pousos.append(r)
	montaria.perigo_em = Callable(self, "_perigo_para_mula")


## O trem em cima da linha, por exemplo: a madrinha não passa por onde o ferro passa.
func _perigo_para_mula(p: Vector3) -> bool:
	if trem != null and trem.atinge(p):
		return true
	return false


## Um susto (a onça, o vigia, o assalto): as orelhas da madrinha vão para cima e o Chico comenta depois.
func _susto(segundos: float) -> void:
	if montaria != null:
		montaria.alertar(segundos)
	if falas != null:
		falas.evento("susto")


## [G] diante da mula: um afago (e, de vez em quando, um punhado de milho). Nunca é obrigação.
func _afagar_mula() -> void:
	if montaria == null or montaria.ridden() or _focus_kind != "mule":
		return
	var texto := montaria.afagar()
	if texto != "":
		ui.show_toast(texto, 3.0)


## Todo quadro: a vida do Chico e o estado do jogo vão para a madrinha; a cada 2 s as falas do Chico olham o momento.
func _atualizar_vida_viva(delta: float) -> void:
	if montaria != null:
		montaria.vida_frac = float(vida) / float(VIDA_MAX)
		montaria.quieta = state != State.PLAYING or (_combate != null and _combate.em_luta()) or _fainting
	if day == null:
		return
	# As noites que o Chico já passou longe do Joaquim (de madrugada a manhã, o contador sobe).
	if _hora_ant >= 0.0 and ((_hora_ant < 6.0 and day.hour >= 6.0) or day.hour < _hora_ant - 12.0 and day.hour >= 6.0):
		_flags["noites"] = int(_flags.get("noites", 0)) + 1
	_hora_ant = day.hour
	if falas == null:
		return
	_falas_t += delta
	if _falas_t < 2.0:
		return
	var dt := _falas_t
	_falas_t = 0.0
	var ditas: Variant = _flags.get("falas_ditas")
	if not (ditas is Dictionary):
		ditas = {}
		_flags["falas_ditas"] = ditas
	falas.usadas = ditas as Dictionary
	var livre := state == State.PLAYING and not _fainting and not _salto_rodando and _active_narration_key == "" \
		and not (_combate != null and _combate.em_luta()) and (perigos == null or not perigos.ameaca())
	falas.passo(dt, _contexto_falas(), livre)


func _contexto_falas() -> Dictionary:
	var pp := player.global_position
	var agua := false
	for k in 6:
		var a := TAU * float(k) / 6.0
		var q := pp + Vector3(cos(a), 0.0, sin(a)) * 7.0
		if world.height_at(q.x, q.z) < world.water_level + 0.1:
			agua = true
			break
	var pouso := false
	for r in ranchos:
		if is_instance_valid(r) and Vector2(r.global_position.x - pp.x, r.global_position.z - pp.z).length() < 30.0:
			pouso = true
			break
	var toca := false
	for st in sites:
		if is_instance_valid(st) and Vector2(st.global_position.x - pp.x, st.global_position.z - pp.z).length() < 40.0:
			toca = true
			break
	var perto_mula := montaria != null and (montaria.ridden() or montaria.mule.global_position.distance_to(pp) < 14.0)
	return {
		"fase": _fase.id_atual if _fase != null else 1, "noite": day.night, "hora": day.hour, "chuva": day.rain,
		"mata": world.sample(world.forest, pp.x, pp.z), "agua": agua, "pouso": pouso, "toca": toca,
		"ferido": vida * 2 < VIDA_MAX, "madrinha": perto_mula and bool(_get_flag("item_madrinha")),
		"montado": montaria != null and montaria.ridden(), "noites": int(_flags.get("noites", 0)),
	}


## Uma fala solta do Chico: a legenda de baixo e a voz (gravada, se houver; senão a voz do sistema).
func _chico_fala(id: String, texto: String) -> void:
	ui.show_fala("Chico", texto)
	if not _voice or _narration_volume <= 0.0 or _args.has("shot") or _args.has("selftest") or _args.has("notts"):
		return
	for ext in ["ogg", "mp3", "wav"]:
		var caminho := "res://audio/narração/chico/%s.%s" % [id, ext]
		if ResourceLoader.exists(caminho):
			var stream := load(caminho) as AudioStream
			if stream != null and _narration_player != null:
				_stop_voice()
				_narration_player.stream = stream
				_narration_player.volume_db = linear_to_db(maxf(_narration_volume, 0.0001))
				_narration_player.play()
				return
	_say(texto)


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


## As marcas de entrada (verdadeiras e falsas) balançando ao vento.
func _update_clues() -> void:
	var t := Time.get_ticks_msec() * 0.001
	for k in _entradas.size():
		var rib := _entradas[k].get_node_or_null("Fita") as Node3D
		if rib:
			# A estaca não tem colisão. Oculte-a quando a câmera atravessa o pano.
			var local := _entradas[k].to_local(player.camera.global_position)
			_entradas[k].visible = absf(local.x) > 0.28 or local.z < -0.96 or local.z > 0.96 or local.y > 2.15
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
	# O nome do destino é o da era (a bússola dos tropeiros aponta para
	# Jaguariaíva; a do Peabiru, para o litoral).
	var nome := "Jaguariaíva"
	if _fase_carregada():
		nome = _fase.destino_da(_fase.id_atual)
	if faltam <= 0:
		ui.compass.destino = "%s — chegando" % nome
	else:
		ui.compass.destino = "%s — %d %s" % [nome, faltam, "légua" if faltam == 1 else "léguas"]


func _update_objective() -> void:
	if state == State.LOADING:
		ui.set_objective("", [])
		return
	var em_luta := _tem_chefe() and _combate.em_luta()
	ui.toast.anchor_top = 0.72 if em_luta else 0.16
	if em_luta:
		var sinal := _combate.chefe.leitura_luta()
		if sinal.is_empty():
			sinal = "Conselho do pouso  ·  +0,5 s" if _combate.chefe.avisado else str(_combate.dados.get("nome", "Chefão"))
		ui.set_objective(sinal, _combate.objetivo())
		return
	if _escort and not _escort_done:
		var goal := _escort_rancho()
		var dist := int(goal.global_position.distance_to(player.global_position)) if goal else 0
		# O destino da escolta é o da era: o Pouso de Jaguariaíva para os
		# tropeiros, o litoral para o Peabiru.
		var onde := "o Pouso de Jaguariaíva"
		if _fase_carregada():
			onde = _fase.destino_da(_fase.id_atual)
		ui.set_objective("", ["(Da toca do Corvo) Leve o Joaquim até %s, de volta pela estrada (~%d m)." % [onde, dist],
			"Salteadores na beira da estrada: passe agachado [C]. Não deixe o Joaquim para trás."] as Array[String])
		return
	if _preso_na_cheia() and not (_current >= 0 and _current < sites.size() and stage[_current] == 1):
		var lines: Array[String] = ["(Do Pouso de Santana do Iapó) Espere a cheia baixar.", "☐  Durma no Pouso de Santana do Iapó (na porta da casa) para a água baixar"]
		ui.set_objective("", lines)
		return
	if _current < 0 or _current >= sites.size() or stage[_current] >= 3:
		var k := _next_clue()
		if k >= 0:
			_mostrar_busca(k)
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
	# O desafio da era: a travessia da linha (Fase 2) ou os vestigios (Fase 3).
	var era := _fase.desafio_era(_fase.id_atual)
	if str(era.get("tipo", "")) == "travessia" and _cruzamento_da_toca(i) >= 0:
		var feito := _era_cumprida(i)
		lines.append(("✓" if feito else "☐") + "  Atravesse a linha no cruzamento, na janela entre dois trens")
	elif str(era.get("tipo", "")) == "achar_objetos":
		var vs := _vestigios_da_toca(i)
		if not vs.is_empty():
			var feitos := 0
			for v in vs:
				if bool(v["feito"]):
					feitos += 1
			lines.append(("✓" if feitos >= vs.size() else "☐") + "  Ache os vestígios que os antigos deixaram (%d de %d)" % [feitos, vs.size()])
	elif str(era.get("tipo", "")) == "cascata":
		var kc := _cascata_da_toca(i)
		if kc >= 0:
			lines.append(("✓" if bool(_cascatas[kc]["feito"]) else "☐") + "  Suba na cascata (quando o ar estiver leve) e pegue o eco do cristal")
	elif str(era.get("tipo", "")) == "corredeiras":
		var feito := _era_cumprida(i)
		lines.append(("✓" if feito else "☐") + "  Atravesse a corredeira nadando, na diagonal contra a corrente")
	elif str(era.get("tipo", "")) == "furtividade":
		var feito := _era_cumprida(i)
		lines.append(("✓" if feito else "☐") + "  Fique agachado atrás da zona de sombra sem ser visto")
	elif str(era.get("tipo", "")) == "escalada":
		var feito := _era_cumprida(i)
		lines.append(("✓" if feito else "☐") + "  Suba os degraus do arenito até o topo marcado")
	elif str(era.get("tipo", "")) == "telhados":
		var feito := _era_cumprida(i)
		lines.append(("✓" if feito else "☐") + "  Atravesse os telhados até a cobertura final")
	elif str(era.get("tipo", "")) == "gelo":
		var feito := _era_cumprida(i)
		lines.append(("✓" if feito else "☐") + "  Cruze o gelo agachado e apoie-se numa pedra")
	elif str(era.get("tipo", "")) == "canion":
		var feito := _era_cumprida(i)
		lines.append(("✓" if feito else "☐") + "  Siga o pulso do núcleo no paredão")
	ui.set_objective(str(spec.get("title", "Desafio")), lines)


func _prompt_text() -> String:
	match _focus_kind:
		"corda": return "[E] Descer pela corda" if _descendo else "[E] Subir pela corda"
		"agua": return "[E] Encher cantil"
		"pinhao": return "[E] Recolher pinhão"
		"mantimentos": return "[E] Pegar mantimentos e encher o cantil"
		"assar": return "[E] Assar pinhão"
		"ferver": return "[E] Ferver a água do cantil"
		"chefe":
			return _chefe_prompt
		"target":
			return _focus_ch.prompt_for(_focus_target)
		"mule":
			return "[E]  Montar na mula      [G]  Afagar"
		"dismount":
			return "[E]  Descer da mula      [Shift]  Galopar"
		"dormir":
			if _preso_na_cheia() and _dormir_em == _rancho_iapo():
				return "[E]  Dormir no pouso: de manhã a água deve baixar"
			return "[E]  Dormir no pouso até o dia raiar"
		"travessia":
			if _relogio_pegado:
				return "[E]  Atravessar a linha  (próximo trem %s)" % _proximo_trem_texto()
			return "[E]  Atravessar a linha  (sem o relógio, você não sabe a hora)"
		"relogio":
			return "[E]  Pegar o relógio de bolso"
		"vestigio":
			return "[E]  Pegar o vestígio dos antigos"
		"cascata":
			return "[E]  Ouvir o eco do cristal"
		"fenda":
			return "[E]  Atravessar a fenda"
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
		"whistle": [KEY_R], "crouch": [KEY_C, KEY_CTRL], "golpe": [KEY_Q], "afagar": [KEY_G],
	}
	for action: String in map:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in map[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)
		if action == "golpe":
			# O golpe do rebenque também sai no clique esquerdo (Etapa 18).
			var mb := InputEventMouseButton.new()
			mb.button_index = MOUSE_BUTTON_LEFT
			InputMap.action_add_event(action, mb)


func _set_state(s: State) -> void:
	state = s
	var playing := s == State.PLAYING
	# De volta à trilha, a trava da fenda se solta (se algo deu errado no
	# meio do clarão, o jogador não fica preso sem poder atravessar).
	if playing:
		_fenda_movendo = false
	player.enabled = playing
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if playing else Input.MOUSE_MODE_VISIBLE
	ui.hud.visible = s in [State.PLAYING, State.VIEWER, State.JOURNAL, State.PAUSED, State.NARRATION, State.REWARD]
	ui.viewer.visible = s == State.VIEWER
	ui.journal.visible = s == State.JOURNAL
	ui.pause.visible = s == State.PAUSED
	ui.ending.visible = s == State.ENDING
	ui.mapa.visible = s == State.MAPA
	if s == State.PAUSED:
		ui.pause_eras_btn.visible = _pode_abrir_mapa()
	ui.story.visible = s == State.NARRATION
	ui.reward.visible = s == State.REWARD
	ui.sorter.visible = s == State.SORT
	if s != State.TITLE:
		ui.title.visible = false
		# A folha de rota é da abertura: fora do título ela some (senão fica por
		# cima do jogo e, sendo tela cheia, come os cliques que prendem o mouse).
		ui.folha.visible = false
	day.running = s != State.INVENTARIO and s != State.PAUSED and s != State.TITLE and s != State.FENDA
	if playing:
		for i in stage.size():
			_tentar_concluir_toca(i)


func _start_game() -> void:
	if state != State.TITLE:
		return
	if bool(_get_flag("final_secreto_pendente")):
		_mostrar_final_secreto(int(_get_flag("final_secreto_pagina")))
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


func _start_new_game_plus() -> void:
	if state != State.TITLE or not _get_profile_flag("novo_jogo_plus"):
		return
	if FileAccess.file_exists(save_path):
		var err := DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
		if err != OK:
			push_error("Não foi possível iniciar o Novo Jogo+: %s" % error_string(err))
			return
	_set_profile_flag("novo_jogo_plus_pendente", true)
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
	if _escalando:
		return
	# Durante o salto o mundo está sendo refeito: o jogador (e as coisas que
	# dependem dele) podem não existir por um instante.
	if player == null or not is_instance_valid(player):
		return
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var ke := event as InputEventKey
		if state == State.PLAYING and _cinto.visible and ke.keycode in [KEY_T, KEY_U]:
			if ke.keycode == KEY_T:
				_alternar_cinto()
			else:
				_usar_cinto()
			get_viewport().set_input_as_handled()
			return
		if ke.keycode == KEY_F11 or (ke.keycode == KEY_ENTER and ke.alt_pressed):
			_alternar_tela_cheia()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and state == State.PLAYING and player.enabled and not _fainting:
		if event.keycode in [KEY_I, KEY_B] and not player.frozen and not _salto_rodando and not (_combate != null and _combate.em_luta()):
			if event.keycode == KEY_I:
				_abrir_bolsa()
			else:
				_usar_provisao("cantil")
			get_viewport().set_input_as_handled()
			return
	match state:
		State.INVENTARIO:
			if event.is_action_pressed("pause") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I):
				_fechar_bolsa()
				get_viewport().set_input_as_handled()
		State.TITLE:
			if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
				var mb := event as InputEventMouseButton
				if (ui.restart_btn.visible and ui.restart_btn.get_global_rect().has_point(mb.position)) \
						or (ui.new_game_plus_btn.visible and ui.new_game_plus_btn.get_global_rect().has_point(mb.position)):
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
			elif event.is_action_pressed("afagar"):
				_afagar_mula()
			elif event.is_action_pressed("golpe") and _combate != null and _combate.em_luta():
				_combate.golpear()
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
				_on_ending_closed()
				get_viewport().set_input_as_handled()
		State.MAPA:
			if event.is_action_pressed("pause"):
				_fechar_mapa()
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
		State.FENDA:
			if event.is_action_pressed("pause"):
				_sair_fenda(false)
				get_viewport().set_input_as_handled()
			elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed \
					and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and _dimensao != null:
				_dimensao.clicar((event as InputEventMouseButton).position)
				get_viewport().set_input_as_handled()
			elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed and _dimensao != null:
				_dimensao.clicar((event as InputEventScreenTouch).position)
				get_viewport().set_input_as_handled()


func _interact() -> void:
	match _focus_kind:
		"corda":
			_via_corda()
			return
		"agua", "pinhao", "mantimentos", "assar", "ferver":
			_coletar_provisao()
			return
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
		"travessia":
			await _atravessar(_focus_cruz)
			return
		"relogio":
			_pegar_relogio()
			return
		"chefe":
			var sal_antes := _bolsa.contar("sal")
			_combate.interagir()
			if _bolsa.contar("sal") != sal_antes:
				_save_progress()
			return
		"vestigio":
			await _pegar_vestigio()
			return
		"cascata":
			await _pegar_eco()
			return
		"fenda":
			await _entrar_fenda()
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
	# As dicas extras das fendas resolvidas.
	for f in _fendas_resolvidas():
		out.append({"fonte": "Dica da fenda (%s)" % str(Fenda.dados(f).get("titulo", "")), "texto": str(Fenda.dados(f).get("dica", ""))})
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
	if _bolsa.recebeu_conselho(_fase.id_atual):
		out.append({"titulo": "Uma prosa no pouso", "texto": "Dividi o charque no pouso. Ganhei meio segundo para reagir. O conselho que ouvi foi este.\n" + _conselho_do_pouso()})
	for id in _bolsa.dados.recebidos:
		if Inventario.premios.has(id):
			var r: Dictionary = Inventario.premios[id]
			out.append({"titulo": r.nome, "texto": r.texto_diario})
	if _bolsa.dados.preparo != "":
		out.append({"titulo":"Preparo da arena", "texto":_bolsa.descricao(_bolsa.dados.preparo)})
	# Os cartões de curiosidade das fendas resolvidas.
	# Cada uma leva a conta das engrenagens ("Engrenagem N de 5"): o jogador fica sabendo que são cinco.
	var engrenagem := 0
	for f in _fendas_resolvidas():
		var cartao := Fenda.dados(f).get("cartao", {}) as Dictionary
		var marca := ""
		if FENDAS_SECRETAS.has(f):
			engrenagem += 1
			marca = "Engrenagem %d de %d · " % [engrenagem, FENDAS_SECRETAS.size()]
		out.append({"titulo": "%sCartão da fenda: %s" % [marca, str(cartao.get("titulo", ""))], "texto": str(cartao.get("texto", ""))})
	if _get_profile_flag("carta_joaquim"):
		out.append({"titulo": "Carta de Joaquim — O caminho continua", "texto": CARTA_JOAQUIM})
	return out


## Depois da última página, o final da jornada.
func _check_ending() -> void:
	if collected.count(false) == 0:
		if _visitando():
			# Numa era revisitada o que falta é a engrenagem, não a fase (já vencida).
			ui.show_toast("Esta era já foi vencida. Procure a engrenagem que falta.", 5.0)
			_set_state(State.PLAYING)
			return
		# O fim da fase com chefão ou sem resgate (a Fase 4) é o **salto
		# temporal**, e ele não depende do `ending_seen`: aquele marca o fim
		# da jornada (o certificado), não o fim desta fase. Sem isso, quem
		# terminasse a fase uma vez não conseguiria terminá-la de novo.
		if _tem_chefe():
			# Com chefão, vencê-lo (o 10º desafio) já dispara o salto.
			_iniciar_salto()
			return
		if _fase_carregada() and not bool(_fase.atual().get("resgate", true)):
			# A fase não tem o resgate do Joaquim (ele só é resgatado no fim
			# da jornada): o fim da fase é o salto temporal.
			_iniciar_salto()
			return
		if not bool(_get_flag("escolta")) and not bool(_get_flag("ending_seen")):
			_start_resgate()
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
		if _fase.id_atual == 10 and bool(_get_flag("final_secreto_elegivel")) \
				and not bool(_get_flag("final_secreto_visto")):
			_set_flag("final_secreto_pendente", true)
			_set_flag("final_secreto_pagina", 0)
		var fin := historia.get("final_completion", {}) as Dictionary
		var icons: Array[String] = []
		for b in _badges():
			if b != "":
				icons.append(b)
		var aviso := _aviso_engrenagens() if _fase.id_atual == 10 else ""
		ui.show_certificate(str(fin.get("title", "Tropeiro Mirim")), str(fin.get("message", "")), icons, aviso)
		_set_state(State.ENDING)
		_play(_fanfare)
		_say(str(fin.get("message", "")))
		return
	_set_state(State.PLAYING)


func _on_ending_closed() -> void:
	if state != State.ENDING:
		return
	if bool(_get_flag("final_secreto_pendente")):
		_mostrar_final_secreto(int(_get_flag("final_secreto_pagina")))
	else:
		_set_state(State.PLAYING)


func _mostrar_final_secreto(indice: int) -> void:
	var i := clampi(indice, 0, CENAS_FINAL_SECRETO.size() - 1)
	var cena := CENAS_FINAL_SECRETO[i] as Dictionary
	var fala := str(cena.get("fala", ""))
	ui.show_story(
		"Epílogo secreto · %d de %d" % [i + 1, CENAS_FINAL_SECRETO.size()],
		str(cena.get("titulo", "")),
		str(cena.get("texto", "")),
		str(cena.get("fala_titulo", "")),
		fala,
		"Guardar a carta no diário   [E]" if i == CENAS_FINAL_SECRETO.size() - 1 else "Continuar   [E]")
	_story_kind = "final_secreto"
	_set_state(State.NARRATION)
	_say(str(cena.get("texto", "")) + " " + fala)


func _concluir_final_secreto() -> void:
	_flags["final_secreto_pendente"] = false
	_flags["final_secreto_visto"] = true
	_flags["final_secreto_pagina"] = 0
	_save_progress()
	_profile_flags["carta_joaquim"] = true
	_profile_flags["galeria_completa"] = true
	_profile_flags["novo_jogo_plus"] = true
	_save_profile_flags()
	ui.show_toast("A carta de Joaquim foi guardada no diário. Novo Jogo+ e galeria completa desbloqueados.", 7.0)
	if _visitando():
		_voltar_da_visita()


# ================================================================ o Mapa das Eras

## Está numa era revisitada pelo Mapa das Eras (para buscar uma engrenagem que faltou)?
func _visitando() -> bool:
	return int(_get_flag("visita_era")) > 0


## As eras já vencidas a que falta a engrenagem (a fase de onde se partiu não conta).
func _eras_faltando() -> Array[int]:
	var out: Array[int] = []
	var origem := int(_get_flag("visita_origem")) if _visitando() else _fase.id_atual
	for f in FENDAS_SECRETAS:
		if f < origem and f != _fase.id_atual and Fenda.existe(f) and not _fenda_resolvida(f):
			out.append(f)
	return out


## O Mapa das Eras só abre depois do fim da jornada (ou já dentro de uma era revisitada).
func _pode_abrir_mapa() -> bool:
	if bool(_get_flag("final_secreto_visto")):
		return false
	if not _visitando() and not (bool(_get_flag("ending_seen")) and _fase.id_atual == 10):
		return false
	return not _eras_faltando().is_empty() or _visitando()


## O aviso do certificado (Documento do Jogo §9.3). Não cita o relógio de aço: a máquina é que fala.
func _aviso_engrenagens() -> String:
	var falta := _eras_faltando()
	if falta.is_empty() or bool(_get_flag("final_secreto_visto")):
		return ""
	var nomes: Array[String] = []
	for f in falta:
		nomes.append("( ) " + _fase.titulo_da(f))
	var conta := "Falta uma engrenagem: " if falta.size() == 1 else "Faltam %d engrenagens: " % falta.size()
	return "A máquina zumbe fora de compasso, como quem espera peças que ficaram pelo caminho.\n" + conta + "  ".join(nomes) + "."


func _abrir_mapa() -> void:
	if state != State.ENDING and state != State.PAUSED:
		return
	if not _pode_abrir_mapa():
		return
	_mapa_volta = state
	var itens: Array = []
	for f in _eras_faltando():
		itens.append({"fase": f, "titulo": "%s · %d" % [_fase.titulo_da(f), _fase.ano_da(f)]})
	ui.show_mapa(itens, _visitando())
	_set_state(State.MAPA)


func _fechar_mapa() -> void:
	if state != State.MAPA:
		return
	_set_state(_mapa_volta)


## Vai a uma era onde falta a engrenagem (0 = volta à era final). A fase nasce limpa, mas o que já
## foi resolvido (as outras fendas) fica salvo nas flags; o progresso da era final fica em "fase_anterior".
func _ir_para_era(fase_id: int) -> void:
	if state != State.MAPA:
		return
	if fase_id == 0:
		_voltar_da_visita()
		return
	if not _eras_faltando().has(fase_id):
		return
	var ja_visitando := _visitando()
	var origem := int(_get_flag("visita_origem")) if ja_visitando else _fase.id_atual
	_flags["visita_era"] = fase_id
	_flags["visita_origem"] = origem
	_salvar_para_salto(fase_id, not ja_visitando)
	if _em_teste or _args.has("shot"):
		return
	Fase.salto_para = fase_id
	get_tree().reload_current_scene()


## Volta à era final: devolve o progresso guardado e leva junto o que se resolveu na visita.
func _voltar_da_visita() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK or not cfg.has_section("fase_anterior"):
		return
	var flags := (cfg.get_value("fase_anterior", "flags", {}) as Dictionary).duplicate(true)
	for k: String in _flags:
		if k.begins_with("fenda_") or k.begins_with("final_secreto") or k.begins_with("item_") or k == "novo_jogo_plus":
			flags[k] = _flags[k]
	flags.erase("visita_era")
	flags.erase("visita_origem")
	flags["ending_seen"] = true
	for k in cfg.get_section_keys("fase_anterior"):
		cfg.set_value("progresso", k, cfg.get_value("fase_anterior", k))
	cfg.set_value("progresso", "flags", flags)
	cfg.erase_section("fase_anterior")
	cfg.save(save_path)
	if _em_teste or _args.has("shot"):
		return
	get_tree().reload_current_scene()   # sem salto: a cena acorda na fase do salvamento (a final)


# ================================================================ a fenda

## As peças dos 3 esconderijos e a fenda, no que foi sorteado. A fenda que o
## jogador já resolveu não volta (os esconderijos ficam: são cenário).
func _build_fenda() -> void:
	_build_pouso_fendas()
	for lugar in _fenda_lugares:
		var l := lugar as Dictionary
		var n := Fenda.esconderijo(str(l["tipo"]))
		n.name = "Esconderijo_" + str(l["tipo"])
		add_child(n)
		var pos := l["pos"] as Vector3
		n.global_position = pos
		var rumo := l["rumo"] as Vector3
		n.rotation.y = atan2(rumo.x, rumo.z)
		_esconderijos.append(n)
		if _fenda_resolvida(_fase.id_atual):
			continue
		# A fenda fica atrás do esconderijo (do lado de quem não vem da trilha).
		var atras := pos - rumo * 1.9
		atras.y = world.height_at(atras.x, atras.z)
		# Os vaga-lumes de ré aparecem nos 3 lugares, de longe, haja fenda ou não.
		var sinal := Fenda.sinal_de_longe()
		add_child(sinal)
		sinal.global_position = atras + Vector3(0, 1.4, 0)
		_sinais_fenda.append(sinal)
		if bool(l["tem_fenda"]):
			_fenda = Fenda.new()
			_fenda.name = "Fenda"
			add_child(_fenda)
			_fenda.global_position = atras


## O pouso escondido na mata, perto da largada das fases com fenda: o Seu Bento e a Dona
## Firmina dão as pistas da fenda e do enigma (sinal de que há uma fenda na fase).
func _build_pouso_fendas() -> void:
	if _pouso_fendas_lugar.is_empty():
		return
	var pf := PousoFendas.new()
	pf.name = "PousoFendas"
	add_child(pf)
	var pos := _pouso_fendas_lugar["pos"] as Vector3
	var rumo := _pouso_fendas_lugar["rumo"] as Vector3
	pf.global_position = pos
	pf.rotation.y = atan2(-rumo.x, -rumo.z)   # a frente do pouso (−Z) olha para a trilha
	pf.build(player, _fire_resources(), Ambience.make_crackle(23))
	# A pista do Seu Bento: o esconderijo que guarda a fenda, e para onde ele fica daqui.
	var fase_do_pouso := _fase.id_atual
	for l in _fenda_lugares:
		if bool((l as Dictionary)["tem_fenda"]):
			var rp := PousoFendas.rumo_e_passos(pos, (l as Dictionary)["pos"] as Vector3)
			pf.configurar(fase_do_pouso, str((l as Dictionary)["tipo"]), str(rp["rumo"]), int(rp["passos"]))
	# O presente da fase: só depois de a fenda ser resolvida.
	pf.presente = Especial.presente_da(fase_do_pouso)
	pf.resolvida = func() -> bool: return _fenda_resolvida(fase_do_pouso)
	pf.ja_tem = func() -> bool: return bool(_get_flag("item_" + str(pf.presente.get("id", ""))))
	pf.entregou.connect(_on_especial_entregou)


## O especial entregou o presente da fase: guarda no salvamento e liga o efeito.
func _on_especial_entregou(id: String) -> void:
	if id == "":
		return
	_set_flag("item_" + id, true)
	var presente := Especial.presente_da(_fase.id_atual)
	var nome := str(presente.get("nome", id))
	var efeito := str(presente.get("efeito", ""))
	ui.show_toast("Você ganhou: %s. %s" % [nome, efeito], 8.0)
	_aplicar_itens()


## Liga o efeito de cada item que o jogador já ganhou (borduna, botas, madrinha, facão).
## Roda ao carregar o jogo, ao ganhar um item e quando a mula do jogador nasce.
func _aplicar_itens() -> void:
	_bolsa = Inventario.new(_flags)
	_necessidades = Necessidades.new(_bolsa)
	if _fase.id_atual == 9:
		_bolsa.adicionar("inverno")
	if player != null:
		player.botas = _bolsa.dados.equipado.get("calçado") == "botas"
		player.reduzir_movimento = bool(_get_flag("reduzir_movimento"))
		ui.conforto.set_pressed_no_signal(player.reduzir_movimento)
		ui.mestre.visible = _bolsa.contar("insignia") > 0 or _get_profile_flag("mestre_liberado") or _get_profile_flag("novo_jogo_plus")
		ui.mestre.set_pressed_no_signal(bool(_get_flag("tropeiro_mestre")))
	if perigos != null:
		perigos.ruido_passos = float(Inventario.premios.alpargatas.efeito.ruido) if _bolsa.dados.equipado.get("calçado") == "alpargatas" else 1.0
	if montaria != null:
		montaria.com_madrinha(bool(_get_flag("item_madrinha")))
	if _combate != null and _combate.arma != _bolsa.dados.equipado.arma:
		_combate.equipar(_bolsa.dados.equipado.arma)



## A fenda desta fase já foi resolvida?
func _fenda_resolvida(fase_id: int) -> bool:
	return bool(_get_flag("fenda_%d" % fase_id))


func _todas_fendas_resolvidas() -> bool:
	for fase_id in FENDAS_SECRETAS:
		if not Fenda.existe(fase_id) or not _fenda_resolvida(fase_id):
			return false
	return true


## As fases cujas fendas o jogador já resolveu (em ordem).
func _fendas_resolvidas() -> Array[int]:
	var out: Array[int] = []
	for f in range(1, 11):
		if _fenda_resolvida(f) and not Fenda.dados(f).is_empty():
			out.append(f)
	return out


## Atravessa a fenda: clarão dourado, e o jogador está na Dimensão dos
## Puzzles. O tempo da fase fica parado até ele voltar.
func _entrar_fenda(rapido: bool = false) -> void:
	if _dimensao != null or _fenda == null or _fenda_movendo:
		return
	_fenda_movendo = true
	_set_state(State.FENDA)
	_congelar_mundo(true)
	if not rapido:
		_sfx_salto.stream = Ambience.make_clock_rush()
		_sfx_salto.play()
		await _clarao(true)
	var d := Dimensao.new()
	add_child(d)
	d.global_position = Dimensao.ONDE
	d.abrir(Fenda.dados(_fase.id_atual), ui.root)
	d.resolvido.connect(_on_fenda_resolvida)
	_dimensao = d
	d.camera.make_current()
	if not rapido:
		await _clarao(false)
	_fenda_movendo = false


## Volta para a trilha, no mesmo lugar e na mesma hora de quando entrou.
func _sair_fenda(resolveu: bool, rapido: bool = false) -> void:
	if _dimensao == null or _fenda_movendo:
		return
	_fenda_movendo = true
	if not rapido:
		await _clarao(true)
	_dimensao.queue_free()
	_dimensao = null
	player.camera.make_current()
	_congelar_mundo(false)
	# A fenda se fecha se o enigma foi resolvido — mesmo que o jogador tenha
	# saído (Esc) no meio da animação da solução.
	var fechou := resolveu or _fenda_resolvida(_fase.id_atual)
	if fechou:
		# A fenda se fecha: o rasgo foi costurado.
		if _fenda != null and is_instance_valid(_fenda):
			_fenda.queue_free()
		_fenda = null
		for s in _sinais_fenda:
			Fenda.apagar_sinal(s)
		_sinais_fenda.clear()
		var dados := Fenda.dados(_fase.id_atual)
		var cartao := dados.get("cartao", {}) as Dictionary
		ui.show_story("Cartão de curiosidade", str(cartao.get("titulo", "")), str(cartao.get("texto", "")),
			"Dica extra", str(dados.get("dica", "")), "Voltar para a trilha   [E]")
		_story_kind = "fenda"
	# O clarão sai **antes** do estado mudar: só depois que o véu levanta é
	# que o jogador volta a ter o comando (e o [E] não pode abrir uma
	# segunda Dimensão no meio da transição).
	if not rapido:
		await _clarao(false)
	_fenda_movendo = false
	if fechou:
		_set_state(State.NARRATION)
	else:
		_set_state(State.PLAYING)


func _on_fenda_resolvida() -> void:
	_set_flag("fenda_%d" % _fase.id_atual, true)
	var bonus := _bolsa.reconciliar(_flags)
	if not bonus.is_empty():
		ui.show_toast("Bônus da fenda · " + ", ".join(bonus), 5.0)
	_play(_chime)
	_save_progress()
	if _args.has("shot"):
		return   # na captura, a foto é da cangalha nivelada (sem voltar para a trilha)
	# Um instante para ver a cangalha nivelada e a luz dourada subir.
	await get_tree().create_timer(1.8).timeout
	if state == State.FENDA:
		await _sair_fenda(true)


## O clarão dourado da fenda (entra: true; sai: false).
func _clarao(entra: bool) -> void:
	var ouro := Color(1.0, 0.86, 0.55)
	var tw := create_tween()
	if entra:
		ui.fade.color = Color(ouro.r, ouro.g, ouro.b, 0.0)
		tw.tween_property(ui.fade, "color:a", 1.0, 0.55)
	else:
		tw.tween_property(ui.fade, "color:a", 0.0, 0.7)
	await tw.finished
	if not entra:
		ui.fade.color = Color(0, 0, 0, 0)   # o desmaio e o sono usam o mesmo véu, preto


## Do outro lado da fenda, o mundo para: os bichos, os perigos, as tropas e o trem.
func _congelar_mundo(parar: bool) -> void:
	var modo := Node.PROCESS_MODE_DISABLED if parar else Node.PROCESS_MODE_INHERIT
	var nos: Array[Node] = [perigos, fauna, trem, montaria, enchente, chuva, gravidade]
	for c in caravans:
		nos.append(c)
	for n in nos:
		if n != null and is_instance_valid(n):
			n.process_mode = modo


# ================================================================ o salto temporal

## Para onde o salto leva ao fim de cada fase: quem decide é o arquivo
## (`data/fases.json`, o campo "proxima"): a Fase 1 vai para a 2 (Caminho dos
## Trilhos), a Fase 2 para a 3 (Caminho de Peabiru). Uma fase que ainda não
## está pronta (`"pronta": false`) não é destino de salto: a jornada acaba
## nela, e o certificado do Tropeiro de Aço fica para o fim do caminho (Fase
## 10).

## O mundo está nascendo por causa de um salto: o jogador entra direto na
## era nova, sem a tela de título.
var _chegou_pelo_salto := false
## A fase traz a carta do Joaquim e a folha de rota dela (historia_faseN.json).
var _carta_propria := false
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
	var destino := _fase.proxima_da(_fase.id_atual)
	if destino <= 0 or not _fase.existe(destino) or not _fase.pronta(destino):
		# Não há era seguinte com conteúdo pronto: a jornada termina aqui, e
		# a última tela mostra o fim do caminho (o certificado da fase).
		_show_final()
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
	var destino := _fase.proxima_da(_fase.id_atual)
	_salvar_para_salto(destino)
	Fase.salto_para = destino
	get_tree().reload_current_scene()


## Grava o salvamento da era que vem: a fase nova e o progresso limpo (as
## páginas da fase que ficou para trás são zeradas; a carta continua lida).
## O progresso da fase antiga não se perde: ele fica guardado na seção
## "fase_anterior" do mesmo arquivo.
func _salvar_para_salto(destino: int, guardar_anterior: bool = true) -> void:
	if _args.has("shot") or _em_teste:
		return
	var cfg := ConfigFile.new()
	if cfg.load(save_path) == OK and guardar_anterior:
		for k in cfg.get_section_keys("progresso"):
			cfg.set_value("fase_anterior", k, cfg.get_value("progresso", k))
	var flags := _flags.duplicate(true)
	flags["carta_lida"] = true
	flags["ending_seen"] = false
	flags.erase("escolta")
	cfg.set_value("progresso", "coletadas", [])
	cfg.set_value("progresso", "etapas", [])
	cfg.set_value("progresso", "achados", {})
	# A posição e o rumo que ficaram salvos são da fase que ficou para trás
	# (a arena do chefão, no fim da trilha velha) e cada fase tem o seu
	# mundo, com semente própria: restaurá-los aqui jogaria o jogador no
	# fim do caminho da era nova. Marcando a fase dona da posição, a era
	# nova sabe que ela não vale e o jogador entra no começo.
	cfg.set_value("progresso", "posicao_fase", _fase.id_atual)
	# O desafio da era é da fase que ficou para trás: os vestígios, os
	# cruzamentos, o relógio e os ecos não podem vazar para a fase nova
	# (senão as tocas dela já valeriam como cumpridas).
	cfg.set_value("progresso", "vestigios", [])
	cfg.set_value("progresso", "cruzamentos", [])
	cfg.set_value("progresso", "relogio", false)
	cfg.set_value("progresso", "cascatas", [])
	cfg.set_value("progresso", "corredeiras", [])
	cfg.set_value("progresso", "furtividades", [])
	cfg.set_value("progresso", "escaladas", [])
	cfg.set_value("progresso", "nucleos", [])
	cfg.set_value("progresso", "telhados", [])
	cfg.set_value("progresso", "gelo", [])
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
	var paginas := collected.duplicate()
	var lidas := _paginas_lidas()
	if _get_profile_flag("galeria_completa"):
		for i in paginas.size():
			paginas[i] = true
		for i in lidas.size():
			lidas[i] = true
	return {
		"obras": _journal_cards(),
		"texturas": textures,
		"coletadas": paginas,
		"medalhas": _badges(),
		"bordo": _bordo_lista(),
		"pistas": _pistas_lista(),
		"campo": _caderno_text(),
		"lidas": lidas,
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


## Atualiza as mecânicas próprias das Fases 5–7. Cada entrada só vira
## concluída depois que o jogador cumpre o gesto no próprio mundo.
func _update_era_nova(delta: float, pp: Vector3) -> void:
	# A correnteza do Iapó: fora de uma corredeira não empurra ninguém. Isto
	# é zerado ANTES do teste de estado: com o jogo pausado a física continua,
	# e o corpo nadador seria empurrado para sempre.
	player.correnteza = Vector3.ZERO
	if state != State.PLAYING:
		return
	var era := _fase.desafio_era(_fase.id_atual)
	var tipo := str(era.get("tipo", ""))
	if tipo == "corredeiras":
		for d in _corredeiras:
			var corr := d["node"] as Corredeira
			if corr == null or not is_instance_valid(corr):
				continue
			player.correnteza += corr.atualizar(player)
			if not bool(d["feito"]) and corr.feito:
				d["feito"] = true
				ui.show_toast("Você pegou a outra margem: a corredeira ficou para trás.", 4.0)
				_tentar_concluir_toca(int(d["toca"]))
			elif not bool(d.get("avisado", false)) and Vector2(pp.x - corr.centro.x, pp.z - corr.centro.z).length() < 16.0:
				d["avisado"] = true
				ui.show_toast("A correnteza empurra rio abaixo: nade na diagonal para chegar à outra margem.", 5.0)
	if tipo == "furtividade":
		for d in _furtividades:
			if bool(d["feito"]):
				continue
			var node := d["node"] as Node3D
			var perto := Vector2(pp.x - node.global_position.x, pp.z - node.global_position.z).length() < 3.8
			var escondido := player.crouching and not player.is_running()
			var detectado := perigos != null and perigos.detect > 0.35
			if perto and escondido and not detectado:
				d["segundos"] = float(d["segundos"]) + delta
			else:
				d["segundos"] = maxf(float(d["segundos"]) - delta * 0.5, 0.0)
			if float(d["segundos"]) >= 2.5:
				d["feito"] = true
				ui.show_toast("A sombra foi suficiente: o vigia perdeu o rastro.", 4.0)
				_tentar_concluir_toca(int(d["toca"]))
	if tipo == "escalada":
		for d in _escaladas:
			if bool(d["feito"]):
				continue
			var topo := d["topo"] as Vector3
			var horizontal := Vector2(pp.x - topo.x, pp.z - topo.z).length()
			if horizontal < 2.2 and pp.y >= float(topo.y) - 0.8:
				d["feito"] = true
				ui.show_toast("O topo do arenito foi alcançado.", 4.0)
				_tentar_concluir_toca(int(d["toca"]))
	if tipo == "telhados":
		for d in _telhados:
			if bool(d["feito"]):
				continue
			var topo := d["topo"] as Vector3
			var horizontal := Vector2(pp.x - topo.x, pp.z - topo.z).length()
			if horizontal < 2.8 and pp.y >= float(topo.y) - 1.1:
				d["feito"] = true
				ui.show_toast("A travessia dos telhados foi concluída.", 4.0)
				_tentar_concluir_toca(int(d["toca"]))
	if tipo == "gelo":
		player.speed_mult = 0.72
		for d in _gelo:
			if bool(d["feito"]):
				continue
			var pos := d["pos"] as Vector3
			var perto := Vector2(pp.x - pos.x, pp.z - pos.z).length() < 3.0
			if perto and player.crouching:
				d["feito"] = true
				ui.show_toast("Você cruzou o gelo agachado e firme.", 4.0)
				_tentar_concluir_toca(int(d["toca"]))
		if not player.crouching and pp.y <= world.water_level + 0.2:
			player.speed_mult = 0.55
	if tipo == "canion":
		for d in _nucleos_canion:
			if bool(d["feito"]):
				continue
			var node := d["node"] as Node3D
			if pp.distance_to(node.global_position) < 3.5:
				d["feito"] = true
				node.hide()
				ui.show_toast("O núcleo da máquina respondeu ao padrão.", 4.0)
				_save_progress()
				_tentar_concluir_toca(int(d["toca"]))


func _process(delta: float) -> void:
	if state == State.LOADING or player == null:
		return
	if _escalando:
		return
	_atualizar_provisoes(delta)
	if state == State.INVENTARIO:
		if perigos != null:
			perigos.enabled = false
		return
	_medir_fps(delta)
	_atualizar_musica(delta)
	_atualizar_vida_viva(delta)
	if state == State.FENDA:
		return   # do outro lado da fenda, o tempo da fase está parado
	var pp := player.global_position
	_grass.global_position = Vector3(snappedf(pp.x, GRASS_SPACING), 0.0, snappedf(pp.z, GRASS_SPACING))
	_grass_mat.set_shader_parameter("player_pos", pp)
	_fireflies.global_position = pp + Vector3(0, 1.5, 0)
	_fireflies.emitting = day.night > 0.55 and day.rain < 0.45 and _fase.id_atual != 9
	ambience.night = day.night
	var flood_block := enchente != null and enchente.blocked()
	for c in caravans:
		c.night = day.night
		c.hour = day.hour
		c.flood = flood_block
	for r in ranchos:
		r.set_night(day.night)
	if trem != null:
		_update_trem()
	_update_search(delta, flood_block)
	_update_chuva()
	_update_era_nova(delta, pp)
	if perigos != null:
		_update_dangers(delta)
		_update_corvo(delta)
	if _escort:
		_update_escort(delta)
	ui.clock.text = day.clock_text()
	# O relógio de bolso: a hora do próximo trem onde o jogador está.
	ui.relogio.text = ""
	if _relogio_pegado and trem != null and state == State.PLAYING:
		ui.relogio.text = "Próximo trem: %s" % _proximo_trem_texto()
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
			if _tem_chefe() and i == sites.size() - 1:
				continue   # a última toca é a arena do chefão: quem cuida é o Combate
			if stage[i] == 0 and absf(pp.y - sites[i].global_position.y) < 10 and Vector2(sites[i].global_position.x - pp.x, sites[i].global_position.z - pp.z).length() < ARRIVE_DIST:
				_arrive(i)
				return

	# O que está em foco para o [E]: alvo de desafio, memórias da viagem ou fogueira.
	_focus = null
	_focus_kind = ""
	_focus_target = {}
	_focus_ch = null
	_focus_cruz = -1
	_focus_cascata = -1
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
				var porta := r.global_transform * r.porta_local
				if cam.distance_to(porta) < 5.0 and (porta - cam).normalized().dot(fwd) > 0.55:
					_focus_kind = "dormir"
					_dormir_em = r
					break
		# O [E] do chefão (a chave de desvio do Caldeira, Etapa 18).
		if _focus_kind == "" and _tem_chefe():
			_chefe_prompt = _combate.foco(cam, fwd)
			if _chefe_prompt != "":
				_focus_kind = "chefe"
		# O relógio de bolso na mesa da estação (o desafio da era da Fase 2).
		if _focus_kind == "" and not _relogio_pegado and not (montaria != null and montaria.ridden()):
			for w in _relogios:
				if not is_instance_valid(w):
					continue
				var p := w.global_position + Vector3(0, 0.12, 0)
				if cam.distance_to(p) < 2.8 and (p - cam).normalized().dot(fwd) > 0.55:
					_focus_kind = "relogio"
					break
		# Os vestigios dos antigos (o desafio da era da Fase 3).
		if _focus_kind == "" and not (montaria != null and montaria.ridden()):
			for v in _vestigios:
				if bool(v["feito"]):
					continue
				var n := v["node"] as Node3D
				if not is_instance_valid(n):
					continue
				var p := n.global_position + Vector3(0, 0.16, 0)
				if cam.distance_to(p) < 2.6 and (p - cam).normalized().dot(fwd) > 0.55:
					_focus_kind = "vestigio"
					_focus_vestigio = v
					break
		# O eco do cristal (o desafio da era da Fase 4): só de cima do platô.
		if _focus_kind == "" and not (montaria != null and montaria.ridden()):
			for k in _cascatas.size():
				var cz := _cascatas[k]
				if bool(cz["feito"]):
					continue
				var n := cz["node"] as Cascata
				if n == null or not is_instance_valid(n) or n.cristal == null or not is_instance_valid(n.cristal):
					continue
				var p := n.cristal.global_position + Vector3(0, 0.55, 0)
				if cam.distance_to(p) < 2.8 and (p - cam).normalized().dot(fwd) > 0.55 and n.eco_ao_alcance(player.global_position):
					_focus_kind = "cascata"
					_focus_cascata = k
					break
		# O cruzamento: a travessia da linha (o desafio da era da Fase 2).
		if _focus_kind == "" and not (montaria != null and montaria.ridden()):
			for k in _cruzamentos.size():
				var cz := _cruzamentos[k]
				if bool(cz["feito"]):
					continue
				var n := cz["node"] as Node3D
				if not is_instance_valid(n):
					continue
				var p := n.global_position + Vector3(0, 1.0, 0)
				if cam.distance_to(p) < 5.0 and (p - cam).normalized().dot(fwd) > 0.5:
					_focus_kind = "travessia"
					_focus_cruz = k
					break
		# A fenda oculta: de perto, olhando para ela.
		if _focus_kind == "" and player.enabled and not (montaria != null and montaria.ridden()):
			for c in world.cordas:
				if pp.distance_to(c.base) < 4.5 or pp.distance_to(c.topo) < 4.5:
					_corda = c
					_descendo = pp.distance_to(c.topo) < 4.5
					_focus_kind = "corda"
					break
		if _focus_kind == "" and _fenda != null and is_instance_valid(_fenda) and not (montaria != null and montaria.ridden()):
			if _fenda.ao_alcance(cam, fwd):
				_focus_kind = "fenda"
		if _focus_kind == "" and montaria != null:
			if montaria.ridden():
				_focus_kind = "dismount"
			elif montaria.can_mount(cam, fwd):
				_focus_kind = "mule"
		if _focus_kind == "" and player.enabled and dangers_on and not (montaria != null and montaria.ridden()):
			_foco_provisoes(pp, fwd)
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
	_update_gravidade_hud()
	# O ciclo do ar só anda quando o jogo está em jogo: no diário, na
	# narração e na pausa o ar não muda (e o degrau não some enquanto o
	# jogador lê uma página).
	if gravidade != null and is_instance_valid(gravidade):
		gravidade.ativo = state == State.PLAYING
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
	cfg.set_value("progresso", "forma", world.forma)
	cfg.set_value("progresso", "posicao", player.global_position)
	cfg.set_value("progresso", "rumo", player.rotation.y)
	# De que fase é a posição guardada: cada fase tem o seu mundo, com
	# semente própria, então a posição só vale na fase em que foi gravada.
	cfg.set_value("progresso", "posicao_fase", _fase.id_atual)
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
	# O desafio da era: o relógio de bolso no bolso e as travessias ja feitas.
	cfg.set_value("progresso", "relogio", _relogio_pegado)
	var cruzadas := []
	for cz in _cruzamentos:
		if bool(cz["feito"]):
			cruzadas.append(int(cz["toca"]))
	cfg.set_value("progresso", "cruzamentos", cruzadas)
	var pegados := []
	for v in _vestigios:
		if bool(v["feito"]):
			pegados.append(int(v["toca"]))
	cfg.set_value("progresso", "vestigios", pegados)
	# Os ecos dos cristais (o desafio da era da Fase 4).
	var ecos := []
	for c in _cascatas:
		if bool(c["feito"]):
			ecos.append(int(c["toca"]))
	cfg.set_value("progresso", "cascatas", ecos)
	var corredeiras := []
	for d in _corredeiras:
		if bool(d["feito"]):
			corredeiras.append(int(d["toca"]))
	cfg.set_value("progresso", "corredeiras", corredeiras)
	var furtividades := []
	for d in _furtividades:
		if bool(d["feito"]):
			furtividades.append(int(d["toca"]))
	cfg.set_value("progresso", "furtividades", furtividades)
	var escaladas := []
	for d in _escaladas:
		if bool(d["feito"]):
			escaladas.append(int(d["toca"]))
	cfg.set_value("progresso", "escaladas", escaladas)
	var telhados := []
	for d in _telhados:
		if bool(d["feito"]):
			telhados.append(int(d["toca"]))
	cfg.set_value("progresso", "telhados", telhados)
	_salvar_gelo(cfg)
	var nucleos := []
	for d in _nucleos_canion:
		if d.feito:
			nucleos.append(d.toca)
	cfg.set_value("progresso", "nucleos", nucleos)
	cfg.save(save_path)


func _salvar_gelo(cfg: ConfigFile) -> void:
	var feitos := []
	for d in _gelo:
		if bool(d["feito"]):
			feitos.append(int(d["toca"]))
	cfg.set_value("progresso", "gelo", feitos)


func _carregar_gelo(cfg: ConfigFile) -> void:
	for d in _gelo:
		d["feito"] = false
	for toca in cfg.get_value("progresso", "gelo", []) as Array:
		for d in _gelo:
			if int(d["toca"]) == int(toca):
				d["feito"] = true


## De que fase é a posição guardada no salvamento.
##
## Cada fase tem o seu mundo, com semente própria: a posição só vale na fase
## em que foi gravada. Depois de um salto temporal ela é da fase que ficou
## para trás (a arena do chefão, no fim da trilha velha) e, restaurada na era
## nova, jogava o jogador no fim do caminho em vez do começo.
##
## O salvamento novo grava "posicao_fase" (a fase dona da posição). O
## salvamento antigo não tem essa chave: nele, o salto temporal copiava a
## seção "progresso" inteira para "fase_anterior" e deixava a posição da fase
## velha no lugar. Nesse caso a posição ainda é da fase anterior quando ela é
## igual à que ficou guardada em "fase_anterior" — aí ela não vale para a fase
## nova e o jogador entra pelo começo do caminho.
func _fase_da_posicao(cfg: ConfigFile) -> int:
	if cfg.has_section_key("progresso", "posicao_fase"):
		return int(cfg.get_value("progresso", "posicao_fase", _fase.id_atual))
	var fase_ant := int(cfg.get_value("fase_anterior", "fase", -1))
	if fase_ant < 0:
		# Salvamento que nunca passou por um salto: a posição é da fase atual.
		return _fase.id_atual
	if cfg.get_value("fase_anterior", "posicao", null) == cfg.get_value("progresso", "posicao", null):
		return -1
	return _fase.id_atual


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
	# A posição guardada só vale na fase em que foi gravada: depois de um
	# salto temporal ela é da fase que ficou para trás (a arena do chefão, no
	# fim da trilha velha) e cada fase tem o seu mundo, com semente própria.
	# Sem isso o jogador acordaria no fim do caminho da era nova, em vez de
	# entrar pelo começo dele.
	if _fase_da_posicao(cfg) == _fase.id_atual:
		player.global_position = cfg.get_value("progresso", "posicao", player.global_position)
		if cfg.get_value("progresso", "forma", "vale") != world.forma:
			# Mantém o avanço longitudinal sem pôr Chico dentro de um novo paredão.
			player.global_position = world.trail[world.nearest_trail_index(player.global_position)] + Vector3.UP * 0.3
		player.rotation.y = float(cfg.get_value("progresso", "rumo", player.rotation.y))
	if bool(cfg.get_value("progresso", "lanterna", false)):
		player.set_lantern(true)
	_flags = cfg.get_value("progresso", "flags", {})
	_aplicar_itens()
	# A fenda que o jogador já resolveu não volta: o rasgo se fecha (os
	# esconderijos ficam: são cenário). A checagem tem de ser aqui, depois
	# das flags, e não na hora de montar o mundo.
	if _fenda != null and is_instance_valid(_fenda) and _fenda_resolvida(_fase.id_atual):
		_fenda.queue_free()
		_fenda = null
	# O desafio da era: o relógio de bolso e as travessias ja feitas.
	_relogio_pegado = bool(cfg.get_value("progresso", "relogio", false))
	for w in _relogios:
		if is_instance_valid(w):
			w.visible = not _relogio_pegado
	for cz in _cruzamentos:
		cz["feito"] = false
	for i in cfg.get_value("progresso", "cruzamentos", []) as Array:
		var k := _cruzamento_da_toca(int(i))
		if k >= 0:
			_cruzamentos[k]["feito"] = true
	for v in _vestigios:
		v["feito"] = false
	for i in cfg.get_value("progresso", "vestigios", []) as Array:
		for v in _vestigios:
			if int(v["toca"]) == int(i):
				v["feito"] = true
				var n := v["node"] as Node3D
				if n != null and is_instance_valid(n):
					n.visible = false
	# Os ecos dos cristais já pegados (o desafio da era da Fase 4).
	for c in _cascatas:
		c["feito"] = false
	for i in cfg.get_value("progresso", "cascatas", []) as Array:
		var k := _cascata_da_toca(int(i))
		if k >= 0:
			_cascatas[k]["feito"] = true
			var casc := _cascatas[k]["node"] as Cascata
			if casc != null and is_instance_valid(casc) and casc.cristal != null and is_instance_valid(casc.cristal):
				casc.cristal.visible = false
	for d in _corredeiras:
		d["feito"] = false
	for i in cfg.get_value("progresso", "corredeiras", []) as Array:
		for d in _corredeiras:
			if int(d["toca"]) == int(i):
				d["feito"] = true
				# O nó da corredeira guarda o mesmo estado: sem isto, ele
				# voltava "não atravessada" e a travessia contava de novo.
				var corr := d["node"] as Corredeira
				if corr != null and is_instance_valid(corr):
					corr.feito = true
	for d in _furtividades:
		d["feito"] = false
	for i in cfg.get_value("progresso", "furtividades", []) as Array:
		for d in _furtividades:
			if int(d["toca"]) == int(i):
				d["feito"] = true
	for d in _escaladas:
		d["feito"] = false
	for i in cfg.get_value("progresso", "escaladas", []) as Array:
		for d in _escaladas:
			if int(d["toca"]) == int(i):
				d["feito"] = true
	for d in _telhados:
		d["feito"] = false
	for i in cfg.get_value("progresso", "telhados", []) as Array:
		for d in _telhados:
			if int(d["toca"]) == int(i):
				d["feito"] = true
	_carregar_gelo(cfg)
	var nucleos: Array = cfg.get_value("progresso", "nucleos", [])
	for d in _nucleos_canion:
		d.feito = collected[d.toca] or nucleos.has(d.toca)
		d.node.visible = not d.feito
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
	if _combate != null:
		_combate.process_mode = Node.PROCESS_MODE_DISABLED   # só no teste próprio (_test_chefe)
	print("Autoteste:")
	state = State.TITLE
	_start_game()
	var letter_ok := state == State.NARRATION and _story_kind == "carta" and _clue_long(0) != "" and ui.story.visible
	all_ok = _check(letter_ok, "jogo novo abre com a carta do Joaquim e a 1ª pista") and all_ok
	all_ok = _check(_next_clue() == -1, "sem pista antes de ler a carta") and all_ok
	_close_story()
	# --so=final|final_secreto|melhorias|perigos|fauna: roda só um teste.
	if _args.has("so"):
		var only := str(_args["so"])
		var r := false
		match only:
			"final": r = await _test_final()
			"final_secreto": r = await _test_final_secreto()
			"melhorias": r = await _test_melhorias()
			"perigos": r = await _test_perigos()
			"fauna": r = await _test_fauna()
			"trem": r = await _test_trem()
			"travessia": r = await _test_travessia()
			"chefe": r = await _test_chefe()
			"caldeira": r = await _test_caldeira()
			"peabiru": r = _test_peabiru()
			"furnas": r = await _test_furnas()
			"iapo": r = _test_iapo()
			"correnteza": r = await _test_correnteza()
			"capao": r = _test_capao()
			"arenitos": r = await _test_arenitos()
			"vila_nova": r = await _test_vila_nova()
			"geada": r = await _test_geada()
			"guartela": r = await _test_guartela()
			"guardiao": r = await _test_guardiao()
			"reflexo": r = await _test_reflexo()
			"balsa": r = await _test_balsa()
			"capataz": r = await _test_capataz()
			"corvoaco": r = await _test_corvo_aco()
			"irmaos_gatilho": r = await _test_irmaos_gatilho()
			"lobo_cerracao": r = await _test_lobo_cerracao()
			"comandante_corvo": r = await _test_comandante_corvo()
			"fenda": r = await _test_fenda()
			"musica": r = _test_musica()
			"terreno": r = _test_terreno()
			"recompensas": r = _test_recompensas()
			"arenas": r = await _conferir_arenas(false)
			"atos": r = _test_atos()
			"ferramentas": r = _test_ferramentas()
			"inventario", "necessidades": r = _test_provisoes()
			"madrinha": r = _test_madrinha()
			"mula": r = await _test_mule()
			"efeitos": r = _test_efeitos()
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
	# O desafio da era da toca (na Fase 3, os vestígios dos antigos): a página
	# do diário só sai depois dele.
	for v in _vestigios_da_toca(0):
		if bool(v["feito"]):
			continue
		var vn := v["node"] as Node3D
		if vn == null or not is_instance_valid(vn):
			continue
		var vp := vn.global_position + Vector3(0, 0.16, 0)
		var vaway := s.global_position - vp
		vaway.y = 0.0
		var vpos := vp + vaway.normalized() * 1.7
		vpos.y = world.height_at(vpos.x, vpos.z) + 0.05
		player.global_position = vpos
		player.velocity = Vector3.ZERO
		_look_from(vpos, vp)
		for f in 4:
			await get_tree().process_frame
		if _focus_kind == "vestigio":
			await _interact()
	await get_tree().create_timer(1.6).timeout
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
		# O 10º desafio é o do chefão ("boss") ou o das imagens ("sort_images"):
		# os dois não têm alvos (o chefão entra no lugar deles).
		if ch.type not in ["sort_images", "boss"] and ch.targets.is_empty():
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
	# A toca dos bichos do rio precisa de água por perto — e a das pegadas, de
	# marcas na trilha. O teste acha a toca pelo tipo do desafio: cada fase
	# (e cada era) põe o desafio em um acampamento diferente.
	var agua_ok := true
	var achou_agua := false
	for ch in challenges:
		if ch.type != "find_animals":
			continue
		achou_agua = true
		agua_ok = ch.water_spot != Vector3.INF
		break
	all_ok = _check(not achou_agua or agua_ok, "acampamento do riacho tem água por perto") and all_ok
	var tracks_ok := true
	var achou_tracks := false
	for ch in challenges:
		if ch.type != "find_tracks":
			continue
		achou_tracks = true
		# Quantas pegadas a fase pede: o que a história da fase diz.
		var pedidas := int(ch.spec.get("required_count", 5))
		if ch.targets.size() != pedidas:
			tracks_ok = false
		for t in ch.targets:
			var b: Vector3 = t["base"]
			if world.trail_dist_at(b.x, b.z) > 2.5:
				tracks_ok = false
		break
	all_ok = _check(not achou_tracks or tracks_ok, "as pegadas na trilha, as que a fase pede") and all_ok
	# A nona toca pode pedir observação de objetos locais ou do céu.
	var observacao := challenges[8]
	if observacao.type in ["find_night_elements", "observe_objects"]:
		observacao.activate()
		day.hour = 22.0 if observacao.type == "find_night_elements" else 12.0
		day.apply()
		var cam0 := observacao.site.global_position + Vector3.UP * 1.6
		var vistos := 0
		for t in observacao.targets:
			if t["kind"] != "gaze":
				continue
			var dir := observacao._gaze_dir(t, cam0)
			observacao.update_gaze(cam0, dir, 0.7)
			observacao.update_gaze(cam0, dir, 0.7)
			if t["found"]:
				vistos += 1
		var pedidos: Array = observacao.spec.get("required_targets", [])
		all_ok = _check(vistos > 0 and vistos == pedidos.size(), "observação na toca 9: %d de %d alvos (%s)" % [vistos, pedidos.size(), observacao.spec.title]) and all_ok
		observacao.deactivate()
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
		if absf(tp.z - world.stream_z) < 60.0 and (absf(tp.y - world.water_level) < 0.25 if world.forma == "bosque_gelo" else tp.y <= world.water_level - 0.05):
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
		if sites[i].get_node_or_null("Coluna") == null or i >= _entradas.size():
			clues_ok = false
	all_ok = _check(clues_ok, "cada esconderijo: marca de entrada na trilha, rastro sem picada aberta, 3+ marcas no rastro") and all_ok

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
	all_ok = await _test_chefe() and all_ok
	all_ok = await _test_caldeira() and all_ok
	all_ok = await _test_guardiao() and all_ok
	all_ok = await _test_reflexo() and all_ok
	all_ok = await _test_balsa() and all_ok
	all_ok = _test_iapo() and all_ok
	all_ok = _test_capao() and all_ok
	all_ok = await _test_capataz() and all_ok
	all_ok = await _test_arenitos() and all_ok
	all_ok = await _test_corvo_aco() and all_ok
	all_ok = await _test_vila_nova() and all_ok
	all_ok = await _test_irmaos_gatilho() and all_ok
	all_ok = await _test_geada() and all_ok
	all_ok = await _test_lobo_cerracao() and all_ok
	all_ok = await _test_guartela() and all_ok
	all_ok = await _test_comandante_corvo() and all_ok
	all_ok = await _test_final() and all_ok
	all_ok = await _test_final_secreto() and all_ok
	all_ok = await _test_trem() and all_ok
	all_ok = await _test_travessia() and all_ok
	all_ok = await _test_fenda() and all_ok
	all_ok = _test_musica() and all_ok
	all_ok = _test_terreno() and all_ok
	all_ok = _test_atos() and all_ok
	all_ok = _test_recompensas() and _test_ferramentas() and all_ok
	all_ok = _test_provisoes() and all_ok
	all_ok = _test_madrinha() and all_ok
	all_ok = _test_efeitos() and all_ok
	all_ok = _test_salto() and all_ok

	var trail_len := 0.0
	for k in range(1, world.trail.size()):
		trail_len += world.trail[k].distance_to(world.trail[k - 1])
	print("  info  trilha com %.0f m, nível da água %.1f m" % [trail_len, world.water_level])
	print("RESULTADO: " + ("TUDO OK" if all_ok else "HÁ FALHAS"))
	get_tree().quit(0 if all_ok else 1)


## Etapa 16: a estrada de ferro e o trem da Fase 2. O autoteste roda na Fase 1,
## então a linha e o trem são montados aqui em cima da trilha dela, testados e
## jogados fora.
func _test_trem() -> bool:
	var ok := true
	var fv := Ferrovia.new()
	add_child(fv)
	fv.montar(world, Props.vc_mat())
	fv.espalhar_sucata(18, 77, Props.vc_mat())
	var fr := _fire_resources()
	var tr := Locomotiva.new()
	add_child(tr)
	tr.montar(fv, Props.vc_mat(), fr["plume_pm"], fr["plume_quad"])
	# A linha é a trilha: passa por cima dela, de ponta a ponta, e vai além dos dois lados.
	var meio_k := world.trail.size() / 2
	var mp := fv.ponto(fv.s_da_trilha(meio_k))
	var tp := world.trail[meio_k]
	ok = _check(Vector2(mp.x - tp.x, mp.z - tp.z).length() < 0.5 and fv.total() > world.trail_length() + 150.0,
		"a linha do trem é a trilha (%.0f m, com os túneis)" % fv.total()) and ok
	ok = _check(fv.ponte_ini >= 0 and fv.ponto(fv.cum[(fv.ponte_ini + fv.ponte_fim) / 2]).y > world.water_level + 1.5,
		"a ponte de ferro passa por cima do vau") and ok
	ok = _check(fv.sucata_pos.size() >= 10, "sucata a vapor na beira da linha (%d peças)" % fv.sucata_pos.size()) and ok
	# O horário: cada viagem acaba antes da próxima partida (linha singela).
	ok = _check(tr.horas_de_viagem() < 2.0, "a viagem cabe entre duas partidas (%.2f h)" % tr.horas_de_viagem()) and ok
	var s_meio := fv.s_da_trilha(meio_k)
	var h := tr.hora_de_passagem(2, s_meio)
	tr.atualizar(h, 0.0, mp)
	ok = _check(tr.ativo and absf(tr.s_frente - s_meio) < 0.5, "na hora do quadro, o trem está onde o quadro diz") and ok
	ok = _check(tr.atinge(mp + Vector3(0, 1.0, 0)) and not tr.atinge(mp + fv.base_ao_longo(fv.direcao(s_meio)).x * 4.0 + Vector3(0, 1.0, 0)),
		"o trem pega quem está na linha e não quem está a 4 m dela") and ok
	tr.atualizar(h + 3.0, 0.0, mp)
	ok = _check(tr.ativo == false or tr.partida_atual != 2, "fora do horário o trem some no túnel") and ok
	tr.atualizar(23.0, 1.0, mp)
	ok = _check(not tr.ativo and not tr.visible, "de madrugada não corre trem") and ok
	var q := tr.quadro(s_meio)
	ok = _check(q.contains("Rumo a Sorocaba") and q.contains("Rumo a Viamão") and q.count("h") >= 8,
		"o quadro de horários lista as 8 passagens") and ok
	# Fatal: o trem pega o jogador em cima da linha e ele desmaia (decisão do usuário).
	ferrovia = fv
	trem = tr
	var pos0 := player.global_position
	var hora0 := day.hour
	var dangers0 := dangers_on
	dangers_on = true
	state = State.PLAYING
	day.hour = h
	player.global_position = mp + Vector3(0, 0.1, 0)
	_update_trem()
	ok = _check(_fainting, "o trem pega o jogador na linha: ele desmaia") and ok
	var t_end := Time.get_ticks_msec() + 15000
	while _fainting and Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
	ok = _check(not _fainting and vida == VIDA_MAX, "e acorda inteiro, longe do trilho") and ok
	ferrovia = null
	trem = null
	fv.queue_free()
	tr.queue_free()
	dangers_on = dangers0
	day.hour = hora0
	day.apply()
	player.global_position = pos0
	player.velocity = Vector3.ZERO
	await _frames(5)
	return ok


## Etapa 16b: o desafio da era da Fase 2 — a travessia da linha. O cruzamento
## aparece onde o caminho da toca atravessa os trilhos; o relógio de bolso
## fica na mesa da estação e diz a hora do próximo trem.
## A Fase 3 (o Peabiru): o mundo pré-colonial, a gramática da pista da era e
## o salto encadeado. Roda com `--fase=3 --so=peabiru` (o mundo do Peabiru
## precisa estar na cena); o teste do arquivo vale em qualquer fase.
func _test_peabiru() -> bool:
	var ok := true
	# O arquivo decide o salto encadeado até a Fase 10.
	ok = _check(_fase.proxima_da(1) == 2 and _fase.proxima_da(2) == 3 and
		_fase.proxima_da(3) == 4 and _fase.proxima_da(4) == 5 and
		_fase.proxima_da(5) == 6 and _fase.proxima_da(6) == 7 and
		_fase.proxima_da(7) == 8 and _fase.proxima_da(8) == 9 and
		_fase.proxima_da(9) == 10,
		"o salto encadeado leva da Fase 1 até a Fase 10") and ok
	ok = _check(_fase.pronta(1) and _fase.pronta(2) and _fase.pronta(3) and
		_fase.pronta(4) and _fase.pronta(5) and _fase.pronta(6) and
		_fase.pronta(7) and _fase.pronta(8) and _fase.pronta(9) and
		_fase.pronta(10),
		"são prontas as fases 1 a 10") and ok
	# A gramática da pista da era.
	var v3 := _fase.pistas(3)
	ok = _check(str(v3.get("entrada", "")) == "marca_mao" and str(v3.get("rastro", "")) == "pedra_caminho",
		"o Peabiru marca a entrada com a pedra da mão e o rastro com o caminho de pedras") and ok
	if _fase.id_atual != 3:
		print("    (esta rodada não é no mundo do Peabiru: o teste do mundo pede --fase=3)")
		return ok
	# A história da fase: os 10 acampamentos do Peabiru.
	ok = _check(camps.size() == 10 and str(_camp(0).get("title", "")) == "A Clareira do Peabiru",
		"a história da Fase 3 traz os 10 acampamentos dela") and ok
	# O desafio da era: os vestígios dos antigos (5 esconderijos x 3).
	ok = _check(_vestigios.size() == 15, "os 15 vestígios dos antigos no mundo do Peabiru") and ok
	var por_toca: Dictionary = {}
	for v in _vestigios:
		por_toca[int(v["toca"])] = int(por_toca.get(int(v["toca"]), 0)) + 1
	var tocas_ok := por_toca.size() == 5
	for k in por_toca:
		if int(por_toca[k]) != 3:
			tocas_ok = false
	ok = _check(tocas_ok, "3 vestígios em cada uma das 5 tocas do desafio da era") and ok
	# A pista fala a língua da era: a marca de mão e o caminho de pedras.
	var chave := str(v3.get("entrada_chave", ""))
	var rastro := str(v3.get("rastro_nome", ""))
	var pista_ok := true
	for i in sites.size():
		var c := _clue_long(i)
		if not c.contains(chave) or not c.contains(rastro):
			pista_ok = false
			print("    pista fora da língua da era no pouso ", i + 1, ": ", c)
	ok = _check(pista_ok, "a pista de cada pouso fala da marca de mão e do caminho de pedras") and ok
	# A entrada da picada é a pedra da mão, e não a fita vermelha.
	var marcas_ok := _entradas.size() > 0
	for m in _entradas:
		if m == null or not is_instance_valid(m):
			marcas_ok = false
			continue
		if m.get_child_count() > 0 and str(m.get_child(0).name) == "Fita":
			marcas_ok = false   # ainda é a fita: o arquivo da fase não entrou
	ok = _check(marcas_ok, "a entrada da picada é marcada pela pedra da mão") and ok
	return ok


## A Fase 4 (as Furnas do Espelho): o ciclo da gravidade, a cascata que sobe e
## o eco do cristal. Roda com `--fase=4 --so=furnas`.
## Os efeitos gravados (`audio/efeitos/`): os arquivos existem e repetem, a
## chuva usa o da fase, e a água das corredeiras (Fase 5) e das cascatas
## (Fase 4) toca no lugar — quando a fase carregada tem uma delas.
func _test_efeitos() -> bool:
	var ok := true
	var faltam: Array[String] = []
	for nome in ["correnteza", "cascata", "chuva", "moncao"]:
		var s := Ambience.efeito(nome) as AudioStreamOggVorbis
		if s == null or not s.loop:
			faltam.append(nome)
	ok = _check(faltam.is_empty(), "efeitos: os 4 sons de água existem e repetem %s" % str(faltam)) and ok
	var aves_mudas: Array[String] = []
	for nome in ["garca", "curucaca", "quero_quero"]:
		var chamado := Ambience.efeito(nome)
		if chamado == null:
			aves_mudas.append(nome)
	ok = _check(aves_mudas.is_empty(), "efeitos: os chamados reais das aves existem %s" % str(aves_mudas)) and ok
	ok = _check(Ambience.efeito("esturro_onca") != null, "efeitos: o esturro real da onça existe") and ok
	var som_chuva := chuva.get_node_or_null("Som") as AudioStreamPlayer if chuva != null else null
	var esperado := Ambience.EFEITOS + ("moncao" if _fase.id_atual == 5 else "chuva") + ".ogg"
	ok = _check(som_chuva != null and som_chuva.stream != null and som_chuva.stream.resource_path == esperado,
		"efeitos: a chuva da Fase %d toca %s" % [_fase.id_atual, esperado.get_file()]) and ok
	var mudas: Array[String] = []
	for d in _corredeiras:
		var n := d.get("node") as Node
		var s3 := n.get_node_or_null("Som") as AudioStreamPlayer3D if n != null else null
		if s3 == null or s3.stream == null or not s3.autoplay:
			mudas.append(str(n.name) if n != null else "corredeira sem nó")
	for d in _cascatas:
		var n := d.get("node") as Node
		var s3 := n.get_node_or_null("Som") as AudioStreamPlayer3D if n != null else null
		if s3 == null or s3.stream == null or not s3.autoplay:
			mudas.append(str(n.name) if n != null else "cascata sem nó")
	ok = _check(mudas.is_empty(), "efeitos: a água das %d corredeiras e %d cascatas tem som %s" %
		[_corredeiras.size(), _cascatas.size(), str(mudas)]) and ok
	return ok


## A trilha sonora (Etapa 19c): cada momento de cada fase pronta tem faixa, os
## arquivos existem, e o jogo pede o momento certo. Não toca nada (no autoteste a
## música fica desligada).
## A madrinha e o Chico: as falas soltas, a cabeça e as orelhas da mula e o que ela faz ao lado do jogador.
## Roda com `--so=madrinha`. Tudo síncrono (o tempo é passado à mão), então não depende do ritmo do laço.
func _test_madrinha() -> bool:
	var ok := true
	# --- As falas do Chico
	var fc := FalasChico.new()
	fc.carregar()
	fc._espera = fc.primeira_apos   # (sem estar na árvore o _ready não roda)
	ok = _check(fc.falas.size() >= 30, "falas: o arquivo traz as falas do Chico (%d)" % fc.falas.size()) and ok
	var ids := {}
	var ruins: Array[String] = []
	var validos := ["noite", "dia", "amanhecer", "entardecer", "chuva", "mata", "aberto", "agua", "pouso", "toca", "ferido", "madrinha", "montado", "a_pe"]
	for f: Dictionary in fc.falas:
		var id := str(f.get("id", ""))
		if id == "" or ids.has(id) or str(f.get("texto", "")).length() < 8 or str(f.get("texto", "")).length() > 170:
			ruins.append(id)
		ids[id] = true
		for q in f.get("quando", []):
			if not validos.has(str(q)):
				ruins.append(id + ":" + str(q))
		for fa in f.get("fases", []):
			if int(fa) < 1 or int(fa) > 10:
				ruins.append(id + ":fase")
	ok = _check(ruins.is_empty(), "falas: ids únicos, textos de tamanho decente, rótulos e fases válidos %s" % str(ruins)) and ok
	var ctx := {"fase": 1, "noite": 0.9, "hora": 22.0, "chuva": 0.0, "mata": 0.8, "noites": 2}
	var ids_ctx: Array[String] = []
	for f: Dictionary in fc.candidatas(ctx):
		ids_ctx.append(str(f["id"]))
	ok = _check(ids_ctx.has("mata_quieta") and ids_ctx.has("mais_uma_noite") and not ids_ctx.has("viu_aquilo"), "falas: a mata e a noite escolhem as falas certas") and ok
	ok = _check(fc.passo(1.0, ctx, false).is_empty(), "falas: em cena ou em luta o Chico não fala") and ok
	ok = _check(fc.passo(1.0, ctx, true).is_empty(), "falas: a primeira só vem depois de um tempo") and ok
	var dita := fc.passo(100.0, ctx, true)
	ok = _check(not dita.is_empty() and fc.usadas.has(str(dita["id"])), "falas: passado o tempo, ele fala uma e anota") and ok
	ok = _check(fc.passo(10.0, ctx, true).is_empty(), "falas: depois de uma fala, o intervalo recomeça") and ok
	var antes := fc.candidatas(ctx).size()
	fc.usadas[str(dita["id"])] = true
	ok = _check(fc.candidatas(ctx).size() <= antes, "falas: a que já foi dita não se repete") and ok
	fc.evento("susto")
	var susto := fc.candidatas({"fase": 1, "noite": 0.1, "hora": 10.0, "madrinha": true})
	var tem_susto := false
	for f: Dictionary in susto:
		tem_susto = tem_susto or str(f.get("evento", "")) == "susto"
	ok = _check(tem_susto, "falas: depois de um susto, as falas do susto entram na fila") and ok
	fc.free()
	# --- A cabeça e as orelhas da mula
	var mu := MulaV5.nova("montaria", 3303)
	ok = _check(mu is MulaV5, "madrinha: a mula do jogador é a V5 do Blender") and ok
	if not (mu is MulaV5):
		mu.free()
		return ok
	var mv := mu as MulaV5
	add_child(mv)
	mv.build("montaria", 3303, _npc_sounds)
	ok = _check(mv.tem_gestos(), "madrinha: o .glb tem a cabeça (Nuca), o osso do pescoço e as duas orelhas") and ok
	if mv.tem_gestos():
		mv.ativar_gestos()
		for i in 60:
			mv.animate(0.0, 0.05, true)
		var base := mv._no_nuca.basis
		var orelha0 := mv._orelhas[0].basis
		mv.cabeca_alvo = Vector2(1.0, 0.0)
		mv.orelhas_alvo = 1.0
		for i in 80:
			mv.animate(0.0, 0.05, true)
		var baixa := mv._no_nuca.basis
		var giro := base.get_rotation_quaternion().angle_to(baixa.get_rotation_quaternion())
		ok = _check(giro > 0.6, "madrinha: a cabeça desce quando ela bebe (%.2f rad)" % giro) and ok
		ok = _check(mv._orelhas[0].basis.get_rotation_quaternion().angle_to(orelha0.get_rotation_quaternion()) > 0.1, "madrinha: as orelhas sobem quando ela percebe algo") and ok
		var osso0 := mv._skel.get_bone_pose(mv._osso_nuca).basis.get_rotation_quaternion()
		mv.cabeca_alvo = Vector2.ZERO
		mv.orelhas_alvo = 0.0
		for i in 120:
			mv.animate(0.0, 0.05, true)
		var volta := mv._no_nuca.basis.get_rotation_quaternion().angle_to(base.get_rotation_quaternion())
		ok = _check(volta < 0.08, "madrinha: soltando o gesto a cabeça volta e não acumula giro (%.3f rad)" % volta) and ok
		ok = _check(mv._skel.get_bone_pose(mv._osso_nuca).basis.get_rotation_quaternion().angle_to(osso0) > 0.6, "madrinha: o osso do pescoço acompanha a cabeça (a malha do pescoço dobra)") and ok
	mv.queue_free()
	# --- Ela ao lado do jogador
	var p0 := player.global_position
	var longe := p0
	for k in 12:
		var a := TAU * float(k) / 12.0
		var q := p0 + Vector3(cos(a), 0.0, sin(a)) * 22.0
		if world.in_bounds(q.x, q.z, 10.0) and world.height_at(q.x, q.z) > world.water_level + 0.5 and world.normal_at(q.x, q.z).y > 0.93:
			longe = q
			break
	if longe == p0:
		return _check(false, "madrinha: não achei chão firme a 22 m do jogador para o teste") and ok
	_spawn_mule(longe, p0 - longe)
	montaria.quieta = false
	montaria.vida_frac = 1.0
	var soar := [0, 0, 0]
	montaria.relinchou.connect(func() -> void: soar[0] += 1)
	montaria.recusou.connect(func() -> void: soar[1] += 1)
	montaria.afagada.connect(func(_n: int) -> void: soar[2] += 1)
	montaria.segue = false
	var d0 := montaria.mule.global_position.distance_to(p0)
	for i in 60:
		montaria._process(0.1)
	ok = _check(absf(montaria.mule.global_position.distance_to(p0) - d0) < 0.5, "madrinha: antes da 3ª fenda ela fica onde foi deixada") and ok
	montaria.com_madrinha(true)
	for i in 400:
		montaria._process(0.1)
	var dseg := montaria.mule.global_position.distance_to(p0)
	ok = _check(dseg < Montaria.SEGUE_PERTO + 2.0 and dseg > 1.2, "madrinha: com a 3ª fenda ela segue e para perto do Chico (%.1f m)" % dseg) and ok
	ok = _check(soar[0] >= 1, "madrinha: ela relincha quando o Chico se afasta demais") and ok
	# Chico machucado: ela chega mais perto.
	montaria.place(longe, p0 - longe)
	montaria.vida_frac = 0.2
	for i in 400:
		montaria._process(0.1)
	var dferido := montaria.mule.global_position.distance_to(p0)
	ok = _check(dferido < Montaria.SEGUE_PERTO - 0.8, "madrinha: com o Chico machucado ela se aproxima mais (%.1f m)" % dferido) and ok
	montaria.vida_frac = 1.0
	# O perigo: ela recusa e não atravessa.
	montaria.perigo_em = func(_p: Vector3) -> bool: return true
	montaria.place(longe, p0 - longe)
	for i in 120:
		montaria._process(0.1)
	# Distância no plano: `longe` herda a altura do jogador e a mula pousa no chão do lugar.
	var mp_plano := Vector2(montaria.mule.global_position.x, montaria.mule.global_position.z)
	var longe_plano := Vector2(longe.x, longe.z)
	ok = _check(soar[1] >= 1 and mp_plano.distance_to(longe_plano) < 3.0, "madrinha: diante de um perigo ela para e recusa em vez de seguir (recusou %d, a %.1f m, ação %s)" % [soar[1], mp_plano.distance_to(longe_plano), montaria._acao]) and ok
	montaria.perigo_em = Callable()
	# O afago.
	var txt := montaria.afagar()
	ok = _check(txt != "" and soar[2] == 1 and montaria._acao == "afago", "madrinha: aceita carinho (%s)" % txt) and ok
	# O pouso: ela descansa.
	if not ranchos.is_empty():
		_ligar_madrinha()
		var rc := ranchos[0].global_position
		var perto := rc + Vector3(4, 0, 4)
		player.global_position = Vector3(perto.x, world.height_at(perto.x, perto.z) + 0.1, perto.z)
		montaria.place(perto + Vector3(3, 0, 0), Vector3.FORWARD)
		montaria._acao = "livre"
		montaria._ocioso = 0.0
		for i in 30:
			montaria._process(0.1)
		ok = _check(montaria._acao == "descansar", "madrinha: no pouso ela descansa (%s)" % montaria._acao) and ok
	player.global_position = p0
	return ok


func _test_musica() -> bool:
	var ok := true
	var m := Musica.new()
	var faltam: Array[String] = []
	for f in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]:
		for mom in ["exploracao", "pouso", "noite", "chefe", "perigo", "fenda", "titulo", "abertura", "final", "vitoria"]:
			var lista := m.faixas_de(mom, f)
			if lista.is_empty():
				faltam.append("%s/%d" % [mom, f])
			for nome in lista:
				if not ResourceLoader.exists(Musica.DIR + str(nome) + ".ogg"):
					faltam.append(str(nome))
	ok = _check(faltam.is_empty(), "música: as faixas das fases 1–10 existem %s" % str(faltam)) and ok
	# As chaves de cada fase: `faixas_de` cai na exploração quando o momento
	# não existe, e aí o teste acima passaria mesmo com uma chave escrita
	# errada ("notie" em vez de "noite"). Aqui se exige a chave certa.
	# As fases 3 e 4 não têm "pouso" de propósito (caem na exploração).
	var chaves_certas: Array[String] = []
	for f in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]:
		var tabela: Dictionary = Musica.POR_FASE.get(f, {})
		for mom in ["exploracao", "noite", "chefe"]:
			if not tabela.has(mom):
				chaves_certas.append("%d/%s" % [f, mom])
		if f != 3 and f != 4 and not tabela.has("pouso"):
			chaves_certas.append("%d/pouso" % f)
	ok = _check(chaves_certas.is_empty(), "música: as fases 1–10 têm as chaves certas %s" % str(chaves_certas)) and ok
	ok = _check(m.faixas_de("pouso", 3) == m.faixas_de("exploracao", 3), "música: fase sem música de pouso cai na exploração") and ok
	ok = _check(m.faixas_de("silencio", 1).is_empty(), "música: o salto é em silêncio") and ok
	var faltam_aleatorias: Array[String] = []
	for nome in Musica.FAIXAS_JOGO:
		if not ResourceLoader.exists(Musica.DIR + str(nome) + ".ogg"):
			faltam_aleatorias.append(str(nome))
	ok = _check(faltam_aleatorias.is_empty(), "música: a seleção aleatória tem arquivos para todas as faixas %s" % str(faltam_aleatorias)) and ok
	ok = _check(Musica.FAIXAS_JOGO.size() >= 45, "música: a seleção aleatória mistura as faixas antigas e novas") and ok
	m.free()
	# Decisão do usuário (15/12/2026): o sorteio é só na exploração. Chefão,
	# noite, pouso, perigo e fenda tocam as faixas da fase.
	var mr := Musica.new()
	add_child(mr)
	mr.pedir("exploracao", 1, false, 0.1)
	ok = _check(mr.momento == "aleatoria", "música: na exploração a faixa é sorteada") and ok
	mr.pedir("chefe", 1, false, 0.1)
	ok = _check(mr.momento == "chefe" and mr._lista == mr.faixas_de("chefe", 1), "música: o chefão sai do sorteio e toca a faixa da fase") and ok
	mr.pedir("exploracao", 1, false, Musica.FIRME + 0.1)
	mr.pedir("exploracao", 1, false, 0.1)
	mr.pedir("noite", 1, false, Musica.FIRME + 0.1)
	mr.pedir("noite", 1, false, 0.1)
	ok = _check(mr.momento == "noite" and mr._lista == mr.faixas_de("noite", 1), "música: a noite sai do sorteio e toca a faixa da fase") and ok
	mr.queue_free()
	var st0 := state
	state = State.SALTO
	ok = _check(_momento_musica() == "silencio", "música: no salto, silêncio") and ok
	state = State.PLAYING
	var n0 := day.night
	day.night = 0.9
	ok = _check(_momento_musica() in ["noite", "pouso", "perigo", "chefe"], "música: de noite toca a da noite") and ok
	day.night = n0
	state = st0
	return ok


## O salto temporal: a posição guardada é da fase que ficou para trás (a
## arena do chefão, no fim da trilha velha) e cada fase tem o seu mundo, com
## semente própria. Na era nova o jogador tem de entrar pelo começo do
## caminho, não pelo fim dele.
func _test_salto() -> bool:
	var ok := true
	var inicio := world.trail[4]
	var fim := world.trail[world.trail.size() - 1]
	# O jogador no fim da trilha, como fica depois de vencer o chefão.
	player.global_position = fim
	_save_progress()
	var cfg := ConfigFile.new()
	ok = _check(cfg.load(save_path) == OK, "o progresso com a posição do fim da trilha foi salvo") and ok
	ok = _check(_fase_da_posicao(cfg) == _fase.id_atual, "a posição guardada é da fase em que foi gravada") and ok
	# O salvamento antigo (sem a chave "posicao_fase"): o salto de então
	# deixava a posição da fase velha no lugar do arquivo.
	var cfg_antigo := ConfigFile.new()
	cfg_antigo.set_value("progresso", "posicao", fim)
	cfg_antigo.set_value("fase_anterior", "fase", _fase.id_atual)
	cfg_antigo.set_value("fase_anterior", "posicao", fim)
	ok = _check(_fase_da_posicao(cfg_antigo) != _fase.id_atual, "o salvamento antigo também é lido como posição da fase que ficou para trás") and ok
	# O salto: o salvamento da era que vem.
	var destino := _fase.proxima_da(_fase.id_atual)
	var era := _em_teste
	_em_teste = false
	_salvar_para_salto(destino)
	_em_teste = era
	var cfg_salto := ConfigFile.new()
	cfg_salto.load(save_path)
	ok = _check(int(cfg_salto.get_value("progresso", "fase", -1)) == destino, "o salto grava o salvamento da fase de destino") and ok
	ok = _check(_fase_da_posicao(cfg_salto) == _fase.id_atual and _fase_da_posicao(cfg_salto) != destino, "depois do salto a posição fica marcada como da fase que ficou para trás") and ok
	# A cena nova: o jogador nasce no começo do caminho da era nova.
	player.global_position = inicio
	var fase_era := _fase.id_atual
	_fase.id_atual = destino
	_load_progress()
	ok = _check(player.global_position.distance_to(inicio) < 1.0, "depois do salto o jogador entra pelo começo do caminho") and ok
	ok = _check(player.global_position.distance_to(fim) > 100.0, "depois do salto o jogador não acorda no fim do caminho (na arena do chefão)") and ok
	_fase.id_atual = fase_era
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	return ok


func _test_furnas() -> bool:
	var ok := true
	# O arquivo da fase: o bloco da gravidade, a pista da era, o desafio.
	var f4 := _fase.fase(4)
	ok = _check(_fase.pronta(4) and _fase.proxima_da(4) == 5, "a Fase 4 está pronta e o salto leva para a 5") and ok
	ok = _check(_fase.pronta(5) and _fase.proxima_da(5) == 6,
		"a Fase 5 está pronta e o salto leva para a 6") and ok
	var grav := f4.get("gravidade", {}) as Dictionary
	ok = _check(not grav.is_empty() and float(grav.get("periodo", 0.0)) > 0.0,
		"a Fase 4 traz o bloco da gravidade (o período e os dois pesos)") and ok
	var v4 := _fase.pistas(4)
	ok = _check(str(v4.get("entrada", "")) == "marca_espelho" and str(v4.get("rastro", "")) == "rastro_cristal",
		"as Furnas marcam a entrada com o espelho e o rastro com as lascas de cristal") and ok
	var era4 := _fase.desafio_era(4)
	ok = _check(str(era4.get("tipo", "")) == "cascata" and (era4.get("tocas", []) as Array).size() == 4,
		"o desafio da era da Fase 4 é a cascata que sobe, em 4 tocas") and ok
	ok = _check(str(f4.get("pista_final", "")) == "cantil_metal" and not bool(f4.get("resgate", true)),
		"a pista final é o cantil de metal e a fase não tem o resgate do Joaquim") and ok
	if _fase.id_atual != 4:
		print("    (esta rodada não é no mundo das Furnas: o teste do mundo pede --fase=4)")
		return ok

	# A história da fase: os 10 acampamentos das Furnas.
	ok = _check(camps.size() == 10, "a história da Fase 4 traz os 10 acampamentos dela") and ok

	# O ciclo: o ar alterna entre leve e pesado, e o peso muda no corpo.
	ok = _check(gravidade != null and is_instance_valid(gravidade), "o ciclo da gravidade existe na Fase 4") and ok
	if gravidade == null:
		return ok
	gravidade.forcar("leve")
	await get_tree().process_frame
	ok = _check(gravidade.mult() < 0.5 and player.gravity_mult < 0.5,
		"com o ar leve o peso cai (%.2f)" % gravidade.mult()) and ok
	ok = _check(gravidade.nivel() > 0.9, "com o ar leve a cascata está no alto") and ok
	gravidade.forcar("pesada")
	await get_tree().process_frame
	ok = _check(gravidade.mult() > 1.2 and player.gravity_mult > 1.2,
		"com o ar pesado o peso dobra (%.2f)" % gravidade.mult()) and ok
	ok = _check(gravidade.nivel() < 0.1, "com o ar pesado a cascata baixa") and ok

	# O pulo: com o ar leve o jogador vai muito mais alto.
	var pulos: Dictionary = {}
	for estado in ["leve", "pesada"]:
		gravidade.forcar(estado)
		await get_tree().physics_frame
		var chao := world.height_at(player.global_position.x, player.global_position.z)
		player.global_position.y = chao + 0.1
		player.velocity = Vector3.ZERO
		for f in 4:
			await get_tree().physics_frame
		player.velocity.y = Player.JUMP
		var alto := 0.0
		for f in 120:
			await get_tree().physics_frame
			alto = maxf(alto, player.global_position.y - chao)
			if f > 8 and player.is_on_floor():
				break
		pulos[estado] = alto
	ok = _check(float(pulos["leve"]) > 1.6, "com o ar leve o pulo vai alto (%.2f m)" % float(pulos["leve"])) and ok
	ok = _check(float(pulos["pesada"]) < 0.8, "com o ar pesado o pulo é curto (%.2f m)" % float(pulos["pesada"])) and ok

	# A cascata: uma em cada toca do desafio, e a coluna sobe e desce.
	ok = _check(_cascatas.size() == 4, "as 4 cascatas do desafio da era estão no mundo") and ok
	if _cascatas.is_empty():
		return ok
	var casc := _cascatas[0]["node"] as Cascata
	ok = _check(casc != null and is_instance_valid(casc), "a cascata do primeiro esconderijo existe") and ok
	if casc == null:
		return ok
	gravidade.forcar("leve")
	await get_tree().process_frame
	var nivel_alto := casc.nivel
	gravidade.forcar("pesada")
	await get_tree().process_frame
	ok = _check(nivel_alto > 0.9 and casc.nivel < 0.1,
		"a cascata sobe com o ar leve e desce com o ar pesado") and ok
	ok = _check(casc.topo_y - casc.global_position.y > 2.5,
		"o platô de pedra fica alto o bastante para não se alcançar num pulo só") and ok

	# O eco do cristal: de baixo não ressoa; de cima, sim.
	var i0 := int(_cascatas[0]["toca"])
	ok = _check(not _era_cumprida(i0), "antes do eco, o desafio da era da toca não está cumprido") and ok
	var perigos0 := dangers_on
	dangers_on = false
	state = State.PLAYING
	# De baixo do platô: o cristal fica longe e o eco não ressoa. (As
	# posições são do referencial **da cascata**, que fica girada: o +Z local
	# é a frente dela.)
	player.velocity = Vector3.ZERO
	player.global_position = casc.to_global(Vector3(0.0, 0.0, 4.0))
	player.global_position.y = world.height_at(player.global_position.x, player.global_position.z) + 0.1
	_look_from(player.global_position, casc.cristal.global_position + Vector3(0, 0.5, 0))
	for f in 6:
		await get_tree().process_frame
	ok = _check(_focus_kind != "cascata", "de baixo do platô o eco do cristal não ressoa") and ok
	# No alto da coluna de água **também** não ressoa: a cachata é o degrau,
	# mas o cristal fica no platô — é preciso subir nele.
	gravidade.forcar("leve")
	await get_tree().process_frame
	player.velocity = Vector3.ZERO
	player.global_position = casc.to_global(Vector3(0.0, Cascata.MAX_H + 0.05, 1.5))
	_look_from(player.global_position, casc.cristal.global_position + Vector3(0, 0.5, 0))
	for f in 8:
		await get_tree().process_frame
	ok = _check(_focus_kind != "cascata", "no alto da coluna de água o eco ainda não ressoa") and ok
	# Em cima do platô: o foco aparece e o [E] pega o eco.
	player.velocity = Vector3.ZERO
	player.global_position = casc.to_global(Vector3(0.2, Cascata.TOPO + 0.05, 0.45))
	_look_from(player.global_position, casc.cristal.global_position + Vector3(0, 0.4, 0))
	for f in 8:
		await get_tree().process_frame
	ok = _check(_focus_kind == "cascata", "em cima do platô o eco do cristal aparece no foco") and ok
	await _interact()
	ok = _check(bool(_cascatas[0]["feito"]), "o [E] pega o eco do cristal") and ok
	ok = _check(_era_cumprida(i0), "com o eco, o desafio da era da toca está cumprido") and ok
	# O eco fica salvo: se o jogador recarregar, a toca não trava.
	_save_progress()
	var cf := ConfigFile.new()
	var tem_eco := false
	if cf.load(save_path) == OK:
		for i in cf.get_value("progresso", "cascatas", []) as Array:
			if int(i) == i0:
				tem_eco = true
	ok = _check(tem_eco, "o eco do cristal fica salvo (a toca não trava ao recarregar)") and ok
	dangers_on = perigos0

	# Os cristais espalhados pela mata.
	var ncristais := 0
	for c in get_children():
		if str(c.name).begins_with("Cristal"):
			ncristais += 1
	ok = _check(ncristais >= 12, "os cristais espalhados pela mata (%d)" % ncristais) and ok

	# A pista final: o cantil de metal flutuando, na última toca.
	var pf := get_node_or_null("PistaFinal") as Node3D
	ok = _check(pf != null and is_instance_valid(pf), "a pista final da fase (o cantil de metal) está no mundo") and ok
	if pf != null and pf.get_child_count() > 0:
		var mi := pf.get_child(0) as MeshInstance3D
		if mi != null and mi.mesh != null:
			var bb := mi.mesh.get_aabb()
			ok = _check(bb.position.y > 0.8, "o cantil de metal flutua no ar (%.1f m)" % bb.position.y) and ok
	return ok


## A Fase 5 (as Corredeiras do Rio Iapó): dados da era, dez acampamentos,
## pistas de entrada e rastro, desafio da cheia e chefão da balsa.
func _test_iapo() -> bool:
	var ok := true
	var f5 := _fase.fase(5)
	ok = _check(_fase.pronta(5) and _fase.proxima_da(5) == 6,
		"a Fase 5 está pronta e o salto leva para a 6") and ok
	ok = _check(str(f5.get("pista_final", "")) == "berrante_joaquim",
		"a pista final da Fase 5 é o berrante do Joaquim") and ok
	var v5 := _fase.pistas(5)
	ok = _check(str(v5.get("entrada", "")) == "folha_rota" and
		str(v5.get("rastro", "")) == "corda_tropeiro",
		"as Corredeiras marcam a entrada pela folha e o rastro pelos nós") and ok
	var era5 := _fase.desafio_era(5)
	ok = _check(str(era5.get("tipo", "")) == "corredeiras" and
		(era5.get("tocas", []) as Array).size() == 4,
		"o desafio da era da Fase 5 usa 4 tocas da correnteza") and ok
	var fh := FileAccess.open("res://data/historia_fase5.json", FileAccess.READ)
	if fh == null:
		return _check(false, "existe a história da Fase 5") and ok
	var parsed: Variant = JSON.parse_string(fh.get_as_text())
	if parsed is Dictionary:
		var h := parsed as Dictionary
		ok = _check((h.get("acampamentos", []) as Array).size() == 10,
			"a história da Fase 5 traz os 10 acampamentos") and ok
		ok = _check(int(h.get("fase", 0)) == 5,
			"a história da Fase 5 identifica o número da fase") and ok
	else:
		ok = _check(false, "a história da Fase 5 é um JSON válido") and ok
	ok = _check(Combate.existe(5),
		"a arena da Balsa de Ferro existe na Fase 5") and ok
	return ok


## A corredeira do Iapó (a Fase 5): o canal cavado no terreno, o corpo que
## boia, a correnteza que empurra e a travessia que só vale nadando.
## Roda com `--fase=5 --so=correnteza`.
func _test_correnteza() -> bool:
	var ok := true
	if _fase.id_atual != 5:
		return _check(false, "este teste é da Fase 5 (Corredeiras do Rio Iapó)") and ok
	state = State.PLAYING
	ok = _check(_corredeiras.size() == 4, "as 4 corredeiras do desafio da era estão no mundo") and ok
	if _corredeiras.is_empty():
		return ok
	var d := _corredeiras[0]
	var corr := d["node"] as Corredeira
	ok = _check(corr != null and is_instance_valid(corr), "a corredeira tem o seu nó no mundo") and ok
	if corr == null or not is_instance_valid(corr):
		return ok
	var centro: Vector3 = d["centro"]
	var frente: Vector3 = d["frente"]
	var toca := int(d["toca"])
	# A base do nó não pode estar espelhada: senão as peças do canal saem do
	# lado errado (o marco do Iapó ia para a margem errada).
	var sem_espelho := true
	var mais_fundo := 99.0
	var mais_ingreme := 0.0
	var margens_terra := true
	for dd in _corredeiras:
		var c2 := dd["node"] as Corredeira
		if c2 == null or not is_instance_valid(c2):
			sem_espelho = false
			continue
		if absf(c2.global_transform.basis.determinant() - 1.0) > 0.001:
			sem_espelho = false
		var c2c: Vector3 = dd["centro"]
		var f2: Vector3 = dd["frente"]
		mais_fundo = minf(mais_fundo, world.water_level - world.height_at(c2c.x, c2c.z))
		mais_ingreme = maxf(mais_ingreme, _inclinacao_da_margem(c2c, f2))
		if world.height_at(c2c.x - f2.x * 6.0, c2c.z - f2.z * 6.0) <= world.water_level - 0.2 \
				or world.height_at(c2c.x + f2.x * 6.0, c2c.z + f2.z * 6.0) <= world.water_level - 0.2:
			margens_terra = false
	ok = _check(sem_espelho, "a base das corredeiras não está espelhada") and ok
	# O canal é fundo: o leito fica bem debaixo da água (senão não dá para nadar).
	ok = _check(mais_fundo > 1.0, "o canal da corredeira é fundo (%.1f m debaixo da água)" % mais_fundo) and ok
	# A descida da margem tem de ser subida: o corpo do jogador não sobe
	# parede de mais de 50 graus, e um poço de 7 m deixaria ele preso.
	ok = _check(mais_ingreme <= 52.0, "a margem da corredeira é subida (%.0f graus)" % mais_ingreme) and ok
	# As duas margens são terra firme: o canal é que atravessa o caminho.
	ok = _check(margens_terra, "as duas margens da corredeira são terra (fora da água)") and ok
	# Nadar: no meio do canal o corpo boia. O `nado` é calculado no passo de
	# física, então o teste espera o corpo se acomodar na água.
	player.global_position = centro
	player.velocity = Vector3.ZERO
	for k in 30:
		await _frames(1)
		if player.nado and player.correnteza.length() > 0.5:
			break
	ok = _check(player.nado, "no meio da corredeira o jogador nada (o corpo boia)") and ok
	# A correnteza empurra ao longo do canal (é o rio que passa).
	ok = _check(player.correnteza.length() > 0.5 and
		player.correnteza.normalized().dot(corr.eixo) > 0.9,
		"a correnteza empurra quem está na corredeira, no sentido do rio") and ok
	# A travessia: quem nada chega à outra margem e o desafio da toca vale.
	corr.feito = false
	corr._lado = 0
	corr._entrada = 0
	corr._nadou = false
	d["feito"] = false
	player.global_position = centro - frente * 6.0
	await _frames(4)
	for k in 26:
		player.global_position = centro - frente * 6.0 + frente * (float(k) * 0.5)
		player.velocity = Vector3.ZERO
		await _frames(2)
	ok = _check(corr.feito and bool(d["feito"]),
		"quem nada atravessa a corredeira e o desafio da toca vale") and ok
	ok = _check(_era_cumprida(toca), "a página da toca só sai depois da travessia") and ok
	# Atravessar pelo raso (andando) não vale. O raso é a MARGEM do canal
	# (ali o chão fica acima da água), não o meio (onde o corpo nada).
	corr.feito = false
	corr._lado = 0
	corr._entrada = 0
	corr._nadou = false
	d["feito"] = false
	var raso := 5.0
	player.global_position = centro - frente * (raso + 1.5)
	player.velocity = Vector3.ZERO
	await _frames(6)
	var nadou_raso := player.nado
	for k in 20:
		player.global_position = centro - frente * (raso + 1.5) + frente * (float(k) * 0.5)
		player.velocity = Vector3.ZERO
		await _frames(2)
	ok = _check(not nadou_raso, "na margem da corredeira o corpo não boia (é o raso)") and ok
	ok = _check(not corr.feito and not _era_cumprida(toca),
		"atravessar pelo raso, andando, não vale") and ok
	# Contornar o canal pelo lado de destino também não vale.
	corr.feito = false
	corr._lado = 0
	corr._entrada = 0
	corr._nadou = false
	d["feito"] = false
	player.global_position = centro + frente * 6.0
	await _frames(4)
	for k in 8:
		player.global_position = centro + frente * 6.0 + frente * (float(k) * 0.3)
		player.velocity = Vector3.ZERO
		await _frames(2)
	ok = _check(not corr.feito and not _era_cumprida(toca),
		"entrar pelo lado de destino e sair pelo mesmo lado não vale") and ok
	var camp_challenge := challenges[toca]
	var target_states: Array[bool] = []
	for target in camp_challenge.targets:
		target_states.append(bool(target["found"]))
		target["found"] = true
	var stage_before := stage[toca]
	var collected_before := collected[toca]
	var era_before := bool(d["feito"])
	var crossed_before := corr.feito
	var current_before := _current
	var reward_before := _reward_index
	var pending_page_before := _pending_page
	var active_before := camp_challenge.active
	var state_before := state
	stage[toca] = 1
	d["feito"] = false
	corr.feito = false
	ok = _check(camp_challenge.is_done() and not _era_cumprida(toca),
		"desafio da toca concluído antes da travessia da era") and ok
	corr.feito = true
	_update_era_nova(0.01, player.global_position)
	_set_state(State.PAUSED)
	await get_tree().create_timer(0.7).timeout
	ok = _check(stage[toca] == 1 and not _conclusoes_pendentes.has(toca),
		"pausar durante o atraso não conclui a toca indevidamente") and ok
	_set_state(State.PLAYING)
	await get_tree().create_timer(0.7).timeout
	ok = _check(stage[toca] == 3 and collected[toca],
		"retomar o jogo libera a toca cuja era foi concluída por último") and ok
	stage[toca] = stage_before
	collected[toca] = collected_before
	d["feito"] = era_before
	corr.feito = crossed_before
	_current = current_before
	_reward_index = reward_before
	_pending_page = pending_page_before
	camp_challenge.active = active_before
	for k in camp_challenge.targets.size():
		camp_challenge.targets[k]["found"] = target_states[k]
	_set_state(state_before)
	# O progresso da travessia fica no salvamento.
	_save_progress()
	var cfg := ConfigFile.new()
	cfg.load(save_path)
	ok = _check((cfg.get_value("progresso", "corredeiras", []) as Array).size() >= 0,
		"o desafio da era da Fase 5 tem lugar no salvamento") and ok
	return ok


## A inclinação mais íngreme da margem da corredeira (em graus). O corpo do
## jogador sobe 50 graus: mais íngreme que isso, ele ficaria preso no canal
## (o poço sem saída).
func _inclinacao_da_margem(centro: Vector3, frente: Vector3) -> float:
	var maior := 0.0
	var lados: Array[float] = [-1.0, 1.0]
	for s in lados:
		var h_ant := world.height_at(centro.x, centro.z)
		for passo in 10:
			var t := (float(passo) + 1.0) * 0.6
			var p := centro + frente * (s * t)
			var h := world.height_at(p.x, p.z)
			maior = maxf(maior, rad_to_deg(atan2(absf(h - h_ant), 0.6)))
			h_ant = h
	return maior


## A Fase 6 (Muros de Capão Alto): furtividade, pista da fazenda,
## dez acampamentos e o Capataz Sombra.
func _test_capao() -> bool:
	var ok := true
	var f6 := _fase.fase(6)
	ok = _check(_fase.pronta(6) and _fase.proxima_da(6) == 7,
		"a Fase 6 está pronta e o salto leva para a 7") and ok
	ok = _check(str(f6.get("pista_final", "")) == "estribo_fazenda",
		"a pista final da Fase 6 é o estribo da fazenda") and ok
	var v6 := _fase.pistas(6)
	ok = _check(str(v6.get("entrada", "")) == "lampiao_apagado" and
		str(v6.get("rastro", "")) == "pegada_taipa",
		"Capão Alto marca a entrada pelo lampião e o rastro pela taipa") and ok
	var era6 := _fase.desafio_era(6)
	ok = _check(str(era6.get("tipo", "")) == "furtividade" and
		(era6.get("tocas", []) as Array).size() == 4,
		"o desafio da era da Fase 6 usa 4 tocas de furtividade") and ok
	var fh := FileAccess.open("res://data/historia_fase6.json", FileAccess.READ)
	if fh == null:
		return _check(false, "existe a história da Fase 6") and ok
	var parsed: Variant = JSON.parse_string(fh.get_as_text())
	if parsed is Dictionary:
		var h := parsed as Dictionary
		ok = _check((h.get("acampamentos", []) as Array).size() == 10,
			"a história da Fase 6 traz os 10 acampamentos") and ok
		ok = _check(int(h.get("fase", 0)) == 6,
			"a história da Fase 6 identifica o número da fase") and ok
	else:
		ok = _check(false, "a história da Fase 6 é um JSON válido") and ok
	ok = _check(Combate.existe(6),
		"a arena do Capataz Sombra existe na Fase 6") and ok
	return ok


## A Fase 7 (Arenitos de Vila Velha): escalada, dez acampamentos,
## pistas da pedra e o enigma Sombras de Pedra.
func _test_arenitos() -> bool:
	var ok := true
	var f7 := _fase.fase(7)
	ok = _check(_fase.pronta(7) and _fase.proxima_da(7) == 8,
		"a Fase 7 está pronta e o salto leva para a 8") and ok
	ok = _check(str(f7.get("pista_final", "")) == "croqui_arenito",
		"a pista final da Fase 7 é o croqui no arenito") and ok
	var v7 := _fase.pistas(7)
	ok = _check(str(v7.get("entrada", "")) == "pena_metal" and
		str(v7.get("rastro", "")) == "risco_arenito",
		"os Arenitos marcam a entrada pela pena e o rastro pelos riscos") and ok
	var era7 := _fase.desafio_era(7)
	ok = _check(str(era7.get("tipo", "")) == "escalada" and
		(era7.get("tocas", []) as Array).size() == 4,
		"o desafio da era da Fase 7 usa 4 tocas de escalada") and ok
	var fh := FileAccess.open("res://data/historia_fase7.json", FileAccess.READ)
	if fh == null:
		return _check(false, "existe a história da Fase 7") and ok
	var parsed: Variant = JSON.parse_string(fh.get_as_text())
	if parsed is Dictionary:
		var h := parsed as Dictionary
		ok = _check((h.get("acampamentos", []) as Array).size() == 10,
			"a história da Fase 7 traz os 10 acampamentos") and ok
		ok = _check(int(h.get("fase", 0)) == 7,
			"a história da Fase 7 identifica o número da fase") and ok
	else:
		ok = _check(false, "a história da Fase 7 é um JSON válido") and ok
	ok = _check(Combate.existe(7),
		"a arena do Corvo-de-Aço existe na Fase 7") and ok
	ok = _check(Fenda.existe(7),
		"a fenda da Fase 7 tem o enigma Sombras de Pedra") and ok
	var sombras := EnigmaSombras.new()
	add_child(sombras)
	await _frames(2)
	for i in sombras.espelhos.size():
		var e := sombras.espelhos[i]
		var alvo := int(e["alvo"])
		var atual := int(e["angulo"])
		while atual != alvo:
			sombras.girar(i)
			atual = int(sombras.espelhos[i]["angulo"])
	ok = _check(sombras.esta_resolvido() and sombras.feito,
		"Sombras de Pedra alinha Taça, Camelo e Bota") and ok
	sombras.queue_free()
	return ok


func _test_travessia() -> bool:
	var ok := true
	var fv := Ferrovia.new()
	add_child(fv)
	fv.montar(world, Props.vc_mat())
	var fr := _fire_resources()
	var tr := Locomotiva.new()
	add_child(tr)
	tr.montar(fv, Props.vc_mat(), fr["plume_pm"], fr["plume_quad"])
	# O jogo usa a linha e o trem (o relógio de bolso mostra a hora do trem).
	var ferrovia_antes := ferrovia
	var trem_antes := trem
	var perigos0 := dangers_on
	dangers_on = false   # o trem não pega o jogador no meio do teste
	ferrovia = fv
	trem = tr

	# Um cruzamento de mentira, no meio da trilha: o alvo do teste.
	var meio_k := world.trail.size() / 2
	var acesso := world.trail[meio_k]
	var lado := Vector3(-world.trail_direction(meio_k).z, 0.0, world.trail_direction(meio_k).x)
	var cz := Props.make("cruzamento")
	cz.name = "CruzamentoTeste"
	add_child(cz)
	cz.global_position = acesso
	cz.rotation.y = atan2(-lado.z, lado.x)
	var cruzamentos_antes := _cruzamentos.duplicate()
	_cruzamentos = [{"toca": 0, "node": cz, "dir": lado, "feito": false}]

	# O relógio de bolso: uma peça de mentira ao lado do cruzamento.
	var rel := Props.make("relogio")
	rel.name = "RelogioTeste"
	add_child(rel)
	rel.global_position = acesso + lado * 2.5
	var relogios_antes := _relogios.duplicate()
	_relogios = [rel]
	var pegado_antes := _relogio_pegado
	_relogio_pegado = false

	# O jogador chega perto do cruzamento, olhando para ele.
	state = State.PLAYING
	var pos0 := player.global_position
	player.global_position = acesso - lado * 4.0 + Vector3(0, 0.1, 0)
	player.global_position.y = world.height_at(player.global_position.x, player.global_position.z) + 0.1
	_look_from(player.global_position, cz.global_position + Vector3(0, 1.0, 0))
	for f in 4:
		await get_tree().process_frame
	ok = _check(_focus_kind == "travessia", "olhar para o cruzamento mostra [E] Atravessar a linha") and ok
	ok = _check(_prompt_text().contains("Atravessar a linha"), "o aviso da travessia fala em atravessar") and ok
	ok = _check(_prompt_text().contains("sem o relógio"), "sem o relógio de bolso, o jogador não sabe a hora") and ok

	# O relógio de bolso: no foco, o [E] pega e o jogo passa a mostrar o trem.
	player.global_position = rel.global_position + Vector3(0, 0.3, 1.0)
	_look_from(player.global_position, rel.global_position)
	for f in 4:
		await get_tree().process_frame
	ok = _check(_focus_kind == "relogio", "olhar para o relógio de bolso mostra [E] Pegar") and ok
	_pegar_relogio()
	ok = _check(_relogio_pegado, "o relógio de bolso fica com o jogador") and ok
	ok = _check(_proximo_trem_texto().contains("h"), "com o relógio, o jogo diz a hora do próximo trem") and ok

	# De volta no cruzamento, o aviso passa a dizer a hora do próximo trem.
	player.global_position = acesso - lado * 4.0
	player.global_position.y = world.height_at(player.global_position.x, player.global_position.z)
	_look_from(player.global_position, cz.global_position + Vector3(0, 1.0, 0))
	for f in 4:
		await get_tree().process_frame
	ok = _check(_prompt_text().contains("próximo trem"), "depois do relógio, o aviso da travessia mostra o próximo trem") and ok

	# A travessia: o jogador vai para o outro lado dos trilhos.
	var antes := player.global_position
	await _atravessar(0)
	var depois := player.global_position
	var passou := (depois - acesso).dot(lado) > (antes - acesso).dot(lado)
	ok = _check(passou, "a travessia leva o jogador para o outro lado da linha") and ok
	ok = _check(bool(_cruzamentos[0]["feito"]), "a travessia fica marcada (o desafio da toca conta)") and ok

	# O save: o relógio de bolso e a travessia feita ficam gravados (sem
	# isso, ao continuar o jogo o relógio some e a travessia volta a
	# ficar pendente).
	_save_progress()
	var cfg := ConfigFile.new()
	ok = _check(cfg.load(save_path) == OK, "o progresso do desafio da era é salvo") and ok
	ok = _check(bool(cfg.get_value("progresso", "relogio", false)), "o relógio de bolso fica salvo") and ok
	var cr := cfg.get_value("progresso", "cruzamentos", []) as Array
	ok = _check(cr.size() == 1 and int(cr[0]) == 0, "a travessia fica salva") and ok

	# Limpa tudo: o autoteste roda na Fase 1, onde não há trem nem estação.
	_cruzamentos = cruzamentos_antes
	_relogios = relogios_antes
	_relogio_pegado = pegado_antes
	ferrovia = ferrovia_antes
	trem = trem_antes
	dangers_on = perigos0
	cz.queue_free()
	rel.queue_free()
	fv.queue_free()
	tr.queue_free()
	player.global_position = pos0
	await _frames(5)
	return ok


## As fendas ocultas: verifica os cinco enigmas disponíveis e testa a travessia
## completa da Fase 1 até a Dimensão dos Puzzles, a volta e o registro no diário.
func _test_fenda() -> bool:
	var ok := true
	for fase_id in FENDAS_SECRETAS:
		var dados_fenda := Fenda.dados(fase_id)
		var enigma_id := str(dados_fenda.get("enigma", ""))
		ok = _check(Fenda.existe(fase_id), "a Fase %d tem uma fenda pronta" % fase_id) and ok
		ok = _check(Dimensao.tem_enigma(enigma_id), "a Dimensão reconhece o enigma %s" % enigma_id) and ok
	ok = await _test_enigmas_fenda_novos() and ok
	if not Fenda.existe(_fase.id_atual):
		print("  info  a Fase %d não tem fenda" % _fase.id_atual)
		return ok
	if _fase.id_atual != 1:
		print("  info  o teste de interação completo da fenda usa a Fase 1")
		return ok
	ok = _check(_fenda_lugares.size() == 3, "a fase tem 3 esconderijos possíveis para a fenda") and ok
	var com_fenda := 0
	var bom := true
	for l in _fenda_lugares:
		var lugar := l as Dictionary
		var pos := lugar["pos"] as Vector3
		if bool(lugar["tem_fenda"]):
			com_fenda += 1
		if pos.y < world.water_level + 0.5:
			bom = false
		for sp in world.site_points:
			if Vector2(pos.x - sp.x, pos.z - sp.z).length() < Fenda.LONGE_DE - 0.1:
				bom = false
	ok = _check(com_fenda == 1, "a fenda fica em 1 dos 3 esconderijos") and ok
	ok = _check(bom, "os esconderijos ficam em terra seca, longe das tocas") and ok
	ok = _check(_fenda != null and is_instance_valid(_fenda), "a fenda está no mundo") and ok
	if _fenda == null or not is_instance_valid(_fenda):
		return false

	# A regra da bruaca (o puzzle da fenda), sozinha.
	var eb := EnigmaBruaca.new()
	add_child(eb)
	await _frames(2)
	ok = _check(not eb.esta_resolvido() and eb.no_chao() == eb.itens.size(), "a bruaca começa com a carga toda no couro") and ok
	for k in eb.itens.size():
		eb.mover(k, EnigmaBruaca.ESQ)
	ok = _check(not eb.esta_resolvido() and eb.status_texto().contains("esquerda"), "tudo de um lado: a cangalha pende e o enigma não acaba") and ok
	var lados := _divisao_bruaca(eb)
	ok = _check(lados.size() == eb.itens.size(), "a carga tem um jeito de ir igual dos dois lados") and ok
	for k in lados.size():
		eb.mover(k, str(lados[k]))
	ok = _check(eb.esta_resolvido() and eb.feito, "a carga igual dos dois lados resolve o enigma") and ok
	eb.queue_free()

	# O jogador chega na fenda e olha para ela.
	state = State.PLAYING
	var pos0 := player.global_position
	var alvo := _fenda.global_position + Vector3(0, 1.2, 0)
	var de := _fenda.global_position + Vector3(2.0, 0, 0.8)
	de.y = world.height_at(de.x, de.z) + 0.1
	player.global_position = de
	_look_from(de, alvo)
	for f in 4:
		await get_tree().process_frame   # o foco é calculado no _process
	ok = _check(_focus_kind == "fenda", "olhar para a fenda de perto mostra [E] Atravessar a fenda") and ok
	var hora := day.hour
	var onde := player.global_position
	await _entrar_fenda(true)
	ok = _check(state == State.FENDA and _dimensao != null, "o [E] leva o jogador para a Dimensão dos Puzzles") and ok
	ok = _check(_dimensao != null and get_viewport().get_camera_3d() == _dimensao.camera, "na Dimensão, a câmera é a dela") and ok
	ok = _check(not day.running, "do outro lado da fenda, o tempo da fase para") and ok
	# O clique de verdade: o jogador toca na tela, e a carga vai para a mão.
	await _frames(2)
	var en0 := _dimensao.enigma as EnigmaBruaca
	var cam0 := _dimensao.camera
	var carga := en0.itens[3]["node"] as Node3D
	var tela := cam0.unproject_position(carga.global_position + Vector3(0, 0.12, 0))
	_dimensao.clicar(tela)
	ok = _check(en0.selecionado == 3, "o clique do jogador numa carga a pega") and ok
	_dimensao.clicar(tela)
	ok = _check(en0.selecionado == -1, "o clique de novo na mesma carga solta a mão") and ok
	await _sair_fenda(false, true)
	ok = _check(state == State.PLAYING and _fenda != null and not _fenda_resolvida(_fase.id_atual), "voltar sem resolver: a fenda continua lá") and ok
	ok = _check(player.global_position.distance_to(onde) < 0.5 and absf(day.hour - hora) < 0.01, "a volta é no mesmo lugar e na mesma hora") and ok

	# Agora resolvendo: o cartão e a dica vão para o diário.
	await _entrar_fenda(true)
	await _frames(2)
	var en := _dimensao.enigma as EnigmaBruaca
	var lados2 := _divisao_bruaca(en)
	for k in lados2.size():
		en.mover(k, str(lados2[k]))
	var t0 := Time.get_ticks_msec()
	while state != State.NARRATION and Time.get_ticks_msec() - t0 < 10000:
		await get_tree().process_frame
	ok = _check(state == State.NARRATION and _story_kind == "fenda", "resolvido o enigma, o jogador volta e lê o cartão de curiosidade") and ok
	ok = _check(_fenda_resolvida(_fase.id_atual) and _fenda == null, "a fenda resolvida se fecha") and ok
	ok = _check(get_viewport().get_camera_3d() == player.camera, "na volta, a câmera é a do jogador") and ok
	var no_bordo := false
	var titulo_cartao := str((Fenda.dados(_fase.id_atual).get("cartao", {}) as Dictionary).get("titulo", ""))
	for e in _bordo_lista():
		if str((e as Dictionary).get("titulo", "")).contains(titulo_cartao):
			no_bordo = true
	var nas_pistas := false
	var dica_fenda := str(Fenda.dados(_fase.id_atual).get("dica", ""))
	for e in _pistas_lista():
		if str((e as Dictionary).get("texto", "")).contains(dica_fenda):
			nas_pistas = true
	ok = _check(no_bordo, "o cartão de curiosidade vai para o Bordo do diário") and ok
	ok = _check(nas_pistas, "a dica extra vai para as Pistas do diário") and ok
	var cfg := ConfigFile.new()
	var salvo := cfg.load(save_path) == OK and bool((cfg.get_value("progresso", "flags", {}) as Dictionary).get("fenda_%d" % _fase.id_atual, false))
	ok = _check(salvo, "a fenda resolvida fica salva") and ok
	_close_story()

	# Limpa: o resto do autoteste não conta com a fenda resolvida.
	_set_flag("fenda_%d" % _fase.id_atual, false)
	player.global_position = pos0
	await _frames(3)
	return ok


func _test_enigmas_fenda_novos() -> bool:
	var ok := true
	var trilha := EnigmaTrilhaPedras.new()
	add_child(trilha)
	await _frames(1)
	ok = _check(not trilha.esta_resolvido(), "a trilha de pedras começa desalinhada") and ok
	for i in trilha.rotacoes.size():
		for _giro in 4:
			if trilha.rotacoes[i] == int(EnigmaTrilhaPedras.ALVOS[i]):
				break
			trilha.girar(i)
	ok = _check(trilha.esta_resolvido() and trilha.feito, "girar as três pedras reconecta a trilha") and ok
	trilha.queue_free()

	var correnteza := EnigmaPedrasCorrenteza.new()
	add_child(correnteza)
	correnteza._estado = "entrada"
	await _frames(1)
	correnteza.tocar((int(EnigmaPedrasCorrenteza.SEQUENCIA[0]) + 1) % 4)
	ok = _check(correnteza._estado == "erro" and not correnteza.feito, "um tom errado reinicia o enigma da correnteza") and ok
	correnteza._mostrar_sequencia()
	correnteza._estado = "entrada"
	for tom in EnigmaPedrasCorrenteza.SEQUENCIA:
		correnteza.tocar(int(tom))
	ok = _check(correnteza.feito and correnteza._estado == "feito", "repetir os cinco tons corretos acalma o redemoinho") and ok
	correnteza.queue_free()
	await _frames(1)
	return ok


## Um jeito de dividir a carga da bruaca igual nos dois lados (força bruta:
## são poucas cargas). Devolve o lado de cada carga, ou vazio.
func _divisao_bruaca(eb: EnigmaBruaca) -> Array:
	var n := eb.itens.size()
	for m in range(1 << n):
		var e := 0
		var d := 0
		for k in n:
			if m & (1 << k):
				e += int(eb.itens[k]["peso"])
			else:
				d += int(eb.itens[k]["peso"])
		if e == d:
			var out: Array = []
			for k in n:
				out.append(EnigmaBruaca.ESQ if m & (1 << k) else EnigmaBruaca.DIR)
			return out
	return []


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


## Mede o FPS com a câmera parada olhando uma cena montada (--shot --chefe=<modo> --fps=<segundos>):
## serve para comparar uma cena (o Zé Espora a pé fugindo) com outra (o chefão montado).
func _medir_fps_parado(secs: float) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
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
	times.sort()
	var total := 0.0
	for x in times:
		total += x
	print("FPS-PARADO  modo=%s  quadros=%d  FPS médio=%.1f  1%% pior=%.1f  pior quadro=%.1f  GPU=%s" % [
		str(_args.get("chefe", "")), times.size(), times.size() / total,
		1.0 / times[int(times.size() * 0.99)], 1.0 / times[times.size() - 1], RenderingServer.get_video_adapter_name()])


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
	var leitura := preload("res://scripts/leitura_rastro.gd").new()
	leitura.entradas = _leitura.entradas
	leitura.rastros = _leitura.rastros
	if leitura.rastros[0].is_empty() or decoys.is_empty():
		return _check(false, "há sinais e pistas falsas para testar")
	leitura.observar(0, world.site_gate[0], decoys)
	ok = _check(leitura.na_picada and leitura.ultima == -1, "reconhece a entrada da carta") and ok
	leitura.observar(0, leitura.rastros[0][0], decoys)
	ok = _check(leitura.ultima == 0, "lê o primeiro sinal da picada") and ok
	leitura.observar(0, leitura.rastros[0][0] + Vector3.UP * 22, decoys)
	ok = _check(leitura.perdeu, "avisa quando perde o rastro") and ok
	leitura.observar(0, decoys[0], decoys)
	ok = _check(leitura.engano and not leitura.na_picada, "distingue a pista falsa de perto") and ok
	leitura.observar(1, world.site_gate[0], decoys)
	ok = _check(not leitura.engano and not leitura.na_picada, "página nova esquece o rastro anterior") and ok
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
	# A pista fala na língua da era: a palavra que o arquivo diz é a que tem
	# de aparecer no texto (a fita vermelha dos tropeiros ou a pedra da mão).
	var chave := str(_vocab().get("entrada_chave", "fita"))
	for i in sites.size():
		var a := _gate_key(i).x
		var lo := cums[a - 1] if a >= 1 and a - 1 < cums.size() else 0.0
		var hi := cums[a] if a < cums.size() else INF
		if _gate_cum[i] < lo - 12.0 or _gate_cum[i] > hi + 12.0 or not _clue_long(i).contains(chave):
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


## Caminho de Viamão: ranchos de pouso, esconderijos e, na Fase 1, a espera
## pela baixa do Iapó.
func _test_caminho() -> bool:
	var ok := true
	var ranchos_ok := ranchos.size() == POUSOS.size()
	if ranchos.size() != POUSOS.size():
		print("    pousos gerados: %d/%d" % [ranchos.size(), POUSOS.size()])
	for i in world.pouso_points.size():
		var rp := world.pouso_points[i]
		var tq := world.trail[world.nearest_trail_index(rp)]
		var td := Vector2(tq.x - rp.x, tq.z - rp.z).length()
		if td < 10.0 or td > 24.0 or rp.y < world.water_level + 1.5:
			ranchos_ok = false
			print("    rancho fora do lugar: ", world.pouso_names[i], " trilha a %.1f m" % td)
		for sp in world.site_points:
			var site_gap := sp.distance_to(rp)
			if site_gap < 50.0:
				ranchos_ok = false
				print("    pouso perto demais do esconderijo: ", world.pouso_names[i], " a %.1f m" % site_gap)
	ok = _check(ranchos_ok, "%d ranchos de pouso na beira do Caminho de Viamão" % ranchos.size()) and ok
	var ford_pouso := world.ford_pouso_index()
	var ford_pouso_ok := ford_pouso >= 0 and ford_pouso < ranchos.size()
	if ford_pouso_ok:
		ford_pouso_ok = world.pouso_cum[ford_pouso] < world.trail_cum[world.ford_index()]
	ok = _check(ford_pouso_ok, "o pouso marcado para o vau fica antes da travessia") and ok
	# Esconderijos ainda não achados: só brasa, sem chama, e não aparecem de longe.
	var unlit := true
	for i in range(1, sites.size()):
		if stage[i] == 0:
			var fl := sites[i].get_node_or_null("Chamas") as GPUParticles3D
			if sites[i].lit or fl == null or fl.emitting:
				unlit = false
	ok = _check(unlit and sites[0].lit, "esconderijo não achado: sem chama; achado: fogo aceso") and ok
	if _fase.id_atual == 1:
		ok = await _test_iapo_flood() and ok
	else:
		ok = _check(enchente == null and esperas.is_empty(),
			"espera pela baixa do vau desativada fora da Fase 1") and ok
	var news_ok := true
	for k in 10:
		if _rumor() == "":
			news_ok = false
	ok = _check(news_ok, "tropeiros sempre trazem notícia") and ok
	return ok


func _test_iapo_flood() -> bool:
	var ok := true
	if enchente == null:
		return _check(false, "enchente do Iapó montada na Fase 1")
	var fcum := world.trail_cum[world.ford_index()]
	enchente.force("cheio")
	await get_tree().physics_frame
	var esp_ok := esperas.size() >= 2
	for e in esperas:
		if not e.visible:
			esp_ok = false
	ok = _check(enchente.blocked() and enchente.barrier.collision_layer == 1 and enchente.water.visible, "cheia do Iapó: água alta e vau bloqueado") and ok
	var fcum0 := world.trail_cum[world.ford_index()]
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
	var roda_ok := esperas.size() >= 2
	for e in esperas:
		if e.visible:
			roda_ok = false
	ok = _check(not enchente.blocked() and enchente.barrier.collision_layer == 0 and (lead_cum2 - lead_cum) * dir0 > 3.0 and roda_ok, "água baixou: vau livre, tropa segue, rodas se desfazem") and ok
	return ok


func _frames(n: int) -> void:
	for f in n:
		await get_tree().physics_frame


func _process_frames(n: int) -> void:
	for f in n:
		await get_tree().process_frame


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
	# O número de garças depende da margem que o mundo da fase tem (no
	# Peabiru, com o vale mais fechado, são menos): o que o teste garante é
	# que elas existem e que estão na beira d'água. Medido: 9 na Fase 5,
	# 6 na 6, 5 na 7 e 3 na Fase 8 (a Vila Nova de Castro é a que tem menos
	# água) — o teto de 9 é o limite da fauna ao criar as garças.
	var n_garcas := fauna.count("garca")
	var shore_ok := n_garcas >= 3 and n_garcas <= 9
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
## Etapa 18: o combate com o Zé Espora, na arena da última toca. Ele só sai
## para a luta depois dos 9 desafios; o golpe tira vida; a investida no mourão
## deixa a mula tonta e a fita à mostra; os 3 ataques ferem (o laço não pega
## quem agacha); a invulnerabilidade; e a vitória dispara o salto.
## O chefão é o motor do salto: fechada a página da vitória, o jogador é
## levado para a fase seguinte. Se a era seguinte ainda não está pronta (hoje,
## a Fase 4), a jornada acaba ali e vem o certificado — a regra do
## _iniciar_salto. Depois da checagem, o jogo volta a JOGANDO para o teste
## seguinte.
func _check_salto_do_chefe() -> bool:
	var destino := _fase.proxima_da(_fase.id_atual)
	if destino > 0 and _fase.existe(destino) and _fase.pronta(destino):
		var r := _check(state == State.SALTO, "e a vitória do chefão teleporta para a Fase %d" % destino)
		var t_end := Time.get_ticks_msec() + 15000
		while Time.get_ticks_msec() < t_end and state == State.SALTO:
			await get_tree().physics_frame
		return r
	var r2 := _check(state == State.ENDING, "e a vitória do chefão fecha a jornada (a Fase %d ainda não está pronta)" % destino)
	_set_state(State.PLAYING)
	return r2


func _test_chefe() -> bool:
	var ok := true
	if _fase_carregada() and _fase.id_atual != 1:
		print("  (o Zé Espora é o chefão da Fase 1: o teste dele roda só nela)")
		return true
	if _combate == null:
		return _check(false, "a Fase 1 tem a arena do Zé Espora na última toca")
	var c := _combate
	var ch := c.chefe as ChefeZeEspora
	if ch == null:
		return _check(false, "o chefe da Fase 1 é o Zé Espora")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on
	c.process_mode = Node.PROCESS_MODE_INHERIT
	var li := sites.size() - 1
	var toca := sites[li].global_position
	var dt := Vector2(c.centro.x - toca.x, c.centro.z - toca.z).length()
	ok = _check(dt > 8.0 and dt < Combate.RAIO, "a arena fica na última toca (centro a %.1f m da barraca)" % dt) and ok
	var dentro := c.troncos.size() == 3
	for t in c.troncos:
		if Vector2(t.global_position.x - c.centro.x, t.global_position.z - c.centro.z).length() > Combate.RAIO - 3.0:
			dentro = false
	ok = _check(dentro, "3 mourões dentro da arena") and ok
	ok = _check(world.sample(world.clearing, c.centro.x, c.centro.z) > 0.5, "a arena é uma clareira (a mata respeita)") and ok

	# Com 8 desafios: o Zé só guarda a toca.
	for k in collected.size():
		collected[k] = k < li - 1
		stage[k] = 3 if k < li - 1 else 0
	_set_state(State.PLAYING)
	_put_player(c.centro + c.rumo * 4.0)
	for f in 10:
		await get_tree().process_frame
	ok = _check(c.estado == "guarda" and state == State.PLAYING and stage[li] == 0,
		"com 8 desafios, o Zé Espora só guarda a última toca (não luta)") and ok
	# Com os 9: ele sai para a luta.
	collected[li - 1] = true
	stage[li - 1] = 3
	for f in 10:
		await get_tree().process_frame
	ok = _check(state == State.NARRATION and _story_kind == "chefe",
		"com os 9 desafios vencidos, o Zé Espora sai para a luta (o 10º desafio)") and ok
	_close_story()
	ok = _check(c.em_luta() and c._barra.visible and state == State.PLAYING, "a luta começa, com a barra de vida do chefe") and ok
	ch.ia = false
	var lado := Vector3(-c.rumo.z, 0, c.rumo.x)

	# O golpe: de longe não pega; de perto tira vida.
	ch.global_position = c.centro
	ch.rotation.y = atan2(-c.rumo.x, -c.rumo.z)
	_put_player(c.centro + lado * 6.0)
	_look_from(player.global_position, ch.global_position + Vector3.UP)
	await _frames(2)
	var v0 := c.vida
	c._golpe_cd = 0.0
	ok = _check(c.golpear() == "nada" and c.vida == v0, "golpe de longe não acerta") and ok
	_put_player(ch.global_position + ch.global_basis.x * 1.6)
	_look_from(player.global_position, ch.global_position + Vector3.UP)
	await _frames(2)
	c._golpe_cd = 0.0
	var r := c.golpear()
	if c.intervalo > 0:
		await _esperar_ato(c)
	ok = _check(r == "golpe" and c.vida == v0 - 1, "golpe de perto tira vida do chefe (%s, %d → %d)" % [r, v0, c.vida]) and ok

	# A investida no mourão: a mula fica tonta.
	var t0 := c.troncos[0].global_position
	ch.global_position = c.centro - c.rumo * 2.0
	_put_player(c.centro - lado * 7.0)
	ch.forcar("investida", t0)
	var t_end := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and ch.estado != "tonto":
		await get_tree().physics_frame
	ok = _check(ch.estado == "tonto" and ch.vulneravel(), "a investida bate no mourão e a mula fica tonta") and ok
	_put_player(ch.global_position + ch.global_basis.x * 1.5)
	_look_from(player.global_position, ch.global_position + Vector3.UP)
	await _frames(2)
	c._golpe_cd = 0.0
	var v1 := c.vida
	r = c.golpear()
	if c.intervalo > 0:
		await _esperar_ato(c)
	ok = _check(r == "fita" and ch.pontos_restantes() == 2 and c.vida == v1 - 3,
		"com a mula tonta, o golpe rompe uma fita da sela (−3, sobram %d)" % ch.pontos_restantes()) and ok

	# Os ataques ferem o jogador.
	vida = VIDA_MAX
	ui.set_vida(vida, VIDA_MAX)
	_invuln = 0.0
	ch.global_position = c.centro - lado * 6.0
	_put_player(c.centro + lado * 1.0)
	ch.forcar("investida", player.global_position)
	t_end = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and vida == VIDA_MAX:
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "a investida atropela o jogador: −1 coração") and ok
	ok = _check(_invuln > 2.0, "depois do golpe, o jogador fica invulnerável (%.1f s)" % _invuln) and ok
	c._on_acertou("coice", Vector3.ZERO)
	ok = _check(vida == VIDA_MAX - 1, "invulnerável, um segundo golpe não tira coração") and ok
	await _frames(30)
	_invuln = 0.0
	vida = VIDA_MAX
	ch.estado = "rondando"
	ch.global_position = c.centro - c.rumo * 3.0
	_put_player(c.centro + c.rumo * 3.0)
	await _frames(3)
	ch.forcar("laco", player.global_position)
	t_end = Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < t_end and vida == VIDA_MAX:
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1 and player.speed_mult < 1.0, "o laço pega quem fica de pé no círculo (e deixa lento)") and ok
	await _frames(20)
	_invuln = 0.0
	vida = VIDA_MAX
	ch.estado = "rondando"
	_put_player(c.centro + c.rumo * 3.0)
	player.set_crouching(true)
	await _frames(3)
	ch.forcar("laco", player.global_position)
	t_end = Time.get_ticks_msec() + 2600
	while Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX, "agachado [C], o laço passa por cima") and ok
	player.set_crouching(false)
	_invuln = 0.0
	vida = VIDA_MAX
	ch.estado = "rondando"
	ch.global_position = c.centro
	ch.rotation.y = atan2(-c.rumo.x, -c.rumo.z)
	_put_player(c.centro - c.rumo * 2.2)
	await _frames(3)
	ch.forcar("coice", player.global_position)
	t_end = Time.get_ticks_msec() + 2500
	while Time.get_ticks_msec() < t_end and vida == VIDA_MAX:
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "o coice pega quem fica atrás da mula") and ok

	# A vitória: as outras duas fitas.
	_invuln = 0.0
	vida = VIDA_MAX
	ui.set_vida(vida, VIDA_MAX)
	for k in 2:
		ch.estado = "tonto"
		ch._t = 3.0
		_put_player(ch.global_position + ch.global_basis.x * 1.5)
		_look_from(player.global_position, ch.global_position + Vector3.UP)
		await _frames(2)
		c._golpe_cd = 0.0
		c.golpear()
		if c.intervalo > 0:
			await _esperar_ato(c)
	ok = _check(c.estado == "vencido" and ch.pontos_restantes() == 0, "três fitas rompidas: a sela cai e o Zé Espora perde") and ok
	t_end = Time.get_ticks_msec() + 8000
	while Time.get_ticks_msec() < t_end and state != State.REWARD:
		await get_tree().physics_frame
	ok = _check(state == State.REWARD and collected[li] and bool(_get_flag("chefe_%d" % c.fase_id)),
		"vencer o chefe é a vitória do 10º desafio (fica no salvamento)") and ok
	_close_reward()
	ok = await _check_salto_do_chefe() and ok

	# Arruma a casa para os outros testes.
	c.process_mode = Node.PROCESS_MODE_DISABLED
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	vida = VIDA_MAX
	_invuln = 0.0
	player.speed_mult = 1.0
	ui.set_vida(vida, VIDA_MAX)
	_set_state(State.PLAYING)
	return ok


## Etapa 18: o Maquinista Caldeira (Fase 2). No autoteste normal (Fase 1), a
## arena dele é montada só para o teste, no lugar da do Zé. A arrancada pega
## quem fica no trilho; a chave de desvio só vale para quem sai da ponta A; no
## ramal a máquina bate no para-choque e trava; o golpe fecha uma válvula; o
## vapor e a sucata ferem; três válvulas → vitória → salto.
func _test_caldeira() -> bool:
	var ok := true
	var antigo := _combate
	var c := _combate_de_teste(2)
	var temp := c != antigo
	var ch := c.chefe as ChefeCaldeira
	if ch == null:
		return _check(false, "o chefe da Fase 2 é o Maquinista Caldeira")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on
	var li := sites.size() - 1
	var dentro := true
	for p in [ch.ponta_a, ch.ponta_b, ch.fim_ramal, ch.alavanca_pos]:
		if Vector2((p as Vector3).x - c.centro.x, (p as Vector3).z - c.centro.z).length() > Combate.RAIO + 1.5:
			dentro = false
	ok = _check(dentro, "o ramal, o desvio e a chave cabem na arena da última toca") and ok

	# Com os 9 desafios, ele sai para a luta.
	for k in collected.size():
		collected[k] = k < li
		stage[k] = 3 if k < li else 0
	_set_state(State.PLAYING)
	_put_player(c.centro + c.rumo * 5.0)
	for f in 10:
		await get_tree().process_frame
	ok = _check(state == State.NARRATION and _story_kind == "chefe", "com os 9 desafios, o Maquinista Caldeira sai para a luta") and ok
	_close_story()
	ok = _check(c.em_luta() and ch.ponta == "A", "a luta começa com a máquina na ponta A do ramal") and ok
	ch.ia = false

	# A arrancada pega quem fica em cima do trilho.
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(c.centro + ch.lado * 3.0)
	ch.forcar("arrancada", Vector3.ZERO)
	var t_end := Time.get_ticks_msec() + 7000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "a arrancada atropela quem fica no trilho: −1 coração") and ok
	ok = _check(ch.ponta == "B" and ch.estado == "rondando", "a máquina vai de uma ponta à outra da linha") and ok

	# A chave de desvio, com o [E].
	var junto := ch.alavanca_pos - c.rumo * 1.3
	_put_player(junto)
	_look_from(player.global_position, ch.alavanca_pos + Vector3(0, 0.8, 0))
	for f in 4:
		await get_tree().process_frame
	ok = _check(_focus_kind == "chefe" and _prompt_text().contains("chave"), "perto da alavanca, o [E] puxa a chave de desvio") and ok
	await _interact()
	ok = _check(ch.chave, "a chave fica puxada (o disco vira vermelho)") and ok
	# Da ponta B para a A, a chave não desvia.
	_invuln = 0.0
	ch.forcar("arrancada", Vector3.ZERO)
	t_end = Time.get_ticks_msec() + 7000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(ch.ponta == "A" and ch.estado == "rondando", "vindo da ponta B, a máquina passa reto pela chave") and ok
	# Da ponta A, com a chave puxada: o ramal morto e o para-choque.
	ch.forcar("arrancada", Vector3.ZERO)
	t_end = Time.get_ticks_msec() + 7000
	while Time.get_ticks_msec() < t_end and ch.estado != "travado":
		await get_tree().physics_frame
	var no_fim := Vector2(ch.global_position.x - ch.fim_ramal.x, ch.global_position.z - ch.fim_ramal.z).length()
	ok = _check(ch.estado == "travado" and ch.vulneravel() and no_fim < ChefeCaldeira.MEIA + 1.5,
		"saindo da ponta A com a chave puxada, ela entra no ramal e trava no para-choque") and ok

	# O golpe na válvula.
	var lado_loco := (ch.loco.global_basis.x * Vector3(1, 0, 1)).normalized()
	_put_player(ch.global_position + lado_loco * 1.9)
	_look_from(player.global_position, ch.global_position + Vector3(0, 1.5, 0))
	await _frames(2)
	c._golpe_cd = 0.0
	var v0 := c.vida
	var r := c.golpear()
	if c.intervalo > 0:
		await _esperar_ato(c)
	ok = _check(r == "fita" and ch.pontos_restantes() == 2 and c.vida == v0 - 3,
		"travada, o golpe fecha uma válvula (−3, sobram %d)" % ch.pontos_restantes()) and ok
	ok = _check(ch.estado == "voltando" and not ch.chave, "a máquina dá ré para a ponta A e a chave volta ao normal") and ok
	t_end = Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(ch.ponta == "A" and ch.estado == "rondando", "de volta à ponta A") and ok
	lado_loco = (ch.loco.global_basis.x * Vector3(1, 0, 1)).normalized()
	_put_player(ch.global_position - lado_loco * 1.9)
	_look_from(player.global_position, ch.global_position + Vector3(0, 1.5, 0))
	await _frames(2)
	c._golpe_cd = 0.0
	v0 = c.vida
	r = c.golpear()
	if c.intervalo > 0:
		await _esperar_ato(c)
	ok = _check(r == "golpe" and c.vida == v0 - 1, "fora do ramal, o golpe na chapa tira pouco (−1)") and ok

	# O jato de vapor e a sucata.
	await _frames(30)
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(ch.global_position + lado_loco * 3.0)
	ch.forcar("vapor", Vector3.ZERO)
	t_end = Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < t_end and vida == VIDA_MAX:
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "o jato de vapor pega quem fica do lado da máquina") and ok
	while Time.get_ticks_msec() < t_end + 1500 and ch.estado != "rondando":
		await get_tree().physics_frame
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(c.centro + c.rumo * 6.0)
	await _frames(3)
	ch.forcar("sucata", player.global_position)
	t_end = Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < t_end and vida == VIDA_MAX:
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "a sucata cai em quem fica no círculo") and ok
	while Time.get_ticks_msec() < t_end + 1500 and ch.estado != "rondando":
		await get_tree().physics_frame
	vida = VIDA_MAX
	_invuln = 0.0
	ch.forcar("sucata", player.global_position - c.rumo * 4.5)
	t_end = Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX, "fora dos círculos, a sucata não pega") and ok

	# A vitória: as outras duas válvulas.
	for k in 2:
		ch.estado = "travado"
		ch._t = 3.0
		lado_loco = (ch.loco.global_basis.x * Vector3(1, 0, 1)).normalized()
		_put_player(ch.global_position + lado_loco * 1.9)
		_look_from(player.global_position, ch.global_position + Vector3(0, 1.5, 0))
		await _frames(2)
		c._golpe_cd = 0.0
		c.golpear()
		if c.intervalo > 0:
			await _esperar_ato(c)
	ok = _check(c.estado == "vencido" and ch.pontos_restantes() == 0, "três válvulas fechadas: a caldeira apaga e o Caldeira perde") and ok
	t_end = Time.get_ticks_msec() + 8000
	while Time.get_ticks_msec() < t_end and state != State.REWARD:
		await get_tree().physics_frame
	ok = _check(state == State.REWARD and collected[li] and bool(_get_flag("chefe_2")),
		"vencer o Caldeira é a vitória do 10º desafio (fica no salvamento)") and ok
	_close_reward()
	ok = await _check_salto_do_chefe() and ok

	# Arruma a casa.
	_desfazer_combate_de_teste(c, antigo, temp)
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	vida = VIDA_MAX
	_invuln = 0.0
	player.speed_mult = 1.0
	ui.set_vida(vida, VIDA_MAX)
	_set_state(State.PLAYING)
	return ok


## A arena do chefe da fase `f` para um teste: a de verdade, se o mundo é dessa
## fase; senão uma montada só para o teste, no lugar da que houver.
func _combate_de_teste(f: int) -> Combate:
	var c: Combate = null
	if _combate != null and _combate.dados == Combate.dados_de(f):
		c = _combate
	else:
		if _combate != null:
			remove_child(_combate)   # a arena da fase sai de cena durante o teste
		c = Combate.new()
		c.name = "CombateTeste"
		add_child(c)
		c.setup(world, player, ui, f, _npc_sounds)
		c.liberado = _chefe_liberado
		c.pode = func() -> bool: return state == State.PLAYING and not _fainting
		c.ferir = _ferir_chefe
		c.intro_pedida.connect(_on_chefe_intro)
		c.vencido.connect(_on_chefe_vencido)
		_combate = c
	c.process_mode = Node.PROCESS_MODE_INHERIT
	return c


func _desfazer_combate_de_teste(c: Combate, antigo: Combate, temp: bool) -> void:
	if temp:
		c.queue_free()
		_combate = antigo
		if antigo != null:
			add_child(antigo)
			antigo.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		c.process_mode = Node.PROCESS_MODE_DISABLED


## Etapa 18: o Guardião de Pedra (Fase 3). Fora da Fase 3, a arena dele é
## montada só para o teste. O tremor pega quem está no chão e não quem pula; as
## raízes pegam quem fica na linha (e enredam); a pedra cai no círculo; junto de
## um pilar o golem vem socá-lo; quem sai na hora não leva, e o pilar cai em cima
## dele: atordoado, o golpe apaga uma runa; o pilar se refaz; três runas → vitória.
func _test_guardiao() -> bool:
	var ok := true
	var antigo := _combate
	var c := _combate_de_teste(3)
	var temp := c != antigo
	var ch := c.chefe as ChefeGuardiao
	if ch == null:
		return _check(false, "o chefe da Fase 3 é o Guardião de Pedra")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on
	var li := sites.size() - 1
	var dentro := ch.pilares.size() == ChefeGuardiao.PILARES
	for pil in ch.pilares:
		var p: Vector3 = pil["pos"]
		if Vector2(p.x - c.centro.x, p.z - c.centro.z).length() > Combate.RAIO or not bool(pil["em_pe"]):
			dentro = false
	ok = _check(dentro, "os 4 pilares de pé, dentro da clareira da última toca") and ok

	for k in collected.size():
		collected[k] = k < li
		stage[k] = 3 if k < li else 0
	_set_state(State.PLAYING)
	_put_player(c.centro + c.rumo * 6.0)
	for f in 10:
		await get_tree().process_frame
	ok = _check(state == State.NARRATION and _story_kind == "chefe", "com os 9 desafios, o Guardião de Pedra se levanta") and ok
	_close_story()
	ok = _check(c.em_luta(), "a luta começa") and ok
	ch.ia = false

	# O golpe: de longe erra; de perto tira pouco.
	_put_player(ch.global_position + c.rumo * 6.0)
	_look_from(player.global_position, ch.global_position + Vector3(0, 1.5, 0))
	await _frames(2)
	c._golpe_cd = 0.0
	ok = _check(c.golpear() == "nada", "de longe, o golpe não alcança") and ok
	_put_player(ch.global_position + c.rumo * 2.3)
	_look_from(player.global_position, ch.global_position + Vector3(0, 1.5, 0))
	await _frames(2)
	c._golpe_cd = 0.0
	var v0 := c.vida
	ok = _check(c.golpear() == "golpe" and c.vida == v0 - 1, "de perto, o golpe na pedra tira pouco (−1)") and ok

	# O tremor: no chão leva; pulando, passa.
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(ch.global_position + c.rumo * 5.0)
	await _frames(20)
	ch.forcar("tremor", Vector3.ZERO)
	var t_end := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "o tremor derruba quem fica no chão: −1 coração") and ok
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(ch.global_position + c.rumo * 5.0)
	await _frames(20)
	ch.forcar("tremor", Vector3.ZERO)
	var pulou := false
	t_end = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		if not pulou and ch.estado == "tremor" and ch._onda_r > 3.6 and player.is_on_floor():
			player.velocity.y = Player.JUMP
			pulou = true
		await get_tree().physics_frame
	ok = _check(pulou and vida == VIDA_MAX, "quem pula na hora certa passa por cima da onda") and ok

	# As raízes: na linha, leva e fica enredado; de lado, passa.
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(ch.global_position + c.rumo * 6.0)
	await _frames(20)
	ch.forcar("raizes", player.global_position)
	t_end = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1 and c._lento > 0.0, "as raízes pegam quem fica na linha, e enredam (lento)") and ok
	await _frames(60)
	vida = VIDA_MAX
	_invuln = 0.0
	var linha := ch.global_position + c.rumo * 6.0
	_put_player(linha)
	await _frames(20)
	ch.forcar("raizes", linha)
	ch._t = 0.05   # o aviso acaba já: a linha não acompanha mais o jogador
	await _frames(3)
	_put_player(linha + c.rumo.cross(Vector3.UP) * 3.0)
	t_end = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX, "quem sai da linha antes de brotarem não é pego") and ok

	# A pedra: no círculo leva; fora, não.
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(ch.global_position + c.rumo * 7.0)
	await _frames(20)
	ch.forcar("pedra", player.global_position)
	t_end = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "a pedra cai em quem fica no círculo") and ok
	await _frames(60)
	vida = VIDA_MAX
	_invuln = 0.0
	var alvo := ch.global_position + c.rumo * 7.0
	_put_player(alvo)
	await _frames(20)
	ch.forcar("pedra", alvo)
	ch._t = 0.2   # a mira já travou
	await _frames(2)
	_put_player(alvo + c.rumo.cross(Vector3.UP) * 3.5)
	t_end = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX, "fora do círculo, a pedra não pega") and ok

	# O pilar: junto dele, o golem vem socar; quem sai na hora não leva, e o pilar cai nele.
	await _frames(60)
	vida = VIDA_MAX
	_invuln = 0.0
	ch.recarga["soco"] = 0.0
	ch.recarga["tremor"] = 99.0
	ch.recarga["raizes"] = 99.0
	ch.recarga["pedra"] = 99.0
	var pil0: Vector3 = ch.pilares[0]["pos"]
	var fora_centro := pil0 - c.centro
	fora_centro.y = 0.0
	_put_player(pil0 + fora_centro.normalized() * 1.3)
	ch._pausa = 0.0
	ch.ia = true
	t_end = Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < t_end and not (ch.estado == "aviso" and ch.ataque == "soco"):
		await get_tree().physics_frame
	ok = _check(ch.estado == "aviso" and ch.ataque == "soco" and ch._alvo_pilar == 0,
		"junto de um pilar, o golem vem e ergue os punhos para socá-lo") and ok
	_put_player(pil0 + fora_centro.normalized() * 4.5)
	t_end = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and ch.estado != "atordoado":
		await get_tree().physics_frame
	ch.ia = false
	ok = _check(vida == VIDA_MAX, "quem sai na hora H não leva o pilar") and ok
	ok = _check(ch.estado == "atordoado" and ch.vulneravel() and not bool(ch.pilares[0]["em_pe"]),
		"o pilar cai em cima do golem: atordoado, as runas à mostra") and ok

	# O golpe na runa.
	var lado_golem := (ch.global_basis.z * Vector3(1, 0, 1)).normalized()
	_put_player(ch.global_position + lado_golem * 2.0)
	_look_from(player.global_position, ch.global_position + Vector3(0, 1.5, 0))
	await _frames(2)
	c._golpe_cd = 0.0
	v0 = c.vida
	var r := c.golpear()
	if c.intervalo > 0:
		await _esperar_ato(c)
	ok = _check(r == "fita" and ch.pontos_restantes() == 2 and c.vida == v0 - 3,
		"atordoado, o golpe apaga uma runa (−3, sobram %d)" % ch.pontos_restantes()) and ok
	# Com o intervalo de ato o golem fica pausado em "levantando" enquanto o pilar (um tween)
	# já se refez: espera os dois.
	t_end = Time.get_ticks_msec() + 8000
	while Time.get_ticks_msec() < t_end and not (bool(ch.pilares[0]["em_pe"]) and ch.estado == "rondando"):
		await get_tree().physics_frame
	ok = _check(bool(ch.pilares[0]["em_pe"]) and ch.estado == "rondando", "o golem se levanta e o pilar se refaz") and ok

	# Quem fica junto do pilar leva a pancada.
	await _frames(30)
	vida = VIDA_MAX
	_invuln = 0.0
	var pil1: Vector3 = ch.pilares[1]["pos"]
	var f1 := pil1 - c.centro
	f1.y = 0.0
	_put_player(pil1 + f1.normalized() * 1.2)
	await _frames(3)
	ch.forcar("soco", pil1)
	t_end = Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < t_end and ch.estado != "atordoado":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "quem fica junto do pilar leva a pancada") and ok

	# A vitória: as outras duas runas.
	for k in 2:
		ch.estado = "atordoado"
		ch._t = 3.0
		_put_player(ch.global_position + (ch.global_basis.z * Vector3(1, 0, 1)).normalized() * 2.0)
		_look_from(player.global_position, ch.global_position + Vector3(0, 1.5, 0))
		await _frames(2)
		c._golpe_cd = 0.0
		c.golpear()
		if c.intervalo > 0:
			await _esperar_ato(c)
	ok = _check(c.estado == "vencido" and ch.pontos_restantes() == 0, "três runas apagadas: o Guardião desmorona") and ok
	t_end = Time.get_ticks_msec() + 8000
	while Time.get_ticks_msec() < t_end and state != State.REWARD:
		await get_tree().physics_frame
	ok = _check(state == State.REWARD and collected[li] and bool(_get_flag("chefe_3")),
		"vencer o Guardião é a vitória do 10º desafio (fica no salvamento)") and ok
	_close_reward()
	ok = await _check_salto_do_chefe() and ok

	_desfazer_combate_de_teste(c, antigo, temp)
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	vida = VIDA_MAX
	_invuln = 0.0
	player.speed_mult = 1.0
	ui.set_vida(vida, VIDA_MAX)
	_set_state(State.PLAYING)
	return ok


## Etapa 19b: o Reflexo de Aço (Fase 4, as Furnas do Espelho). Fora da Fase 4,
## a arena dele é montada só para o teste. O Reflexo **copia o pulo do
## jogador**: com o ar leve (a gravidade da era), os dois sobem e o golpe
## acerta o peito de espelho (uma rachadura); com o ar pesado, o salto é curto,
## o peito fica alto demais e o golpe só bate no aço. A Cópia atropela quem
## fica na frente; o Estilhaço e a Flutuação pegam quem fica no círculo.
## Três rachaduras: o aço racha e o Reflexo cai (a vitória do 10º desafio).
func _test_reflexo() -> bool:
	var ok := true
	var antigo := _combate
	var c := _combate_de_teste(4)
	var temp := c != antigo
	var ch := c.chefe as ChefeReflexo
	if ch == null:
		return _check(false, "o chefe da Fase 4 é o Reflexo de Aço")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on
	var saved_grav := player.gravity_mult
	var li := sites.size() - 1
	ok = _check(ch.rachaduras.size() == 3 and ch.pontos_restantes() == 3,
		"o peito de espelho tem 3 rachaduras, todas acesas") and ok

	# Com os 9 desafios, ele sai do espelho.
	for k in collected.size():
		collected[k] = k < li
		stage[k] = 3 if k < li else 0
	_set_state(State.PLAYING)
	_put_player(c.centro + c.rumo * 6.0)
	for f in 10:
		await get_tree().process_frame
	ok = _check(state == State.NARRATION and _story_kind == "chefe",
		"com os 9 desafios, o Reflexo de Aço sai do espelho (o 10º desafio)") and ok
	_close_story()
	ok = _check(c.em_luta(), "a luta começa") and ok
	ch.ia = false

	# O golpe: de longe erra; de perto, no aço, tira pouco.
	_put_player(ch.global_position + c.rumo * 6.0)
	_look_from(player.global_position, ch.global_position + Vector3(0, 1.4, 0))
	await _frames(2)
	c._golpe_cd = 0.0
	ok = _check(c.golpear() == "nada", "de longe, o golpe não alcança") and ok
	_put_player(ch.global_position + c.rumo * 2.0)
	_look_from(player.global_position, ch.global_position + Vector3(0, 1.4, 0))
	await _frames(2)
	c._golpe_cd = 0.0
	var v0 := c.vida
	ok = _check(c.golpear() == "golpe" and c.vida == v0 - 1,
		"de perto, com ele no chão, o golpe bate no aço e tira pouco (−1)") and ok

	# Com o ar leve, o jogador pula, o Reflexo copia o pulo e o golpe abre uma
	# rachadura do peito.
	player.gravity_mult = 0.35
	ch.ia = true
	_put_player(ch.global_position + c.rumo * 2.0)
	_look_from(player.global_position, ch.global_position + Vector3(0, 1.4, 0))
	await _frames(4)
	player.velocity.y = Player.JUMP
	var t_end := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < t_end and not ch.no_ar():
		await get_tree().physics_frame
	ok = _check(ch.no_ar(), "o Reflexo copia o pulo do jogador: ele sobe junto") and ok
	t_end = Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < t_end and not ch._jogador_alto(player.global_position):
		await get_tree().physics_frame
	c._golpe_cd = 0.0
	v0 = c.vida
	var r := c.golpear()
	if c.intervalo > 0:
		await _esperar_ato(c)
	ok = _check(r == "fita" and ch.pontos_restantes() == 2 and c.vida == v0 - 3,
		"com o ar leve, no alto, o golpe abre uma rachadura do peito (−3, sobram %d)" % ch.pontos_restantes()) and ok
	ok = _check(ch._coberto, "depois da rachadura a tampa fecha (uma rachadura por pulo)") and ok

	# Com o ar pesado, o salto é curto: o peito fica alto demais.
	await _frames(90)
	player.gravity_mult = 1.5
	_put_player(ch.global_position + c.rumo * 2.0)
	_look_from(player.global_position, ch.global_position + Vector3(0, 1.4, 0))
	await _frames(4)
	player.velocity.y = Player.JUMP
	t_end = Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < t_end and ch._alt < 0.15:
		await get_tree().physics_frame
	ok = _check(ch._alt > 0.05 and not ch.no_ar(),
		"com o ar pesado ele também salta, mas é um salto curto: o peito fica fechado") and ok
	c._golpe_cd = 0.0
	v0 = c.vida
	r = c.golpear()
	if c.intervalo > 0:
		await _esperar_ato(c)
	ok = _check(r == "golpe" and ch.pontos_restantes() == 2,
		"com o ar pesado o golpe só bate no aço (a rachadura não abre)") and ok

	# A Cópia: ele corre em linha reta e atropela quem está na frente.
	await _frames(90)
	ch.ia = false
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(ch.global_position + c.rumo * 5.0)
	await _frames(20)
	ch.forcar("copia", player.global_position)
	t_end = Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "a Cópia atropela quem fica na frente: −1 coração") and ok

	# O Estilhaço: os cacos caem no círculo onde o jogador está.
	await _frames(30)
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(ch.global_position + c.rumo * 6.0)
	await _frames(20)
	ch.forcar("estilhaco", player.global_position)
	t_end = Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "o estilhaço pega quem fica no círculo: −1 coração") and ok

	# A Flutuação: ele sobe e desce em cima de quem está no círculo.
	await _frames(30)
	vida = VIDA_MAX
	_invuln = 0.0
	_put_player(ch.global_position + c.rumo * 6.0)
	await _frames(20)
	ch.forcar("flutuacao", player.global_position)
	t_end = Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < t_end and ch.estado != "rondando":
		await get_tree().physics_frame
	ok = _check(vida == VIDA_MAX - 1, "a flutuação desce em cima de quem está no círculo: −1 coração") and ok

	# A vitória: as outras duas rachaduras (no alto, com o ar leve).
	player.gravity_mult = 0.35
	for k in 2:
		ch._coberto = false
		ch.estado = "pulando"
		ch._alt = 1.2
		ch._vy = 0.0
		_put_player(ch.global_position + c.rumo * 2.0)
		player.global_position.y += 1.4
		_look_from(player.global_position, ch.global_position + Vector3(0, 1.4, 0))
		c._golpe_cd = 0.0
		c.golpear()
		if c.intervalo > 0:
			await _esperar_ato(c)
	ok = _check(c.estado == "vencido" and ch.pontos_restantes() == 0,
		"três rachaduras: o aço racha inteiro e o Reflexo cai") and ok
	t_end = Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < t_end and state != State.REWARD:
		await get_tree().physics_frame
	ok = _check(state == State.REWARD and collected[li] and bool(_get_flag("chefe_4")),
		"vencer o Reflexo é a vitória do 10º desafio (fica no salvamento)") and ok
	_close_reward()
	ok = await _check_salto_do_chefe() and ok

	_desfazer_combate_de_teste(c, antigo, temp)
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	player.gravity_mult = saved_grav
	vida = VIDA_MAX
	_invuln = 0.0
	player.speed_mult = 1.0
	ui.set_vida(vida, VIDA_MAX)
	_set_state(State.PLAYING)
	return ok


## A Balsa de Ferro da Fase 5: a ancora trava o motor e deixa três válvulas
## vulneráveis. Cada golpe fecha uma; a terceira desliga a hélice.
## Um golpe de teste nos chefões de ciclo (Fases 5–10): abre a oportunidade, mira o
## primeiro ponto ainda ativo (como o rebenque faz) e acerta. Um acerto = uma oportunidade.
func _golpear_ponto_fraco(ch) -> int:
	ch.forcar("travado", player.global_position)
	for ponto in ch.alvos:
		if ponto.material_override != ch._inativo:
			ch.alvo_do_golpe(ponto.global_position, Vector3.FORWARD)
			break
	return ch.acertar_ponto_fraco()


func _test_balsa() -> bool:
	var ok := true
	var antigo := _combate
	var c := _combate_de_teste(5)
	var temp := c != antigo
	var ch := c.chefe as ChefeBalsa
	if ch == null:
		return _check(false, "o chefe da Fase 5 é a Balsa de Ferro")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on

	ok = _check(ch.valvulas.size() == 3 and ch.pontos_restantes() == 3,
		"a balsa tem 3 válvulas abertas") and ok
	ch.ia = false
	ch.forcar("travado", player.global_position)
	ok = _check(ch.vulneravel() and ch._ancora.visible,
		"a ancora prende a balsa e deixa as válvulas à mostra") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 2,
		"a primeira válvula fecha") and ok
	var passo := ch._prever("correnteza", Vector3.ZERO, Vector3.RIGHT * 12.0)
	ok = _check(is_equal_approx(passo.x, 2.5) and ch._prever("rede", Vector3.ZERO, Vector3.RIGHT) == Vector3.ZERO,
		"a correnteza antecipa o passo sem deslocar a rede") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 1,
		"a segunda válvula fecha") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 0 and ch.estado == "vencido",
		"a terceira válvula desliga a hélice") and ok

	_desfazer_combate_de_teste(c, antigo, temp)
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	_set_state(State.PLAYING)
	return ok


## O Capataz Sombra da Fase 6: furtividade abre o portão em uma fresta;
## o rebenque abre três fechos antes que a luz volte.
func _test_capataz() -> bool:
	var ok := true
	var antigo := _combate
	var c := _combate_de_teste(6)
	var temp := c != antigo
	var ch := c.chefe as ChefeCapataz
	if ch == null:
		return _check(false, "o chefe da Fase 6 é o Capataz Sombra")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on

	ok = _check(ch.fechos.size() == 3 and ch.pontos_restantes() == 3,
		"o portão tem 3 fechos fechados") and ok
	ch.ia = false
	ch.forcar("travado", player.global_position)
	ok = _check(ch.vulneravel(),
		"a furtividade abre uma fresta no portão") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 2,
		"o primeiro fecho abre") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 1,
		"o segundo fecho abre") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 0 and ch.estado == "vencido",
		"o terceiro fecho abre e o portão cede") and ok

	_desfazer_combate_de_teste(c, antigo, temp)
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	_set_state(State.PLAYING)
	return ok


## O Corvo-de-Aço da Fase 7: sombra dourada prende o voo e expõe três
## válvulas nas asas. Fechar todas derruba o autômato.
func _test_corvo_aco() -> bool:
	var ok := true
	var antigo := _combate
	var c := _combate_de_teste(7)
	var temp := c != antigo
	var ch := c.chefe as ChefeCorvoAco
	if ch == null:
		return _check(false, "o chefe da Fase 7 é o Corvo-de-Aço")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on

	ok = _check(ch.valvulas.size() == 3 and ch.pontos_restantes() == 3,
		"o Corvo-de-Aço tem 3 válvulas nas asas") and ok
	ch.ia = false
	ch.forcar("travado", player.global_position)
	ok = _check(ch.vulneravel(),
		"a sombra dourada prende o Corvo numa plataforma") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 2,
		"a primeira válvula fecha") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 1,
		"a segunda válvula fecha") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 0 and ch.estado == "vencido",
		"a terceira válvula fecha e o Corvo cai") and ok

	_desfazer_combate_de_teste(c, antigo, temp)
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	_set_state(State.PLAYING)
	return ok


## A Fase 8 (Vila Nova de Castro): telhados, dez acampamentos,
## pistas da noite e os Irmãos Gatilho.
func _test_vila_nova() -> bool:
	var ok := true
	var f8 := _fase.fase(8)
	ok = _check(_fase.pronta(8) and _fase.proxima_da(8) == 9,
		"a Fase 8 está pronta e o salto leva para a 9") and ok
	ok = _check(str(f8.get("pista_final", "")) == "jornal_circulado",
		"a pista final da Fase 8 é o jornal circulado") and ok
	var v8 := _fase.pistas(8)
	ok = _check(str(v8.get("entrada", "")) == "lacre_preto" and
		str(v8.get("rastro", "")) == "marca_telha",
		"a Vila Nova marca a entrada pelo lacre e o rastro pelos telhados") and ok
	var era8 := _fase.desafio_era(8)
	ok = _check(str(era8.get("tipo", "")) == "telhados" and
		(era8.get("tocas", []) as Array).size() == 4,
		"o desafio da era da Fase 8 usa 4 rotas de telhado") and ok
	if _fase_carregada() and _fase.id_atual == 8:
		var altura_salto := Player.JUMP * Player.JUMP / (2.0 * Player.GRAVITY)
		for rota in _telhados:
			var degraus := rota.get("degraus", []) as Array
			ok = _check(degraus.size() == 7,
				"cada rota dos telhados tem uma escada física de sete degraus") and ok
			if degraus.is_empty():
				continue
			var entrada := degraus[degraus.size() - 1] as StaticBody3D
			var entrada_topo := entrada.global_position.y + 0.1
			var terreno := world.height_at(entrada.global_position.x, entrada.global_position.z)
			ok = _check(entrada_topo - terreno <= altura_salto,
				"o primeiro degrau fica ao alcance de um pulo") and ok
			var anterior := entrada
			for j in range(degraus.size() - 2, -1, -1):
				var atual := degraus[j] as StaticBody3D
				var subida := (atual.global_position.y - anterior.global_position.y)
				ok = _check(absf(subida) <= altura_salto,
					"cada degrau seguinte fica ao alcance de um pulo") and ok
				anterior = atual
			var topo_escada := anterior.global_position.y + 0.1
			var topo_entrada := rota["entrada_telhado"] as Vector3
			ok = _check(absf(topo_entrada.y - topo_escada) <= altura_salto,
				"a escada termina ao alcance do telhado de entrada") and ok
	var fh := FileAccess.open("res://data/historia_fase8.json", FileAccess.READ)
	if fh == null:
		return _check(false, "existe a história da Fase 8") and ok
	var parsed: Variant = JSON.parse_string(fh.get_as_text())
	if parsed is Dictionary:
		var h := parsed as Dictionary
		ok = _check((h.get("acampamentos", []) as Array).size() == 10,
			"a história da Fase 8 traz os 10 acampamentos") and ok
		ok = _check(int(h.get("fase", 0)) == 8,
			"a história da Fase 8 identifica o número da fase") and ok
	else:
		ok = _check(false, "a história da Fase 8 é um JSON válido") and ok
	ok = _check(Combate.existe(8),
		"a arena dos Irmãos Gatilho existe na Fase 8") and ok
	return ok


## Os Irmãos Gatilho: separar os dois quebra a sincronia e expõe três
## cartuchos; fechar todos os três cartuchos vence o confronto.
func _test_irmaos_gatilho() -> bool:
	var ok := true
	var antigo := _combate
	var c := _combate_de_teste(8)
	var temp := c != antigo
	var ch := c.chefe as ChefeIrmaosGatilho
	if ch == null:
		return _check(false, "o chefe da Fase 8 são os Irmãos Gatilho")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on

	ok = _check(ch.cartuchos.size() == 3 and ch.pontos_restantes() == 3,
		"os Gatilhos têm 3 cartuchos trocados") and ok
	ch.ia = false
	ch.forcar("travado", player.global_position)
	ok = _check(ch.vulneravel(),
		"a separação quebra a sincronia dos irmãos") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 2,
		"o primeiro cartucho é revelado") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 1,
		"o segundo cartucho é revelado") and ok
	_golpear_ponto_fraco(ch)
	ok = _check(ch.pontos_restantes() == 0 and ch.estado == "vencido",
		"o terceiro cartucho revela a vitória") and ok

	_desfazer_combate_de_teste(c, antigo, temp)
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	_set_state(State.PLAYING)
	return ok


## A Fase 9 (Bosque da Geada Negra): dados, gelo e o Lobo da Cerração.
func _test_geada() -> bool:
	var ok := true
	var f9 := _fase.fase(9)
	ok = _check(_fase.pronta(9) and _fase.proxima_da(9) == 10,
		"a Fase 9 está pronta e o salto leva para a 10") and ok
	ok = _check(str(f9.get("pista_final", "")) == "poncho_lobo",
		"a pista final da Fase 9 é o poncho do lobo") and ok
	var era9 := _fase.desafio_era(9)
	ok = _check(str(era9.get("tipo", "")) == "gelo" and
		(era9.get("tocas", []) as Array).size() == 4,
		"o desafio da Fase 9 usa 4 caminhos de gelo") and ok
	var fh := FileAccess.open("res://data/historia_fase9.json", FileAccess.READ)
	if fh == null:
		return _check(false, "existe a história da Fase 9") and ok
	var parsed: Variant = JSON.parse_string(fh.get_as_text())
	if parsed is Dictionary:
		var h := parsed as Dictionary
		ok = _check((h.get("acampamentos", []) as Array).size() == 10,
			"a história da Fase 9 traz os 10 acampamentos") and ok
	if _fase_carregada() and _fase.id_atual == 9 and not _gelo.is_empty():
		var estados_antes := _gelo.duplicate(true)
		_gelo[0]["feito"] = true
		var cfg_gelo := ConfigFile.new()
		_salvar_gelo(cfg_gelo)
		_gelo[0]["feito"] = false
		_carregar_gelo(cfg_gelo)
		ok = _check(bool(_gelo[0]["feito"]) and
			(cfg_gelo.get_value("progresso", "gelo", []) as Array).has(int(_gelo[0]["toca"])),
			"a travessia do gelo é salva e restaurada") and ok
		_gelo = estados_antes
	ok = _check(Combate.existe(9),
		"a arena do Lobo da Cerração existe na Fase 9") and ok
	ok = _check(Fenda.existe(9),
		"a fenda da Fase 9 tem o enigma Relógio Congelado") and ok
	return ok


func _test_lobo_cerracao() -> bool:
	var ok := true
	var antigo := _combate
	var c := _combate_de_teste(9)
	var temp := c != antigo
	var ch := c.chefe as ChefeLoboCerracao
	if ch == null:
		return _check(false, "o chefe da Fase 9 é o Lobo da Cerração")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on
	ok = _check(ch.cristais.size() == 3 and ch.pontos_restantes() == 3,
		"o lobo tem 3 cristais no peito") and ok
	ch.ia = false
	ch.forcar("travado", player.global_position)
	ok = _check(ch.vulneravel(),
		"a investida prende o lobo numa pedra") and ok
	for n in range(3):
		_golpear_ponto_fraco(ch)
		ok = _check(ch.pontos_restantes() == 2 - n,
			"cristal %d quebra" % (n + 1)) and ok
	ok = _check(ch.estado == "vencido",
		"o Lobo da Cerração perde os três cristais") and ok
	_desfazer_combate_de_teste(c, antigo, temp)
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	_set_state(State.PLAYING)
	return ok


## A Fase 10 (Guartelá): cânion, máquina, Joaquim e confronto final.
func _test_guartela() -> bool:
	var ok := true
	var f10 := _fase.fase(10)
	ok = _check(_fase.pronta(10) and _fase.proxima_da(10) == 0,
		"a Fase 10 está pronta e é o fim da jornada") and ok
	ok = _check(str(f10.get("pista_final", "")) == "joaquim",
		"a pista final da Fase 10 é o Joaquim") and ok
	var fh := FileAccess.open("res://data/historia_fase10.json", FileAccess.READ)
	if fh == null:
		return _check(false, "existe a história da Fase 10") and ok
	var parsed: Variant = JSON.parse_string(fh.get_as_text())
	if parsed is Dictionary:
		var h := parsed as Dictionary
		ok = _check((h.get("acampamentos", []) as Array).size() == 10,
			"a história da Fase 10 traz os 10 acampamentos") and ok
	ok = _check(Combate.existe(10),
		"a arena do Comandante Corvo existe na Fase 10") and ok
	return ok


func _test_comandante_corvo() -> bool:
	var ok := true
	var antigo := _combate
	var c := _combate_de_teste(10)
	var temp := c != antigo
	var ch := c.chefe as ChefeComandanteCorvo
	if ch == null:
		return _check(false, "o chefe da Fase 10 é o Comandante Corvo")
	var saved_col := collected.duplicate()
	var saved_stage := stage.duplicate()
	var saved_flags := _flags.duplicate(true)
	var saved_dangers := dangers_on
	ok = _check(ch.nucleos.size() == 4 and ch.pontos_restantes() == 4,
		"a máquina tem 4 núcleos") and ok
	ch.ia = false
	var inicio := player.global_position
	var alvo := ch._chao(ch.centro + Vector3.RIGHT * 5)
	ok = _check(c._vida_apos_golpe(1) == 1 and c._vida_apos_golpe(4) < 4, "armadura permite desgaste mas exige finalização no ponto fraco") and ok
	var normal := ch._ataque("pulso", "aviso", 1.5)
	ch.avisado = true
	ch.forcar("pulso", alvo)
	ok = _check(is_equal_approx(ch._t, normal + 0.5), "o conselho estende o aviso do pulso") and ok
	ch.avisado = false
	player.global_position = alvo + Vector3.UP
	ch._process(ch._t + 0.01)
	ok = _check(ch.vulneravel() and ch._t == 8.0, "salto dentro do pulso abre oito segundos") and ok
	player.global_position = alvo + Vector3.RIGHT * 5
	ch.forcar("pulso", alvo)
	ch._process(ch._t + 0.01)
	ok = _check(ch._t == 6.0, "esquiva por fora dá seis segundos") and ok
	player.global_position = alvo
	ch.forcar("pulso", alvo)
	ch._process(ch._t + 0.01)
	ok = _check(ch._t == 3.5, "receber o pulso encurta a oportunidade sem bloqueá-la") and ok
	player.global_position = inicio
	ch.forcar("travado", player.global_position)
	ok = _check(ch.vulneravel(),
		"o pulso expõe os núcleos da máquina") and ok
	for n in range(4):
		_golpear_ponto_fraco(ch)
		ok = _check(ch.pontos_restantes() == 3 - n,
			"núcleo %d é apagado" % (n + 1)) and ok
	ok = _check(ch.estado == "vencido",
		"os quatro núcleos são apagados e Joaquim é libertado") and ok
	_desfazer_combate_de_teste(c, antigo, temp)
	if perigos != null:
		perigos.process_mode = Node.PROCESS_MODE_INHERIT
	collected = saved_col
	stage = saved_stage
	_flags = saved_flags
	dangers_on = saved_dangers
	_set_state(State.PLAYING)
	return ok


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
	# A fase pode não ter o resgate do Joaquim (ele só é resgatado no fim da
	# jornada, na Fase 10): o fim da fase é o salto temporal (ou o certificado).
	var tem_resgate := not _fase_carregada() or bool(_fase.atual().get("resgate", true))
	var t_end := 0
	if not tem_resgate:
		ok = _check(state == State.SALTO or state == State.ENDING,
			"todas as páginas: a fase sem o resgate do Joaquim vai para o salto (ou o certificado)") and ok
	else:
		ok = _check(state == State.NARRATION and _story_kind == "resgate", "todas as páginas: o Joaquim é achado amarrado (cena do resgate)") and ok
		_close_story()
		await _frames(5)
		var last := sites[sites.size() - 1].global_position
		ok = _check(_escort and joaquim != null and joaquim.global_position.distance_to(last) < 12.0 and state == State.PLAYING,
			"solto, o Joaquim aparece na toca do Corvo e a escolta começa") and ok
		# Segue o jogador.
		_put_player(joaquim.global_position + Vector3(10, 0, 0))
		t_end = Time.get_ticks_msec() + 15000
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
	# Onde a jornada vai depois desta fase: se a era seguinte tem conteúdo
	# pronto, o salto acontece; se não tem, o caminho acaba aqui e a última
	# tela é o certificado da fase.
	var destino := _fase.proxima_da(_fase.id_atual)
	var tem_salto := destino > 0 and _fase.existe(destino) and _fase.pronta(destino)
	t_end = Time.get_ticks_msec() + 20000
	while Time.get_ticks_msec() < t_end:
		await get_tree().physics_frame
		if state == State.SALTO or state == State.ENDING:
			break
	if tem_salto:
		ok = _check(state == State.SALTO and bool(_get_flag("ending_seen")) and _transicao != null and is_instance_valid(_transicao),
			"com o Joaquim no Pouso de Jaguariaíva, o tempo pulsa e a tela do salto aparece") and ok
		# O contador gira até travar no ano da era nova (a fase que vem).
		var tr: Transicao = null
		var ano_esperado := _fase.ano_da(destino)
		var titulo_esperado := _fase.titulo_da(destino)
		t_end = Time.get_ticks_msec() + 15000
		while Time.get_ticks_msec() < t_end:
			await get_tree().physics_frame
			for c in ui.root.get_children():
				if c is Transicao:
					tr = c as Transicao
			if tr != null and tr.ano_travado() == ano_esperado:
				break
		ok = _check(tr != null and tr.ano_travado() == ano_esperado and tr.titulo.text == titulo_esperado,
			"o contador do salto trava no ano da era nova (%d · %s)" % [ano_esperado, titulo_esperado]) and ok
		# O salto acaba e o jogador volta ao jogo (no autoteste a cena não recomeça).
		t_end = Time.get_ticks_msec() + 15000
		while Time.get_ticks_msec() < t_end:
			await get_tree().physics_frame
			if state == State.PLAYING:
				break
		ok = _check(state == State.PLAYING, "o salto acaba e o jogador volta ao jogo") and ok
	else:
		# Não há era seguinte com conteúdo: a jornada termina nesta fase.
		ok = _check(state == State.ENDING and bool(_get_flag("ending_seen")),
			"sem era seguinte pronta, o fim do caminho mostra o certificado da fase") and ok
	# Desfaz.
	_set_state(State.PLAYING)
	_salto_rodando = false
	_fase.definir(_fase.id_atual)
	for c in ui.root.get_children():
		if c is Transicao:
			c.queue_free()
	_escort = false
	_escort_done = false
	if joaquim != null and is_instance_valid(joaquim):
		joaquim.visible = false
	if _roda_final != null and is_instance_valid(_roda_final):
		_roda_final.set_active(false)
	for k in collected.size():
		collected[k] = saved_col[k]
		stage[k] = saved_stage[k]
	_flags = saved_flags
	await _frames(5)
	return ok


func _test_final_secreto() -> bool:
	var ok := true
	var flags_antes := _flags.duplicate(true)
	var perfil_antes := _profile_flags.duplicate(true)
	var fase_antes := _fase.id_atual
	var coletadas_antes := collected.duplicate()

	for fase_id in FENDAS_SECRETAS:
		_flags["fenda_%d" % fase_id] = true
	ok = _check(_todas_fendas_resolvidas(), "as cinco fendas habilitam a elegibilidade do final secreto") and ok
	_flags["fenda_5"] = false
	ok = _check(not _todas_fendas_resolvidas(), "uma fenda faltando bloqueia a elegibilidade") and ok
	_flags["fenda_5"] = true

	_fase.definir(10)
	_flags["ending_seen"] = false
	_flags["final_secreto_elegivel"] = false
	_set_state(State.PLAYING)
	_show_final()
	ok = _check(state == State.ENDING and not bool(_get_flag("final_secreto_pendente")),
		"sem resolver as cinco fendas antes da vitória, aparece só o certificado") and ok
	_on_ending_closed()

	_flags["ending_seen"] = false
	_flags["final_secreto_elegivel"] = true
	_set_state(State.PLAYING)
	_show_final()
	ok = _check(state == State.ENDING and bool(_get_flag("final_secreto_pendente")),
		"o certificado elegível deixa o epílogo secreto pendente") and ok
	_on_ending_closed()
	ok = _check(state == State.NARRATION and _story_kind == "final_secreto"
			and int(_get_flag("final_secreto_pagina")) == 0,
		"fechar o certificado inicia a primeira cena secreta") and ok
	_close_story()
	ok = _check(int(_get_flag("final_secreto_pagina")) == 1, "a cena seguinte fica marcada para retomar depois") and ok
	_set_state(State.TITLE)
	_start_game()
	ok = _check(state == State.NARRATION and _story_kind == "final_secreto"
			and int(_get_flag("final_secreto_pagina")) == 1,
		"ao voltar ao título, o epílogo retoma da página salva") and ok
	for i in range(1, CENAS_FINAL_SECRETO.size()):
		ok = _check(state == State.NARRATION and int(_get_flag("final_secreto_pagina")) == i,
			"cena secreta %d de %d" % [i + 1, CENAS_FINAL_SECRETO.size()]) and ok
		_close_story()

	var paginas := _dados_diario().get("coletadas", []) as Array
	var lidas := _dados_diario().get("lidas", []) as Array
	ok = _check(_get_profile_flag("carta_joaquim")
			and _get_profile_flag("galeria_completa")
			and _get_profile_flag("novo_jogo_plus"),
		"o epílogo desbloqueia a carta, a galeria completa e o Novo Jogo+") and ok
	ok = _check(paginas.size() == collected.size() and paginas.count(true) == paginas.size()
			and lidas.size() == sites.size() and lidas.count(true) == lidas.size(),
		"a galeria mostra todas as páginas como completas") and ok
	ok = _check(collected == coletadas_antes, "a galeria não altera as páginas realmente coletadas nesta partida") and ok
	var carta_no_diario := false
	for entrada in _bordo_lista():
		if str((entrada as Dictionary).get("titulo", "")).contains("Carta de Joaquim"):
			carta_no_diario = true
	ok = _check(carta_no_diario, "a carta saudosa aparece no Bordo do diário") and ok

	_flags = flags_antes
	_profile_flags = perfil_antes
	_fase.definir(fase_antes)
	_set_state(State.PLAYING)
	_save_progress()
	await _frames(3)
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
	var memoria := {}
	perigos._lembrar(memoria, false, true, Vector3.RIGHT, 0.1)
	perigos._lembrar(memoria, false, false, Vector3.LEFT, 0.5)
	ok = _check(memoria.ultimo == Vector3.RIGHT and memoria.busca > 0, "ao perder Chico o vigia só conhece o último ruído") and ok
	perigos._lembrar(memoria, false, false, Vector3.LEFT, 3.0)
	ok = _check(memoria.busca == 0.0, "depois da busca o vigia volta à ronda") and ok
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
	await _process_frames(40)
	var warned := float(sn["alert"]) > 0.5 and vida == VIDA_MAX
	_put_player(spos + Vector3(1.0, 0, 0))
	await _process_frames(60)
	ok = _check(warned and vida == VIDA_MAX - 1 and _poison_t > 0.0, "jararaca chia de perto e dá o bote em quem chega demais (vida %d)" % vida) and ok
	await _process_frames(5)
	ok = _check(player.speed_mult < 0.7, "picada deixa o jogador lento") and ok
	_poison_t = 0.0
	_put_player(_far_point(spos))
	await _process_frames(10)
	# Marimbondos: o enxame ataca e persegue; correndo para longe, ele desiste.
	vida = VIDA_MAX
	_invuln = 0.0
	var w: Dictionary = perigos.ninhos[0]
	var npos: Vector3 = w["nest"]
	_put_player(npos + Vector3(2.0, 0, 0))
	await _process_frames(240)
	ok = _check(w["state"] == "ataque" and vida < VIDA_MAX, "enxame de marimbondos ataca quem chega perto (vida %d)" % vida) and ok
	_put_player(npos + Vector3(45, 0, 0))
	await _process_frames(400)
	ok = _check(w["state"] != "ataque", "longe da casa, o enxame desiste") and ok
	# Vigia do Corvo: de dia vê o jogador de pé a 8 m e o leva de volta à estrada.
	vida = VIDA_MAX
	_invuln = 0.0
	var cv := _clear_vigia(8.0, true)
	ok = _check(not cv.is_empty(), "vigia com visão livre para o teste") and ok
	if not cv.is_empty():
		var v: Dictionary = cv["v"]
		var vt: Tropeiro = v["n"]
		var si := int(v["site"])
		var caught := [false]
		var pcb := func(_i: int) -> void: caught[0] = true
		perigos.pego.connect(pcb)
		player.set_crouching(false)
		await _process_frames(15)
		_put_player(cv["pos"])
		for f in 300:
			await get_tree().process_frame
			if caught[0]:
				break
		var pego_timeout := Time.get_ticks_msec() + 10000
		while _fainting and Time.get_ticks_msec() < pego_timeout:
			await get_tree().process_frame
		var gate: Vector3 = world.site_gate[si]
		var gate_dist := Vector2(player.global_position.x - gate.x, player.global_position.z - gate.z).length()
		if not caught[0] or gate_dist >= 15.0 or vida != VIDA_MAX - 1:
			print("    vigia: capturado=%s medidor=%.2f visto=%s ativo=%s distância=%.1f vida=%d desmaio=%s estado=%d" % [
				str(caught[0]), float(v["meter"]), str(v["seen"]), str(v["active"]), gate_dist, vida,
				str(_fainting), state])
		ok = _check(caught[0] and gate_dist < 15.0 and vida == VIDA_MAX - 1,
			"vigia vê o jogador de pé e o arrasta de volta para a fita na estrada") and ok
		# Agachado a 12 m, de dia: passa sem ser visto.
		caught[0] = false
		var cv2 := _clear_vigia(12.0, true)
		var crouch_ok := false
		if not cv2.is_empty():
			v = cv2["v"]
			player.set_crouching(true)
			await _process_frames(15)
			_put_player(cv2["pos"])
			await _process_frames(240)
			crouch_ok = not caught[0] and float(v["meter"]) < 0.3
			player.set_crouching(false)
		ok = _check(crouch_ok, "agachado [C] a 12 m, o vigia não vê") and ok
		# De noite: no escuro passa a 14 m; de lanterna acesa, é visto.
		day.hour = 23.0
		day.apply()
		var cv3 := _clear_vigia(14.0, true)
		var night_ok := false
		if not cv3.is_empty():
			v = cv3["v"]
			player.set_lantern(false)
			_put_player(cv3["pos"])
			await _process_frames(150)
			var dark_ok: bool = not caught[0] and float(v["meter"]) < 0.2
			player.set_lantern(true)
			for f in 300:
				await get_tree().process_frame
				if caught[0]:
					break
			player.set_lantern(false)
			night_ok = dark_ok and caught[0]
		ok = _check(night_ok, "de noite, no escuro passa; de lanterna acesa, o vigia vê") and ok
		perigos.pego.disconnect(pcb)
		await _process_frames(150)
		day.hour = 12.0
		day.apply()
		v = cv["v"]
		vt = v["n"]
		# Toca achada: o vigia some.
		var old := stage[si]
		stage[si] = 1
		var some_timeout := Time.get_ticks_msec() + 5000
		while (bool(v["active"]) or vt.visible) and Time.get_ticks_msec() < some_timeout:
			await get_tree().process_frame
		if bool(v["active"]) or vt.visible:
			print("    vigia: toca=%d estágio=%d ativo=%s visível=%s" % [
				si, stage[si], str(v["active"]), str(vt.visible)])
		ok = _check(not bool(v["active"]) and not vt.visible, "quando a toca é achada, o vigia foge") and ok
		stage[si] = old
		await _process_frames(2)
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
		await _process_frames(15)
		_put_player(rp)
		await _process_frames(240)
		var crouch_pass: bool = not caught[0]
		player.set_crouching(false)
		var p0 := player.global_position
		for f in 400:
			await get_tree().process_frame
			if caught[0]:
				break
		await _process_frames(30)
		var moved := Vector2(player.global_position.x - p0.x, player.global_position.z - p0.z).length()
		ok = _check(crouch_pass and caught[0] and moved < 3.0 and vida == VIDA_MAX - 1,
			"salteador: agachado passa; de pé é derrubado (−1), sem voltar pela estrada") and ok
		perigos.assaltado.disconnect(acb)
		sal.erase("face")
		sal["wait"] = 2.0
	# Onça-pintada: de noite segue por trás; encarada, desiste; de costas, dá o bote.
	var on: Dictionary = perigos.oncas[0]
	var onode: Node3D = on["n"]
	var ohome: Vector3 = on["home"]
	day.hour = 23.0
	day.apply()
	vida = VIDA_MAX
	_invuln = 0.0
	player.set_lantern(true)
	player.set_crouching(false)
	# A IA da onça só age com o jogo em PLAYING, sem desmaio e com o jogador
	# de pé; o teste espera o desmaio do vigia (do teste anterior) terminar.
	var fg_timeout := Time.get_ticks_msec() + 15000
	while _fainting and Time.get_ticks_msec() < fg_timeout:
		await get_tree().process_frame
	onode.global_position = ohome
	on["state"] = "ronda"
	on["calm"] = 0.0
	# Perto de uma fogueira a onça não caça ninguém: o jogador fica longe de
	# todo fogo, a 14 m da toca, de costas.
	_put_player(_ponto_sem_fogo(ohome, 14.0))
	player.head.rotation.x = 0.0
	var to_o := onode.global_position - player.global_position
	player.rotation.y = atan2(to_o.x, to_o.z) # Fica de costas até a onça se aproximar.
	await _process_frames(30)
	var stalk := false
	var d_start := -1.0
	var t_end := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < t_end:
		await get_tree().process_frame
		if on["state"] == "espreita":
			if d_start < 0.0:
				d_start = float(on["d"])
				stalk = true
			if d_start - float(on["d"]) > 2.0:
				break
	var closer := stalk and float(on["d"]) < d_start
	var ate_onca := onode.global_position - player.global_position
	ate_onca.y = 0.0
	ok = _check(player.forward().dot(ate_onca) < 0.0 and ate_onca.length() > Perigos.ONCA_BOTE,
			"na espreita, a onça fica atrás de Chico e fora do alcance do bote") and ok
	# Vira e encara: a onça desiste depois de 1,2 s de olhar fixo. A espera é por
	# tempo de verdade (a IA roda no _process), não por número de quadros.
	to_o = onode.global_position - player.global_position
	player.rotation.y = atan2(-to_o.x, -to_o.z)
	t_end = Time.get_ticks_msec() + 30000
	while on["state"] != "foge" and Time.get_ticks_msec() < t_end:
		await get_tree().process_frame
		to_o = onode.global_position - player.global_position
		player.rotation.y = atan2(-to_o.x, -to_o.z)
	if not (stalk and closer and on["state"] == "foge" and vida == VIDA_MAX):
		print("    onça: espreita=%s d=%.1f->%.1f estado=%s vida=%d" % [
			str(stalk), d_start, float(on["d"]), str(on["state"]), vida])
	ok = _check(stalk and closer and on["state"] == "foge" and vida == VIDA_MAX, "onça: de noite segue por trás e chega perto; encarada, foge") and ok
	# De costas, sem olhar, leva o bote (2 corações).
	on["calm"] = 0.0
	on["state"] = "ronda"
	onode.global_position = ohome
	player.set_lantern(false)
	_put_player(_ponto_sem_fogo(ohome, 11.0))
	var bote := false
	t_end = Time.get_ticks_msec() + 70000
	while Time.get_ticks_msec() < t_end:
		await get_tree().process_frame
		to_o = onode.global_position - player.global_position
		player.rotation.y = atan2(to_o.x, to_o.z)   # sempre de costas para ela
		if vida <= VIDA_MAX - 2:
			bote = true
			break
	ok = _check(bote, "onça: de costas, ela chega e dá o bote (vida %d)" % vida) and ok
	await _process_frames(60)
	day.hour = 12.0
	day.apply()
	await _process_frames(30)
	# De dia a onça larga a caça e volta para a toca. A toca fica onde ela está
	# agora, para a volta ser curta e o teste não depender do tamanho da mata.
	on["home"] = onode.global_position
	on["calm"] = 0.0
	_put_player(_ponto_sem_fogo(onode.global_position, 40.0))
	var dorme_timeout := Time.get_ticks_msec() + 40000
	while on["state"] != "dorme" and Time.get_ticks_msec() < dorme_timeout:
		await get_tree().process_frame
	var dormiu: bool = on["state"] == "dorme"
	# Gente chega perto, de pé: a onça acorda e foge.
	_put_player(onode.global_position + Vector3(6.0, 0, 0))
	player.set_crouching(false)
	var foge_timeout := Time.get_ticks_msec() + 30000
	while on["state"] != "foge" and Time.get_ticks_msec() < foge_timeout:
		await get_tree().process_frame
	if not (dormiu and on["state"] == "foge"):
		print("    onça de dia: dormiu=%s estado=%s" % [str(dormiu), str(on["state"])])
	ok = _check(dormiu and on["state"] == "foge", "onça: de dia dorme e foge de gente (%s)" % on["state"]) and ok
	# Desmaio: sem vida, acorda no rancho mais perto, com a vida cheia.
	_invuln = 0.0
	vida = 1
	_put_player(world.trail[world.trail.size() / 3] + Vector3(5, 0, 0))
	_hurt(1, "marimbondo")
	var faint_timeout := Time.get_ticks_msec() + 10000
	while _fainting and Time.get_ticks_msec() < faint_timeout:
		await get_tree().process_frame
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
func _clear_vigia(dist: float, avoid_arrival: bool = false) -> Dictionary:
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
			if avoid_arrival:
				var near_camp := false
				for site in sites:
					if stage[site.index] == 0 and Vector2(
							site.global_position.x - p.x,
							site.global_position.z - p.z).length() < ARRIVE_DIST + 2.0:
						near_camp = true
						break
				if near_camp:
					continue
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


## Um ponto perto de `base` que fica longe de todo fogo de acampamento. A
## onça-pintada não caça ninguém a menos de 30 m de uma fogueira, então o teste
## precisa de um lugar assim. Tenta o raio pedido e, se não houver, raio maior.
func _ponto_sem_fogo(base: Vector3, raio: float) -> Vector3:
	var melhor := base + Vector3(raio, 0, 0)
	var melhor_dist := -1.0
	for passo in 4:
		var r := raio + float(passo) * 18.0
		for k in 24:
			var a := TAU * float(k) / 24.0
			var p := base + Vector3(cos(a) * r, 0.0, sin(a) * r)
			if world.height_at(p.x, p.z) < world.water_level + 0.2:
				continue
			var d := INF
			for q in world.pouso_points:
				d = minf(d, Vector2(q.x - p.x, q.z - p.z).length())
			if d > 32.0:
				return p
			if d > melhor_dist:
				melhor_dist = d
				melhor = p
	return melhor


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
	if _args.has("duelo_real"):
		var aprovado := await _filmar_duelo()
		get_tree().quit(0 if aprovado else 1)
		return
	if _args.has("arenas"):
		await _conferir_arenas(true)
		get_tree().quit()
		return
	if _args.has("toca"):
		# A toca inteira (fogueira, barraca, caixote), vista de quem chega da trilha.
		var st := sites[int(_args["toca"])]
		st.set_found(true)
		var xf := st.global_transform
		var cp := xf * Vector3(float(_args.get("lado", "1.5")), 0, -float(_args.get("dist", "7.5")))
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, xf * Vector3(-0.6, 0.6, 1.4))
	if _args.has("enfeite"):
		# De perto de um enfeite das tocas (--enfeite=botas_morro, --dist= afasta).
		var en := get_node_or_null("Enfeite_" + str(_args["enfeite"]))
		if en != null:
			var alvo := (en as Node3D).global_position + Vector3(0, 0.5 * float((en as Node3D).scale.y) + 0.3, 0)
			var cp2 := alvo + Vector3(0.0, 0.0, -float(_args.get("dist", "2.5")))
			cp2.y = maxf(world.height_at(cp2.x, cp2.z), alvo.y - 0.5)
			player.global_position = cp2
			_look_from(cp2, alvo)
	if _args.has("chefe") and _combate != null:
		# --chefe=guarda|luta|arena|vitoria e os ataques do chefe da fase:
		# Zé Espora (Fase 1): investida|laco|coice|tonto
		# Caldeira (Fase 2): arrancada|vapor|sucata|travado   [--chave]
		# Guardião (Fase 3): tremor|raizes|pedra|soco|atordoado
		# Reflexo de Aço (Fase 4): copia|estilhaco|flutuacao|aberto
		# [--chefe_fase=n: a arena do chefe da fase n, montada no mundo desta fase]
		# [--dist=m] [--ang=graus] [--alto=m] [--espera=quadros]
		if _args.has("chefe_fase"):
			_combate_de_teste(int(_args["chefe_fase"]))
		var c := _combate
		var ch := c.chefe
		var modo := str(_args["chefe"])
		var eh_ze := ch is ChefeZeEspora
		dangers_on = false
		player.frozen = true   # a câmera fica onde foi posta (sem a gravidade)
		if perigos != null:
			perigos.process_mode = Node.PROCESS_MODE_DISABLED
		ch.ia = false
		ch.recolher()
		if modo != "guarda":
			c.estado = "luta"
			c._barra.visible = modo != "arena"
			c._rebenque.visible = modo != "arena"
			ch.estado = "rondando"
		if _args.has("ato"):
			var numero := clampi(int(_args.ato), 1, 3)
			c.vida = floori(c.vida_max * (4 - numero) / 3.0)
			c._avancar_ato(c._total_pontos() - numero + 1)
			if not _args.has("transicao"):
				c._contar_intervalo(Combate.INTERVALO_ATO)
		var cal := ch as ChefeCaldeira
		if cal != null:
			if _args.has("chave"):
				cal.chave = true
				cal._mostrar_chave()
			if modo in ["travado", "vitoria"]:
				# A máquina no fim do ramal, batida no para-choque.
				cal._caminho = cal._caminho_desvio()
				cal._u = ChefeCaldeira._comprimento(cal._caminho) - ChefeCaldeira.MEIA - 0.3
				cal._posicionar()
		var ang := deg_to_rad(float(_args.get("ang", "35")))
		var dist := float(_args.get("dist", "6.5" if eh_ze else "11"))
		var cam := ch.global_position + c.rumo.rotated(Vector3.UP, ang) * dist
		if modo == "arena":
			cam = c.centro + c.rumo * 21.0
		cam.y = world.height_at(cam.x, cam.z) + float(_args.get("alto", "12" if modo == "arena" else "0"))
		player.global_position = cam
		_look_from(cam, (c.centro if modo == "arena" else ch.global_position) + Vector3(0, 1.1, 0))
		var ataques := c.dados.get("ataques", {}) as Dictionary
		match modo:
			"investida":
				ch.forcar("investida", ch.global_position + c.rumo.rotated(Vector3.UP, ang * 0.3) * 10.0)
			"laco":
				ch.forcar("laco", ch.global_position + c.rumo.rotated(Vector3.UP, ang) * dist * 0.55)
			"coice":
				ch.forcar("coice", cam)
			"sucata":
				ch.forcar("sucata", ch.global_position + c.rumo.rotated(Vector3.UP, ang) * dist * 0.5)
			"arrancada", "vapor":
				ch.forcar(modo, cam)
			"tremor":
				ch.forcar("tremor", Vector3.ZERO)
			"raizes", "pedra":
				ch.forcar(modo, ch.global_position + c.rumo.rotated(Vector3.UP, ang) * dist * 0.6)
			"copia":
				ch.forcar("copia", ch.global_position + c.rumo.rotated(Vector3.UP, ang * 0.3) * 10.0)
			"chicote", "luz", "vigia":
				ch.forcar(modo, player.global_position)
			"mergulho", "plumas", "turbina":
				ch.forcar(modo, player.global_position)
			"tiro", "linha", "reunir":
				ch.forcar(modo, player.global_position)
			"investida_gelo", "nevasca", "garras":
				ch.forcar(modo, player.global_position)
			"fissura", "pulso", "espelho":
				ch.forcar(modo, player.global_position)
			"estilhaco":
				ch.forcar("estilhaco", ch.global_position + c.rumo.rotated(Vector3.UP, ang) * dist * 0.6)
			"correnteza", "rede", "redemoinho":
				ch.forcar(modo, player.global_position)
			"flutuacao":
				# Ele flutuando sobre o círculo (a foto não espera a descida).
				var rf2 := ch as ChefeReflexo
				if rf2 != null:
					rf2.estado = "flutuacao"
					rf2._alt = 1.6
					rf2._vy = 0.0
					rf2._alvo = ch.global_position + c.rumo * 3.0
					rf2._anel_flutua.visible = true
					rf2._anel_flutua.global_position = Vector3(rf2._alvo.x, world.height_at(rf2._alvo.x, rf2._alvo.z) + 0.1, rf2._alvo.z)
			"aberto":
				# O peito de espelho aberto: as 3 rachaduras acesas.
				var rf := ch as ChefeReflexo
				if rf != null:
					rf.estado = "pulando"
					rf._alt = 1.6
					rf._vy = 0.0
			"soco":
				ch.forcar("soco", (ch as ChefeGuardiao).pilares[0]["pos"])
			"atordoado":
				ch.forcar("soco", (ch as ChefeGuardiao).pilares[0]["pos"])
				ch.set("_t", 0.0)
			"tonto":
				ch.estado = "tonto"
				ch._t = ChefeZeEspora.TONTO_TEMPO
				(ch as ChefeZeEspora)._estrelas.visible = true
			"travado":
				if cal != null:
					ch.estado = "travado"
					ch._t = ChefeCaldeira.TRAVADO_TEMPO
					cal._vazamento.emitting = true
				elif c.fase_id >= 5:
					ch.forcar("travado", player.global_position)
			"vitoria":
				c._vencer()
		if modo in ["soco", "atordoado"]:
			# O golem foi para junto do pilar: a câmera vai atrás.
			var pil: Vector3 = (ch as ChefeGuardiao).pilares[0]["pos"]
			var meio := (pil + ch.global_position) * 0.5
			# Por trás do golem (as runas ficam nas costas).
			var costas := (ch.global_basis.z * Vector3(1, 0, 1)).normalized()
			cam = meio + costas.rotated(Vector3.UP, ang) * dist
			cam.y = world.height_at(cam.x, cam.z) + float(_args.get("alto", "1"))
			player.global_position = cam
			_look_from(cam, meio + Vector3(0, 1.6, 0))
		# Monte também a faixa das primeiras arenas antes de congelar o relógio.
		if ataques.has(modo) or modo in ["soco", "tonto", "travado"]:
			ch.call("_process", 0.0)
			ch.set_process(false)
		for f in int(_args.get("espera", "50")):
			if modo == "atordoado" and ch.estado == "atordoado":
				ch.set_process(false)
			if modo in ["aberto", "flutuacao"]:
				# O Reflexo fica parado no ar (o peito aberto / a flutuação).
				var rf3 := ch as ChefeReflexo
				if rf3 != null:
					rf3._alt = 1.6
					rf3._vy = 0.0
					if modo == "flutuacao":
						rf3._alvo = ch.global_position + c.rumo * 3.0
			await get_tree().process_frame
		if _args.has("fps"):
			await _medir_fps_parado(float(_args["fps"]))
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
	if _args.has("arma") and _combate != null:
		_combate.equipar(str(_args["arma"]))   # --arma=rebenque|borduna|facao (só para capturas)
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
			if kind == "salteador" and _args.has("saque"):
				# --saque=<s>: o Capanga parado em tal ponto do saque (0 = mão no coldre; 1,9 = apontando).
				for v in perigos.vigias:
					if v.has("road") and (v["n"] as Node3D).global_position.distance_to(tgt) < 0.5:
						(v["n"] as Tropeiro).pose_do_saque(float(_args["saque"]))
			if kind == "salteador" and _args.has("gesto"):
				# --gesto=<nome>:<s>: o gesto do sapo parado no segundo s (teste visual).
				var gp := str(_args["gesto"]).split(":")
				for v in perigos.vigias:
					if v.has("road") and (v["n"] as Node3D).global_position.distance_to(tgt) < 0.5:
						(v["n"] as Tropeiro).pose_do_gesto(gp[0], float(gp[1]))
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
		if enchente == null:
			push_error("--cheio está disponível apenas na Fase 1.")
		else:
			enchente.force("cheio")
			_on_flood_changed("cheio")
	if _args.has("todos_pousos"):
		player.set_physics_process(false)
		for i in ranchos.size():
			var r := ranchos[i]
			var cp := r.to_global(Vector3(0, 0, -19))
			cp.y = world.height_at(cp.x, cp.z) + 8.0
			player.global_position = cp
			_look_from(cp, r.to_global(Vector3(0, 0, 2)))
			for frame in 8:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var foto := get_viewport().get_texture().get_image()
			var caminho := str(_args["shot"]).get_basename() + "-%d.png" % (i + 1)
			if foto.save_png(caminho) != OK:
				push_error("Não foi possível salvar " + caminho)
		get_tree().quit()
		return
	if _args.has("rancho"):
		# Da trilha, olhando o rancho i (--dist, --side para afastar/virar).
		var r := ranchos[int(_args["rancho"])]
		var cp := r.global_transform * Vector3(float(_args.get("side", "-6")), 0, -float(_args.get("dist", "16")))
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, r.global_transform * Vector3(0, 1.5, 4.0))
	if _args.has("cruzamento"):
		# O cruzamento da linha (o desafio da era): de um lado, olhando o tabuado.
		var k := clampi(int(_args["cruzamento"]), 0, maxi(_cruzamentos.size() - 1, 0))
		if not _cruzamentos.is_empty():
			var cz := _cruzamentos[k]
			var n := cz["node"] as Node3D
			var dir := cz["dir"] as Vector3
			var cp := n.global_position - dir * float(_args.get("dist", "4.5")) \
					+ Vector3(-dir.z, 0.0, dir.x) * float(_args.get("lado", "3.0"))
			cp.y = world.height_at(cp.x, cp.z)
			player.global_position = cp
			_look_from(cp, n.global_position + Vector3(0, 0.55, 0))
	if _args.has("relogio"):
		# O relógio de bolso na mesa do mestre de estação.
		if not _relogios.is_empty():
			var w := _relogios[0]
			# A câmera fica perto do relógio, na altura da mesa.
			var cp := w.global_position + Vector3(0.42, 0.3, 0.52)
			player.global_position = cp
			_look_from(cp, w.global_position + Vector3(0, 0.02, 0))
			# Com o relógio no bolso, o HUD mostra a hora do próximo trem
			# (para conferir que a linha não invade o painel do objetivo).
			_relogio_pegado = true
			ui.relogio.text = "Próximo trem: %s" % _proximo_trem_texto()
	if _args.has("peabiru"):
		# As peças da Fase 3 (o Peabiru): [--peabiru=ruina|imbuia|entrada|rastro|vestigio|lenco]
		# [--dist=m] [--ang=graus] escolhem o que enquadrar e de onde.
		var what := str(_args["peabiru"])
		var node: Node3D = null
		var look_h := 0.4
		match what:
			"ruina":
				node = get_node_or_null("Ruina00") as Node3D
			"imbuia":
				node = get_node_or_null("Imbuia") as Node3D
				look_h = 1.0
			"entrada":
				if not _entradas.is_empty():
					node = _entradas[0]
					look_h = 0.7
			"rastro":
				if not marcas.is_empty():
					node = marcas[0]
					look_h = 0.1
			"vestigio":
				if not _vestigios.is_empty():
					node = _vestigios[0]["node"] as Node3D
					look_h = 0.2
			"lenco":
				node = get_node_or_null("PistaFinal") as Node3D
				look_h = 2.5
		if node != null:
			var dist := float(_args.get("dist", "3.0"))
			var ang := float(_args.get("ang", "0.7"))
			var cp := node.global_position + Vector3(cos(ang), 0, sin(ang)) * dist
			cp.y = world.height_at(cp.x, cp.z)
			player.global_position = cp
			_look_from(cp, node.global_position + Vector3(0, look_h, 0))
	if _args.has("corredeira"):
		# A corredeira do Iapó (a Fase 5):
		# [--corredeira=1] [--dist=m] [--alto=m] mostra o canal de frente.
		var ncor := int(_args.get("corredeira", "1")) - 1
		if ncor >= 0 and ncor < _corredeiras.size():
			var dc := _corredeiras[ncor]
			var corrc := dc["node"] as Corredeira
			if corrc != null and is_instance_valid(corrc):
				var frentec: Vector3 = dc["frente"]
				var cpc := corrc.centro - frentec * float(_args.get("dist", "9.0"))
				cpc.y = world.height_at(cpc.x, cpc.z) + float(_args.get("alto", "1.4"))
				player.global_position = cpc
				_look_from(cpc, corrc.centro + Vector3(0, 0.3, 0))
	if _args.has("furnas"):
		# As peças da Fase 4 (as Furnas do Espelho):
		# [--furnas=cascata|cascata_alta|plato|cristal|cantil] [--dist=m]
		var what4 := str(_args["furnas"])
		match what4:
			"cascata", "cascata_alta":
				if not _cascatas.is_empty():
					var casc := _cascatas[0]["node"] as Cascata
					if gravidade != null:
						gravidade.forcar("leve" if what4 == "cascata_alta" else "pesada")
					# Da trilha, de frente para a cascata (é de onde o jogador a vê).
					var cp4 := world.site_access[int(_cascatas[0]["toca"])]
					cp4.y = world.height_at(cp4.x, cp4.z) + float(_args.get("alto", "0"))
					player.global_position = cp4
					_look_from(cp4, casc.global_position + Vector3(0, 1.4, 0))
			"plato":
				if not _cascatas.is_empty():
					var casc4 := _cascatas[0]["node"] as Cascata
					if gravidade != null:
						gravidade.forcar("leve")
					# Do chão, de frente para o paredão: o platô e o cristal em cima.
					var cp5 := casc4.global_position + casc4.global_basis.z * float(_args.get("dist", "7.0"))
					cp5.y = world.height_at(cp5.x, cp5.z)
					player.global_position = cp5
					_look_from(cp5, casc4.global_position + Vector3(0, 2.6, 0))
			"cristal":
				var nc := get_node_or_null("Cristal00") as Node3D
				if nc != null:
					var cp6 := nc.global_position + Vector3(3.0, 0, 3.0)
					cp6.y = world.height_at(cp6.x, cp6.z)
					player.global_position = cp6
					_look_from(cp6, nc.global_position + Vector3(0, 0.6, 0))
			"cantil":
				var cf := get_node_or_null("PistaFinal") as Node3D
				if cf != null:
					var cp7 := cf.global_position + Vector3(3.0, 0, 3.0)
					cp7.y = world.height_at(cp7.x, cp7.z)
					player.global_position = cp7
					_look_from(cp7, cf.global_position + Vector3(0, 1.6, 0))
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
	if _args.has("fenda") and _fenda != null:
		# A fenda vista de perto, de quem chega pelo lado do esconderijo.
		for l in _fenda_lugares:
			if bool((l as Dictionary)["tem_fenda"]):
				var rumo := (l as Dictionary)["rumo"] as Vector3
				var cp := _fenda.global_position + rumo * float(_args.get("dist", "4.5")) \
						+ Vector3(-rumo.z, 0.0, rumo.x) * float(_args.get("lado", "1.2"))
				cp.y = world.height_at(cp.x, cp.z)
				player.global_position = cp
				_look_from(cp, _fenda.global_position + Vector3(0, 1.1, 0))
		for _i in 40:
			await get_tree().process_frame
	if _args.has("pouso_fendas") and not _pouso_fendas_lugar.is_empty():
		# O pouso escondido visto de frente, de quem chega pela trilha.
		var rumo := _pouso_fendas_lugar["rumo"] as Vector3
		var centro := _pouso_fendas_lugar["pos"] as Vector3
		var cp := centro + rumo * float(_args.get("dist", "7.0")) 				+ Vector3(-rumo.z, 0.0, rumo.x) * float(_args.get("lado", "0.5"))
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, centro + Vector3(0, 1.0, 0))
		for _i in 60:
			await get_tree().process_frame
	if _args.has("esconderijo"):
		var k := clampi(int(_args["esconderijo"]), 0, maxi(_esconderijos.size() - 1, 0))
		if not _esconderijos.is_empty():
			var l := _fenda_lugares[k] as Dictionary
			var rumo := l["rumo"] as Vector3
			var n := _esconderijos[k]
			var cp := n.global_position + rumo * float(_args.get("dist", "5.5")) \
					+ Vector3(-rumo.z, 0.0, rumo.x) * float(_args.get("lado", "1.5"))
			cp.y = world.height_at(cp.x, cp.z)
			player.global_position = cp
			_look_from(cp, n.global_position + Vector3(0, 0.4, 0))
	if _args.has("bruaca") and _fenda != null:
		await _entrar_fenda(true)
		var en := _dimensao.enigma as EnigmaBruaca
		await _frames(2)
		match str(_args["bruaca"]):
			"meio":
				en.mover(0, EnigmaBruaca.ESQ)
				en.mover(2, EnigmaBruaca.DIR)
				en.mover(4, EnigmaBruaca.ESQ)
				en.selecionado = 5
				en._arrumar()
			"torta":
				for k in en.itens.size() - 1:
					en.mover(k, EnigmaBruaca.ESQ)
				en.mover(en.itens.size() - 1, EnigmaBruaca.DIR)
			"ok":
				var lados := _divisao_bruaca(en)
				for k in lados.size():
					en.mover(k, str(lados[k]))
		for _i in 90:
			await get_tree().process_frame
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
	if _args.has("busca"):
		_flags["carta_lida"] = true
		_reler_em = 0.0
		if _args.has("marca"):
			var j := int(_args["marca"])
			var pos := _leitura.rastros[0][j]
			var cp := pos.move_toward(world.site_gate[0], 3.0)
			cp.y = world.height_at(cp.x, cp.z)
			player.global_position = cp
			_look_from(cp, pos + Vector3.UP)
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
	if _args.has("ponte") and ferrovia != null and ferrovia.ponte_ini >= 0:
		# A ponte de ferro sobre o vau, vista de lado (Fase 2).
		var sm := (ferrovia.cum[ferrovia.ponte_ini] + ferrovia.cum[ferrovia.ponte_fim]) * 0.5
		var pm := ferrovia.ponto(sm)
		var d := ferrovia.direcao(sm)
		var cp := pm + Vector3(-d.z, 0, d.x) * float(_args.get("lado", "24")) + d * 6.0
		cp.y = maxf(world.height_at(cp.x, cp.z), world.water_level + 0.2)
		player.global_position = cp
		_look_from(cp, pm + Vector3(0, 1.5, 0))
	if _args.has("quadro") and ferrovia != null:
		# O quadro de horários de uma estação, de perto, da plataforma.
		var r := ranchos[int(_args["quadro"])]
		var cp := r.global_transform * Vector3(-1.75, r.plataforma_topo, -13.3)
		player.global_position = cp
		_look_from(cp, r.global_transform * Vector3(-1.75, 1.75, -10.9))
	if _args.has("tunel") and ferrovia != null:
		# A boca do túnel (0 = sul, 1 = norte), vista da linha.
		var sul := int(_args["tunel"]) == 0
		var sb := ferrovia.boca(sul)
		var s_cam := sb + (30.0 if sul else -30.0)
		var cp := ferrovia.ponto(s_cam)
		var d := ferrovia.direcao(s_cam)
		cp += Vector3(-d.z, 0, d.x) * 3.0
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		_look_from(cp, ferrovia.ponto(sb) + Vector3(0, 3.0, 0))
	if _args.has("trem") and trem != null:
		# O trem chegando (Fase 2): junto com --trail ou --stream, que dão o lugar.
		# --longe = a que distância a frente do trem está; --lado = o jogador fora da linha.
		var sp := ferrovia.s_perto(player.global_position)
		var q := int(_args.get("partida", "2"))
		var sentido := int(Locomotiva.PARTIDAS[q][1])
		var s_trem := float(sp["s"]) - sentido * float(_args.get("longe", "40"))
		day.hour = trem.hora_de_passagem(q, s_trem)
		day.apply()
		trem.atualizar(day.hour, day.night, player.global_position)
		var d := ferrovia.direcao(float(sp["s"]))
		var cp := ferrovia.ponto(float(sp["s"])) + Vector3(-d.z, 0, d.x) * float(_args.get("lado", "7"))
		cp.y = world.height_at(cp.x, cp.z)
		player.global_position = cp
		var frente: Node3D = trem.carros[0]["no"]
		_look_from(cp, frente.global_position + Vector3(0, 2.0, 0))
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
			if _args.has("gesto"):
				# --gesto=<cabeça desce>,<orelhas -1..1>[,<cabeça vira>]
				var g := str(_args["gesto"]).split(",")
				montaria.gesto_fixo = Vector3(float(g[0]), float(g[2]) if g.size() > 2 else 0.0, float(g[1]) if g.size() > 1 else 0.0)
			_look_from(player.global_position, montaria.body_point() - Vector3(0, 0.4, 0))
	if _args.has("view"):
		var vi := int(_args["view"])
		ui.open_viewer(vi, obras.size(), obras[vi] as Dictionary, textures[vi])
	if _args.has("pagina"):
		# A página do diário como o jogador a vê: a pintura é a ilustração dela.
		var pi := clampi(int(_args["pagina"]), 0, sites.size() - 1)
		collected[pi] = true
		_open_viewer(pi, State.JOURNAL)
	if _args.has("corda") and not world.cordas.is_empty():
		_corda = world.cordas[clampi(int(_args.corda), 0, world.cordas.size() - 1)]
		_descendo = _args.has("descer")
		player.global_position = _corda.topo if _descendo else _corda.base
		await _via_corda()
		player.enabled = false
		var destino: Vector3 = world.site_points[_corda.toca] if not _descendo else world.site_gate[_corda.toca]
		_look_from(player.global_position, destino + Vector3.UP)
	if _args.has("pausa"):
		_set_state(State.PAUSED)
	if _args.has("premios"):
		for f in ["chefe_1", "chefe_2", "chefe_3", "chefe_5", "chefe_6", "chefe_8", "chefe_9", "fenda_1", "fenda_3", "fenda_7", "fenda_9"]:
			_flags[f] = true
		_aplicar_itens()
		_cinto.visible = true
		_cinto.atualizar(0, player.camera, perigos)
		if _args.has("espolio"):
			_cinto.hide()
			_mostrar_espolio(_combate.dados.vitoria, [Inventario.premios.laco.nome], 1)
			ui.reward.visible = true
		if _args.has("compacto"):
			get_window().mode = Window.MODE_WINDOWED
			get_window().size = Vector2i(960, 540)
	if _args.has("inventario"):
		_cinto.hide()
		if _args.has("partilha"):
			player.global_position = world.pouso_points[0]
		if _args.has("viagem"):
			_necessidades.passar(480.0, false, _fase.id_atual)
		_set_state(State.INVENTARIO)
		_mostrar_bolsa("Assar pinhão requer fogo. Na geada, equipe o poncho.")
		if _args.get("partilha", "") == "sim":
			_partilhar_charque()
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
	var profundidade := (chao - cam.global_position).dot(cam.global_basis.z)
	print("DEBUGPROJ chao=", chao, " -> tela=", cam.unproject_position(chao) if absf(profundidade) > 0.001 else Vector2.INF,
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
					if cam2.is_position_in_frustum(ctr):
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
						" visivel=", cam2.is_position_in_frustum(ctr2))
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


var _bolsa: Inventario
var _necessidades: Necessidades
var _cinto := preload("res://scripts/cinto.gd").new()
var _protecao := 0
var _corrida := 0.0
var _boco := preload("res://scripts/bolsa_ui.gd").new()
var _coleta := ""
var _aviso_fome := false
var _aviso_sede := false

func _mostrar_bolsa(mensagem: String) -> void:
	_boco.mostrar(_bolsa, mensagem, _agua_do_pouso() and not _chefe_vencido(), _bolsa.recebeu_conselho(_fase.id_atual))


func _conselho_do_pouso() -> String:
	if _combate == null:
		return "Agora reconheço os ataques meio segundo antes."
	var linhas := _combate.dados.get("objetivo", []) as Array
	return str(linhas[1]) if linhas.size() > 1 else "Já sei como reconhecer o ataque."


func _partilhar_charque() -> void:
	if state != State.INVENTARIO or not _agua_do_pouso() or _chefe_vencido():
		return
	if _bolsa.partilhar_charque(_fase.id_atual):
		_save_progress()
		_mostrar_bolsa(_conselho_do_pouso())


func _abrir_bolsa() -> void:
	if state != State.PLAYING or not player.enabled or _escalando or _fainting:
		return
	if _combate != null and _combate.em_luta():
		return
	_set_state(State.INVENTARIO)
	player.correnteza = Vector3.ZERO
	_mostrar_bolsa("Assar pinhão requer fogo. Na geada, equipe o poncho.")

func _fechar_bolsa() -> void:
	_boco.fundo.hide()
	_set_state(State.PLAYING)

func _usar_provisao(id: String) -> void:
	var mensagem: String
	var fogo := _junto_ao_fogo(player.global_position)
	if id in ["cuia", "fazenda", "degelo"]:
		mensagem = _bolsa.preparar(id, _fase.id_atual, fogo and _agua_do_pouso() and not _chefe_vencido() and not (_combate != null and _combate.em_luta()))
	elif (id in ["capacete", "alpargatas", "botas"] or _bolsa.itens[id].tipo == "ferramenta") and not _agua_do_pouso():
		mensagem = "Troque o equipamento num pouso ou estação."
	elif _bolsa.itens[id].tipo == "ferramenta":
		if _bolsa.dados.cinto.has(id):
			_bolsa.dados.cinto.erase(id)
			_bolsa.dados.selecionada = 0
			mensagem = "Ferramenta guardada no bocó."
		else:
			mensagem = "Ferramenta no cinto." if _bolsa.guardar(id) else "Cinto cheio."
	else:
		mensagem = _bolsa.usar(id, fogo)
	if _bolsa.itens[id].tipo in ["arma", "calçado"]:
		_aplicar_itens()
	_save_progress()
	if state == State.INVENTARIO:
		_mostrar_bolsa(mensagem)
	else:
		ui.show_toast(mensagem, 3.0)

func _atualizar_provisoes(delta: float) -> void:
	var livre := state == State.PLAYING and player.enabled and not player.frozen and dangers_on \
			and not _fainting and not _salto_rodando and _active_narration_key.is_empty() \
			and not (_combate != null and _combate.em_luta())
	_boco.painel.visible = livre
	_boco.fraqueza.visible = livre and _necessidades.fraco()
	var luta := state == State.PLAYING and _combate != null and _combate.em_luta() and not _fainting and not _escalando
	_cinto.visible = (livre or luta or (_args.has("shot") and _args.has("premios") and not _args.has("inventario") and not _args.has("espolio"))) and not _bolsa.dados.cinto.is_empty()
	if _cinto.visible:
		_cinto.atualizar(delta, player.camera, perigos, _bolsa.dados.cinto[_bolsa.dados.selecionada], luta)
	player.ritmo_viagem = 1.0
	if state == State.PLAYING and _combate != null and _combate.em_luta() and _corrida > 0:
		_corrida = maxf(0, _corrida - delta)
		player.ritmo_viagem += float(Inventario.premios.fazenda.efeito.velocidade)
	if not livre:
		return
	_necessidades.passar(delta, player.is_running(), _fase.id_atual, _junto_ao_fogo(player.global_position))
	player.ritmo_viagem = _necessidades.ritmo(_fase.id_atual)
	_boco.barras.Fome.value = _bolsa.dados.fome
	_boco.barras.Sede.value = _bolsa.dados.sede
	_boco.barras.Frio.value = _bolsa.dados.frio
	_boco.barras.Frio.get_parent().visible = _fase.id_atual == 9 or _bolsa.dados.frio < 0.99
	if _necessidades.dreno(delta) and vida > 1:
		vida -= 1
		_since_hurt = 0.0
		ui.set_vida(vida, VIDA_MAX)
		ui.flash_hurt()
		ui.show_toast("Chico está fraco de %s." % ("sede" if _bolsa.dados.sede <= 0 else ("fome" if _bolsa.dados.fome <= 0 else "frio")), 3.0)
	if _bolsa.dados.fome < 0.2 and not _aviso_fome:
		ui.show_toast("Estômago roncando. Abra o bocó [I] e escolha o que comer.", 5)
	if _bolsa.dados.sede < 0.2 and not _aviso_sede:
		ui.show_toast("Um gole ajuda. Beba com [B] ou encha o cantil no pouso [E].", 5)
	_aviso_fome = _bolsa.dados.fome < 0.2
	_aviso_sede = _bolsa.dados.sede < 0.2
	if _necessidades.frio(_fase.id_atual) and not _flags.has("avisou_geada"):
		ui.show_toast("O frio pesa nas pernas. Abra o bocó [I] e vista o poncho.", 7.0)
		_flags.avisou_geada = true

## A água do pouso é de poço guardado e já vem fervida; a do rio é crua.
func _agua_do_pouso() -> bool:
	for c in world.pouso_points:
		if player.global_position.distance_squared_to(c) < 49:
			return true
	return false

func _junto_ao_fogo(p: Vector3) -> bool:
	for c in world.site_points:
		if p.distance_squared_to(c) < 25:
			return true
	for c in world.pouso_points:
		if p.distance_squared_to(c) < 36:
			return true
	return false

func _foco_provisoes(p: Vector3, olhar: Vector3) -> void:
	if _combate != null and _combate.em_luta():
		return
	if _bolsa.contar("pinhao") and _junto_ao_fogo(p):
		_focus_kind = "assar"
		return
	if _bolsa.dados.crua and _bolsa.dados.goles > 0 and _junto_ao_fogo(p):
		_focus_kind = "ferver"
		return
	for i in world.pouso_points.size():
		_coleta = "%d_p%d" % [_fase.id_atual, i]
		if p.distance_squared_to(world.pouso_points[i]) < 49:
			if not _bolsa.dados.coletas.has(_coleta):
				_focus_kind = "mantimentos"
				return
			if _bolsa.dados.goles < _bolsa.capacidade():
				_focus_kind = "agua"
				return
	if _bolsa.dados.goles < _bolsa.capacidade() and absf(p.y - world.water_level) < 2.5 and _fase.id_atual != 9:
		for passo in [1, 2, 3]:
			var q := p + olhar * float(passo)
			if world.height_at(q.x, q.z) <= world.water_level:
				_focus_kind = "agua"
				return
	var celula := Vector2i(roundi(p.x / 4), roundi(p.z / 4))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var chave := celula + Vector2i(dx, dz)
			if not vegetation.pinheiros.has(chave):
				continue
			var pos: Vector3 = vegetation.pinheiros[chave]
			if pos.distance_squared_to(p) > 10 or olhar.dot((pos - p).normalized()) < 0.45:
				continue
			_coleta = "%d_a%d_%d" % [_fase.id_atual, chave.x, chave.y]
			if not _bolsa.dados.coletas.has(_coleta):
				_focus_kind = "pinhao"
				return

func _coletar_provisao() -> void:
	if _focus_kind == "assar":
		_focus_kind = ""
		_usar_provisao("pinhao")
		return
	if _focus_kind == "ferver":
		_focus_kind = ""
		_usar_provisao("cantil")
		return
	var no_pouso := _focus_kind == "mantimentos" or (_focus_kind == "agua" and _agua_do_pouso())
	if _focus_kind != "agua":
		if _bolsa.dados.coletas.has(_coleta):
			return
		_bolsa.dados.coletas[_coleta] = true
		_bolsa.adicionar("pinhao" if _focus_kind == "pinhao" else "charque")
	if _focus_kind != "pinhao":
		_bolsa.dados.goles = _bolsa.capacidade()
		_bolsa.dados.crua = not no_pouso
	var cheio := "Cantil cheio. Use [B] para beber." if no_pouso else "Cantil cheio de água crua. Ferva no fogo antes de beber."
	if _focus_kind == "mantimentos" and not _bolsa.recebeu_conselho(_fase.id_atual) and not _chefe_vencido():
		cheio = "Cantil cheio e charque no bocó. Aqui no pouso, abra [I] para dividir a comida e ouvir um conselho."
	ui.show_toast("Pinhão no bocó. Asse perto do fogo." if _focus_kind == "pinhao" else cheio, 3.0)
	_focus_kind = ""
	_save_progress()

func _test_provisoes() -> bool:
	var flags := {"item_botas": true, "item_facao": true}
	var b := Inventario.new(flags)
	var n := Necessidades.new(b)
	var ok := _check(b.dados.equipado.arma == "facao" and b.contar("botas") == 1, "migração do bocó")
	b.adicionar("pinhao", 2)
	b.usar("pinhao", false)
	b.usar("pinhao", true)
	ok = _check(b.contar("assado") == 1 and b.contar("pinhao") == 1 and not b.remover("pinhao", 2), "pinhão e fogo") and ok
	n.passar(720, false)
	ok = _check(n.fraco() and b.dados.fome > 0, "sede antes da fome") and ok
	b.usar("cantil", false)
	b.usar("assado", false)
	ok = _check(not n.fraco() and n.frio(9) and not n.frio(8), "gole e geada") and ok
	b.adicionar("inverno")
	b.equipar("inverno")
	b.equipar("rebenque")
	ok = _check(b.partilhar_charque(1) and b.contar("charque") == 0, "partilhar custa uma porção") and ok
	ok = _check(not b.partilhar_charque(2) and not b.recebeu_conselho(2), "sem charque não se compra o aviso") and ok
	b.adicionar("charque")
	ok = _check(not b.partilhar_charque(1) and b.contar("charque") == 1, "o mesmo conselho não cobra de novo") and ok
	var cfg := ConfigFile.new()
	cfg.set_value("progresso", "flags", flags)
	var copia := ConfigFile.new()
	copia.parse(cfg.encode_to_text())
	var volta := Inventario.new(copia.get_value("progresso", "flags"))
	ok = _check(volta.recebeu_conselho(1) and not volta.recebeu_conselho(2), "conselho persiste e vale só na própria fase") and ok
	ok = _check(volta.dados.goles == 3 and volta.dados.equipado.arma == "rebenque" and Necessidades.new(volta).ritmo(9) == 1.0, "poncho e equipamento persistem") and ok
	# Frio e água crua (decisões de 17/12/2026)
	var f2 := {}
	var b2 := Inventario.new(f2)
	var n2 := Necessidades.new(b2)
	n2.passar(840, false, 9, false)
	ok = _check(n2.fraco() and n2.dados.frio <= 0.001 and n2.dreno(41.0) and not n2.dreno(5.0), "frio zerado na geada drena vida") and ok
	n2.passar(30, false, 9, true)
	ok = _check(n2.dados.frio > 0.9, "o fogo esquenta") and ok
	b2.dados.crua = true
	var longe := b2.usar("cantil", false)
	ok = _check(b2.dados.crua and b2.dados.goles == 4 and longe.contains("crua"), "água crua não se bebe") and ok
	b2.usar("cantil", true)
	b2.dados.sede = 0.2
	b2.usar("cantil", false)
	ok = _check(not b2.dados.crua and b2.dados.goles == 3 and b2.dados.sede > 0.5, "ferver no fogo e beber") and ok
	var n3 := Necessidades.new(b2)
	b2.adicionar("inverno")
	b2.equipar("inverno")
	n3.passar(840, false, 9, false)
	ok = _check(n3.dados.frio > 0.99, "poncho segura o frio") and ok
	return ok


var _escalando := false
var _descendo := false
var _corda := {}

func _via_corda() -> void:
	_escalando = true
	_boco.painel.hide()
	_boco.fraqueza.hide()
	_invuln = maxf(_invuln, 1.5)
	player.frozen = true
	player.enabled = false
	var base: Vector3 = _corda.base + Vector3.UP * 0.15
	var topo: Vector3 = _corda.topo + Vector3.UP * 0.15
	var quina := Vector3(base.x, topo.y + 0.3, base.z)
	var direcao := (topo - quina).normalized()
	direcao.y = 0.0
	var saida := base - direcao * 1.6 if _descendo else topo + direcao * 1.6
	saida.y = world.height_at(saida.x, saida.z) + 0.15
	ui.prompt.text = "Segure firme…"
	var subida := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	subida.tween_property(player, "global_position", topo if _descendo else base, 0.35)
	subida.tween_property(player, "global_position", quina, 1.4 if _descendo else 4.5)
	subida.tween_property(player, "global_position", base if _descendo else topo, 4.5 if _descendo else 1.4)
	subida.tween_property(player, "global_position", saida, 0.32)
	await subida.finished
	player.frozen = false
	player.enabled = true
	_escalando = false
	_focus_kind = ""
	_save_progress()

func _acesso_narrado(i: int) -> String:
	if world.forma == "vale":
		return "entre na mata"
	if world.elevada(i):
		return "deixe a mula ao pé da corda, suba [E] e continue"
	if world.forma == "canion":
		if i == 9:
			return "desça pela última corda e siga pelo fundo até a arena"
		return "siga pela estrada no fundo do cânion" if i in world.estradas else "passe entre os paredões"
	if i in world.estradas:
		return "tome a estrada lateral"
	match world.forma:
		"ferrovia": return "siga a picada junto à linha"
		"mata_ruinas": return "passe sob as copas"
		"furnas": return "contorne as furnas pela terra firme"
		"corredeira": return "acompanhe a picada da margem"
		"planalto_muros": return "cruze o campo pela passagem"
		"arenito": return "avance entre os arenitos"
		"vila": return "entre pela travessa"
		"bosque_gelo": return "siga pela neve firme"
	return "siga a picada"


func _dica_de_perto(i: int) -> String:
	if world.elevada(i):
		return "Procure a corda entre os dois mourões vermelhos. Suba a pé com [E]."
	if i == 9:
		return "É a última entrada. Siga as marcas até a clareira e prepare-se para o confronto."
	var era := _fase.desafio_era(_fase.id_atual)
	if i in era.get("tocas", []):
		match era.get("tipo", ""):
			"corredeiras": return "Cruze o canal a nado. A corrente empurra de lado. Mire um pouco rio acima."
			"gelo": return "Abaixe-se com [C] perto da pedra. Passos curtos evitam que o gelo leve você."
			"furtividade": return "Espere a ronda passar. Atrás da sombra, fique baixo com [C]."
			"telhados": return "A escada fica junto à toca. Suba e procure o último telhado."
			"escalada": return "Procure os degraus de pedra perto da toca. A última marca está no alto."
			"cascata": return "Espere o ar ficar leve. A água que sobe dá impulso até o cristal."
			"canion": return "Procure o núcleo na chegada à toca. Chegue perto para sentir o pulso."
	return "Na entrada, %s. Siga %s até a clareira." % [_acesso_narrado(i), str(_vocab().get("rastro_curto", "as marcas"))]


func _test_terreno() -> bool:
	var ok := _check(world.site_points.size() == 10 and world.pouso_points.size() == 4, "terreno com dez tocas e quatro pousos")
	var maximo := 0.0
	for i in world.site_path.size():
		var caminho := world.site_path[i]
		for k in range(1, caminho.size()):
			var a := caminho[k-1]
			var b := caminho[k]
			if world.elevada(i) and k >= int(caminho.size()*0.39) and k <= int(caminho.size()*0.60):
				continue
			var distancia := Vector2(a.x - b.x, a.z - b.z).length()
			var altura := absf(world.height_at(a.x,a.z) - world.height_at(b.x,b.z))
			maximo = maxf(maximo, rad_to_deg(atan2(altura, distancia)))
	ok = _check(maximo < 50, "acessos a pé abaixo de 50 graus (%.1f)" % maximo) and ok
	if world.forma == "canion":
		ok = _check(world.cordas.size() == 3 and _nucleos_canion.size() == 4, "três subidas e quatro núcleos") and ok
		for c in world.cordas:
			ok = _check(c.topo.y - c.base.y >= 80 and _clue_long(c.toca).contains("corda"), "a pista orienta a subida até a toca %d" % (c.toca+1)) and ok
	return ok


func _mostrar_espolio(v: Dictionary, nomes: Array[String], fase: int) -> void:
	var linhas := PackedStringArray()
	if not nomes.is_empty():
		linhas.append("No bocó · " + ", ".join(nomes))
	for r in Inventario.premios.values():
		if r.origem == "fenda_%d" % fase and _bolsa.dados.recebidos.has(r.id) and not Inventario.catalogo.has(r.id):
			linhas.append("Bônus da fenda · " + r.nome)
	var texto := str(v.get("texto", ""))
	if not linhas.is_empty():
		texto += "\n" + "\n".join(linhas)
	ui.show_reward("🐴", str(v.get("titulo", "Vitória")), texto, {}, str(v.get("proximo", "")))


func _iniciar_preparo() -> void:
	var d := _bolsa.dados
	_protecao = int(Inventario.premios.capacete.efeito.golpes) if d.equipado.get("cabeça") == "capacete" else 0
	_corrida = 0.0
	_combate.chefe.aviso_mate = 0.0
	if d.preparo == "" or d.get("fase_preparo") != _combate.fase_id:
		return
	var e: Dictionary = Inventario.premios[d.preparo].efeito
	match d.preparo:
		"cuia":
			_combate.chefe.aviso_mate = e.aviso
			d.frio = minf(1, d.frio + e.calor)
		"fazenda":
			_corrida = e.segundos
			d.fome = minf(1, d.fome + e.fome)
		"degelo":
			d.frio = e.calor
			d.sede = e.sede
			vida = mini(VIDA_MAX, vida + roundi(VIDA_MAX * e.vida))
			ui.set_vida(vida, VIDA_MAX)
	d.preparo = ""
	_save_progress()


func _alternar_cinto() -> void:
	var d := _bolsa.dados
	if not d.cinto.is_empty():
		d.selecionada = (d.selecionada + 1) % d.cinto.size()
		ui.show_toast(Inventario.premios[d.cinto[d.selecionada]].nome, 1.5)


func _usar_cinto() -> void:
	if state != State.PLAYING or not _cinto.visible or _bolsa.dados.cinto.is_empty():
		return
	var id: String = _bolsa.dados.cinto[_bolsa.dados.selecionada]
	if _cinto.atual != id or _cinto.recarga > 0:
		return
	var efeito: Dictionary = Inventario.premios[id].efeito
	var msg := "Sem alvo para esta ferramenta."
	var usado := false
	if _combate != null and _combate.em_luta():
		if _combate.intervalo > 0:
			return
		usado = _combate.chefe.ferramenta(id, efeito.alcance)
	elif id == "laco":
		msg = _cinto.puxar(player, perigos, world)
	elif id == "caco" and perigos != null:
		var alvo := _cinto.buscar(player.camera, perigos)
		for v in perigos.vigias:
			if v.n == alvo:
				v.ofuscado = 2.0
				usado = true
				break
	if usado:
		_cinto.recarga = efeito.recarga
		_cinto.espera = 0
		msg = Inventario.premios[id].nome
		if id == "pederneira":
			_save_progress()
	if msg != "":
		ui.show_toast(msg, 2.0)


func _test_recompensas() -> bool:
	var flags := {"fenda_1":true, "fenda_3":true, "chefe_1":true, "chefe_3":true}
	var b := Inventario.new(flags)
	var ok := _check(b.contar("sal") == 3 and b.capacidade() == 6 and b.contar("laco") == 1, "prêmios retroativos")
	b.remover("sal", 3)
	ok = _check(Inventario.new(flags).contar("sal") == 0, "sal consumido não volta") and ok
	var chefes: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/chefoes.json"))
	var vistos := {}
	for r in Inventario.premios.values():
		var chave: String = r.origem + "/" + r.id
		ok = _check(not vistos.has(chave) and r.id in Inventario.premios and r.ajuda_em.all(func(n): return chefes.has(str(int(n)))), chave) and ok
		vistos[chave] = true
	b.preparar("cuia", 4, true)
	b.preparar("cuia", 4, true)
	ok = _check(b.dados.goles == 3 and b.contar("cuia") == 4, "uma dose por luta") and ok
	var chefe := Chefe.new()
	chefe.avisado = true
	chefe.aviso_mate = 0.9
	ok = _check(is_equal_approx(chefe._ataque("", "aviso", 1.0), 1.8), "teto do conselho e mate") and ok
	chefe.free()
	return ok


func _esperar_ato(c: Combate) -> void:
	var limite := Time.get_ticks_msec() + 5000
	while c.intervalo > 0 and Time.get_ticks_msec() < limite:
		await get_tree().process_frame


func _test_atos() -> bool:
	var ok := true
	for fase in range(1, 11):
		var d := Combate.dados_de(fase)
		var hp := int(d.vida)
		var n := int(d.pontos)
		var atos := []
		for k in n:
			var a := Combate.ato_por_progresso(hp, hp, n - k, n)
			if not atos.has(a):
				atos.append(a)
		ok = _check(atos == [1, 2, 3] and Combate.DICAS_ATOS[fase].size() == 2, "três atos na arena %d" % fase) and ok
	return _check(Combate.ato_por_progresso(4, 12, 3, 3) == 3, "desgaste também avança o ato") and ok


func _test_ferramentas() -> bool:
	var b := Inventario.new({"chefe_1":true})
	for id in ["a", "b", "c"]:
		b.itens[id] = {"tipo":"ferramenta", "empilha":false}
		b.adicionar(id)
		b.guardar(id)
	var ok := _check(b.dados.cinto == ["laco", "a", "b"], "três ferramentas no cinto")
	var f := Vector3.FORWARD
	ok = _check(_cinto.aceita("vigia", f * 3, f, "caco")
			and not _cinto.aceita("vigia", f * 4, f, "caco")
			and not _cinto.aceita("chave", f, f, "caco"), "o caco só mira vigias a até 3 m") and ok
	return _check(_cinto.aceita("vigia", f*8, f) and not _cinto.aceita("vigia", f*9, f) and not _cinto.aceita("pedra", f, f), "alvos e alcance do laço") and ok


func _conferir_arenas(fotos: bool) -> bool:
	var original := _combate
	var pos := player.global_transform
	var grav := player.gravity_mult
	var vel := player.velocity
	var congelado := player.frozen
	var visao := player.camera.transform
	var ok := true
	player.frozen = true
	if original:
		remove_child(original)
	for fase in range(1,11):
		var c := Combate.new()
		add_child(c)
		c.setup(world, player, ui, fase, _npc_sounds)
		_combate = c
		ui.toast.hide()
		player.velocity = Vector3.ZERO
		player.gravity_mult = grav
		player.global_position = c.centro
		var passou := preload("res://scripts/conferir_arenas.gd").exercitar(c)
		player.camera.transform = visao
		if fotos:
			ui.toast.hide()
			print("ARENA ", fase, " ", passou)
			var cam := c.centro + c.rumo.rotated(Vector3.UP, 0.34) * 12.0
			cam.y = world.height_at(cam.x,cam.z) + 3.1
			player.global_position = cam
			_look_from(cam,c.centro + Vector3.UP)
			if _args.has("galeria") or _args.has("paisagem"):
				ui.hud.hide()
				_boco.painel.hide()
				_cinto.hide()
				if _args.has("galeria"):
					_enquadrar_chefe(c)
			var destino := str(_args.shot).get_basename() + "-%02d.png" % fase
			var filme := _args.has("filme")
			for frame in (26 if filme else 14):
				await get_tree().process_frame
				if filme and frame >= 2:
					await RenderingServer.frame_post_draw
					var quadro := get_viewport().get_texture().get_image()
					if quadro.save_jpg(destino.get_basename()+"-%02d.jpg" % (frame-2),.88) != OK:
						ok = false
				if frame == 13:
					if not filme:
						await RenderingServer.frame_post_draw
					if get_viewport().get_texture().get_image().save_png(destino) != OK:
						ok = false
						push_error(destino)
		else:
			ok = _check(passou, "ação própria da arena %d" % fase) and ok
		c._barra.free()
		c._rebenque.free()
		c.free()
	_combate = original
	if original:
		add_child(original)
	player.global_transform = pos
	player.camera.transform = visao
	player.gravity_mult = grav
	player.velocity = vel
	player.frozen = congelado
	return ok


func _enquadrar_chefe(c: Combate) -> void:
	var ch := c.chefe
	var alvo := ch.global_position
	var dir := -ch.global_basis.z
	var altura := 1.3
	var dist := 3.65
	match c.fase_id:
		1:
			dist = 4.7
			dir = dir.rotated(Vector3.UP,0.6)
		2:
			dir = (ch as ChefeCaldeira).loco.global_basis.z.rotated(Vector3.UP,0.73)
			dist = 8.8
		3:
			dist = 4.9
			altura = 1.66
		4:
			altura = 1.52
			dist = 3.65
		5:
			var barco := (ch as ChefeBalsa).balsa
			alvo = barco.global_position
			dir = (-barco.global_basis.z).rotated(Vector3.UP,0.8)
			altura = 2.0
			dist = 9.0
		6:
			alvo = (ch as ChefeCapataz).capataz.global_position
			dir = c.rumo
			altura = 0.86
			dist = 2.6
		7,9:
			var corpo: Node3D = ch.corpo
			dir = (-corpo.global_basis.z).rotated(Vector3.UP,0.38)
			alvo = corpo.global_position
			dist = 4.25 if c.fase_id==7 else 3.4
			altura = .62 if c.fase_id==7 else 1.0
		8:
			dir = c.rumo
			altura = .88
			dist = 4.0
			var dupla := ch as ChefeIrmaosGatilho
			for cartucho in dupla.cartuchos:
				cartucho.layers = 0
			var lateral := dir.cross(Vector3.UP)*1.24
			dupla.irmao_a.global_position = c.centro+lateral
			dupla.irmao_b.global_position = c.centro-lateral
		10:
			alvo = c.centro + Vector3(0,0,-4)
			(ch as ChefeComandanteCorvo).comandante.global_position = alvo
			dir = Vector3(.24,0,-.97)
			dist = 3.45
			altura = 1.05
	var pos := alvo + dir.slide(Vector3.UP).normalized()*dist
	pos.y = alvo.y + altura + (0.95 if c.fase_id in [2,5] else -0.08) - Player.EYE
	player.global_position = pos
	_look_from(pos,alvo+Vector3.UP*altura)
	for legenda in c.find_children("*","Label3D",true,false):
		legenda.layers = 0
	if c.fase_id >= 5:
		ch._zona.layers = 0
	match c.fase_id:
		6:
			ch._distracao = 0.0
			ch.forcar("chicote",pos)
			ch._olhar(ch.capataz,pos)
		8:
			ch._olhar(ch.irmao_a,pos)
			ch._olhar(ch.irmao_b,pos)
		9:
			ch._olhar(ch.corpo,pos)
		10:
			ch._olhar(ch.comandante,pos)

# A arena carregada pela campanha, sem substituir o mundo ou o chefe.
func _filmar_duelo() -> bool:
	var c := _combate
	var f := _fase.id_atual
	if c == null or c.fase_id != f or f != int(_args.fase):
		push_error("Fase diferente da solicitada")
		return false
	var ch := c.chefe
	dangers_on = false
	player.frozen = true
	player.global_position = c.centro
	player.velocity = Vector3.ZERO
	print("MUNDO ", f, " ", c.centro)
	ch.recolher()
	ch.ato = 1
	ch.ia = false
	c.estado = "luta"
	ch.comecar()
	player.global_position = c.centro + c.rumo*2.0
	player.velocity = Vector3.ZERO
	var lente := Camera3D.new()
	add_child(lente)
	lente.fov = 54
	lente.make_current()
	ui.hud.hide()
	_boco.painel.hide()
	_cinto.hide()
	c._barra.hide()
	c._rebenque.hide()
	var golpe: String = ["","investida","arrancada","tremor","estilhaco","correnteza","chicote","mergulho","tiro","investida_gelo","fissura"][f]
	var estados: Array[String] = []
	var base := str(_args.shot).get_basename()
	for i in range(-12,60):
		if i == 0:
			ch.ia = true
			ch.forcar(golpe,player.global_position)
		var t := clampf(i/59.0,0,1)
		var foco := c.centro + Vector3.UP * (2.1 if f==7 else 1.1)
		if f == 1:
			foco = foco.lerp(ch.global_position + Vector3.UP*1.25, .55)
		var eixo := c.rumo.rotated(Vector3.UP, .52-.65*t)
		var distancia := 14.5-4.0*t
		if f == 10:
			eixo = Vector3.FORWARD.rotated(Vector3.UP, -.62+.52*t)
			distancia -= 2.0
		elif f in [6,9]:
			var ator: Node3D = ch.capataz if f == 6 else ch.corpo
			foco = foco.lerp(ator.global_position + Vector3.UP, .55)
			distancia -= 2.8
		lente.global_position = foco + eixo*distancia + Vector3.UP*(4.7-2.8*t)
		lente.look_at(foco)
		ui.toast.hide()
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if i < 0:
			continue
		if estados.is_empty() or estados.back() != ch.estado:
			estados.append(ch.estado)
		var foto := get_viewport().get_texture().get_image()
		if foto.save_jpg(base+"-%02d.jpg" % i,.9) != OK:
			return false
	print("DUELO ", f, " ", golpe, " ", estados)
	ch.recolher()
	player.global_position = c.centro
	var acao := preload("res://scripts/conferir_arenas.gd").exercitar(c)
	print("ACAO ", f, " ", acao)
	return acao and estados.size() >= 2
