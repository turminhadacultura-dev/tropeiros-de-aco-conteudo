class_name Props
extends RefCounted
## Objetos dos desafios, montados por código com cor por vértice:
## sela, ferradura, saco, cuia, lampião, panela, pegada, pinhão, sapo,
## libélula, peixe, gralha-azul, grilo, capim ao vento, pedras empilhadas,
## marco antigo, vaga-lume e nuvem. Cada função devolve um Node3D com a
## base no chão (y = 0).

static var _mat: StandardMaterial3D
static var _glow: StandardMaterial3D
static var _wing: StandardMaterial3D
static var _cloud: StandardMaterial3D


static func vc_mat() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.vertex_color_use_as_albedo = true
		_mat.vertex_color_is_srgb = true
		_mat.roughness = 0.8
	return _mat


static func glow_mat() -> StandardMaterial3D:
	if _glow == null:
		_glow = StandardMaterial3D.new()
		_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow.albedo_color = Color(1.0, 0.85, 0.45)
		_glow.emission_enabled = true
		_glow.emission = Color(1.0, 0.8, 0.4)
		_glow.emission_energy_multiplier = 3.0
	return _glow


static func wing_mat() -> StandardMaterial3D:
	if _wing == null:
		_wing = StandardMaterial3D.new()
		_wing.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_wing.albedo_color = Color(0.8, 0.9, 1.0, 0.45)
		_wing.cull_mode = BaseMaterial3D.CULL_DISABLED
		_wing.roughness = 0.2
	return _wing


static func cloud_mat() -> StandardMaterial3D:
	if _cloud == null:
		_cloud = StandardMaterial3D.new()
		_cloud.albedo_color = Color(1, 1, 1)
		_cloud.roughness = 1.0
		_cloud.emission_enabled = true
		_cloud.emission = Color(0.55, 0.58, 0.62)
		_cloud.emission_energy_multiplier = 0.6
		_cloud.disable_receive_shadows = true
		_cloud.disable_fog = true
	return _cloud


# ---------------------------------------------------------------- primitivas

## Elipsoide liso com raios por eixo, girado e pintado.
static func ell(b: MeshBuf, center: Vector3, radii: Vector3, col: Color, basis: Basis = Basis(), rings: int = 7, segs: int = 12) -> void:
	var base := b.v.size()
	for k in rings + 1:
		var phi := PI * float(k) / float(rings)
		for s in segs + 1:
			var th := TAU * float(s) / float(segs)
			var dir := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var p := center + basis * (dir * radii)
			var nor := (basis * Vector3(dir.x / radii.x, dir.y / radii.y, dir.z / radii.z)).normalized()
			var ao := lerpf(0.72, 1.0, dir.y * 0.5 + 0.5)
			b.add(p, nor, Color(col.r * ao, col.g * ao, col.b * ao), Vector2(float(s) / segs, float(k) / rings))
	for k in rings:
		for s in segs:
			var a := base + k * (segs + 1) + s
			var bb := a + 1
			var d := a + segs + 1
			var e := d + 1
			b.tri(bb, a, d)
			b.tri(bb, d, e)


static func tube(b: MeshBuf, pts: PackedVector3Array, radius: float, col: Color, sides: int = 8) -> void:
	var from := b.v.size()
	var radii := PackedFloat32Array()
	radii.resize(pts.size())
	radii.fill(radius)
	b.tube(pts, radii, sides, 0.85, 1.0)
	tint(b, from, col)


static func box(b: MeshBuf, center: Vector3, half: Vector3, col: Color, basis: Basis = Basis()) -> void:
	b.box(center, half, basis, col)


static func tint(b: MeshBuf, from: int, col: Color) -> void:
	for k in range(from, b.c.size()):
		var a := b.c[k]
		b.c[k] = Color(a.r * col.r, a.g * col.g, a.b * col.b)


static func _node(b: MeshBuf, mat: Material = null, shadows: bool = true) -> Node3D:
	var root := Node3D.new()
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(mat if mat else vc_mat())
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return root


## Toco de madeira para erguer objetos pequenos acima do capim.
static func _stump(b: MeshBuf, h: float) -> void:
	var pts := PackedVector3Array([Vector3(0, 0, 0), Vector3(0, h, 0)])
	tube(b, pts, 0.2, Color(0.4, 0.28, 0.17), 10)
	ell(b, Vector3(0, h, 0), Vector3(0.2, 0.015, 0.2), Color(0.62, 0.48, 0.3))


static func _arc(center: Vector3, r: float, a0: float, a1: float, n: int, y: float = 0.0) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for k in n + 1:
		var a := lerpf(a0, a1, float(k) / n)
		pts.append(center + Vector3(cos(a) * r, y, sin(a) * r))
	return pts


# ---------------------------------------------------------------- objetos

static func make(id: String) -> Node3D:
	# Modelo do Blender (art/modelos/objetos/<id>), se existir.
	var arquivo := "pedras_empilhadas" if id.begins_with("pedra_empilhada") else id
	var m := Modelos.criar("objetos/" + arquivo)
	if m != null:
		return m
	match id:
		"sela": return sela()
		"ferradura": return ferradura()
		"saco_de_mantimentos": return saco()
		"cuia": return cuia()
		"lampiao": return lampiao()
		"panela": return panela()
		"pegada": return pegada()
		"pinhao": return pinhao()
		"sapo": return sapo()
		"libelula": return libelula()
		"peixe": return peixe()
		"passaro": return passaro()
		"grilo": return grilo()
		"vento": return capim_ao_vento()
		"marco_antigo": return marco()
		"vaga_lume": return vaga_lume()
		"nuvem": return nuvem()
	if id.begins_with("pedra_empilhada"):
		return pedras_empilhadas(id.hash())
	return caixote()


static func sela() -> Node3D:
	var b := MeshBuf.new()
	var wood := Color(0.42, 0.3, 0.19)
	# Base de madeira da sela
	box(b, Vector3(0, 0.55, 0), Vector3(0.07, 0.06, 0.55), wood)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			box(b, Vector3(sx * 0.16, 0.27, sz * 0.42), Vector3(0.035, 0.29, 0.035), wood, Basis(Vector3.FORWARD, sx * 0.3))
	# Baixeiro vermelho e a sela de couro
	box(b, Vector3(0, 0.62, 0), Vector3(0.36, 0.015, 0.42), Color(0.62, 0.12, 0.08), Basis(Vector3.FORWARD, 0.0))
	box(b, Vector3(0.3, 0.5, 0), Vector3(0.015, 0.13, 0.4), Color(0.62, 0.12, 0.08))
	box(b, Vector3(-0.3, 0.5, 0), Vector3(0.015, 0.13, 0.4), Color(0.62, 0.12, 0.08))
	var leather := Color(0.45, 0.22, 0.09)
	ell(b, Vector3(0, 0.68, 0), Vector3(0.24, 0.07, 0.34), leather)
	ell(b, Vector3(0, 0.76, -0.26), Vector3(0.09, 0.08, 0.06), leather.darkened(0.15))
	ell(b, Vector3(0, 0.75, 0.28), Vector3(0.18, 0.08, 0.05), leather.darkened(0.15))
	# Estribos pendurados
	for sx in [-1.0, 1.0]:
		tube(b, PackedVector3Array([Vector3(sx * 0.28, 0.66, 0), Vector3(sx * 0.34, 0.3, 0)]), 0.012, Color(0.3, 0.18, 0.08), 5)
		var ring := PackedVector3Array()
		for k in 11:
			var a := TAU * k / 10.0
			ring.append(Vector3(sx * 0.34, 0.24 + sin(a) * 0.06, cos(a) * 0.06))
		tube(b, ring, 0.012, Color(0.55, 0.55, 0.58), 5)
	return _node(b)


static func ferradura() -> Node3D:
	var b := MeshBuf.new()
	_stump(b, 0.55)
	var pts := _arc(Vector3(0, 0.575, 0), 0.11, deg_to_rad(-35), deg_to_rad(215), 16)
	tube(b, pts, 0.022, Color(0.5, 0.5, 0.53), 6)
	for k in [3, 6, 10, 13]:
		ell(b, pts[k] + Vector3(0, 0.02, 0), Vector3(0.01, 0.006, 0.01), Color(0.25, 0.25, 0.27), Basis(), 3, 6)
	return _node(b)


static func saco() -> Node3D:
	var b := MeshBuf.new()
	var cloth := Color(0.74, 0.64, 0.46)
	ell(b, Vector3(0, 0.3, 0), Vector3(0.26, 0.32, 0.22), cloth)
	ell(b, Vector3(0, 0.64, 0), Vector3(0.08, 0.06, 0.07), cloth.darkened(0.1))
	tube(b, _arc(Vector3(0, 0.6, 0), 0.085, 0.0, TAU, 12), 0.015, Color(0.45, 0.3, 0.15), 5)
	ell(b, Vector3(0.05, 0.7, 0.0), Vector3(0.05, 0.05, 0.03), cloth)
	# mancha de farinha
	ell(b, Vector3(0, 0.58, 0.12), Vector3(0.1, 0.04, 0.04), Color(0.92, 0.9, 0.85))
	return _node(b)


static func cuia() -> Node3D:
	var b := MeshBuf.new()
	_stump(b, 0.5)
	var gourd := Color(0.42, 0.33, 0.12)
	ell(b, Vector3(0, 0.6, 0), Vector3(0.085, 0.1, 0.085), gourd)
	tube(b, _arc(Vector3(0, 0.68, 0), 0.06, 0.0, TAU, 12), 0.012, gourd.darkened(0.3), 5)
	ell(b, Vector3(0, 0.685, 0), Vector3(0.055, 0.01, 0.055), Color(0.2, 0.45, 0.12))
	tube(b, PackedVector3Array([Vector3(0.0, 0.62, 0), Vector3(0.05, 0.8, 0.02)]), 0.007, Color(0.82, 0.82, 0.85), 5)
	return _node(b)


static func lampiao() -> Node3D:
	# Modelo do Blender (art/modelos/objetos/lampiao): o vidro vem à parte ("Luz"),
	# e é essa peça que fica acesa.
	var mod := Modelos.criar("objetos/lampiao")
	if mod != null:
		var luz := Modelos.peca(mod, "Luz") as MeshInstance3D
		if luz:
			luz.material_override = glow_mat()
			luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.7, 0.35)
		light.light_energy = 0.8
		light.omni_range = 3.5
		light.position = Vector3(0, 0.2, 0)
		mod.add_child(light)
		return mod
	var b := MeshBuf.new()
	var metal := Color(0.2, 0.17, 0.14)
	box(b, Vector3(0, 0.03, 0), Vector3(0.1, 0.03, 0.1), metal)
	box(b, Vector3(0, 0.33, 0), Vector3(0.1, 0.02, 0.1), metal)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			box(b, Vector3(sx * 0.085, 0.18, sz * 0.085), Vector3(0.01, 0.14, 0.01), metal)
	ell(b, Vector3(0, 0.39, 0), Vector3(0.07, 0.05, 0.07), metal)
	tube(b, _arc(Vector3(0, 0.44, 0), 0.07, PI, TAU, 8), 0.008, metal, 4)
	var n := _node(b)
	var g := MeshBuf.new()
	ell(g, Vector3(0, 0.18, 0), Vector3(0.06, 0.12, 0.06), Color.WHITE)
	var gm := MeshInstance3D.new()
	gm.mesh = g.to_mesh(glow_mat())
	gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(gm)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.7, 0.35)
	light.light_energy = 0.8
	light.omni_range = 3.5
	light.position = Vector3(0, 0.2, 0)
	n.add_child(light)
	return n


static func panela() -> Node3D:
	var b := MeshBuf.new()
	var iron := Color(0.13, 0.12, 0.12)
	# três pedras de trempe
	for k in 3:
		var a := TAU * k / 3.0
		ell(b, Vector3(cos(a) * 0.2, 0.06, sin(a) * 0.2), Vector3(0.09, 0.07, 0.09), Color(0.45, 0.43, 0.4))
	ell(b, Vector3(0, 0.24, 0), Vector3(0.2, 0.13, 0.2), iron)
	tube(b, _arc(Vector3(0, 0.33, 0), 0.19, 0.0, TAU, 16), 0.018, iron, 5)
	# alça
	var handle := PackedVector3Array()
	for k in 9:
		var a := PI * k / 8.0
		handle.append(Vector3(cos(a) * 0.19, 0.33 + sin(a) * 0.16, 0))
	tube(b, handle, 0.008, Color(0.3, 0.3, 0.3), 4)
	ell(b, Vector3(0, 0.335, 0), Vector3(0.16, 0.015, 0.16), Color(0.32, 0.2, 0.08))
	return _node(b)


static func pegada() -> Node3D:
	var b := MeshBuf.new()
	var mud := Color(0.1, 0.045, 0.025)
	# Marca de bota: sola, salto e as travas.
	ell(b, Vector3(0, 0.0, -0.06), Vector3(0.075, 0.012, 0.12), mud, Basis(), 4, 12)
	ell(b, Vector3(0, 0.0, 0.12), Vector3(0.06, 0.012, 0.06), mud, Basis(), 4, 12)
	for k in 4:
		box(b, Vector3(0, 0.011, -0.14 + k * 0.05), Vector3(0.055, 0.004, 0.008), mud.darkened(0.4))
	var n := _node(b, null, false)
	n.scale = Vector3.ONE * 1.8
	return n


static func pinhao() -> Node3D:
	var b := MeshBuf.new()
	var seed_col := Color(0.5, 0.22, 0.1)
	ell(b, Vector3(0, 0.05, 0), Vector3(0.05, 0.13, 0.05), seed_col, Basis(Vector3.FORWARD, 1.25))
	ell(b, Vector3(0.12, 0.04, 0.05), Vector3(0.045, 0.12, 0.045), seed_col.darkened(0.1), Basis(Vector3.FORWARD, 1.4) * Basis(Vector3.UP, 0.6))
	ell(b, Vector3(-0.08, 0.045, -0.07), Vector3(0.045, 0.12, 0.045), seed_col.lightened(0.08), Basis(Vector3.RIGHT, 1.3))
	# ponta clara do pinhão
	ell(b, Vector3(-0.12, 0.09, 0), Vector3(0.02, 0.02, 0.02), Color(0.85, 0.75, 0.55))
	var n := _node(b)
	n.scale = Vector3.ONE * 1.7
	return n


static func sapo() -> Node3D:
	var b := MeshBuf.new()
	var green := Color(0.28, 0.55, 0.14)
	ell(b, Vector3(0, 0.09, 0), Vector3(0.12, 0.08, 0.15), green, Basis(Vector3.RIGHT, -0.3))
	ell(b, Vector3(0, 0.07, 0.02), Vector3(0.1, 0.05, 0.12), Color(0.85, 0.82, 0.5))
	for sx in [-1.0, 1.0]:
		ell(b, Vector3(sx * 0.055, 0.17, -0.08), Vector3(0.035, 0.035, 0.035), green)
		ell(b, Vector3(sx * 0.065, 0.185, -0.1), Vector3(0.018, 0.018, 0.018), Color(0.05, 0.04, 0.02))
		ell(b, Vector3(sx * 0.13, 0.04, 0.08), Vector3(0.05, 0.035, 0.1), green.darkened(0.1), Basis(Vector3.UP, sx * 0.5))
		ell(b, Vector3(sx * 0.1, 0.03, -0.1), Vector3(0.03, 0.03, 0.05), green.darkened(0.1))
	var n := _node(b)
	n.scale = Vector3.ONE * 2.3
	return n


static func libelula() -> Node3D:
	# Modelo do Blender (art/modelos/objetos/libelula): as asas vêm à parte ("Asas"),
	# e é essa peça que o jogo bate.
	var mod := Modelos.criar("objetos/libelula")
	if mod != null:
		var asas := Modelos.peca(mod, "Asas") as MeshInstance3D
		if asas:
			asas.material_override = wing_mat()
			asas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return mod
	var b := MeshBuf.new()
	var blue := Color(0.1, 0.45, 0.85)
	tube(b, PackedVector3Array([Vector3(0, 0, -0.05), Vector3(0, 0, 0.1), Vector3(0, 0.01, 0.2)]), 0.012, blue, 6)
	ell(b, Vector3(0, 0, -0.06), Vector3(0.022, 0.022, 0.025), blue.darkened(0.2))
	ell(b, Vector3(0, 0.005, -0.09), Vector3(0.024, 0.02, 0.02), Color(0.15, 0.6, 0.3))
	var n := _node(b)
	var w := MeshBuf.new()
	for side in [-1.0, 1.0]:
		for fz in [-0.035, 0.0]:
			ell(w, Vector3(side * 0.09, 0.012, fz), Vector3(0.085, 0.003, 0.02), Color.WHITE)
	var wm := MeshInstance3D.new()
	wm.name = "Asas"
	wm.mesh = w.to_mesh(wing_mat())
	wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(wm)
	n.scale = Vector3.ONE * 1.8
	return n


static func peixe() -> Node3D:
	# Modelo do Blender (art/modelos/objetos/peixe): o peixe que pula no riacho.
	var mod := Modelos.criar("objetos/peixe")
	if mod != null:
		return mod
	var b := MeshBuf.new()
	var silver := Color(0.75, 0.6, 0.35)
	ell(b, Vector3(0, 0, 0), Vector3(0.05, 0.08, 0.2), silver)
	ell(b, Vector3(0, 0.05, 0.0), Vector3(0.03, 0.04, 0.12), Color(0.35, 0.32, 0.22))
	ell(b, Vector3(0, 0, 0.24), Vector3(0.01, 0.08, 0.05), silver.darkened(0.2))
	for sx in [-1.0, 1.0]:
		ell(b, Vector3(sx * 0.035, 0.02, -0.13), Vector3(0.012, 0.012, 0.012), Color(0.05, 0.05, 0.05))
	var n := _node(b)
	n.scale = Vector3.ONE * 1.5
	return n


static func passaro() -> Node3D:
	# Gralha-azul pousada num moirão.
	var b := MeshBuf.new()
	var wood := Color(0.4, 0.3, 0.2)
	tube(b, PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 1.25, 0)]), 0.06, wood, 7)
	var blue := Color(0.1, 0.3, 0.8)
	ell(b, Vector3(0, 1.38, 0), Vector3(0.08, 0.09, 0.13), blue, Basis(Vector3.RIGHT, 0.4))
	ell(b, Vector3(0, 1.47, -0.1), Vector3(0.06, 0.06, 0.06), Color(0.04, 0.04, 0.06))
	ell(b, Vector3(0, 1.38, 0.02), Vector3(0.065, 0.06, 0.08), Color(0.9, 0.9, 0.88))
	ell(b, Vector3(0, 1.46, -0.17), Vector3(0.014, 0.014, 0.04), Color(0.08, 0.08, 0.08))
	ell(b, Vector3(0, 1.34, 0.19), Vector3(0.04, 0.015, 0.12), blue.darkened(0.2), Basis(Vector3.RIGHT, -0.3))
	for sx in [-1.0, 1.0]:
		ell(b, Vector3(sx * 0.075, 1.39, 0.02), Vector3(0.02, 0.06, 0.11), blue.darkened(0.15), Basis(Vector3.RIGHT, 0.4))
		ell(b, Vector3(sx * 0.025, 1.49, -0.14), Vector3(0.008, 0.008, 0.008), Color(0.9, 0.9, 0.9))
	return _node(b)


static func grilo() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.16, 0), Vector3(0.22, 0.16, 0.2), Color(0.47, 0.45, 0.42))
	var c := Color(0.32, 0.36, 0.12)
	ell(b, Vector3(0, 0.34, 0), Vector3(0.03, 0.03, 0.07), c)
	ell(b, Vector3(0, 0.35, -0.07), Vector3(0.025, 0.025, 0.025), c.darkened(0.2))
	for sx in [-1.0, 1.0]:
		tube(b, PackedVector3Array([Vector3(sx * 0.02, 0.35, 0.0), Vector3(sx * 0.06, 0.4, 0.03), Vector3(sx * 0.07, 0.32, 0.08)]), 0.006, c, 4)
		tube(b, PackedVector3Array([Vector3(sx * 0.01, 0.36, -0.08), Vector3(sx * 0.05, 0.42, -0.18)]), 0.002, c, 3)
	return _node(b)


static func capim_ao_vento() -> Node3D:
	# Touceira de capim-rabo-de-burro, alta e dourada, com plumas.
	var b := MeshBuf.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for k in 14:
		var a := rng.randf() * TAU
		var lean := rng.randf_range(0.1, 0.35)
		var h := rng.randf_range(1.0, 1.5)
		var dir := Vector3(cos(a) * lean, 1.0, sin(a) * lean).normalized()
		var p0 := Vector3(cos(a) * 0.05, 0, sin(a) * 0.05)
		var p1 := p0 + dir * h * 0.6
		var p2 := p0 + dir * h + Vector3(cos(a) * 0.1, 0, sin(a) * 0.1)
		tube(b, PackedVector3Array([p0, p1, p2]), 0.01, Color(0.6, 0.55, 0.3), 4)
		ell(b, p2, Vector3(0.03, 0.12, 0.03), Color(0.92, 0.82, 0.6), Basis(), 4, 6)
	return _node(b)


static func pedras_empilhadas(seed_value: int) -> Node3D:
	var b := MeshBuf.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var y := 0.0
	var r := 0.32
	for k in 4:
		var h := r * rng.randf_range(0.45, 0.6)
		var g := rng.randf_range(0.42, 0.55)
		ell(b, Vector3(rng.randf_range(-0.03, 0.03), y + h, rng.randf_range(-0.03, 0.03)), Vector3(r, h, r * rng.randf_range(0.8, 1.0)), Color(g, g * 0.97, g * 0.92), Basis(Vector3.UP, rng.randf() * TAU))
		y += h * 1.8
		r *= 0.75
	return _node(b)


static func marco() -> Node3D:
	# Marco de pedra antigo, com musgo e uma cruz entalhada.
	var b := MeshBuf.new()
	var stone := Color(0.36, 0.35, 0.31)
	box(b, Vector3(0, 0.75, 0), Vector3(0.22, 0.75, 0.16), stone, Basis(Vector3.FORWARD, 0.04))
	box(b, Vector3(0, 1.55, 0), Vector3(0.25, 0.06, 0.19), stone.darkened(0.1))
	box(b, Vector3(0, 1.05, -0.165), Vector3(0.025, 0.22, 0.01), Color(0.2, 0.19, 0.17))
	box(b, Vector3(0, 1.12, -0.165), Vector3(0.12, 0.025, 0.01), Color(0.2, 0.19, 0.17))
	ell(b, Vector3(0.1, 0.12, 0.05), Vector3(0.18, 0.1, 0.16), Color(0.25, 0.38, 0.12))
	ell(b, Vector3(-0.12, 1.6, 0.05), Vector3(0.1, 0.04, 0.1), Color(0.3, 0.42, 0.14))
	return _node(b)


static func vaga_lume() -> Node3D:
	# Modelo do Blender (art/modelos/objetos/vaga_lume): o brilho vem à parte ("Luz").
	var mod := Modelos.criar("objetos/vaga_lume")
	if mod != null:
		var luz := Modelos.peca(mod, "Luz") as MeshInstance3D
		if luz:
			var gm := glow_mat().duplicate() as StandardMaterial3D
			gm.albedo_color = Color(0.85, 1.0, 0.4)
			gm.emission = Color(0.7, 1.0, 0.25)
			gm.emission_energy_multiplier = 6.0
			luz.material_override = gm
			luz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var l := OmniLight3D.new()
		l.light_color = Color(0.7, 1.0, 0.3)
		l.light_energy = 0.5
		l.omni_range = 1.6
		mod.add_child(l)
		return mod
	var n := Node3D.new()
	var b := MeshBuf.new()
	ell(b, Vector3.ZERO, Vector3(0.04, 0.04, 0.04), Color.WHITE, Basis(), 4, 8)
	var mi := MeshInstance3D.new()
	var m := glow_mat().duplicate() as StandardMaterial3D
	m.albedo_color = Color(0.85, 1.0, 0.4)
	m.emission = Color(0.7, 1.0, 0.25)
	m.emission_energy_multiplier = 6.0
	mi.mesh = b.to_mesh(m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var l := OmniLight3D.new()
	l.light_color = Color(0.7, 1.0, 0.3)
	l.light_energy = 0.5
	l.omni_range = 1.6
	n.add_child(l)
	return n


static func nuvem() -> Node3D:
	var b := MeshBuf.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for k in 14:
		var p := Vector3(rng.randf_range(-26, 26), rng.randf_range(0, 6), rng.randf_range(-12, 12))
		var r := rng.randf_range(9.0, 15.0) * (1.0 - absf(p.x) / 45.0)
		ell(b, p, Vector3(r, r * 0.7, r), Color.WHITE, Basis(), 6, 10)
	ell(b, Vector3(0, -3, 0), Vector3(30, 5, 14), Color(0.85, 0.86, 0.9), Basis(), 6, 12)
	return _node(b, cloud_mat(), false)


## Estaca com fita vermelha amarrada: marca a entrada da picada na beira da trilha.
static func fita() -> Node3D:
	# Modelo do Blender (art/modelos/cenario/fita): estaca com a fita amarrada.
	# A fita vem à parte ("Fita") para o jogo poder balançá-la.
	var mod := Modelos.criar("cenario/fita")
	if mod != null:
		Modelos.peca(mod, "Fita")
		return mod
	var b := MeshBuf.new()
	var wood := Color(0.38, 0.27, 0.16)
	tube(b, PackedVector3Array([Vector3(0, -0.2, 0), Vector3(0.02, 1.0, 0), Vector3(0.0, 1.9, 0.02)]), 0.055, wood, 7)
	tube(b, _arc(Vector3(0, 1.75, 0), 0.06, 0.0, TAU, 10), 0.022, Color(0.75, 0.06, 0.04), 5)
	var n := _node(b)
	var r := MeshBuf.new()
	var red := Color(0.8, 0.07, 0.05)
	box(r, Vector3(0.0, -0.25, 0.32), Vector3(0.008, 0.06, 0.34), red, Basis(Vector3.RIGHT, 0.5))
	box(r, Vector3(0.0, -0.35, 0.22), Vector3(0.008, 0.05, 0.25), red.darkened(0.15), Basis(Vector3.RIGHT, 0.9))
	var rib := MeshInstance3D.new()
	rib.name = "Fita"
	rib.mesh = r.to_mesh(vc_mat())
	rib.position = Vector3(0, 1.77, 0.06)
	n.add_child(rib)
	return n


## Marco de pedra da beira da trilha, com o número gravado dos dois lados
## (um marco a cada 100 m: é a régua das pistas do diário).
static func marco_trilha(n: int) -> Node3D:
	# Modelo do Blender (art/modelos/cenario/marco_trilha): pedra com as faces
	# lisas; o número é escrito pelo jogo nas duas faces.
	var mod := Modelos.criar("cenario/marco_trilha")
	if mod != null:
		var box := Modelos.caixa(mod, 0.6)   # a parte de cima, sem a base
		var frente := box.end.z - 0.02
		var fundo := box.position.z + 0.02
		var altura := box.position.y + (box.end.y - box.position.y) * 0.45
		for side in [1.0, -1.0]:
			var l := Label3D.new()
			l.text = str(n)
			l.font_size = 128
			l.pixel_size = 0.0035
			l.modulate = Color(0.12, 0.09, 0.07)
			l.outline_size = 0
			l.double_sided = false
			l.position = Vector3(0, altura, frente if side > 0.0 else fundo)
			l.rotation.y = 0.0 if side > 0.0 else PI
			mod.add_child(l)
		return mod
	var b := MeshBuf.new()
	var stone := Color(0.86, 0.84, 0.78)
	box(b, Vector3(0, 0.7, 0), Vector3(0.24, 0.8, 0.15), stone)
	box(b, Vector3(0, 1.53, 0), Vector3(0.2, 0.05, 0.12), stone.darkened(0.1))
	box(b, Vector3(0, -0.05, 0), Vector3(0.34, 0.12, 0.24), stone.darkened(0.3))
	var root := _node(b)
	for side in [1.0, -1.0]:
		var l := Label3D.new()
		l.text = str(n)
		l.font_size = 128
		l.pixel_size = 0.0035
		l.modulate = Color(0.12, 0.09, 0.07)
		l.outline_size = 0
		l.double_sided = false
		l.position = Vector3(0, 1.15, 0.155 * side)
		l.rotation.y = 0.0 if side > 0.0 else PI
		root.add_child(l)
	return root


## Marca de facão: mourão fino com um X talhado (madeira clara aparecendo).
## Só é vista de perto: é o rastro que leva da trilha até o esconderijo.
const MARCA_RANGE := 22.0

static func marca_facao(seed_value: int) -> Node3D:
	# Modelo do Blender (art/modelos/cenario/marca_facao): mourão com o X talhado.
	var mod := Modelos.criar("cenario/marca_facao")
	if mod != null:
		for node: Node in mod.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			mi.visibility_range_end = MARCA_RANGE
			mi.visibility_range_end_margin = 4.0
			mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		return mod
	var b := MeshBuf.new()
	var bark := Color(0.32, 0.23, 0.15)
	var cut := Color(0.86, 0.74, 0.52)
	var lean := Basis(Vector3.FORWARD, sin(seed_value * 1.7) * 0.12)
	box(b, Vector3(0, 0.55, 0), Vector3(0.08, 0.62, 0.08), bark, lean)
	for sd in [1.0, -1.0]:
		box(b, lean * Vector3(0, 0.82, 0.085), Vector3(0.012, 0.13, 0.012), cut, lean * Basis(Vector3.BACK, 0.75 * sd))
		box(b, lean * Vector3(0, 0.82, -0.085), Vector3(0.012, 0.13, 0.012), cut, lean * Basis(Vector3.BACK, 0.75 * sd))
	# Galho quebrado caído ao pé.
	box(b, Vector3(0.25, 0.04, 0.1), Vector3(0.28, 0.025, 0.025), bark.darkened(0.2), Basis(Vector3.UP, seed_value * 0.9))
	var n := _node(b)
	var mi := n.get_child(0) as MeshInstance3D
	mi.visibility_range_end = MARCA_RANGE
	mi.visibility_range_end_margin = 4.0
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	return n


## Bilhete do Corvo: um mourão com um papel pregado por uma faca. O papel é um
## nó à parte ("Papel"), que some quando o jogador arranca o bilhete.
static func bilhete_faca(seed_value: int) -> Node3D:
	# Modelo do Blender (art/modelos/cenario/bilhete_faca): mourão, faca e papel.
	# O papel vem à parte ("Papel"), porque some quando o jogador arranca o bilhete.
	var mod := Modelos.criar("cenario/bilhete_faca")
	if mod != null:
		Modelos.peca(mod, "Papel")
		return mod
	var b := MeshBuf.new()
	var bark := Color(0.27, 0.19, 0.12)
	var lean := Basis(Vector3.UP, sin(seed_value * 2.3) * 0.0)
	box(b, Vector3(0, 0.75, 0), Vector3(0.09, 0.8, 0.09), bark, lean)
	# A faca: cabo de chifre escuro e lâmina cravada no mourão.
	box(b, lean * Vector3(0.0, 1.32, -0.16), Vector3(0.018, 0.018, 0.08), Color(0.12, 0.1, 0.08), lean)
	box(b, lean * Vector3(0.0, 1.32, -0.075), Vector3(0.012, 0.025, 0.02), Color(0.6, 0.6, 0.62), lean)
	var n := _node(b)
	var pb := MeshBuf.new()
	box(pb, lean * Vector3(0.0, 1.22, -0.095), Vector3(0.11, 0.15, 0.004), Color(0.9, 0.86, 0.74), lean * Basis(Vector3.FORWARD, 0.04 + 0.0 * seed_value))
	# Garranchos de tinta (as letras do Corvo).
	for k in 5:
		box(pb, lean * Vector3(-0.015 + (k % 2) * 0.02, 1.3 - k * 0.04, -0.1), Vector3(0.07 - k * 0.006, 0.004, 0.002), Color(0.12, 0.08, 0.06), lean)
	var paper := _node(pb, null, false)
	paper.name = "Papel"
	n.add_child(paper)
	return n


static func caixote() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.2, 0), Vector3(0.3, 0.2, 0.22), Color(0.45, 0.33, 0.2))
	return _node(b)


## A primeira malha de um objeto: serve tanto para a peça feita por código
## (uma malha só) quanto para o modelo do Blender (várias peças).
static func malha(n: Node) -> MeshInstance3D:
	var ms := n.find_children("*", "MeshInstance3D", true, false)
	return ms[0] as MeshInstance3D if ms.size() > 0 else null


## A luz de um objeto (o vaga-lume): com o modelo do Blender ela vem dentro do
## modelo, então não dá para contar os filhos pela ordem.
static func luz(n: Node) -> OmniLight3D:
	var ls := n.find_children("*", "OmniLight3D", true, false)
	return ls[0] as OmniLight3D if ls.size() > 0 else null
