class_name Vegetation
extends Node3D
## Espalha araucárias, pinheirinhos, arbustos e pedras pelo mundo.
## As instâncias são agrupadas em células com MultiMesh; cada célula tem
## uma versão detalhada (perto) e uma simplificada (longe), trocadas por
## visibility range com transição suave.

const CELL := 128.0
const NEAR_END := 230.0
const FAR_END := 1200.0

var world: WorldGen
var _colliders: StaticBody3D
var _trunk_shape := CylinderShape3D.new()
## Arbustos por célula de 8 m: Vector4(x, z, raio, topo em y). Os vigias do
## Corvo não enxergam através deles (as moitas não têm colisão física).
const BUSH_CELL := 8.0
var _bushes := {}


func build(w: WorldGen, mats: Dictionary) -> void:
	world = w
	var bark: Material = mats["bark"]
	var leaves: Material = mats["leaves"]
	var young_leaves: Material = mats["young_leaves"]
	var young_bark: Material = mats["young_bark"]
	var bush_mat: Material = mats["bush"]
	var rock_mat: Material = mats["rock"]

	_colliders = StaticBody3D.new()
	_colliders.name = "TreeColliders"
	add_child(_colliders)
	_trunk_shape.radius = 0.45
	_trunk_shape.height = 6.0

	var adult_variants := 4
	var kinds: Array[Dictionary] = []
	for v in adult_variants:
		kinds.append({
			"near": Flora.araucaria_adult(101 + v * 17, true, bark, leaves),
			"far": Flora.araucaria_adult(101 + v * 17, false, bark, leaves),
			"list": [] as Array[Transform3D], "shadow": true,
		})
	for v in 2:
		kinds.append({
			"near": Flora.araucaria_young(501 + v * 9, true, young_bark, young_leaves),
			"far": Flora.araucaria_young(501 + v * 9, false, young_bark, young_leaves),
			"list": [] as Array[Transform3D], "shadow": true,
		})
	for v in 3:
		kinds.append({
			"near": Flora.bush(801 + v * 5, true, bush_mat),
			"far": Flora.bush(801 + v * 5, false, bush_mat),
			"list": [] as Array[Transform3D], "shadow": true, "near_end": 140.0, "far_end": 420.0,
		})
	for v in 3:
		kinds.append({
			"near": Flora.rock(901 + v * 3, true, rock_mat),
			"far": Flora.rock(901 + v * 3, false, rock_mat),
			"list": [] as Array[Transform3D], "shadow": true, "near_end": 120.0, "far_end": 500.0,
		})

	var rng := RandomNumberGenerator.new()
	rng.seed = w.seed_value + 99

	# Araucárias: grade com jitter; probabilidade segue a densidade dos capões.
	var spacing := 7.0
	var cnt_x := int(WorldGen.SIZE_X / spacing)
	var cnt_z := int(WorldGen.SIZE_Z / spacing)
	for gj in cnt_z:
		for gi in cnt_x:
			var x := -WorldGen.HALF_X + (gi + rng.randf()) * spacing
			var z := -WorldGen.HALF_Z + (gj + rng.randf()) * spacing
			var roll := rng.randf()
			var young_roll := rng.randf()
			var dens := w.sample(w.forest, x, z)
			if roll > dens * 0.8 + 0.01:
				continue
			if not _free_spot(x, z, 4.5, 0.42):
				continue
			var h := w.height_at(x, z)
			var s := rng.randf_range(0.75, 1.2)
			var kind := rng.randi_range(0, adult_variants - 1)
			if young_roll < 0.22 + (1.0 - dens) * 0.3:
				kind = adult_variants + rng.randi_range(0, 1)
				s = rng.randf_range(0.7, 1.3)
			(kinds[kind]["list"] as Array[Transform3D]).append(_xform(rng, x, h - 0.35, z, s, 0.04))
			if kind < adult_variants:
				_add_trunk(Vector3(x, h, z), s)

	# Arbustos: sub-bosque dos capões e bordas da mata.
	spacing = 5.0
	cnt_x = int(WorldGen.SIZE_X / spacing)
	cnt_z = int(WorldGen.SIZE_Z / spacing)
	for gj in cnt_z:
		for gi in cnt_x:
			var x := -WorldGen.HALF_X + (gi + rng.randf()) * spacing
			var z := -WorldGen.HALF_Z + (gj + rng.randf()) * spacing
			var roll := rng.randf()
			var dens := w.sample(w.forest, x, z)
			var edge := 1.0 - absf(dens - 0.35) * 2.5
			if roll > dens * 0.6 + maxf(edge, 0.0) * 0.2 + 0.01:
				continue
			if not _free_spot(x, z, 2.8, 0.5):
				continue
			var h := w.height_at(x, z)
			var kind := adult_variants + 2 + rng.randi_range(0, 2)
			var s := rng.randf_range(0.6, 1.5)
			(kinds[kind]["list"] as Array[Transform3D]).append(_xform(rng, x, h - 0.15, z, s, 0.1))
			_add_bush(x, z, h, s)

	# Mato fechado em volta dos esconderijos: não dá para vê-los de longe.
	for sp in w.site_points:
		for attempt in 110:
			var a := rng.randf() * TAU
			var r := rng.randf_range(14.0, 30.0)
			var x := sp.x + cos(a) * r
			var z := sp.z + sin(a) * r
			if not _free_spot(x, z, 4.0, 0.6) or w.path_dist_at(x, z) < 1.6:
				continue
			var h := w.height_at(x, z)
			var kind := adult_variants + 2 + rng.randi_range(0, 2)
			var s := rng.randf_range(1.1, 1.9)
			(kinds[kind]["list"] as Array[Transform3D]).append(_xform(rng, x, h - 0.15, z, s, 0.1))
			_add_bush(x, z, h, s)

	# Pedras: mais comuns nas encostas.
	spacing = 12.0
	cnt_x = int(WorldGen.SIZE_X / spacing)
	cnt_z = int(WorldGen.SIZE_Z / spacing)
	for gj in cnt_z:
		for gi in cnt_x:
			var x := -WorldGen.HALF_X + (gi + rng.randf()) * spacing
			var z := -WorldGen.HALF_Z + (gj + rng.randf()) * spacing
			var roll := rng.randf()
			var slope := 1.0 - w.normal_at(x, z).y
			if roll > 0.05 + slope * 1.2:
				continue
			if not _free_spot(x, z, 2.5, 0.9):
				continue
			var h := w.height_at(x, z)
			var kind := adult_variants + 5 + rng.randi_range(0, 2)
			var t := _xform(rng, x, h - 0.25, z, rng.randf_range(0.4, 1.8), 0.4)
			(kinds[kind]["list"] as Array[Transform3D]).append(t)

	for k in kinds:
		var list: Array[Transform3D] = k["list"]
		_spawn_cells(k["near"], k["far"], list, float(k.get("near_end", NEAR_END)), float(k.get("far_end", FAR_END)), bool(k["shadow"]))


func _add_bush(x: float, z: float, h: float, s: float) -> void:
	var key := Vector2i(floori(x / BUSH_CELL), floori(z / BUSH_CELL))
	if not _bushes.has(key):
		_bushes[key] = []
	(_bushes[key] as Array).append(Vector4(x, z, 1.05 * s, h - 0.15 + 1.45 * s))


## A linha de `a` até `b` passa por dentro de alguma moita?
func bush_blocks(a: Vector3, b: Vector3, margin: float = 0.8) -> bool:
	var d := b - a
	var n := int(d.length() / 0.8)
	for k in range(0 if margin > 1.0 else 1, n + 1):
		var p := a + d * (float(k) / (n + 1))
		var key := Vector2i(floori(p.x / BUSH_CELL), floori(p.z / BUSH_CELL))
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				var list: Variant = _bushes.get(key + Vector2i(dx, dz))
				if list == null:
					continue
				for bu: Vector4 in list:
					if p.y < bu.w and Vector2(p.x - bu.x, p.z - bu.y).length() < bu.z * margin:
						return true
	return false


func _free_spot(x: float, z: float, trail_clear: float, max_slope: float) -> bool:
	var h := world.height_at(x, z)
	if h < world.water_level + 0.35:
		return false
	if world.trail_dist_at(x, z) < trail_clear:
		return false
	if world.sample(world.clearing, x, z) > 0.02:
		return false
	if world.path_dist_at(x, z) < trail_clear * 0.45:
		return false
	if 1.0 - world.normal_at(x, z).y > max_slope:
		return false
	return true


func _xform(rng: RandomNumberGenerator, x: float, y: float, z: float, s: float, tilt: float) -> Transform3D:
	var b := Basis(Vector3.UP, rng.randf() * TAU)
	var axis := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1))
	if axis.length() > 0.01:
		b = Basis(axis.normalized(), rng.randf_range(-tilt, tilt)) * b
	b = b.scaled(Vector3(s, s, s))
	return Transform3D(b, Vector3(x, y, z))


func _add_trunk(p: Vector3, s: float) -> void:
	var owner_id := _colliders.create_shape_owner(_colliders)
	_colliders.shape_owner_set_transform(owner_id, Transform3D(Basis(), p + Vector3(0, 2.5, 0)))
	_colliders.shape_owner_add_shape(owner_id, _trunk_shape)


func _spawn_cells(near: Mesh, far: Mesh, list: Array[Transform3D], near_end: float, far_end: float, shadows: bool) -> void:
	var buckets := {}
	for t in list:
		var key := Vector2i(floori((t.origin.x + WorldGen.HALF_X) / CELL), floori((t.origin.z + WorldGen.HALF_Z) / CELL))
		if not buckets.has(key):
			buckets[key] = [] as Array[Transform3D]
		(buckets[key] as Array[Transform3D]).append(t)
	for key in buckets:
		var cell: Array[Transform3D] = buckets[key]
		_make_mmi(near, cell, 0.0, near_end, shadows)
		_make_mmi(far, cell, near_end, far_end, false)


func _make_mmi(mesh: Mesh, list: Array[Transform3D], begin: float, end: float, shadows: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = list.size()
	for k in list.size():
		var t := list[k]
		mm.set_instance_transform(k, t)
		var hv := fposmod(sin(t.origin.x * 12.9898 + t.origin.z * 78.233) * 43758.5453, 1.0)
		mm.set_instance_custom_data(k, Color(hv, 0, 0, 0))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.visibility_range_begin = begin
	mmi.visibility_range_end = end
	mmi.visibility_range_begin_margin = 12.0 if begin > 0.0 else 0.0
	mmi.visibility_range_end_margin = 12.0
	mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
