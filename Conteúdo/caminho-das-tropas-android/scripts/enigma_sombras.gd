class_name EnigmaSombras
extends Node3D
## O enigma da fenda da Fase 7: "Sombras de Pedra".
## Três espelhos projetam uma silhueta da parede. Girar os espelhos até
## alinhar os três feixes resolve o enigma.

signal resolvido

const ESPELHO := [
	{"nome": "Taça", "alvo": 1},
	{"nome": "Camelo", "alvo": 3},
	{"nome": "Bota", "alvo": 2}
]

var espelhos: Array[Dictionary] = []
var feito := false


func _ready() -> void:
	for k in ESPELHO.size():
		var d := ESPELHO[k] as Dictionary
		var no := Node3D.new()
		no.name = str(d["nome"])
		no.position = Vector3(-1.8 + k * 1.8, 1.2, 0.0)
		add_child(no)
		var frame := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(1.2, 1.8, 0.08)
		frame.mesh = box
		frame.material_override = Rig.mat(Color(0.12, 0.26, 0.28), 0.6)
		no.add_child(frame)
		var alvo := Label3D.new()
		alvo.text = "%s  ←  %d" % [str(d["nome"]), int(d["alvo"])]
		alvo.font_size = 28
		alvo.pixel_size = 0.002
		alvo.position = Vector3(0, 1.15, 0.15)
		alvo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		no.add_child(alvo)
		espelhos.append({"node": no, "angulo": k % 4, "alvo": int(d["alvo"]), "rotulo": alvo})
	_arrumar()


func esta_resolvido() -> bool:
	for e in espelhos:
		if int(e["angulo"]) != int(e["alvo"]):
			return false
	return true


func girar(i: int) -> void:
	if feito or i < 0 or i >= espelhos.size():
		return
	var e := espelhos[i]
	e["angulo"] = (int(e["angulo"]) + 1) % 4
	espelhos[i] = e
	_arrumar()
	if esta_resolvido():
		feito = true
		resolvido.emit()


func _arrumar() -> void:
	for i in espelhos.size():
		var e := espelhos[i]
		var no := e["node"] as Node3D
		no.rotation.y = deg_to_rad(float(int(e["angulo"]) * 45))
		(e["rotulo"] as Label3D).text = "%s  ←  %d" % [ESPELHO[i]["nome"], int(e["alvo"])]


func clicar(tela: Vector2, cam: Camera3D) -> void:
	var melhor := -1
	var distancia := cam.get_viewport().get_visible_rect().size.y * 0.075
	for i in espelhos.size():
		var no := espelhos[i]["node"] as Node3D
		var p := cam.unproject_position(no.global_position)
		var d := p.distance_to(tela)
		if d < distancia:
			distancia = d
			melhor = i
	if melhor >= 0:
		girar(melhor)


static func instrucao() -> String:
	return "Gire os três espelhos até a direção indicada. Toque em Taça, Camelo e Bota para alinhar a silhueta."


func status_texto() -> String:
	if feito:
		return "Sombras alinhadas"
	var certas := 0
	for e in espelhos:
		if int(e["angulo"]) == int(e["alvo"]):
			certas += 1
	return "%d de 3 sombras alinhadas" % certas
