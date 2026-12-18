class_name Combate
extends Node3D
## O combate (Etapa 18, Documento do Jogo §7): o "segundo jogo dentro do jogo",
## que só aparece nas fases com chefão. A arena fica na **última toca** e o
## chefão é o **10º desafio**: ele só sai para a luta quando os 9 desafios
## anteriores foram vencidos; vencê-lo dispara o salto para a fase seguinte.
##
## Decisões do usuário (07/12/2026):
## - o golpe é o **clique esquerdo** ou o **[Q]** (o rebenque do tropeiro);
## - o golpe **sempre tira vida** do chefe; o ponto fraco tira muito mais;
## - o Zé Espora tem 3 ataques: **investida, laço e coice**;
## - vence-se atraindo a investida para um **mourão**: a mula fica tonta e a
##   **fita da sela** fica à mostra. Três fitas rompidas, a sela cai.
##
## Os dados de cada chefe ficam em `data/chefoes.json` (como as fendas, num
## arquivo próprio). O `main.gd` só monta a arena e liga os ganchos.

signal intro_pedida
signal comecou
signal vencido

const ARQUIVO := "res://data/chefoes.json"
## Raio da arena (a clareira em volta da luta).
const RAIO := 15.0
## O centro da arena fica entre a toca e a trilha: a toca atrás, a picada à frente.
const RECUO := 12.0
const TRONCO_DIST := 8.5
## Invulnerabilidade do jogador depois de levar um golpe (pisca).
const INVULN := 2.5
const GOLPE_RECARGA := 0.45
const GOLPE_ALCANCE := 2.4

static var _cache: Dictionary = {}
static var _lido := false

var world: WorldGen
var player: Player
var ui: GameUI
var fase_id := 0
var dados: Dictionary = {}
var chefe: Chefe
var troncos: Array[Node3D] = []
var centro := Vector3.ZERO
var rumo := Vector3.FORWARD

## Ganchos do `main.gd`.
## liberado() -> bool: os desafios anteriores foram vencidos.
var liberado: Callable
## pode() -> bool: o jogo está na tela de jogar (não no diário, na pausa...).
var pode: Callable
## ferir(n, causa) -> bool: tira n corações do jogador (falso se não tirou).
var ferir: Callable

var estado := "guarda"   # guarda, intro, luta, fora, vencido
var vida := 12
var vida_max := 12

var _golpe_cd := 0.0
var _pisca := 0.0
var _lento := 0.0
var _guarda_t := 0.0
var _avisou_guarda := false
var _dicas: Dictionary = {}
var _rebenque: Node3D
## Qual arma está na mão: "rebenque" (padrão), "borduna" (1ª fenda) ou "facao" (5ª fenda).
var arma := "rebenque"
var _sfx: AudioStreamPlayer
var _snd := {}

# A barra do chefe.
const INTERVALO_ATO := 2.0
const DURACAO_FINAL := 0.7
const ESCALA_FINAL := 0.38
const DICAS_ATOS := {
	1: ["Espere a investida junto ao mourão.", "Com a mula tonta, acerte a fita da sela."],
	2: ["Puxe o desvio com a máquina na outra ponta.", "Quando a máquina travar, feche a válvula."],
	3: ["Atraia o soco para o pilar e saia de perto.", "Com o Guardião no chão, procure a runa."],
	4: ["Pule quando o ar estiver leve.", "Acerte o peito do Reflexo no alto."],
	5: ["Saia do círculo da rede ou do redemoinho.", "Espere a âncora prender e feche a válvula."],
	6: ["Agache no círculo quando o vigia vier.", "Deixe o vigia passar e acerte o fecho."],
	7: ["Atraia o mergulho para o cristal.", "Quando o Corvo cair, acerte a válvula."],
	8: ["No reencontro, fique no círculo verde.", "Acerte o cartucho antes que se reagrupem."],
	9: ["Espere junto à pedra e desvie da investida.", "Acerte o cristal no peito do Lobo."],
	10: ["Desvie das faixas e salte o pulso.", "Após o terceiro ataque, acerte o núcleo."],
}
var ato := 1
var intervalo := 0.0
var _faixa: Label
var _indicadores: HBoxContainer
var _relogio_final := 0.0
var _ate_premio := 0.0
var _escala_anterior := 1.0
var _barra: Control
var _barra_vida: ProgressBar
var _fitas_ui: Array[Label] = []
var _ataques_ui: Dictionary = {}


# ---------------------------------------------------------------- dados e lugar

static func _ler() -> void:
	if _lido:
		return
	_lido = true
	if not FileAccess.file_exists(ARQUIVO):
		return
	var f := FileAccess.open(ARQUIVO, FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_cache = d
	else:
		push_warning("Combate: %s não é um dicionário de chefões" % ARQUIVO)


static func dados_de(p_fase: int) -> Dictionary:
	_ler()
	return _cache.get(str(p_fase), {}) as Dictionary


## A fase tem um chefão pronto para lutar?
static func existe(p_fase: int) -> bool:
	var d := dados_de(p_fase)
	return not d.is_empty() and bool(d.get("pronto", false)) and str(d.get("id", "")) in ["ze_espora", "caldeira", "guardiao", "reflexo", "balsa", "capataz", "corvoaco", "irmaos_gatilho", "lobo_cerracao", "comandante_corvo"]


## O centro da arena e o rumo (da toca para a trilha), na última toca.
static func lugar(w: WorldGen) -> Dictionary:
	var n := w.site_points.size()
	if n == 0:
		return {}
	var toca := w.site_points[n - 1]
	var r := w.site_facing[n - 1]
	r.y = 0.0
	r = r.normalized() if r.length() > 0.01 else Vector3.FORWARD
	var c := toca + r * RECUO
	c.y = w.height_at(c.x, c.z)
	return {"pos": c, "rumo": r, "toca": toca}


## Os 3 mourões: um na frente (do lado da trilha) e dois nos flancos.
static func pos_troncos(w: WorldGen) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var l := lugar(w)
	if l.is_empty():
		return out
	var c := l["pos"] as Vector3
	var r := l["rumo"] as Vector3
	for ang in [0.0, deg_to_rad(118.0), deg_to_rad(-118.0)]:
		var d := r.rotated(Vector3.UP, ang)
		var p := c + d * TRONCO_DIST
		p.y = w.height_at(p.x, p.z)
		out.append(p)
	return out


## A clareira da arena (antes de a mata nascer: a vegetação respeita as clareiras).
static func abrir_arena(w: WorldGen) -> void:
	var l := lugar(w)
	if l.is_empty():
		return
	# Na Guartelá a encosta chega a subir mais de 100 m no anel externo.
	if w.forma == "canion":
		w._stamp_clearing(l["pos"] as Vector3, RAIO + 12.0, RAIO + 4.0)
	else:
		w._stamp_clearing(l["pos"] as Vector3, RAIO + 3.0)


# ---------------------------------------------------------------- montagem

func setup(p_world: WorldGen, p_player: Player, p_ui: GameUI, p_fase: int, sounds: Dictionary) -> void:
	world = p_world
	player = p_player
	ui = p_ui
	fase_id = p_fase
	dados = dados_de(p_fase)
	vida_max = int(dados.get("vida", 12))
	vida = vida_max
	var l := lugar(world)
	centro = l["pos"] as Vector3
	rumo = l["rumo"] as Vector3
	global_position = centro
	match str(dados.get("id", "")):
		"caldeira":
			chefe = ChefeCaldeira.new()
		"guardiao":
			chefe = ChefeGuardiao.new()
		"reflexo":
			chefe = ChefeReflexo.new()
		"balsa":
			chefe = ChefeBalsa.new()
		"capataz":
			chefe = ChefeCapataz.new()
		"corvoaco":
			chefe = ChefeCorvoAco.new()
		"irmaos_gatilho":
			chefe = ChefeIrmaosGatilho.new()
		"lobo_cerracao":
			chefe = ChefeLoboCerracao.new()
		"comandante_corvo":
			chefe = ChefeComandanteCorvo.new()
		_:
			chefe = ChefeZeEspora.new()
			# Os mourões são da arena do Zé (é neles que a investida para).
			for p in pos_troncos(world):
				troncos.append(_mourao(p))
	chefe.name = "Chefe"
	chefe.centro = centro
	chefe.rumo = rumo
	chefe.raio = RAIO
	add_child(chefe)
	chefe.global_position = centro
	chefe.build(world, player, dados, sounds)
	chefe.montar_arena(fase_id)
	var arte := preload("res://scripts/visual_arena.gd").new()
	add_child(arte)
	arte.montar(chefe,fase_id)
	chefe.recolher()
	if chefe is ChefeZeEspora:
		for t in troncos:
			(chefe as ChefeZeEspora).troncos.append(t.global_position)
	chefe.acertou.connect(_on_acertou)
	chefe.travou.connect(_on_travou)
	_sfx = AudioStreamPlayer.new()
	_sfx.bus = "Efeitos"
	_sfx.volume_db = -4.0
	add_child(_sfx)
	_snd = {"zunido": _som_zunido(), "ferro": _som_ferro(), "fita": _som_fita(), "tronco": _som_tronco()}
	_build_barra()
	_build_rebenque()


## Um mourão grosso, fincado: é nele que a mula tem de bater.
func _mourao(p: Vector3) -> Node3D:
	var n := StaticBody3D.new()
	n.name = "Mourao"
	add_child(n)
	n.global_position = p
	var madeira := Rig.mat(Color(0.36, 0.25, 0.16), 0.95)
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.26
	cm.bottom_radius = 0.33
	cm.height = 1.9
	cm.radial_segments = 9
	mi.mesh = cm
	mi.material_override = madeira
	mi.position.y = 0.75
	mi.rotation.z = 0.04
	n.add_child(mi)
	# A cabeça lascada e uma volta de corda velha.
	var topo := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.18
	tm.bottom_radius = 0.26
	tm.height = 0.18
	tm.radial_segments = 9
	topo.mesh = tm
	topo.material_override = Rig.mat(Color(0.52, 0.4, 0.27), 0.95)
	topo.position.y = 1.78
	n.add_child(topo)
	var corda := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.29
	tor.outer_radius = 0.34
	tor.rings = 12
	tor.ring_segments = 4
	corda.mesh = tor
	corda.material_override = Rig.mat(Color(0.6, 0.5, 0.32), 0.9)
	corda.position.y = 1.2
	n.add_child(corda)
	var col := CollisionShape3D.new()
	var cs := CylinderShape3D.new()
	cs.radius = 0.32
	cs.height = 1.9
	col.shape = cs
	col.position.y = 0.75
	n.add_child(col)
	return n


func _build_barra() -> void:
	_barra = VBoxContainer.new()
	_barra.anchor_left = 0.5
	_barra.anchor_right = 0.5
	_barra.offset_left = -270
	_barra.offset_right = 270
	_barra.offset_top = 94
	_barra.add_theme_constant_override("separation", 4)
	_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barra.visible = false
	ui.hud.add_child(_barra)
	var nome := ui._label("%s  ·  %s" % [str(dados.get("nome", "Chefe")).to_upper(), str(dados.get("titulo", ""))], 20, GameUI.ACCENT)
	_barra.add_child(nome)
	_faixa = ui._label("", 17, Color("ffe0a0"))
	var faixa_fundo := StyleBoxFlat.new()
	faixa_fundo.bg_color = Color("182522ed")
	faixa_fundo.set_corner_radius_all(5)
	faixa_fundo.set_content_margin_all(5)
	_faixa.add_theme_stylebox_override("normal", faixa_fundo)
	_barra.add_child(_faixa)
	_rotular_ato()
	_barra_vida = ProgressBar.new()
	_barra_vida.custom_minimum_size = Vector2(540, 16)
	_barra_vida.show_percentage = false
	_barra_vida.max_value = vida_max
	_barra_vida.value = vida
	_barra_vida.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.08, 0.05, 0.04, 0.75)
	fundo.border_color = Color(0.85, 0.7, 0.45, 0.8)
	fundo.set_border_width_all(2)
	fundo.set_corner_radius_all(3)
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Color(0.72, 0.13, 0.08)
	cheio.set_corner_radius_all(2)
	_barra_vida.add_theme_stylebox_override("background", fundo)
	_barra_vida.add_theme_stylebox_override("fill", cheio)
	_barra.add_child(_barra_vida)
	# As fitas da sela (o ponto fraco) e a recarga de cada ataque.
	var linha := HBoxContainer.new()
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 14)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_indicadores = linha
	_barra.add_child(linha)
	linha.add_child(ui._label(str(dados.get("ponto_fraco_nome", "Pontos fracos:")), 15, GameUI.INK))
	for k in _total_pontos():
		var f := ui._label("▰", 22, Color(0.85, 0.15, 0.1))
		linha.add_child(f)
		_fitas_ui.append(f)
	var sep := ui._label("   ", 15)
	linha.add_child(sep)
	var ataques := dados.get("ataques", {}) as Dictionary
	for a: String in ataques:
		var caixa := VBoxContainer.new()
		caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caixa.add_theme_constant_override("separation", 1)
		var nl := ui._label(str((ataques.get(a, {}) as Dictionary).get("nome", a)), 14, GameUI.INK)
		caixa.add_child(nl)
		var pb := ProgressBar.new()
		pb.custom_minimum_size = Vector2(96, 6)
		pb.show_percentage = false
		pb.max_value = 1.0
		pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.1, 0.08, 0.06, 0.7)
		var fl := StyleBoxFlat.new()
		fl.bg_color = Color(0.9, 0.7, 0.35)
		pb.add_theme_stylebox_override("background", bg)
		pb.add_theme_stylebox_override("fill", fl)
		caixa.add_child(pb)
		linha.add_child(caixa)
		_ataques_ui[a] = {"nome": nl, "barra": pb, "texto": nl.text}


## O rebenque na mão do jogador (só aparece na luta).
func _build_rebenque() -> void:
	_rebenque = Node3D.new()
	_rebenque.name = "Rebenque"
	_rebenque.position = Vector3(0.3, -0.3, -0.52)
	_rebenque.rotation = Vector3(0.55, 0.0, -0.2)
	_rebenque.visible = false
	player.camera.add_child(_rebenque)
	_montar_arma(arma)


## Troca a arma da mão (o item da fenda). O nó e o balanço do golpe são os mesmos.
func equipar(nome: String) -> void:
	arma = nome
	if _rebenque != null:
		_montar_arma(nome)


func _montar_arma(nome: String) -> void:
	for c in _rebenque.get_children():
		c.queue_free()
	if nome == "borduna":
		_arma_borduna()
		return
	if nome == "facao":
		_arma_facao()
		return
	var cabo := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.018
	cm.bottom_radius = 0.024
	cm.height = 0.42
	cm.radial_segments = 6
	cabo.mesh = cm
	cabo.material_override = Rig.mat(Color(0.3, 0.18, 0.1), 0.8)
	cabo.position.y = 0.12
	_rebenque.add_child(cabo)
	var argola := MeshInstance3D.new()
	var am := TorusMesh.new()
	am.inner_radius = 0.02
	am.outer_radius = 0.032
	argola.mesh = am
	argola.material_override = Rig.mat(Color(0.7, 0.6, 0.4), 0.4)
	argola.position.y = 0.33
	_rebenque.add_child(argola)
	var tala := MeshInstance3D.new()
	var tm := BoxMesh.new()
	tm.size = Vector3(0.035, 0.32, 0.008)
	tala.mesh = tm
	tala.material_override = Rig.mat(Color(0.16, 0.1, 0.06), 0.7)
	tala.position.y = 0.5
	_rebenque.add_child(tala)


## A borduna: um cacete de madeira escura, grosso na ponta, com nós.
func _arma_borduna() -> void:
	var corpo := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.055
	cm.bottom_radius = 0.02
	cm.height = 0.56
	cm.radial_segments = 8
	corpo.mesh = cm
	corpo.material_override = Rig.mat(Color(0.26, 0.15, 0.08), 0.85)
	corpo.position.y = 0.22
	_rebenque.add_child(corpo)
	for k in 3:
		var no := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.02
		sm.height = 0.04
		no.mesh = sm
		no.material_override = Rig.mat(Color(0.2, 0.11, 0.06), 0.9)
		no.position = Vector3(0.05 * (1.0 if k % 2 == 0 else -1.0), 0.32 + k * 0.07, 0.03)
		_rebenque.add_child(no)
	var tira := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.024
	tm.bottom_radius = 0.024
	tm.height = 0.1
	tira.mesh = tm
	tira.material_override = Rig.mat(Color(0.55, 0.4, 0.22), 0.8)
	tira.position.y = 0.02
	_rebenque.add_child(tira)


## O facão: lâmina larga de aço, guarda de latão e cabo de couro.
func _arma_facao() -> void:
	var cabo := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.02
	cm.bottom_radius = 0.022
	cm.height = 0.15
	cm.radial_segments = 6
	cabo.mesh = cm
	cabo.material_override = Rig.mat(Color(0.2, 0.12, 0.07), 0.8)
	cabo.position.y = 0.06
	_rebenque.add_child(cabo)
	var guarda := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(0.1, 0.02, 0.03)
	guarda.mesh = gm
	guarda.material_override = Rig.mat(Color(0.7, 0.55, 0.25), 0.4)
	guarda.position.y = 0.14
	_rebenque.add_child(guarda)
	var lamina := MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.055, 0.46, 0.012)
	lamina.mesh = lm
	lamina.material_override = Rig.mat(Color(0.7, 0.72, 0.76), 0.3)
	lamina.position.y = 0.38
	_rebenque.add_child(lamina)


# ---------------------------------------------------------------- a luta

func em_luta() -> bool:
	return estado == "luta"


## A narração acabou: o Zé sai da guarda.
func comecar() -> void:
	if estado == "vencido":
		return
	estado = "luta"
	chefe.comecar()
	_barra.visible = true
	_rebenque.visible = true
	comecou.emit()


## O golpe do rebenque. Devolve "fita" (no ponto fraco), "golpe" (na mula
## ou no Zé), "nada" (errou) ou "" (fora da luta, ou o braço ainda volta).
func golpear() -> String:
	if not em_luta() or intervalo > 0 or _golpe_cd > 0.0:
		return ""
	_golpe_cd = GOLPE_RECARGA
	_balancar()
	_tocar("zunido")
	var alvo := chefe.alvo_do_golpe(player.global_position, player.forward())
	if alvo != "ponto_fraco" and chefe.golpe_cenario(player.global_position, player.forward()):
		return "cenario"
	if alvo == "":
		return "nada"
	if alvo == "ponto_fraco":
		vida = maxi(vida - int(dados.get("dano_fita", 3)), 0)
		var sobram := chefe.acertar_ponto_fraco()
		_tocar("fita")
		if sobram > 0:
			_dica("ponto_fraco")
		if sobram == 0 or vida <= 0:
			_vencer()
		else:
			_avancar_ato(sobram)
		return "fita"
	# Na segunda metade da campanha a armadura resiste ao golpe final.
	# O corpo ainda pode ser desgastado, mas é preciso aproveitar uma abertura.
	vida = _vida_apos_golpe(vida)
	_tocar("ferro")
	_dica("golpe")
	if vida <= 0:
		_vencer()
	else:
		_avancar_ato(chefe.pontos_restantes())
	return "golpe"


static func ato_por_progresso(hp: int, maximo: int, restantes: int, total: int) -> int:
	var desgaste := float(maximo - hp) / maximo
	var pontos := float(total - restantes) / total
	return clampi(1 + floori(3.0 * maxf(desgaste, pontos)), 1, 3)


func _avancar_ato(restantes: int) -> void:
	var proximo := ato_por_progresso(vida, vida_max, restantes, _total_pontos())
	if proximo <= ato:
		return
	ato = proximo
	chefe.ato = ato
	intervalo = INTERVALO_ATO
	chefe.pausado = true
	_rotular_ato()


func _rotular_ato() -> void:
	var texto := "ATO  %s  /  III" % ["I", "II", "III"][ato - 1]
	if intervalo > 0:
		texto += "    ·    " + str(DICAS_ATOS[fase_id][ato - 2])
	_faixa.text = texto


func _contar_intervalo(delta: float) -> void:
	intervalo = maxf(0, intervalo - delta)
	if intervalo == 0:
		_rotular_ato()
		chefe.pausado = false


func _restaurar_tempo() -> void:
	Engine.time_scale = _escala_anterior
	_relogio_final = 0.0


func _exit_tree() -> void:
	if _relogio_final > 0:
		_restaurar_tempo()


func _vida_apos_golpe(atual: int) -> int:
	var dano := int(dados.get("dano_golpe", 1)) + (1 if arma == "facao" else 0)
	return maxi(atual - dano, 1 if fase_id >= 5 else 0)


func _balancar() -> void:
	var tw := create_tween()
	tw.tween_property(_rebenque, "rotation", Vector3(-1.1, 0.35, 0.5), 0.08)
	tw.tween_property(_rebenque, "rotation", Vector3(0.55, 0.0, -0.2), 0.24).set_trans(Tween.TRANS_SINE)


func _on_acertou(tipo: String, empurrao: Vector3) -> void:
	if estado != "luta" or intervalo > 0:
		return
	if not bool(ferir.call(1, tipo)):
		return
	player.velocity = empurrao
	_pisca = INVULN
	var lento := chefe._ataque(tipo, "lento", 0.0)
	if lento > 0.0:
		_lento = lento
		player.speed_mult = 0.5
	_dica(tipo)


## O chefe travou (a mula no mourão, a locomotiva no para-choque).
func _on_travou(i: int) -> void:
	_tocar("tronco")
	if i >= 0 and i < troncos.size():
		var t := troncos[i]
		var tw := create_tween()
		tw.tween_property(t, "rotation:z", 0.08, 0.06)
		tw.tween_property(t, "rotation:z", -0.05, 0.1)
		tw.tween_property(t, "rotation:z", 0.0, 0.12)
	if player != null:
		player.tremor(0.6, 0.35)
	_dica("travou")


func _vencer() -> void:
	if estado == "vencido":
		return
	estado = "vencido"
	vida = 0
	_barra_vida.value = 0
	_faixa.text = "VITÓRIA"
	_indicadores.hide()
	if not player.reduzir_movimento:
		_escala_anterior = Engine.time_scale
		_relogio_final = DURACAO_FINAL
		Engine.time_scale = _escala_anterior * ESCALA_FINAL
	if chefe.estado != "vencido":
		chefe.derrotar()
	_rebenque.visible = false
	_restaurar_jogador()
	var tw := create_tween()
	tw.tween_interval(1.0)
	tw.tween_property(_barra, "modulate:a", 0.0, 0.8)
	tw.tween_callback(func() -> void: _barra.visible = false)
	_ate_premio = 3.4


func _restaurar_jogador() -> void:
	_lento = 0.0
	_pisca = 0.0
	_coracoes(1.0)


## As linhas do painel de objetivo durante a luta.
func objetivo() -> Array[String]:
	var out: Array[String] = []
	var dica := chefe.dica_arena()
	if not dica.is_empty():
		out.append(dica)
	if fase_id >= 5 and vida == 1 and not chefe.vulneravel():
		out.append("Armadura resistente. Finalize no ponto fraco.")
	for l in dados.get("objetivo", []) as Array:
		if out.size() >= 3 and not dica.is_empty():
			break
		out.append(str(l).replace("{faltam}", str(chefe.pontos_restantes())).replace("{total}", str(_total_pontos())))
	return out


func _total_pontos() -> int:
	return int(dados.get("pontos", dados.get("fitas", 3)))


## O [E] do chefe (a chave de desvio do Caldeira): o texto, ou "".
func foco(cam: Vector3, fwd: Vector3) -> String:
	if not em_luta() or intervalo > 0:
		return ""
	return chefe.foco(cam, fwd)


func interagir() -> void:
	if em_luta() and intervalo <= 0:
		chefe.interagir()


# ---------------------------------------------------------------- quadro a quadro

func _process(delta: float) -> void:
	if chefe == null or player == null:
		return
	_golpe_cd = maxf(_golpe_cd - delta, 0.0)
	var jogando := bool(pode.call()) if pode.is_valid() else true
	if _relogio_final > 0:
		_relogio_final -= delta / ESCALA_FINAL
		if not jogando or _relogio_final <= 0:
			_restaurar_tempo()
	if jogando and intervalo > 0:
		_contar_intervalo(delta)
	chefe.pausado = not jogando or intervalo > 0
	if not jogando:
		return
	if estado == "vencido" and _ate_premio <= 0:
		return
	if _ate_premio > 0:
		_ate_premio = maxf(0, _ate_premio - delta)
		if _ate_premio == 0:
			vencido.emit()
		return
	var pp := player.global_position
	var d := Vector2(pp.x - centro.x, pp.z - centro.z).length()
	match estado:
		"guarda":
			if d < RAIO + 1.0:
				var livre := true
				if liberado.is_valid():
					livre = bool(liberado.call())
				if livre:
					estado = "intro"
					intro_pedida.emit()
				else:
					_guarda(delta)
		"luta":
			_atualizar_barra()
			if d > RAIO + 14.0:
				# Fugiu (ou desmaiou e foi levado para o pouso): o Zé espera.
				estado = "fora"
				_contar_intervalo(INTERVALO_ATO)
				_barra.visible = false
				_rebenque.visible = false
				_restaurar_jogador()
				chefe.ia = false
				chefe.recolher()
				chefe.estado = "rondando"
		"fora":
			if d < RAIO:
				estado = "luta"
				chefe.ia = true
				_barra.visible = true
				_rebenque.visible = true
	_atualizar_jogador(delta)


func _guarda(delta: float) -> void:
	_guarda_t -= delta
	if _guarda_t > 0.0:
		return
	_guarda_t = 7.0
	chefe.dizer_guarda()
	if not _avisou_guarda:
		_avisou_guarda = true
		ui.show_toast("Um cavaleiro numa mula de ferro guarda a última toca.\nEle só sai para a luta depois que você vencer os outros desafios.", 6.0)


func _atualizar_barra() -> void:
	_barra_vida.value = vida
	var n := chefe.pontos_restantes()
	for k in _fitas_ui.size():
		_fitas_ui[k].modulate = Color(1, 1, 1, 1) if k < n else Color(0.35, 0.3, 0.3, 0.5)
	for a: String in _ataques_ui:
		var u := _ataques_ui[a] as Dictionary
		var nl := u["nome"] as Label
		(u["barra"] as ProgressBar).value = chefe.pronto(a)
		if chefe.estado == "aviso" and chefe.ataque == a:
			nl.text = "⚠ " + str(u["texto"]) + "!"
			nl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.2))
		else:
			nl.text = str(u["texto"])
			nl.add_theme_color_override("font_color", GameUI.INK)


func _atualizar_jogador(delta: float) -> void:
	if _lento > 0.0:
		# O main refaz o passo a cada quadro (o veneno da jararaca): o laço
		# reaplica a lentidão depois dele (o Combate é filho, roda depois).
		_lento -= delta
		player.speed_mult = minf(player.speed_mult, 0.5)
	if _pisca > 0.0:
		_pisca -= delta
		# Os corações piscam enquanto o jogador está invulnerável.
		_coracoes(0.65 if player.reduzir_movimento else (0.25 if fmod(_pisca, 0.24) < 0.12 else 1.0))
		if _pisca <= 0.0:
			_coracoes(1.0)


func _coracoes(a: float) -> void:
	if ui != null and ui.hearts.size() > 0:
		var hb := ui.hearts[0].get_parent() as Control
		if hb != null:
			hb.modulate.a = a


## A dica da primeira vez de cada coisa (os textos são do chefe, no JSON).
func _dica(chave: String) -> void:
	if _dicas.has(chave):
		return
	var texto := str((dados.get("dicas", {}) as Dictionary).get(chave, ""))
	if texto == "":
		return
	_dicas[chave] = true
	ui.show_toast(texto, clampf(texto.length() * 0.05, 3.5, 7.0))


# ---------------------------------------------------------------- sons (sintetizados)

func _tocar(k: String) -> void:
	if _snd.has(k):
		_sfx.stream = _snd[k]
		_sfx.play()


## O zunido do rebenque cortando o ar.
static func _som_zunido() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 18
	var n := int(0.22 * Ambience.RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for k in n:
		var u := float(k) / n
		lp += ((rng.randf() * 2.0 - 1.0) - lp) * lerpf(0.05, 0.4, u)
		s[k] = lp * sin(PI * u) * 0.9
	return Ambience._wav(s, false)


## O rebenque batendo no ferro da mula: um tinido curto.
static func _som_ferro() -> AudioStreamWAV:
	var n := int(0.4 * Ambience.RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for k in n:
		var t := float(k) / Ambience.RATE
		var e := exp(-t * 11.0)
		s[k] = (sin(TAU * 740.0 * t) * 0.5 + sin(TAU * 1130.0 * t) * 0.3 + sin(TAU * 1690.0 * t) * 0.2) * e * 0.6
	return Ambience._wav(s, false)


## A fita de couro estourando: um estalo seco.
static func _som_fita() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	var n := int(0.25 * Ambience.RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for k in n:
		var t := float(k) / Ambience.RATE
		s[k] = ((rng.randf() * 2.0 - 1.0) * exp(-t * 60.0) + sin(TAU * 180.0 * t) * exp(-t * 25.0) * 0.6) * 0.85
	return Ambience._wav(s, false)


## A mula batendo no mourão: um baque de madeira.
static func _som_tronco() -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = 51
	var n := int(0.5 * Ambience.RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for k in n:
		var u := float(k) / n
		var t := float(k) / Ambience.RATE
		lp += ((rng.randf() * 2.0 - 1.0) - lp) * 0.06
		s[k] = (sin(TAU * lerpf(110.0, 55.0, u) * t) * 0.9 + lp * 1.2) * pow(1.0 - u, 3.0) * 0.9
	return Ambience._wav(s, false)
