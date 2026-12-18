class_name Vegetation
extends Node3D
## Espalha araucárias, pinheirinhos, arbustos e pedras pelo mundo.
## As instâncias são agrupadas em células com MultiMesh; cada célula tem
## uma versão detalhada (perto) e uma simplificada (longe), trocadas por
## visibility range com transição suave.

const CELL := 128.0
const NEAR_END := 230.0
const FAR_END := 1200.0

## Multiplicador da densidade de arvores (1.0 = normal; 0.7 = perfil leve).
## Vem do modulo Qualidade: quanto menor, menos arvores e menos peso na tela.
var densidade := 1.0
## A densidade das moitas é da fase (mata fechada ou campo aberto).
var arbustos := 1.0
## Distancia em que a arvore detalhada vira a simplificada (o perfil leve usa menos).
var near_end := NEAR_END
## Distancia em que a arvore simplificada some de vez (o perfil leve some antes).
var far_end := FAR_END

var world: WorldGen
var _colliders: StaticBody3D
var _trunk_shape := CylinderShape3D.new()
## Arbustos por célula de 8 m: Vector4(x, z, raio, topo em y). Os vigias do
## Corvo não enxergam através deles (as moitas não têm colisão física).
const BUSH_CELL := 8.0
var _bushes := {}
## Cada MultiMeshInstance3D com as distâncias originais do seu tipo de planta.
var _lod_original: Array = []


var pinheiros := {}

func build(w: WorldGen, mats: Dictionary) -> void:
	world = w
	var bark: Material = mats["bark"]
	var leaves: Material = mats["leaves"]
	var young_leaves: Material = mats["young_leaves"]
	var young_bark: Material = mats["young_bark"]
	var bush_mat: Material = mats["bush"]
	var dead_bark: Material = mats.get("dead_bark", bark)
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

	# Modelos do Blender (art/modelos/vegetacao/), se existirem, no lugar das árvores por código:
	# andares 0, 1 e 3 = adulta madura; 2 = gigante centenária; jovens = araucaria_jovem.
	var adulta := _modelo("vegetacao/araucaria_adulta", {"folha": leaves}, bark)
	var gigante := _modelo("vegetacao/araucaria_gigante", {"folha": leaves}, bark)
	var jovem := _modelo("vegetacao/araucaria_jovem", {"folha": young_leaves}, young_bark)
	var seca := _modelo("vegetacao/araucaria_seca", {"seca": dead_bark}, dead_bark)
	var adulta_b := _modelo("vegetacao/araucaria_adulta", {"folha": mats.get("leaves_b", leaves)}, bark)
	for v in adult_variants:
		var mod := gigante if v == 2 and not gigante.is_empty() else (adulta_b if v == 3 and not adulta_b.is_empty() else adulta)
		if not mod.is_empty():
			kinds[v]["near"] = mod["near"]
			kinds[v]["far"] = mod["far"]
	if not jovem.is_empty():
		for v in 2:
			kinds[adult_variants + v]["near"] = jovem["near"]
			kinds[adult_variants + v]["far"] = jovem["far"]
	var seca_kind := _novo_tipo(kinds, seca)

	# Plantas do capão (desenho caminho.jpg): moitas verde, de outono e dourada no lugar das 3
	# moitas por código; samambaia entre as moitas; jerivá e árvore de copa redonda entre as araucárias.
	var twig: Material = mats.get("bush_twig", bush_mat)
	var moitas := [
		_modelo("vegetacao/arbusto_verde", {"folha": bush_mat, "galho": twig}, bush_mat),
		_modelo("vegetacao/arbusto_outono", {"folha": mats.get("bush_outono", bush_mat), "galho": twig}, bush_mat),
		_modelo("vegetacao/arbusto_dourado", {"folha": mats.get("bush_dourado", bush_mat), "galho": twig}, bush_mat),
	]
	for v in 3:
		if not (moitas[v] as Dictionary).is_empty():
			kinds[adult_variants + 2 + v]["near"] = moitas[v]["near"]
			kinds[adult_variants + 2 + v]["far"] = moitas[v]["far"]
	var fern_kind := _novo_tipo(kinds, _modelo("vegetacao/samambaia", {}, mats.get("fern", bush_mat)), false)
	var jeriva_kind := _novo_tipo(kinds, _modelo("vegetacao/jeriva",
			{"folha": mats.get("palm_leaves", leaves), "palha": mats.get("palm_dead", leaves)}, mats.get("palm_bark", bark)))
	var capao_bark: Material = mats.get("capao_bark", bark)
	var capao_out_kind := _novo_tipo(kinds, _modelo("vegetacao/arvore_capao", {"copa": mats.get("capao_outono", leaves)}, capao_bark))
	var capao_verde_kind := _novo_tipo(kinds, _modelo("vegetacao/arvore_capao", {"copa": mats.get("capao_verde", leaves)}, capao_bark))

	# Árvores e moitas novas (referências Designer e vegetação 1-2): imbuia de copa larga,
	# bracatinga fina, erva-mate baixa; moita baixa espalhada e moita alta.
	var outras: Array[int] = []
	for tipo in [
		_novo_tipo(kinds, _modelo("vegetacao/arvore_imbuia", {"copa": mats.get("imbuia_copa", leaves)}, capao_bark)),
		_novo_tipo(kinds, _modelo("vegetacao/arvore_bracatinga", {"copa": mats.get("bracatinga_copa", leaves)}, mats.get("dead_bark", bark))),
		_novo_tipo(kinds, _modelo("vegetacao/arvore_erva_mate", {"copa": mats.get("erva_copa", leaves)}, mats.get("dead_bark", bark))),
		capao_out_kind, capao_verde_kind, jeriva_kind]:
		if tipo >= 0:
			outras.append(tipo)
	var moitas_novas: Array[int] = []
	for tipo in [
		_novo_tipo(kinds, _modelo("vegetacao/arbusto_baixo", {"folha": mats.get("bush_b", bush_mat), "galho": twig}, bush_mat)),
		_novo_tipo(kinds, _modelo("vegetacao/arbusto_alto", {"folha": mats.get("bush_c", bush_mat), "galho": twig}, bush_mat))]:
		if tipo >= 0:
			moitas_novas.append(tipo)
	for k in moitas_novas:
		kinds[k]["near_end"] = 140.0
		kinds[k]["far_end"] = 420.0
	var capim_kind := _novo_tipo(kinds, _modelo("vegetacao/capim_dourado", {"capim": mats.get("capim_dourado", bush_mat)}, bush_mat), false)
	if capim_kind >= 0:
		kinds[capim_kind]["near_end"] = 70.0
		kinds[capim_kind]["far_end"] = 140.0
	var rochedo_kind := _novo_tipo(kinds, _modelo("vegetacao/rochedo",
			{"liquen": mats.get("liquen", rock_mat), "musgo": mats.get("musgo", rock_mat)}, rock_mat))
	if rochedo_kind >= 0:
		kinds[rochedo_kind]["near_end"] = 160.0
		kinds[rochedo_kind]["far_end"] = 700.0
	# Pedras do Blender (pedra_1..3) no lugar das três por código.
	var musgo_mat: Material = mats.get("musgo", rock_mat)
	for v in 3:
		var mod_p := _modelo("vegetacao/pedra_" + str(v + 1),
				{"pedra": rock_mat, "musgo": musgo_mat, "liquen": mats.get("liquen", rock_mat)}, rock_mat)
		if not mod_p.is_empty():
			kinds[adult_variants + 5 + v]["near"] = mod_p["near"]
			kinds[adult_variants + 5 + v]["far"] = mod_p["far"]
	# Gravatá (bromélia do chão da mata) e tábua (planta da beira d'água).
	var gravata_kind := _novo_tipo(kinds, _modelo("vegetacao/gravata",
			{"folha": mats.get("palm_leaves", leaves), "miolo": mats.get("palm_dead", leaves)}, leaves), false)
	var taboa_kind := _novo_tipo(kinds, _modelo("vegetacao/taboa",
			{"folha": mats.get("palm_leaves", leaves), "haste": mats.get("palm_dead", leaves)}, leaves), false)
	# Chão de pinhões: as grimpas e os pinhões caídos no chão da mata.
	var pinhao_kind := _novo_tipo(kinds, _modelo("vegetacao/chao_pinhoes",
			{"pinhao": mats.get("bush_twig", bush_mat), "grimpa": mats.get("dead_bark", bark)}, bush_mat), false)
	var arvores_com_tronco: Array[int] = [seca_kind, jeriva_kind, capao_out_kind, capao_verde_kind]
	arvores_com_tronco.append_array(outras)

	var rng := RandomNumberGenerator.new()
	rng.seed = w.seed_value + 99
	# Aglomerados de araucária (pedido do usuário, 04/12/2026): manchas onde elas quase tomam
	# conta, outras com poucas. Fora das manchas o capão é das outras árvores.
	var aglo := FastNoiseLite.new()
	aglo.seed = w.seed_value + 313
	aglo.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	aglo.frequency = 0.0085
	aglo.fractal_octaves = 2
	var perto_pouso := func(x: float, z: float) -> float:
		var best := 0.0
		for pp in w.pouso_points:
			var d := Vector2(pp.x - x, pp.z - z).length()
			best = maxf(best, 1.0 - smoothstep(30.0, 110.0, d))
		return best

	# Árvores: grade com jitter; probabilidade segue a densidade dos capões e os aglomerados.
	# A grade fica maior conforme a densidade cai (perfil leve: menos árvores, menos peso).
	var spacing := 7.0 / maxf(densidade, 0.05)
	var cnt_x := int(WorldGen.SIZE_X / spacing)
	var cnt_z := int(WorldGen.SIZE_Z / spacing)
	for gj in cnt_z:
		for gi in cnt_x:
			var x := -WorldGen.HALF_X + (gi + rng.randf()) * spacing
			var z := -WorldGen.HALF_Z + (gj + rng.randf()) * spacing
			var roll := rng.randf()
			var young_roll := rng.randf()
			var dens := w.sample(w.forest, x, z)
			var ag := smoothstep(0.05, 0.4, aglo.get_noise_2d(x, z))
			var pp: float = perto_pouso.call(x, z)
			if roll > dens * 0.8 + ag * 0.3 + pp * 0.22 + 0.01:
				continue
			if not _free_spot(x, z, 4.5, 0.42):
				continue
			var h := w.height_at(x, z)
			var s := rng.randf_range(0.75, 1.2)
			var kind := rng.randi_range(0, adult_variants - 1)
			var hv := fposmod(sin(x * 3.71 + z * 9.13) * 9137.13, 1.0)
			var arau := 0.22 + ag * 0.75 + pp * 0.6
			if young_roll < 0.22 + (1.0 - dens) * 0.3:
				kind = adult_variants + rng.randi_range(0, 1)
				s = rng.randf_range(0.7, 1.3)
			elif seca_kind >= 0 and hv < 0.04:
				kind = seca_kind
			elif not outras.is_empty() and fposmod(hv * 131.7, 1.0) > arau:
				kind = outras[int(fposmod(hv * 977.0, 1.0) * outras.size())]
				s = rng.randf_range(0.8, 1.25)
			(kinds[kind]["list"] as Array[Transform3D]).append(_xform(rng, x, h - 0.35, z, s, 0.04))
			if kind < adult_variants:
				pinheiros[Vector2i(roundi(x / 4), roundi(z / 4))] = Vector3(x, h, z)
			if kind < adult_variants or kind in arvores_com_tronco:
				_add_trunk(Vector3(x, h, z), s)

	# Araucárias em volta dos pousos: o tropeiro pousava à sombra delas.
	for pc in w.pouso_points:
		for attempt in 90:
			var a := rng.randf() * TAU
			var r := rng.randf_range(24.0, 95.0)
			var x := pc.x + cos(a) * r
			var z := pc.z + sin(a) * r
			if not _free_spot(x, z, 6.0, 0.42) or w.path_dist_at(x, z) < 3.0:
				continue
			var h := w.height_at(x, z)
			var young := rng.randf() < 0.3
			var kind := adult_variants + rng.randi_range(0, 1) if young else rng.randi_range(0, adult_variants - 1)
			var s := rng.randf_range(0.8, 1.25)
			(kinds[kind]["list"] as Array[Transform3D]).append(_xform(rng, x, h - 0.35, z, s, 0.04))
			if not young:
				pinheiros[Vector2i(roundi(x / 4), roundi(z / 4))] = Vector3(x,h,z)
				_add_trunk(Vector3(x, h, z), s)

	# Arbustos: sub-bosque dos capões e bordas da mata.
	spacing = 5.0 / maxf(densidade, 0.05)
	cnt_x = int(WorldGen.SIZE_X / spacing)
	cnt_z = int(WorldGen.SIZE_Z / spacing)
	for gj in cnt_z:
		for gi in cnt_x:
			var x := -WorldGen.HALF_X + (gi + rng.randf()) * spacing
			var z := -WorldGen.HALF_Z + (gj + rng.randf()) * spacing
			var roll := rng.randf()
			var dens := w.sample(w.forest, x, z)
			var edge := 1.0 - absf(dens - 0.35) * 2.5
			# A fase decide quanta moita tem: mais arbustos, mais chance de brotar.
			# O teto evita que a moita deixe de seguir a borda da mata (viraria
			# um tapete uniforme em qualquer canto).
			var limiar := minf((dens * 0.6 + maxf(edge, 0.0) * 0.2 + 0.01) * maxf(arbustos, 0.05), 0.9)
			if roll > limiar:
				continue
			if not _free_spot(x, z, 2.8, 0.5):
				continue
			var h := w.height_at(x, z)
			var kind := adult_variants + 2 + rng.randi_range(0, 2)
			var s := rng.randf_range(0.6, 1.5)
			if not moitas_novas.is_empty() and rng.randf() < 0.4:
				kind = moitas_novas[rng.randi_range(0, moitas_novas.size() - 1)]
				s = rng.randf_range(0.7, 1.3)
			if fern_kind >= 0 and fposmod(sin(x * 5.17 + z * 2.29) * 7919.3, 1.0) < 0.3:
				kind = fern_kind   # samambaia: não tapa a vista (sem _add_bush)
			elif gravata_kind >= 0 and fposmod(sin(x * 2.13 + z * 4.71) * 3571.7, 1.0) < 0.22:
				kind = gravata_kind
				s = rng.randf_range(0.8, 1.4)
			elif taboa_kind >= 0 and h < world.water_level + 1.3 and rng.randf() < 0.35:
				kind = taboa_kind
				s = rng.randf_range(0.85, 1.25)
			(kinds[kind]["list"] as Array[Transform3D]).append(_xform(rng, x, h - 0.15, z, s, 0.1))
			if kind != fern_kind:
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
			if rochedo_kind >= 0 and rng.randf() < 0.3:
				kind = rochedo_kind
				t = _xform(rng, x, h - 0.3, z, rng.randf_range(0.6, 1.4), 0.05)
			(kinds[kind]["list"] as Array[Transform3D]).append(t)

	# Chão de pinhões: aqui e ali, no chão da mata.
	if pinhao_kind >= 0:
		spacing = 9.0
		cnt_x = int(WorldGen.SIZE_X / spacing)
		cnt_z = int(WorldGen.SIZE_Z / spacing)
		for gj in cnt_z:
			for gi in cnt_x:
				var x := -WorldGen.HALF_X + (gi + rng.randf()) * spacing
				var z := -WorldGen.HALF_Z + (gj + rng.randf()) * spacing
				if rng.randf() > 0.35:
					continue
				if not _free_spot(x, z, 3.0, 0.8):
					continue
				var h := w.height_at(x, z)
				(kinds[pinhao_kind]["list"] as Array[Transform3D]).append(_xform(rng, x, h - 0.02, z, rng.randf_range(0.7, 1.5), 0.05))

	# Capim dourado: touceiras no campo aberto e na beira da trilha.
	if capim_kind >= 0:
		spacing = 4.0
		cnt_x = int(WorldGen.SIZE_X / spacing)
		cnt_z = int(WorldGen.SIZE_Z / spacing)
		for gj in cnt_z:
			for gi in cnt_x:
				var x := -WorldGen.HALF_X + (gi + rng.randf()) * spacing
				var z := -WorldGen.HALF_Z + (gj + rng.randf()) * spacing
				var roll := rng.randf()
				var dens := w.sample(w.forest, x, z)
				var td := w.trail_dist_at(x, z)
				var beira := 1.0 - smoothstep(4.0, 14.0, td)
				if roll > (1.0 - dens) * 0.07 + beira * 0.25:
					continue
				if td < 3.2 or w.height_at(x, z) < w.water_level + 0.4 or w.sample(w.clearing, x, z) > 0.3:
					continue
				var h := w.height_at(x, z)
				(kinds[capim_kind]["list"] as Array[Transform3D]).append(_xform(rng, x, h - 0.05, z, rng.randf_range(0.7, 1.3), 0.12))

	for k in kinds:
		var list: Array[Transform3D] = k["list"]
		# No perfil leve o desenho detalhado some antes e a árvore simples também.
		var n_end := minf(float(k.get("near_end", near_end)), near_end)
		var f_end := minf(float(k.get("far_end", far_end)), far_end)
		_spawn_cells(k["near"], k["far"], list, n_end, f_end, bool(k["shadow"]))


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
	if world.forma == "vila" and world.sample(world.clearing, x, z) > 0.08:
		return false
	if world.forma == "corredeira" and h < world.water_level + 3.5:
		return false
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


## Põe um modelo como um tipo novo de planta; devolve o índice (ou -1 se o modelo não existe).
func _novo_tipo(kinds: Array, mod: Dictionary, sombra: bool = true) -> int:
	if mod.is_empty():
		return -1
	kinds.append({"near": mod["near"], "far": mod["far"], "list": [] as Array[Transform3D], "shadow": sombra})
	return kinds.size() - 1


## Versões perto/longe de um modelo do Blender ({} se não existir).
func _modelo(nome: String, mapa: Dictionary, padrao: Material) -> Dictionary:
	var near := Flora.de_modelo(nome, mapa, padrao)
	if near == null:
		return {}
	var far := Flora.de_modelo(nome + "_longe", mapa, padrao)
	return {"near": near, "far": far if far != null else near}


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
		_make_mmi(near, cell, 0.0, near_end, shadows, near_end, far_end)
		_make_mmi(far, cell, near_end, far_end, false, near_end, far_end)


func _make_mmi(mesh: Mesh, list: Array[Transform3D], begin: float, end: float, shadows: bool,
		perto_da_planta: float, longe_da_planta: float) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	# No renderizador Compatibility (OpenGL) há um bug do Godot (#125906): num
	# MultiMesh com custom data e sem cor de instância, a cor de vértice da
	# malha sai preta (a mata inteira fica escura). Ligar a cor de instância
	# em branco resolve. A ordem importa: use_colors antes de instance_count.
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = list.size()
	for k in list.size():
		var t := list[k]
		mm.set_instance_transform(k, t)
		mm.set_instance_color(k, Color.WHITE)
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
	# Guarda as distâncias deste tipo de planta para poder encurtar o alcance
	# depois (quando o jogador muda a qualidade no meio do jogo).
	_lod_original.append([mmi, begin, end, perto_da_planta, longe_da_planta])


## Encurta o alcance das plantas (as mais longe somem antes). Serve para o perfil
## leve: menos árvores na tela, sem precisar replantar a mata.
func ajustar_alcance(perto: float, longe: float) -> void:
	for par in _lod_original:
		var mmi: MultiMeshInstance3D = par[0]
		if not is_instance_valid(mmi):
			continue
		var ini: float = par[1]
		var fim: float = par[2]
		var p_planta: float = par[3]
		var l_planta: float = par[4]
		var novo_perto := minf(perto, p_planta)
		var novo_longe := minf(longe, l_planta)
		# O desenho detalhado (ini = 0) vira o simples a "novo_perto";
		# o simples some a "novo_longe".
		if ini <= 0.0:
			mmi.visibility_range_end = novo_perto
		else:
			mmi.visibility_range_begin = novo_perto
			mmi.visibility_range_end = novo_longe
