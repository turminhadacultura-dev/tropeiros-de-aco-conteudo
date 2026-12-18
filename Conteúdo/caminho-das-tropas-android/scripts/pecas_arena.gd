extends Node3D
## Peças da última toca. As posições ficam fixas na clareira enquanto o chefe se move.
const MADEIRA := Color("74432a")
const COBRE := Color("ce8844")
const OURO := Color("ffcc66")
const FERRO := Color("39434b")
const NOMES := {
	5: ["Jangada", "Jangada", "Jangada"],
	6: ["Pedrinhas", "Pedrinhas", "Pedrinhas"],
	7: ["Espelho", "Espelho", "Espelho"],
	8: ["Sino", "Janela Azul", "Relógio"],
	9: ["Fogueira", "Fogueira", "Fogueira"],
	10: ["Espora", "Caldeira", "Reflexo", "Lobo"]
}
var fase: int
var pecas: Array[MeshInstance3D] = []
var rotulos: Array[Label3D] = []
var usados := {}
var fogos: Array[Vector3] = []
var chamas: Array[Node3D] = []
var feixe: MeshInstance3D


func montar(f: int, centro: Vector3, rumo: Vector3, mundo: WorldGen) -> void:
	fase = f
	var total: int = NOMES[f].size()
	for i in total:
		var ang := TAU * (float(i) + 0.5) / total
		var p := centro + rumo.rotated(Vector3.UP, ang) * (8.0 if f != 10 else 6.5)
		p.y = mundo.height_at(p.x, p.z)
		var n := MeshInstance3D.new()
		add_child(n)
		n.mesh = _modelo(f, i)
		n.global_position = p
		n.look_at(Vector3(centro.x, p.y, centro.z))
		pecas.append(n)
		var l := Label3D.new()
		l.text = NOMES[f][i]
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.font_size = 36
		l.outline_size = 8
		l.modulate = OURO
		l.position.y = 2.65 if f in [7,8] else 1.25
		n.add_child(l)
		rotulos.append(l)
	hide()


func _modelo(f: int, i: int) -> ArrayMesh:
	var b := MeshBuf.new()
	match f:
		5:
			for k in range(-1, 2):
				Props.ell(b, Vector3(k*0.42,0.28,0), Vector3(0.24,0.26,1.45), MADEIRA)
			for z in [-0.75,0.75]:
				b.box(Vector3(0,0.31,z),Vector3(0.67,0.25,0.045),Basis(),OURO)
		6:
			for k in 6:
				Props.ell(b, Vector3(cos(k)*0.31,0.17,sin(k)*0.3),Vector3(0.22,0.21,0.2),Color("ad9276"))
		7,8:
			for x in [-0.55,0.55]:
				b.box(Vector3(x,1,0),Vector3(0.09,1.1,0.1),Basis(),MADEIRA)
			b.box(Vector3(0,2.1,0),Vector3(0.78,0.1,0.16),Basis(),COBRE)
			if f == 7:
				Props.ell(b,Vector3(0,1.35,0),Vector3(0.58,0.72,0.15),OURO)
				Props.ell(b,Vector3(0,1.35,-0.09),Vector3(0.5,0.62,0.12),Color("a7e3ee"))
			elif i == 0:
				Props.ell(b,Vector3(0,1.52,0),Vector3(0.39,0.58,0.39),COBRE)
				Props.ell(b,Vector3(0,1.14,0),Vector3(0.51,0.12,0.51),OURO)
				Props.ell(b,Vector3(0,0.96,0),Vector3.ONE*0.13,FERRO)
			elif i == 1:
				b.box(Vector3(0,1.4,0),Vector3(0.52,0.62,0.045),Basis(),Color("1675b3"))
				b.box(Vector3(0,1.4,-0.08),Vector3(0.54,0.04,0.04),Basis(),OURO)
				b.box(Vector3(0,1.4,-0.08),Vector3(0.04,0.63,0.04),Basis(),OURO)
			else:
				Props.ell(b,Vector3(0,1.4,0),Vector3(0.55,0.55,0.1),Color("ffebbb"))
				b.box(Vector3(0,1.61,-0.12),Vector3(0.03,0.21,0.035),Basis(),FERRO)
				b.box(Vector3(0.15,1.4,-0.12),Vector3(0.18,0.03,0.035),Basis(),FERRO)
		9:
			for k in 8:
				Props.ell(b,Vector3(cos(k*PI/4)*0.68,0.13,sin(k*PI/4)*0.68),Vector3(0.26,0.2,0.25),FERRO)
			for k in 3:
				b.box(Vector3(0,0.23+k*0.09,0),Vector3(0.54,0.09,0.11),Basis(Vector3.UP,k*PI/3),MADEIRA)
		10:
			for k in 12:
				var a := k * TAU / 12
				b.box(Vector3(cos(a),0.1,sin(a)),Vector3(0.1,0.12,0.24),Basis(Vector3.UP,-a),Color("6be3de"))
			Props.ell(b,Vector3.UP*0.45,Vector3(0.22,0.48,0.22),OURO)
	return b.to_mesh(Props.vc_mat())


func perto(p: Vector3, alcance: float, frente := Vector3.ZERO) -> int:
	var melhor := -1
	for k in pecas.size():
		if usados.has(k):
			continue
		var d := (pecas[k].global_position - p).slide(Vector3.UP)
		if d.length() > alcance or (frente != Vector3.ZERO and d.normalized().dot(frente) < 0.72):
			continue
		melhor = k
		alcance = d.length()
	return melhor


func gastar(i: int) -> void:
	usados[i] = true
	rotulos[i].hide()
	if fase != 9:
		pecas[i].hide()


func acender(p: Vector3) -> void:
	fogos.append(p)
	var b := MeshBuf.new()
	for k in range(-1,2):
		Props.ell(b,Vector3(k*0.19,0.62,0),Vector3(0.21,0.66-abs(k)*0.24,0.22),Color("ff7927"))
	Props.ell(b,Vector3(0,0.54,0),Vector3(0.27,0.45,0.28),Color("ffe672"))
	var fogo := MeshInstance3D.new()
	fogo.mesh = b.to_mesh(Props.vc_mat())
	add_child(fogo)
	chamas.append(fogo)
	fogo.global_position = p
	var aro := TorusMesh.new()
	aro.inner_radius = 3.91
	aro.outer_radius = 4.0
	var borda := MeshInstance3D.new()
	borda.mesh = aro
	borda.material_override = Rig.mat(OURO,0.8)
	fogo.add_child(borda)
	borda.position.y = 0.15


func apagar_fogueiras() -> void:
	for chama in chamas:
		chama.queue_free()
	chamas.clear()
	fogos.clear()
	usados.clear()
	for l in rotulos:
		l.show()


func quente(p: Vector3) -> bool:
	for q in fogos:
		if q.distance_squared_to(p) <= 16.0:
			return true
	return false


func refletir(i: int, alvo: Vector3) -> void:
	var a := pecas[i].global_position + Vector3.UP*1.35
	pecas[i].look_at(Vector3(alvo.x,a.y,alvo.z))
	var luz := BoxMesh.new()
	luz.size = Vector3(0.07,0.07,a.distance_to(alvo))
	feixe = MeshInstance3D.new()
	feixe.mesh = luz
	var m := Rig.mat(OURO,0.5)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	feixe.material_override = m
	add_child(feixe)
	feixe.global_position = (a+alvo)*0.5
	feixe.look_at(alvo)
	var t := feixe.create_tween()
	t.tween_interval(1.2)
	t.tween_callback(feixe.queue_free)
