extends Control
## Ilustrações vetoriais em uma prancheta de 48 × 48.
var item: String
const MEL := Color("f2ba69")
const COURO := Color("b66746")
const LINHO := Color("fbe6bc")
const SOMBRA := Color("192c2a")
const AZUL := Color("8ddad2")

func _init(id: String) -> void:
	item = id
	mouse_filter = MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(48, 48)
	size_flags_vertical = SIZE_SHRINK_CENTER

func _forma(pontos: Array, cor: Color) -> void:
	var vertices := PackedVector2Array()
	for i in range(0, pontos.size(), 2):
		vertices.append(Vector2(pontos[i], pontos[i+1]))
	draw_colored_polygon(vertices, cor)

func _traco(x: float, y: float, u: float, v: float, cor: Color, largura := 2.0) -> void:
	draw_line(Vector2(x,y), Vector2(u,v), cor, largura, true)

func _draw() -> void:
	draw_circle(Vector2(24,24), 23, SOMBRA, true, -1, true)
	match item:
		"cantil", "degelo", "couro":
			draw_arc(Vector2(24,21), 15, PI, TAU, 24, MEL, 2, true)
			draw_rect(Rect2(20,9,8,10), COURO)
			draw_circle(Vector2(24,28), 12, MEL)
			draw_circle(Vector2(24,28), 9, AZUL)
			_traco(16,31,31,24, SOMBRA, 3)
			_traco(20,10,28,10, LINHO, 3)
		"charque", "curado":
			_forma([7,29,14,15,33,11,40,24,32,35,14,37], COURO)
			_forma([7,29,14,32,34,29,40,24,32,35,14,37], MEL)
			for j in 3:
				_traco(14+j*7,25-j,19+j*7,17-j, LINHO)
		"rapadura", "fazenda":
			_forma([8,20,28,12,40,18,20,27], MEL)
			_forma([8,20,20,27,40,18,40,29,20,38,8,31], COURO)
			_traco(20,27,20,38, SOMBRA)
			_traco(18,16,30,23, LINHO, 3)
			_traco(30,23,30,34, LINHO, 3)
		"pinhao", "assado":
			_forma([9,39,14,21,29,10,37,12,39,20,28,32], COURO if item == "pinhao" else MEL)
			_forma([29,10,37,12,39,20,34,24,26,15], LINHO)
			_traco(15,32,25,19, SOMBRA)
		"inverno":
			_forma([7,31,14,13,24,9,34,13,41,31,24,40], COURO)
			_forma([17,12,24,9,31,12,24,20], SOMBRA)
			for h in [23,28]:
				_traco(11,h,24,h+7, MEL)
				_traco(24,h+7,37,h, MEL)
		"botas", "alpargatas":
			_forma([12,10,28,10,26,26,38,31,39,37,12,37], COURO)
			_traco(12,13,28,13, MEL, 4)
			_traco(12,36,39,36, LINHO, 3)
		"madrinha":
			_forma([13,7,22,16,28,16,35,7,34,23,29,38,19,38,14,23], MEL)
			_traco(18,32,30,32, COURO, 4)
			for x in [19,29]:
				draw_circle(Vector2(x,23), 2, SOMBRA)
		"facao":
			_forma([17,28,31,10,39,9,36,19,22,32], AZUL)
			_traco(11,39,20,29, COURO, 5)
			_traco(14,25,25,34, MEL, 3)
		"borduna":
			_traco(11,38,31,17, MEL, 5)
			_forma([20,19,28,8,36,9,40,17,29,27], COURO)
			_traco(23,16,32,24, LINHO)
		"ampulheta":
			_forma([13,11,35,11,24,24,35,37,13,37,24,24], MEL)
			for y in [9,39]:
				_traco(10,y,38,y,COURO,4)
		"garra":
			_traco(24,8,24,37,LINHO,4)
			for x in [9,39]:
				_traco(24,37,x,21,MEL,4)
				_traco(x,21,x,14,MEL,3)
		"caco", "pederneira":
			_forma([9,35,19,11,37,7,32,29,20,39],AZUL if item=="caco" else COURO)
			_traco(17,31,28,14,LINHO,3)
		"insignia":
			draw_circle(Vector2(24,24),15,MEL)
			draw_circle(Vector2(24,24),11,COURO)
			_traco(17,23,23,30,LINHO,3)
			_traco(23,30,32,17,LINHO,3)
		"laco", "arreio":
			for r in [11, 15]:
				draw_arc(Vector2(24,21), r, 0, TAU, 40, MEL, 2, true)
			_traco(21,30,34,42, COURO, 4)
		"manta":
			draw_rect(Rect2(9,12,30,23), COURO)
			for y in [16,21,30]:
				_traco(9,y,39,y, MEL)
		"capacete":
			draw_arc(Vector2(24,28), 12, PI, TAU, 20, MEL, 6)
			_traco(6,29,42,29, LINHO, 4)
		"cuia":
			draw_circle(Vector2(22,29), 11, COURO)
			_traco(12,20,32,20, MEL, 4)
			_traco(24,21,35,6, LINHO, 3)
		"sal":
			_forma([16,9,33,9,29,16,39,34,32,39,13,39,9,33,20,16], LINHO)
			_traco(16,16,33,16, COURO, 4)
		"lenha":
			for x in [9,16,23]:
				_traco(x,35,x+13,12, COURO, 6)
			_traco(14,19,32,29, MEL, 3)
		"rebenque":
			draw_arc(Vector2(27,21), 11, PI*.7, PI*2.6, 32, MEL, 3, true)
			_traco(10,39,24,24, COURO, 5)
			_traco(13,31,19,36, LINHO)
