class_name Fenda
extends Node3D
## A fenda oculta (Documento do Jogo §6, Etapa 17): o rasgo no tempo que o
## Corvo deixa para trás. Em 5 fases ela fica escondida em 1 de 3 lugares
## possíveis, e só se deixa ver de perto. Os 3 lugares mostram, de longe (60 m ou
## mais), vaga-lumes voando de ré (`sinal_de_longe`); só onde está a fenda há o
## tique-taque abafado e as faíscas azuladas, ao chegar perto.
##
## Este arquivo também escolhe os 3 esconderijos (pela semente da fase, para o
## lugar ser sempre o mesmo entre partidas) e monta as peças de cada um.

const DADOS := "res://data/fendas.json"

## A que distância cada pista começa a aparecer (em metros).
const OUVE_DE := 45.0     ## o tique-taque
const FAISCA_DE := 30.0   ## as faíscas e os vaga-lumes
const VE_DE := 16.0       ## o rasgo em si
const ALCANCE := 3.2      ## o [E] para atravessar

## Os esconderijos: longe da trilha (mas não demais) e longe das tocas e pousos.
const LADO_MIN := 20.0
const LADO_MAX := 32.0
const LONGE_DE := 45.0
const CLAREIRA := 6.0

static var _cache := {}

var _rasgo: MeshInstance3D
var _rasgo_modelo: Node3D   ## o rasgo feito no Blender (objetos/fenda_rasgo), se existir
var _rasgo_mats: Array[StandardMaterial3D] = []
var _rasgo_mat: ShaderMaterial
var _faiscas: GPUParticles3D
var _som: AudioStreamPlayer3D
var _forca := 0.0
var _t := 0.0


# ---------------------------------------------------------------- dados

## Os dados da fenda da fase (vazio se a fase não tem fenda).
static func dados(fase_id: int) -> Dictionary:
	if _cache.is_empty():
		var f := FileAccess.open(DADOS, FileAccess.READ)
		if f:
			var p: Variant = JSON.parse_string(f.get_as_text())
			if p is Dictionary:
				_cache = p as Dictionary
	return _cache.get(str(fase_id), {}) as Dictionary


## A fenda desta fase já pode aparecer? (tem dados e o enigma está feito)
static func existe(fase_id: int) -> bool:
	var d := dados(fase_id)
	return not d.is_empty() and bool(d.get("pronto", false)) and Dimensao.tem_enigma(str(d.get("enigma", "")))


# ---------------------------------------------------------------- lugares

## Os 3 esconderijos possíveis da fase: [{"pos", "rumo", "tipo"}], e qual
## deles guarda a fenda ("tem_fenda"). Abre uma clareirinha em cada um (o
## mundo ainda não tem mata: a vegetação respeita as clareiras).
static func lugares(world: WorldGen, semente: int, fase_id: int) -> Array:
	var out: Array = []
	if not existe(fase_id):
		return out
	var tipos := dados(fase_id).get("esconderijos", []) as Array
	if tipos.size() < 3 or world.trail.size() < 10:
		return out
	var rng := RandomNumberGenerator.new()
	rng.seed = semente * 31 + 1717
	var evitar: Array[Vector3] = []
	for p in world.site_points:
		evitar.append(p)
	for p in world.pouso_points:
		evitar.append(p)
	evitar.append(world.trail[0])
	var fracs := [0.22, 0.5, 0.78]
	for k in 3:
		var achou := false
		for tentativa in 80:
			var t := clampf(float(fracs[k]) + rng.randf_range(-0.1, 0.1), 0.05, 0.95)
			var idx := clampi(int(t * float(world.trail.size() - 1)), 1, world.trail.size() - 2)
			var dir := world.trail_direction(idx)
			var lado := Vector3(-dir.z, 0.0, dir.x)
			var sinal := 1.0 if rng.randf() < 0.5 else -1.0
			var p := world.trail[idx] + lado * sinal * rng.randf_range(LADO_MIN, LADO_MAX)
			p.y = world.height_at(p.x, p.z)
			if not _lugar_bom(world, p, evitar):
				continue
			# O esconderijo olha para a trilha (quem chega vem de lá).
			var rumo := world.trail[idx] - p
			rumo.y = 0.0
			out.append({"pos": p, "rumo": rumo.normalized(), "tipo": str(tipos[k]), "tem_fenda": false})
			evitar.append(p)
			world._stamp_clearing(p, CLAREIRA)
			achou = true
			break
		if not achou:
			push_warning("Fenda: não achei lugar para o esconderijo %d da fase %d" % [k, fase_id])
	if out.size() > 0:
		var escolhido := rng.randi_range(0, out.size() - 1)
		(out[escolhido] as Dictionary)["tem_fenda"] = true
	return out


static func _lugar_bom(world: WorldGen, p: Vector3, evitar: Array[Vector3]) -> bool:
	if p.y < world.water_level + 0.8:
		return false
	# O chão em volta também tem de ser seco e pouco inclinado.
	for d in [Vector3(4, 0, 0), Vector3(-4, 0, 0), Vector3(0, 0, 4), Vector3(0, 0, -4)]:
		var q: Vector3 = p + d
		var h := world.height_at(q.x, q.z)
		if h < world.water_level + 0.6 or absf(h - p.y) > 1.6:
			return false
	if absf(p.z - world.stream_z) < 30.0:
		return false   # o riacho e o vau
	if world.trail_dist_at(p.x, p.z) < LADO_MIN * 0.8:
		return false   # a trilha faz curva e passa perto
	if world.path_dist_at(p.x, p.z) < 10.0:
		return false   # em cima da picada de uma toca
	for e in evitar:
		if Vector2(p.x - e.x, p.z - e.z).length() < LONGE_DE:
			return false
	return true


# ---------------------------------------------------------------- a fenda

func _ready() -> void:
	# O rasgo: uma fenda vertical que se vira sempre para quem olha, com a
	# borda dourada e o miolo azul, mexendo como água.
	_rasgo_mat = ShaderMaterial.new()
	_rasgo_mat.shader = _shader_rasgo()
	var q := QuadMesh.new()
	q.size = Vector2(1.4, 2.4)
	_rasgo = MeshInstance3D.new()
	_rasgo.mesh = q
	_rasgo.material_override = _rasgo_mat
	_rasgo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rasgo.position = Vector3(0, 1.25, 0)
	add_child(_rasgo)
	_montar_rasgo_modelado()
	_faiscas = _particulas(Color(0.45, 0.7, 1.0), 0.035, 14, 1.6, false)
	_faiscas.position = Vector3(0, 1.2, 0)
	add_child(_faiscas)
	# Os vaga-lumes de ré não são mais da fenda: ficam nos 3 esconderijos (sinal_de_longe),
	# visíveis de longe, para o jogador não saber qual deles guarda a fenda.
	_som = AudioStreamPlayer3D.new()
	_som.bus = "Efeitos"
	_som.stream = som_tique_taque()
	_som.unit_size = 6.0
	_som.max_distance = OUVE_DE
	_som.volume_db = -4.0
	add_child(_som)
	if not Engine.is_editor_hint() and DisplayServer.get_name() != "headless":
		_som.play()
	_aplicar(0.0)


func _process(delta: float) -> void:
	_t += delta
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var d := cam.global_position.distance_to(global_position + Vector3(0, 1.2, 0))
	# Quanto mais perto, mais forte: o rasgo só aparece de perto.
	var alvo := 1.0 - smoothstep(VE_DE * 0.45, VE_DE, d)
	_forca = move_toward(_forca, alvo, delta * 1.5)
	_aplicar(d)


func _aplicar(d: float) -> void:
	_rasgo_mat.set_shader_parameter("forca", _forca)
	_rasgo.visible = _forca > 0.01 and _rasgo_modelo == null
	if _rasgo_modelo != null:
		_aplicar_rasgo_modelado()
	var perto := d < FAISCA_DE
	_faiscas.emitting = perto


## O rasgo do Blender (zigue-zague azul com o contorno claro) no lugar do quadro com shader.
## Fica em pé, vira sempre para quem olha (só em Y), abre e fecha com a `forca` e respira.
func _montar_rasgo_modelado() -> void:
	var m := Modelos.criar_sem_giro("objetos/fenda_rasgo")
	if m == null:
		return
	_rasgo_modelo = m
	_rasgo_modelo.name = "RasgoModelo"
	add_child(_rasgo_modelo)
	for mi: Node in _rasgo_modelo.find_children("*", "MeshInstance3D", true, false):
		var inst := mi as MeshInstance3D
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for k in inst.mesh.get_surface_count():
			var base := inst.mesh.surface_get_material(k) as StandardMaterial3D
			var mat := (base.duplicate() as StandardMaterial3D) if base != null else StandardMaterial3D.new()
			# Brilha à noite: sem luz própria do mundo, e some devagar com a distância.
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			inst.set_surface_override_material(k, mat)
			_rasgo_mats.append(mat)
	_rasgo_modelo.visible = false


func _aplicar_rasgo_modelado() -> void:
	_rasgo_modelo.visible = _forca > 0.01
	if not _rasgo_modelo.visible:
		return
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var para := cam.global_position - global_position
		_rasgo_modelo.rotation.y = atan2(para.x, para.z)
	var respira := 1.0 + 0.035 * sin(_t * 2.4)
	_rasgo_modelo.scale = Vector3(respira, 0.4 + 0.6 * _forca, respira)
	for mat in _rasgo_mats:
		mat.albedo_color.a = _forca


## O jogador está perto e olhando para a fenda? (o [E] atravessa)
func ao_alcance(cam: Vector3, fwd: Vector3) -> bool:
	var c := global_position + Vector3(0, 1.2, 0)
	return cam.distance_to(c) < ALCANCE and (c - cam).normalized().dot(fwd) > 0.55


static func _particulas(cor: Color, tam: float, n: int, vida: float, de_re: bool) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = n
	p.lifetime = vida
	p.visibility_aabb = AABB(Vector3(-4, -2, -4), Vector3(8, 5, 8))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 2.2 if de_re else 0.7
	pm.gravity = Vector3.ZERO
	if de_re:
		# Puxados para o centro: voam para dentro, de costas para o mundo.
		pm.radial_accel_min = -0.9
		pm.radial_accel_max = -0.5
		pm.tangential_accel_min = -0.4
		pm.tangential_accel_max = -0.2
	else:
		pm.direction = Vector3(0, 1, 0)
		pm.spread = 180.0
		pm.initial_velocity_min = 0.2
		pm.initial_velocity_max = 0.6
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	var cores := Gradient.new()
	cores.set_color(0, Color(cor.r, cor.g, cor.b, 0.0))
	cores.add_point(0.2, cor)
	cores.add_point(0.8, cor)
	cores.set_color(cores.get_point_count() - 1, Color(cor.r, cor.g, cor.b, 0.0))
	var gt := GradientTexture1D.new()
	gt.gradient = cores
	pm.color_ramp = gt
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(tam, tam)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_color = Color(1, 1, 1)
	quad.material = m
	p.draw_pass_1 = quad
	return p


## Os vaga-lumes voando de ré, vistos de longe (decisão de 17/12/2026): um em cada um dos 3
## esconderijos, tenha ou não a fenda. Puxados para o centro, com bolinhas grandes e macias para
## aparecerem a 60 m ou mais. Apague com `apagar_sinal` quando a fenda for resolvida.
static func sinal_de_longe() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = "SinalDeLonge"
	p.amount = 18
	p.lifetime = 3.5
	p.visibility_aabb = AABB(Vector3(-5, -2, -5), Vector3(10, 7, 10))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 2.4
	pm.gravity = Vector3.ZERO
	pm.radial_accel_min = -0.9
	pm.radial_accel_max = -0.5
	pm.tangential_accel_min = -0.4
	pm.tangential_accel_max = -0.2
	pm.scale_min = 0.7
	pm.scale_max = 1.3
	var cor := Color(0.95, 1.0, 0.45)
	var cores := Gradient.new()
	cores.set_color(0, Color(cor.r, cor.g, cor.b, 0.0))
	cores.add_point(0.2, cor)
	cores.add_point(0.8, cor)
	cores.set_color(cores.get_point_count() - 1, Color(cor.r, cor.g, cor.b, 0.0))
	var gt := GradientTexture1D.new()
	gt.gradient = cores
	pm.color_ramp = gt
	p.process_material = pm
	# Bolinha macia (radial), não um quadrado: precisa ser grande para aparecer de longe.
	var halo := Gradient.new()
	halo.set_color(0, Color(1, 1, 1, 1))
	halo.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = halo
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64
	var quad := QuadMesh.new()
	quad.size = Vector2(0.4, 0.4)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_texture = tex
	m.no_depth_test = false
	quad.material = m
	p.draw_pass_1 = quad
	return p


## Os vaga-lumes se apagam (a fenda foi costurada): param de nascer e o nó some quando o último morre.
static func apagar_sinal(p: GPUParticles3D) -> void:
	if p == null or not is_instance_valid(p):
		return
	p.emitting = false
	p.get_tree().create_timer(p.lifetime + 0.5).timeout.connect(p.queue_free)


static func _shader_rasgo() -> Shader:
	var s := Shader.new()
	s.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform float forca = 0.0;

void vertex() {
	// Vira para quem olha, mas fica em pé (billboard só no eixo Y).
	vec3 para = normalize(vec3(INV_VIEW_MATRIX[3].x - MODEL_MATRIX[3].x, 0.0, INV_VIEW_MATRIX[3].z - MODEL_MATRIX[3].z));
	vec3 lado = normalize(cross(vec3(0.0, 1.0, 0.0), para));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(lado, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(para, 0.0), MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	// A fenda é uma lente estreita, que tremula e respira.
	float onda = sin(p.y * 9.0 + TIME * 3.1) * 0.06 + sin(p.y * 23.0 - TIME * 5.3) * 0.025;
	float largura = 0.5 * (1.0 - p.y * p.y) * (0.85 + 0.15 * sin(TIME * 1.7));
	float d = abs(p.x - onda) / max(largura, 0.001);
	float miolo = 1.0 - smoothstep(0.0, 0.55, d);
	float borda = (1.0 - smoothstep(0.7, 1.0, d)) * smoothstep(0.35, 0.8, d);
	float halo = (1.0 - smoothstep(0.9, 2.6, d)) * 0.25;
	vec3 azul = vec3(0.3, 0.55, 1.0);
	vec3 ouro = vec3(1.0, 0.78, 0.36);
	// O miolo é azul fundo (o outro lado), não branco: o blend_add estoura fácil.
	vec3 cor = azul * miolo * 0.9 + ouro * borda * 1.3 + ouro * halo * 0.8;
	float pontas = 1.0 - smoothstep(0.75, 1.0, abs(p.y));
	ALBEDO = cor * pontas * forca;
	ALPHA = clamp((miolo + borda + halo) * pontas * forca, 0.0, 1.0);
}
"""
	return s


## O tique-taque abafado de um relógio que não está ali: dois toques por
## segundo, o segundo mais grave, com um eco curto.
static func som_tique_taque() -> AudioStreamWAV:
	var rate := int(Ambience.RATE)
	var n := rate   # 1 s, em laço
	var s := PackedFloat32Array()
	s.resize(n)
	for toque in 2:
		var ini := toque * rate / 2
		var freq := 2300.0 if toque == 0 else 1700.0
		for k in int(rate * 0.035):
			var t := float(k) / rate
			var env := exp(-t * 140.0)
			var v := sin(TAU * freq * t) * 0.6 + sin(TAU * freq * 0.5 * t) * 0.4
			s[ini + k] += v * env * 0.5
			# eco abafado, 60 ms depois
			var e := ini + k + int(rate * 0.06)
			if e < n:
				s[e] += v * env * 0.12
	# abafa: um filtro passa-baixa simples (o som vem de "dentro" de algo)
	var y := 0.0
	for k in n:
		y += (s[k] - y) * 0.25
		s[k] = y
	return Ambience._wav(s, true)


# ---------------------------------------------------------------- esconderijos

## A peça de cenário de um esconderijo. Se houver modelo do Blender em
## art/modelos/objetos/<tipo>, ele vale; senão, a peça feita por código; e
## para tipos ainda sem peça (as fases que ainda vão nascer), o Props.
static func esconderijo(tipo: String) -> Node3D:
	# A fogueira apagada do Blender (Fenda-Fogueira-Apagada.blend) traz as moitas, as pedras e o
	# capim em volta; fica SEM o giro, com a frente (a fogueira) virada para a trilha.
	var m := Modelos.criar_sem_giro("objetos/" + tipo)
	if m != null:
		var raiz := Node3D.new()
		raiz.name = tipo
		raiz.add_child(m)
		return raiz
	match tipo:
		"fogueira_apagada": return _fogueira_apagada()
		"carroca_quebrada": return _carroca_quebrada()
		"cocho_de_sal": return _cocho_de_sal()
	return Props.make(tipo)


## Fogueira apagada no capão de mato: pedras em roda, cinza e tições.
static func _fogueira_apagada() -> Node3D:
	var b := MeshBuf.new()
	var pedra := Color(0.44, 0.42, 0.39)
	for k in 9:
		var a := TAU * k / 9.0
		Props.ell(b, Vector3(cos(a) * 0.62, 0.08, sin(a) * 0.62), Vector3(0.15, 0.1, 0.12), pedra.darkened(0.08 * (k % 3)), Basis(Vector3.UP, a))
	Props.ell(b, Vector3(0, 0.02, 0), Vector3(0.5, 0.04, 0.5), Color(0.33, 0.31, 0.3))
	var ticao := Color(0.12, 0.1, 0.09)
	for k in 4:
		var a := k * 1.7
		var dir := Vector3(cos(a), 0, sin(a))
		var pts := PackedVector3Array([dir * 0.05 + Vector3(0, 0.08, 0), dir * 0.5 + Vector3(0, 0.05, 0)])
		Props.tube(b, pts, 0.04, ticao, 6)
	# o tronco de sentar, caído ao lado
	Props.tube(b, PackedVector3Array([Vector3(-0.9, 0.16, 0.9), Vector3(0.6, 0.16, 1.25)]), 0.16, Color(0.35, 0.25, 0.16), 8)
	return Props._node(b)


## Carroça quebrada na picada: o leito torto, uma roda caída e o varal no chão.
static func _carroca_quebrada() -> Node3D:
	var b := MeshBuf.new()
	var madeira := Color(0.42, 0.31, 0.2)
	var velha := madeira.darkened(0.25)
	var leito := Basis(Vector3.FORWARD, 0.22)   # tombada para o lado da roda que caiu
	Props.box(b, Vector3(0, 0.55, 0), Vector3(0.75, 0.05, 1.3), madeira, leito)
	for sx in [-1.0, 1.0]:
		Props.box(b, Vector3(sx * 0.72, 0.78 + sx * 0.16, 0), Vector3(0.04, 0.2, 1.3), velha, leito)
	Props.box(b, Vector3(0, 0.75, 1.28), Vector3(0.72, 0.2, 0.04), velha, leito)
	# a roda que ficou (de pé) e a que caiu (deitada no chão)
	_roda(b, Vector3(0.82, 0.55, -0.6), Basis(Vector3.FORWARD, PI * 0.5), madeira)
	_roda(b, Vector3(-1.55, 0.06, 0.4), Basis(), velha)
	# o eixo no chão e o varal largado para a frente
	Props.tube(b, PackedVector3Array([Vector3(-0.8, 0.12, -0.6), Vector3(0.8, 0.5, -0.6)]), 0.05, velha, 6)
	for sx in [-0.35, 0.35]:
		Props.tube(b, PackedVector3Array([Vector3(sx, 0.45, -1.3), Vector3(sx * 1.4, 0.05, -3.0)]), 0.045, madeira, 6)
	return Props._node(b)


static func _roda(b: MeshBuf, c: Vector3, base: Basis, cor: Color) -> void:
	var aro := PackedVector3Array()
	for k in 25:
		var a := TAU * k / 24.0
		aro.append(c + base * Vector3(cos(a) * 0.5, 0.0, sin(a) * 0.5))
	Props.tube(b, aro, 0.045, cor, 6)
	for k in 6:
		var a := TAU * k / 6.0
		Props.tube(b, PackedVector3Array([c, c + base * Vector3(cos(a) * 0.48, 0.0, sin(a) * 0.48)]), 0.025, cor, 4)
	Props.ell(b, c, Vector3(0.1, 0.1, 0.1), cor.darkened(0.2))


## Cocho de sal abandonado: o tronco escavado onde o gado lambia o sal, sobre
## dois pés, com o sal velho empedrado no fundo.
static func _cocho_de_sal() -> Node3D:
	var b := MeshBuf.new()
	var madeira := Color(0.38, 0.28, 0.18)
	for sz in [-0.8, 0.8]:
		Props.box(b, Vector3(0, 0.15, sz), Vector3(0.32, 0.15, 0.06), madeira.darkened(0.2))
	Props.box(b, Vector3(0, 0.34, 0), Vector3(0.3, 0.04, 1.05), madeira)
	for sx in [-1.0, 1.0]:
		Props.box(b, Vector3(sx * 0.28, 0.46, 0), Vector3(0.04, 0.12, 1.05), madeira, Basis(Vector3.FORWARD, sx * 0.25))
	for sz in [-1.0, 1.0]:
		Props.box(b, Vector3(0, 0.46, sz * 1.02), Vector3(0.28, 0.12, 0.04), madeira.darkened(0.1))
	Props.ell(b, Vector3(0, 0.4, 0.2), Vector3(0.2, 0.05, 0.5), Color(0.86, 0.84, 0.78))
	# o capim alto em volta (ninguém usa o cocho faz tempo)
	for k in 14:
		var a := k * 0.45
		var p := Vector3(cos(a) * 0.5, 0.0, sin(a) * 1.15)
		Props.tube(b, PackedVector3Array([p, p + Vector3(0.06, 0.22, 0.02), p + Vector3(0.14, 0.34, 0.04)]), 0.012, Color(0.36, 0.46, 0.2), 3)
	return Props._node(b)
