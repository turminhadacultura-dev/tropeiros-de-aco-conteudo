// Água dos lagos na versão leve (OpenGL / Compatibility).
// A versão completa (water.gdshader) lê a textura de profundidade da tela para
// escurecer o fundo e fazer espuma na margem. O renderizador Compatibility
// (OpenGL 3.3) não tem essa textura, então aqui a cor vem só das ondas:
// mais clara perto da margem é resolvido pela névoa e pela luz do sol.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D normal_a : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D normal_b : hint_normal, repeat_enable, filter_linear_mipmap;
uniform vec3 shallow : source_color = vec3(0.16, 0.24, 0.22);
uniform vec3 deep : source_color = vec3(0.05, 0.10, 0.11);

varying vec3 wpos;
uniform bool iapo = false;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv1 = wpos.xz * 0.06 + vec2(TIME * 0.012, TIME * 0.007);
	vec2 uv2 = wpos.xz * 0.11 + vec2(-TIME * 0.009, TIME * 0.013);
	NORMAL_MAP = normalize(mix(texture(normal_a, uv1).rgb, texture(normal_b, uv2).rgb, 0.5));
	NORMAL_MAP_DEPTH = 0.6;

	// Ondulação larga: onde a água "brilha" mais, ela fica mais escura.
	float wave = sin(wpos.x * 0.35 + wpos.z * 0.22 + TIME * 0.7) * 0.5 + 0.5;
	vec3 col = mix(shallow, deep, wave * 0.7);
	if (iapo) {
		vec3 corrente = texture(normal_a, uv2 + vec2(0.0, TIME * 0.12)).rgb;
		float crista = smoothstep(0.60, 0.77, corrente.g + NORMAL_MAP.r * 0.18);
		col = mix(col, vec3(0.68, 0.82, 0.79), crista * 0.78);
		NORMAL_MAP_DEPTH = 1.15;
	}
	ALBEDO = col;
	ALPHA = 0.86;
	ROUGHNESS = 0.10;
	METALLIC = 0.0;
	SPECULAR = 0.55;
}
