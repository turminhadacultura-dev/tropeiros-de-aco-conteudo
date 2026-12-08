// Céu dinâmico: gradiente que depende do sol, pôr do sol em laranja e violeta,
// nuvens com ruído, estrelas cintilando e lua. sun_dir e moon_dir vêm do script do ciclo do dia.
shader_type sky;

uniform vec3 sun_dir = vec3(0.0, 1.0, 0.0);
uniform vec3 moon_dir = vec3(0.0, -1.0, 0.0);
uniform sampler2D cloud_noise : repeat_enable, filter_linear_mipmap;
uniform float cloud_cover = 0.42;
uniform vec3 cross_dir = vec3(0.12, 0.55, 0.83);
// A paleta da fase (data/fases.json): cada era tem o seu céu.
uniform vec3 day_zen = vec3(0.16, 0.34, 0.70);
uniform vec3 day_hor = vec3(0.58, 0.72, 0.86);
uniform vec3 dusk_zen = vec3(0.13, 0.12, 0.33);
uniform vec3 dusk_hor = vec3(0.98, 0.46, 0.24);
uniform vec3 night_zen = vec3(0.004, 0.007, 0.022);
uniform vec3 night_hor = vec3(0.02, 0.03, 0.065);
uniform vec3 cloud_lit = vec3(1.0, 0.98, 0.95);
uniform vec3 cloud_shade = vec3(0.62, 0.66, 0.72);

float hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float se = sun_dir.y;
	float day_f = smoothstep(-0.02, 0.3, se);
	float night_f = smoothstep(-0.02, -0.22, se);
	float dusk_f = (1.0 - day_f) * (1.0 - night_f);

	vec3 zen = mix(mix(dusk_zen, day_zen, day_f), night_zen, night_f);
	vec3 hor = mix(mix(dusk_hor, day_hor, day_f), night_hor, night_f);

	float up = max(d.y, 0.0);
	float g = pow(1.0 - up, 3.2);

	// O lado oposto ao sol fica violeta no crepúsculo.
	vec2 sh = normalize(sun_dir.xz + vec2(1e-4));
	vec2 dh = normalize(d.xz + vec2(1e-4));
	float facing = dot(sh, dh) * 0.5 + 0.5;
	vec3 hor_dir = mix(mix(vec3(0.42, 0.28, 0.45), hor, facing), hor, 1.0 - dusk_f);
	vec3 col = mix(zen, hor_dir, g);

	float sd = max(dot(d, sun_dir), 0.0);
	col += vec3(1.0, 0.45, 0.16) * pow(sd, 5.0) * dusk_f * 0.9 * (0.4 + g);
	col += vec3(1.0, 0.85, 0.6) * pow(sd, 60.0) * (0.35 + 0.65 * day_f) * (1.0 - night_f);

	// Abaixo do horizonte.
	col = mix(col, hor * 0.3, smoothstep(0.0, -0.12, d.y));

	// Sol.
	float disk = smoothstep(0.99955, 0.99975, sd);
	col += mix(vec3(1.0, 0.5, 0.2), vec3(1.0, 0.95, 0.85), day_f) * disk * 30.0 * (1.0 - night_f);

	// Nuvens.
	if (d.y > 0.0) {
		vec2 cuv = d.xz / (d.y + 0.12) * 0.22;
		float t = TIME * 0.004;
		float n = texture(cloud_noise, cuv + vec2(t, t * 0.4)).r * 0.65
				+ texture(cloud_noise, cuv * 2.3 - vec2(t * 1.7, 0.0)).r * 0.35;
		float c = smoothstep(1.0 - cloud_cover, 1.0 - cloud_cover + 0.28, n);
		c *= smoothstep(0.0, 0.12, d.y);
		vec3 lit = mix(vec3(1.0, 0.55, 0.32), cloud_lit, day_f);
		lit = mix(lit, vec3(0.05, 0.06, 0.09), night_f);
		vec3 shade = mix(vec3(0.35, 0.22, 0.32), cloud_shade, day_f);
		shade = mix(shade, vec3(0.015, 0.02, 0.035), night_f);
		vec3 ccol = mix(shade, lit, smoothstep(0.35, 0.95, n) * 0.6 + pow(sd, 4.0) * 0.5);
		col = mix(col, ccol, c * 0.9);
	}

	// Estrelas e lua (só no céu visível, não no mapa de reflexos).
	if (!AT_CUBEMAP_PASS && d.y > 0.0 && night_f > 0.0) {
		vec3 p = d * 260.0;
		vec3 id = floor(p);
		vec3 f = fract(p) - 0.5;
		float r = hash13(id);
		float star = step(0.9965, r) * smoothstep(0.3, 0.0, length(f));
		float tw = 0.6 + 0.4 * sin(TIME * (2.0 + r * 5.0) + r * 90.0);
		col += vec3(0.9, 0.92, 1.0) * star * tw * night_f * smoothstep(0.0, 0.2, d.y) * 2.5;
	}
	// Cruzeiro do Sul: cinco estrelas em cruz, ao sul.
	if (!AT_CUBEMAP_PASS && night_f > 0.0) {
		vec3 cz = normalize(cross_dir);
		if (dot(d, cz) > 0.98) {
			vec3 cx = normalize(cross(vec3(0.0, 1.0, 0.0), cz));
			vec3 cy = cross(cz, cx);
			vec2 l = vec2(dot(d, cx), dot(d, cy));
			vec3 sp[5] = vec3[5](vec3(0.0, -0.062, 1.0), vec3(0.0, 0.058, 0.85), vec3(-0.036, 0.008, 0.8),
					vec3(0.04, 0.0, 0.6), vec3(0.016, -0.026, 0.45));
			float st = 0.0;
			for (int k = 0; k < 5; k++) {
				float r = length(l - sp[k].xy);
				st += sp[k].z * (smoothstep(0.0055, 0.0, r) * 2.2 + smoothstep(0.02, 0.0, r) * 0.3);
			}
			float tw = 0.85 + 0.15 * sin(TIME * 3.1);
			col += vec3(0.85, 0.9, 1.0) * st * tw * night_f * 3.0;
		}
	}
	float md = dot(d, moon_dir);
	float moon = smoothstep(0.99935, 0.99955, md);
	col += vec3(0.85, 0.88, 0.95) * moon * 3.0 * night_f;
	col += vec3(0.25, 0.3, 0.45) * pow(max(md, 0.0), 180.0) * night_f * 0.6;

	COLOR = col;
}
