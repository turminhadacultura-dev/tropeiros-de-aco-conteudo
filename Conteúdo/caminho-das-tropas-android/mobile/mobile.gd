extends CanvasLayer
## Camada só da versão Android (autoload "Mobile").
##
## Não altera nenhum script do jogo: os botões de toque apertam as mesmas ações
## do teclado (move_forward, jump, interact...) e o arrasto do dedo gira o
## jogador do mesmo jeito que o mouse gira no PC. Também baixa a qualidade
## gráfica no celular.
##
## No PC dá para testar com:  godot --path . -- --touch
## (o mouse vira toque; acrescente --mobile-quality para ver os gráficos do celular
## e --touch-preview com --shot=... para fotografar os controles).

const LOOK_SENS := 0.0055
const STICK_RADIUS := 120.0
const BTN := 128.0
const MARGIN := 36.0

## Ações que o jogo cria em main.gd _setup_input. Se aparecer uma nova lá,
## mobile/sincronizar.py avisa, e ela precisa de um botão aqui.
const KNOWN_ACTIONS := [
	"move_forward", "move_back", "move_left", "move_right",
	"jump", "sprint", "interact", "journal", "lantern", "pause", "whistle", "crouch",
	"golpe",
]

var _active := false
var _main: Node
var _root: Control
var _stick_base: Panel
var _stick_knob: Panel
var _stick_touch := -1
var _stick_origin := Vector2.ZERO
var _look_touch := -1
var _sprint_on := false
var _quality_done := false
var _sens_scale := 1.0
## nome -> {"panel": Panel, "action": String, "kind": "tap"|"hold"|"toggle", "play": bool}
var _buttons := {}
var _held := {}  # índice do dedo -> nome do botão


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	_active = OS.has_feature("mobile") or args.has("--touch")
	if not _active:
		set_process(false)
		set_process_input(false)
		return
	if not OS.has_feature("mobile"):
		Input.emulate_touch_from_mouse = true
	_build_ui()


# ================================================================ interface

func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_stick_base = _circle(STICK_RADIUS * 2.0, Color(1, 1, 1, 0.10), Color(1, 1, 1, 0.35))
	_stick_knob = _circle(STICK_RADIUS * 0.85, Color(1, 1, 1, 0.30), Color(1, 1, 1, 0.6))
	_root.add_child(_stick_base)
	_root.add_child(_stick_knob)

	# Embaixo à direita: os que se usam andando.
	_add_button("pular", "Pular", "jump", "hold", true, BTN * 1.15)
	_add_button("acao", "Ação", "interact", "tap", true, BTN * 1.15)
	_add_button("correr", "Correr", "sprint", "toggle", true, BTN * 0.95)
	# O jogo alterna o agachar a cada toque (is_action_just_pressed).
	_add_button("agachar", "Agachar", "crouch", "hold", true, BTN * 0.95)
	# O rebenque [Q]: só aparece durante a luta com um chefão (ver _em_luta).
	_add_button("golpe", "Golpe", "golpe", "tap", true, BTN * 1.15)
	# Em cima à direita: os menos usados.
	_add_button("diario", "Diário", "journal", "tap", true, BTN * 0.8)
	_add_button("lanterna", "Lanterna", "lantern", "tap", true, BTN * 0.8)
	_add_button("assobio", "Assobio", "whistle", "tap", true, BTN * 0.8)
	_add_button("pausa", "| |", "pause", "tap", true, BTN * 0.7)
	# Nos menus (diário, obra, pausa...): voltar ao jogo.
	_add_button("voltar", "Voltar", "pause", "tap", false, BTN * 0.9)
	_layout()
	get_viewport().size_changed.connect(_layout)


func _circle(d: float, fill: Color, border: Color) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(int(d))
	sb.anti_aliasing = true
	p.add_theme_stylebox_override("panel", sb)
	p.size = Vector2(d, d)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.visible = false
	return p


func _add_button(id: String, text: String, action: String, kind: String, play: bool, d: float) -> void:
	var p := _circle(d, Color(0.08, 0.06, 0.04, 0.45), Color(1, 0.92, 0.75, 0.55))
	var l := Label.new()
	l.text = text
	l.set_anchors_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", int(d * 0.2))
	l.add_theme_color_override("font_color", Color(1, 0.96, 0.88))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	_root.add_child(p)
	_buttons[id] = {"panel": p, "action": action, "kind": kind, "play": play}


func _layout() -> void:
	var s := get_viewport().get_visible_rect().size
	var right := s.x - MARGIN
	var bottom := s.y - MARGIN * 1.5
	var top := MARGIN + 92.0  # abaixo da bússola, das páginas e dos corações
	_place("pular", Vector2(right - BTN * 1.15, bottom - BTN * 1.15))
	_place("acao", Vector2(right - BTN * 2.5, bottom - BTN * 1.0))
	_place("correr", Vector2(right - BTN * 1.05, bottom - BTN * 2.5))
	_place("agachar", Vector2(right - BTN * 2.35, bottom - BTN * 2.3))
	_place("golpe", Vector2(right - BTN * 3.75, bottom - BTN * 1.6))
	_place("pausa", Vector2(right - BTN * 0.7, top))
	_place("diario", Vector2(right - BTN * 1.7, top))
	_place("lanterna", Vector2(right - BTN * 2.6, top))
	_place("assobio", Vector2(right - BTN * 3.5, top))
	_place("voltar", Vector2(right - BTN * 0.9, top))


func _place(id: String, pos: Vector2) -> void:
	(_buttons[id]["panel"] as Panel).position = pos


# ================================================================ estado do jogo

func _player() -> Node:
	if _main == null or not is_instance_valid(_main):
		_main = get_tree().current_scene
	if _main == null:
		return null
	var p: Variant = _main.get("player")
	return p if p is Node and is_instance_valid(p) else null


## Está lutando com um chefão? (o botão de golpe só aparece aí)
func _em_luta() -> bool:
	if OS.get_cmdline_user_args().has("--touch-preview"):
		return true  # captura de tela: mostra todos os botões
	if _main == null or not is_instance_valid(_main):
		return false
	var c: Variant = _main.get("_combate")
	return c is Object and is_instance_valid(c) and (c as Object).has_method("em_luta") and bool((c as Object).call("em_luta"))


## 0 = carregando/título (sem controles), 1 = andando, 2 = num menu.
func _mode() -> int:
	var p := _player()
	if p == null:
		return 0
	if bool(p.get("enabled")):
		return 1
	var st: Variant = _main.get("state")
	if st == null or int(st) <= 1:  # State.LOADING, State.TITLE
		return 0
	return 2


func _process(_delta: float) -> void:
	if not _quality_done:
		_apply_quality()
	var mode := _mode()
	if OS.get_cmdline_user_args().has("--touch-preview") and mode != 0:
		mode = 1  # só para captura de tela: mostra os controles de jogo
		_show_stick(Vector2(260, get_viewport().get_visible_rect().size.y - 260))
	if mode != 1:
		_release_all()
	for id: String in _buttons:
		var b: Dictionary = _buttons[id]
		(b["panel"] as Panel).visible = (mode == 1 and b["play"]) or (mode == 2 and not b["play"])
	if mode == 1 and not _em_luta():
		(_buttons["golpe"]["panel"] as Panel).visible = false
	var p := _player()
	if p != null:
		# O dedo gira a câmera; o mouse emulado pelo toque não deve girar junto.
		# O controle de sensibilidade da pausa continua valendo para o dedo.
		var ms: Variant = p.get("mouse_sens")
		if ms != null and float(ms) > 0.0:
			_sens_scale = float(ms) / 0.0022
			p.set("mouse_sens", 0.0)
	if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_tint("correr", _sprint_on)
	_tint("agachar", p != null and bool(p.get("crouching")))
	_tint("lanterna", p != null and p.has_method("lantern_on") and bool(p.call("lantern_on")))


func _tint(id: String, on: bool) -> void:
	var sb := (_buttons[id]["panel"] as Panel).get_theme_stylebox("panel") as StyleBoxFlat
	sb.bg_color = Color(0.85, 0.6, 0.2, 0.55) if on else Color(0.08, 0.06, 0.04, 0.45)


# ================================================================ toque

func _input(event: InputEvent) -> void:
	var mode := _mode()
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			var hit := _button_at(t.position, mode)
			if hit != "":
				_held[t.index] = hit
				_press(hit)
				get_viewport().set_input_as_handled()
			elif mode == 1 and t.position.x < get_viewport().get_visible_rect().size.x * 0.45 and _stick_touch < 0:
				_stick_touch = t.index
				_stick_origin = t.position
				_show_stick(t.position)
				get_viewport().set_input_as_handled()
			elif mode == 1 and _look_touch < 0:
				_look_touch = t.index
		else:
			if _held.has(t.index):
				_release(_held[t.index])
				_held.erase(t.index)
			if t.index == _stick_touch:
				_stick_touch = -1
				_set_move(Vector2.ZERO)
				_stick_base.visible = false
				_stick_knob.visible = false
			if t.index == _look_touch:
				_look_touch = -1
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _stick_touch:
			var v := (d.position - _stick_origin) / STICK_RADIUS
			if v.length() > 1.0:
				v = v.normalized()
			_set_move(v)
			_stick_knob.position = _stick_origin + v * STICK_RADIUS - _stick_knob.size * 0.5
			get_viewport().set_input_as_handled()
		elif d.index == _look_touch and mode == 1:
			_look(d.relative)


func _notification(what: int) -> void:
	# Botão "voltar" do Android: pausa no jogo, fecha os menus.
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and _active:
		_send_event("pause")


func _button_at(pos: Vector2, mode: int) -> String:
	if mode == 0:
		return ""
	for id: String in _buttons:
		var p := _buttons[id]["panel"] as Panel
		if p.visible and pos.distance_to(p.position + p.size * 0.5) <= p.size.x * 0.6:
			return id
	return ""


func _press(id: String) -> void:
	var b: Dictionary = _buttons[id]
	var action: String = b["action"]
	match b["kind"]:
		"tap":
			_send_event(action)
		"hold":
			Input.action_press(action)
		"toggle":
			_sprint_on = not _sprint_on
			if _sprint_on:
				Input.action_press(action)
			else:
				Input.action_release(action)


func _release(id: String) -> void:
	var b: Dictionary = _buttons[id]
	if b["kind"] == "hold":
		Input.action_release(b["action"])


## Manda a ação como evento, para o _input do main.gd enxergar (E, diário, pausa...).
func _send_event(action: String) -> void:
	var down := InputEventAction.new()
	down.action = action
	down.pressed = true
	Input.parse_input_event(down)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event.call_deferred(up)


func _show_stick(at: Vector2) -> void:
	_stick_base.position = at - _stick_base.size * 0.5
	_stick_knob.position = at - _stick_knob.size * 0.5
	_stick_base.visible = true
	_stick_knob.visible = true


func _set_move(v: Vector2) -> void:
	_axis("move_right", maxf(v.x, 0.0))
	_axis("move_left", maxf(-v.x, 0.0))
	_axis("move_back", maxf(v.y, 0.0))
	_axis("move_forward", maxf(-v.y, 0.0))


func _axis(action: String, strength: float) -> void:
	if strength > 0.05:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _look(rel: Vector2) -> void:
	var p := _player() as Node3D
	if p == null:
		return
	p.rotate_y(-rel.x * LOOK_SENS * _sens_scale)
	var head: Variant = p.get("head")
	if head is Node3D:
		var h := head as Node3D
		h.rotation.x = clampf(h.rotation.x - rel.y * LOOK_SENS * _sens_scale, deg_to_rad(-88), deg_to_rad(88))


func _release_all() -> void:
	if _stick_touch >= 0 or _sprint_on:
		_set_move(Vector2.ZERO)
	_stick_touch = -1
	_look_touch = -1
	_stick_base.visible = false
	_stick_knob.visible = false
	if _sprint_on:
		_sprint_on = false
		Input.action_release("sprint")
	for i: int in _held:
		_release(_held[i])
	_held.clear()


# ================================================================ qualidade gráfica

func _apply_quality() -> void:
	if not (OS.has_feature("mobile") or OS.get_cmdline_user_args().has("--mobile-quality")):
		_quality_done = true
		return
	if _main == null or not is_instance_valid(_main):
		_main = get_tree().current_scene
	if _main == null:
		return
	var env: Variant = _main.get("_env")
	if not (env is Environment):
		return  # o mundo ainda está sendo montado
	var e := env as Environment
	e.volumetric_fog_enabled = false  # não existe no renderizador Mobile
	e.ssao_enabled = false
	e.ssil_enabled = false
	e.sdfgi_enabled = false
	e.ssr_enabled = false
	var sun := _main.get_node_or_null("Sun") as DirectionalLight3D
	if sun != null:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
		sun.directional_shadow_max_distance = 90.0
	var vp := get_viewport()
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	vp.scaling_3d_scale = 0.75
	_quality_done = true
