class_name Cascata
extends Node3D
## A cascata que sobe (o desafio da era da Fase 4, as Furnas do Espelho).
##
## Uma parede de água encostada no paredão: ela cresce e desce com o ciclo
## da gravidade. Quando o ar está leve, a água chega no alto e o topo dela
## vira um degrau — dá para pular dele e subir no platô de pedra, onde está
## o eco do cristal. Quando o ar pesa, a água baixa e o paredão fica liso:
## quem ficou lá em cima desce de volta.

const MIN_H := 0.35        # a altura da coluna com o ar pesado (m)
const MAX_H := 1.8         # a altura com o ar leve
const TOPO := 2.9          # a altura do topo do platô de pedra
const LARG := 1.8          # a largura da coluna de água
const PROF := 0.7          # a profundidade da coluna
const ESPESSURA := 0.25    # a espessura do degrau (a laje da superfície)
const SOM_BAIXA_DB := -10.0  # o volume da água com o ar pesado (a cascata baixa)
const SOM_ALTA_DB := -1.0    # o volume com o ar leve (a cascata em cima)

var nivel := 0.0
## O cristal do eco, no platô (o que o jogador pega).
var cristal: Node3D
## A altura do topo do platô no mundo (para o jogador ter que estar em cima).
var topo_y := 0.0

var _agua: MeshInstance3D
var _espuma: MeshInstance3D
var _coluna: AnimatableBody3D
var _som: AudioStreamPlayer3D
## O nível que a malha e a espuma já estão mostrando (para não reescrever
## tudo a cada quadro: o nível fica parado em boa parte do ciclo).
var _nivel_aplicado := -1.0


## Monta a cascata em `pos` (o pé da parede, no chão), virada para `rumo`.
func setup(pos: Vector3, rumo: Vector3, cor_agua: Color, cor_pedra: Color) -> void:
	global_position = pos
	var dir := Vector3(rumo.x, 0.0, rumo.z)
	if dir.length() < 0.01:
		dir = Vector3.FORWARD
	dir = dir.normalized()
	basis = Basis.looking_at(-dir, Vector3.UP)

	# O paredão de pedra (e a colisão dele): três blocos empilhados, para a
	# parede ter degrau em vez de ser uma laje lisa.
	var pedra := MeshBuf.new()
	Props.box(pedra, Vector3(0, 0.9, -0.7), Vector3(2.4, 0.9, 0.6), cor_pedra)
	Props.box(pedra, Vector3(0.15, 2.5, -0.78), Vector3(1.9, 0.8, 0.55), cor_pedra.darkened(0.06))
	Props.box(pedra, Vector3(-0.2, 3.75, -0.85), Vector3(1.35, 0.7, 0.5), cor_pedra.lightened(0.04))
	Props.box(pedra, Vector3(0.0, 2.55, -0.25), Vector3(1.9, 0.25, 0.45), cor_pedra.darkened(0.12))
	# Blocos caídos no pé do paredão.
	Props.box(pedra, Vector3(-1.9, 0.45, 0.05), Vector3(0.55, 0.45, 0.5), cor_pedra.darkened(0.08))
	Props.box(pedra, Vector3(1.75, 0.3, 0.15), Vector3(0.45, 0.3, 0.4), cor_pedra.lightened(0.05))
	Props.box(pedra, Vector3(-0.9, 0.22, 0.35), Vector3(0.35, 0.22, 0.3), cor_pedra.darkened(0.15))
	var pm := MeshInstance3D.new()
	pm.mesh = pedra.to_mesh(Props.vc_mat())
	pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pm)
	# A colisão do paredão: **um shape por bloco**, com a mesma geometria do
	# desenho. Uma laje lisa deixaria o jogador batendo numa parede invisível
	# nas laterais de cima (e o degrau saliente seria só desenho).
	var face := StaticBody3D.new()
	face.name = "Parede"
	_forma_bloco(face, Vector3(0, 0.9, -0.7), Vector3(2.4, 0.9, 0.6))
	_forma_bloco(face, Vector3(0.15, 2.5, -0.78), Vector3(1.9, 0.8, 0.55))
	_forma_bloco(face, Vector3(-0.2, 3.75, -0.85), Vector3(1.35, 0.7, 0.5))
	_forma_bloco(face, Vector3(0.0, 2.55, -0.25), Vector3(1.9, 0.25, 0.45))
	add_child(face)

	# O platô de pedra (a passagem): a laje onde está o cristal do eco.
	var laje := MeshBuf.new()
	Props.box(laje, Vector3(0, TOPO - 0.18, 0.4), Vector3(1.6, 0.18, 0.5), cor_pedra.lightened(0.1))
	Props.box(laje, Vector3(-1.3, TOPO - 0.75, 0.4), Vector3(0.3, 0.4, 0.45), cor_pedra)
	Props.box(laje, Vector3(1.3, TOPO - 0.75, 0.4), Vector3(0.3, 0.4, 0.45), cor_pedra)
	var lm := MeshInstance3D.new()
	lm.mesh = laje.to_mesh(Props.vc_mat())
	add_child(lm)
	var plat := StaticBody3D.new()
	plat.name = "Platô"
	var pcs := CollisionShape3D.new()
	var pbox := BoxShape3D.new()
	pbox.size = Vector3(3.2, 0.36, 1.0)
	pcs.shape = pbox
	pcs.position = Vector3(0, TOPO - 0.18, 0.4)
	plat.add_child(pcs)
	add_child(plat)
	topo_y = pos.y + TOPO

	# A coluna de água: sobe e desce com o ciclo.
	var wm := StandardMaterial3D.new()
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.albedo_color = Color(cor_agua.r, cor_agua.g, cor_agua.b, 0.72)
	wm.roughness = 0.15
	wm.metallic = 0.1
	wm.emission_enabled = true
	wm.emission = Color(cor_agua.r, cor_agua.g, cor_agua.b)
	wm.emission_energy_multiplier = 0.35
	var wmesh := BoxMesh.new()
	wmesh.size = Vector3(LARG, 1.0, PROF)
	_agua = MeshInstance3D.new()
	_agua.name = "Agua"
	_agua.mesh = wmesh
	_agua.material_override = wm
	_agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_agua.position = Vector3(0, MIN_H * 0.5, 1.5)
	add_child(_agua)

	# A espuma em cima da coluna.
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.92, 0.92, 0.98)
	fm.roughness = 0.9
	var fmesh := BoxMesh.new()
	fmesh.size = Vector3(LARG * 1.04, 0.09, PROF * 1.06)
	_espuma = MeshInstance3D.new()
	_espuma.name = "Espuma"
	_espuma.mesh = fmesh
	_espuma.material_override = fm
	_espuma.position = Vector3(0, MIN_H, 1.5)
	add_child(_espuma)

	# A colisão da coluna: o topo dela é o degrau. É um **corpo animável**
	# (`sync_to_physics`), para quem estiver em cima ser levado junto com a
	# água — em vez de a laje empurrar o jogador para os lados.
	_coluna = AnimatableBody3D.new()
	_coluna.name = "Coluna"
	_coluna.sync_to_physics = true
	var forma := CollisionShape3D.new()
	var cbox := BoxShape3D.new()
	cbox.size = Vector3(LARG, ESPESSURA, PROF)
	forma.shape = cbox
	forma.position = Vector3(0, 0, 1.5)
	_coluna.add_child(forma)
	add_child(_coluna)
	_coluna.position = Vector3(0, MIN_H - ESPESSURA * 0.5, 0)

	# O cristal do eco, em cima do platô.
	cristal = Props.make("cristal")
	cristal.name = "CristalEco"
	add_child(cristal)
	cristal.position = Vector3(0.35, TOPO, 0.35)
	cristal.rotation.y = 0.7

	# O barulho da água: mais alto quando a cascata sobe (ver `set_nivel`).
	_som = AudioStreamPlayer3D.new()
	_som.bus = "Efeitos"
	_som.name = "Som"
	_som.stream = Ambience.efeito("cascata")
	_som.position = Vector3(0, 1.0, 1.5)
	_som.unit_size = 5.0
	_som.max_distance = 40.0
	_som.autoplay = _som.stream != null
	add_child(_som)

	set_nivel(0.0)


## A altura da coluna de água (0 = baixa, 1 = em cima).
##
## A colisão não é a coluna inteira, e sim uma **laje fina na superfície da
## água**: o degrau que o jogador pisa. Assim a água que sobe não empurra
## quem estiver de pé ao lado dela — só quem está em cima sobe (e desce, quando
## a água baixa).
func set_nivel(n: float) -> void:
	nivel = clampf(n, 0.0, 1.0)
	if absf(nivel - _nivel_aplicado) < 0.002:
		return
	_nivel_aplicado = nivel
	var h := lerpf(MIN_H, MAX_H, nivel)
	if _agua != null:
		_agua.scale = Vector3(1.0, h, 1.0)
		_agua.position.y = h * 0.5
	if _espuma != null:
		_espuma.position.y = h
	if _som != null:
		_som.volume_db = lerpf(SOM_BAIXA_DB, SOM_ALTA_DB, nivel)


## A laje (o degrau) sobe e desce no passo da física: um corpo animável só
## pode ser movido aí (o `sync_to_physics` exige).
func _physics_process(_delta: float) -> void:
	if _coluna == null:
		return
	var h := lerpf(MIN_H, MAX_H, nivel)
	var y := h - ESPESSURA * 0.5
	if absf(_coluna.position.y - y) < 0.0005:
		return
	_coluna.position.y = y


## O cristal do eco está ao alcance do jogador? (ele tem que estar **em cima
## do platô**: de baixo — ou de pé no alto da coluna de água — o eco não
## ressoa. É o que faz a escalada valer.)
func eco_ao_alcance(pes: Vector3) -> bool:
	if cristal == null or not is_instance_valid(cristal):
		return false
	return pes.y >= topo_y - 0.2


## Um shape de caixa com a mesma geometria do bloco desenhado.
func _forma_bloco(pai: StaticBody3D, centro: Vector3, meia: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = meia * 2.0
	cs.shape = box
	cs.position = centro
	pai.add_child(cs)
