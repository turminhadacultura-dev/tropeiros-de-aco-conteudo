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
signal story_closed
signal reward_closed
signal sort_done
signal voice_toggled(on: bool)
signal ending_closed
signal quality_changed(nivel: String)

const INK := Color(0.96, 0.92, 0.84)
const ACCENT := Color(0.95, 0.62, 0.32)
const PAPER := Color(0.95, 0.9, 0.78)
const PAPER_INK := Color(0.2, 0.13, 0.07)
const PAPER_ACCENT := Color(0.62, 0.25, 0.08)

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
var viewer_cap: Label
var viewer_title: Label
var viewer_text: Label
var viewer_num: Label
var journal: Control
var journal_grid: GridContainer
var pause: Control
var sens_slider: HSlider
var vol_slider: HSlider
var ending: Control
var viewer_page: Label
var journal_badges: Label
var journal_clue: Label
var story: Control
var reward: Control
var sorter: Control
var fade: ColorRect
var objective: PanelContainer
var gaze: GazeRing
var gaze_label: Label
var voice_check: CheckButton
var quality_buttons: Array[Button] = []
var hearts: Array[Label] = []
var hurt_flash: ColorRect
var poison_tint: ColorRect
var eye_label: Label
var journal_caderno: Label

var _toast_tw: Tween
var _story_labels := {}
var _reward_labels := {}
var _cert_labels := {}
var _sort_grid: GridContainer
var _sort_feedback: Label
var _sort_next := 0
var _sort_buttons: Array[Button] = []
var _obj_title: Label
var _obj_lines: Label


## Anel que enche enquanto o jogador observa algo (Sol, Lua, estrelas...).
class GazeRing extends Control:
	var value := 0.0:
		set(v):
			value = v
			queue_redraw()

	func _draw() -> void:
		if value <= 0.0:
			return
		var c := size * 0.5
		draw_arc(c, 26.0, 0.0, TAU, 48, Color(0, 0, 0, 0.35), 6.0, true)
		draw_arc(c, 26.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(value, 0.0, 1.0), 48, Color(1.0, 0.8, 0.4, 0.95), 5.0, true)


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
	_build_story()
	_build_reward()
	_build_sorter()
	_build_title()
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)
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
	var sub := _label("Caminho de Viamão, 1871. O bando do Corvo levou o velho tropeiro Joaquim.\nAs páginas do diário dele estão escondidas nas tocas do bando, no meio da mata.", 24, Color(0.85, 0.8, 0.7), HORIZONTAL_ALIGNMENT_LEFT)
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
	var keys := _label("WASD  andar      Shift  correr      Espaço  pular      C  agachar      E  interagir\nF  lanterna      R  assobiar para a mula      Tab  diário e pista      Esc  pausa      F11  tela cheia", 18, Color(0.75, 0.7, 0.62), HORIZONTAL_ALIGNMENT_LEFT)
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

	objective = PanelContainer.new()
	var osb := StyleBoxFlat.new()
	osb.bg_color = Color(0.06, 0.045, 0.03, 0.55)
	osb.set_corner_radius_all(6)
	osb.set_content_margin_all(14)
	objective.add_theme_stylebox_override("panel", osb)
	objective.position = Vector2(26, 70)
	objective.custom_minimum_size = Vector2(330, 0)
	objective.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ov := VBoxContainer.new()
	ov.add_theme_constant_override("separation", 6)
	objective.add_child(ov)
	_obj_title = _label("", 22, ACCENT, HORIZONTAL_ALIGNMENT_LEFT)
	ov.add_child(_obj_title)
	_obj_lines = _label("", 21, INK, HORIZONTAL_ALIGNMENT_LEFT)
	ov.add_child(_obj_lines)
	objective.visible = false
	hud.add_child(objective)

	# Vida: corações no canto, abaixo do contador.
	var hb := HBoxContainer.new()
	hb.anchor_left = 1.0
	hb.anchor_right = 1.0
	hb.offset_left = -360
	hb.offset_right = -30
	hb.offset_top = 62
	hb.alignment = BoxContainer.ALIGNMENT_END
	hb.add_theme_constant_override("separation", 4)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hb)
	for k in 5:
		var h := _label("♥", 30, Color(0.85, 0.15, 0.12))
		h.add_theme_constant_override("outline_size", 6)
		h.add_theme_color_override("font_outline_color", Color(0.1, 0.03, 0.02, 0.8))
		hb.add_child(h)
		hearts.append(h)
	# Olho do vigia: aparece quando alguém do bando desconfia do jogador.
	eye_label = _label("", 24, Color(1.0, 0.85, 0.3))
	eye_label.anchor_left = 0.5
	eye_label.anchor_right = 0.5
	eye_label.offset_left = -300
	eye_label.offset_right = 300
	eye_label.offset_top = 80
	eye_label.add_theme_constant_override("outline_size", 8)
	eye_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	hud.add_child(eye_label)
	poison_tint = ColorRect.new()
	poison_tint.color = Color(0.25, 0.45, 0.1, 0.0)
	poison_tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	poison_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(poison_tint)
	hud.move_child(poison_tint, 0)
	hurt_flash = ColorRect.new()
	hurt_flash.color = Color(0.75, 0.05, 0.02, 0.0)
	hurt_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	hurt_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(hurt_flash)
	hud.move_child(hurt_flash, 1)

	gaze = GazeRing.new()
	gaze.set_anchors_preset(Control.PRESET_FULL_RECT)
	gaze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(gaze)
	gaze_label = _label("", 22, INK)
	gaze_label.anchor_left = 0.5
	gaze_label.anchor_right = 0.5
	gaze_label.anchor_top = 0.5
	gaze_label.anchor_bottom = 0.5
	gaze_label.offset_left = -400
	gaze_label.offset_right = 400
	gaze_label.offset_top = 40
	gaze_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(gaze_label)


func set_objective(title_text: String, lines: Array[String]) -> void:
	objective.visible = title_text != ""
	_obj_title.text = title_text
	_obj_lines.text = "\n".join(PackedStringArray(lines))


func set_vida(v: int, max_v: int) -> void:
	for k in hearts.size():
		hearts[k].visible = k < max_v
		hearts[k].modulate = Color(1, 1, 1, 1) if k < v else Color(0.35, 0.3, 0.3, 0.55)


func flash_hurt() -> void:
	hurt_flash.color.a = 0.45
	create_tween().tween_property(hurt_flash, "color:a", 0.0, 0.7)


func set_poison(a: float) -> void:
	poison_tint.color.a = a


## Desconfiança do vigia mais atento (0..1).
func set_detect(m: float) -> void:
	if m < 0.08:
		eye_label.text = ""
		return
	eye_label.text = "👁  " + ("Um vigia do Corvo está olhando para cá!" if m > 0.35 else "Cuidado: um vigia por perto...")
	eye_label.modulate = Color(1.0, lerpf(0.9, 0.2, m), lerpf(0.4, 0.1, m), clampf(m * 2.5, 0.3, 1.0))


func set_gaze(label_text: String, progress: float) -> void:
	gaze.value = progress
	gaze_label.text = label_text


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
	# Legenda da pintura: o título da obra e o texto que acompanha a ilustração.
	viewer_cap = _label("", 19, Color(0.82, 0.74, 0.6))
	viewer_cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(viewer_cap)
	viewer_title = _label("", 40, ACCENT)
	box.add_child(viewer_title)
	viewer_text = _label("", 22, INK)
	viewer_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	viewer_text.custom_minimum_size = Vector2(0, 60)
	box.add_child(viewer_text)
	viewer_page = _label("", 21, Color(0.95, 0.82, 0.6))
	viewer_page.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(viewer_page)
	box.add_child(_label("[E] ou [Esc] para voltar", 17, Color(0.7, 0.65, 0.55)))


func open_viewer(index: int, total: int, data: Dictionary, tex: Texture2D, page: Dictionary = {}) -> void:
	viewer_page.text = ""
	if page.has("title"):
		viewer_page.text = "📖  %s\n%s" % [str(page["title"]), str(page.get("text", ""))]
	viewer_num.text = "Página %d de %d" % [index + 1, total]
	viewer_tex.texture = tex
	viewer_tex.visible = tex != null
	viewer_cap.text = str(data.get("legenda", ""))
	viewer_cap.visible = viewer_cap.text != ""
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
	box.add_child(_label("Diário de Joaquim", 46, ACCENT))
	journal_clue = _label("", 22, INK)
	journal_clue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_clue.custom_minimum_size = Vector2(1240, 0)
	box.add_child(journal_clue)
	journal_caderno = _label("", 19, Color(0.82, 0.9, 0.75))
	journal_caderno.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_caderno.custom_minimum_size = Vector2(1240, 0)
	box.add_child(journal_caderno)
	journal_grid = GridContainer.new()
	journal_grid.columns = 5
	journal_grid.add_theme_constant_override("h_separation", 16)
	journal_grid.add_theme_constant_override("v_separation", 16)
	box.add_child(journal_grid)
	journal_badges = _label("", 40)
	box.add_child(journal_badges)
	box.add_child(_label("Clique numa página para lê-la de novo.   [Tab] ou [Esc] para fechar", 17, Color(0.7, 0.65, 0.55)))


func fill_journal(obras: Array, textures: Array, collected: Array[bool], badges: Array[String] = [], clue: String = "", caderno: String = "") -> void:
	journal_clue.text = clue
	journal_clue.visible = clue != ""
	journal_caderno.text = caderno
	journal_caderno.visible = caderno != ""
	var row := PackedStringArray()
	for b in badges:
		row.append(b if b != "" else "○")
	journal_badges.text = "Conquistas   " + "  ".join(row) if not badges.is_empty() else ""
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
			b.icon = textures[i] if i < textures.size() else null
			b.expand_icon = true
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
			b.text = str((obras[i] as Dictionary).get("titulo", ""))
			b.tooltip_text = str((obras[i] as Dictionary).get("legenda", ""))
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
	voice_check = CheckButton.new()
	voice_check.text = "Narração em voz alta"
	voice_check.add_theme_font_size_override("font_size", 20)
	voice_check.add_theme_color_override("font_color", INK)
	voice_check.toggled.connect(func(on: bool) -> void: voice_toggled.emit(on))
	box.add_child(voice_check)
	box.add_child(_label("Qualidade dos gráficos", 18))
	var qrow := HBoxContainer.new()
	qrow.alignment = BoxContainer.ALIGNMENT_CENTER
	qrow.add_theme_constant_override("separation", 8)
	for nivel in ["auto", "baixa", "media", "alta"]:
		var qb := _button(nivel.capitalize())
		qb.custom_minimum_size = Vector2(112, 44)
		qb.add_theme_font_size_override("font_size", 18)
		qb.pressed.connect(func() -> void: quality_changed.emit(nivel))
		qrow.add_child(qb)
		quality_buttons.append(qb)
	box.add_child(qrow)
	var quit := _button("Salvar e sair")
	quit.pressed.connect(func() -> void: quit_pressed.emit())
	box.add_child(quit)


func _build_ending() -> void:
	ending = _full(Control.new())
	ending.add_child(_dim(0.75))
	var box := _paper_panel(ending, 1060)
	box.add_child(_label("F I M   D A   J O R N A D A", 26, PAPER_ACCENT))
	_cert_labels["title"] = _paper_label("", 50, PAPER_INK)
	box.add_child(_cert_labels["title"])
	_cert_labels["msg"] = _paper_label("", 24, PAPER_INK)
	box.add_child(_cert_labels["msg"])
	_cert_labels["badges"] = _paper_label("", 50, PAPER_INK)
	box.add_child(_cert_labels["badges"])
	_cert_labels["date"] = _paper_label("", 20, PAPER_ACCENT)
	box.add_child(_cert_labels["date"])
	var b := _button("Continuar explorando   [E]")
	b.pressed.connect(func() -> void: ending_closed.emit())
	box.add_child(b)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


## Marca no menu de pausa qual perfil de qualidade está em uso.
func set_qualidade(nivel: String) -> void:
	var nomes := PackedStringArray(["auto", "baixa", "media", "alta"])
	for i in quality_buttons.size():
		var b := quality_buttons[i]
		var escolhido := nomes[i] == nivel
		b.text = ("● " if escolhido else "") + nomes[i].capitalize()
		b.modulate = Color(1, 1, 1) if escolhido else Color(0.7, 0.7, 0.7)


func show_certificate(title_text: String, msg: String, badges: Array[String]) -> void:
	(_cert_labels["title"] as Label).text = title_text
	(_cert_labels["msg"] as Label).text = msg
	(_cert_labels["badges"] as Label).text = " ".join(PackedStringArray(badges))
	var d := Time.get_date_dict_from_system()
	(_cert_labels["date"] as Label).text = "Caminho das Tropas  ·  %02d/%02d/%04d" % [d["day"], d["month"], d["year"]]


# ---------------------------------------------------------------- história

func _paper_label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Painel de papel centralizado; devolve a coluna onde vão os textos.
func _paper_panel(parent: Control, width: float) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(width, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.border_color = Color(0.5, 0.33, 0.16)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(34)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 18
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	return box


func _build_story() -> void:
	story = _full(Control.new())
	story.add_child(_dim(0.45))
	var box := _paper_panel(story, 1040)
	_story_labels["num"] = _paper_label("", 20, PAPER_ACCENT)
	_story_labels["title"] = _paper_label("", 46, PAPER_INK)
	_story_labels["text"] = _paper_label("", 25, PAPER_INK)
	_story_labels["ch_title"] = _paper_label("", 30, PAPER_ACCENT)
	_story_labels["ch_text"] = _paper_label("", 25, PAPER_INK)
	for k in ["num", "title", "text"]:
		box.add_child(_story_labels[k])
	var sep := HSeparator.new()
	sep.add_theme_constant_override("separation", 14)
	box.add_child(sep)
	box.add_child(_story_labels["ch_title"])
	box.add_child(_story_labels["ch_text"])
	var b := _button("Vamos lá   [E]")
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void: story_closed.emit())
	box.add_child(b)
	_story_labels["button"] = b
	_story_labels["sep"] = sep


## Painel de papel da história: chegada a um pouso, carta ou página do diário.
func show_story(num_text: String, title_text: String, narration: String, ch_title: String, ch_text: String, button_text: String = "Vamos lá   [E]") -> void:
	(_story_labels["num"] as Label).text = num_text
	(_story_labels["title"] as Label).text = title_text
	(_story_labels["text"] as Label).text = narration
	(_story_labels["ch_title"] as Label).text = ch_title
	(_story_labels["ch_text"] as Label).text = ch_text
	(_story_labels["sep"] as Control).visible = ch_title != ""
	(_story_labels["ch_title"] as Control).visible = ch_title != ""
	(_story_labels["ch_text"] as Control).visible = ch_text != ""
	(_story_labels["button"] as Button).text = button_text
	story.modulate.a = 0.0
	create_tween().tween_property(story, "modulate:a", 1.0, 0.5)


func _build_reward() -> void:
	reward = _full(Control.new())
	reward.add_child(_dim(0.5))
	var box := _paper_panel(reward, 900)
	box.add_child(_paper_label("Conquista", 24, PAPER_ACCENT))
	_reward_labels["icon"] = _paper_label("", 110, PAPER_INK)
	_reward_labels["badge"] = _paper_label("", 42, PAPER_INK)
	_reward_labels["text"] = _paper_label("", 24, PAPER_INK)
	_reward_labels["page_title"] = _paper_label("", 28, PAPER_ACCENT)
	_reward_labels["page_text"] = _paper_label("", 23, PAPER_INK)
	_reward_labels["next"] = _paper_label("", 22, PAPER_ACCENT)
	for k in ["icon", "badge", "text", "page_title", "page_text", "next"]:
		box.add_child(_reward_labels[k])
	var b := _button("Continuar   [E]")
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func() -> void: reward_closed.emit())
	box.add_child(b)


func show_reward(icon: String, badge_title: String, text: String, page: Dictionary, next_text: String) -> void:
	(_reward_labels["icon"] as Label).text = icon
	(_reward_labels["badge"] as Label).text = badge_title
	(_reward_labels["text"] as Label).text = text
	(_reward_labels["page_title"] as Label).text = ("📖  " + str(page["title"])) if page.has("title") else ""
	(_reward_labels["page_text"] as Label).text = str(page.get("text", ""))
	(_reward_labels["next"] as Label).text = next_text
	var icon_l: Label = _reward_labels["icon"]
	icon_l.pivot_offset = icon_l.size * 0.5
	icon_l.scale = Vector2(0.3, 0.3)
	reward.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(reward, "modulate:a", 1.0, 0.4)
	tw.tween_property(icon_l, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# ---------------------------------------------------------------- montando as memórias

func _build_sorter() -> void:
	sorter = _full(Control.new())
	sorter.add_child(_dim(0.92))
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 16)
	sorter.add_child(box)
	box.add_child(_label("Montando as Memórias", 46, ACCENT))
	box.add_child(_label("Clique nas tocas na ordem em que você passou por elas: da primeira até a última.", 22))
	_sort_grid = GridContainer.new()
	_sort_grid.columns = 5
	_sort_grid.add_theme_constant_override("h_separation", 14)
	_sort_grid.add_theme_constant_override("v_separation", 14)
	box.add_child(_sort_grid)
	_sort_feedback = _label("", 26, ACCENT)
	box.add_child(_sort_feedback)


## `textures` e `titles` na ordem certa; os botões aparecem embaralhados.
func open_sorter(textures: Array, titles: Array) -> void:
	for c in _sort_grid.get_children():
		c.queue_free()
	_sort_buttons.clear()
	_sort_next = 0
	_sort_feedback.text = ""
	var order: Array[int] = []
	for i in textures.size():
		order.append(i)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	for i in range(order.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := order[i]
		order[i] = order[j]
		order[j] = tmp
	for i in order:
		var b := Button.new()
		b.custom_minimum_size = Vector2(240, 190)
		b.icon = textures[i]
		b.custom_minimum_size = Vector2(240, 190) if textures[i] != null else Vector2(240, 90)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.text = str(titles[i])
		b.add_theme_font_size_override("font_size", 15)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.12, 0.09, 0.07, 0.95)
		sb.border_color = Color(0.6, 0.45, 0.3, 0.7)
		sb.set_border_width_all(3)
		b.add_theme_stylebox_override("normal", sb)
		var sbh := sb.duplicate() as StyleBoxFlat
		sbh.border_color = ACCENT
		b.add_theme_stylebox_override("hover", sbh)
		b.add_theme_stylebox_override("focus", sbh)
		var sbd := sb.duplicate() as StyleBoxFlat
		sbd.border_color = Color(0.45, 0.8, 0.35)
		sbd.bg_color = Color(0.12, 0.2, 0.08, 0.95)
		b.add_theme_stylebox_override("disabled", sbd)
		var num := _label("", 40, Color(0.7, 1.0, 0.55), HORIZONTAL_ALIGNMENT_LEFT)
		num.position = Vector2(10, 2)
		num.name = "Num"
		b.add_child(num)
		b.set_meta("idx", i)
		b.pressed.connect(sort_pick.bind(b))
		_sort_grid.add_child(b)
		_sort_buttons.append(b)


func sort_pick(b: Button) -> void:
	var i := int(b.get_meta("idx"))
	if i == _sort_next:
		_sort_next += 1
		b.disabled = true
		(b.get_node("Num") as Label).text = str(_sort_next)
		_sort_feedback.text = "Isso! E depois?" if _sort_next < _sort_buttons.size() else "Você refez a viagem inteira!"
		if _sort_next >= _sort_buttons.size():
			sort_done.emit()
	else:
		_sort_feedback.text = "Hmm... essa aconteceu mais tarde. Qual veio antes?"
		var tw := create_tween()
		tw.tween_property(b, "modulate", Color(1.0, 0.45, 0.4), 0.1)
		tw.tween_property(b, "modulate", Color.WHITE, 0.5)


## Para o autoteste: o botão que mostra a imagem `i`.
func sort_button_for(i: int) -> Button:
	for b in _sort_buttons:
		if int(b.get_meta("idx")) == i:
			return b
	return null
