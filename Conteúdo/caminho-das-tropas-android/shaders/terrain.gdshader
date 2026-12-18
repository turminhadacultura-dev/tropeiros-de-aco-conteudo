// Terreno dos Campos Gerais: capim dourado, chão de mata, terra vermelha da trilha e rocha nas encostas.
// COLOR.r = trilha, COLOR.g = clareira, COLOR.b = mata.
shader_type spatial;
render_mode diffuse_burley;

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float water_level = 0.0;
// 1 = a trilha e de grama pisada (o Peabiru), e nao terra batida.
uniform float trilha_grama = 0.0;
uniform int era = 1;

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
	if (era == 1) {
		grass_gold = vec3(0.31, 0.205, 0.056);
	} else if (era == 2) {
		dirt = vec3(0.205, 0.055, 0.021);
		needles *= 0.58;
	} else if (era == 3) {
		grass_gold = vec3(0.075, 0.125, 0.032);
		needles = vec3(0.036, 0.065, 0.016);
	} else if (era == 4) {
		rock = vec3(0.24, 0.13, 0.35);
		dirt = vec3(0.135, 0.075, 0.155);
	} else if (era == 5) {
		dirt = vec3(0.085, 0.046, 0.025);
	} else if (era == 6) {
		rock = vec3(0.125, 0.126, 0.095);
		dirt = vec3(0.122, 0.095, 0.063);
	} else if (era == 7) {
		rock = vec3(0.43, 0.156, 0.058);
		dirt = vec3(0.29, 0.104, 0.036);
	} else if (era == 8) {
		dirt = vec3(0.24, 0.152, 0.094);
	} else if (era == 10) {
		rock = vec3(0.073, 0.064, 0.105);
		dirt = vec3(0.087, 0.061, 0.055);
	}

	vec3 grass = mix(grass_green, grass_gold, smoothstep(0.3, 0.75, n1 + (n2 - 0.5) * 0.35));
	grass *= 0.8 + 0.4 * n3;
	vec3 floor_col = mix(forest_floor, needles, smoothstep(0.4, 0.7, n3)) * (0.85 + 0.3 * n4);
	vec3 col = mix(grass, floor_col, smoothstep(0.15, 0.7, COLOR.b));
	col = mix(col, dirt * (0.66 + n3 * 0.4), (1.0 - smoothstep(0.24, 0.42, n2)) * (1.0 - COLOR.b));

	// Clareira: capim pisado, mais seco.
	col = mix(col, mix(grass_gold * 0.8, dirt * 0.9, n3 * 0.6), COLOR.g * 0.55);

	float slope = 1.0 - wnorm.y;
	col = mix(col, rock * (0.75 + 0.5 * n2) * (0.85 + 0.3 * n4), smoothstep(0.22, 0.4, slope + (n3 - 0.5) * 0.12));

	float trail = smoothstep(0.25, 0.75, COLOR.r + (n2 - 0.5) * 0.45 + (n4 - 0.5) * 0.2);
	vec3 trail_col = dirt * (0.75 + 0.35 * n3) * (0.9 + 0.2 * n4);
	// A trilha de grama pisada: o capim do caminho, pisado e mais seco.
	trail_col = mix(trail_col, grass_gold * 0.72 * (0.85 + 0.3 * n3) * (0.9 + 0.2 * n4), trilha_grama);
	col = mix(col, trail_col, trail);
	if (era == 9) {
		float frost = smoothstep(0.15, 0.6, n2 + 0.25 * n3 - 0.26 * trail);
		col = mix(col, vec3(0.48, 0.61, 0.73) * (0.7 + 0.5 * n3), frost * 0.88);
	}

	// A distância lateral vem da curva da estrada. O desgaste interrompe os sulcos.
	float perto = 1.0 - smoothstep(10.0, 32.0, distance(CAMERA_POSITION_WORLD, wpos));
	if (trail > 0.0 && perto > 0.0 && era != 3) {
		float x = UV.x + 0.16 * sin(wpos.z * 0.51) + (n3 - 0.5) * 0.09;
		float sulco = abs(abs(x) - 0.77);
		float roda = (1.0 - smoothstep(0.035, 0.112, sulco)) * smoothstep(0.28, 0.62, n2);
		float passo = wpos.z * 1.48 + 0.22 * sin(wpos.z * 1.6);
		float lado = mod(floor(passo), 2.0) * 2.0 - 1.0;
		vec2 casco = vec2(x - lado * 0.17, (fract(passo) - 0.5) * 0.61);
		float marca = (1.0 - smoothstep(0.012, 0.031, abs(length(casco) - 0.078))) * step(-0.04, casco.y);
		col *= 1.0 - trail * perto * (0.37 * roda + 0.57 * marca * smoothstep(0.26, 0.63, n3));
	}

	// Margens dos lagos: lama escura e úmida.
	float shore = 1.0 - smoothstep(water_level - 0.2, water_level + 0.6, wpos.y);
	col = mix(col, mud, shore * 0.85);
	if (era == 5) {
		shore = max(shore, 1.0 - smoothstep(0.1, 1.8, wpos.y - water_level));
		col *= 1.0 - 0.36 * shore;
	}

	if (era == 10 || era == 7 || era == 4) {
		vec3 peso = pow(abs(wnorm), vec3(4.0));
		peso /= max(dot(peso, vec3(1.0)), 0.001);
		float veio = dot(peso, vec3(texture(noise_tex, wpos.zy * 0.19).r, n3, texture(noise_tex, wpos.xy * 0.19).r));
		float camada = sin(wpos.y * 2.7 + veio * 4.0 + n1 * 9.0);
		col = mix(col, rock * (0.57 + veio + 0.16 * camada), 1.0 - smoothstep(0.35, 0.76, wnorm.y));
	}
	if (era != 1 && COLOR.g > 0.05 && COLOR.g < 0.51) {
		col = mix(col, dirt * (0.85 + n3 * 0.3), COLOR.g);
	}
	if (era == 8 && COLOR.g > 0.08) {
		col = mix(dirt, vec3(0.24,0.19,0.14), n3);
	}
	if (era == 8 && (trail > 0.2 || COLOR.g > 0.29)) {
		vec2 rua = wpos.xz * vec2(2.2, 3.5);
		rua.x += mod(floor(rua.y), 2.0) * 0.5;
		vec2 canto = abs(fract(rua) - 0.5);
		col = vec3(0.19,0.17,0.15) * (0.7 + n3 * 0.5) * (1.0 - 0.55 * smoothstep(0.39, 0.49, max(canto.x, canto.y)));
	}
	ALBEDO = col;
	ROUGHNESS = mix(0.95, 0.35, shore);
	if (era == 9 && wpos.y < water_level + 0.32) {
		float rachadura = 1.0 - smoothstep(0.003, 0.018, abs(n2 + n3 * 0.17 - 0.55));
		ALBEDO = mix(vec3(0.21, 0.39, 0.48), vec3(0.7,0.86,0.95), n3 * 0.35 + rachadura * 0.55);
		ROUGHNESS = 0.12;
	}
	if (era == 4) {
		ROUGHNESS = mix(0.68, 0.12, n2);
		EMISSION = vec3(0.09, 0.028, 0.19) * smoothstep(0.64, 0.83, n3) * (1.0 - trail);
	}
	if (era == 10) {
		float pulso = sin(length(wpos.xz) * 0.46 - TIME * 1.8 + n2);
		EMISSION = vec3(0.045, 0.022, 0.095) * smoothstep(0.92, 1.0, pulso) * n3;
	}
	SPECULAR = 0.3;
}
