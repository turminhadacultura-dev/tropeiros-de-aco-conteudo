class_name Compass
extends Control
## Bússola horizontal no topo da tela. Em cima dela vai o destino e a
## distância em léguas (a leitura que o tropeiro faz do caminho); a tira de
## pontos cardeais fica embaixo, como o instrumento. Quando há um acampamento
## por perto, um losango (impreciso de longe) mostra a direção dele.

var heading := 0.0          # radianos; 0 = norte (-Z)
var target_bearing := 0.0
var has_target := false
var target_alpha := 1.0
var span := deg_to_rad(150.0)
var font: Font
## "Jaguariaíva — 9 léguas": o destino que a bússola aponta.
var destino := ""

const LABELS := {0: "N", 45: "NE", 90: "L", 135: "SE", 180: "S", 225: "SO", 270: "O", 315: "NO"}


func _ready() -> void:
	custom_minimum_size = Vector2(560, 76)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _x_for(angle: float) -> float:
	var diff := wrapf(angle - heading, -PI, PI)
	return size.x * 0.5 + diff / (span * 0.5) * size.x * 0.5


func _draw() -> void:
	var f := font if font else get_theme_default_font()
	var w := size.x
	# O destino: a leitura que o tropeiro faz da bússola.
	if destino != "":
		var ds := f.get_string_size(destino, HORIZONTAL_ALIGNMENT_CENTER, -1, 22)
		var dx := w * 0.5 - ds.x * 0.5
		draw_string(f, Vector2(dx + 2, 26), destino, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0, 0, 0, 0.6))
		draw_string(f, Vector2(dx, 24), destino, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.95, 0.72, 0.38, 0.95))
	var cy := size.y * 0.5 + 10.0
	# Fundo em degradê nas pontas.
	var bg := Color(0.05, 0.04, 0.03, 0.45)
	draw_rect(Rect2(w * 0.1, cy - 13, w * 0.8, 26), bg)
	draw_rect(Rect2(0, cy - 13, w * 0.1, 26), Color(bg, bg.a * 0.5))
	draw_rect(Rect2(w * 0.9, cy - 13, w * 0.1, 26), Color(bg, bg.a * 0.5))
	for deg in range(0, 360, 15):
		var ang := deg_to_rad(float(deg))
		var x := _x_for(ang)
		if x < 4 or x > w - 4:
			continue
		var fade := 1.0 - absf(x - w * 0.5) / (w * 0.5)
		var col := Color(0.96, 0.9, 0.78, 0.3 + 0.7 * fade)
		if LABELS.has(deg):
			var txt: String = LABELS[deg]
			var fs := 20 if txt.length() == 1 else 15
			var ts := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_CENTER, -1, fs)
			var c := col if deg != 0 else Color(0.95, 0.55, 0.3, col.a)
			draw_string(f, Vector2(x - ts.x * 0.5, cy + fs * 0.35), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
		else:
			draw_line(Vector2(x, cy - 5), Vector2(x, cy + 5), col, 1.5)
	# Marcador central.
	draw_line(Vector2(w * 0.5, cy - 18), Vector2(w * 0.5, cy - 12), Color(1, 1, 1, 0.9), 2.0)
	if has_target:
		var x := clampf(_x_for(target_bearing), 10.0, w - 10.0)
		var c := Color(1.0, 0.72, 0.3, 0.95 * target_alpha)
		var pts := PackedVector2Array([Vector2(x, cy + 14), Vector2(x + 6, cy + 20), Vector2(x, cy + 26), Vector2(x - 6, cy + 20)])
		draw_colored_polygon(pts, c)
