class_name Flora
extends RefCounted
## Geradores procedurais de malhas: araucária adulta (forma de candelabro),
## pinheirinho jovem (cônico), arbustos, pedras e tufos de capim.
## Cada malha "near" tem uma irmã "far" com a mesma forma e menos polígonos.


static func araucaria_adult(seed_value: int, detail: bool, bark: Material, leaves: Material) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var H := rng.randf_range(18.0, 22.0)
	var wood := MeshBuf.new()
	var leaf := MeshBuf.new()
	var lean := Vector2(rng.randf_range(-0.7, 0.7), rng.randf_range(-0.7, 0.7))
	var wob := rng.randf() * TAU

	var segs := 9
	var pts := PackedVector3Array()
	var rad := PackedFloat32Array()
	for k in segs + 1:
		var t := float(k) / float(segs)
		pts.append(_trunk_point(t, H, lean, wob))
		rad.append(lerpf(0.42, 0.11, pow(t, 0.8)) + 0.2 * (1.0 - smoothstep(0.0, 0.07, t)))
	wood.tube(pts, rad, 8 if detail else 4, 0.55, 0.35)
	var top := pts[segs]
	var crown := top + Vector3(0, -2.5, 0)

	var tufts: Array[Vector4] = []
	var whorls := rng.randi_range(4, 5)
	var y0 := H * 0.68
	for w in whorls:
		var wf := float(w) / float(whorls - 1)
		var y := lerpf(y0, H - 0.7, wf)
		var tp := _trunk_point(y / H, H, lean, wob)
		var nb := rng.randi_range(5, 6)
		var az0 := rng.randf() * TAU
		var L := lerpf(7.2, 2.6, wf) * rng.randf_range(0.85, 1.15)
		for b in nb:
			var az := az0 + TAU * float(b) / float(nb) + rng.randf_range(-0.25, 0.25)
			var dir := Vector3(cos(az), 0.0, sin(az))
			var rise := L * rng.randf_range(0.45, 0.7)
			var bp := PackedVector3Array()
			var br := PackedFloat32Array()
			for k in 5:
				var t := float(k) / 4.0
				bp.append(tp + dir * L * t + Vector3(0, rise * t * t - 0.12 * L * t * (1.0 - t), 0))
				br.append(lerpf(0.14, 0.045, t) * (1.0 if wf < 0.5 else 0.8))
			wood.tube(bp, br, 4 if detail else 3, 0.8, 0.5)
			var tr := 0.9 + L * 0.21
			tufts.append(Vector4(bp[4].x, bp[4].y + 0.35, bp[4].z, tr))
			if L > 4.0:
				tufts.append(Vector4(bp[2].x, bp[2].y + 0.3, bp[2].z, tr * 0.6))
			if L > 5.5:
				tufts.append(Vector4(bp[3].x, bp[3].y + 0.35, bp[3].z, tr * 0.8))
	tufts.append(Vector4(top.x, top.y + 0.3, top.z, 1.5))

	for k in tufts.size():
		var tf := tufts[k]
		var r := tf.w
		if detail:
			leaf.blob(Vector3(tf.x, tf.y, tf.z), r, r * 0.55, 3, 8, 0.25, seed_value * 131 + k, crown, 0.55)
		else:
			leaf.blob(Vector3(tf.x, tf.y, tf.z), r, r * 0.45, 2, 5, 0.15, seed_value * 131 + k, crown, 0.6)

	var mesh := ArrayMesh.new()
	wood.commit(mesh, bark)
	leaf.commit(mesh, leaves)
	return mesh


static func _trunk_point(t: float, H: float, lean: Vector2, wob: float) -> Vector3:
	var s := sin(t * 5.0 + wob) * 0.12 * t
	return Vector3(lean.x * t * t + s, H * t, lean.y * t * t + s * 0.6)


## Pinheirinho jovem: galhos ao longo de todo o tronco, silhueta cônica.
static func araucaria_young(seed_value: int, detail: bool, bark: Material, leaves: Material) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var H := rng.randf_range(6.5, 9.5)
	var wood := MeshBuf.new()
	var leaf := MeshBuf.new()
	var pts := PackedVector3Array()
	var rad := PackedFloat32Array()
	for k in 6:
		var t := float(k) / 5.0
		pts.append(Vector3(0, H * t, 0))
		rad.append(lerpf(0.2, 0.05, t))
	wood.tube(pts, rad, 6 if detail else 3, 0.6, 0.4)
	var crown := Vector3(0, H * 0.55, 0)
	var y := 1.4
	var k := 0
	while y < H - 0.3:
		var t := y / H
		var L := (1.0 - t) * 3.2 + 0.35
		var nb := 5
		var az0 := rng.randf() * TAU
		for b in nb:
			var az := az0 + TAU * float(b) / float(nb)
			var dir := Vector3(cos(az), 0.0, sin(az))
			var a := Vector3(0, y, 0)
			var e := a + dir * L + Vector3(0, L * 0.35, 0)
			if detail:
				var bp := PackedVector3Array([a, a.lerp(e, 0.5) + Vector3(0, -0.1, 0), e])
				wood.tube(bp, PackedFloat32Array([0.06, 0.04, 0.02]), 3, 0.8, 0.5)
			var r := 0.45 + L * 0.22
			if detail:
				leaf.blob(e + Vector3(0, 0.1, 0), r, r * 0.5, 3, 6, 0.2, seed_value * 77 + k, crown, 0.5)
			else:
				leaf.blob(e + Vector3(0, 0.1, 0), r, r * 0.5, 2, 4, 0.1, seed_value * 77 + k, crown, 0.5)
			k += 1
		y += rng.randf_range(0.75, 1.0)
	leaf.blob(Vector3(0, H, 0), 0.6, 0.5, 3 if detail else 2, 6 if detail else 4, 0.15, seed_value + 5, crown, 0.4)
	var mesh := ArrayMesh.new()
	wood.commit(mesh, bark)
	leaf.commit(mesh, leaves)
	return mesh


static func bush(seed_value: int, detail: bool, leaves: Material) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var buf := MeshBuf.new()
	var count := rng.randi_range(4, 7)
	var crown := Vector3(0, 0.6, 0)
	for k in count:
		var a := rng.randf() * TAU
		var d := rng.randf_range(0.0, 0.9)
		var r := rng.randf_range(0.55, 1.0)
		var c := Vector3(cos(a) * d, r * 0.75 + rng.randf_range(0.0, 0.5), sin(a) * d)
		if detail:
			buf.blob(c, r, r * 0.8, 4, 7, 0.25, seed_value * 13 + k, crown, 0.6, 0.45, 0.8)
		else:
			buf.blob(c, r, r * 0.8, 2, 5, 0.15, seed_value * 13 + k, crown, 0.6, 0.45, 0.8)
	return buf.to_mesh(leaves)


static func rock(seed_value: int, detail: bool, mat: Material) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var buf := MeshBuf.new()
	var rx := rng.randf_range(0.7, 1.4)
	if detail:
		buf.blob(Vector3.ZERO, rx, rx * rng.randf_range(0.45, 0.75), 6, 9, 0.28, seed_value, Vector3.ZERO, 0.0, 0.6, 0.9)
	else:
		buf.blob(Vector3.ZERO, rx, rx * 0.6, 3, 6, 0.2, seed_value, Vector3.ZERO, 0.0, 0.6, 0.9)
	return buf.to_mesh(mat)


## Tufo de capim: três lâminas afinando até a ponta (altura base ~0,6 m).
static func grass_clump(mat: Material) -> ArrayMesh:
	var buf := MeshBuf.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for b in 6:
		var a := rng.randf() * TAU
		var off := Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.02, 0.12)
		var face := rng.randf() * TAU
		var side := Vector3(cos(face), 0, sin(face))
		var lean := Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.05, 0.2)
		var hgt := rng.randf_range(0.3, 0.6)
		var w := 0.045
		var base := buf.v.size()
		for k in 3:
			var t := float(k) / 3.0
			var p := off + lean * t * t + Vector3(0, hgt * t, 0)
			var ww := w * (1.0 - t)
			buf.add(p - side * ww, Vector3.UP, Color.WHITE, Vector2(0, t))
			buf.add(p + side * ww, Vector3.UP, Color.WHITE, Vector2(1, t))
		buf.add(off + lean + Vector3(0, hgt, 0), Vector3.UP, Color.WHITE, Vector2(0.5, 1))
		for k in 2:
			var a0 := base + k * 2
			buf.tri(a0, a0 + 2, a0 + 1)
			buf.tri(a0 + 1, a0 + 2, a0 + 3)
		buf.tri(base + 4, base + 6, base + 5)
	var mesh := buf.to_mesh(mat)
	return mesh


## Malha de um modelo do Blender (art/modelos/<nome>.glb) pronta para o MultiMesh, ou null se
## o modelo ainda não existe. Cada parte recebe o material do jogo (com vento) pelo nome do
## material no Blender: `mapa` liga um pedaço do nome ("folha", "seca") ao material; o resto
## recebe `padrao`. Tudo vira uma malha só, já com as posições das peças aplicadas.
static func de_modelo(nome: String, mapa: Dictionary, padrao: Material) -> ArrayMesh:
	var raiz := Modelos.criar(nome)
	if raiz == null:
		return null
	var out := ArrayMesh.new()
	for node: Node in raiz.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var xf := Transform3D()
		var n: Node = mi
		while n != null and n != raiz:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var mesh := mi.mesh
		for s in mesh.get_surface_count():
			var arr := mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for k in vs.size():
				vs[k] = xf * vs[k]
			arr[Mesh.ARRAY_VERTEX] = vs
			if arr[Mesh.ARRAY_NORMAL] != null:
				var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
				for k in ns.size():
					ns[k] = (xf.basis * ns[k]).normalized()
				arr[Mesh.ARRAY_NORMAL] = ns
			arr[Mesh.ARRAY_TANGENT] = null
			var mat_nome := ""
			var m0 := mesh.surface_get_material(s)
			if m0:
				mat_nome = m0.resource_name.to_lower()
			var mat: Material = padrao
			for chave: String in mapa:
				if mat_nome.contains(chave):
					mat = mapa[chave]
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			out.surface_set_material(out.get_surface_count() - 1, mat)
	raiz.free()
	return out
