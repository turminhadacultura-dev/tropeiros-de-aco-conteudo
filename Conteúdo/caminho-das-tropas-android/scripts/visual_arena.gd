extends Node3D
## Cenografia da arena, separada dos alvos e das colisões do chefe.
const PALETAS := [
	[], ["754633","c79456","f7cf87"], ["392f30","977561","ebb578"],
	["354239","8a9060","69dbb3"], ["26263f","786a9d","96e5fc"],
	["154259","40959a","dafaf3"], ["614635","a27850","eabd64"],
	["913f28","e69251","ffd477"], ["403e50","937668","eaa771"],
	["63809a","e4f2fa","eafbff"], ["372937","73504c","f5af44"]
]
var chefe: Chefe
var fase: int
var piso := ShaderMaterial.new()
var pecas := {}
var relogio: Node3D
var manivelas: Array[Node3D] = []
var bielas: Array[Node3D] = []
var distancia := 0.0
var tempo := 0.0
var ambiente: GPUParticles3D
var repouso := false


func montar(ch: Chefe, f: int) -> void:
	chefe = ch
	fase = f
	var modelo := Modelos.criar_sem_giro("arenas/arena_%02d" % f)
	if modelo == null:
		queue_free()
		return
	for no in modelo.find_children("*", "MeshInstance3D", true, false):
		var mesh := no.mesh as Mesh
		# O importador pode ignorar COLOR_0 no primeiro material de uma malha.
		for i in mesh.get_surface_count():
			var mat := mesh.surface_get_material(i) as StandardMaterial3D
			if mat:
				mat.vertex_color_use_as_albedo = true
				mat.vertex_color_is_srgb = false
				if mat.emission_enabled:
					mat.emission_energy_multiplier = .38
		pecas[str(no.name).trim_prefix("A%02d_" % f)] = mesh
	modelo.free()
	_cenario()
	_solo()
	_atmosfera()
	match fase:
		1:
			if ch.mule is MulaZe:
				_vestir(ch.mule.body.get_node("mula_v5_blindada"), ["Dorso","Nuca"])
		2:
			_peca("Locomotiva", ch.loco)
			for id in ["BielaD","BielaE"]:
				bielas.append(_peca(id, ch.loco))
		5:
			var barco: Node3D = ch.balsa.get_node_or_null("balsa_ferro")
			if barco:
				_peca("Conves",barco)
				_pivos(barco,"helice_")
		10:
			var maquina: Node3D = ch.maquina.get_node_or_null("maquina_tempo")
			if maquina:
				relogio = _peca("Relogio",maquina)
				_pivos(maquina,"engrenagem_")
	var roupas := {
		3:["Cabeca","Antebraco_D","Antebraco_E"],4:["Cabeca","Tronco"],
		6:["Cabeca","Tronco","Antebraco_D"],7:["Cabeca","Asa_D2","Asa_E2"],
		8:["cabeca","corpo"],9:["Cabeca","Pescoco","Corpo"],10:["Cabeca","Tronco"]
	}
	if roupas.has(fase):
		var sinal := 1.0
		for sk in ch.find_children("*","Skeleton3D",true,false):
			var modelo_vivo := sk.get_parent() as Node3D
			while modelo_vivo and modelo_vivo != ch and not (modelo_vivo.get_parent() is ChefeCorpo):
				modelo_vivo = modelo_vivo.get_parent() as Node3D
			if modelo_vivo and modelo_vivo != ch:
				_vestir(modelo_vivo,roupas[fase],sinal)
				sinal = -1


func _peca(id: String, pai: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = "Arte_" + id
	m.mesh = pecas[id]
	pai.add_child(m)
	return m


func _vestir(modelo: Node3D, nomes: Array, sinal := 1.0) -> void:
	var sk := modelo.find_child("Skeleton3D",true,false) as Skeleton3D
	if sk == null:
		return
	var gesto := preload("res://scripts/gesto_arena.gd").new()
	sk.add_child(gesto)
	gesto.configurar(chefe, fase, sinal)
	var local := modelo.global_transform.affine_inverse() * sk.global_transform
	for id in nomes:
		var k := sk.find_bone(id + "_2")
		if k < 0:
			k = sk.find_bone(id)
		if k < 0:
			push_warning("Osso ausente na arena %d · %s" % [fase,id])
			continue
		var encaixe := BoneAttachment3D.new()
		sk.add_child(encaixe)
		encaixe.bone_idx = k
		var roupa := _peca(id,encaixe)
		roupa.transform = (local * sk.get_bone_global_rest(k)).affine_inverse()


func _pivos(raiz: Node3D, prefixo: String) -> void:
	for malha: MeshInstance3D in raiz.find_children(prefixo+"*","MeshInstance3D",true,false):
		var pivo := Node3D.new()
		raiz.add_child(pivo)
		pivo.global_position = malha.global_transform * malha.get_aabb().get_center()
		malha.reparent(pivo)
		manivelas.append(pivo)


func _cenario() -> void:
	# +Z do módulo aponta para o centro. Os vãos de acesso ficam nas duas pontas da trilha.
	for i in 10:
		if i == 5:
			continue
		var ang := deg_to_rad(36.0*i)
		var frente := chefe.rumo.rotated(Vector3.UP,ang)
		var id := "Marco" if i==0 else ("Ala" if i in [1,9] else "Borda")
		if fase in [3,4,7,9,10] and i in [3,7]:
			id = "Ala"
		var no := _peca(id,self)
		var dist := 18.4 if i==0 else (16.8 if id=="Ala" else 16.1)
		var p := chefe.centro - frente*dist
		p.y = chefe.world.height_at(p.x,p.z)
		no.global_position = p
		no.global_basis = Basis.looking_at(-frente)
		no.scale.y = 1.0 if i==0 else 0.96 + 0.14*sin(i*1.7)
		no.visibility_range_end = 108.0
		no.visibility_range_end_margin = 10.0


func _solo() -> void:
	var b := MeshBuf.new()
	var tons: Array = PALETAS[fase]
	piso.shader = preload("res://shaders/piso_arena.gdshader")
	piso.set_shader_parameter("fase",fase)
	for i in 3:
		piso.set_shader_parameter(["base","luz","detalhe"][i],Color(tons[i]))
	var lado := Vector3.UP.cross(chefe.rumo)
	var centro := chefe.centro
	for z in range(-10,11):
		for x in range(-10,11):
			var p := Vector3(snappedf(centro.x, WorldGen.RES)+x*WorldGen.RES,0,snappedf(centro.z, WorldGen.RES)+z*WorldGen.RES)
			p.y = chefe.world.height_at(p.x,p.z)+.035
			var d := p-centro
			var k := b.add(d,chefe.world.normal_at(p.x,p.z),Color.WHITE,Vector2(d.dot(lado),d.dot(chefe.rumo)))
			if z>-10 and x>-10:
				b.tri(k-22,k-21,k-1)
				b.tri(k-21,k,k-1)
	var chao := MeshInstance3D.new()
	chao.mesh = b.to_mesh(piso)
	chao.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chao.visibility_range_end = 82
	add_child(chao)


func _atmosfera() -> void:
	ambiente = GPUParticles3D.new()
	ambiente.amount = 220 if fase==9 else 74
	ambiente.lifetime = 5.0
	ambiente.preprocess = 2.0
	ambiente.visibility_aabb = AABB(Vector3(-20,-10,-20),Vector3(40,24,40))
	var p := ParticleProcessMaterial.new()
	var sobe := fase in [2,4,6,10]
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(14,1.2,14)
	p.direction = Vector3(.38,1 if sobe else -1,.16)
	p.gravity = Vector3(.19, .25 if sobe else -.4, .07)
	p.initial_velocity_min = .6
	p.initial_velocity_max = 1.65
	p.spread = 24.0
	p.scale_min = .35
	p.scale_max = 1.15
	var malha := SphereMesh.new()
	malha.radius = .033 if fase==9 else .022
	malha.height = .072
	malha.radial_segments = 4
	malha.rings = 1
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(PALETAS[fase][2])
	mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
	mat.distance_fade_min_distance = .55
	mat.distance_fade_max_distance = 1.65
	malha.material = mat
	ambiente.draw_pass_1 = malha
	ambiente.process_material = p
	ambiente.position.y = 1.0 if sobe else 6.0
	ambiente.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ambiente)


func _process(delta: float) -> void:
	var parar := chefe.pausado or chefe.player.global_position.distance_squared_to(chefe.centro) > 2704.0
	if parar != repouso:
		repouso = parar
		ambiente.speed_scale = 0.0 if parar else 1.0
	if parar:
		return
	tempo += delta
	if fase == 5:
		piso.set_shader_parameter("tempo",tempo)
		var barco := chefe as ChefeBalsa
		barco.balsa.rotation.z = sin(tempo*1.9)*.033
		barco.balsa.rotation.x = sin(tempo*1.42)*.021
	if fase == 2:
		var trem := chefe as ChefeCaldeira
		var vel := trem._vel if trem.estado=="arrancada" else (-trem.VOLTA_VEL if trem.estado=="voltando" else 0.0)
		distancia += vel * delta * 2.7
		for i in bielas.size():
			var a := distancia+i*PI*.5
			bielas[i].position = Vector3(0,.13*cos(a),.13*sin(a))
	if chefe.estado in ["vencido","caindo"]:
		return
	var velocidade := .34 if fase==10 else 6.0
	if chefe.estado=="travado":
		velocidade *= .09
	for k in manivelas.size():
		manivelas[k].rotation.z += delta*velocidade*(1 if k%2==0 else -1)
	if relogio:
		var giro := tempo*.22
		relogio.rotation.z = giro
		var meio := Vector3(0,3.74,.72)
		relogio.position = meio-relogio.basis*meio
