class_name MeshBuf
extends RefCounted
## Acumulador de geometria indexada, com primitivas usadas pelos geradores
## (tubos para troncos e galhos, "bolhas" elipsoides para copas, pedras e arbustos).
## Convenção do Godot: faces da frente em sentido horário.

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var uv := PackedVector2Array()
var idx := PackedInt32Array()


func add(p: Vector3, nor: Vector3, col: Color, u: Vector2) -> int:
	v.append(p)
	n.append(nor)
	c.append(col)
	uv.append(u)
	return v.size() - 1


func tri(a: int, b: int, d: int) -> void:
	idx.append(a)
	idx.append(b)
	idx.append(d)


func commit(mesh: ArrayMesh, mat: Material) -> void:
	if v.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh.surface_set_material(mesh.get_surface_count() - 1, mat)


func to_mesh(mat: Material) -> ArrayMesh:
	var m := ArrayMesh.new()
	commit(m, mat)
	return m


## Tubo ao longo de uma polilinha, com raio variável.
func tube(pts: PackedVector3Array, radii: PackedFloat32Array, sides: int, ao_base: float = 0.7, v_scale: float = 0.5) -> void:
	var base := v.size()
	var rings := pts.size()
	var vacc := 0.0
	for r in rings:
		var t: Vector3
		if r == 0:
			t = pts[1] - pts[0]
		elif r == rings - 1:
			t = pts[r] - pts[r - 1]
		else:
			t = pts[r + 1] - pts[r - 1]
		t = t.normalized()
		var ref := Vector3.UP if absf(t.y) < 0.95 else Vector3.RIGHT
		var bx := t.cross(ref).normalized()
		var bz := t.cross(bx).normalized()
		if r > 0:
			vacc += pts[r].distance_to(pts[r - 1])
		var ao := lerpf(ao_base, 1.0, float(r) / float(rings - 1))
		for s in sides + 1:
			var a := TAU * float(s) / float(sides)
			var dir := bx * cos(a) + bz * sin(a)
			add(pts[r] + dir * radii[r], dir, Color(ao, ao, ao), Vector2(float(s) / float(sides), vacc * v_scale))
	for r in rings - 1:
		for s in sides:
			var a := base + r * (sides + 1) + s
			var b := a + 1
			var d := a + sides + 1
			var e := d + 1
			tri(a, d, e)
			tri(a, e, b)


## Elipsoide irregular (latitude/longitude). `crown` é o centro da copa:
## as normais são misturadas com a direção a partir dele, o que dá
## iluminação macia de folhagem.
func blob(center: Vector3, rx: float, ry: float, rings: int, segs: int, jitter: float, seed_value: int,
		crown: Vector3, normal_blend: float, ao_bottom: float = 0.5, flat_bottom: float = 0.55) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var jit := PackedFloat32Array()
	jit.resize((rings + 1) * segs)
	for k in rings + 1:
		for s in segs:
			jit[k * segs + s] = 1.0 + rng.randf_range(-jitter, jitter)
	var base := v.size()
	for k in rings + 1:
		var phi := PI * float(k) / float(rings)
		for s in segs + 1:
			var th := TAU * float(s) / float(segs)
			var dir := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var jf := jit[k * segs + (0 if (k == 0 or k == rings) else s % segs)]
			var dy := dir.y * ry
			if dir.y < 0.0:
				dy *= flat_bottom
			var p := center + Vector3(dir.x * rx, dy, dir.z * rx) * jf
			var en := Vector3(dir.x / rx, dir.y / ry, dir.z / rx).normalized()
			var cn := (p - crown).normalized()
			var nor := en.lerp(cn, normal_blend).normalized()
			var ao := lerpf(ao_bottom, 1.0, dir.y * 0.5 + 0.5)
			add(p, nor, Color(ao, ao, ao), Vector2(float(s) / float(segs), float(k) / float(rings)))
	for k in rings:
		for s in segs:
			var a := base + k * (segs + 1) + s
			var b := a + 1
			var d := a + segs + 1
			var e := d + 1
			tri(b, a, d)
			tri(b, d, e)


## Caixa orientada (centro, meias-dimensões, base ortonormal).
func box(center: Vector3, half: Vector3, basis: Basis, col: Color = Color.WHITE) -> void:
	var axes := [basis.x, basis.y, basis.z]
	for ax in 3:
		for sgn in [-1.0, 1.0]:
			var nrm: Vector3 = axes[ax] * sgn
			var u: Vector3 = axes[(ax + 1) % 3]
			var w: Vector3 = axes[(ax + 2) % 3]
			var hu: float = half[(ax + 1) % 3]
			var hw: float = half[(ax + 2) % 3]
			var hn: float = half[ax]
			var fc: Vector3 = center + nrm * hn
			var base := v.size()
			add(fc - u * hu - w * hw, nrm, col, Vector2(0, 0))
			add(fc + u * hu - w * hw, nrm, col, Vector2(1, 0))
			add(fc + u * hu + w * hw, nrm, col, Vector2(1, 1))
			add(fc - u * hu + w * hw, nrm, col, Vector2(0, 1))
			# Garante sentido horário visto de fora, seja qual for o eixo.
			var cr := (u * hu).cross(w * hw)
			if cr.dot(nrm) > 0.0:
				tri(base, base + 2, base + 1)
				tri(base, base + 3, base + 2)
			else:
				tri(base, base + 1, base + 2)
				tri(base, base + 2, base + 3)
