class_name Locomotiva
extends Node3D
## O trem da Fase 2: locomotiva a vapor, tênder e dois vagões, correndo pela
## linha da `Ferrovia` num **horário fixo** (o quadro de horários das estações
## diz quando ele passa). Sai do túnel de uma ponta e entra no da outra.
##
## Decisão do usuário (07/12/2026): o trem é **fatal** — quem estiver em cima
## da linha quando ele passa desmaia e acorda na estação mais perto. Por isso
## ele avisa: o apito de longe, o resfolegar do vapor, a fumaça por cima das
## árvores e o farol à noite.
##
## O tempo do trem sai do relógio do dia (1 h de jogo = 100 s): a posição é uma
## conta da hora, não um estado que anda sozinho. Assim o desmaio (que pula 3 h)
## e o salvamento não desencontram o trem do horário.

const VELOCIDADE := 16.0       # m/s (≈ 58 km/h)
const SEG_POR_HORA := 100.0
## Partidas: [hora, sentido]. +1 = do túnel sul (Viamão) ao norte (Sorocaba).
const PARTIDAS := [[6.0, 1], [8.0, -1], [10.0, 1], [12.0, -1], [14.0, 1], [16.0, -1], [18.0, 1], [20.0, -1]]
const MEIA_LARGURA := 1.5      # metade da largura do trem (para o choque)
const APITO_LONGE := 260.0     # apita quando chega a esta distância do jogador
const APITO_PERTO := 90.0

const PRETO := Color(0.07, 0.07, 0.08)
const VERMELHO := Color(0.48, 0.09, 0.06)
const LATAO := Color(0.78, 0.6, 0.26)
const COBRE := Color(0.62, 0.32, 0.16)
const MADEIRA := Color(0.4, 0.22, 0.13)
const VERDE := Color(0.13, 0.26, 0.19)
const JANELA := Color(0.95, 0.78, 0.45)

## Os carros feitos no Blender (locomotiva, tênder, vagão de passageiros, vagão de carga): modelo, comprimento
## (a caixa toda, com os engates) e a folga entre um carro e o próximo (negativa: os engates se encostam).
## Cada modelo traz `corpo`, `roda_N` e (a locomotiva) `biela_N`; o jogo gira as rodas pela distância andada.
## Sem os 4 .glb vale o trem montado por código.
const CARROS_MODELO := ["trem_locomotiva", "trem_tender", "trem_vagao_passageiros", "trem_vagao_carga"]
const COMPRIMENTOS_MODELO := [11.67, 7.76, 11.21, 11.21]
const FOLGA_MODELO := -0.3
const CHAO_MODELO := 0.41       # o topo do trilho no modelo
const MANIVELA := 0.125         # o raio da manivela da biela (a metade do curso)
const RAIO_MOTRIZ := 0.75

var linha: Ferrovia
## Os carros: [{no, meio (distância do meio do carro até a frente do trem), meia (meio comprimento)}].
var carros: Array[Dictionary] = []
var comprimento := 0.0
var ativo := false
var sentido := 1
var s_frente := 0.0            # distância na linha da frente do trem
var partida_atual := -1

var _apito: AudioStreamPlayer3D
var _vapor: AudioStreamPlayer3D
var _fumaca: GPUParticles3D
var _farol: SpotLight3D
var _farol_malha: MeshInstance3D
var _apitou := -1              # a partida em que o apito de chegada já tocou
var _apitou_perto := -1
var _apitou_saida := -1
var _jogador_i := -1           # palpite do índice da linha mais perto do jogador
var _rodas_giram: Array[Dictionary] = []   # [{no, raio}]
var _bielas: Array[Dictionary] = []        # [{no, base}]


func montar(p_linha: Ferrovia, mat: Material, fumaca_pm: Material, fumaca_quad: Mesh) -> void:
	linha = p_linha
	var com_modelo := _tem_modelos()
	var specs := [["loco", 11.0], ["tender", 6.5], ["vagao", 10.0], ["vagao", 10.0]]
	var folga := 0.9
	if com_modelo:
		specs = [["loco", COMPRIMENTOS_MODELO[0]], ["tender", COMPRIMENTOS_MODELO[1]],
			["vagao", COMPRIMENTOS_MODELO[2]], ["vagao", COMPRIMENTOS_MODELO[3]]]
		folga = FOLGA_MODELO
	var acc := 0.0
	for sp in specs:
		var tipo: String = sp[0]
		var ln: float = sp[1]
		var no := Node3D.new()
		no.name = tipo.capitalize()
		if com_modelo:
			_carro_modelo(no, carros.size())
		else:
			var b := MeshBuf.new()
			match tipo:
				"loco":
					_loco(b, ln)
				"tender":
					_tender(b, ln)
				_:
					_vagao(b, ln, carros.size())
			var mi := MeshInstance3D.new()
			mi.mesh = b.to_mesh(mat)
			no.add_child(mi)
		add_child(no)
		carros.append({"no": no, "meio": acc + ln * 0.5, "meia": ln * 0.5})
		acc += ln + folga
	comprimento = acc - folga
	var loco: Node3D = carros[0]["no"]
	# Fumaça: solta no mundo (fica para trás quando o trem anda).
	_fumaca = GPUParticles3D.new()
	_fumaca.amount = 48
	_fumaca.lifetime = 5.0
	_fumaca.local_coords = false
	_fumaca.process_material = fumaca_pm
	_fumaca.draw_pass_1 = fumaca_quad
	_fumaca.visibility_aabb = AABB(Vector3(-40, -10, -40), Vector3(80, 60, 80))
	_fumaca.position = Vector3(0, 4.45, 4.14) if com_modelo else Vector3(0, 4.4, 4.0)
	_fumaca.emitting = false
	loco.add_child(_fumaca)
	# Farol na frente (aceso à noite).
	_farol = SpotLight3D.new()
	_farol.position = Vector3(0, 3.58, 5.6) if com_modelo else Vector3(0, 3.0, 5.7)
	_farol.rotation.y = PI    # a luz olha para -Z; a frente do carro é +Z
	_farol.spot_range = 70.0
	_farol.spot_angle = 22.0
	_farol.light_color = Color(1.0, 0.85, 0.6)
	_farol.light_energy = 0.0
	_farol.shadow_enabled = false
	loco.add_child(_farol)
	var fb := MeshBuf.new()
	if com_modelo:
		Props.tube(fb, PackedVector3Array([Vector3(0, 3.58, 5.43), Vector3(0, 3.58, 5.5)]), 0.17, Color(1, 1, 1), 10)
	else:
		Props.tube(fb, PackedVector3Array([Vector3(0, 3.0, 5.55), Vector3(0, 3.0, 5.7)]), 0.2, Color(1, 1, 1), 10)
	_farol_malha = MeshInstance3D.new()
	_farol_malha.mesh = fb.to_mesh(Props.glow_mat())
	_farol_malha.visible = false
	loco.add_child(_farol_malha)
	# Sons: o apito (de muito longe) e o resfolegar do vapor.
	_apito = AudioStreamPlayer3D.new()
	_apito.bus = "Efeitos"
	_apito.stream = Ambience.make_train_whistle()
	_apito.unit_size = 40.0
	_apito.max_distance = 900.0
	_apito.volume_db = 2.0
	_apito.position = Vector3(0, 4.0, 3.0)
	loco.add_child(_apito)
	_vapor = AudioStreamPlayer3D.new()
	_vapor.bus = "Efeitos"
	_vapor.stream = Ambience.make_chuff_loop()
	_vapor.unit_size = 14.0
	_vapor.max_distance = 420.0
	_vapor.volume_db = -2.0
	_vapor.position = Vector3(0, 2.0, 2.0)
	loco.add_child(_vapor)
	visible = false


# ---------------------------------------------------------------- horário

## Quanto tempo (em horas) uma viagem leva, de boca de túnel a boca de túnel.
func horas_de_viagem() -> float:
	return _distancia_viagem() / VELOCIDADE / SEG_POR_HORA


func _distancia_viagem() -> float:
	# A frente sai da boca do túnel (com o trem inteiro escondido lá dentro) e
	# anda até a cauda entrar no túnel da outra ponta.
	return linha.boca(false) - linha.boca(true) + comprimento


## Onde está a frente do trem numa partida, depois de t horas.
func _frente_em(sentido_: int, t_horas: float) -> float:
	var d := t_horas * SEG_POR_HORA * VELOCIDADE
	if sentido_ > 0:
		return linha.boca(true) + d
	return linha.boca(false) - d


## A hora em que a frente do trem passa por uma distância s da linha, numa partida.
func hora_de_passagem(partida: int, s: float) -> float:
	var p: Array = PARTIDAS[partida]
	var sentido_: int = p[1]
	var d := (s - linha.boca(true)) if sentido_ > 0 else (linha.boca(false) - s)
	return float(p[0]) + d / VELOCIDADE / SEG_POR_HORA


## As passagens do dia por um ponto da linha: [[hora, sentido], ...] em ordem.
func passagens_em(s: float) -> Array:
	var r: Array = []
	for q in PARTIDAS.size():
		r.append([hora_de_passagem(q, s), int(PARTIDAS[q][1])])
	r.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return r


## O quadro de horários de uma estação (texto da tabuleta).
func quadro(s: float) -> String:
	var norte := []
	var sul := []
	for ps in passagens_em(s):
		var h := Locomotiva.hora_texto(float(ps[0]))
		if int(ps[1]) > 0:
			norte.append(h)
		else:
			sul.append(h)
	return "HORÁRIO DOS TRENS\nRumo a Sorocaba:  %s\nRumo a Viamão:  %s" % ["  ".join(norte), "  ".join(sul)]


static func hora_texto(h: float) -> String:
	var minutos := int(round(h * 60.0))
	return "%dh%02d" % [(minutos / 60) % 24, minutos % 60]


# ---------------------------------------------------------------- andar

## Põe o trem onde o horário manda. Chamar a cada quadro.
func atualizar(hora: float, noite: float, jogador: Vector3) -> void:
	var achou := -1
	var t := 0.0
	var dur := horas_de_viagem()
	for q in PARTIDAS.size():
		var dt := hora - float(PARTIDAS[q][0])
		if dt >= 0.0 and dt <= dur:
			achou = q
			t = dt
			break
	if achou < 0:
		if ativo:
			_parar()
		return
	if not ativo or achou != partida_atual:
		ativo = true
		visible = true
		partida_atual = achou
		sentido = int(PARTIDAS[achou][1])
		_vapor.play()
		_fumaca.emitting = true
	s_frente = _frente_em(sentido, t)
	_posicionar()
	_farol.light_energy = clampf((noite - 0.3) * 3.0, 0.0, 1.0) * 6.0
	_farol_malha.visible = noite > 0.3
	_avisar(jogador)


func _parar() -> void:
	ativo = false
	visible = false
	partida_atual = -1
	_vapor.stop()
	_fumaca.emitting = false


func _posicionar() -> void:
	for c in carros:
		var no: Node3D = c["no"]
		var meio := s_frente - sentido * float(c["meio"])
		var eixo := float(c["meia"]) * 0.7
		var fr := linha.ponto(meio + sentido * eixo)
		var tr := linha.ponto(meio - sentido * eixo)
		var d := fr - tr
		if d.length() < 0.01:
			continue
		no.global_transform = Transform3D(Ferrovia.base_ao_longo(d), (fr + tr) * 0.5)
	_girar_rodas(sentido * s_frente)


func _tem_modelos() -> bool:
	for n: String in CARROS_MODELO:
		if not Modelos.tem("cenario/" + n):
			return false
	return true


## O carro do Blender dentro do nó do carro (a frente em +Z), com o topo do trilho em y = 0; guarda as
## rodas e as bielas para girar.
func _carro_modelo(no: Node3D, k: int) -> void:
	var m := Modelos.criar_sem_giro("cenario/" + str(CARROS_MODELO[k]))
	m.position.y = -CHAO_MODELO
	no.add_child(m)
	for n: Node in m.find_children("roda_*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var tam := mi.get_aabb().size
		_rodas_giram.append({"no": mi, "raio": maxf(tam.y, tam.z) * 0.5})
	for n: Node in m.find_children("biela_*", "MeshInstance3D", true, false):
		_bielas.append({"no": n, "base": (n as Node3D).position})


## Gira as rodas pela distância andada (rolam sem deslizar) e leva as bielas junto: a ponta da biela anda
## na circunferência da manivela, presa à roda motriz.
func _girar_rodas(andado: float) -> void:
	for r in _rodas_giram:
		(r["no"] as Node3D).rotation.x = fposmod(andado / float(r["raio"]), TAU)
	if _bielas.is_empty():
		return
	var fi := fposmod(andado / RAIO_MOTRIZ, TAU)
	var dy := -MANIVELA * sin(fi)
	var dz := MANIVELA * (cos(fi) - 1.0)
	for bl in _bielas:
		(bl["no"] as Node3D).position = (bl["base"] as Vector3) + Vector3(0.0, dy, dz)


## O apito: ao sair do túnel, e quando chega perto de quem está na linha.
func _avisar(jogador: Vector3) -> void:
	if _apitou_saida != partida_atual:
		var saiu := (s_frente - linha.boca(true)) if sentido > 0 else (linha.boca(false) - s_frente)
		if saiu > 0.0 and saiu < 30.0:
			_apitou_saida = partida_atual
			_apito.play()
	var perto := linha.s_perto(jogador, _jogador_i)
	_jogador_i = int(perto["i"])
	if float(perto["dist"]) > 120.0:
		return
	var falta := (float(perto["s"]) - s_frente) * sentido   # > 0: o trem vem vindo
	if falta < APITO_LONGE and falta > APITO_LONGE - 60.0 and _apitou != partida_atual:
		_apitou = partida_atual
		_apito.play()
	elif falta < APITO_PERTO and falta > 10.0 and _apitou_perto != partida_atual and float(perto["dist"]) < 6.0:
		_apitou_perto = partida_atual
		_apito.play()


## O trem pega quem está nesse ponto? (o corpo do trem, com uma folga pequena)
func atinge(p: Vector3) -> bool:
	if not ativo:
		return false
	for c in carros:
		var no: Node3D = c["no"]
		var lp := no.global_transform.affine_inverse() * p
		if absf(lp.x) < MEIA_LARGURA and absf(lp.z) < float(c["meia"]) + 0.3 and lp.y > -1.0 and lp.y < 4.5:
			return true
	return false


## Distância (na linha) da frente do trem até um ponto, só se o trem vem vindo; senão -1.
func vem_vindo(p: Vector3) -> float:
	if not ativo:
		return -1.0
	var perto := linha.s_perto(p, _jogador_i)
	var falta := (float(perto["s"]) - s_frente) * sentido
	return falta if falta > 0.0 else -1.0


# ---------------------------------------------------------------- malha
# Os carros são montados com a frente em +Z e o chão (topo do trilho) em y = 0.

func _rodas(b: MeshBuf, zs: Array, r: float, col: Color) -> void:
	for z: float in zs:
		for sd in [-1.0, 1.0]:
			var x: float = 0.62 * sd
			Props.tube(b, PackedVector3Array([Vector3(x - 0.07, r, z), Vector3(x + 0.07, r, z)]), r, col, 14)
			Props.tube(b, PackedVector3Array([Vector3(x + 0.07 * sd, r, z), Vector3(x + 0.1 * sd, r, z)]), r * 0.3, LATAO, 8)


## Locomotiva a vapor: caldeira preta com cintas de latão, chaminé alargada,
## domo de vapor, cabine, limpa-trilhos vermelho e as rodas motrizes ligadas
## pela biela.
func _loco(b: MeshBuf, ln: float) -> void:
	var m := ln * 0.5
	# Chassi.
	Props.box(b, Vector3(0, 0.95, 0), Vector3(1.15, 0.18, m), VERMELHO)
	# Caldeira.
	var zc0 := -1.6
	var zc1 := m - 0.7
	Props.tube(b, PackedVector3Array([Vector3(0, 2.05, zc0), Vector3(0, 2.05, zc1)]), 0.88, PRETO, 16)
	Props.ell(b, Vector3(0, 2.05, zc1), Vector3(0.9, 0.9, 0.18), Color(0.12, 0.12, 0.13))
	for z in [zc0 + 0.4, zc0 + 2.2, zc0 + 4.0, zc1 - 0.2]:
		Props.tube(b, PackedVector3Array([Vector3(0, 2.05, z - 0.06), Vector3(0, 2.05, z + 0.06)]), 0.91, LATAO, 16)
	# Porta da caixa de fumaça (latão) na frente.
	Props.tube(b, PackedVector3Array([Vector3(0, 2.05, zc1 + 0.1), Vector3(0, 2.05, zc1 + 0.2)]), 0.5, COBRE, 12)
	# Chaminé alargada (a "boca de sino" do vapor).
	var zch := m - 1.6
	Props.tube(b, PackedVector3Array([Vector3(0, 2.8, zch), Vector3(0, 3.7, zch)]), 0.28, PRETO, 12)
	Props.tube(b, PackedVector3Array([Vector3(0, 3.7, zch), Vector3(0, 4.25, zch)]), 0.5, PRETO, 12)
	Props.tube(b, PackedVector3Array([Vector3(0, 4.2, zch), Vector3(0, 4.3, zch)]), 0.55, COBRE, 12)
	# Domo de vapor e areeiro.
	Props.ell(b, Vector3(0, 2.95, 0.6), Vector3(0.45, 0.5, 0.45), LATAO)
	Props.ell(b, Vector3(0, 2.9, -0.8), Vector3(0.35, 0.35, 0.35), PRETO)
	# Cabine.
	var zcab := -m + 1.3
	Props.box(b, Vector3(0, 2.3, zcab), Vector3(1.3, 1.25, 1.3), VERDE)
	Props.box(b, Vector3(0, 3.65, zcab), Vector3(1.5, 0.1, 1.55), PRETO)
	for sd in [-1.0, 1.0]:
		Props.box(b, Vector3(1.31 * sd, 2.75, zcab), Vector3(0.02, 0.4, 0.55), Color(0.05, 0.05, 0.05))
	Props.box(b, Vector3(0, 2.95, zcab + 1.31), Vector3(0.9, 0.3, 0.02), Color(0.05, 0.05, 0.05))
	# Cilindros a vapor dos lados e a biela.
	for sd in [-1.0, 1.0]:
		Props.tube(b, PackedVector3Array([Vector3(1.05 * sd, 1.1, m - 2.6), Vector3(1.05 * sd, 1.1, m - 1.4)]), 0.32, PRETO, 10)
		Props.box(b, Vector3(0.82 * sd, 0.75, -0.4), Vector3(0.04, 0.06, 2.0), LATAO)
	# Rodas: três pares motrizes grandes e o truque da frente.
	_rodas(b, [-2.2, -0.6, 1.0], 0.75, VERMELHO)
	_rodas(b, [m - 1.9, m - 1.0], 0.42, PRETO)
	# Limpa-trilhos (o "bigode" da frente) e a barra de choque.
	Props.box(b, Vector3(0, 0.95, m - 0.05), Vector3(1.2, 0.2, 0.08), VERMELHO)
	for q in 7:
		var x := -0.9 + q * 0.3
		Props.box(b, Vector3(x * 0.85, 0.5, m + 0.35), Vector3(0.04, 0.45, 0.04), PRETO, Basis(Vector3.RIGHT, 0.75))
	# Lanterna do farol (a carcaça; a luz é um nó à parte).
	Props.box(b, Vector3(0, 3.0, m + 0.0), Vector3(0.3, 0.3, 0.3), PRETO)


func _tender(b: MeshBuf, ln: float) -> void:
	var m := ln * 0.5
	Props.box(b, Vector3(0, 0.95, 0), Vector3(1.15, 0.15, m), VERMELHO)
	Props.box(b, Vector3(0, 1.9, 0), Vector3(1.25, 0.85, m - 0.2), VERDE)
	Props.box(b, Vector3(0, 2.8, -0.3), Vector3(1.05, 0.12, m - 0.6), Color(0.05, 0.05, 0.05))
	for q in 6:
		Props.ell(b, Vector3(-0.7 + (q % 3) * 0.7, 2.9, -1.5 + (q / 3) * 1.6), Vector3(0.5, 0.25, 0.6), Color(0.06, 0.06, 0.07))
	Props.box(b, Vector3(0, 1.9, m - 0.18), Vector3(1.26, 0.04, 0.04), LATAO)
	_rodas(b, [-m + 1.2, m - 1.2], 0.45, PRETO)


func _vagao(b: MeshBuf, ln: float, n: int) -> void:
	var m := ln * 0.5
	var cor := MADEIRA if n % 2 == 0 else Color(0.33, 0.12, 0.08)
	Props.box(b, Vector3(0, 0.95, 0), Vector3(1.2, 0.14, m), PRETO)
	Props.box(b, Vector3(0, 2.15, 0), Vector3(1.35, 1.1, m - 0.1), cor)
	Props.box(b, Vector3(0, 3.35, 0), Vector3(1.45, 0.12, m + 0.05), Color(0.2, 0.2, 0.21))
	Props.box(b, Vector3(0, 3.5, 0), Vector3(0.9, 0.1, m - 0.3), Color(0.24, 0.24, 0.25))
	# Janelas (acesas por dentro, cor quente) dos dois lados.
	var nj := 5
	for q in nj:
		var z := -m + 1.2 + q * (ln - 2.4) / (nj - 1)
		for sd in [-1.0, 1.0]:
			Props.box(b, Vector3(1.36 * sd, 2.4, z), Vector3(0.02, 0.35, 0.38), JANELA)
	# Frisos de latão.
	for sd in [-1.0, 1.0]:
		Props.box(b, Vector3(1.37 * sd, 1.6, 0), Vector3(0.02, 0.04, m - 0.1), LATAO)
	_rodas(b, [-m + 1.4, -m + 2.6, m - 2.6, m - 1.4], 0.42, PRETO)
