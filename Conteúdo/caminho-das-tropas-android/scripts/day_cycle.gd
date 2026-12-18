class_name DayCycle
extends Node
## Ciclo do dia: move sol e lua (hemisfério sul, sol ao norte), ajusta cor
## e intensidade das luzes, neblina, luz ambiente e os parâmetros do céu.

const SECONDS_PER_HOUR := 62.5   # 1 hora do jogo = 62,5 s reais: dia + noite em 25 min (pedido do usuário)

var hour := 16.75
var running := true
var sun: DirectionalLight3D
var moon: DirectionalLight3D
var env: Environment
var sky_mat: ShaderMaterial
var night := 0.0       # 0..1
var rain := 0.0        # 0..1: céu fechado de chuva (Chuva)
var sun_dir := Vector3.UP
var moon_dir := Vector3.DOWN
## A paleta da fase (vem de `data/fases.json`): a névoa e o sol da era.
var paleta: Dictionary = PALETA_PADRAO.duplicate()
## A paleta de antes das fases (a do jogo antigo, quando o `fases.json` não existia).
const PALETA_PADRAO := {
	"neblina": Color(0.62, 0.7, 0.8),
	"neblina_noite": Color(0.035, 0.045, 0.08),
	"sol": Color(1.0, 0.95, 0.88),
	"neblina_densidade": 1.0,
}


func setup(p_sun: DirectionalLight3D, p_moon: DirectionalLight3D, p_env: Environment, p_sky: ShaderMaterial) -> void:
	sun = p_sun
	moon = p_moon
	env = p_env
	sky_mat = p_sky
	apply()


func _process(delta: float) -> void:
	if running:
		hour = fmod(hour + delta / SECONDS_PER_HOUR, 24.0)
	apply()


func clock_text() -> String:
	var h := int(hour)
	var m := int((hour - h) * 60.0)
	return "%02d:%02d" % [h, m]


func apply() -> void:
	var a := (hour - 6.0) / 12.0 * PI
	sun_dir = Vector3(cos(a), sin(a) * 0.9, -sin(a) * 0.42).normalized()
	moon_dir = Vector3(-sun_dir.x * 0.85, -sun_dir.y, -0.35 - sun_dir.z * 0.3).normalized()
	if moon_dir.y < 0.25 and sun_dir.y < 0.0:
		moon_dir.y = lerpf(moon_dir.y, 0.25, 0.6)
		moon_dir = moon_dir.normalized()

	var e := sun_dir.y
	var day_f := smoothstep(-0.02, 0.3, e)
	night = smoothstep(0.0, -0.2, e)
	var dusk := (1.0 - day_f) * (1.0 - night)

	_orient(sun, sun_dir)
	_orient(moon, moon_dir)

	var sun_energy := smoothstep(-0.03, 0.1, e) * lerpf(0.9, 1.5, day_f)
	sun_energy *= 1.0 - rain * 0.7
	sun.light_energy = sun_energy
	sun.light_color = Color(1.0, 0.5, 0.25).lerp(paleta["sol"] as Color, smoothstep(0.0, 0.4, e))
	sun.visible = sun_energy > 0.005
	# Contra o sol, a névoa volumétrica acendia inteira e a tela ficava quase branca ao virar o
	# mouse (reclamação do usuário, 04/12/2026): luz do sol na névoa mais fraca.
	sun.light_volumetric_fog_energy = lerpf(1.4, 0.4, day_f)

	var moon_energy := night * 0.32
	moon.light_energy = moon_energy
	moon.visible = moon_energy > 0.005 and not sun.visible

	if sky_mat:
		sky_mat.set_shader_parameter("sun_dir", sun_dir)
		sky_mat.set_shader_parameter("moon_dir", moon_dir)

	if env:
		var day_fog: Color = paleta["neblina"]
		var dusk_fog := Color(0.85, 0.5, 0.35)
		var night_fog: Color = paleta["neblina_noite"]
		var fog_col := dusk_fog.lerp(day_fog, day_f).lerp(night_fog, night)
		fog_col = fog_col.lerp(Color(0.45, 0.48, 0.5) * lerpf(1.0, 0.12, night), rain * 0.8)
		env.fog_light_color = fog_col
		var amanhecer := smoothstep(5.3, 6.7, hour) * (1.0 - smoothstep(7.0, 9.4, hour))
		env.fog_height = 3.0
		env.fog_height_density = 0.085 * amanhecer
		# A névoa da fase: o Peabiru é enevoado, o Guartelá é limpo.
		env.fog_density = (lerpf(0.0024, 0.0038, dusk + night * 0.6) + rain * 0.007) * float(paleta["neblina_densidade"])   # sem a volumétrica: um pouco mais densa
		env.volumetric_fog_density = lerpf(0.006, 0.018, dusk) + night * 0.006
		env.volumetric_fog_albedo = Color(0.78, 0.8, 0.85).lerp(Color(0.6, 0.65, 0.8), night)
		env.volumetric_fog_emission = Color(0.004, 0.006, 0.012) * night
		env.ambient_light_energy = (lerpf(0.35, 1.0, day_f) + night * 0.25) * (1.0 - rain * 0.25)
		# No OpenGL (Compatibility) a luz do ambiente vem de uma cor chapada, não
		# do céu: a mesma energia deixa a cena bem mais escura. Aqui a energia sobe
		# um pouco para a mata ficar com a claridade de dia.
		if Qualidade.compat():
			env.ambient_light_energy *= 1.9
		env.tonemap_exposure = lerpf(1.0, 1.35, night)


func _orient(light: DirectionalLight3D, to_light: Vector3) -> void:
	var fwd := -to_light
	var up := Vector3.UP if absf(fwd.y) < 0.98 else Vector3.FORWARD
	light.basis = Basis.looking_at(fwd, up)
