// Terreno dos Campos Gerais: capim dourado, chão de mata, terra vermelha da trilha e rocha nas encostas.
// COLOR.r = trilha, COLOR.g = clareira, COLOR.b = mata.
shader_type spatial;
render_mode diffuse_burley;

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float water_level = 0.0;
// 1 = a trilha e de grama pisada (o Peabiru), e nao terra batida.
uniform float trilha_grama = 0.0;

varying vec3 wpos;
varying vec3 wnorm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float n1 = texture(noise_tex, wpos.xz * 0.004).r;
	float n2 = texture(noise_tex, wpos.xz * 0.045).r;
	float n3 = texture(noise_tex, wpos.xz * 0.37).r;
	float n4 = texture(noise_tex, wpos.xz * 1.9).r;

	vec3 grass_green = vec3(0.060, 0.095, 0.022);
	vec3 grass_gold = vec3(0.20, 0.165, 0.055);
	vec3 forest_floor = vec3(0.045, 0.032, 0.018);
	vec3 needles = vec3(0.10, 0.05, 0.022);
	vec3 dirt = vec3(0.15, 0.068, 0.036);
	vec3 rock = vec3(0.17, 0.16, 0.145);
	vec3 mud = vec3(0.045, 0.036, 0.026);

	vec3 grass = mix(grass_green, grass_gold, smoothstep(0.3, 0.75, n1 + (n2 - 0.5) * 0.35));
	grass *= 0.8 + 0.4 * n3;
	vec3 floor_col = mix(forest_floor, needles, smoothstep(0.4, 0.7, n3)) * (0.85 + 0.3 * n4);
	vec3 col = mix(grass, floor_col, smoothstep(0.15, 0.7, COLOR.b));

	// Clareira: capim pisado, mais seco.
	col = mix(col, mix(grass_gold * 0.8, dirt * 0.9, n3 * 0.6), COLOR.g * 0.55);

	float slope = 1.0 - wnorm.y;
	col = mix(col, rock * (0.75 + 0.5 * n2) * (0.85 + 0.3 * n4), smoothstep(0.22, 0.4, slope + (n3 - 0.5) * 0.12));

	float trail = smoothstep(0.25, 0.75, COLOR.r + (n2 - 0.5) * 0.45 + (n4 - 0.5) * 0.2);
	vec3 trail_col = dirt * (0.75 + 0.35 * n3) * (0.9 + 0.2 * n4);
	// A trilha de grama pisada: o capim do caminho, pisado e mais seco.
	trail_col = mix(trail_col, grass_gold * 0.72 * (0.85 + 0.3 * n3) * (0.9 + 0.2 * n4), trilha_grama);
	col = mix(col, trail_col, trail);

	// Margens dos lagos: lama escura e úmida.
	float shore = 1.0 - smoothstep(water_level - 0.2, water_level + 0.6, wpos.y);
	col = mix(col, mud, shore * 0.85);

	ALBEDO = col;
	ROUGHNESS = mix(0.95, 0.35, shore);
	SPECULAR = 0.3;
}
