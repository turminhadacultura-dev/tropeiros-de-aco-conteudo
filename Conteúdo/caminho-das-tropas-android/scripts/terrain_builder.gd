class_name TerrainBuilder
extends RefCounted
## Converte o mapa de alturas em malhas por blocos (chunks), colisão e água.

const CH := 32


static func build(w: WorldGen, parent: Node3D, mat: Material) -> void:
	var chunks_x := (WorldGen.NX - 1) / CH
	var chunks_z := (WorldGen.NZ - 1) / CH
	for cj in chunks_z:
		for ci in chunks_x:
			parent.add_child(_chunk(w, ci, cj, mat))

	# Colisão: um único HeightMapShape3D com escala uniforme (espaçamento RES).
	var body := StaticBody3D.new()
	body.name = "TerrainCollision"
	var cs := CollisionShape3D.new()
	var shape := HeightMapShape3D.new()
	shape.map_width = WorldGen.NX
	shape.map_depth = WorldGen.NZ
	var data := w.heights.duplicate()
	for k in data.size():
		data[k] /= WorldGen.RES
	shape.map_data = data
	cs.shape = shape
	cs.scale = Vector3.ONE * WorldGen.RES
	body.add_child(cs)
	parent.add_child(body)


static func _chunk(w: WorldGen, ci: int, cj: int, mat: Material) -> MeshInstance3D:
	var n := CH + 1
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var NXX := WorldGen.NX
	var NZZ := WorldGen.NZ
	var R := WorldGen.RES
	for lj in n:
		var j := cj * CH + lj
		var z := -WorldGen.HALF_Z + j * R
		for li in n:
			var i := ci * CH + li
			var x := -WorldGen.HALF_X + i * R
			var id := j * NXX + i
			verts.append(Vector3(x, w.heights[id], z))
			var hl := w.heights[j * NXX + maxi(i - 1, 0)]
			var hr := w.heights[j * NXX + mini(i + 1, NXX - 1)]
			var hd := w.heights[maxi(j - 1, 0) * NXX + i]
			var hu := w.heights[mini(j + 1, NZZ - 1) * NXX + i]
			normals.append(Vector3(hl - hr, 2.0 * R, hd - hu).normalized())
			colors.append(Color(w.trail_mask[id], w.clearing[id], w.forest[id], 1.0))
			uvs.append(Vector2(w.trail_side[id], z))
	for lj in CH:
		for li in CH:
			var a := lj * n + li
			var b := a + 1
			var c := a + n
			var d := c + 1
			indices.append_array([a, b, c, b, d, c])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_COLOR] = colors
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	return mi


static func build_water(w: WorldGen, parent: Node3D, mat: Material) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2(WorldGen.SIZE_X, WorldGen.SIZE_Z)
	plane.subdivide_width = 12
	plane.subdivide_depth = 80
	plane.material = mat
	var mi := MeshInstance3D.new()
	mi.name = "Water"
	mi.mesh = plane
	mi.position = Vector3(0.0, w.water_level, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi
