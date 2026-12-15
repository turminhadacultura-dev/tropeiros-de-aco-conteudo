class_name Corredeira
extends Node3D
## A corredeira do Rio Iapó (a Fase 5): o canal fundo que corta a picada
## da mata. A água corre por dentro do canal e empurra quem nada; para
## chegar à outra margem o tropeiro nada na diagonal, contra a corrente.
##
## O canal é cavado no terreno antes de a malha nascer (`worldgen.abrir_corredeira`),
## para que a água e o leito andem juntos. Aqui mora só a parte visual e a
## memória da travessia: de que lado o nadador está e se ele já passou.

const ESPUMA := Color(0.86, 0.90, 0.93)
const ESPUMA_FRACA := Color(0.70, 0.79, 0.84)

var toca := -1
var centro := Vector3.ZERO
## A direção da correnteza (ao longo do canal).
var eixo := Vector3.RIGHT
## A direção da travessia (do lado de onde se chega ao lado de onde se vai).
var frente := Vector3.FORWARD
var largura := 7.0
var comprimento := 22.0
## O empurrão da correnteza (m/s).
var forca := 1.9
## A travessia já foi feita (o jogador chegou nadando à outra margem).
var feito := false

var _lado := 0          # de que lado do canal o nadador está (-1 = origem, 1 = destino)
var _entrada := 0       # de que lado ele entrou no canal (0 = ainda não)
var _nadou := false     # ele nadou dentro do canal
var _t := 0.0
var _logs: Array[Node3D] = []


func setup(p_toca: int, p_centro: Vector3, p_eixo: Vector3, p_frente: Vector3,
		p_largura: float, p_comprimento: float, p_forca: float, nivel: float, world: WorldGen) -> void:
	toca = p_toca
	centro = p_centro
	eixo = p_eixo.normalized()
	frente = p_frente.normalized()
	largura = p_largura
	comprimento = p_comprimento
	forca = p_forca
	# O nó fica alinhado com o canal: o X local é a correnteza, o Z local é
	# a travessia. Assim as peças saem no lugar certo sem trigonometria.
	# A base é canônica (Y = frente x eixo): virar um vetor sozinho
	# espelharia a base, e as peças sairiam do lado errado.
	global_transform = Transform3D(Basis(eixo, frente.cross(eixo), frente), p_centro)
	_build(nivel, world)


## A base visual: as faixas de espuma, a pedra meio submersa, o marco na
## outra margem e as madeiras que a correnteza leva.
func _build(nivel: float, world: WorldGen) -> void:
	# As espumas: riscos claros que correm com a agua.
	for k in 7:
		var z := (float(k) - 3.0) * (largura / 7.5)
		var meio := MeshBuf.new()
		Props.box(meio, Vector3(0, 0, 0), Vector3(comprimento * 0.30, 0.03, 0.22),
			ESPUMA if k % 2 == 0 else ESPUMA_FRACA)
		var no := MeshInstance3D.new()
		no.mesh = meio.to_mesh(Props.vc_mat())
		no.position = Vector3(0, nivel - centro.y + 0.04, z)
		no.rotation.y = (float(k) - 3.0) * 0.06
		add_child(no)
	# Uma pedra escura no meio do canal (a que o roteiro chama de "pedra da
	# correnteza"): o tropeiro sabe por onde a água é funda.
	var pedra := Props.make("pedra_correnteza")
	pedra.name = "PedraDaCorrenteza"
	add_child(pedra)
	pedra.position = Vector3(comprimento * 0.18, nivel - centro.y - 0.18, largura * 0.16)
	pedra.rotation.y = 0.7
	# O marco do Iapó na outra margem: a marca de quem chegou.
	# A posição é LOCAL (X local = correnteza, Z local = travessia): as
	# peças do nó saem no sistema do próprio nó, não no do mundo.
	var marco := Props.make("marco_iapo")
	marco.name = "MarcoDoIapo"
	add_child(marco)
	var local_alvo := Vector3(-(comprimento * 0.5 - 2.0), 0.0, largura * 0.5 + 1.6)
	marco.position = local_alvo
	if world != null:
		var px := global_transform * local_alvo
		marco.position.y = world.height_at(px.x, px.z) - centro.y
	# O barulho da água: ouve-se o rio antes de vê-lo, e mais forte dentro
	# do canal. Fica no meio da superfície da água.
	var som := AudioStreamPlayer3D.new()
	som.bus = "Efeitos"
	som.name = "Som"
	som.stream = Ambience.efeito("correnteza")
	som.position = Vector3(0, nivel - centro.y, 0)
	som.unit_size = 9.0
	som.max_distance = 60.0
	som.volume_db = -2.0
	som.autoplay = som.stream != null
	add_child(som)
	# As madeiras que a correnteza leva rio abaixo.
	for k in 3:
		var log := Props.make("madeira_rio")
		log.name = "Madeira%d" % (k + 1)
		add_child(log)
		log.position = Vector3(0, nivel - centro.y + 0.05, (float(k) - 1.0) * largura * 0.28)
		log.rotation.y = 0.2 * float(k)
		_logs.append(log)


## O canal empurra quem está na água e anota de que lado o nadador está.
## Devolve o empurrão (m/s) para o corpo do jogador.
func atualizar(p: Player) -> Vector3:
	if p == null:
		return Vector3.ZERO
	var d := p.global_position - centro
	var ao_longo := d.dot(eixo)
	var transv := d.dot(frente)
	var dentro := absf(ao_longo) <= comprimento * 0.5 + 1.5 and absf(transv) <= largura * 0.5 + 1.5
	if not dentro:
		# Saiu do canal: a travessia só vale se ele entrou por um lado,
		# nadou (não andou pelo raso) e saiu pelo OUTRO lado.
		if _nadou and _entrada != 0 and _lado == -_entrada and not feito:
			feito = true
		_lado = 0
		_entrada = 0
		_nadou = false
		return Vector3.ZERO
	if _entrada == 0:
		# Acabou de entrar no canal: de que lado ele entrou.
		_entrada = 1 if transv > 0.0 else -1
	_lado = 1 if transv > 0.0 else -1
	if p.nado:
		_nadou = true
		return eixo * forca
	return Vector3.ZERO


func _process(delta: float) -> void:
	_t += delta
	# As madeiras descem a correnteza e somem na ponta, para voltarem.
	for k in _logs.size():
		var log := _logs[k]
		if log == null or not is_instance_valid(log):
			continue
		log.position.x += forca * delta * 0.55
		if log.position.x > comprimento * 0.5 + 2.0:
			log.position.x = -comprimento * 0.5 - 2.0
		log.rotation.z = sin(_t * 2.0 + float(k)) * 0.08
