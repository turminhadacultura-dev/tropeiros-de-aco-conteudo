class_name WorldGen
extends RefCounted
## Gera o relevo dos Campos Gerais: coxilhas, lagos rasos, capões de mata,
## a trilha dos tropeiros (spline Catmull-Rom) e as clareiras dos acampamentos.
## Coordenadas do mundo centradas na origem: x, z em [-HALF, HALF].

const SIZE := 1024.0
const RES := 2.0
const N := 513
const HALF := SIZE * 0.5
const TRAIL_RADIUS := 11.0

var seed_value := 0
var rng := RandomNumberGenerator.new()

var heights := PackedFloat32Array()
var trail_mask := PackedFloat32Array()   # 1 = chão batido da trilha
var trail_dist := PackedFloat32Array()   # distância até a trilha (limitada)
var clearing := PackedFloat32Array()     # 1 = clareira de acampamento
var forest := PackedFloat32Array()       # densidade de mata (capões)

var trail := PackedVector3Array()
var site_points := PackedVector3Array()
var site_facing := PackedVector3Array()  # direção do acampamento para a trilha
var water_level := 0.0

var _n_base := FastNoiseLite.new()
var _n_ridge := FastNoiseLite.new()
var _n_detail := FastNoiseLite.new()
var _n_forest := FastNoiseLite.new()


func _init(p_seed: int) -> void:
	seed_value = p_seed
	rng.seed = p_seed
	_n_base.seed = p_seed
	_n_base.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_base.frequency = 0.0021
	_n_base.fractal_type = FastNoiseLite.FRACTAL_FBM
	_n_base.fractal_octaves = 5
	_n_ridge.seed = p_seed + 11
	_n_ridge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_ridge.frequency = 0.0032
	_n_ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_n_ridge.fractal_octaves = 3
	_n_detail.seed = p_seed + 23
	_n_detail.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_detail.frequency = 0.03
	_n_detail.fractal_octaves = 2
	_n_forest.seed = p_seed + 37
	_n_forest.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_forest.frequency = 0.0075
	_n_forest.fractal_type = FastNoiseLite.FRACTAL_FBM
	_n_forest.fractal_octaves = 3


func idx(i: int, j: int) -> int:
	return j * N + i


func raw_height(x: float, z: float) -> float:
	var h := _n_base.get_noise_2d(x, z) * 26.0
	var r := _n_ridge.get_noise_2d(x, z) * 0.5 + 0.5
	h += r * r * 12.0
	h += _n_detail.get_noise_2d(x, z) * 1.1
	# Morros nas bordas escondem o fim do mundo.
	var e := maxf(absf(x), absf(z)) / HALF
	h += pow(smoothstep(0.78, 1.0, e), 1.6) * 75.0
	return h


# ---------------------------------------------------------------- fases

func gen_heights() -> void:
	var total := N * N
	heights.resize(total)
	forest.resize(total)
	trail_mask.resize(total)
	trail_dist.resize(total)
	clearing.resize(total)
	trail_mask.fill(0.0)
	trail_dist.fill(99.0)
	clearing.fill(0.0)
	for j in N:
		var z := -HALF + j * RES
		for i in N:
			var x := -HALF + i * RES
			var id := j * N + i
			heights[id] = raw_height(x, z)
			forest[id] = smoothstep(0.0, 0.3, _n_forest.get_noise_2d(x, z))


func gen_water() -> void:
	var samples := PackedFloat32Array()
	var k := 0
	while k < heights.size():
		samples.append(heights[k])
		k += 7
	samples.sort()
	water_level = samples[int(samples.size() * 0.075)]
	# Lagos rasos: o fundo é comprimido para não passar de ~1,3 m.
	var floor_h := water_level - 1.3
	for id in heights.size():
		var h := heights[id]
		if h < floor_h:
			heights[id] = floor_h - (floor_h - h) * 0.08
		if h < water_level + 0.3:
			forest[id] = 0.0


func gen_trail() -> void:
	var pts: Array[Vector2] = []
	var pos := Vector2(rng.randf_range(-0.55, -0.42) * HALF, rng.randf_range(0.42, 0.55) * HALF)
	var heading := (-pos).angle() + rng.randf_range(-0.5, 0.5)
	pts.append(pos)
	for k in 19:
		heading += rng.randf_range(-0.7, 0.7)
		if pos.length() > HALF * 0.58:
			heading = lerp_angle(heading, (-pos).angle(), 0.55)
		pos += Vector2.from_angle(heading) * 60.0
		pos = pos.clamp(Vector2(-HALF * 0.72, -HALF * 0.72), Vector2(HALF * 0.72, HALF * 0.72))
		pts.append(pos)

	var raw := PackedVector2Array()
	for s in pts.size() - 1:
		var p0 := pts[maxi(s - 1, 0)]
		var p1 := pts[s]
		var p2 := pts[s + 1]
		var p3 := pts[mini(s + 2, pts.size() - 1)]
		for t in 30:
			raw.append(p1.cubic_interpolate(p2, p0, p3, float(t) / 30.0))
	raw.append(pts[pts.size() - 1])

	# Altura da trilha: terreno suavizado, nunca mais fundo que um vau raso.
	var th := PackedFloat32Array()
	th.resize(raw.size())
	for k in raw.size():
		th[k] = maxf(height_at(raw[k].x, raw[k].y), water_level - 0.3)
	for _pass in 3:
		var sm := th.duplicate()
		for k in raw.size():
			var acc := 0.0
			var cnt := 0
			for o in range(-10, 11):
				var q := clampi(k + o, 0, raw.size() - 1)
				acc += th[q]
				cnt += 1
			sm[k] = acc / cnt
		th = sm

	var theight := PackedFloat32Array()
	theight.resize(heights.size())
	var rc := int(ceil(TRAIL_RADIUS / RES))
	for k in raw.size():
		var p := raw[k]
		var ci := int(round((p.x + HALF) / RES))
		var cj := int(round((p.y + HALF) / RES))
		for dj in range(-rc, rc + 1):
			var j := cj + dj
			if j < 0 or j >= N:
				continue
			var dz := -HALF + j * RES - p.y
			for di in range(-rc, rc + 1):
				var i := ci + di
				if i < 0 or i >= N:
					continue
				var dx := -HALF + i * RES - p.x
				var d := sqrt(dx * dx + dz * dz)
				var id := j * N + i
				if d < trail_dist[id]:
					trail_dist[id] = d
					theight[id] = th[k]

	for id in heights.size():
		var d := trail_dist[id]
		if d >= TRAIL_RADIUS:
			continue
		var w := 1.0 - smoothstep(3.0, 10.5, d)
		var rut := (1.0 - smoothstep(0.0, 2.2, d)) * 0.12
		heights[id] = lerpf(heights[id], theight[id] - rut, w)
		trail_mask[id] = 1.0 - smoothstep(1.4, 2.9, d)
		forest[id] *= smoothstep(3.0, 9.0, d)

	trail.resize(raw.size())
	for k in raw.size():
		trail[k] = Vector3(raw[k].x, th[k], raw[k].y)


func gen_sites(count: int) -> void:
	var total := trail.size()
	for s in count:
		var f := lerpf(0.07, 0.96, float(s) / float(count - 1))
		var k := int(f * (total - 1))
		var p := trail[k]
		var tangent := trail[mini(k + 4, total - 1)] - trail[maxi(k - 4, 0)]
		tangent.y = 0.0
		tangent = tangent.normalized()
		var side := Vector3(-tangent.z, 0.0, tangent.x) * (1.0 if s % 2 == 0 else -1.0)
		var off := rng.randf_range(11.0, 14.0)
		var c := p + side * off
		if height_at(c.x, c.z) < water_level + 0.8 or trail_dist_at(c.x, c.z) < off - 3.0:
			side = -side
			c = p + side * off
		c.y = maxf(lerpf(p.y, height_at(c.x, c.z), 0.5), water_level + 0.8)
		site_points.append(c)
		site_facing.append(-side)
		_stamp_clearing(c, 12.0)
	# Pequena clareira no ponto de partida.
	var start := trail[0]
	start.y = height_at(start.x, start.z)
	_stamp_clearing(start, 8.0)


func _stamp_clearing(c: Vector3, radius: float) -> void:
	var rc := int(ceil(radius / RES)) + 1
	var ci := int(round((c.x + HALF) / RES))
	var cj := int(round((c.z + HALF) / RES))
	for dj in range(-rc, rc + 1):
		var j := cj + dj
		if j < 0 or j >= N:
			continue
		for di in range(-rc, rc + 1):
			var i := ci + di
			if i < 0 or i >= N:
				continue
			var dx := -HALF + i * RES - c.x
			var dz := -HALF + j * RES - c.z
			var d := sqrt(dx * dx + dz * dz)
			if d > radius:
				continue
			var id := j * N + i
			var w := 1.0 - smoothstep(radius * 0.45, radius, d)
			heights[id] = lerpf(heights[id], c.y, w)
			clearing[id] = maxf(clearing[id], 1.0 - smoothstep(radius * 0.55, radius * 0.95, d))
			forest[id] *= smoothstep(radius * 0.5, radius * 1.1, d)


# ---------------------------------------------------------------- consultas

func sample(arr: PackedFloat32Array, x: float, z: float) -> float:
	var fx := clampf((x + HALF) / RES, 0.0, N - 1.001)
	var fz := clampf((z + HALF) / RES, 0.0, N - 1.001)
	var i := int(fx)
	var j := int(fz)
	var tx := fx - i
	var tz := fz - j
	var a := arr[j * N + i]
	var b := arr[j * N + i + 1]
	var c := arr[(j + 1) * N + i]
	var d := arr[(j + 1) * N + i + 1]
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)


func height_at(x: float, z: float) -> float:
	return sample(heights, x, z)


func trail_dist_at(x: float, z: float) -> float:
	return sample(trail_dist, x, z)


func normal_at(x: float, z: float) -> Vector3:
	var hl := height_at(x - 1.0, z)
	var hr := height_at(x + 1.0, z)
	var hd := height_at(x, z - 1.0)
	var hu := height_at(x, z + 1.0)
	return Vector3(hl - hr, 2.0, hd - hu).normalized()


func trail_direction(k: int) -> Vector3:
	var a := trail[clampi(k - 3, 0, trail.size() - 1)]
	var b := trail[clampi(k + 3, 0, trail.size() - 1)]
	var d := b - a
	d.y = 0.0
	return d.normalized()


func height_image() -> Image:
	return Image.create_from_data(N, N, false, Image.FORMAT_RF, heights.to_byte_array())


func mask_image() -> Image:
	var bytes := PackedByteArray()
	bytes.resize(N * N * 4)
	for id in N * N:
		var o := id * 4
		bytes[o] = int(clampf(trail_mask[id], 0.0, 1.0) * 255.0)
		bytes[o + 1] = int(clampf(clearing[id], 0.0, 1.0) * 255.0)
		bytes[o + 2] = int(clampf(forest[id], 0.0, 1.0) * 255.0)
		bytes[o + 3] = 255
	return Image.create_from_data(N, N, false, Image.FORMAT_RGBA8, bytes)
