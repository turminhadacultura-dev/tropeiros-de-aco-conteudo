class_name GameUI
extends CanvasLayer
## Toda a interface, montada por código: carregamento, título, HUD com
## bússola, visualizador de obras, caderno de viagem, pausa e final.

signal start_pressed
signal restart_pressed
signal resume_pressed
signal quit_pressed
signal sensitivity_changed(value: float)
signal volume_changed(value: float)
signal journal_pick(index: int)

const INK := Color(0.96, 0.92, 0.84)
const ACCENT := Color(0.95, 0.62, 0.32)

var serif: SystemFont
var root: Control
var loading: Control
var loading_label: Label
var title: Control
var restart_btn: Button
var start_label: Label
var hud: Control
var compass: Compass
var counter: Label
var clock: Label
var prompt: Label
var toast: Label
var viewer: Control
var viewer_tex: TextureRect
var viewer_title: Label
var viewer_text: Label
var viewer_num: Label
var journal: Control
var journal_grid: GridContainer
var pause: Control
var sens_slider: HSlider
var vol_slider: HSlider
var ending: Control

var _toast_tw: Tween


func _ready() -> void:
	layer = 10
	serif = SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Book Antiqua", "Times New Roman", "serif"])
	var theme := Theme.new()
	theme.default_font = serif
	theme.default_font_size = 22
	root = Control.new()
	root.theme = theme
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_build_hud()
	_build_viewer()
	_build_journal()
	_build_pause()
	_build_ending()
	_build_title()
	_build_loading()


# ---------------------------------------------------------------- helpers

func _label(text: String, size: int, color: Color = INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _dim(alpha: float) -> ColorRect:
	var c := ColorRect.new()
	c.color = Color(0.03, 0.025, 0.02, alpha)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	return c


func _button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 52)
	b.add_theme_font_size_override("font_size", 24)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.08, 0.06, 0.85)
	sb.border_color = Color(0.75, 0.6, 0.4, 0.8)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	var sbh := sb.duplicate() as StyleBoxFlat
	sbh.bg_color = Color(0.3, 0.18, 0.1, 0.95)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", sbh)
	b.add_theme_stylebox_override("pressed", sbh)
	b.add_theme_stylebox_override("focus", sbh)
	b.add_theme_color_override("font_color", INK)
	return b


func _full(c: Control) -> Control:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(c)
	c.visible = false
	return c


# ---------------------------------------------------------------- telas

func _build_loading() -> void:
	loading = _full(Control.new())
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.035, 0.03)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	loading.add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 18)
	loading.add_child(box)
	box.add_child(_label("Caminho das Tropas", 54, INK))
	loading_label = _label("", 22, Color(0.8, 0.72, 0.6))
	box.add_child(loading_label)
	loading.visible = true


func set_loading(text: String) -> void:
	loading_label.text = text


func _build_title() -> void:
	title = _full(Control.new())
	var grad := Gradient.new()
	grad.set_color(0, Color(0.03, 0.02, 0.02, 0.85))
	grad.set_color(1, Color(0.03, 0.02, 0.02, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0.75, 0)
	var shade := TextureRect.new()
	shade.texture = gt
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_child(shade)
	var box := VBoxContainer.new()
	box.position = Vector2(110, 190)
	box.add_theme_constant_override("separation", 10)
	title.add_child(box)
	box.add_child(_label("CAMINHO", 96, INK, HORIZONTAL_ALIGNMENT_LEFT))
	box.add_child(_label("DAS TROPAS", 96, ACCENT, HORIZONTAL_ALIGNMENT_LEFT))
	var sub := _label("Uma caminhada pelos Campos Gerais, entre araucárias,\natrás das histórias que os tropeiros deixaram pelo caminho.", 24, Color(0.85, 0.8, 0.7), HORIZONTAL_ALIGNMENT_LEFT)
	box.add_child(sub)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 40)
	box.add_child(sp)
	start_label = _label("Clique para começar", 30, INK, HORIZONTAL_ALIGNMENT_LEFT)
	box.add_child(start_label)
	restart_btn = _button("Recomeçar do início")
	restart_btn.visible = false
	restart_btn.pressed.connect(func() -> void: restart_pressed.emit())
	box.add_child(restart_btn)
	var keys := _label("WASD  andar      Shift  correr      Espaço  pular      E  interagir\nF  lanterna      Tab  caderno de viagem      Esc  pausa", 18, Color(0.75, 0.7, 0.62), HORIZONTAL_ALIGNMENT_LEFT)
	keys.position = Vector2(110, 0)
	keys.anchor_top = 1.0
	keys.anchor_bottom = 1.0
	keys.offset_top = -110
	title.add_child(keys)
	var tw := create_tween().set_loops()
	tw.tween_property(start_label, "modulate:a", 0.35, 1.2)
	tw.tween_property(start_label, "modulate:a", 1.0, 1.2)


func show_title(has_save: bool) -> void:
	loading.visible = false
	title.visible = true
	hud.visible = false
	start_label.text = "Clique para continuar a caminhada" if has_save else "Clique para começar"
	restart_btn.visible = has_save


func _build_hud() -> void:
	hud = _full(Control.new())
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	compass = Compass.new()
	compass.anchor_left = 0.5
	compass.anchor_right = 0.5
	compass.offset_left = -300
	compass.offset_right = 300
	compass.offset_top = 18
	compass.offset_bottom = 70
	hud.add_child(compass)
	counter = _label("", 24, INK, HORIZONTAL_ALIGNMENT_RIGHT)
	counter.anchor_left = 1.0
	counter.anchor_right = 1.0
	counter.offset_left = -360
	counter.offset_right = -30
	counter.offset_top = 26
	hud.add_child(counter)
	clock = _label("", 20, Color(0.85, 0.8, 0.7), HORIZONTAL_ALIGNMENT_LEFT)
	clock.offset_left = 30
	clock.offset_top = 28
	clock.offset_right = 300
	hud.add_child(clock)
	prompt = _label("", 26, INK)
	prompt.anchor_left = 0.5
	prompt.anchor_right = 0.5
	prompt.anchor_top = 1.0
	prompt.anchor_bottom = 1.0
	prompt.offset_left = -400
	prompt.offset_right = 400
	prompt.offset_top = -170
	hud.add_child(prompt)
	toast = _label("", 28, ACCENT)
	toast.anchor_left = 0.5
	toast.anchor_right = 0.5
	toast.anchor_top = 0.25
	toast.offset_left = -500
	toast.offset_right = 500
	toast.modulate.a = 0.0
	toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(toast)
	var dot := ColorRect.new()
	dot.color = Color(1, 1, 1, 0.5)
	dot.size = Vector2(4, 4)
	dot.anchor_left = 0.5
	dot.anchor_top = 0.5
	dot.anchor_right = 0.5
	dot.anchor_bottom = 0.5
	dot.offset_left = -2
	dot.offset_top = -2
	dot.offset_right = 2
	dot.offset_bottom = 2
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(dot)


func show_toast(text: String, seconds: float = 4.0) -> void:
	toast.text = text
	if _toast_tw:
		_toast_tw.kill()
	_toast_tw = create_tween()
	_toast_tw.tween_property(toast, "modulate:a", 1.0, 0.6)
	_toast_tw.tween_interval(seconds)
	_toast_tw.tween_property(toast, "modulate:a", 0.0, 1.2)


func _build_viewer() -> void:
	viewer = _full(Control.new())
	viewer.add_child(_dim(0.88))
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 80
	box.offset_right = -80
	box.offset_top = 40
	box.offset_bottom = -30
	box.add_theme_constant_override("separation", 10)
	viewer.add_child(box)
	viewer_num = _label("", 18, Color(0.75, 0.65, 0.5))
	box.add_child(viewer_num)
	viewer_tex = TextureRect.new()
	viewer_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	viewer_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	viewer_tex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(viewer_tex)
	viewer_title = _label("", 40, ACCENT)
	box.add_child(viewer_title)
	viewer_text = _label("", 22, INK)
	viewer_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	viewer_text.custom_minimum_size = Vector2(0, 60)
	box.add_child(viewer_text)
	box.add_child(_label("[E] ou [Esc] para voltar", 17, Color(0.7, 0.65, 0.55)))


func open_viewer(index: int, total: int, data: Dictionary, tex: Texture2D) -> void:
	viewer_num.text = "Obra %d de %d" % [index + 1, total]
	viewer_tex.texture = tex
	viewer_title.text = str(data.get("titulo", ""))
	viewer_text.text = str(data.get("texto", ""))
	viewer.visible = true
	viewer.modulate.a = 0.0
	create_tween().tween_property(viewer, "modulate:a", 1.0, 0.5)


func _build_journal() -> void:
	journal = _full(Control.new())
	journal.add_child(_dim(0.9))
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 22)
	journal.add_child(box)
	box.add_child(_label("Caderno de Viagem", 46, ACCENT))
	journal_grid = GridContainer.new()
	journal_grid.columns = 5
	journal_grid.add_theme_constant_override("h_separation", 16)
	journal_grid.add_theme_constant_override("v_separation", 16)
	box.add_child(journal_grid)
	box.add_child(_label("Clique numa obra para vê-la de novo.   [Tab] ou [Esc] para fechar", 17, Color(0.7, 0.65, 0.55)))


func fill_journal(obras: Array, textures: Array, collected: Array[bool]) -> void:
	for c in journal_grid.get_children():
		c.queue_free()
	for i in obras.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(230, 190)
		b.clip_text = true
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.12, 0.09, 0.07, 0.9)
		sb.border_color = Color(0.6, 0.45, 0.3, 0.7)
		sb.set_border_width_all(2)
		b.add_theme_stylebox_override("normal", sb)
		var sbh := sb.duplicate() as StyleBoxFlat
		sbh.border_color = ACCENT
		b.add_theme_stylebox_override("hover", sbh)
		b.add_theme_stylebox_override("focus", sbh)
		b.add_theme_stylebox_override("disabled", sb)
		if collected[i]:
			b.icon = textures[i]
			b.expand_icon = true
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			b.text = str((obras[i] as Dictionary).get("titulo", ""))
			b.add_theme_font_size_override("font_size", 16)
			var idx := i
			b.pressed.connect(func() -> void: journal_pick.emit(idx))
		else:
			b.text = "%d\n?" % (i + 1)
			b.add_theme_font_size_override("font_size", 34)
			b.add_theme_color_override("font_disabled_color", Color(0.5, 0.42, 0.34))
			b.disabled = true
		journal_grid.add_child(b)


func _build_pause() -> void:
	pause = _full(Control.new())
	pause.add_child(_dim(0.7))
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 16)
	pause.add_child(box)
	box.add_child(_label("Pausa", 52, ACCENT))
	var cont := _button("Continuar")
	cont.pressed.connect(func() -> void: resume_pressed.emit())
	box.add_child(cont)
	box.add_child(_label("Sensibilidade do mouse", 18))
	sens_slider = HSlider.new()
	sens_slider.min_value = 0.0005
	sens_slider.max_value = 0.006
	sens_slider.step = 0.0001
	sens_slider.value = 0.0022
	sens_slider.value_changed.connect(func(v: float) -> void: sensitivity_changed.emit(v))
	box.add_child(sens_slider)
	box.add_child(_label("Volume", 18))
	vol_slider = HSlider.new()
	vol_slider.min_value = 0.0
	vol_slider.max_value = 1.0
	vol_slider.step = 0.01
	vol_slider.value = 0.8
	vol_slider.value_changed.connect(func(v: float) -> void: volume_changed.emit(v))
	box.add_child(vol_slider)
	var quit := _button("Salvar e sair")
	quit.pressed.connect(func() -> void: quit_pressed.emit())
	box.add_child(quit)


func _build_ending() -> void:
	ending = _full(Control.new())
	ending.add_child(_dim(0.75))
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 20)
	ending.add_child(box)
	box.add_child(_label("Fim da jornada", 60, ACCENT))
	var t := _label("Você reencontrou todas as histórias do Caminho das Tropas.\nO fogo segue aceso nos pousos. O caminho continua aberto.", 26)
	box.add_child(t)
	box.add_child(_label("[E] para continuar explorando", 18, Color(0.7, 0.65, 0.55)))
