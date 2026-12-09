class_name EnigmaRelogio
extends Node3D
## Enigma da fenda da Fase 9: relógio congelado.
## Três ponteiros precisam parar na ordem 3, 1, 4.

signal resolvido

var feito := false
var ponteiros: Array[int] = [0, 0, 0]
var alvo: Array[int] = [3, 1, 4]
var noes: Array[Node3D] = []


func _ready() -> void:
	for k in 3:
		var no := Node3D.new()
		no.name = "Ponteiro%d" % (k + 1)
		no.position = Vector3(-1.8 + k * 1.8, 1.2, 0)
		add_child(no)
		var caixa := MeshInstance3D.new()
		var box := CylinderMesh.new()
		box.top_radius = 0.55
		box.bottom_radius = 0.55
		box.height = 0.08
		caixa.mesh = box
		caixa.material_override = Rig.mat(Color(0.32, 0.38, 0.42), 0.8)
		no.add_child(caixa)
		var ponteiro := MeshInstance3D.new()
		var barra := BoxMesh.new()
		barra.size = Vector3(0.06, 0.08, 0.58)
		ponteiro.mesh = barra
		ponteiro.position.z = -0.28
		no.add_child(ponteiro)
		noes.append(no)
	_arrumar()


func esta_resolvido() -> bool:
	for k in 3:
		if ponteiros[k] != alvo[k]:
			return false
	return true


func girar(i: int) -> void:
	if feito or i < 0 or i >= 3:
		return
	ponteiros[i] = (ponteiros[i] + 1) % 12
	_arrumar()
	if esta_resolvido():
		feito = true
		resolvido.emit()


func _arrumar() -> void:
	for k in noes.size():
		noes[k].rotation.y = deg_to_rad(float(ponteiros[k] * 30))


func clicar(tela: Vector2, cam: Camera3D) -> void:
	var distancia := cam.get_viewport().get_visible_rect().size.y * 0.075
	var melhor := -1
	for k in noes.size():
		var d := cam.unproject_position(noes[k].global_position).distance_to(tela)
		if d < distancia:
			distancia = d
			melhor = k
	if melhor >= 0:
		girar(melhor)


static func instrucao() -> String:
	return "Gire os três ponteiros até 3, 1 e 4. A ordem congela o padrão da batalha."


func status_texto() -> String:
	if feito:
		return "Relógio congelado"
	return "Ordem atual: %d, %d, %d" % [ponteiros[0], ponteiros[1], ponteiros[2]]
