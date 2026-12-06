class_name Rancho
extends Node3D
## Pouso de tropeiros na beira do Caminho de Viamão: casinha de pau a pique
## (barro sobre trama de madeira) com telhado de sapé, um rancho aberto para
## as cargas, palanque de amarrar e a placa com o nome do pouso.
## O -Z local aponta para a trilha. O terreiro (origem) fica livre: é ali que
## as tropas acendem o fogo e amarram as mulas quando pousam.

const BARRO := Color(0.56, 0.38, 0.24)
const BARRO_ESCURO := Color(0.42, 0.28, 0.18)
const MADEIRA := Color(0.36, 0.25, 0.16)
const SAPE := Color(0.74, 0.62, 0.36)
const SAPE_ESCURO := Color(0.58, 0.47, 0.26)

var nome := ""
var _body: StaticBody3D


func build(p_nome: String, seed_value: int) -> void:
	nome = p_nome
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	_body = StaticBody3D.new()
	add_child(_body)
	var b := MeshBuf.new()
	_casa(b, Vector3(rng.randf_range(-2.0, 2.0), 0, 9.0), rng.randf_range(-0.15, 0.15))
	_galpao(b, Vector3(-10.0, 0, 3.5), rng.randf_range(-0.3, 0.3))
	_palanque(b, Vector3(9.5, 0, 1.0))
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	add_child(mi)
	_placa(Vector3(5.5, 0, -10.5))
	_cerca(Vector3(-8.0, 0, 11.0), 0.35)
	_bandeirolas(Vector3(6.5, 0, 6.0))
	_rede(Vector3(-4.5, 0, 6.5), 0.3)
	# Luz da porta (lamparina lá dentro), só aparece à noite e de perto.
	var lamp := OmniLight3D.new()
	lamp.name = "Lamparina"
	lamp.light_color = Color(1.0, 0.6, 0.3)
	lamp.light_energy = 0.0
	lamp.omni_range = 6.0
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 70.0
	lamp.distance_fade_length = 20.0
	lamp.position = Vector3(0, 1.4, 8.0)
	add_child(lamp)


## A lamparina acende quando escurece.
func set_night(night: float) -> void:
	var lamp := get_node_or_null("Lamparina") as OmniLight3D
	if lamp:
		lamp.light_energy = clampf((night - 0.4) * 2.0, 0.0, 1.0) * 1.2


## Usa o modelo do Blender (art/modelos/cenario/<nome>) no lugar da peça feita
## por código, se ele existir. Devolve false quando ainda não existe.
func _modelo(nome: String, c: Vector3, yaw: float) -> bool:
	var m := Modelos.criar("cenario/" + nome, true)
	if m == null:
		return false
	m.position = c
	m.rotation.y = yaw
	add_child(m)
	return true


func _box(b: MeshBuf, c: Vector3, half: Vector3, col: Color, basis: Basis = Basis(), solid: bool = false) -> void:
	Props.box(b, c, half, col, basis)
	if solid:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = half * 2.0
		cs.shape = bs
		cs.transform = Transform3D(basis, c)
		_body.add_child(cs)


## Casinha de pau a pique: 5 × 3,6 m, paredes de barro com esteios aparentes,
## porta e janela escuras, telhado de duas águas de sapé com beiral largo.
func _casa(b: MeshBuf, c: Vector3, yaw: float) -> void:
	if _modelo("rancho_casa", c, yaw):
		return
	var rot := Basis(Vector3.UP, yaw)
	var w := 2.5
	var d := 1.8
	var h := 2.1
	# Paredes (frente com vão de porta).
	_box(b, c + rot * Vector3(0, h * 0.5, d), Vector3(w, h * 0.5, 0.1), BARRO, rot, true)
	_box(b, c + rot * Vector3(-w, h * 0.5, 0), Vector3(0.1, h * 0.5, d), BARRO_ESCURO, rot, true)
	_box(b, c + rot * Vector3(w, h * 0.5, 0), Vector3(0.1, h * 0.5, d), BARRO_ESCURO, rot, true)
	_box(b, c + rot * Vector3(-1.45, h * 0.5, -d), Vector3(1.05, h * 0.5, 0.1), BARRO, rot, true)
	_box(b, c + rot * Vector3(1.75, h * 0.5, -d), Vector3(0.75, h * 0.5, 0.1), BARRO, rot, true)
	_box(b, c + rot * Vector3(0.15, h - 0.2, -d), Vector3(0.55, 0.2, 0.1), BARRO, rot)
	# Porta aberta (escuro de dentro) e janela de tramela.
	_box(b, c + rot * Vector3(0.15, 0.95, -d + 0.04), Vector3(0.52, 0.95, 0.04), Color(0.07, 0.05, 0.04), rot)
	_box(b, c + rot * Vector3(-1.5, 1.25, -d - 0.02), Vector3(0.38, 0.3, 0.05), Color(0.1, 0.07, 0.05), rot)
	# Barro descascado mostrando a trama (faixas).
	for k in 4:
		var x := -2.0 + k * 1.3
		_box(b, c + rot * Vector3(x, 0.55 + (k % 2) * 0.6, -d - 0.06), Vector3(0.22, 0.05, 0.02), MADEIRA, rot)
	# Esteios nos cantos.
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box(b, c + rot * Vector3(w * sx, h * 0.5 + 0.1, d * sz), Vector3(0.12, h * 0.5 + 0.12, 0.12), MADEIRA, rot)
	# Telhado de sapé: duas águas grossas, beiral passando das paredes.
	var pitch := 0.62
	var half_span := d + 0.9
	var slab := half_span / cos(pitch)
	for sd in [-1.0, 1.0]:
		var tilt := Basis(Vector3.RIGHT, pitch * sd)
		var mid := Vector3(0, h + sin(pitch) * slab * 0.5 - 0.05, sd * half_span * 0.5)
		_box(b, c + rot * mid, Vector3(w + 0.7, 0.16, slab * 0.5), SAPE if sd < 0 else SAPE_ESCURO, rot * tilt)
		# Franja do beiral.
		var edge := Vector3(0, h - 0.12, sd * (half_span + 0.05))
		_box(b, c + rot * edge, Vector3(w + 0.72, 0.1, 0.12), SAPE_ESCURO, rot)
	_box(b, c + rot * Vector3(0, h + sin(pitch) * slab + 0.02, 0), Vector3(w + 0.75, 0.1, 0.22), SAPE_ESCURO, rot)
	# Empenas de barro (triângulo aproximado por degraus).
	for sx in [-1.0, 1.0]:
		for k in 3:
			var ky := h + 0.25 + k * 0.38
			var kd := d * (1.0 - (k + 1) / 3.6)
			_box(b, c + rot * Vector3(w * sx, ky, 0), Vector3(0.09, 0.19, kd), BARRO_ESCURO, rot)


## Rancho aberto: esteios e cobertura de sapé, cangalhas e bruacas debaixo.
func _galpao(b: MeshBuf, c: Vector3, yaw: float) -> void:
	if _modelo("rancho_galpao", c, yaw):
		return
	var rot := Basis(Vector3.UP, yaw)
	var w := 2.4
	var d := 2.0
	var h := 2.0
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box(b, c + rot * Vector3(w * sx, h * 0.5, d * sz), Vector3(0.1, h * 0.5, 0.1), MADEIRA, rot, true)
	_box(b, c + rot * Vector3(0, h + 0.85, 0), Vector3(0.1, 0.85, 0.1), MADEIRA, rot)
	var pitch := 0.7
	var half_span := d + 0.6
	var slab := half_span / cos(pitch)
	for sd in [-1.0, 1.0]:
		var tilt := Basis(Vector3.RIGHT, pitch * sd)
		var mid := Vector3(0, h + sin(pitch) * slab * 0.5, sd * half_span * 0.5)
		_box(b, c + rot * mid, Vector3(w + 0.5, 0.14, slab * 0.5), SAPE, rot * tilt)
	# Cargas: bruacas de couro e cangalhas.
	for k in 4:
		var p := Vector3(-1.4 + k * 0.95, 0.28, 0.6 * (1 if k % 2 == 0 else -1))
		_box(b, c + rot * p, Vector3(0.38, 0.28, 0.26), Color(0.4, 0.27, 0.16).darkened(0.1 * (k % 3)), rot * Basis(Vector3.UP, k * 0.4))
	_box(b, c + rot * Vector3(0.5, 0.75, -0.9), Vector3(0.45, 0.06, 0.3), MADEIRA, rot)


## Palanque: dois mourões e uma travessa para amarrar os animais.
func _palanque(b: MeshBuf, c: Vector3) -> void:
	if _modelo("rancho_palanque", c, 0.0):
		return
	for dz in [-2.2, 2.2]:
		_box(b, c + Vector3(0, 0.6, dz), Vector3(0.1, 0.7, 0.1), MADEIRA, Basis(), true)
	_box(b, c + Vector3(0, 1.1, 0), Vector3(0.06, 0.06, 2.35), MADEIRA)
	_box(b, c + Vector3(0.6, 0.2, 0.8), Vector3(0.35, 0.2, 0.35), Color(0.3, 0.3, 0.28))


## Cerca de mourões tortos e varas: fecha o fundo do terreiro.
func _cerca(pos: Vector3, yaw: float) -> void:
	var m := Modelos.criar("cenario/cerca")
	if m == null:
		return
	m.position = pos
	m.rotation.y = yaw
	add_child(m)


## Cordão de bandeirolas vermelhas entre dois mourões: a festa do pouso.
func _bandeirolas(pos: Vector3) -> void:
	var m := Modelos.criar("cenario/bandeirolas")
	if m == null:
		return
	m.position = pos
	m.rotation.y = 0.0
	add_child(m)


## Rede esticada entre dois paus, com cobertor: onde o tropeiro dorme.
func _rede(pos: Vector3, yaw: float) -> void:
	var m := Modelos.criar("cenario/toca_rede")
	if m == null:
		return
	m.position = pos
	m.rotation.y = yaw
	add_child(m)


func _placa(pos: Vector3) -> void:
	# Modelo do Blender (art/modelos/cenario/placa_rancho), se existir; senão, por código.
	var mi: Node3D = Modelos.criar("cenario/placa_rancho")
	if mi == null:
		var b := MeshBuf.new()
		Props.box(b, Vector3(0, 0.9, 0), Vector3(0.07, 0.95, 0.07), MADEIRA)
		Props.box(b, Vector3(0, 1.65, 0), Vector3(1.05, 0.3, 0.04), Color(0.45, 0.33, 0.2))
		var m := MeshInstance3D.new()
		m.mesh = b.to_mesh(Props.vc_mat())
		mi = m
	mi.position = pos
	add_child(mi)
	for sd in [1.0, -1.0]:
		var l := Label3D.new()
		l.text = nome
		l.font_size = 46
		l.pixel_size = 0.0045
		l.outline_size = 0
		l.modulate = Color(0.12, 0.07, 0.03)
		l.double_sided = false
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.width = 440.0
		l.position = Vector3(0, 1.65, -0.1 * sd)
		l.rotation.y = PI if sd > 0.0 else 0.0
		mi.add_child(l)
