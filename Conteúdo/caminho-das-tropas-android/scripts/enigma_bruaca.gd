class_name EnigmaBruaca
extends Node3D
## O enigma da fenda da Fase 1: o Equilíbrio da Bruaca (Documento do Jogo §6.2).
##
## A cangalha está num cavalete e funciona como balança: uma bruaca de couro
## de cada lado. No couro estendido no chão estão as cargas — sal, charque,
## ferramentas, a panela, a rapadura. O jogador põe tudo nas bruacas, e a
## carga tem de ir **igual dos dois lados** (carga torta machuca o lombo da
## mula). O peso de cada carga não aparece: a cangalha pende para o lado mais
## pesado, e é olhando para ela que o jogador acerta.
##
## Toque numa carga para pegar; toque numa bruaca (ou no couro) para largar.

signal resolvido

## As cargas: o peso vai em arrobas (1 arroba ≈ 15 kg). Somam 12: 6 de cada lado.
const CARGAS := [
	{"id": "sal_grande", "nome": "Saco de sal", "peso": 3},
	{"id": "sal", "nome": "Saquinho de sal", "peso": 2},
	{"id": "charque", "nome": "Manta de charque", "peso": 2},
	{"id": "charque_pequeno", "nome": "Charque miúdo", "peso": 1},
	{"id": "ferramentas", "nome": "Machado e enxada", "peso": 2},
	{"id": "panela", "nome": "Panela de ferro", "peso": 1},
	{"id": "rapadura", "nome": "Rapadura na palha", "peso": 1},
]

const CHAO := "chao"
const ESQ := "esq"
const DIR := "dir"

## Onde ficam as coisas (o enigma olha para +Z, onde está a câmera).
const BRACO_Y := 1.32       ## a altura do eixo da cangalha
const BRUACA_X := 0.98      ## a distância de cada bruaca até o eixo
const COURO_Z := 1.23       ## o couro com as cargas, na frente do cavalete
## Onde cada carga repousa no couro (x, z): são as posições do Blender (Equilibrio-da-Bruaca.blend).
const CHAO_POS := {
	"sal_grande": Vector2(-0.99, 1.50), "sal": Vector2(-0.54, 1.54), "charque": Vector2(0.02, 1.53),
	"charque_pequeno": Vector2(0.51, 1.55), "ferramentas": Vector2(-0.67, 0.98),
	"panela": Vector2(0.11, 1.01), "rapadura": Vector2(0.85, 1.26),
}
const INCLINA := 0.055      ## quanto a cangalha pende por arroba de diferença
const INCLINA_MAX := 0.32

var itens: Array[Dictionary] = []
var selecionado := -1
var feito := false

var _braco: Node3D
var _bruacas := {}          ## "esq"/"dir" -> Node3D (pendurada no braço)
var _luz_sel: OmniLight3D
var _angulo := 0.0
var _aviso := ""


func _ready() -> void:
	_montar_cavalete()
	_montar_couro()
	_luz_sel = OmniLight3D.new()
	_luz_sel.light_color = Color(1.0, 0.8, 0.4)
	_luz_sel.light_energy = 1.6
	_luz_sel.omni_range = 0.9
	_luz_sel.visible = false
	add_child(_luz_sel)
	for k in CARGAS.size():
		var c := CARGAS[k] as Dictionary
		var n := _carga(str(c["id"]))
		n.name = "Carga_" + str(c["id"])
		add_child(n)
		var rotulo := Label3D.new()
		rotulo.text = str(c["nome"])
		rotulo.font_size = 32
		rotulo.pixel_size = 0.0016
		rotulo.outline_size = 10
		rotulo.modulate = Color(1.0, 0.93, 0.78)
		rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		rotulo.no_depth_test = true
		rotulo.position = Vector3(0, -0.06, 0.22)
		n.add_child(rotulo)
		itens.append({"id": c["id"], "nome": c["nome"], "peso": int(c["peso"]), "node": n, "lugar": CHAO, "rotulo": rotulo})
	_arrumar()


func _process(delta: float) -> void:
	var p := pesos()
	var alvo := clampf(-(p.y - p.x) * INCLINA, -INCLINA_MAX, INCLINA_MAX)
	_angulo = lerpf(_angulo, alvo, 1.0 - exp(-4.0 * delta))
	_braco.rotation.z = _angulo
	# As bruacas pendem retas (são penduradas: não giram com a cangalha).
	for lado in _bruacas:
		(_bruacas[lado] as Node3D).rotation.z = -_angulo


# ---------------------------------------------------------------- regras

## O peso de cada lado: x = esquerda, y = direita (em arrobas).
func pesos() -> Vector2i:
	var e := 0
	var d := 0
	for it in itens:
		if it["lugar"] == ESQ:
			e += int(it["peso"])
		elif it["lugar"] == DIR:
			d += int(it["peso"])
	return Vector2i(e, d)


func no_chao() -> int:
	var n := 0
	for it in itens:
		if it["lugar"] == CHAO:
			n += 1
	return n


## Resolvido: nada ficou no couro e os dois lados pesam igual.
func esta_resolvido() -> bool:
	var p := pesos()
	return no_chao() == 0 and p.x == p.y


## Põe a carga i num lugar ("chao", "esq" ou "dir").
func mover(i: int, lugar: String) -> void:
	if feito or i < 0 or i >= itens.size() or not lugar in [CHAO, ESQ, DIR]:
		return
	itens[i]["lugar"] = lugar
	selecionado = -1
	_aviso = ""
	_arrumar()
	if esta_resolvido():
		feito = true
		resolvido.emit()


## Um toque na tela (o mouse ou o dedo): pega ou larga uma carga.
func clicar(tela: Vector2, cam: Camera3D) -> void:
	if feito:
		return
	var alvo := _alvo_na_tela(tela, cam)
	if alvo.begins_with("item:"):
		var i := int(alvo.substr(5))
		if selecionado == i:
			selecionado = -1   # tocou de novo: solta a mão
		elif selecionado >= 0 and itens[i]["lugar"] != CHAO and itens[i]["lugar"] != itens[selecionado]["lugar"]:
			# Com uma carga na mão, tocar numa carga dentro de uma bruaca é
			# escolher aquela bruaca.
			mover(selecionado, str(itens[i]["lugar"]))
			return
		else:
			selecionado = i
		_arrumar()
	elif alvo in [ESQ, DIR, CHAO] and selecionado >= 0:
		mover(selecionado, alvo)
	elif alvo in [ESQ, DIR]:
		_aviso = "Primeiro pegue uma carga no couro."


## O que está sob o toque: "item:k", "esq", "dir", "chao" ou "".
func _alvo_na_tela(tela: Vector2, cam: Camera3D) -> String:
	var raio := cam.get_viewport().get_visible_rect().size.y * 0.075
	var melhor := ""
	var melhor_d := raio
	for k in itens.size():
		var n := itens[k]["node"] as Node3D
		var p := n.global_position + Vector3(0, 0.12, 0)
		if cam.is_position_behind(p):
			continue
		var d := cam.unproject_position(p).distance_to(tela)
		if d < melhor_d:
			melhor_d = d
			melhor = "item:%d" % k
	if melhor != "":
		return melhor
	# As bruacas e o couro são alvos grandes: vale tocar perto deles.
	var grandes := {
		ESQ: (_bruacas[ESQ] as Node3D).global_position + Vector3(0, -0.45, 0),
		DIR: (_bruacas[DIR] as Node3D).global_position + Vector3(0, -0.45, 0),
		CHAO: to_global(Vector3(0, 0.05, COURO_Z)),
	}
	melhor_d = raio * 2.6
	for nome in grandes:
		var d := cam.unproject_position(grandes[nome]).distance_to(tela)
		if d < melhor_d:
			melhor_d = d
			melhor = nome
	return melhor


## O texto de baixo: o que o jogador está fazendo e como está a carga.
func status_texto() -> String:
	if feito:
		return "A carga está igual dos dois lados. A mula agradece!"
	if _aviso != "":
		return _aviso
	if selecionado >= 0:
		return "Levando: %s. Toque numa bruaca para pôr (ou no couro para devolver)." % str(itens[selecionado]["nome"])
	var faltam := no_chao()
	var p := pesos()
	if faltam > 0:
		if faltam == itens.size():
			return "Toque numa carga para pegar; depois, toque numa bruaca para pôr nela."
		return "Ainda há %d %s no couro." % [faltam, "carga" if faltam == 1 else "cargas"]
	var lado := "esquerda" if p.x > p.y else "direita"
	return "A cangalha pende para a %s: assim a mula ia mancar. Troque alguma carga de lado." % lado


## A instrução de cima, que conta o que é a bruaca e a cangalha.
static func instrucao() -> String:
	return "A cangalha vai no lombo da mula, com uma bruaca de couro de cada lado.\nPonha toda a carga nas bruacas — e igual dos dois lados."


# ---------------------------------------------------------------- arrumação

## Põe cada carga no seu lugar: no couro, em fila; nas bruacas, empilhadas.
func _arrumar() -> void:
	var fila := 0
	var pilha := {ESQ: 0, DIR: 0}
	for k in itens.size():
		var it := itens[k]
		var n := it["node"] as Node3D
		var lugar := str(it["lugar"])
		var rotulo := it["rotulo"] as Label3D
		if lugar == CHAO:
			if n.get_parent() != self:
				n.reparent(self, false)
			var pos: Vector2 = CHAO_POS[str(it["id"])]
			n.position = Vector3(pos.x, 0.0, pos.y)
			n.rotation = Vector3.ZERO
			n.scale = Vector3.ONE
			rotulo.visible = true
			fila += 1
		else:
			var b := _bruacas[lugar] as Node3D
			if n.get_parent() != b:
				n.reparent(b, false)
			var j := int(pilha[lugar])
			pilha[lugar] = j + 1
			# Em cima da boca da bruaca, em camadas (a carga aparece por cima).
			n.position = Vector3((float(j % 3) - 1.0) * 0.15, -0.42 + floorf(j / 3.0) * 0.13, (0.05 if j % 2 == 0 else -0.06))
			n.rotation = Vector3(0, float(j) * 0.7, 0)
			n.scale = Vector3.ONE * 0.62
			rotulo.visible = false
		if k == selecionado:
			n.position.y += 0.16
	_luz_sel.visible = selecionado >= 0
	if selecionado >= 0:
		var sn := itens[selecionado]["node"] as Node3D
		_luz_sel.global_position = sn.global_position + Vector3(0, 0.35, 0.1)


# ---------------------------------------------------------------- peças

func _montar_cavalete() -> void:
	if _montar_cavalete_modelado():
		return
	var b := MeshBuf.new()
	var madeira := Color(0.45, 0.32, 0.2)
	# O cavalete: dois pés em A e a trave de cima.
	for sz in [-0.32, 0.32]:
		for sx in [-1.0, 1.0]:
			Props.box(b, Vector3(sx * 0.2, 0.55, sz), Vector3(0.04, 0.58, 0.04), madeira.darkened(0.1), Basis(Vector3.FORWARD, -sx * 0.32))
	Props.box(b, Vector3(0, 1.1, 0), Vector3(0.06, 0.05, 0.42), madeira)
	add_child(Props._node(b))

	# A cangalha: duas forquilhas de madeira e as travessas; ela gira no eixo.
	_braco = Node3D.new()
	_braco.name = "Cangalha"
	_braco.position = Vector3(0, BRACO_Y, 0)
	add_child(_braco)
	var c := MeshBuf.new()
	var cang := Color(0.5, 0.36, 0.22)
	for sz in [-0.22, 0.22]:
		var arco := PackedVector3Array()
		for k in 9:
			var a := PI * float(k) / 8.0
			arco.append(Vector3(cos(a) * 0.32, -0.25 + sin(a) * 0.22, sz))
		Props.tube(c, arco, 0.035, cang, 6)
	# as travessas, que vão até as pontas onde as bruacas ficam penduradas
	for sz in [-0.2, 0.2]:
		Props.tube(c, PackedVector3Array([Vector3(-BRUACA_X - 0.08, -0.04, sz), Vector3(BRUACA_X + 0.08, -0.04, sz)]), 0.03, cang.darkened(0.15), 6)
	# o eixo de ferro no alto do cavalete
	Props.ell(c, Vector3(0, -0.2, 0), Vector3(0.05, 0.05, 0.3), Color(0.25, 0.24, 0.23))
	_braco.add_child(Props._node(c))

	for lado in [ESQ, DIR]:
		var sx := -1.0 if lado == ESQ else 1.0
		var gancho := Node3D.new()
		gancho.name = "Bruaca_" + lado
		gancho.position = Vector3(sx * BRUACA_X, -0.04, 0)
		_braco.add_child(gancho)
		_bruacas[lado] = gancho
		gancho.add_child(_bruaca())


## O cavalete, a cangalha e os dois cestos feitos no Blender (Equilibrio-da-Bruaca.blend).
## Devolve false se faltar algum, e aí vale a montagem por código.
func _montar_cavalete_modelado() -> bool:
	var cav := Modelos.criar_sem_giro("objetos/bruaca_cavalete")
	var cang := Modelos.criar_sem_giro("objetos/bruaca_cangalha")
	var cestos := {ESQ: Modelos.criar_sem_giro("objetos/bruaca_cesto_esq"), DIR: Modelos.criar_sem_giro("objetos/bruaca_cesto_dir")}
	if cav == null or cang == null or cestos[ESQ] == null or cestos[DIR] == null:
		return false
	add_child(cav)
	_braco = Node3D.new()
	_braco.name = "Cangalha"
	_braco.position = Vector3(0, BRACO_Y, 0)
	add_child(_braco)
	_braco.add_child(cang)
	for lado in [ESQ, DIR]:
		var gancho := Node3D.new()
		gancho.name = "Bruaca_" + lado
		gancho.position = Vector3((-1.0 if lado == ESQ else 1.0) * BRUACA_X, 0, 0)
		_braco.add_child(gancho)
		_bruacas[lado] = gancho
		gancho.add_child(cestos[lado])
	return true


## A bruaca: a mala de couro cru, com o pelo para fora, as correias e a boca aberta.
func _bruaca() -> Node3D:
	var b := MeshBuf.new()
	var couro := Color(0.55, 0.38, 0.22)
	var pelo := Color(0.68, 0.55, 0.38)
	Props.box(b, Vector3(0, -0.5, 0), Vector3(0.27, 0.24, 0.2), couro)
	Props.box(b, Vector3(0, -0.5, 0.205), Vector3(0.22, 0.19, 0.01), pelo)   # o pelo do couro cru
	Props.box(b, Vector3(0, -0.5, -0.205), Vector3(0.22, 0.19, 0.01), pelo)
	# a borda da boca, mais escura, e as correias até a cangalha
	Props.box(b, Vector3(0, -0.27, 0), Vector3(0.28, 0.02, 0.21), couro.darkened(0.3))
	for sx in [-0.2, 0.2]:
		Props.tube(b, PackedVector3Array([Vector3(sx, -0.27, 0), Vector3(sx * 0.4, 0.0, 0)]), 0.012, Color(0.3, 0.2, 0.12), 4)
	return Props._node(b)


func _montar_couro() -> void:
	var modelo := Modelos.criar_sem_giro("objetos/bruaca_couro")
	if modelo != null:
		add_child(modelo)
		return
	var b := MeshBuf.new()
	# O couro estendido no chão, onde as cargas esperam.
	Props.ell(b, Vector3(0, 0.0, COURO_Z), Vector3(1.75, 0.02, 0.36), Color(0.52, 0.36, 0.22))
	add_child(Props._node(b))


## A peça de cada carga, feita por código (ou o modelo do Blender, se houver
## art/modelos/objetos/bruaca_<id>).
func _carga(id: String) -> Node3D:
	var m := Modelos.criar_sem_giro("objetos/bruaca_" + id)
	if m != null:
		var raiz := Node3D.new()
		raiz.add_child(m)
		return raiz
	var b := MeshBuf.new()
	match id:
		"sal_grande", "sal":
			var s := 1.0 if id == "sal_grande" else 0.75
			var pano := Color(0.86, 0.84, 0.78)
			Props.ell(b, Vector3(0, 0.15 * s, 0), Vector3(0.15, 0.16, 0.12) * s, pano)
			Props.ell(b, Vector3(0, 0.31 * s, 0), Vector3(0.05, 0.035, 0.05) * s, pano.darkened(0.1))
			Props.tube(b, Props._arc(Vector3(0, 0.29 * s, 0), 0.055 * s, 0.0, TAU, 10), 0.01, Color(0.45, 0.3, 0.15), 4)
		"charque", "charque_pequeno":
			var s := 1.0 if id == "charque" else 0.7
			var carne := Color(0.5, 0.16, 0.1)
			for k in 3:
				Props.box(b, Vector3(0, 0.025 + k * 0.035, 0) * s, Vector3(0.17, 0.016, 0.11) * s, carne.lightened(0.06 * k), Basis(Vector3.UP, k * 0.25))
				Props.box(b, Vector3(0.05, 0.04 + k * 0.035, 0.0) * s, Vector3(0.03, 0.012, 0.1) * s, Color(0.88, 0.8, 0.66), Basis(Vector3.UP, k * 0.25))
		"ferramentas":
			var cabo := Color(0.5, 0.37, 0.24)
			var ferro := Color(0.32, 0.32, 0.33)
			Props.tube(b, PackedVector3Array([Vector3(-0.2, 0.03, -0.08), Vector3(0.2, 0.03, 0.08)]), 0.016, cabo, 5)
			Props.box(b, Vector3(0.2, 0.04, 0.08), Vector3(0.025, 0.03, 0.07), ferro, Basis(Vector3.UP, -0.38))
			Props.tube(b, PackedVector3Array([Vector3(-0.2, 0.06, 0.1), Vector3(0.2, 0.06, -0.1)]), 0.016, cabo.darkened(0.1), 5)
			Props.box(b, Vector3(-0.21, 0.07, 0.11), Vector3(0.06, 0.05, 0.012), ferro, Basis(Vector3.UP, 0.45))
		"panela":
			var ferro := Color(0.14, 0.13, 0.13)
			Props.ell(b, Vector3(0, 0.1, 0), Vector3(0.13, 0.09, 0.13), ferro)
			Props.tube(b, Props._arc(Vector3(0, 0.17, 0), 0.125, 0.0, TAU, 14), 0.012, ferro, 4)
			var alca := PackedVector3Array()
			for k in 9:
				var a := PI * k / 8.0
				alca.append(Vector3(cos(a) * 0.12, 0.17 + sin(a) * 0.1, 0))
			Props.tube(b, alca, 0.006, Color(0.3, 0.3, 0.3), 4)
		"rapadura":
			Props.box(b, Vector3(0, 0.05, 0), Vector3(0.11, 0.05, 0.07), Color(0.72, 0.62, 0.36))   # a palha
			Props.box(b, Vector3(0, 0.1, 0), Vector3(0.07, 0.012, 0.07), Color(0.42, 0.24, 0.1))    # a rapadura aparecendo
			Props.tube(b, PackedVector3Array([Vector3(0, 0.0, -0.075), Vector3(0, 0.105, -0.075), Vector3(0, 0.105, 0.075), Vector3(0, 0.0, 0.075)]), 0.006, Color(0.4, 0.3, 0.16), 4)
		_:
			Props.box(b, Vector3(0, 0.1, 0), Vector3(0.12, 0.1, 0.1), Color(0.5, 0.4, 0.3))
	return Props._node(b)
