extends Node3D
## Decoração da trilha e construções laterais dos pousos. Semente própria para não deslocar pistas ou NPCs.
var dia: DayCycle
var mundo: WorldGen
var poeira: Array[GPUParticles3D] = []
var tropas: Array[Caravan] = []
var rng := RandomNumberGenerator.new()
var moradores: Array[Tropeiro] = []
var lampioes: Array[OmniLight3D] = []
var tempo := 0.0


func montar(w: WorldGen, fase: int, semente: int, pousos: Array[Rancho], caravanas: Array[Caravan], ciclo: DayCycle, fogo: Dictionary) -> void:
	dia = ciclo
	mundo = w
	rng.seed = semente + 8317
	_margens(fase)
	_marcos_naturais(fase)
	for i in pousos.size():
		var r := pousos[i]
		_chamine(r, fogo)
		_marcar_pouso(r, fase, i)
		if fase == 8:
			_comercio(r)
		elif fase == 6:
			_galeria(r)
			_anexo_fazenda(r, i)
		if not r.estacao and fase in [1, 6, 8, 9]:
			_porteira(r, fase)
	for tropa in caravanas:
		for membro in tropa.members:
			if membro.tipo in ["madrinha", "carga"]:
				var p := _particulas(membro.node, Vector3(0, 0.12, 0.55), fogo, 1.15)
				var pm := p.process_material.duplicate() as ParticleProcessMaterial
				pm.gravity = Vector3(0.19, -0.18, 0.06)
				pm.initial_velocity_min = 0.16
				pm.initial_velocity_max = 0.42
				pm.spread = 45
				pm.color = Color("d8edff") if fase == 9 else Color("ffbd80")
				var rampa := GradientTexture1D.new()
				rampa.gradient = Gradient.new()
				rampa.gradient.offsets = PackedFloat32Array([0.0, 0.18, 1.0])
				rampa.gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.21), Color(1, 1, 1, 0)])
				pm.color_ramp = rampa
				p.process_material = pm
				p.emitting = false
				poeira.append(p)
				tropas.append(tropa)


func _process(delta: float) -> void:
	if not moradores.is_empty():
		_animar_vila(delta)
	for i in poeira.size():
		var p := poeira[i]
		if not is_instance_valid(p):
			continue
		p.emitting = tropas[i].speed > 0.32 and dia.rain < 0.2 and p.global_position.y > mundo.water_level + 0.28


func _cenario(pai: Node3D, modelo: String, pos: Vector3, yaw: float, escala := 1.0) -> void:
	var n := Modelos.criar("cenario/" + modelo)
	if n == null:
		return
	n.position = pos
	n.rotation.y = yaw
	n.scale = Vector3.ONE * escala
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		mi.visibility_range_end = 185
	pai.add_child(n)


func _marcos_naturais(fase: int) -> void:
	var pecas := {4: "tronco_cristal", 7: "arenito_pilar", 9: "arvore_nevada_1", 10: "parede_canion"}
	if not pecas.has(fase):
		return
	for i in 36:
		var k := int((i + 0.5) * mundo.trail.size() / 36.0)
		var eixo := mundo.trail_direction(k)
		var lado := Vector3(-eixo.z, 0, eixo.x) * (-1 if i % 2 else 1)
		var grande := fase in [7, 10]
		var p := mundo.trail[k] + lado * (29.0 if grande else 8.0)
		if mundo.path_dist_at(p.x, p.z) < 10 or mundo.sample(mundo.clearing, p.x, p.z) > 0.01:
			continue
		p.y = mundo.height_at(p.x, p.z)
		if p.y < mundo.water_level + 0.4:
			continue
		var escala := rng.randf_range(1.55, 2.7) if grande else rng.randf_range(0.79, 1.24)
		_cenario(self, pecas[fase], p - Vector3.UP * (2.2 if grande else 0.18), atan2(lado.x, lado.z), escala)


# A quarta parada reutiliza a base de abrigo da primeira. O terreno e o
# anexo dão outra silhueta ao conjunto, longe da porta e do terreiro.
const MARCOS_POUSO := {
	2: ["poste_sinal", "rancho_galpao"],
	3: ["toca_pedra", "cerca"],
	4: ["tronco_cristal", "toca_pedra"],
	5: ["cerca", "balsa_ferro"],
	7: ["arenito_pilar", "arenito_taca"],
	8: ["poste_gas", "vitrine_loja"],
	9: ["arvore_nevada_1", "rancho_galpao"],
	10: ["parede_canion", "tronco_cristal"],
}


func _marcar_pouso(r: Rancho, fase: int, indice: int) -> void:
	# Na fase ferroviária, as estações de Castro e Jaguariaíva compartilham a base.
	var primeiro := 1 if fase == 2 else 0
	if indice != primeiro and indice != 3 or not MARCOS_POUSO.has(fase):
		return
	var modelo: String = MARCOS_POUSO[fase][int(indice == 3)]
	if modelo.is_empty():
		return
	var local := Vector3(-10, 0, 5) if fase == 2 else Vector3(10, 0, 5)
	var pos := r.to_global(local)
	pos.y = mundo.height_at(pos.x, pos.z) - 0.15
	_cenario(r, modelo, r.to_local(pos), PI / 2, 0.7)


func _anexo_fazenda(r: Rancho, indice: int) -> void:
	const ANEXOS := ["barracao_fazenda", "curral_porteira", "casarao_fazenda", "rancho_galpao"]
	var anexo := Modelos.criar("cenario/" + ANEXOS[indice % ANEXOS.size()], true)
	if anexo == null:
		return
	# Mesmo lado do galpão tradicional, com a fachada voltada para o terreiro.
	anexo.position = Vector3(-9.5, -0.12, 3.5)
	anexo.rotation.y = -PI / 2
	r.add_child(anexo)


func _galeria(r: Rancho) -> void:
	# Alpendre aberto, encostado no muro de taipa. A porta da casa fica livre.
	for i in 3:
		var muro := Modelos.criar("cenario/muro_taipa", true)
		if muro != null:
			muro.position = Vector3(8.5, -0.2, -6 + i * 4)
			muro.rotation.y = PI / 2
			r.add_child(muro)
	var b := MeshBuf.new()
	for i in 4:
		b.box(Vector3(5.35, 1.04, -6 + i * 2), Vector3(0.11, 1.19, 0.11), Basis(), Color("59402f"))
	for i in 16:
		b.box(Vector3(6.88, 2.34, -6.38 + i * 0.45), Vector3(1.95, 0.09, 0.235), Basis(Vector3.BACK, 0.09), Color("824534").darkened(rng.randf() * 0.22))
	for i in 10:
		b.box(Vector3(8.19, 0.18, -6.3 + i * 0.72), Vector3(0.28, 0.28, 0.35), Basis(), Color("777263").darkened(rng.randf() * 0.3))
	_fixar(r, b)


func _comercio(r: Rancho) -> void:
	_cenario(r, "vitrine_loja" if moradores.size() % 4 == 0 else "oficina_ferreiro", Vector3(7, -0.07, -4), PI / 2)
	for lado in [-1, 1]:
		var pos := Vector3(3.5 * lado, 0, -7.5)
		_cenario(r, "poste_gas", pos, 0)
		var luz := OmniLight3D.new()
		luz.position = pos + Vector3.UP * 3.35
		luz.light_color = Color("ffbb64")
		luz.omni_range = 6
		luz.distance_fade_enabled = true
		luz.distance_fade_begin = 40
		r.add_child(luz)
		lampioes.append(luz)
		var t := Tropeiro.new()
		r.add_child(t)
		t.build(542 + moradores.size())
		t.position = Vector3(0, 0, -4.5 + lado * 0.9)
		moradores.append(t)


func _animar_vila(delta: float) -> void:
	tempo += delta
	var cam := get_viewport().get_camera_3d()
	for i in moradores.size():
		lampioes[i].light_energy = 2.8 * dia.night
		var t := moradores[i]
		if cam == null or cam.global_position.distance_squared_to(t.global_position) > 75 * 75:
			continue
		var antes := t.position.x
		var passo := tempo * 0.31 + i * 2.4
		t.position.x = 3.4 * sin(passo)
		t.rotation.y = -PI / 2 if cos(passo) > 0 else PI / 2
		t.animate(minf(absf(t.position.x - antes), delta * 1.2), delta, true)


func _particulas(pai: Node3D, pos: Vector3, fogo: Dictionary, vida: float) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.position = pos
	p.lifetime = vida
	p.amount = 14
	p.preprocess = vida
	p.local_coords = false
	p.process_material = fogo.smoke_pm
	p.draw_pass_1 = fogo.smoke_quad
	p.visibility_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 12, 8))
	p.visibility_range_end = 100
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(p)
	return p


func _chamine(r: Rancho, fogo: Dictionary) -> void:
	var teto := AABB()
	for mi: MeshInstance3D in r.find_children("*", "MeshInstance3D", true, false):
		var nome := String(mi.name).to_lower()
		var local := r.global_transform.affine_inverse() * mi.global_transform
		var caixa := local * mi.get_aabb()
		if nome == "chamine":
			_particulas(r, caixa.get_center() + Vector3.UP * caixa.size.y * 0.5, fogo, 6.0)
			return
		if nome == "telhado" or (nome == "casa" and teto.size == Vector3.ZERO):
			teto = caixa
	if teto.size.x < 3.0 or r.pouso_modelo.contains("subterranea"):
		return
	var topo := teto.get_center() + Vector3(teto.size.x * 0.23, teto.size.y * 0.5 + 0.85, 0)
	var b := MeshBuf.new()
	b.box(topo - Vector3.UP, Vector3(0.22, 1, 0.22), Basis(), Color("835541"))
	b.box(topo, Vector3(0.29, 0.085, 0.29), Basis(), Color("49352b"))
	_fixar(r, b)
	_particulas(r, topo, fogo, 6.0)


func _fixar(pai: Node3D, b: MeshBuf) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = b.to_mesh(Props.vc_mat())
	mi.visibility_range_end = 105
	pai.add_child(mi)


func _porteira(r: Rancho, fase: int) -> void:
	# A folha aberta fica na lateral do terreiro, fora do acesso à porta.
	var b := MeshBuf.new()
	var base := Vector3(-9, 0, -6)
	var madeira := Color("74543b")
	for i in 4:
		var pos := base + Vector3(0, 0, i * 2)
		b.box(pos + Vector3.UP * 0.68, Vector3(0.092, 0.81, 0.095), Basis(Vector3.RIGHT, rng.randf_range(-0.08, 0.08)), madeira.darkened(0.22))
		if i < 3:
			for h in [0.48, 1.03]:
				b.box(pos + Vector3(0, h, 1), Vector3(0.046, 0.075, 1.05), Basis(Vector3.RIGHT, rng.randf_range(-0.04, 0.04)), madeira.lightened(rng.randf() * 0.17))
	var giro := Basis(Vector3.UP, 0.52)
	for h in [0.3, 0.7, 1.1]:
		b.box(base + giro * Vector3(1.2, h, 0), Vector3(1.2, 0.07, 0.04), giro, madeira)
	b.box(base + giro * Vector3(1.2, 0.7, 0.08), Vector3(1.25, 0.06, 0.04), giro * Basis(Vector3.BACK, 0.34), madeira.darkened(0.15))
	b.box(base + giro * Vector3(2.31, 0.7, 0.08), Vector3(0.075, 0.56, 0.04), giro, madeira)
	if fase == 8:
		for i in 3:
			b.box(base + Vector3(0.8, 0.35, 1 + i), Vector3(0.42, 0.35, 0.42), Basis(), madeira.lightened(0.18))
	_fixar(r, b)


func _margens(fase: int) -> void:
	var modelos := [_ramagem(), _flores(Color("ffcc42")), _flores(Color("f6efe1")), _flores(Color("bd8be8"))]
	var lotes := {}
	for i in 2600:
		var k := rng.randi_range(1, mundo.trail.size() - 2)
		var eixo := mundo.trail_direction(k)
		var lado := -1 if rng.randf() < 0.5 else 1
		var p := mundo.trail[k] + Vector3(-eixo.z, 0, eixo.x) * lado * rng.randf_range(2.6, 9.0) + eixo * rng.randf_range(-1, 1)
		p.y = mundo.height_at(p.x, p.z)
		if p.y < mundo.water_level + 0.24 or mundo.sample(mundo.clearing, p.x, p.z) > 0.35:
			continue
		var normal := mundo.normal_at(p.x, p.z)
		if normal.y < 0.89:
			continue
		var tipo := 0
		if fase != 9 and rng.randf() < 0.27 and mundo.sample(mundo.forest, p.x, p.z) < 0.6:
			tipo = 3 if fase == 4 else rng.randi_range(1, 2)
		var chave := Vector2i(floori(p.z / 96.0), tipo)
		if not lotes.has(chave):
			lotes[chave] = []
		var giro := Basis(Quaternion(Vector3.UP, normal)) * Basis(Vector3.UP, rng.randf() * TAU)
		lotes[chave].append(Transform3D(giro.scaled(Vector3.ONE * rng.randf_range(0.72, 1.32)), p))
	for chave: Vector2i in lotes:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = modelos[chave.y]
		mm.instance_count = lotes[chave].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, lotes[chave][i])
		var grupo := MultiMeshInstance3D.new()
		grupo.multimesh = mm
		grupo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grupo.visibility_range_end = 85
		add_child(grupo)


func _ramagem() -> ArrayMesh:
	var b := MeshBuf.new()
	for i in 8:
		var p := Vector3(rng.randf_range(-0.46, 0.46), 0.024, rng.randf_range(-0.42, 0.42))
		var giro := Basis(Vector3.UP, rng.randf() * TAU)
		var cor := Color("854321").lerp(Color("dc9c42"), rng.randf())
		var j := b.v.size()
		for ponta in [Vector3(0, 0, -0.13), Vector3(0.06, 0, 0), Vector3(0, 0.019, 0.11), Vector3(-0.06, 0, 0)]:
			b.add(p + giro * ponta, Vector3.UP, cor, Vector2.ZERO)
		b.tri(j, j + 1, j + 2)
		b.tri(j, j + 2, j + 3)
	# Raiz aflorando, graveto bifurcado e pinha em escamas.
	for i in 4:
		var t := float(i) / 3
		b.box(Vector3(-0.42 + t * 0.81, sin(t * PI) * 0.048, 0.22 + t * t * 0.25), Vector3(0.17, 0.057 - t * 0.025, 0.06 - t * 0.028), Basis(Vector3.UP, -0.55 * t), Color("573824"))
	b.box(Vector3(0, 0.028, -0.12), Vector3(0.34, 0.022, 0.024), Basis(), Color("63432c"))
	b.box(Vector3(0.1, 0.034, -0.18), Vector3(0.14, 0.018, 0.018), Basis(Vector3.UP, 0.52), Color("62422f"))
	for i in 5:
		var raio := 0.079 - absf(i - 2) * 0.016
		b.box(Vector3(-0.21, 0.078, 0.035 + i * 0.042), Vector3(raio, raio, 0.025), Basis(Vector3.BACK, i * 0.64), Color("814626").lightened(0.04 * i))
	return b.to_mesh(Props.vc_mat())


func _flores(cor: Color) -> ArrayMesh:
	var b := MeshBuf.new()
	for i in 7:
		var p := Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(0.32, 0.64), rng.randf_range(-0.45, 0.45))
		b.box(p * Vector3(1, 0.5, 1), Vector3(0.009, p.y * 0.51, 0.009), Basis(), Color("638139"))
		for j in 3:
			b.box(p, Vector3(0.076, 0.016, 0.025), Basis(Vector3.UP, j * PI / 3), cor)
		b.box(p + Vector3.UP * 0.019, Vector3(0.026, 0.017, 0.026), Basis(), Color("ba6817"))
	return b.to_mesh(Props.vc_mat())
