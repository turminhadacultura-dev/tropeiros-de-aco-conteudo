class_name EnigmaTrilhaPedras
extends Node3D
## Enigma da fenda da Fase 3: girar as pedras até o caminho ancestral se unir.

signal resolvido

const ALVOS := [0, 0, 0]
const INICIAIS := [1, 3, 2]

var rotacoes: Array[int] = []
var feito := false
var _pecas: Array[Node3D] = []


func _ready() -> void:
	for i in ALVOS.size():
		var peca := Node3D.new()
		peca.name = "Pedra%d" % (i + 1)
		peca.position = Vector3(-1.28 + i * 1.28, 0.0, 0.0)
		var base := MeshInstance3D.new()
		var pedra := BoxMesh.new()
		pedra.size = Vector3(1.05, 0.2, 0.92)
		base.mesh = pedra
		base.material_override = Rig.mat(Color(0.39, 0.37, 0.32), 0.92)
		peca.add_child(base)
		var trilha := MeshInstance3D.new()
		var risco := BoxMesh.new()
		risco.size = Vector3(0.98, 0.025, 0.12)
		trilha.mesh = risco
		trilha.position.y = 0.112
		trilha.material_override = Rig.mat(Color(0.92, 0.72, 0.35), 0.72)
		peca.add_child(trilha)
		var numero := Label3D.new()
		numero.text = str(i + 1)
		numero.font_size = 30
		numero.pixel_size = 0.003
		numero.position = Vector3(0, 0.22, 0.28)
		numero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		peca.add_child(numero)
		add_child(peca)
		_pecas.append(peca)
		rotacoes.append(int(INICIAIS[i]))
	_arrumar()


func girar(i: int) -> void:
	if feito or i < 0 or i >= rotacoes.size():
		return
	rotacoes[i] = (rotacoes[i] + 1) % 4
	_arrumar()
	if esta_resolvido():
		feito = true
		resolvido.emit()


func esta_resolvido() -> bool:
	for i in ALVOS.size():
		if rotacoes[i] != int(ALVOS[i]):
			return false
	return true


func _arrumar() -> void:
	for i in _pecas.size():
		_pecas[i].rotation.y = float(rotacoes[i]) * PI * 0.5


func clicar(tela: Vector2, cam: Camera3D) -> void:
	var melhor := -1
	var distancia := cam.get_viewport().get_visible_rect().size.y * 0.09
	for i in _pecas.size():
		var no := _pecas[i]
		var ponto := no.global_position + Vector3(0, 0.18, 0)
		if cam.is_position_behind(ponto):
			continue
		var d := cam.unproject_position(ponto).distance_to(tela)
		if d < distancia:
			distancia = d
			melhor = i
	if melhor >= 0:
		girar(melhor)


static func instrucao() -> String:
	return "Gire cada pedra até os riscos dourados formarem um caminho contínuo entre os dois marcos."


func status_texto() -> String:
	if feito:
		return "A trilha ancestral está reconectada."
	var certas := 0
	for i in ALVOS.size():
		if rotacoes[i] == int(ALVOS[i]):
			certas += 1
	return "%d de 3 pedras alinhadas" % certas
