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

## Os pousos da Fase 1 que têm o conjunto todo feito no Blender (casa, galpão, palanque, cerca,
## bandeirolas e rede, na posição montada lá): nome do pouso -> modelo e onde fica a porta
## (o [E] de dormir), no sistema local. Fora da Fase 1 (ou sem o .glb) vale a montagem por código.
const POUSOS_MODELADOS := {
	"Pouso de Ponta Grossa": {"modelo": "pouso_viamao", "porta": Vector3(0.6, 1.2, 4.5)},       # casa de taipa
	"Pouso de Santana do Iapó": {"modelo": "pouso_iapo", "porta": Vector3(-3.6, 1.2, 4.5)},      # madeira + taipa
	"Pouso do Piraí": {"modelo": "pouso_madeira", "porta": Vector3(-1.8, 1.2, 3.9)},             # casa de madeira
	"Pouso de Jaguariaíva": {"modelo": "pouso_mista", "porta": Vector3(0.1, 1.2, 4.3)},          # casa mista
}

## Pousos das Fases 3 a 10 (modelos do GPT, `cenario/pouso_<nome>.glb`): 3 variantes por fase, sorteadas entre as 4 paradas.
## Porta de dormir no sistema local do jogo (o `Modelos.criar` gira o modelo meia volta: (-x, z, y) do Blender).
const POUSOS_FASES := {
	3: [
		{"modelo": "pouso_peabiru_abrigo_laje", "porta": Vector3(0, 1.2, 3.4)},
		{"modelo": "pouso_peabiru_casa_subterranea", "porta": Vector3(0, 1.2, 3.925)},
		{"modelo": "pouso_peabiru_oca_comprida", "porta": Vector3(0, 1.2, 3.4)},
	],
	4: [
		{"modelo": "pouso_furnas_boca_furna", "porta": Vector3(0, 1.2, 4.18)},
		{"modelo": "pouso_furnas_cabana_reflexo", "porta": Vector3(0, 1.2, 3.28)},
		{"modelo": "pouso_furnas_cupula_cristal", "porta": Vector3(0, 1.2, 3.825)},
	],
	5: [
		{"modelo": "pouso_iapo_casa_barqueiro", "porta": Vector3(0, 1.2, 3.18)},
		{"modelo": "pouso_iapo_galpao_balsa", "porta": Vector3(-2, 1.2, 3.98)},
		{"modelo": "pouso_iapo_trapiche_palafita", "porta": Vector3(0, 2.9, 3.559)},
	],
	6: [
		{"modelo": "pouso_capao_capela_taipa", "porta": Vector3(0, 1.2, 3.18)},
		{"modelo": "pouso_capao_casa_agregado", "porta": Vector3(0, 1.2, 3.18)},
		{"modelo": "pouso_capao_paiol", "porta": Vector3(0, 1.9, 3.444)},
	],
	7: [
		{"modelo": "pouso_arenito_abrigo_torre", "porta": Vector3(0, 1.2, 3.625)},
		{"modelo": "pouso_arenito_lapa_acampamento", "porta": Vector3(0, 1.2, 3.4)},
		{"modelo": "pouso_arenito_rancho_encostado", "porta": Vector3(0, 1.2, 3.18)},
	],
	8: [
		{"modelo": "pouso_vila_casa_pasto", "porta": Vector3(0, 1.2, 3.18)},
		{"modelo": "pouso_vila_estalagem_patio", "porta": Vector3(2, 1.2, 3.88)},
		{"modelo": "pouso_vila_sobrado_sacada", "porta": Vector3(0, 1.2, 3.505)},
	],
	9: [
		{"modelo": "pouso_geada_abrigo_serraria", "porta": Vector3(-3, 1.2, 3.98)},
		{"modelo": "pouso_geada_cabana_toras", "porta": Vector3(0, 1.2, 3.18)},
		{"modelo": "pouso_geada_rancho_pinhao", "porta": Vector3(0, 1.2, 3.18)},
	],
	10: [
		{"modelo": "pouso_guartela_abrigo_quatro_eras", "porta": Vector3(0, 1.2, 3.18)},
		{"modelo": "pouso_guartela_gruta_fachada", "porta": Vector3(0, 1.2, 3.93)},
		{"modelo": "pouso_guartela_plataforma_cornija", "porta": Vector3(0, 3.2, 4)},
	],
}

## As estações da Fase 2 que têm o prédio feito no Blender (casa, plataforma, rampas e o que mais houver):
## nome da estação -> modelo, altura do piso da plataforma no modelo, onde fica a porta de dormir (os
## fundos) e, se o modelo traz o quadro de horários e a mesa do mestre, onde ficam (sistema local).
## Sem o .glb vale a montagem por código (`_estacao`). O modelo tem a linha do trilho na origem e entra
## a `LINHA_Z` do terreiro, com o topo do trilho (`TRILHO_MODELO`) na altura do trilho da fase.
const ESTACOES_MODELADAS := {
	"Estação de Ponta Grossa": {"modelo": "estacao_grande", "plataforma": 0.62, "porta": Vector3(0, 1.2, -4.2)},
	"Estação de Castro": {"modelo": "estacao_trilhos", "plataforma": 0.78, "porta": Vector3(0, 1.2, -5.4),
		"quadro": Vector3(1.66, 2.31, -11.14), "quadro_largura": 0.88, "mesa": Vector3(-3.58, 1.41, -12.96)},
	"Estação de Piraí": {"modelo": "estacao_pequena", "plataforma": 0.62, "porta": Vector3(0, 1.2, -6.1)},
	"Estação de Jaguariaíva": {"modelo": "estacao_trilhos", "plataforma": 0.78, "porta": Vector3(0, 1.2, -5.4),
		"quadro": Vector3(1.66, 2.31, -11.14), "quadro_largura": 0.88, "mesa": Vector3(-3.58, 1.41, -12.96)},
}
## Peças dos pousos do GPT que não ganham colisão (começam com um destes nomes).
const SEM_COLISAO := ["apoio", "vidro", "janela", "moldura", "fecho", "porta", "tabuas", "batente", "sacada"]
const LINHA_Z := -17.0
const TRILHO_MODELO := 0.41

var nome := ""
## O modelo do conjunto do pouso (de `POUSOS_MODELADOS`), ou "" para montar por código.
var pouso_modelo := ""
## Porta de dormir do `pouso_modelo` quando ele vem de `POUSOS_FASES` (senão vale `POUSOS_MODELADOS`).
var pouso_porta := Vector3.INF
## Na Fase 2 (Caminho dos Trilhos, 1901) o pouso é uma estação de trem.
var estacao := false
var _body: StaticBody3D
var _quadro: Label3D
## Onde fica a porta de dormir (o [E] do pouso), no sistema local.
var porta_local := Vector3(0, 1.2, 7.2)
## Altura local do piso da plataforma (estação).
var plataforma_topo := 0.0
## Onde fica o relógio de bolso na mesa do mestre de estação (só na estação).
var relogio_local := Vector3.ZERO


func build(p_nome: String, seed_value: int, p_estacao: bool = false, trilho_y: float = 0.0) -> void:
	nome = p_nome
	estacao = p_estacao
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	_body = StaticBody3D.new()
	add_child(_body)
	var b := MeshBuf.new()
	if estacao:
		var em := ESTACOES_MODELADAS.get(nome, {}) as Dictionary
		if em.is_empty() or not _estacao_modelada(b, em, trilho_y):
			_estacao(b, trilho_y)
		_palanque(b, Vector3(9.5, 0, 1.0))
		var me := MeshInstance3D.new()
		me.mesh = b.to_mesh(Props.vc_mat())
		add_child(me)
		_placa(Vector3(7.5, 0, -4.0))
		_cerca(Vector3(-8.0, 0, 11.0), 0.35)
		_enfeites_da_estacao(trilho_y)
		_lamparina()
		return
	if pouso_modelo != "" and _pouso_modelado():
		_placa(Vector3(5.5, 0, -10.5))
		_lamparina()
		return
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
	_lamparina()


## O conjunto do pouso feito no Blender: casa, galpão e palanque são sólidos; a cerca, as
## bandeirolas e a rede só enfeitam. Devolve false se o modelo não existe.
func _pouso_modelado() -> bool:
	var m := Modelos.criar("cenario/" + pouso_modelo)
	if m == null:
		return false
	add_child(m)
	for mi: Node in m.find_children("*", "MeshInstance3D", true, false):
		var n := str(mi.name)
		if pouso_porta != Vector3.INF:
			# Pouso do GPT: tudo é sólido, menos os apoios e os detalhes finos (janela, porta, moldura...).
			if not SEM_COLISAO.any(func(s: String) -> bool: return n.begins_with(s)):
				(mi as MeshInstance3D).create_trimesh_collision()
		elif n.begins_with("casa") or n.begins_with("galpao") or n.begins_with("palanque"):
			(mi as MeshInstance3D).create_trimesh_collision()
	var porta: Vector3 = pouso_porta if pouso_porta != Vector3.INF else (POUSOS_MODELADOS.get(nome, {}) as Dictionary).get("porta", porta_local)
	porta_local = porta
	return true


## Luz da porta (lamparina lá dentro), só aparece à noite e de perto.
func _lamparina() -> void:
	var lamp := OmniLight3D.new()
	lamp.name = "Lamparina"
	lamp.light_color = Color(1.0, 0.6, 0.3)
	lamp.light_energy = 0.0
	lamp.omni_range = 6.0
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 70.0
	lamp.distance_fade_length = 20.0
	lamp.position = Vector3(porta_local.x, 1.4, porta_local.z + 0.8) if pouso_modelo != "" else Vector3(0, 1.4, 8.0)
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


# ---------------------------------------------------------------- estação (Fase 2)

const TABUA := Color(0.72, 0.6, 0.42)
const TABUA_ESCURA := Color(0.5, 0.36, 0.22)
const ZINCO := Color(0.46, 0.48, 0.5)
const VERMELHAO := Color(0.5, 0.16, 0.1)

## Estação de madeira (1901): casa de tábuas encostada na plataforma, com o
## beiral de zinco cobrindo as pranchas; a plataforma na beira da linha (com
## rampas), a caixa d'água da locomotiva e o quadro de horários na parede.
## O -Z local aponta para a linha, que passa a ~17 m; `trilho_y` é a altura do
## topo do trilho no sistema local. A porta de dormir fica nos fundos (+Z),
## virada para o terreiro, onde a tropa pousa.
func _estacao(b: MeshBuf, trilho_y: float) -> void:
	var c := Vector3(0, 0, -8.5)
	var w := 4.5
	var d := 2.2
	# A plataforma manda na altura: o beiral fica 2,6 m acima das pranchas.
	var topo := maxf(trilho_y + 0.75, 0.12)
	plataforma_topo = topo
	var h := maxf(3.0, topo + 2.9)
	porta_local = c + Vector3(0, 1.2, d + 0.3)
	# Paredes de tábua: frente (para a linha) e fundos com porta; janelas na frente.
	for fz in [-1.0, 1.0]:
		var z: float = d * fz
		var cor := TABUA if fz < 0.0 else TABUA_ESCURA
		_box(b, c + Vector3(-2.6, h * 0.5, z), Vector3(1.9, h * 0.5, 0.1), cor, Basis(), true)
		_box(b, c + Vector3(2.6, h * 0.5, z), Vector3(1.9, h * 0.5, 0.1), cor, Basis(), true)
		_box(b, c + Vector3(0, h - 0.3, z), Vector3(0.7, 0.3, 0.1), cor, Basis())
		_box(b, c + Vector3(0, 1.2, z - 0.04 * fz), Vector3(0.62, 1.2, 0.04), Color(0.08, 0.06, 0.05), Basis())
		_box(b, c + Vector3(0, 0.2, z + 0.13 * fz), Vector3(w + 0.05, 0.2, 0.03), VERMELHAO, Basis())
	_box(b, c + Vector3(-w, h * 0.5, 0), Vector3(0.1, h * 0.5, d), TABUA, Basis(), true)
	_box(b, c + Vector3(w, h * 0.5, 0), Vector3(0.1, h * 0.5, d), TABUA, Basis(), true)
	for x in [-2.8, 2.8]:
		_box(b, c + Vector3(x, 1.7, -d - 0.02), Vector3(0.5, 0.55, 0.05), Color(0.12, 0.1, 0.08), Basis())
		_box(b, c + Vector3(x, 1.12, -d - 0.06), Vector3(0.6, 0.05, 0.08), VERMELHAO, Basis())
	# Mata-juntas (tábuas verticais) na frente.
	for q in 9:
		var x := -4.0 + q * 1.0
		if absf(x) < 0.8:
			continue
		_box(b, c + Vector3(x, h * 0.5, -d - 0.12), Vector3(0.04, h * 0.5, 0.02), TABUA_ESCURA, Basis())
	# Telhado de zinco de duas águas: a dos fundos curta; a da frente desce
	# comprida sobre a plataforma até o beiral (2,6 m acima das pranchas).
	var cumeeira := c + Vector3(0, h + 0.1 + tan(0.3) * d, 0)
	var fundo := c + Vector3(0, h + 0.1 - tan(0.3) * 0.6, d + 0.6)
	var beiral := Vector3(0, topo + 2.6, c.z - d - 3.6)
	_telha(b, cumeeira, fundo, w + 0.6, ZINCO * 0.85)
	_telha(b, cumeeira, beiral, w + 0.6, ZINCO)
	# Esteios do beiral, na beira da plataforma.
	for x in [-4.4, -1.5, 1.5, 4.4]:
		var pe := Vector3(x, topo, c.z - d - 3.3)
		var alto := topo + 2.6 + 0.1
		_box(b, Vector3(x, (pe.y + alto) * 0.5, pe.z), Vector3(0.08, (alto - pe.y) * 0.5, 0.08), TABUA_ESCURA, Basis())
	# A plataforma: pranchas sobre esteios, da frente da casa até 2 m do eixo da linha.
	var z0 := -15.0
	var z1 := c.z - d
	var zp := (z0 + z1) * 0.5
	var meia_z := (z1 - z0) * 0.5
	var alt := 0.5
	_box(b, Vector3(0, topo - alt * 0.5, zp), Vector3(12.0, alt * 0.5, meia_z), TABUA_ESCURA, Basis(), true)
	_box(b, Vector3(0, topo - 0.03, zp), Vector3(12.05, 0.04, meia_z + 0.05), TABUA, Basis())
	_box(b, Vector3(0, topo - 0.06, z0 - 0.02), Vector3(12.05, 0.06, 0.05), Color(0.85, 0.8, 0.55), Basis())
	for q in 9:
		var x := -11.5 + q * 2.875
		_box(b, Vector3(x, topo - alt - 1.0, zp), Vector3(0.12, 1.0, meia_z - 0.2), TABUA_ESCURA * 0.8, Basis())
	# Rampas nas duas pontas, ao longo da linha.
	var ang := atan2(alt, 2.6)
	var comp := sqrt(alt * alt + 2.6 * 2.6) * 0.5
	for sx in [-1.0, 1.0]:
		var bs := Basis(Vector3.FORWARD, -ang * sx)
		_box(b, Vector3(sx * (12.0 + 1.25), topo - alt * 0.5 - 0.06, zp), Vector3(comp, 0.08, meia_z), TABUA_ESCURA, bs, true)
	# Caixa d'água da locomotiva, de pé ao lado da linha, depois da plataforma.
	var cx := Vector3(-16.5, 0, -12.0)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box(b, cx + Vector3(sx * 1.1, 2.6, sz * 1.1), Vector3(0.12, 2.6, 0.12), TABUA_ESCURA, Basis(), true)
	Props.tube(b, PackedVector3Array([cx + Vector3(0, 5.2, 0), cx + Vector3(0, 7.3, 0)]), 1.65, Color(0.36, 0.26, 0.18), 14)
	for y in [5.4, 6.3, 7.1]:
		Props.tube(b, PackedVector3Array([cx + Vector3(0, y, 0), cx + Vector3(0, y + 0.08, 0)]), 1.7, Color(0.2, 0.2, 0.21), 14)
	Props.ell(b, cx + Vector3(0, 7.35, 0), Vector3(1.75, 0.6, 1.75), ZINCO)
	Props.tube(b, PackedVector3Array([cx + Vector3(0, 5.6, -1.6), cx + Vector3(0, 4.9, -2.6)]), 0.14, Color(0.2, 0.2, 0.21), 8)
	# O quadro de horários na parede da frente, ao lado da porta, e a mesa do relógio de bolso.
	_quadro_da_estacao(b, c + Vector3(-1.75, 1.75, -d - 0.16), 1.24)
	_mesa_do_mestre(b, topo)


## Os enfeites da estação feitos no Blender: a torre d'água da locomotiva (só quando o prédio é
## modelado, que não a traz), o sinal ferroviário ao lado da linha e o relógio na parede da frente.
func _enfeites_da_estacao(trilho_y: float) -> void:
	var em := ESTACOES_MODELADAS.get(nome, {}) as Dictionary
	var dy := trilho_y - TRILHO_MODELO
	if not em.is_empty():
		var torre := Modelos.criar("cenario/torre_agua")
		if torre != null:
			torre.position = Vector3(-16.5, 0.0, -12.0)
			add_child(torre)
			for mi: Node in torre.find_children("*", "MeshInstance3D", true, false):
				(mi as MeshInstance3D).create_trimesh_collision()
	var sinal := Modelos.criar("cenario/sinal_ferroviario")
	if sinal != null:
		sinal.position = Vector3(12.0, maxf(dy, 0.0), LINHA_Z - 2.6)
		add_child(sinal)
	if not em.is_empty():
		var rel := Modelos.criar("cenario/relogio_estacao")
		if rel != null:
			rel.position = Vector3(-1.5, 2.3 + dy, -11.22)
			add_child(rel)


## A estação feita no Blender no lugar da de código: o prédio e a plataforma são sólidos. Devolve
## false se o modelo não existe. O quadro de horários (o texto) e a mesa do relógio de bolso ficam por
## código quando o modelo não os traz.
func _estacao_modelada(b: MeshBuf, em: Dictionary, trilho_y: float) -> bool:
	var m := Modelos.criar("cenario/" + str(em["modelo"]))
	if m == null:
		return false
	var dy := trilho_y - TRILHO_MODELO
	m.position = Vector3(0.0, dy, LINHA_Z)
	add_child(m)
	for mi: Node in m.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).create_trimesh_collision()
	var topo := float(em["plataforma"]) + dy
	plataforma_topo = topo
	porta_local = em["porta"]
	# O chão do prédio acompanha o trilho: se o trilho está mais alto que o terreiro, um sócalo de
	# tábuas fecha o vão embaixo (senão a estação ficaria suspensa).
	if dy > 0.02:
		_box(b, Vector3(0, (dy - 1.5) * 0.5, -11.0), Vector3(7.0, (dy + 1.5) * 0.5, 4.4), TABUA_ESCURA, Basis(), true)
	if em.has("quadro"):
		_quadro_da_estacao(null, (em["quadro"] as Vector3) + Vector3(0, dy, 0), float(em.get("quadro_largura", 0.88)))
	else:
		_quadro_da_estacao(b, Vector3(-1.75, 1.75, -10.9), 1.24)
	if em.has("mesa"):
		relogio_local = (em["mesa"] as Vector3) + Vector3(0, dy, 0)
	else:
		_mesa_do_mestre(b, topo)
	return true


## O quadro de horários na parede da frente. Com `b`, desenha também a tabuleta escura (as estações
## cujo modelo não traz uma); sem ele, só o texto (o modelo já tem a tabuleta).
func _quadro_da_estacao(b: MeshBuf, centro: Vector3, largura: float) -> void:
	if b != null:
		_box(b, centro, Vector3(largura * 0.5, 0.45, 0.03), Color(0.1, 0.1, 0.09), Basis())
	_quadro = Label3D.new()
	_quadro.font_size = 30
	_quadro.pixel_size = 0.0026 * largura / 1.24
	_quadro.outline_size = 0
	_quadro.modulate = Color(0.95, 0.93, 0.85)
	_quadro.double_sided = false
	_quadro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_quadro.width = 430.0
	_quadro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_quadro.position = centro + Vector3(0, 0, -0.04)
	_quadro.rotation.y = PI
	_quadro.text = "HORÁRIO DOS TRENS"
	add_child(_quadro)


## A mesa do mestre de estação: uma caixa de ferramentas na plataforma, onde fica o relógio de bolso
## (o desafio da era da Fase 2).
func _mesa_do_mestre(b: MeshBuf, topo: float) -> void:
	var mesa := Vector3(3.6, topo, -12.8)
	_box(b, mesa + Vector3(0, 0.25, 0), Vector3(0.55, 0.25, 0.38), Color(0.36, 0.26, 0.16), Basis())
	_box(b, mesa + Vector3(0, 0.51, 0), Vector3(0.58, 0.03, 0.41), Color(0.44, 0.33, 0.2), Basis())
	relogio_local = mesa + Vector3(0, 0.55, 0)


## Uma água de telhado (chapa fina) entre dois pontos do plano YZ.
func _telha(b: MeshBuf, a: Vector3, c: Vector3, meia_x: float, cor: Color) -> void:
	var d := c - a
	var z := d.normalized()
	var x := Vector3.RIGHT
	var bs := Basis(x, z.cross(x), z)
	Props.box(b, (a + c) * 0.5, Vector3(meia_x, 0.06, d.length() * 0.5 + 0.05), cor, bs)


## O texto do quadro de horários (vem do horário do trem).
func set_quadro(texto: String) -> void:
	if _quadro != null:
		_quadro.text = texto
