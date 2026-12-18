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
		"relogio": return relogio()
		"cruzamento": return cruzamento()
		# Fase 3 (o Peabiru): as ruinas e os objetos dos antigos.
		"ruina_muro": return ruina_muro()
		"ruina_circulo": return ruina_circulo()
		"ruina_laje": return ruina_laje()
		"ruina_altar": return ruina_altar()
		"imbuia": return imbuia()
		"vestigio": return vestigio()
		"cabaca": return cabaca()
		"pedra_de_figura": return pedra_de_figura()
		"fibra_trancada": return fibra_trancada()
		"tijolo_bolado": return tijolo_bolado()
		"ceramica_fragmento": return ceramica_fragmento()
		"pedra_de_lava": return pedra_de_lava()
		"raiz": return raiz()
		"lenco_arvore": return lenco_arvore()
		# Fase 4 (as Furnas do Espelho): o reflexo invertido, os cristais.
		"cristal": return cristal()
		"cristal_azul": return cristal_azul()
		"espelho_quebrado": return espelho_quebrado()
		"moldura_ouro": return moldura_ouro()
		"bussola_cravada": return bussola_cravada()
		"frasco_de_eco": return frasco_de_eco()
		"cantil_pequeno": return cantil_pequeno()
		"chave_torta": return chave_torta()
		"ampulheta": return ampulheta()
		"cantil_metal": return cantil_metal()
		"marca_espelho": return marca_espelho()
		"rastro_cristal": return rastro_cristal()
		# Fase 5 (Corredeiras): marcas da travessia.
		"folha_rota": return folha_rota()
		"corda_tropeiro": return corda_tropeiro()
		"madeira_rio": return madeira_rio()
		"marco_iapo": return marco_iapo()
		"pedra_correnteza": return pedra_correnteza()
		"berrante_joaquim": return berrante_joaquim()
		# Fase 6 (Capão Alto): sinais da fazenda.
		"lampiao_apagado": return lampiao_apagado()
		"pegada_taipa": return pegada_taipa()
		"lenha_fazenda": return lenha_fazenda()
		"chave_portao": return chave_portao()
		"estribo_fazenda": return estribo_fazenda()
		# Fase 7 (Arenitos): escalada e sinais da rocha.
		"pena_metal": return pena_metal()
		"risco_arenito": return risco_arenito()
		"cristal_dourado": return cristal_dourado()
		"espelho_pedra": return espelho_pedra()
		"corda_tropa": return corda_tropa()
		"croqui_arenito": return croqui_arenito()
		"valvula_aco": return valvula_aco()
		# Fase 8 (Vila Nova): sinais urbanos e pista do jornal.
		"lacre_preto": return lacre_preto()
		"marca_telha": return marca_telha()
		"sino_fora_hora": return sino_fora_hora()
		"relogio_vila": return relogio_vila()
		"jornal_circulado": return jornal_circulado()
		"fecho_tropa": return fecho_tropa()
		"cartucho_gatilho": return cartucho_gatilho()
		# Fase 9 e Fase 10.
		"pinhao_gelo": return pinhao_gelo()
		"pegada_geada": return pegada_geada()
		"cristal_gelo": return cristal_gelo()
		"pedra_gelo": return pedra_gelo()
		"poncho_lobo": return poncho_lobo()
		"pintura_rupestre": return pintura_rupestre()
		"nucleo_maquina": return nucleo_maquina()
		"refletor_dourado": return refletor_dourado()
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


## O relógio de bolso do mestre da estação (Fase 2): latão polido, mostrador
## branco com os ponteiros parados, a coroa de corda e a corrente.
static func relogio() -> Node3D:
	var b := MeshBuf.new()
	var latao := Color(0.74, 0.57, 0.23)
	var prata := Color(0.86, 0.86, 0.9)
	# O corpo, deitado de lado: um disco de latão.
	ell(b, Vector3(0, 0.016, 0), Vector3(0.058, 0.016, 0.058), latao)
	# O aro e o mostrador.
	tube(b, _arc(Vector3(0, 0.03, 0), 0.052, 0.0, TAU, 16), 0.006, latao.lightened(0.15), 4)
	ell(b, Vector3(0, 0.031, 0), Vector3(0.047, 0.004, 0.047), Color(0.93, 0.9, 0.8))
	# Os ponteiros: 14h24 (o horário da primeira partida).
	box(b, Vector3(0.014, 0.036, -0.006), Vector3(0.018, 0.002, 0.003), Color(0.16, 0.14, 0.12), Basis(Vector3.UP, deg_to_rad(28)))
	box(b, Vector3(-0.004, 0.037, 0.018), Vector3(0.003, 0.002, 0.026), Color(0.16, 0.14, 0.12), Basis(Vector3.UP, deg_to_rad(-18)))
	ell(b, Vector3(0, 0.038, 0), Vector3(0.005, 0.003, 0.005), Color(0.2, 0.16, 0.1))
	# A coroa de corda, de lado.
	ell(b, Vector3(0.062, 0.016, 0), Vector3(0.01, 0.01, 0.014), prata, Basis(Vector3.FORWARD, deg_to_rad(90)))
	# O argolinha e a corrente, caída no chão.
	tube(b, _arc(Vector3(0, 0.012, 0.075), 0.019, 0.0, TAU, 12), 0.005, prata, 4)
	for k in 4:
		ell(b, Vector3(0.02 + k * 0.03, 0.007, 0.1 + k * 0.016), Vector3(0.014, 0.006, 0.01), prata.darkened(0.15), Basis(Vector3.UP, deg_to_rad(22 * k)))
	return _node(b)


## O cruzamento da linha (Fase 2): tabuado atirado sobre os trilhos, a
## cruzinha branca de madeira e o sino do guarda. O +X local é a direção de
## quem atravessa; o +Z local corre junto com a linha.
static func cruzamento() -> Node3D:
	var b := MeshBuf.new()
	var tabua := Color(0.56, 0.43, 0.27)
	var tabua_escura := Color(0.45, 0.33, 0.2)
	var branco := Color(0.87, 0.85, 0.78)
	var ferro := Color(0.24, 0.24, 0.25)
	# Tabuado atravessado: as tábuas correm de um lado do trilho ao outro,
	# acima do lastro (para o tabuado se ver de longe).
	for k in 7:
		var z := -0.78 + k * 0.26
		box(b, Vector3(0, 0.21, z), Vector3(1.05, 0.03, 0.115), tabua if k % 2 == 0 else tabua_escura)
	# Coxins de ferro segurando o tabuado nas cabeceiras.
	for sx in [-1.0, 1.0]:
		box(b, Vector3(sx * 0.52, 0.09, 0), Vector3(0.06, 0.09, 0.95), ferro)
	# A cruzinha de madeira, de frente para quem vem no trem (as pranchas
	# giradas em Z formam o X quando se olha ao longo da linha). O poste vai
	# do chão até acima da cruzinha, senão ela fica solta no ar.
	var madeira := Color(0.32, 0.25, 0.18)
	box(b, Vector3(1.4, 1.0, -1.5), Vector3(0.055, 2.0, 0.055), madeira)
	box(b, Vector3(1.4, 1.85, -1.5), Vector3(0.03, 0.6, 0.13), branco, Basis(Vector3.BACK, deg_to_rad(38)))
	box(b, Vector3(1.4, 1.85, -1.5), Vector3(0.03, 0.6, 0.13), branco, Basis(Vector3.BACK, deg_to_rad(-38)))
	# O sino do guarda, do outro lado da linha e do outro lado do tabuado
	# (para não tapar a cruzinha de quem está chegando).
	box(b, Vector3(-1.6, 0.71, 1.5), Vector3(0.05, 1.42, 0.05), madeira)
	ell(b, Vector3(-1.6, 1.42, 1.5), Vector3(0.09, 0.1, 0.09), Color(0.55, 0.42, 0.18))
	box(b, Vector3(-1.6, 1.56, 1.5), Vector3(0.02, 0.06, 0.02), ferro)
	return _node(b)


## ================================================================ Fase 3: o Peabiru
## As ruinas antigas do Peabiru (a Fase 3, 1701): o que sobrou dos caminhos
## de pedra e dos assentamentos velhos, afundados na mata fechada.

## Um trecho de muro de pedra: fiadas de blocos, com o topo quebrado.
static func ruina_muro() -> Node3D:
	var b := MeshBuf.new()
	var clara := Color(0.44, 0.42, 0.38)
	var escura := Color(0.34, 0.32, 0.29)
	var musgo := Color(0.24, 0.31, 0.17)
	# O muro corre no X: fiadas de blocos, cada fiada um pouco fora do esquadro
	# da anterior, e o topo quebrado (faltam blocos em cima).
	for fiada in 5:
		for k in 6:
			if fiada >= 3 and (k + fiada) % 3 == 0:
				continue
			if fiada == 4 and k > 2:
				continue
			var x := -1.5 + float(k) * 0.62 + float(fiada % 2) * 0.16
			var y := 0.13 + float(fiada) * 0.25
			var z := float((k * 7 + fiada * 3) % 5 - 2) * 0.035
			var c := clara if (k + fiada) % 2 == 0 else escura
			# Cada bloco fora do esquadro: a parede foi feita a mao, ha muito tempo.
			var bl := Basis(Vector3.UP, float((k * 5 + fiada) % 7 - 3) * 0.014)
			box(b, Vector3(x, y, z), Vector3(0.29, 0.12, 0.21), c, bl)
	# Os blocos caidos no pe.
	for k in 4:
		var a := float(k) * 1.7
		ell(b, Vector3(-1.1 + float(k) * 0.8, 0.09, 0.45 + sin(a) * 0.2),
			Vector3(0.22, 0.09, 0.17), escura.darkened(0.1), Basis(Vector3.UP, a))
	# O musgo no pe do muro.
	box(b, Vector3(-0.2, 0.03, 0.0), Vector3(1.6, 0.03, 0.26), musgo)
	return _node(b)


## O circulo de pedras da clareira: o marco dos antigos.
static func ruina_circulo() -> Node3D:
	var b := MeshBuf.new()
	var pedra := Color(0.35, 0.33, 0.3)
	for k in 9:
		var a := TAU * float(k) / 9.0
		var p := Vector3(cos(a) * 1.15, 0.0, sin(a) * 1.15)
		ell(b, p + Vector3(0, 0.15, 0), Vector3(0.21, 0.15, 0.19), pedra)
	# Duas pedras no meio, caidas.
	ell(b, Vector3(-0.2, 0.09, 0.1), Vector3(0.29, 0.09, 0.23), pedra.darkened(0.1))
	ell(b, Vector3(0.25, 0.08, -0.15), Vector3(0.25, 0.08, 0.21), pedra.darkened(0.15))
	return _node(b)


## A laje caida: a pedra que caiu e ficou de pe torta.
static func ruina_laje() -> Node3D:
	var b := MeshBuf.new()
	var pedra := Color(0.33, 0.31, 0.29)
	var sombra := Color(0.24, 0.23, 0.21)
	# A laje, de pe, meio caida.
	box(b, Vector3(0, 0.6, 0), Vector3(0.09, 0.6, 0.44), pedra, Basis(Vector3.FORWARD, 0.22))
	# A base, quebrada.
	box(b, Vector3(0, 0.06, 0.1), Vector3(0.27, 0.06, 0.35), sombra)
	# Uma pedra menor encostada.
	ell(b, Vector3(0.3, 0.1, 0.28), Vector3(0.19, 0.1, 0.17), sombra)
	return _node(b)


## O altar de pedra: a plataforma onde os antigos deixavam as oferendas.
static func ruina_altar() -> Node3D:
	var b := MeshBuf.new()
	var pedra := Color(0.4, 0.38, 0.34)
	var sombra := Color(0.29, 0.28, 0.25)
	for k in 3:
		box(b, Vector3(0, 0.07 + float(k) * 0.14, 0),
			Vector3(0.48 - float(k) * 0.06, 0.07, 0.4 - float(k) * 0.05),
			pedra if k % 2 == 0 else sombra)
	return _node(b)


## A imbuia oca: o tronco vazio onde os antigos se escondiam da chuva.
static func imbuia() -> Node3D:
	var b := MeshBuf.new()
	var casca := Color(0.44, 0.33, 0.24)
	var claro := Color(0.55, 0.43, 0.32)
	var escuro := Color(0.04, 0.03, 0.02)
	# O tronco, afunilando para cima (a imbuia é alta e fina).
	var from := b.v.size()
	var radii := PackedFloat32Array([0.62, 0.5, 0.4, 0.32])
	b.tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0.04, 0.95, 0.02),
		Vector3(0.07, 1.9, 0.03), Vector3(0.09, 2.7, 0.0)]), radii, 12, 0.8, 1.0)
	tint(b, from, casca)
	# As raizes: o alargamento do pe, curto e grosso.
	for k in 6:
		var a := TAU * float(k) / 6.0 + 0.4
		var rf := b.v.size()
		b.tube(PackedVector3Array([Vector3(cos(a) * 0.5, 0.16, sin(a) * 0.5),
			Vector3(cos(a) * 0.8, 0.01, sin(a) * 0.8)]),
			PackedFloat32Array([0.22, 0.08]), 6, 0.75, 1.0)
		tint(b, rf, casca.darkened(0.22))
	# O topo cortado: a madeira clara da arvore partida.
	ell(b, Vector3(0.09, 2.68, 0.0), Vector3(0.3, 0.05, 0.28), claro)
	# A boca oca: o vao escuro na face (+Z), com o labio de madeira em volta.
	ell(b, Vector3(0.05, 1.1, 0.22), Vector3(0.34, 0.5, 0.12), claro)
	ell(b, Vector3(0.05, 1.1, 0.29), Vector3(0.27, 0.4, 0.12), escuro)
	# A placa de madeira que fecha a parte de cima do oco.
	box(b, Vector3(0.05, 1.62, 0.08), Vector3(0.24, 0.045, 0.19), claro)
	# Dois galhos secos no alto.
	tube(b, PackedVector3Array([Vector3(0.08, 2.2, 0.0), Vector3(0.5, 2.45, 0.22)]), 0.07, casca.darkened(0.1), 6)
	tube(b, PackedVector3Array([Vector3(0.09, 1.95, 0.0), Vector3(-0.36, 2.15, -0.28)]), 0.06, casca.darkened(0.14), 6)
	return _node(b)


## O vestigio dos antigos: uma pedra lavrada com um pedaco do lenco
## rasgado amarrado nela (a marca do bando do Corvo).
static func vestigio() -> Node3D:
	var b := MeshBuf.new()
	var pedra := Color(0.37, 0.35, 0.32)
	var risco := Color(0.16, 0.15, 0.13)
	var lenco := Color(0.55, 0.12, 0.1)
	ell(b, Vector3(0, 0.09, 0), Vector3(0.18, 0.09, 0.15), pedra)
	# O desenho gravado na pedra.
	tube(b, _arc(Vector3.ZERO, 0.09, 0.0, TAU * 0.75, 10, 0.175), 0.012, risco, 4)
	# O pedaco de pano vermelho amarrado na pedra.
	box(b, Vector3(0.02, 0.16, 0.13), Vector3(0.02, 0.055, 0.05), lenco, Basis(Vector3.RIGHT, 0.3))
	return _node(b)


## A cabaca: o recipiente de casca que se levava na cintura.
static func cabaca() -> Node3D:
	var b := MeshBuf.new()
	var casca := Color(0.72, 0.6, 0.32)
	var dentro := Color(0.22, 0.16, 0.08)
	ell(b, Vector3(0, 0.11, 0), Vector3(0.14, 0.11, 0.14), casca)
	# A boca aberta (o interior escuro).
	ell(b, Vector3(0, 0.2, 0), Vector3(0.075, 0.012, 0.075), dentro)
	return _node(b)


## A pedra de figura: a pedra lavrada com o desenho de um rosto.
static func pedra_de_figura() -> Node3D:
	var b := MeshBuf.new()
	var pedra := Color(0.36, 0.34, 0.31)
	var risco := Color(0.16, 0.15, 0.13)
	ell(b, Vector3(0, 0.07, 0), Vector3(0.17, 0.07, 0.14), pedra)
	# Os riscos do rosto.
	tube(b, PackedVector3Array([Vector3(-0.05, 0.132, 0.03), Vector3(-0.02, 0.138, 0.06),
		Vector3(0.02, 0.138, 0.06), Vector3(0.05, 0.132, 0.03)]), 0.012, risco, 4)
	tube(b, PackedVector3Array([Vector3(-0.04, 0.132, -0.04), Vector3(0, 0.136, -0.06),
		Vector3(0.04, 0.132, -0.04)]), 0.01, risco, 4)
	return _node(b)


## A fibra trancada: o cordao de fibra que os antigos faziam.
static func fibra_trancada() -> Node3D:
	var b := MeshBuf.new()
	var fibra := Color(0.62, 0.52, 0.3)
	for k in 3:
		var pts := PackedVector3Array()
		for s in 13:
			var a := TAU * float(s) / 12.0
			var r := 0.1 - float(k) * 0.03
			pts.append(Vector3(cos(a) * r, 0.03 + float(k) * 0.05, sin(a) * r))
		tube(b, pts, 0.018, fibra.darkened(float(k) * 0.12), 5)
	return _node(b)


## O tijolo boleado: o tijolo de barro polido pelas maos e pelo uso.
static func tijolo_bolado() -> Node3D:
	var b := MeshBuf.new()
	var barro := Color(0.52, 0.3, 0.2)
	var musgo := Color(0.25, 0.33, 0.18)
	box(b, Vector3(0, 0.035, 0), Vector3(0.09, 0.035, 0.05), barro)
	# O musgo numa ponta.
	box(b, Vector3(-0.06, 0.068, 0.01), Vector3(0.03, 0.008, 0.04), musgo)
	return _node(b)


## O caco de ceramica: o pedaco de vasilha dos antigos.
static func ceramica_fragmento() -> Node3D:
	var b := MeshBuf.new()
	var barro := Color(0.58, 0.38, 0.26)
	var dentro := Color(0.3, 0.19, 0.13)
	# O caco: um pedaco de parede de vaso, virado para dentro.
	for k in 5:
		var a := 0.3 + float(k) * 0.36
		var p := Vector3(cos(a) * 0.13, 0.12 + sin(a) * 0.13, 0)
		box(b, p, Vector3(0.04, 0.012, 0.028), barro, Basis(Vector3.BACK, a))
	# O interior, mais escuro.
	for k in 3:
		var a := 0.66 + float(k) * 0.36
		var p := Vector3(cos(a) * 0.125, 0.12 + sin(a) * 0.125, -0.016)
		box(b, p, Vector3(0.035, 0.008, 0.012), dentro, Basis(Vector3.BACK, a))
	return _node(b)


## A pedra de lava: o pedra de mo dos antigos (o basalto polido).
static func pedra_de_lava() -> Node3D:
	var b := MeshBuf.new()
	var basalto := Color(0.16, 0.15, 0.15)
	var brilho := Color(0.3, 0.29, 0.3)
	ell(b, Vector3(0, 0.035, 0), Vector3(0.16, 0.035, 0.16), basalto)
	# A cara polida, com a covinha do mo.
	ell(b, Vector3(0, 0.068, 0), Vector3(0.12, 0.006, 0.12), brilho)
	ell(b, Vector3(0, 0.07, 0), Vector3(0.03, 0.006, 0.03), basalto)
	return _node(b)


## A raiz: a raiz escavada da mata, comida na viagem.
static func raiz() -> Node3D:
	var b := MeshBuf.new()
	var casca := Color(0.5, 0.4, 0.24)
	for k in 3:
		var pts := PackedVector3Array([
			Vector3(-0.18 + float(k) * 0.12, 0.02, -0.05),
			Vector3(-0.05 + float(k) * 0.12, 0.05, 0.02),
			Vector3(0.1 + float(k) * 0.12, 0.02, 0.06),
			Vector3(0.22 + float(k) * 0.12, 0.0, 0.02)])
		tube(b, pts, 0.022, casca.darkened(float(k) * 0.1), 5)
	return _node(b)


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
	var mod := Modelos.criar("cenario/fita_picada")
	if mod == null:
		mod = Modelos.criar("cenario/fita")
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


## A marca de mão na pedra: a marca da entrada da picada no Peabiru (1701).
## Uma pedra de pé com a mão aberta gravada e pintada de vermelho de ocre —
## o sinal dos antigos, que não usavam pano nem facão.
static func marca_mao() -> Node3D:
	# Modelo do Blender (art/modelos/cenario/pedra_mao), se existir.
	var mod := Modelos.criar("cenario/pedra_mao")
	if mod != null:
		return mod
	var b := MeshBuf.new()
	var pedra := Color(0.46, 0.43, 0.37)
	var sombra := Color(0.33, 0.31, 0.27)
	var ocre := Color(0.78, 0.24, 0.15)
	var incl := Basis(Vector3.FORWARD, 0.06)
	# A pedra de pé, meio caída para o lado, com o topo lascado.
	box(b, Vector3(0, 0.44, 0), Vector3(0.17, 0.44, 0.13), pedra, incl)
	box(b, Vector3(0.01, 0.9, 0.0), Vector3(0.15, 0.09, 0.12), pedra.darkened(0.05),
		incl * Basis(Vector3.UP, 0.1))
	# O alargamento da base, soterrado no mato.
	box(b, Vector3(0, 0.05, 0.02), Vector3(0.27, 0.07, 0.21), sombra)
	# A mão aberta gravada na face: a palma e os cinco dedos abertos.
	ell(b, Vector3(0, 0.74, 0.135), Vector3(0.082, 0.088, 0.022), ocre, incl)
	for k in 5:
		var a := -0.95 + float(k) * 0.475
		var d := Vector3(sin(a), cos(a), 0.0) * 0.135
		# O dedo do meio e o mindinho são menores que os outros.
		var comp := 0.8 if k == 0 or k == 4 else 1.0
		box(b, Vector3(0, 0.74, 0.14) + d, Vector3(0.024, 0.075 * comp, 0.016), ocre,
			incl * Basis(Vector3.FORWARD, -a))
	return _node(b)


## Uma pedra do caminho: a pedra chata que marca o rastro mato adentro (o
## caminho de pedras do Peabiru). Só se vê de perto, como a marca de facão.
static func pedra_caminho(seed_value: int) -> Node3D:
	var b := MeshBuf.new()
	var pedra := Color(0.5, 0.48, 0.44)
	var musgo := Color(0.25, 0.33, 0.18)
	var r := 0.26 + float(seed_value % 3) * 0.035
	var girado := Basis(Vector3.UP, float(seed_value) * 0.83)
	ell(b, Vector3(0, 0.045, 0), Vector3(r, 0.05, r * 0.78), pedra, girado)
	ell(b, Vector3(-r * 0.4, 0.085, r * 0.22), Vector3(r * 0.34, 0.018, r * 0.24), musgo, girado)
	var n := _node(b)
	var mi := n.get_child(0) as MeshInstance3D
	mi.visibility_range_end = MARCA_RANGE
	mi.visibility_range_end_margin = 4.0
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	return n


## O lenço rasgado num galho de araucária: a pista final da Fase 3 (1701).
## Uma araucária nova com o pedaço de pano vermelho do bando amarrado no
## galho — a marca que o Joaquim deixou na era ancestral.
static func lenco_arvore() -> Node3D:
	var b := MeshBuf.new()
	var casca := Color(0.33, 0.24, 0.17)
	var lenco := Color(0.6, 0.14, 0.12)
	# O tronco e o galho do lenço.
	tube(b, PackedVector3Array([Vector3(0, 0, 0), Vector3(0.03, 1.7, 0.02), Vector3(0.05, 3.2, 0.0)]), 0.16, casca, 9)
	tube(b, PackedVector3Array([Vector3(0.03, 2.4, 0.01), Vector3(0.42, 2.6, 0.34)]), 0.05, casca, 6)
	# O lenço rasgado, amarrado no galho.
	box(b, Vector3(0.47, 2.42, 0.38), Vector3(0.1, 0.16, 0.018), lenco, Basis(Vector3.RIGHT, 0.45))
	box(b, Vector3(0.56, 2.22, 0.42), Vector3(0.085, 0.085, 0.014), lenco.darkened(0.2), Basis(Vector3.RIGHT, 0.8))
	return _node(b)


## ================================================================ Fase 4: as Furnas do Espelho
## O reflexo invertido do mundo: violeta, lilás e cristal. As peças são as
## que a dimensão devolve ao mundo — o espelho rachado, a moldura de ouro,
## a bússola cravada, o frasco de eco e, no fim, o cantil de metal que flutua
## no ar.

## O cristal: um aglomerado de prismas afiados, o marco da era das Furnas.
static func cristal() -> Node3D:
	var b := MeshBuf.new()
	var violeta := Color(0.478, 0.31, 0.659)
	var claro := Color(0.718, 0.604, 0.839)
	var musgo := Color(0.435, 0.561, 0.373)
	# Três cristais: um alto no meio e dois menores, tortos para os lados.
	var cistais := [
		[Vector3(0.0, 0.0, 0.0), 1.1, 0.13, 0.0],
		[Vector3(0.24, 0.0, 0.12), 0.7, 0.09, 0.45],
		[Vector3(-0.19, 0.0, -0.15), 0.52, 0.075, -0.6],
	]
	for c in cistais:
		var p: Vector3 = c[0]
		var h: float = c[1]
		var r: float = c[2]
		var a: float = c[3]
		var dir := Vector3(sin(a), cos(a), 0.0).normalized()
		var gb := Basis(Vector3.BACK, -a)
		# Cada cristal é um prisma: quatro segmentos que afinam até a ponta.
		var segs := 4
		for k in segs:
			var f := float(k) / float(segs)
			var hh := h / float(segs)
			var rr := r * (1.0 - f * 0.82)
			var centro := p + dir * (h * f + hh * 0.5)
			box(b, centro, Vector3(rr, hh * 0.5, rr * 0.85), violeta if k < segs - 1 else claro, gb)
	# O musgo no pé do aglomerado.
	ell(b, Vector3(0.02, 0.015, -0.02), Vector3(0.3, 0.03, 0.26), musgo)
	return _node(b)


## A lasca de cristal azul, deitada no chão: pequena, mas acesa.
static func cristal_azul() -> Node3D:
	var b := MeshBuf.new()
	var azul := Color(0.435, 0.659, 0.863)
	# A lasca: dois prismas finos, um deles quebrado. As cores são claras,
	# porque o brilho do material já dá o azul.
	box(b, Vector3(0.0, 0.028, 0.0), Vector3(0.11, 0.026, 0.05), Color(0.8, 0.86, 0.95), Basis(Vector3.BACK, 0.12))
	box(b, Vector3(0.13, 0.018, 0.01), Vector3(0.03, 0.018, 0.024), Color(0.95, 0.97, 1.0), Basis(Vector3.BACK, -0.5))
	return _node(b, _brilho(azul, 3.5), false)


## O espelho quebrado: um caco prateado rachado numa moldura de madeira caída.
static func espelho_quebrado() -> Node3D:
	var b := MeshBuf.new()
	var madeira := Color(0.42, 0.3, 0.19)
	var prata := Color(0.784, 0.784, 0.831)
	var trincado := Color(0.22, 0.22, 0.26)
	# A moldura de madeira, deitada no chão.
	box(b, Vector3(0.0, 0.03, -0.28), Vector3(0.42, 0.03, 0.055), madeira)
	box(b, Vector3(0.0, 0.03, 0.28), Vector3(0.42, 0.03, 0.055), madeira)
	box(b, Vector3(-0.4, 0.03, 0.0), Vector3(0.055, 0.03, 0.28), madeira)
	# A travessa de cima está partida: sobra um pedaço e um toco.
	box(b, Vector3(0.26, 0.03, 0.0), Vector3(0.16, 0.03, 0.055), madeira)
	box(b, Vector3(0.45, 0.03, 0.0), Vector3(0.04, 0.03, 0.05), madeira)
	# O caco de espelho, deitado dentro da moldura.
	box(b, Vector3(-0.05, 0.05, 0.02), Vector3(0.3, 0.012, 0.2), prata)
	# As rachaduras: riscos finos no vidro.
	box(b, Vector3(-0.05, 0.063, 0.02), Vector3(0.26, 0.002, 0.006), trincado, Basis(Vector3.UP, 0.6))
	box(b, Vector3(0.0, 0.064, 0.02), Vector3(0.14, 0.002, 0.005), trincado, Basis(Vector3.UP, -0.9))
	return _node(b)


## A moldura de ouro: um quadro vazio, dourado, deitado no chão.
static func moldura_ouro() -> Node3D:
	var b := MeshBuf.new()
	var ouro := Color(0.847, 0.659, 0.235)
	var ouro_escuro := Color(0.62, 0.48, 0.17)
	# As quatro barras do quadro, deitadas no chão.
	box(b, Vector3(0.0, 0.02, -0.3), Vector3(0.36, 0.02, 0.04), ouro)
	box(b, Vector3(0.0, 0.02, 0.3), Vector3(0.36, 0.02, 0.04), ouro)
	box(b, Vector3(-0.34, 0.02, 0.0), Vector3(0.04, 0.02, 0.3), ouro)
	box(b, Vector3(0.34, 0.02, 0.0), Vector3(0.04, 0.02, 0.3), ouro)
	# As quinas, mais escuras e gastas.
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			box(b, Vector3(sx * 0.34, 0.025, sz * 0.3), Vector3(0.05, 0.025, 0.05), ouro_escuro)
	return _node(b)


## A bússola cravada: latão no chão, presa por uma estaca, com a agulha torta.
static func bussola_cravada() -> Node3D:
	var b := MeshBuf.new()
	var latao := Color(0.847, 0.659, 0.235)
	var latao_escuro := Color(0.6, 0.46, 0.16)
	var vidro := Color(0.85, 0.86, 0.9)
	var ferro := Color(0.25, 0.24, 0.23)
	# A caixa da bússola, deitada.
	ell(b, Vector3(0, 0.035, 0), Vector3(0.09, 0.035, 0.09), latao)
	tube(b, _arc(Vector3(0, 0.05, 0), 0.085, 0.0, TAU, 14), 0.008, latao_escuro, 5)
	# O mostrador e a agulha torta.
	ell(b, Vector3(0, 0.062, 0), Vector3(0.072, 0.006, 0.072), vidro)
	box(b, Vector3(0.012, 0.07, -0.01), Vector3(0.05, 0.003, 0.005), Color(0.8, 0.3, 0.25), Basis(Vector3.UP, 0.4))
	# A estaca que cravou a bússola no chão, atravessando o mostrador.
	tube(b, PackedVector3Array([Vector3(-0.16, 0.0, -0.1), Vector3(0.0, 0.09, 0.0),
		Vector3(0.15, 0.05, 0.12)]), 0.018, ferro, 5)
	return _node(b)


## O frasco de eco: um vidro fino com um líquido luminoso lilás dentro.
static func frasco_de_eco() -> Node3D:
	var b := MeshBuf.new()
	var vidro := Color(0.86, 0.87, 0.92)
	# O corpo do frasco: um cilindro baixo de vidro fino.
	tube(b, PackedVector3Array([Vector3(0, 0.0, 0), Vector3(0, 0.1, 0), Vector3(0, 0.19, 0)]), 0.075, vidro, 12)
	# O gargalo e a rolha de cortiça.
	tube(b, PackedVector3Array([Vector3(0, 0.19, 0), Vector3(0, 0.23, 0)]), 0.035, vidro, 10)
	ell(b, Vector3(0, 0.24, 0), Vector3(0.038, 0.02, 0.038), Color(0.72, 0.58, 0.36))
	# O líquido luminoso vai num pedaço à parte, com brilho.
	var n := _node(b)
	var g := MeshBuf.new()
	ell(g, Vector3(0, 0.07, 0), Vector3(0.062, 0.065, 0.062), Color.WHITE)
	var gm := MeshInstance3D.new()
	gm.name = "Liquido"
	gm.mesh = g.to_mesh(_brilho(Color(0.718, 0.604, 0.839), 3.0))
	gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(gm)
	return n


## O cantil amassado: um pedaço pequeno de chapa de metal, encurvado.
static func cantil_pequeno() -> Node3D:
	var b := MeshBuf.new()
	var prata := Color(0.784, 0.784, 0.831)
	var escurecido := Color(0.5, 0.5, 0.55)
	# A chapa amassada: três pedaços dobrados, como um papel de ferro.
	box(b, Vector3(0, 0.02, 0), Vector3(0.14, 0.008, 0.11), prata, Basis(Vector3.BACK, 0.15))
	box(b, Vector3(0.05, 0.05, 0.09), Vector3(0.09, 0.007, 0.08), prata, Basis(Vector3.BACK, -0.5))
	box(b, Vector3(-0.08, 0.05, -0.07), Vector3(0.08, 0.007, 0.07), escurecido, Basis(Vector3.BACK, 0.7))
	# A dobra marcada, mais escura.
	box(b, Vector3(0.0, 0.035, 0.02), Vector3(0.012, 0.03, 0.1), escurecido, Basis(Vector3.BACK, 0.2))
	return _node(b)


## A chave torta: metal escurecido, com um dente quebrado.
static func chave_torta() -> Node3D:
	var b := MeshBuf.new()
	var metal := Color(0.3, 0.3, 0.33)
	var metal_claro := Color(0.45, 0.45, 0.48)
	# O corpo da chave, torto.
	tube(b, PackedVector3Array([Vector3(-0.12, 0.02, 0), Vector3(0.0, 0.02, 0),
		Vector3(0.1, 0.045, 0.03)]), 0.014, metal, 6)
	# A cabeça da chave.
	tube(b, _arc(Vector3(-0.18, 0.02, 0), 0.05, 0.0, TAU, 12), 0.012, metal_claro, 5)
	# Os dentes: um inteiro e outro quebrado.
	box(b, Vector3(0.13, 0.045, 0.03), Vector3(0.012, 0.022, 0.008), metal_claro)
	box(b, Vector3(0.19, 0.05, 0.045), Vector3(0.008, 0.01, 0.006), metal_claro)
	return _node(b)


## A ampulheta: vidro com armação de madeira e areia lilás.
static func ampulheta() -> Node3D:
	var b := MeshBuf.new()
	var madeira := Color(0.45, 0.32, 0.2)
	var vidro := Color(0.87, 0.88, 0.93)
	var areia := Color(0.718, 0.604, 0.839)
	# As duas tampas de madeira e os três pés que as ligam.
	for y in [0.02, 0.28]:
		box(b, Vector3(0, float(y), 0), Vector3(0.11, 0.02, 0.11), madeira)
	for k in 3:
		var a := TAU * float(k) / 3.0
		box(b, Vector3(cos(a) * 0.085, 0.15, sin(a) * 0.085), Vector3(0.012, 0.13, 0.012), madeira)
	# O vidro: as duas bulas em ampulheta.
	ell(b, Vector3(0, 0.2, 0), Vector3(0.075, 0.085, 0.075), vidro)
	ell(b, Vector3(0, 0.1, 0), Vector3(0.075, 0.085, 0.075), vidro)
	# A areia lilás no fundo e a que desce pelo gargalo.
	ell(b, Vector3(0, 0.055, 0), Vector3(0.06, 0.035, 0.06), areia)
	tube(b, PackedVector3Array([Vector3(0, 0.15, 0), Vector3(0, 0.1, 0)]), 0.008, areia, 5)
	return _node(b)


## O cantil de metal: a pista final da fase. Ele flutua no ar, a 1,6 m do
## chão, levemente curvado, com a marca a ferro e um bilhete amarrado numa
## ponta. A geometria começa em y = 1,5 (não no chão).
static func cantil_metal() -> Node3D:
	var b := MeshBuf.new()
	var prata := Color(0.784, 0.784, 0.831)
	var escurecido := Color(0.55, 0.55, 0.6)
	var ferro := Color(0.25, 0.22, 0.22)
	var papel := Color(0.93, 0.9, 0.78)
	# A chapa: sete trechos em arco leve, boiando no ar.
	for k in 7:
		var f := float(k) / 6.0
		var x := -1.02 + f * 2.04
		var y := 1.5 + sin(f * PI) * 0.06
		var ang := cos(f * PI) * 0.08
		box(b, Vector3(x, y, 0), Vector3(0.18, 0.012, 0.09),
			prata if k % 2 == 0 else escurecido, Basis(Vector3.BACK, ang))
	# A marca a ferro, batida no meio da chapa.
	box(b, Vector3(0.1, 1.578, 0.0), Vector3(0.16, 0.006, 0.05), ferro, Basis(Vector3.BACK, 0.05))
	# O bilhete amarrado numa ponta: um quadradinho de papel creme.
	box(b, Vector3(-1.28, 1.42, 0.03), Vector3(0.09, 0.12, 0.004), papel, Basis(Vector3.RIGHT, 0.35))
	tube(b, PackedVector3Array([Vector3(-1.05, 1.5, 0.0), Vector3(-1.22, 1.46, 0.03)]),
		0.008, Color(0.6, 0.55, 0.45), 4)
	return _node(b)


## A marca da entrada da picada: a estaca com o espelho oval amarrado no topo.
static func marca_espelho() -> Node3D:
	var b := MeshBuf.new()
	var madeira := Color(0.4, 0.3, 0.19)
	var prata := Color(0.784, 0.784, 0.831)
	var corda := Color(0.8, 0.74, 0.55)
	var incl := Basis(Vector3.BACK, 0.12)
	# A estaca fininha, inclinada.
	box(b, Vector3(0.03, 0.55, 0), Vector3(0.035, 0.55, 0.035), madeira, incl)
	# O espelho oval amarrado no topo.
	ell(b, Vector3(0.08, 1.02, 0.0), Vector3(0.1, 0.13, 0.012), prata, incl * Basis(Vector3.UP, 0.4))
	# A corda que o prende.
	tube(b, _arc(Vector3(0.07, 0.9, 0), 0.05, 0.0, TAU, 10), 0.008, corda, 4)
	return _node(b)


## O rastro de cristal: três lascas violeta cravadas no chão, em linha.
static func rastro_cristal() -> Node3D:
	var b := MeshBuf.new()
	var violeta := Color(0.478, 0.31, 0.659)
	# As lascas, uma atrás da outra, cada uma com seu desvio.
	for k in 3:
		var x := -0.4 + float(k) * 0.4
		var a := 0.2 + float(k) * 0.25
		var dir := Vector3(sin(a), cos(a), 0.0).normalized()
		var gb := Basis(Vector3.BACK, -a)
		var p := Vector3(x, 0.02, float(k % 2) * 0.06 - 0.03)
		box(b, p + dir * 0.1, Vector3(0.035, 0.1, 0.03), violeta, gb)
		box(b, p + dir * 0.21, Vector3(0.02, 0.045, 0.018), violeta.lightened(0.15), gb)
	return _node(b)


## Uma cópia do material de brilho, na cor pedida (o brilho é dourado por padrão).
static func _brilho(cor: Color, forca: float = 3.0) -> StandardMaterial3D:
	var m := glow_mat().duplicate() as StandardMaterial3D
	m.albedo_color = cor
	m.emission = cor
	m.emission_energy_multiplier = forca
	# A cor do vértice continua valendo, para as duas metades da peça ficarem
	# diferentes (a clara e a escura).
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	return m


## A marca da entrada da picada, como a era a chama: a estaca com fita
## vermelha (a marca dos tropeiros) ou a pedra com a mão aberta (a marca do
## Peabiru). O nome vem de `data/fases.json` ("pistas" da fase).
static func entrada(id: String) -> Node3D:
	match id:
		"marca_mao": return marca_mao()
		"marca_espelho": return marca_espelho()
		"fita": return fita()
		"folha_rota", "lampiao_apagado", "pena_metal", "lacre_preto", "pinhao_gelo":
			return _sinal_da_era(id)
	return fita()


## Suportes exclusivos da entrada da picada. Os objetos soltos nos desafios
## continuam com o tamanho original. A frente local aponta para a estrada.
static func _sinal_da_era(id: String) -> Node3D:
	var b := MeshBuf.new()
	var madeira := Color("74432d")
	var papel := Color("f7dda1")
	var ferro := Color("392c2a")
	var tinta := Color("a23121")
	match id:
		"folha_rota":
			box(b, Vector3(0,0.68,0), Vector3(0.065,0.81,0.06), madeira)
			box(b, Vector3(0,1.2,0), Vector3(0.31,0.045,0.05), madeira)
			box(b, Vector3(0,1.11,-0.08), Vector3(0.22,0.31,0.014), papel)
			tube(b, PackedVector3Array([Vector3(-0.12,0.87,-0.1), Vector3(0.1,1.02,-0.1), Vector3(-0.09,1.15,-0.1), Vector3(0.12,1.29,-0.1)]), 0.016, tinta)
			ell(b, Vector3(0,1.36,-0.1), Vector3(0.033,0.02,0.02), ferro)
		"lampiao_apagado":
			for k in 4:
				box(b, Vector3(0,0.11+k*0.26,0.18), Vector3(0.54-k*0.04,0.128,0.15), Color("bc905f").darkened(0.06*(k%2)))
			box(b, Vector3(0,1.08,0), Vector3(0.04,0.04,0.2), ferro)
			tube(b, PackedVector3Array([Vector3(-0.14,0.83,-0.18), Vector3(0,1.1,-0.18), Vector3(0.14,0.83,-0.18)]), 0.018, ferro)
			for h in [0.37,0.83]:
				box(b, Vector3(0,h,-0.18), Vector3(0.2,0.04,0.18), ferro)
			ell(b, Vector3(0,0.6,-0.18), Vector3(0.15,0.22,0.14), Color("819992"))
			for lado in [-1,1]:
				box(b, Vector3(0.15*lado,0.6,-0.3), Vector3(0.018,0.24,0.018), ferro)
		"pena_metal":
			ell(b, Vector3(0,0.24,0), Vector3(0.51,0.51,0.36), Color("96472c"), Basis(), 4, 7)
			tube(b, PackedVector3Array([Vector3(-0.1,0.54,0), Vector3(0.19,1.52,0)]), 0.022, ferro)
			for k in 6:
				for lado in [-1,1]:
					var pos := Vector3(0.074*lado-0.01+k*0.03,0.91+0.1*k,0)
					ell(b, pos, Vector3(0.062,0.158,0.032), Color("dbe8dd") if lado > 0 else Color("739897"), Basis(Vector3.BACK,-0.28-lado*0.52),4,6)
		"lacre_preto":
			var incl := Basis(Vector3.RIGHT,-0.2)
			box(b, Vector3(0,0.16,0), Vector3(0.37,0.3,0.26), Color("aa9177"), incl)
			box(b, Vector3(0,0.22,-0.285), Vector3(0.21,0.16,0.018), papel, incl)
			for lado in [-1,1]:
				box(b, Vector3(0.05*lado,0.17,-0.318), Vector3(0.038,0.13,0.015), tinta, Basis(Vector3.BACK,0.35*lado))
			ell(b, Vector3(0,0.27,-0.33), Vector3(0.103,0.103,0.04), Color("15151b"))
		"pinhao_gelo":
			for lado in [-1,1]:
				ell(b, Vector3(0.18*lado,0.28,0), Vector3(0.2,0.5,0.18), Color("8cb3ce"), Basis(Vector3.BACK,-0.26*lado),4,5)
			ell(b, Vector3(0,0.59,-0.16), Vector3(0.13,0.31,0.1), Color("81301c"), Basis(Vector3.BACK,-0.45))
			ell(b, Vector3(0.09,0.8,-0.16), Vector3(0.115,0.1,0.095), papel)
	return _node(b)


## O rastro que leva da trilha até o esconderijo, como a era o chama: a
## marca de facão no mourão ou a pedra do caminho de pedras.
static func rastro(id: String, seed_value: int) -> Node3D:
	match id:
		"pedra_caminho": return pedra_caminho(seed_value)
		"rastro_cristal": return rastro_cristal()
		"marca_facao": return marca_facao(seed_value)
		# O rastro de cada era: os nos da margem, as marcas na taipa, os riscos.
		"corda_tropeiro": return corda_tropeiro()
		"pegada_taipa": return pegada_taipa()
		"risco_arenito": return risco_arenito()
		"marca_telha": return marca_telha()
		"pegada_geada": return pegada_geada()
	return marca_facao(seed_value)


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


static func folha_rota() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.04, 0), Vector3(0.18, 0.025, 0.24), Color(0.82, 0.76, 0.58))
	box(b, Vector3(0, 0.07, 0), Vector3(0.025, 0.008, 0.18), Color(0.35, 0.28, 0.18))
	return _node(b)

static func corda_tropeiro() -> Node3D:
	var b := MeshBuf.new()
	var pts := PackedVector3Array()
	for k in 13:
		var a := TAU * k / 12.0
		pts.append(Vector3(cos(a) * 0.28, 0.12 + k * 0.012, sin(a) * 0.28))
	tube(b, pts, 0.025, Color(0.55, 0.42, 0.24), 7)
	return _node(b)

static func madeira_rio() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(-0.65, 0.18, 0), Vector3(0.65, 0.15, 0)]), 0.12, Color(0.38, 0.23, 0.12), 8)
	return _node(b)

static func marco_iapo() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.85, 0), Vector3(0.22, 0.85, 0.14), Color(0.48, 0.44, 0.38))
	box(b, Vector3(0, 1.62, 0), Vector3(0.32, 0.12, 0.18), Color(0.38, 0.34, 0.30))
	return _node(b)

static func pedra_correnteza() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.24, 0), Vector3(0.75, 0.24, 0.55), Color(0.34, 0.38, 0.38))
	return _node(b)

static func berrante_joaquim() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(-0.45, 0.25, 0), Vector3(0.45, 0.25, 0)]), 0.09, Color(0.72, 0.58, 0.28), 10)
	tube(b, PackedVector3Array([Vector3(-0.48, 0.25, 0), Vector3(-0.72, 0.25, 0)]), 0.16, Color(0.38, 0.27, 0.14), 8)
	return _node(b)

static func lampiao_apagado() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.35, 0), Vector3(0.22, 0.32, 0.16), Color(0.18, 0.16, 0.12))
	tube(b, PackedVector3Array([Vector3(0, 0.68, 0), Vector3(0, 0.92, 0)]), 0.04, Color(0.12, 0.12, 0.10), 6)
	return _node(b)

static func pegada_taipa() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.015, 0), Vector3(0.13, 0.015, 0.20), Color(0.38, 0.30, 0.20))
	return _node(b)

static func lenha_fazenda() -> Node3D:
	var b := MeshBuf.new()
	for k in 5:
		tube(b, PackedVector3Array([Vector3(-0.55, 0.12 + k * 0.07, 0), Vector3(0.55, 0.12 + k * 0.07, 0)]),
			0.09, Color(0.38, 0.24, 0.12), 7)
	return _node(b)

static func chave_portao() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(-0.25, 0.12, 0), Vector3(0.25, 0.12, 0)]), 0.035, Color(0.55, 0.48, 0.32), 7)
	tube(b, PackedVector3Array([Vector3(-0.25, 0.12, 0), Vector3(-0.25, 0.38, 0)]), 0.035, Color(0.55, 0.48, 0.32), 7)
	return _node(b)

static func estribo_fazenda() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(0, 0.22, -0.25), Vector3(0, 0.22, 0.25)]), 0.11, Color(0.48, 0.45, 0.38), 9)
	tube(b, PackedVector3Array([Vector3(0, 0.22, -0.25), Vector3(0, 0.72, -0.25)]), 0.05, Color(0.48, 0.45, 0.38), 7)
	tube(b, PackedVector3Array([Vector3(0, 0.22, 0.25), Vector3(0, 0.72, 0.25)]), 0.05, Color(0.48, 0.45, 0.38), 7)
	return _node(b)

static func pena_metal() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(-0.55, 0.18, 0), Vector3(0.55, 0.18, 0)]), 0.018, Color(0.42, 0.48, 0.50), 6)
	for sd in [-1.0, 1.0]:
		for k in 4:
			ell(b, Vector3(sd * (0.15 + k * 0.09), 0.20 + k * 0.025, 0),
				Vector3(0.12, 0.015, 0.05), Color(0.48, 0.53, 0.54))
	return _node(b)

static func risco_arenito() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0, 1.15, 0)]), 0.018, Color(0.22, 0.14, 0.10), 5)
	return _node(b)

static func cristal_dourado() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.55, 0), Vector3(0.16, 0.55, 0.16), Color(1.0, 0.68, 0.22))
	return _node(b)

static func espelho_pedra() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.55, 0), Vector3(0.8, 0.55, 0.08), Color(0.22, 0.30, 0.32))
	return _node(b)

static func corda_tropa() -> Node3D:
	var b := MeshBuf.new()
	var pts := PackedVector3Array()
	for k in 11:
		var a := TAU * k / 10.0
		pts.append(Vector3(cos(a) * 0.30, 0.22, sin(a) * 0.30))
	tube(b, pts, 0.025, Color(0.58, 0.46, 0.28), 7)
	return _node(b)

static func croqui_arenito() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.03, 0), Vector3(0.45, 0.025, 0.60), Color(0.72, 0.62, 0.48))
	tube(b, PackedVector3Array([Vector3(-0.22, 0.08, -0.20), Vector3(0.18, 0.08, 0.12), Vector3(0.05, 0.08, 0.30)]),
		0.018, Color(0.20, 0.12, 0.08), 5)
	return _node(b)

static func valvula_aco() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(0, 0.12, 0), Vector3(0, 0.55, 0)]), 0.06, Color(0.34, 0.38, 0.38), 8)
	tube(b, PackedVector3Array([Vector3(-0.28, 0.55, 0), Vector3(0.28, 0.55, 0)]), 0.05, Color(0.34, 0.38, 0.38), 8)
	return _node(b)

static func lacre_preto() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.03, 0), Vector3(0.14, 0.03, 0.14), Color(0.09, 0.06, 0.05))
	tube(b, PackedVector3Array([Vector3(-0.06, 0.07, 0), Vector3(0.06, 0.07, 0)]), 0.012, Color(0.55, 0.10, 0.08), 5)
	return _node(b)

static func marca_telha() -> Node3D:
	var b := MeshBuf.new()
	for k in 3:
		box(b, Vector3(0, 0.08 + k * 0.10, k * 0.28), Vector3(0.18, 0.055, 0.24),
			Color(0.50, 0.20, 0.12), Basis(Vector3.UP, deg_to_rad(float(k % 2) * 8.0)))
	return _node(b)

static func sino_fora_hora() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(0, 0.2, 0), Vector3(0, 1.0, 0)]), 0.18, Color(0.48, 0.35, 0.16), 12)
	ell(b, Vector3(0, 1.18, 0), Vector3(0.24, 0.28, 0.24), Color(0.58, 0.42, 0.20))
	return _node(b)

static func relogio_vila() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.4, 0), Vector3(0.28, 0.4, 0.08), Color(0.20, 0.16, 0.12))
	tube(b, PackedVector3Array([Vector3(0, 0.42, 0.09), Vector3(0.18, 0.42, 0.09)]), 0.018, Color(0.80, 0.72, 0.52), 6)
	tube(b, PackedVector3Array([Vector3(0, 0.42, 0.10), Vector3(0, 0.60, 0.10)]), 0.012, Color(0.80, 0.72, 0.52), 6)
	return _node(b)

static func jornal_circulado() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.035, 0), Vector3(0.42, 0.025, 0.30), Color(0.72, 0.68, 0.58))
	for k in 5:
		box(b, Vector3(-0.20 + k * 0.09, 0.065, 0), Vector3(0.025, 0.008, 0.20), Color(0.16, 0.13, 0.10))
		ell(b, Vector3(-0.12 + k * 0.08, 0.085, 0.10), Vector3(0.025, 0.008, 0.025), Color(0.55, 0.12, 0.08))
	return _node(b)

static func cartucho_gatilho() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(0, 0.12, 0), Vector3(0, 0.38, 0)]), 0.055, Color(0.55, 0.42, 0.22), 8)
	ell(b, Vector3(0, 0.42, 0), Vector3(0.06, 0.08, 0.06), Color(0.58, 0.60, 0.58))
	return _node(b)

static func pinhao_gelo() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.16, 0), Vector3(0.12, 0.16, 0.10), Color(0.55, 0.36, 0.18))
	ell(b, Vector3(0, 0.34, 0), Vector3(0.14, 0.08, 0.12), Color(0.72, 0.86, 0.90))
	return _node(b)

static func pegada_geada() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.02, 0), Vector3(0.16, 0.02, 0.24), Color(0.72, 0.82, 0.86))
	return _node(b)

static func cristal_gelo() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.5, 0), Vector3(0.16, 0.5, 0.16), Color(0.55, 0.82, 0.94))
	return _node(b)

static func pedra_gelo() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.28, 0), Vector3(0.55, 0.28, 0.42), Color(0.48, 0.55, 0.58))
	return _node(b)

static func poncho_lobo() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.9, 0), Vector3(0.58, 0.75, 0.06), Color(0.30, 0.34, 0.35))
	box(b, Vector3(0.38, 0.5, 0), Vector3(0.18, 0.55, 0.06), Color(0.24, 0.28, 0.29))
	return _node(b)

static func pintura_rupestre() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.55, 0), Vector3(0.55, 0.55, 0.05), Color(0.32, 0.24, 0.18))
	tube(b, PackedVector3Array([Vector3(-0.25, 0.55, 0.06), Vector3(0.25, 0.55, 0.06)]), 0.025, Color(0.72, 0.48, 0.30), 5)
	return _node(b)

static func nucleo_maquina() -> Node3D:
	var b := MeshBuf.new()
	ell(b, Vector3(0, 0.35, 0), Vector3(0.32, 0.35, 0.32), Color(1.0, 0.62, 0.22))
	tube(b, PackedVector3Array([Vector3(-0.5, 0.35, 0), Vector3(0.5, 0.35, 0)]), 0.05, Color(0.30, 0.32, 0.34), 8)
	return _node(b)

static func refletor_dourado() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.5, 0), Vector3(0.4, 0.5, 0.05), Color(1.0, 0.72, 0.32))
	tube(b, PackedVector3Array([Vector3(0, 0.05, 0), Vector3(0, 0.95, 0)]), 0.04, Color(0.32, 0.32, 0.30), 6)
	return _node(b)


static func caixote() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.2, 0), Vector3(0.3, 0.2, 0.22), Color(0.45, 0.33, 0.2))
	var n := _node(b)
	# O nome marca que é o genérico: quando não há peça própria para a era,
	# o desafio usa a marca de observação (e não um caixote no meio do mato).
	n.name = "CaixoteGenerico"
	return n


## A marca de observação: um poste de madeira com um chapa, para o jogador
## saber o que se observa ali (quando a peça da era não tem desenho próprio).
static func marca_observacao() -> Node3D:
	var b := MeshBuf.new()
	tube(b, PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 1.15, 0)]), 0.045, Color(0.42, 0.31, 0.18), 6)
	box(b, Vector3(0, 1.08, 0), Vector3(0.17, 0.13, 0.03), Color(0.74, 0.60, 0.32))
	return _node(b)


## O fecho da tropa (a Fase 6): o ferrolho do portão da fazenda.
static func fecho_tropa() -> Node3D:
	var b := MeshBuf.new()
	box(b, Vector3(0, 0.16, 0), Vector3(0.09, 0.16, 0.05), Color(0.38, 0.36, 0.34))
	tube(b, PackedVector3Array([Vector3(-0.06, 0.16, 0.05), Vector3(0.06, 0.16, 0.05)]), 0.022, Color(0.30, 0.28, 0.26), 6)
	box(b, Vector3(0, 0.05, 0), Vector3(0.07, 0.05, 0.04), Color(0.44, 0.42, 0.40))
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
