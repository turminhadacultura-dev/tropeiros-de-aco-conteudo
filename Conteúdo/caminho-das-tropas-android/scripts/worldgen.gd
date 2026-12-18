class_name WorldGen
extends RefCounted
## Gera um vale estreito e comprido nos Campos Gerais: fundo ondulado com
## lagoas, encostas de mata, a trilha dos tropeiros serpenteando de uma ponta
## à outra (spline Catmull-Rom), um riacho atravessando o vale e as
## clareiras dos acampamentos.
## Coordenadas centradas na origem: x em [-HALF_X, HALF_X], z em [-HALF_Z, HALF_Z].
## A viagem começa no sul (+Z) e termina no norte (-Z), no Pouso do Iapó.

const SIZE_X := 384.0
const SIZE_Z := 2560.0
const RES := 2.0
const NX := 193
const NZ := 1281
const HALF_X := SIZE_X * 0.5
const HALF_Z := SIZE_Z * 0.5
const TRAIL_RADIUS := 11.0
const WATER := -2.0

var seed_value := 0
var rng := RandomNumberGenerator.new()
## A era da fase (dados de `data/fases.json`): como o mundo é moldado.
var era := {}
var forma := "vale"
var cordas: Array[Dictionary] = []
var estradas := [0, 4, 8]


var heights := PackedFloat32Array()
var trail_mask := PackedFloat32Array()   # 1 = chão batido da trilha
var trail_dist := PackedFloat32Array()   # distância até a trilha (limitada)
var trail_side := PackedFloat32Array()   # distância lateral com sinal para os sulcos
var clearing := PackedFloat32Array()     # 1 = clareira
var forest := PackedFloat32Array()       # densidade de mata
var path_dist := PackedFloat32Array()    # distância até as picadas dos acampamentos

var trail := PackedVector3Array()
var trail_cum := PackedFloat32Array()    # distância acumulada ao longo da trilha
var site_points := PackedVector3Array()
var site_facing := PackedVector3Array()  # direção do acampamento para o ponto de acesso
var site_access := PackedVector3Array()  # ponto da trilha mais próximo do acampamento
var site_gate := PackedVector3Array()    # beira da trilha onde começa a picada (fita vermelha)
var site_path: Array[PackedVector3Array] = []  # picada: da trilha até o acampamento
var water_level := WATER
var stream_z := 0.0                      # onde o riacho cruza o vale

var _ctrl: Array[Vector2] = []           # pontos de controle da trilha
var _spline := PackedVector2Array()
var _valley_x := PackedFloat32Array()    # centro do vale por linha da grade
var _valley_w := PackedFloat32Array()    # meia-largura do fundo do vale por linha
## Serras em cima da trilha (pedido do usuário, 04/12/2026): trechos de subida forte,
## longe dos pousos e do vau. Vector3(x, z, altura).
const SERRAS := [0.18, 0.41, 0.69, 0.94]
const SERRA_RAIO := 40.0
var serras: Array[Vector3] = []

var _n_base := FastNoiseLite.new()
var _n_ridge := FastNoiseLite.new()
var _n_detail := FastNoiseLite.new()
var _n_forest := FastNoiseLite.new()
var _n_width := FastNoiseLite.new()


func _init(p_seed: int, p_era: Dictionary = {}) -> void:
	seed_value = p_seed
	era = p_era
	forma = era.get("forma", "vale")
	rng.seed = p_seed
	_n_base.seed = p_seed
	_n_base.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_base.frequency = 0.006
	_n_base.fractal_type = FastNoiseLite.FRACTAL_FBM
	_n_base.fractal_octaves = 4
	_n_ridge.seed = p_seed + 11
	_n_ridge.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_ridge.frequency = 0.012
	_n_ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	_n_ridge.fractal_octaves = 3
	_n_detail.seed = p_seed + 23
	_n_detail.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_detail.frequency = 0.03
	_n_detail.fractal_octaves = 2
	_n_forest.seed = p_seed + 37
	_n_forest.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_forest.frequency = 0.011
	_n_forest.fractal_type = FastNoiseLite.FRACTAL_FBM
	_n_forest.fractal_octaves = 3
	_n_width.seed = p_seed + 51
	_n_width.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_n_width.frequency = 0.004


func idx(i: int, j: int) -> int:
	return j * NX + i


static func gx(i: int) -> float:
	return -HALF_X + i * RES


static func gz(j: int) -> float:
	return -HALF_Z + j * RES


# ---------------------------------------------------------------- fases

## Traçado: pontos de controle de sul a norte, spline e centro do vale.
func gen_layout() -> void:
	var z := HALF_Z - 90.0
	var x := rng.randf_range(-30.0, 30.0)
	var lim := HALF_X - 115.0
	_ctrl.append(Vector2(x, z))
	while z > -HALF_Z + 90.0:
		z = maxf(z - rng.randf_range(75.0, 100.0), -HALF_Z + 90.0)
		x = clampf(x + rng.randf_range(-38.0, 38.0), -lim, lim)
		_ctrl.append(Vector2(x, z))

	_spline.clear()
	for s in _ctrl.size() - 1:
		var p0 := _ctrl[maxi(s - 1, 0)]
		var p1 := _ctrl[s]
		var p2 := _ctrl[s + 1]
		var p3 := _ctrl[mini(s + 2, _ctrl.size() - 1)]
		for t in 40:
			_spline.append(p1.cubic_interpolate(p2, p0, p3, float(t) / 40.0))
	_spline.append(_ctrl[_ctrl.size() - 1])

	# Centro do vale: a trilha suavizada (a trilha passeia dentro do vale).
	var segmento := _spline.size() - 2
	_valley_x.resize(NZ)
	_valley_w.resize(NZ)
	for j in NZ:
		var zz := gz(j)
		var acc := 0.0
		var wsum := 0.0
		for c in _ctrl:
			var w := exp(-pow((c.y - zz) / 110.0, 2.0))
			acc += c.x * w
			wsum += w
		_valley_x[j] = acc / maxf(wsum, 0.0001)
		if forma != "vale":
			while segmento > 0 and _spline[segmento].y < zz:
				segmento -= 1
			var a := _spline[segmento]
			var b := _spline[segmento + 1]
			_valley_x[j] = lerpf(a.x, b.x, clampf(inverse_lerp(a.y, b.y, zz), 0, 1))
		# A largura do vale é da fase: um vale de campos abertos ou um de mata fechada.
		var vale := float(era.get("vale", 1.0))
		_valley_w[j] = (62.0 + _n_width.get_noise_1d(zz) * 22.0) * vale

	# O riacho cruza o vale perto de 27% da viagem.
	stream_z = HALF_Z - SIZE_Z * 0.27

	serras.clear()
	for f: float in SERRAS:
		var p := _spline[int(f * (_spline.size() - 1))]
		serras.append(Vector3(p.x + rng.randf_range(-8.0, 8.0), p.y, rng.randf_range(15.0, 19.0)))


func raw_height(x: float, z: float, j: int) -> float:
	var vx := _valley_x[j]
	var vw := _valley_w[j]
	var d := absf(x - vx)
	# Fundo do vale: coxilhas suaves, com algumas lagoas.
	var h := 3.0 + _n_base.get_noise_2d(x, z) * 7.0
	h += _n_detail.get_noise_2d(x, z) * 0.8
	if forma != "vale":
		var topo := _relevo(x, z, x - vx, vw, h)
		return topo + 40.0 * smoothstep(HALF_X - 45, HALF_X, absf(x)) + 60.0 * smoothstep(HALF_Z - 70, HALF_Z, absf(z))
	# Serras atravessando a trilha.
	for s in serras:
		var dd := (Vector2(x - s.x, (z - s.y) * 0.8)).length() / SERRA_RAIO
		if dd < 3.0:
			h += s.z * exp(-dd * dd)
	# Encostas: sobem forte a partir da borda do fundo, com cristas.
	var wall := smoothstep(vw, vw + 75.0, d)
	var r := _n_ridge.get_noise_2d(x, z) * 0.5 + 0.5
	h += pow(wall, 1.25) * (48.0 + r * 18.0)
	# Bordas do mapa e as duas pontas do vale fechadas.
	var ex := smoothstep(HALF_X - 45.0, HALF_X, absf(x))
	h += ex * 40.0
	var ez := smoothstep(HALF_Z - 70.0, HALF_Z, absf(z))
	h += ez * 60.0
	return h


func gen_heights() -> void:
	var total := NX * NZ
	heights.resize(total)
	forest.resize(total)
	trail_mask.resize(total)
	trail_dist.resize(total)
	trail_side.resize(total)
	clearing.resize(total)
	trail_mask.fill(0.0)
	trail_dist.fill(99.0)
	clearing.fill(0.0)
	path_dist.resize(total)
	path_dist.fill(99.0)
	for j in NZ:
		var z := gz(j)
		for i in NX:
			var x := gx(i)
			var id := j * NX + i
			heights[id] = raw_height(x, z, j)
			var dens := smoothstep(-0.08, 0.28, _n_forest.get_noise_2d(x, z))
			# Encostas bem arborizadas; fundo com capões e campo aberto.
			var d := absf(x - _valley_x[j]) - _valley_w[j]
			dens = maxf(dens, smoothstep(-15.0, 25.0, d) * 0.85)
			# A densidade da mata é da fase (mata fechada ou campo aberto).
			if forma == "vila":
				var rua := minf(absf(fposmod(z, 51) - 25.5), absf(fposmod(absf(x - _valley_x[j]) - 1, 24) - 12))
				if absf(x - _valley_x[j]) < 90:
					clearing[id] = 0.15 + 0.32 * (1 - smoothstep(2, 4, rua))
			if forma == "vila" and absf(x - _valley_x[j]) < 107:
				dens = 0.0
			forest[id] = clampf(dens * float(era.get("mata", 1.0)), 0.0, 1.0)


func gen_water() -> void:
	# O nível da água é da fase (o Iapó cheio, o vale alagado).
	water_level = WATER + float(era.get("agua", 0.0))
	var floor_h := water_level - 1.3
	for id in heights.size():
		var h := heights[id]
		if forma == "bosque_gelo" and h < water_level + 0.04:
			heights[id] = water_level + 0.04
			forest[id] = 0.0
			continue
		if h < floor_h:
			heights[id] = floor_h - (floor_h - h) * 0.08
		if h < water_level + 0.3:
			forest[id] = 0.0


## Riacho atravessando o fundo do vale (raso: dá para passar a vau).
func gen_stream() -> void:
	var bed := water_level - 1.0
	for j in NZ:
		var z := gz(j)
		if absf(z - stream_z) > 70.0:
			continue
		for i in NX:
			var x := gx(i)
			var sz := stream_z + sin(x * 0.025) * 14.0 + sin(x * 0.07 + 1.0) * 4.0
			var d := absf(z - sz)
			if d > 42.0:
				continue
			var id := j * NX + i
			var h := heights[id]
			# Só no fundo do vale: some ao subir a encosta (nasce de uma mina).
			var dv := absf(x - _valley_x[j])
			if forma == "canion" and dv > 21.0:
				continue
			var floor_f := 1.0 - smoothstep(_valley_w[j] - 5.0, _valley_w[j] + 25.0, dv)
			# Várzea: o terreno desce suave até perto da água...
			var meadow := (1.0 - smoothstep(9.0, 40.0, d)) * floor_f
			h = lerpf(h, minf(h, water_level + 1.0), meadow)
			# ...e o leito do riacho é cavado no meio.
			var w := (1.0 - smoothstep(3.0, 7.5, d)) * floor_f
			heights[id] = lerpf(h, bed, w)
			if forma == "bosque_gelo":
				heights[id] = maxf(heights[id], water_level + 0.04)
			forest[id] *= smoothstep(5.0, 22.0, d)


func gen_trail() -> void:
	var raw := _spline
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
			sm[k] = maxf(acc / cnt, water_level - 0.3)
		th = sm

	# Vau: onde o terreno original está abaixo da água (o riacho), a trilha
	# desce até o leito raso, com rampas suaves (inclinação máxima de 12%).
	var ford_h := water_level + (0.18 if forma == "bosque_gelo" else -0.3)
	for k in raw.size():
		if height_at(raw[k].x, raw[k].y) < water_level + 0.1:
			th[k] = ford_h
	var max_step := 0.12 * 1.6
	for k in range(1, raw.size()):
		th[k] = minf(th[k], th[k - 1] + max_step)
	for k in range(raw.size() - 2, -1, -1):
		th[k] = minf(th[k], th[k + 1] + max_step)
	for k in raw.size():
		th[k] = maxf(th[k], ford_h)

	var theight := PackedFloat32Array()
	theight.resize(heights.size())
	_stamp_path(raw, th, TRAIL_RADIUS, theight)
	for id in heights.size():
		var d := trail_dist[id]
		if d >= TRAIL_RADIUS:
			continue
		var w := 1.0 - smoothstep(3.0, 10.5, d)
		var rut := (1.0 - smoothstep(0.0, 2.2, d)) * 0.12
		heights[id] = lerpf(heights[id], theight[id] - rut, w)
		trail_mask[id] = maxf(trail_mask[id], 1.0 - smoothstep(1.4, 2.9, d))
		forest[id] *= smoothstep(3.0, 9.0, d)

	trail.resize(raw.size())
	trail_cum.resize(raw.size())
	var acc_d := 0.0
	for k in raw.size():
		trail[k] = Vector3(raw[k].x, th[k], raw[k].y)
		if k > 0:
			acc_d += raw[k].distance_to(raw[k - 1])
		trail_cum[k] = acc_d


## Registra a distância mínima até uma polilinha (para trilhas e picadas).
func _stamp_path(pts: PackedVector2Array, th: PackedFloat32Array, radius: float, theight: PackedFloat32Array) -> void:
	var rc := int(ceil(radius / RES))
	for k in pts.size():
		var p := pts[k]
		var eixo := (pts[mini(k + 1, pts.size() - 1)] - pts[maxi(k - 1, 0)]).normalized()
		var ci := int(round((p.x + HALF_X) / RES))
		var cj := int(round((p.y + HALF_Z) / RES))
		for dj in range(-rc, rc + 1):
			var j := cj + dj
			if j < 0 or j >= NZ:
				continue
			var dz := gz(j) - p.y
			for di in range(-rc, rc + 1):
				var i := ci + di
				if i < 0 or i >= NX:
					continue
				var dx := gx(i) - p.x
				var d := sqrt(dx * dx + dz * dz)
				var id := j * NX + i
				if d < trail_dist[id]:
					trail_dist[id] = d
					trail_side[id] = eixo.x * dz - eixo.y * dx
					if theight.size() > 0:
						theight[id] = th[k]


## Índice do ponto da trilha que cruza o riacho (o vau).
func ford_index() -> int:
	var best_k := 0
	var best_d := INF
	for q in trail.size():
		var dd := absf(trail[q].z - stream_z)
		if dd < best_d:
			best_d = dd
			best_k = q
	return best_k


## Esconderijos do bando do Corvo: fundo na mata, longe da trilha
## (55–95 m), sem picada aberta: só os sinais levam até eles.
func gen_sites(count: int) -> void:
	var total := trail.size()
	for s in count:
		var f := lerpf(0.05, 0.97, float(s) / float(count - 1))
		var k := int(f * (total - 1))
		if s == 2:
			# O esconderijo 3 fica rio acima, perto do Iapó, antes do vau.
			k = maxi(ford_index() - 14, 0)
		var p := trail[k]
		var tangent := trail_direction(k)
		var best := Vector3.ZERO
		var best_score := -INF
		var best_side := Vector3.ZERO
		# Procura um lugar plano, seco, longe da trilha e dentro da mata fechada.
		for attempt in 48:
			var side := Vector3(-tangent.z, 0.0, tangent.x) * (1.0 if (attempt + s) % 2 == 0 else -1.0)
			var off := rng.randf_range(55.0, 95.0) if s != 2 else rng.randf_range(38.0, 58.0)
			var along := rng.randf_range(-20.0, 20.0)
			var c := p + side * off + tangent * along
			if absf(c.x) > HALF_X - 38.0:
				continue
			var h := height_at(c.x, c.z)
			if h < water_level + 1.6:
				continue
			var slope := 1.0 - normal_at(c.x, c.z).y
			var dens := sample(forest, c.x, c.z)
			var score := dens * 3.0 - slope * 6.0 - absf(h - p.y) * 0.12
			if trail_dist_at(c.x, c.z) < 45.0:
				score -= 5.0
			if s == 2:
				# Precisa de água por perto (o desafio dos bichos do rio).
				score -= _water_dist(c) * 0.15
			if score > best_score:
				best_score = score
				best = c
				best_side = side
		best.y = height_at(best.x, best.z)
		if forma != "vale":
			var base := maxf(water_level + 2.2, p.y)
			best.y = clampf(best.y, base - 0.4, base + 6.0)
			if forma == "canion":
				best.y = base + (88.0 if elevada(s) else 0.0)
			_stamp_clearing(best, 28.0 if s == count - 1 else 21.0)
		site_points.append(best)
		site_access.append(p)
		var face := p - best
		face.y = 0.0
		site_facing.append(face.normalized() if face.length() > 0.1 else -best_side)
		_stamp_clearing(best, 12.0)
		_make_picada(s, p, best)
	var start := trail[0]
	start.y = height_at(start.x, start.z)
	_stamp_clearing(start, 8.0)


## Distância (aprox., em passos de 4 m) até água funda a partir de c; 99 se não houver.
func _water_dist(c: Vector3) -> float:
	var best := 99.0
	for dz in range(-60, 61, 4):
		for dx in range(-60, 61, 4):
			if height_at(c.x + dx, c.z + dz) < water_level - 0.4:
				best = minf(best, Vector2(dx, dz).length())
	return best


## Pousos de tropeiros (ranchos de sapé e barro) ao longo do Caminho de Viamão.
## `specs`: [{"nome", "frac"}] ou {"nome", "ford": true} para o do vau.
## Cada um ganha uma clareira plana ao lado da trilha.
var pouso_points := PackedVector3Array()   # centro do terreiro (onde fica o fogo)
var pouso_facing := PackedVector3Array()   # do terreiro para a trilha
var pouso_cum := PackedFloat32Array()      # posição ao longo da trilha
var pouso_names: Array[String] = []
var pouso_ford: Array[bool] = []


func gen_pousos(specs: Array) -> void:
	var fk := ford_index()
	for spec in specs:
		var d := spec as Dictionary
		var is_ford := bool(d.get("ford", false))
		var k := int(float(d.get("frac", 0.5)) * (trail.size() - 1))
		if is_ford:
			k = maxi(fk - 16, 0)   # margem sul, logo antes do vau
		var best := Vector3.INF
		var best_score := -INF
		var best_k := k
		for dk in [0, 4, -4, 8, -8, 12, -12]:
			var kk := clampi(k + int(dk), 2, trail.size() - 3)
			var p := trail[kk]
			var tangent := trail_direction(kk)
			for sd in [1.0, -1.0]:
				var side := Vector3(-tangent.z, 0.0, tangent.x) * float(sd)
				var c := p + side * 17.0
				if not in_bounds(c.x, c.z, 40.0):
					continue
				var h := height_at(c.x, c.z)
				if h < water_level + 2.0:
					continue
				var score := -(1.0 - normal_at(c.x, c.z).y) * 10.0 - absf(h - p.y) * 0.4 - absf(float(dk)) * 0.05
				for sp in site_points:
					if Vector2(sp.x - c.x, sp.z - c.z).length() < 60.0:
						score -= 20.0
				if score > best_score:
					best_score = score
					best = c
					best_k = kk
		if best == Vector3.INF:
			continue
		var tp := trail[best_k]
		best.y = lerpf(height_at(best.x, best.z), tp.y, 0.5)
		pouso_points.append(best)
		var face := tp - best
		face.y = 0.0
		pouso_facing.append(face.normalized())
		pouso_cum.append(trail_cum[best_k])
		pouso_names.append(str(d.get("nome", "Pouso")))
		pouso_ford.append(is_ford)
		if forma == "canion":
			best.y = maxf(tp.y, water_level + 1.6)
			pouso_points[-1] = best
			_stamp_clearing(best, 26.0)
		_stamp_clearing(best, 15.0)


func ford_pouso_index() -> int:
	for i in pouso_ford.size():
		if pouso_ford[i]:
			return i
	return -1


## Rastro do esconderijo: da beira da trilha até ele, com uma curva no meio.
## Não abre caminho visível: só guarda a linha (os sinais vão nela) e
## evita árvore bem em cima dela, para o jogador conseguir passar.
func _make_picada(s: int, access: Vector3, camp: Vector3) -> void:
	var to := camp - access
	to.y = 0.0
	var dir := to.normalized()
	var side := Vector3(-dir.z, 0.0, dir.x)
	var gate := access + dir * 3.4
	var end := camp - dir * 6.0
	var mid := (gate + end) * 0.5 + side * rng.randf_range(9.0, 16.0) * (1.0 if s % 2 == 0 else -1.0)
	var pts := PackedVector3Array()
	var n := int(maxf(gate.distance_to(end), 4.0))
	for k in n + 1:
		var t := float(k) / n
		var a := gate.lerp(mid, t)
		var b := mid.lerp(end, t)
		var q := a.lerp(b, t)
		q.y = height_at(q.x, q.z)
		pts.append(q)
	if forma != "vale":
		_abrir_acesso(pts, access, camp, s)
	gate.y = height_at(gate.x, gate.z)
	site_gate.append(gate)
	site_path.append(pts)
	var rc := int(ceil(4.5 / RES))
	for q in pts:
		var ci := int(round((q.x + HALF_X) / RES))
		var cj := int(round((q.z + HALF_Z) / RES))
		for dj in range(-rc, rc + 1):
			var j := cj + dj
			if j < 0 or j >= NZ:
				continue
			for di in range(-rc, rc + 1):
				var i := ci + di
				if i < 0 or i >= NX:
					continue
				var d := Vector2(gx(i) - q.x, gz(j) - q.z).length()
				var id := j * NX + i
				if d < path_dist[id]:
					path_dist[id] = d


func path_dist_at(x: float, z: float) -> float:
	return sample(path_dist, x, z)


func _stamp_clearing(c: Vector3, radius: float, plano := 0.0) -> void:
	var rc := int(ceil(radius / RES)) + 1
	var ci := int(round((c.x + HALF_X) / RES))
	var cj := int(round((c.z + HALF_Z) / RES))
	for dj in range(-rc, rc + 1):
		var j := cj + dj
		if j < 0 or j >= NZ:
			continue
		for di in range(-rc, rc + 1):
			var i := ci + di
			if i < 0 or i >= NX:
				continue
			var dx := gx(i) - c.x
			var dz := gz(j) - c.z
			var d := sqrt(dx * dx + dz * dz)
			if d > radius:
				continue
			var id := j * NX + i
			var w := 1.0 - smoothstep(maxf(plano, radius * 0.45), radius, d)
			heights[id] = lerpf(heights[id], c.y, w)
			clearing[id] = maxf(clearing[id], 1.0 - smoothstep(radius * 0.55, radius * 0.95, d))
			forest[id] *= smoothstep(radius * 0.5, radius * 1.1, d)


# ---------------------------------------------------------------- consultas

func sample(arr: PackedFloat32Array, x: float, z: float) -> float:
	var fx := clampf((x + HALF_X) / RES, 0.0, NX - 1.001)
	var fz := clampf((z + HALF_Z) / RES, 0.0, NZ - 1.001)
	var i := int(fx)
	var j := int(fz)
	var tx := fx - i
	var tz := fz - j
	var a := arr[j * NX + i]
	var b := arr[j * NX + i + 1]
	var c := arr[(j + 1) * NX + i]
	var d := arr[(j + 1) * NX + i + 1]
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


func trail_length() -> float:
	return trail_cum[trail_cum.size() - 1]


## Índice do ponto da trilha mais próximo (busca linear; uso ocasional).
func nearest_trail_index(p: Vector3) -> int:
	var best := 0
	var bd := INF
	for k in trail.size():
		var d := Vector2(trail[k].x - p.x, trail[k].z - p.z).length_squared()
		if d < bd:
			bd = d
			best = k
	return best


func in_bounds(x: float, z: float, margin: float = 0.0) -> bool:
	return absf(x) < HALF_X - margin and absf(z) < HALF_Z - margin


func height_image() -> Image:
	return Image.create_from_data(NX, NZ, false, Image.FORMAT_RF, heights.to_byte_array())


func mask_image() -> Image:
	var bytes := PackedByteArray()
	bytes.resize(NX * NZ * 4)
	for id in NX * NZ:
		var o := id * 4
		bytes[o] = int(clampf(trail_mask[id], 0.0, 1.0) * 255.0)
		bytes[o + 1] = int(clampf(clearing[id], 0.0, 1.0) * 255.0)
		bytes[o + 2] = int(clampf(forest[id], 0.0, 1.0) * 255.0)
		if (forma == "vila" and clearing[id] > 0.08) or (forma != "vale" and clearing[id] >= 0.35):
			bytes[o] = 255
		if forma in ["canion", "arenito", "furnas", "ferrovia"] and id > NX and id < heights.size() - NX:
			if absf(heights[id+1] - heights[id-1]) > 3 or absf(heights[id+NX] - heights[id-NX]) > 3:
				bytes[o] = 255
		bytes[o + 3] = 255
	return Image.create_from_data(NX, NZ, false, Image.FORMAT_RGBA8, bytes)


## Leito do trem além das pontas da trilha (Fase 2): tira a mata de cima e
## marca o chão batido, para o trem não atravessar árvore ao sair do túnel.
func abrir_leito(pts: PackedVector3Array) -> void:
	var rc := 4
	for p in pts:
		var ci := int(round((p.x + HALF_X) / RES))
		var cj := int(round((p.z + HALF_Z) / RES))
		for dj in range(-rc, rc + 1):
			var j := cj + dj
			if j < 0 or j >= NZ:
				continue
			for di in range(-rc, rc + 1):
				var i := ci + di
				if i < 0 or i >= NX:
					continue
				var d := Vector2(gx(i) - p.x, gz(j) - p.z).length()
				var id := j * NX + i
				forest[id] *= smoothstep(3.0, 8.0, d)
				trail_mask[id] = maxf(trail_mask[id], 1.0 - smoothstep(1.4, 2.9, d))
				trail_dist[id] = minf(trail_dist[id], d)


## A corredeira do Iapó (a Fase 5): o canal fundo que corta a picada da
## mata. O canal é cavado no terreno (antes de a malha nascer) para que a
## água e o leito andem juntos: quem entra nele precisa nadar.
## `eixo` é a direção da correnteza (ao longo do canal) e `frente` a da
## travessia (o caminho da picada, do ponto de vista de quem chega).
func abrir_corredeira(centro: Vector3, eixo: Vector3, frente: Vector3,
		largura: float, comprimento: float, fundo: float) -> void:
	var ex := Vector2(eixo.x, eixo.z).normalized()
	var fr := Vector2(frente.x, frente.z).normalized()
	var rc := int(ceil(comprimento * 0.5 / RES)) + 2
	var ci := int(round((centro.x + HALF_X) / RES))
	var cj := int(round((centro.z + HALF_Z) / RES))
	for dj in range(-rc, rc + 1):
		var j := cj + dj
		if j < 0 or j >= NZ:
			continue
		for di in range(-rc, rc + 1):
			var i := ci + di
			if i < 0 or i >= NX:
				continue
			var d := Vector2(gx(i) - centro.x, gz(j) - centro.z)
			var id := j * NX + i
			# Quanto cavar aqui: o canal tem fundo reto, para a agua ter
			# profundidade de verdade em toda a travessia.
			if forma == "corredeira":
				var margem := (1.0 - smoothstep(7, 12, absf(d.dot(fr)))) * (1.0 - smoothstep(5, 10, absf(d.dot(ex))))
				heights[id] = lerpf(heights[id], water_level + 0.34, margem)
			var prof := heights[id] - fundo
			if prof <= 0.0:
				continue
			# A rampa da margem tem de caber a descida: se o canal for
			# cavado num ponto alto, o jogador cai num poco de 7 m sem
			# saida (a borda do jogador sobe 50 graus). A rampa e larga
			# na medida da descida.
			var run := clampf(prof * 1.3, 1.2, largura * 0.5 * 0.95)
			var w := 1.0 - smoothstep(largura * 0.5 - run, largura * 0.5, absf(d.dot(fr)))
			# Nas pontas o canal se fecha: nao da para contornar pelo mato.
			w *= 1.0 - smoothstep(comprimento * 0.5 - 4.0, comprimento * 0.5, absf(d.dot(ex)))
			if w <= 0.0:
				continue
			heights[id] -= prof * w
			forest[id] *= 1.0 - w


func _relevo(x: float, z: float, lateral: float, largura: float, h: float) -> float:
	var d := absf(lateral)
	var crista := _n_ridge.get_noise_2d(x, z)
	var campo := 2.8 + (h - 3.0) * 0.42
	var encosta := smoothstep(largura, largura + 68, d)
	match forma:
		"ferrovia":
			var corte := 1.0 - smoothstep(38, 80, minf(absf(z - 657), absf(z + 426)))
			return campo + encosta * (30 + crista * 5) + 9 * smoothstep(6, 14, d) * corte
		"mata_ruinas":
			return h + smoothstep(24, 105, d) * (32 + 6 * sin(z * 0.032))
		"furnas":
			var raio := Vector2(d - 64, fposmod(z + 95 * signf(lateral), 180) - 90).length()
			return campo + 14 * smoothstep(24, 40, d) - 22 * (1 - smoothstep(22, 30, raio)) + 10 * encosta
		"corredeira":
			var rio := absf(lateral - 43 * sin(z * 0.011))
			var banco := smoothstep(0.3, 0.7, crista) * (1 - smoothstep(0, 6, rio))
			return lerpf(-3.1 + 3.4 * banco, campo + encosta * (19 + 5 * crista), smoothstep(8, 21, rio))
		"planalto_muros":
			return h + smoothstep(12, 94, d) * (9 + 4 * sin(0.025 * z + x * 0.03))
		"arenito":
			var torre := Vector2(fposmod(x + 26, 52) - 26, fposmod(z + 19 * floorf((x + 26) / 52), 69) - 34.5).length()
			return campo + smoothstep(18, 38, d) * (1 - smoothstep(5 + 2 * crista, 12 + 2 * crista, torre)) * (27 + crista * 12) + 8 * encosta
		"vila":
			return 4.5 + z * 0.001 + 0.06 * h + 7 * smoothstep(109, 162, d)
		"bosque_gelo":
			var lago := smoothstep(24, 39, d) * smoothstep(0.12, 0.36, _n_base.get_noise_2d(x, z))
			return lerpf(campo + encosta * (15 + 5 * crista), -2.5, lago)
		"canion":
			var margem := 20 + 3 * sin(z * 0.045)
			var canal := absf(lateral - 12 - 2 * sin(z * 0.07))
			var piso := lerpf(-3.0, campo, smoothstep(2, 6, canal))
			return piso + smoothstep(margem, margem + 12, d) * (97 + 17 * crista)
	return h

func elevada(i: int) -> bool:
	return forma == "canion" and i in [3, 6, 8]

# Escolhe uma única amostra por vértice. Assim curvas próximas não somam desnível.
func _abrir_acesso(pts: PackedVector3Array, inicio: Vector3, fim: Vector3, s: int) -> void:
	var perto := {}
	var largura := 9.0 if s in estradas else 7.0
	var alto := elevada(s)
	for k in pts.size():
		var q := pts[k]
		var ci := roundi((q.x + HALF_X) / RES)
		var cj := roundi((q.z + HALF_Z) / RES)
		for j in range(maxi(cj - 5, 0), mini(cj + 6, NZ)):
			for i in range(maxi(ci - 5, 0), mini(ci + 6, NX)):
				var dist := Vector2(gx(i) - q.x, gz(j) - q.z).length()
				var id := j * NX + i
				if dist < largura and (not perto.has(id) or dist < perto[id].x):
					perto[id] = Vector2(dist, k)
	var baixo := int(pts.size() * 0.39)
	var cima := int(pts.size() * 0.60)
	for id in perto:
		var amostra: Vector2 = perto[id]
		var t := amostra.y / (pts.size() - 1)
		var peso := smoothstep(0.08, 0.76, t)
		if alto:
			peso = smoothstep(baixo + 4, cima - 4, amostra.y)
		var piso := lerpf(inicio.y, fim.y, peso)
		var w := (1 - smoothstep(3.8, largura, amostra.x)) * smoothstep(0, 5, amostra.y)
		heights[id] = lerpf(heights[id], piso, w)
		forest[id] *= 1.0 - w
		if s in estradas or forma == "vila":
			# A faixa de terra é visual. A trilha principal continua guiando a IA.
			clearing[id] = maxf(clearing[id], 0.48 * (1.0 - smoothstep(1.5, 3.2, amostra.x)))
	for k in pts.size():
		pts[k].y = height_at(pts[k].x, pts[k].z)
	if alto:
		cordas.append({"base": pts[baixo], "topo": pts[cima], "toca": s})
