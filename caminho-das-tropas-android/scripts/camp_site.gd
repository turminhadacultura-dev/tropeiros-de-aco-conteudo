class_name CampSite
extends Node3D
## Um esconderijo do bando do Corvo, no meio da mata: fogueira, barraca,
## tocos para sentar e um cavalete com uma obra coberta por um pano.
## O eixo -Z local aponta para a trilha.

signal revealed(site: CampSite)

var index := 0
var data: Dictionary = {}
var texture: Texture2D
var collected := false
var painting_global := Vector3.ZERO

var _fire_light: OmniLight3D
var _light_base := 1.7
var _cloth: MeshInstance3D
var _painting_root: Node3D
var _t := 0.0
var _flicker := FastNoiseLite.new()


func setup(i: int, d: Dictionary, tex: Texture2D, shared: Dictionary) -> void:
	index = i
	data = d
	texture = tex
	_flicker.seed = i * 7 + 1
	_flicker.frequency = 2.0
	var wood: Material = shared["wood"]
	var dark_wood: Material = shared["dark_wood"]
	var stone: Material = shared["stone"]
	var canvas: Material = shared["canvas"]
	var cloth_mat: Material = shared["cloth"]

	var body := StaticBody3D.new()
	add_child(body)

	# --- Fogueira (modelo do Blender art/modelos/cenario/fogueira, se existir)
	var fog := Modelos.criar("cenario/fogueira")
	if fog:
		fog.rotation.y = i * 1.3
		add_child(fog)
	else:
		var ring := MeshBuf.new()
		for k in 10:
			var a := TAU * k / 10.0
			ring.blob(Vector3(cos(a) * 0.75, 0.05, sin(a) * 0.75), 0.2, 0.13, 3, 6, 0.25, i * 50 + k, Vector3(0, 0, 0), 0.2, 0.6, 0.9)
		_add_mesh(ring.to_mesh(stone), Transform3D())
		for k in 3:
			var log_mesh := CylinderMesh.new()
			log_mesh.top_radius = 0.07
			log_mesh.bottom_radius = 0.08
			log_mesh.height = 0.9
			log_mesh.radial_segments = 7
			log_mesh.material = dark_wood
			var b := Basis(Vector3.UP, TAU * k / 3.0) * Basis(Vector3.RIGHT, deg_to_rad(70))
			_add_mesh(log_mesh, Transform3D(b, Vector3(0, 0.18, 0)))
	_add_fire(shared)
	_add_collider(body, CylinderShape3D.new(), Transform3D(Basis(), Vector3(0, 0.4, 0)), Vector3(0.7, 0.8, 0))

	# --- Tocos para sentar
	for k in 2:
		var seat := CylinderMesh.new()
		seat.top_radius = 0.17
		seat.bottom_radius = 0.19
		seat.height = 1.3
		seat.material = wood
		var a := PI * 0.75 + k * PI * 0.55
		var p := Vector3(cos(a) * 2.0, 0.16, sin(a) * 2.0)
		var b := Basis(Vector3.UP, -a) * Basis(Vector3.FORWARD, PI * 0.5)
		_add_mesh(seat, Transform3D(b, p))

	# --- Barraca (prisma de lona)
	# A porta (−Z da barraca) virada para a fogueira, um pouco de lado.
	var tent_pos := Vector3(-3.4, 0.0, 3.0)
	var tent_xf := Transform3D(Basis.looking_at(-tent_pos, Vector3.UP) * Basis(Vector3.UP, deg_to_rad(-12)), tent_pos)
	var barraca := Modelos.criar("cenario/toca_barraca")
	if barraca:
		barraca.transform = tent_xf
		add_child(barraca)
	else:
		var tent := MeshBuf.new()
		_tent(tent, 2.4, 1.6, 3.0)
		_add_mesh(tent.to_mesh(canvas), tent_xf)
	var tent_box := BoxShape3D.new()
	tent_box.size = Vector3(2.4, 1.6, 3.0)
	var tb := CollisionShape3D.new()
	tb.shape = tent_box
	tb.transform = tent_xf * Transform3D(Basis(), Vector3(0, 0.8, 0))
	body.add_child(tb)

	# --- Caixote e cangalha (ou o modelo: caixote, lampião, saco e lenha, de frente para o fogo)
	var sup := Modelos.criar("cenario/toca_suprimentos")
	if sup:
		add_child(sup)
		sup.position = Vector3(2.6, 0.0, 2.2)
		sup.basis = Basis.looking_at(-sup.position, Vector3.UP)
		var sup_box := CollisionShape3D.new()
		var sb := BoxShape3D.new()
		sb.size = Vector3(1.75, 0.7, 0.65)
		sup_box.shape = sb
		sup_box.transform = sup.transform * Transform3D(Basis(), Vector3(0.1, 0.35, 0))
		body.add_child(sup_box)
	else:
		var crate := BoxMesh.new()
		crate.size = Vector3(0.7, 0.5, 0.5)
		crate.material = wood
		_add_mesh(crate, Transform3D(Basis(Vector3.UP, 0.4), Vector3(2.6, 0.25, 2.2)))
		var crate2 := BoxMesh.new()
		crate2.size = Vector3(0.5, 0.4, 0.4)
		crate2.material = wood
		_add_mesh(crate2, Transform3D(Basis(Vector3.UP, -0.3), Vector3(2.5, 0.7, 2.25)))

	# Sem cavalete (pedido do usuário, 04/12/2026): o jogo é só achar as pistas. O ponto de
	# "montar as memórias no último" é o fogo.
	painting_global = global_transform * Vector3(0, 0.8, 0)

	# --- Caldeirão pendurado numa trave, ao lado do fogo
	var cal := Modelos.criar("cenario/trempe_caldeirao")
	if cal:
		cal.position = Vector3(1.8, 0.0, 0.9)
		cal.rotation.y = -0.6
		add_child(cal)

	# --- Bandeira do bando do Corvo (a pano rasgado com o corvo pintado)
	var flag := Modelos.criar("cenario/bandeira_corvo")
	if flag:
		flag.position = Vector3(-1.2, 0.0, -4.2)
		flag.rotation.y = 0.25
		add_child(flag)

	# --- Rede esticada entre dois paus, com cobertor
	var rede := Modelos.criar("cenario/toca_rede")
	if rede:
		rede.position = Vector3(2.6, 0.0, -1.2)
		rede.rotation.y = -0.35
		add_child(rede)

	# --- Placa (opcional)
	if d.has("placa"):
		_signpost(str(d["placa"]), wood, Vector3(-1.5, 0, -6.0))

	# --- Som do fogo
	var snd := AudioStreamPlayer3D.new()
	snd.name = "Som"
	snd.stream = shared["crackle"]
	snd.unit_size = 4.0
	snd.max_distance = 35.0
	snd.volume_db = -4.0
	snd.autoplay = true
	add_child(snd)


func _process(delta: float) -> void:
	_t += delta
	if _fire_light:
		var f := _flicker.get_noise_1d(_t * 10.0) * 0.5 + _flicker.get_noise_1d(_t * 37.0) * 0.25
		_fire_light.light_energy = _light_base * (1.0 + f * 0.6)
		_fire_light.position = Vector3(f * 0.05, 0.9 + f * 0.06, 0.0)


func _add_mesh(mesh: Mesh, xf: Transform3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = xf
	add_child(mi)
	return mi


func _add_collider(body: StaticBody3D, shape: Shape3D, xf: Transform3D, dims: Vector3) -> void:
	if shape is CylinderShape3D:
		(shape as CylinderShape3D).radius = dims.x
		(shape as CylinderShape3D).height = dims.y
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.transform = xf
	body.add_child(cs)


func _tent(buf: MeshBuf, width: float, height: float, depth: float) -> void:
	var hw := width * 0.5
	var hd := depth * 0.5
	var peak_f := Vector3(0, height, -hd)
	var peak_b := Vector3(0, height, hd)
	var lf := Vector3(-hw, 0, -hd)
	var lb := Vector3(-hw, 0, hd)
	var rf := Vector3(hw, 0, -hd)
	var rb := Vector3(hw, 0, hd)
	var nl := Vector3(-height, hw, 0).normalized()
	var nr := Vector3(height, hw, 0).normalized()
	var c := Color.WHITE
	var a := buf.add(lf, nl, c, Vector2(0, 0))
	var b := buf.add(lb, nl, c, Vector2(1, 0))
	var p := buf.add(peak_b, nl, c, Vector2(1, 1))
	var q := buf.add(peak_f, nl, c, Vector2(0, 1))
	buf.tri(a, q, p)
	buf.tri(a, p, b)
	a = buf.add(rf, nr, c, Vector2(0, 0))
	b = buf.add(rb, nr, c, Vector2(1, 0))
	p = buf.add(peak_b, nr, c, Vector2(1, 1))
	q = buf.add(peak_f, nr, c, Vector2(0, 1))
	buf.tri(a, p, q)
	buf.tri(a, b, p)
	# Fundo fechado; frente com aba entreaberta (escura por dentro).
	var nb := Vector3(0, 0, 1)
	a = buf.add(lb, nb, c, Vector2(0, 0))
	b = buf.add(rb, nb, c, Vector2(1, 0))
	p = buf.add(peak_b, nb, c, Vector2(0.5, 1))
	buf.tri(a, p, b)
	var nf := Vector3(0, 0, -1)
	var dark := Color(0.25, 0.25, 0.25)
	a = buf.add(lf, nf, dark, Vector2(0, 0))
	b = buf.add(rf, nf, dark, Vector2(1, 0))
	p = buf.add(peak_f + Vector3(0, 0, 0.3), nf, dark, Vector2(0.5, 1))
	buf.tri(a, b, p)


func _build_easel(wood: Material, cloth_mat: Material, body: StaticBody3D) -> void:
	var img_size := Vector2(1.0, 1.0)
	if texture:
		var sz := texture.get_size()
		var aspect := sz.x / maxf(sz.y, 1.0)
		img_size = Vector2(1.3, 1.3 / aspect) if aspect >= 1.0 else Vector2(1.3 * aspect, 1.3)
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	var center_y := 0.75 + img_size.y * 0.5

	# Pernas
	var leg := MeshBuf.new()
	var spread := img_size.x * 0.45
	leg.box(Vector3(-spread, center_y * 0.55 + 0.25, 0.1), Vector3(0.035, center_y * 0.55 + 0.4, 0.035), Basis(Vector3.FORWARD, 0.12) * tilt)
	leg.box(Vector3(spread, center_y * 0.55 + 0.25, 0.1), Vector3(0.035, center_y * 0.55 + 0.4, 0.035), Basis(Vector3.FORWARD, -0.12) * tilt)
	leg.box(Vector3(0, center_y * 0.5, 0.55), Vector3(0.03, center_y * 0.55, 0.03), Basis(Vector3.RIGHT, 0.45))
	# Apoio sob o quadro
	leg.box(Vector3(0, 0.72, 0.02), Vector3(spread + 0.15, 0.03, 0.08), tilt)
	# Moldura
	var fw := 0.05
	var hx := img_size.x * 0.5
	var hy := img_size.y * 0.5
	var fc := Vector3(0, center_y, 0)
	leg.box(fc + tilt * Vector3(0, hy + fw * 0.5, 0), Vector3(hx + fw, fw * 0.5, 0.03), tilt)
	leg.box(fc + tilt * Vector3(0, -hy - fw * 0.5, 0), Vector3(hx + fw, fw * 0.5, 0.03), tilt)
	leg.box(fc + tilt * Vector3(-hx - fw * 0.5, 0, 0), Vector3(fw * 0.5, hy, 0.03), tilt)
	leg.box(fc + tilt * Vector3(hx + fw * 0.5, 0, 0), Vector3(fw * 0.5, hy, 0.03), tilt)
	var easel := MeshInstance3D.new()
	easel.mesh = leg.to_mesh(wood)
	_painting_root.add_child(easel)

	# A obra (face voltada para -Z, a trilha).
	var quad := QuadMesh.new()
	quad.size = img_size
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = texture
	mat.emission_enabled = true
	mat.emission_texture = texture
	mat.emission = Color.WHITE
	mat.emission_energy_multiplier = 0.18
	mat.roughness = 1.0
	mat.metallic_specular = 0.08
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	quad.material = mat
	var pic := MeshInstance3D.new()
	pic.mesh = quad
	pic.transform = Transform3D(tilt * Basis(Vector3.UP, PI), fc + tilt * Vector3(0, 0, -0.035))
	_painting_root.add_child(pic)

	# Pano que cobre a obra até o jogador descobri-la.
	var cloth := QuadMesh.new()
	cloth.size = img_size + Vector2(0.25, 0.3)
	cloth.subdivide_width = 6
	cloth.subdivide_depth = 6
	cloth.material = cloth_mat
	_cloth = MeshInstance3D.new()
	_cloth.mesh = cloth
	_cloth.transform = Transform3D(tilt * Basis(Vector3.UP, PI), fc + tilt * Vector3(0, -0.1, -0.07))
	_painting_root.add_child(_cloth)

	painting_global = _painting_root.global_transform * fc

	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(img_size.x + 0.2, center_y + hy, 0.8)
	cs.shape = bs
	cs.transform = _painting_root.transform * Transform3D(Basis(), Vector3(0, (center_y + hy) * 0.5, 0.2))
	body.add_child(cs)


func _signpost(text: String, wood: Material, pos: Vector3) -> void:
	# Modelo do Blender (art/modelos/cenario/poste_sinal): poste com tábua lisa
	# na frente; o nome do pouso é escrito pelo jogo na tábua.
	var mi: Node3D = Modelos.criar("cenario/poste_sinal")
	if mi != null:
		mi.position = pos
		add_child(mi)
	else:
		var post := MeshBuf.new()
		post.box(Vector3(0, 0.9, 0), Vector3(0.06, 0.9, 0.06), Basis())
		post.box(Vector3(0, 1.55, 0), Vector3(0.65, 0.25, 0.04), Basis())
		mi = _add_mesh(post.to_mesh(wood), Transform3D(Basis(), pos))
	var label := Label3D.new()
	label.text = text
	label.font_size = 52
	label.outline_size = 0
	label.modulate = Color(0.12, 0.07, 0.03)
	label.pixel_size = 0.0045
	label.position = Vector3(0, 1.55, -0.06)
	label.rotation.y = PI
	label.double_sided = false
	mi.add_child(label)


func _add_fire(shared: Dictionary) -> void:
	_fire_light = OmniLight3D.new()
	_fire_light.light_color = Color(1.0, 0.55, 0.22)
	_fire_light.light_energy = _light_base
	_fire_light.omni_range = 13.0
	_fire_light.omni_attenuation = 1.4
	_fire_light.shadow_enabled = true
	_fire_light.distance_fade_enabled = true
	_fire_light.distance_fade_begin = 90.0
	_fire_light.distance_fade_length = 30.0
	_fire_light.distance_fade_shadow = 40.0
	_fire_light.light_volumetric_fog_energy = 2.0
	_fire_light.position = Vector3(0, 0.9, 0)
	add_child(_fire_light)

	var ember := MeshInstance3D.new()
	ember.name = "Brasa"
	var em := SphereMesh.new()
	em.radius = 0.26
	em.height = 0.12
	var emat := StandardMaterial3D.new()
	emat.albedo_color = Color(0.25, 0.08, 0.03)
	emat.emission_enabled = true
	emat.emission = Color(1.0, 0.32, 0.06)
	emat.emission_energy_multiplier = 1.6
	em.material = emat
	ember.mesh = em
	ember.position = Vector3(0, 0.06, 0)
	add_child(ember)

	var flames := GPUParticles3D.new()
	flames.name = "Chamas"
	flames.amount = 48
	flames.lifetime = 0.9
	flames.position = Vector3(0, 0.15, 0)
	flames.process_material = shared["flame_pm"]
	flames.draw_pass_1 = shared["flame_quad"]
	flames.visibility_aabb = AABB(Vector3(-2, -1, -2), Vector3(4, 5, 4))
	flames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flames)

	var sparks := GPUParticles3D.new()
	sparks.name = "Faiscas"
	sparks.amount = 16
	sparks.lifetime = 2.0
	sparks.position = Vector3(0, 0.3, 0)
	sparks.process_material = shared["spark_pm"]
	sparks.draw_pass_1 = shared["spark_quad"]
	sparks.visibility_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 8, 6))
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sparks)

	# Coluna alta de fumaça: sobe acima das araucárias, é a pista vista da trilha.
	if shared.has("plume_pm"):
		var plume := GPUParticles3D.new()
		plume.name = "Coluna"
		plume.amount = 60
		plume.lifetime = 16.0
		plume.preprocess = 16.0
		plume.position = Vector3(0, 2.5, 0)
		plume.process_material = shared["plume_pm"]
		plume.draw_pass_1 = shared["plume_quad"]
		plume.visibility_aabb = AABB(Vector3(-30, -3, -30), Vector3(60, 80, 60))
		plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(plume)

	var smoke := GPUParticles3D.new()
	smoke.name = "Fumaca"
	smoke.amount = 14
	smoke.lifetime = 5.0
	smoke.position = Vector3(0, 0.8, 0)
	smoke.process_material = shared["smoke_pm"]
	smoke.draw_pass_1 = shared["smoke_quad"]
	smoke.visibility_aabb = AABB(Vector3(-5, -1, -5), Vector3(10, 12, 10))
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(smoke)


## Esconderijo ainda não achado: só brasa (sem chama, luz fraca e curta) e o
## acampamento só aparece de perto. Achado: fogo aceso, visto de qualquer lugar.
const HIDDEN_RANGE := 34.0
var lit := true


func set_found(found: bool) -> void:
	lit = found
	for n in ["Chamas", "Faiscas", "Fumaca"]:
		var gp := get_node_or_null(n) as GPUParticles3D
		if gp:
			gp.emitting = found
	if _fire_light:
		_light_base = 1.7 if found else 0.35
		_fire_light.omni_range = 13.0 if found else 3.5
		_fire_light.shadow_enabled = found
		_fire_light.distance_fade_begin = 90.0 if found else 18.0
		_fire_light.distance_fade_length = 30.0 if found else 8.0
	var ember := get_node_or_null("Brasa") as MeshInstance3D
	if ember:
		ember.visible = true
	var snd := get_node_or_null("Som") as AudioStreamPlayer3D
	if snd:
		snd.max_distance = 35.0 if found else 22.0
		snd.volume_db = -4.0 if found else -12.0
	_set_range(self, 0.0 if found else HIDDEN_RANGE)


func _set_range(n: Node, end: float) -> void:
	for c in n.get_children():
		if c is GeometryInstance3D and not (c is GPUParticles3D) and c.name != "Coluna":
			var g := c as GeometryInstance3D
			g.visibility_range_end = end
			g.visibility_range_end_margin = 6.0 if end > 0.0 else 0.0
			g.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		_set_range(c, end)


## Tira o pano da obra (com animação) e avisa o jogo.
func reveal(animate: bool = true) -> void:
	if collected:
		return
	collected = true
	if not animate or _cloth == null:
		if _cloth:
			_cloth.visible = false
		return
	var tw := create_tween()
	tw.set_parallel(true)
	var start := _cloth.transform
	var end_basis := (start.basis * Basis(Vector3.RIGHT, deg_to_rad(-80))).scaled(Vector3(1.0, 0.3, 1.0))
	var end_xf := Transform3D(end_basis, start.origin + Vector3(0.2, -1.0, -0.35))
	tw.tween_property(_cloth, "transform", end_xf, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void: _cloth.visible = false)
	revealed.emit(self)
