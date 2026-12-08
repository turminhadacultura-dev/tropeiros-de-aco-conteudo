class_name Qualidade
extends RefCounted
## Perfis de qualidade do jogo: "baixa", "media" e "alta".
##
## O perfil entra sozinho, sem o jogador precisar adivinhar nada:
##   - Se o Godot caiu para OpenGL (Compatibility), já entra no "baixa".
##   - Se o jogador escolheu um nível na pausa, esse nível manda.
##   - Se o PC não dá conta (o jogo engasga), o nível cai sozinho.
##
## Cada perfil é um dicionário de ajustes:
##   grama_raio/grama_espacamento -> campo de capim (menos instâncias = mais leve)
##   vegetacao                     -> densidade de árvores (1.0 = normal)
##   veg_perto/veg_far             -> onde a árvore vira a simplificada e onde some
##   sombra                        -> sol projeta sombra
##   ssao / glow                   -> oclusão de ambiente e brilho
##   escala                        -> resolução interna (1.0 = tamanho da janela)
##   agua_simples                  -> água sem textura de profundidade (OpenGL)

const BAIXA := "baixa"
const MEDIA := "media"
const ALTA := "alta"
const ORDEM := [BAIXA, MEDIA, ALTA]

const PERFIS := {
	BAIXA: {
		"grama_raio": 22.0,
		"grama_espacamento": 0.46,
		"vegetacao": 0.7,
		"veg_perto": 90.0,
		"veg_far": 500.0,
		"sombra": true,
		"ssao": false,
		"glow": 0.0,
		"escala": 0.72,
		"agua_simples": true,
		"msaa": 0,
		"ssaa": 0,
	},
	MEDIA: {
		"grama_raio": 28.0,
		"grama_espacamento": 0.42,
		"vegetacao": 0.85,
		"veg_perto": 150.0,
		"veg_far": 900.0,
		"sombra": true,
		"ssao": false,
		"glow": 0.4,
		"escala": 0.85,
		"agua_simples": false,
		"msaa": 0,
		"ssaa": 1,
	},
	ALTA: {
		"grama_raio": 36.0,
		"grama_espacamento": 0.38,
		"vegetacao": 1.0,
		"veg_perto": 230.0,
		"veg_far": 1200.0,
		"sombra": true,
		"ssao": true,
		"glow": 0.7,
		"escala": 1.0,
		"agua_simples": false,
		"msaa": 1,
		"ssaa": 1,
	},
}

## Abaixo deste número de quadros por segundo o jogo baixa a qualidade sozinho.
const FPS_MINIMO := 24.0
## Tempo olhando os quadros por segundo antes de mexer na qualidade (segundos).
const TEMPO_DE_TESTE := 10.0


## O perfil que o renderizador pede: OpenGL (Compatibility) não tem o que
## renderizar o jogo inteiro, então já entra no mais leve.
static func nivel_do_renderizador() -> String:
	match RenderingServer.get_current_rendering_method():
		"gl_compatibility":
			return BAIXA
		"mobile":
			return MEDIA
		_:
			return ALTA


static func normalizar(nome: String) -> String:
	var n := nome.strip_edges().to_lower()
	if PERFIS.has(n):
		return n
	return ALTA


static func perfil(nivel: String) -> Dictionary:
	return PERFIS[normalizar(nivel)]


## Um nível abaixo do dado (para quando o PC não dá conta).
static func abaixo(nivel: String) -> String:
	var i := ORDEM.find(normalizar(nivel))
	return ORDEM[maxi(i - 1, 0)]


## Ajusta o ambiente (Environment), o sol e a resolução da janela.
static func aplicar_no_cena(nivel: String, env: Environment, sol: DirectionalLight3D, vista: Viewport) -> void:
	var p := perfil(nivel)
	if env:
		env.ssao_enabled = bool(p["ssao"])
		env.glow_enabled = float(p["glow"]) > 0.0
		if float(p["glow"]) > 0.0:
			env.glow_intensity = float(p["glow"])
		env.adjustment_enabled = true
		# A névoa volumétrica, a oclusão de ambiente e o brilho da tela não
		# existem no renderizador Compatibility (OpenGL); pedir eles lá só gasta
		# tempo (e o Godot avisa no console).
		if compat():
			env.volumetric_fog_enabled = false
			env.ssao_enabled = false
			env.glow_enabled = false
		# No OpenGL o ambiente do céu não ilumina a cena como no Forward+:
		# sem essa cor por cima, tudo que está na sombra fica preto.
		if compat():
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			env.ambient_light_sky_contribution = 0.0
			env.ambient_light_color = Color(0.42, 0.48, 0.58)
		else:
			env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
			env.ambient_light_sky_contribution = 1.0
	if sol:
		sol.shadow_enabled = bool(p["sombra"])
		if bool(p["sombra"]):
			sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sol.directional_shadow_max_distance = 140.0
		# No OpenGL o mapa de sombra direcional é pequeno e a mata faz uma sombra
		# enorme e chapada no chão (fica metade da tela escura). Para o PC
		# básico é melhor a cena sem sombra do que a cena com sombra errada —
		# e ainda economiza bastante tempo de GPU.
		if compat():
			sol.shadow_enabled = false
	if vista:
		# O antisserrilhamento (MSAA) e o FXAA custam GPU; o perfil leve não usa.
		# O OpenGL não aceita FXAA (o Godot avisa no console), então lá é sempre
		# desligado.
		vista.msaa_3d = Viewport.MSAA_2X if int(p["msaa"]) > 0 else Viewport.MSAA_DISABLED
		vista.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if int(p["ssaa"]) > 0 else Viewport.SCREEN_SPACE_AA_DISABLED
		if compat():
			vista.msaa_3d = Viewport.MSAA_DISABLED
			vista.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
		vista.scaling_3d_scale = float(p["escala"])


## O jogo está rodando no renderizador Compatibility (OpenGL 3.3)?
static func compat() -> bool:
	return RenderingServer.get_current_rendering_method() == "gl_compatibility"
