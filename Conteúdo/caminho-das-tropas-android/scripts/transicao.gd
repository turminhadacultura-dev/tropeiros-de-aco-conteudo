class_name Transicao
extends Control
## A tela do salto temporal (roteiro §7.1, Documento do Jogo §5.2): o clarão
## azul/dourado que engole o cenário, a frase curta do Chico e o contador
## temporal girando até travar na próxima época.
##
## A tela é montada por código, como o resto da interface do jogo. Ela não
## sabe nada de fases: quem manda o que aparece é o `main.gd`.

signal terminou

const AZUL := Color(0.30, 0.52, 1.0)
const DOURADO := Color(1.0, 0.78, 0.36)
const ESCURO := Color(0.02, 0.025, 0.05)

## Os tempos da animação (em segundos, do começo do salto).
const T_CLARAO := 1.15   ## o clarão engole o cenário
const T_FRASE := 0.45    ## a frase do Chico entra
const T_GIRO := 1.55     ## o contador começa a girar
const D_GIRO := 1.95     ## quanto tempo o contador gira
const T_TRAVA := 0.40    ## o contador trava no ano
const T_FIM := 4.90      ## e a tela se apaga para o mundo novo nascer

var fundo: ColorRect
var clarao: ColorRect
var frase: Label
var contador: Label
var titulo: Label
var epoca: Label

var _t := 0.0
var _andando := false
var _ano := 1901
var _ano_far := 2281


func _ready() -> void:
	# Atenção: `set_anchors_preset` recalcula os offsets para manter a posição
	# do controle; se for chamado com o controle já na árvore, ele fica com
	# tamanho zero. `set_anchors_and_offsets_preset` põe a âncora E o offset
	# (a tela inteira, sem Discussão).
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	fundo = ColorRect.new()
	fundo.color = Color(ESCURO.r, ESCURO.g, ESCURO.b, 0.0)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)

	clarao = ColorRect.new()
	clarao.color = Color(DOURADO.r, DOURADO.g, DOURADO.b, 0.0)
	clarao.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clarao)

	var caixa := VBoxContainer.new()
	caixa.grow_horizontal = Control.GROW_DIRECTION_BOTH
	caixa.grow_vertical = Control.GROW_DIRECTION_BOTH
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_theme_constant_override("separation", 4)
	add_child(caixa)

	contador = _label("", 96, DOURADO)
	caixa.add_child(contador)
	titulo = _label("", 36, Color(0.96, 0.92, 0.84))
	caixa.add_child(titulo)
	epoca = _label("", 24, Color(0.70, 0.74, 0.84))
	caixa.add_child(epoca)
	caixa.set_anchors_and_offsets_preset(Control.PRESET_CENTER)

	frase = _label("", 30, Color(0.95, 0.90, 0.80))
	frase.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	frase.offset_top = -240.0
	frase.offset_bottom = -110.0
	frase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(frase)


## Começa o salto: a frase do Chico, o ano que o contador precisa travar e a
## era que está esperando do outro lado.
func tocar(frase_texto: String, ano: int, titulo_fase: String, epoca_fase: String) -> void:
	_ano = ano
	_ano_far = ano + 380
	frase.text = frase_texto
	titulo.text = titulo_fase
	epoca.text = epoca_fase
	contador.text = str(_ano_far)
	frase.modulate.a = 0.0
	titulo.modulate.a = 0.0
	epoca.modulate.a = 0.0
	contador.modulate.a = 1.0
	_t = 0.0
	_andando = true
	visible = true


## O ano que o contador travou (o autoteste confere).
func ano_travado() -> int:
	return _ano


## Some a cortina: o clarão e o fundo desvanecem e a era nova aparece.
func desvanecer() -> void:
	if not visible:
		return
	var tw := create_tween()
	tw.tween_property(clarao, "color:a", 0.0, 0.7)
	tw.parallel().tween_property(fundo, "color:a", 0.0, 0.7)
	tw.tween_callback(func() -> void:
		visible = false
		_andando = false
		queue_free())


## Apaga tudo no escuro: a era nova vai nascer recriando a cena, então a
## cortina escurece até o fim (é o que cobre a virada). A cena é recriada
## depois de 0,7 s, então a cortina pode sumir sozinha.
func escurecer() -> void:
	if not visible:
		return
	_andando = false
	var tw := create_tween()
	tw.tween_property(clarao, "color:a", 0.0, 0.6)
	tw.parallel().tween_property(fundo, "color:a", 1.0, 0.6)
	tw.tween_callback(func() -> void: queue_free())


func _process(delta: float) -> void:
	if not _andando:
		return
	_t += delta
	_atualiza_clarão()
	_atualiza_frase()
	_atualiza_contador()
	_atualiza_titulo()
	if _t >= T_FIM:
		_andando = false
		terminou.emit()


## O clarão: dourado no começo, azul por cima, e a tela toda vibrando.
func _atualiza_clarão() -> void:
	var a := 0.0
	var mix := 0.0
	if _t < 0.14:
		a = _t / 0.14
		mix = 0.0
	elif _t < T_CLARAO:
		var u := (_t - 0.14) / (T_CLARAO - 0.14)
		# O clarão bate e diminui, como a máquina engasgando.
		a = lerpf(0.95, 0.30, u) + sin(_t * 34.0) * 0.12 * (1.0 - u)
		mix = clampf(u * 1.6, 0.0, 1.0)
	else:
		var v := clampf((_t - T_CLARAO) / 0.6, 0.0, 1.0)
		a = lerpf(0.30, 0.10, v)
		mix = 1.0
	var cor := DOURADO.lerp(AZUL, mix)
	cor.a = clampf(a, 0.0, 1.0)
	clarao.color = cor
	fundo.color = Color(ESCURO.r, ESCURO.g, ESCURO.b, clampf(_t / 1.2, 0.0, 1.0) * 0.94)
	# A tela vibra no começo do pulso (com a câmera, que é quem treme no 3D).
	if _t < T_CLARAO:
		position = Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0)) * (1.0 - _t / T_CLARAO)
	else:
		position = Vector2.ZERO


## A frase do Chico entra devagar e fica.
func _atualiza_frase() -> void:
	if _t < T_FRASE:
		return
	frase.modulate.a = clampf((_t - T_FRASE) / 0.5, 0.0, 1.0)


## O contador: começa longe, chega perto e trava no ano da era nova.
func _atualiza_contador() -> void:
	if _t < T_GIRO:
		return
	var u := clampf((_t - T_GIRO) / D_GIRO, 0.0, 1.0)
	var suave := 1.0 - pow(1.0 - u, 3.0)
	var val := lerpf(float(_ano_far), float(_ano), suave)
	# O tremor do contador diminui conforme ele trava.
	var tremor := (1.0 - u) * 45.0
	contador.text = str(int(round(val + randf_range(-tremor, tremor))))
	if u >= 1.0:
		contador.text = str(_ano)


## O título da era nova aparece quando o contador trava.
func _atualiza_titulo() -> void:
	var trava := T_GIRO + D_GIRO
	if _t < trava:
		return
	var a := clampf((_t - trava) / T_TRAVA, 0.0, 1.0)
	titulo.modulate.a = a
	epoca.modulate.a = a
	# No instante da trava o contador acende.
	var desde := _t - trava
	contador.modulate = Color(1.0, 0.95, 0.80, 1.0) if desde < 0.25 else Color(1, 1, 1, 1)


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
