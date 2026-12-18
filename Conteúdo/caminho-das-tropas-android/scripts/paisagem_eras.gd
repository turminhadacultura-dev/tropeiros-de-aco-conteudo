extends RefCounted

const MADEIRA := Color("68422b")
const CAL := Color("edd7ab")
const TELHA := Color("a3482e")
const VIDRO := Color("ffcb6b")
const PEDRA := Color("857468")

static func montar(pai: Node3D, w: WorldGen) -> void:
	if w.forma == "vale":
		return
	for c in w.cordas:
		var b := MeshBuf.new()
		var a: Vector3 = c.base
		var z: Vector3 = c.topo
		var canto := Vector3(a.x, z.y, a.z)
		var lado := (z - canto).normalized().cross(Vector3.UP)
		for sinal in [-1, 1]:
			var off := lado * 0.65 * float(sinal)
			for p in [a, z, canto]:
				Props.box(b, p + off, Vector3(0.1, 1.6, 0.1), MADEIRA)
				Props.box(b, p + off + Vector3.UP * 1.35, Vector3(0.16, 0.16, 0.16), Color("e64925"))
			Props.tube(b, PackedVector3Array([a + off, canto + off, z + off]), 0.075, Color("f2c274"))
		for k in range(1, int(z.y - a.y) * 2):
			var p := a + Vector3.UP * k * 0.5
			Props.tube(b, PackedVector3Array([p - lado * 0.7, p + lado * 0.7]), 0.06, MADEIRA, 5)
		var eixo := Basis.looking_at(z - canto)
		var n := ceili(canto.distance_to(z) * 2)
		for k in n:
			Props.box(b, canto.lerp(z, float(k)/n), Vector3(0.84, 0.09, 0.24), MADEIRA, eixo)
		_publicar(pai, b, 220, true)
	if w.forma == "canion":
		_cachoeira(pai, w)
	if w.forma == "vila":
		_quarteiroes(pai, w)
	else:
		_marcos(pai, w)

static func _publicar(pai: Node3D, b: MeshBuf, alcance: float, solido: bool) -> void:
	if b.v.is_empty():
		return
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	mi.visibility_range_end = alcance
	mi.visibility_range_end_margin = 15
	pai.add_child(mi)
	if solido:
		mi.create_trimesh_collision()

static func _livre(w: WorldGen, p: Vector3, raio: float) -> bool:
	if not w.in_bounds(p.x, p.z, 24) or w.trail_dist_at(p.x, p.z) < raio + 6 or w.path_dist_at(p.x, p.z) < raio + 5:
		return false
	for q in w.site_points:
		if p.distance_to(q) < 32 + raio:
			return false
	for q in w.pouso_points:
		if p.distance_to(q) < 29 + raio:
			return false
	return p.y > w.water_level + 1 and w.normal_at(p.x, p.z).y > 0.94

static func _quarteiroes(pai: Node3D, w: WorldGen) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = w.seed_value
	var igreja := false
	for k in range(28, w.trail.size() - 15, 25):
		var b := MeshBuf.new()
		var rua := w.trail[k]
		for lado in [-1, 1]:
			for fileira in [23, 46, 71]:
				var x := rua.x + float(lado * fileira) + rng.randf_range(-1.5, 1.5)
				for lote in [-1, 0, 1]:
					var z: float = rua.z + lote * 10.5
					var p := Vector3(x, w.height_at(x,z), z)
					if not _livre(w, p, 8) or absf(z - w.stream_z) < 55:
						continue
					if absf(z) < 45 and fileira == 23:
						continue
					var templo: bool = not igreja and absf(z) < 70 and fileira == 46
					if templo:
						igreja = true
					_casa(b, p, float(lado), 6.5 if templo or rng.randf() < 0.25 else 3.5, templo, rng)
		_publicar(pai, b, 178, true)
	for q in w.trail:
		if absf(q.z) > 34:
			continue
		var fonte := q + Vector3.RIGHT * 20
		fonte.y = w.height_at(fonte.x, fonte.z)
		if not _livre(w, fonte, 4):
			continue
		var fonte_mesh := MeshBuf.new()
		Props.ell(fonte_mesh, fonte, Vector3(3.4, 0.82, 3.4), PEDRA)
		Props.ell(fonte_mesh, fonte + Vector3.UP * 0.56, Vector3(2.6, 0.34, 2.6), Color("578082"))
		Props.tube(fonte_mesh, PackedVector3Array([fonte, fonte + Vector3.UP*2.2]), 0.35, PEDRA)
		Props.ell(fonte_mesh, fonte + Vector3.UP*2, Vector3(1.4, 0.3, 1.4), PEDRA)
		for j in 8:
			var v := Vector3.RIGHT.rotated(Vector3.UP, j * TAU / 8)
			Props.tube(fonte_mesh, PackedVector3Array([fonte + Vector3.UP*2.1 + v, fonte + Vector3.UP*1.8 + v*1.5, fonte + Vector3.UP*0.7 + v*1.85]), 0.05, Color("9dcad2"))
		_publicar(pai, fonte_mesh, 145, true)
		break

static func _casa(b: MeshBuf, p: Vector3, lado: float, h: float, templo: bool, rng: RandomNumberGenerator) -> void:
	var parede := CAL.lerp(Color("bb7955"), rng.randf_range(0, 0.55))
	var tinta := Color("345455") if rng.randf() < 0.5 else Color("733932")
	Props.box(b, p + Vector3.UP * (h/2 - 0.45), Vector3(4.1,h/2 + 0.45,4.85), parede)
	for s in [-1.0, 1.0]:
		Props.box(b, p + Vector3(2.3*s,h+0.69,0), Vector3(2.48,0.14,5.1), TELHA, Basis(Vector3.BACK, -0.31*s))
		for andar in (2 if h > 4 else 1):
			var janela := p + Vector3(-4.11*lado,1.75 + 3*andar,2.7*s)
			Props.box(b, janela, Vector3(0.09,0.91,0.78), tinta)
			Props.box(b, janela + Vector3(-0.1*lado,0,0), Vector3(0.05,0.71,0.61), VIDRO)
			Props.box(b, janela + Vector3(-0.18*lado,0,0), Vector3(0.05,0.75,0.05), MADEIRA)
	for extremo in [-1.0, 1.0]:
		for fileira in 6:
			Props.box(b, p + Vector3(0,h+0.12+fileira*0.22,4.82*extremo), Vector3(4.08-fileira*0.67,0.12,0.05), parede)
		for coluna in [-2, 2]:
			var lateral := p + Vector3(coluna, 1.8, 4.87*extremo)
			Props.box(b, lateral, Vector3(0.73,0.92,0.08), tinta)
			Props.box(b, lateral + Vector3(0,0,0.1*extremo), Vector3(0.58,0.78,0.05), VIDRO)
	if rng.randf() < 0.32:
		var poste := p + Vector3(-5.7*lado,0,3.9)
		Props.box(b, poste + Vector3.UP * 1.45, Vector3(0.09,1.55,0.09), MADEIRA)
		Props.box(b, poste + Vector3.UP * 3.18, Vector3(0.23,0.32,0.23), VIDRO)
		Props.box(b, poste + Vector3.UP * 3.54, Vector3(0.32,0.06,0.32), MADEIRA)
	Props.box(b, p + Vector3(-4.11*lado,1.2,0), Vector3(0.12,1.3,0.83), MADEIRA)
	if templo:
		var torre := p + Vector3(-2.5*lado,0,0)
		Props.box(b, torre + Vector3.UP*5, Vector3(1.8,5,1.8), CAL)
		Props.box(b, torre + Vector3.UP*12, Vector3(2,0.3,2), TELHA)
		Props.ell(b, torre + Vector3.UP*11, Vector3(0.8,0.95,0.8), Color("bc8e45"))
		for s in [-1,1]:
			Props.box(b, torre + Vector3(0,11,1.6*s), Vector3(1.6,1,0.18), CAL)
		Props.box(b, torre + Vector3.UP*13.5, Vector3(0.11,1.6,0.11), MADEIRA)
		Props.box(b, torre + Vector3.UP*14, Vector3(0.11,0.1,0.8), MADEIRA)

static func _marcos(pai: Node3D, w: WorldGen) -> void:
	for k in range(24, w.trail.size()-26, 23):
		var p := w.trail[k]
		p.x += (1 if k % 2 else -1) * (15 if w.forma == "canion" else 25)
		p.y = w.height_at(p.x, p.z)
		if not _livre(w,p,5):
			continue
		var b := MeshBuf.new()
		match w.forma:
			"planalto_muros":
				for j in range(-12,13):
					if abs(j) < 2:
						continue
					var q := p + Vector3.RIGHT * j
					q.y = w.height_at(q.x, q.z)
					Props.box(b, q + Vector3.UP * 0.5, Vector3(0.51,0.8,0.38), PEDRA)
					Props.box(b, q + Vector3.UP * 1.35, Vector3(0.49,0.13,0.45), MADEIRA)
			"bosque_gelo":
				Props.tube(b, PackedVector3Array([p+Vector3.UP*0.38,p+Vector3(1,0.5,4)]),0.45, MADEIRA)
				Props.ell(b, p + Vector3(0.5,0.8,2), Vector3(0.46,0.17,2.0), Color("e6ecff"))
			"arenito":
				var cor := Color("ac6142")
				match k % 3:
					0:
						Props.ell(b, p + Vector3.UP*6, Vector3(2.7,9,2.8),cor)
						Props.ell(b, p + Vector3.UP*15, Vector3(5.5,4,5),cor)
					1:
						Props.ell(b, p + Vector3.UP*7, Vector3(3.4,10,3.2),cor)
						Props.ell(b, p + Vector3(0,2,3), Vector3(3.5,4,6),cor)
					2:
						Props.ell(b, p + Vector3.UP*5, Vector3(4,8,8),cor)
						for z in [-3,3]:
							Props.ell(b, p + Vector3(0,11,z), Vector3(3,5,3),cor)
						Props.ell(b, p + Vector3(0,10,7), Vector3(2,8,2),cor)
						Props.ell(b, p + Vector3(0,17,8), Vector3(2,2,3),cor)
			"mata_ruinas":
				if k % 5 == 0:
					for j in range(2,15):
						var ang := j * TAU/16.0
						var q := p + Vector3(cos(ang),0,sin(ang))*1.7
						Props.tube(b, PackedVector3Array([q-Vector3.UP,q+Vector3.UP*(5+sin(ang*4))]),0.44, MADEIRA)
			"canion", "ferrovia":
				for j in 4:
					Props.ell(b,p + Vector3(0,0,j),Vector3(1.2,1.0+j*0.43,1.3),PEDRA)
				if w.forma == "canion":
					var pintura := Props.make("pintura_rupestre")
					pai.add_child(pintura)
					pintura.global_position = p + Vector3(0,0.42,4.18)
					pintura.scale = Vector3.ONE * 1.24
		_publicar(pai,b,150,true)


static func _cachoeira(pai: Node3D, w: WorldGen) -> void:
	var ponto := w.trail[4] + Vector3.RIGHT * 12
	var queda := MeshBuf.new()
	var agua := Color("8fbac9")
	for j in range(-5, 6):
		var x := ponto.x + j * 0.47
		var c := Vector3(x, w.water_level, ponto.z)
		var nascente := Vector3(x, w.height_at(x, 1275), 1275)
		var borda := Vector3(x, nascente.y, ponto.z + 4.5)
		Props.tube(queda, PackedVector3Array([nascente,borda,borda + Vector3(0,-2,-1.7),c]),0.36,agua,6)
		Props.ell(queda, c, Vector3(1.2,0.6,1.5),Color("dae8e6"))
	_publicar(pai, queda, 350, false)
