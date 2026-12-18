// Grama na GPU: as instâncias formam uma grade fixa que acompanha o jogador;
// o shader lê o relevo e as máscaras do mundo em texturas, posiciona,
// gira, escala e balança cada tufo. Nada disso passa pela CPU por quadro.
shader_type spatial;
render_mode diffuse_burley, cull_disabled;

uniform sampler2D heightmap : filter_linear;
uniform sampler2D maskmap : filter_linear;
uniform vec2 half_size = vec2(192.0, 1280.0);
uniform float cell_res = 2.0;
uniform vec2 grid_n = vec2(193.0, 1281.0);
uniform float spacing = 0.5;
uniform vec2 arena = vec2(9000.0);
uniform float radius = 40.0;
uniform float water_level = 0.0;
uniform vec3 player_pos = vec3(0.0);
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
// A tinta da fase: cada era tem o seu capim.
uniform vec3 tint = vec3(1.0);
// A densidade do capim da fase (1.0 = o de sempre).
uniform float grama = 1.0;
// O vento da fase (1.0 = o de sempre).
uniform float vento = 1.0;
const vec3 GREEN = vec3(0.060, 0.095, 0.022);
const vec3 GOLD = vec3(0.20, 0.165, 0.055);

varying float v_tip;
varying float v_var;
varying float v_flower;
varying float v_patch;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float r1 = hash12(origin.xz);
	float r2 = hash12(origin.xz + 17.31);
	float r3 = hash12(origin.xz * 1.37 + 5.9);
	vec2 jitter = (vec2(r1, r2) - 0.5) * spacing;
	vec2 wxz = origin.xz + jitter;
	vec2 huv = ((wxz + half_size) / cell_res + 0.5) / grid_n;
	float h = texture(heightmap, huv).r;
	vec3 m = texture(maskmap, huv).rgb;

	float dist = length(wxz - player_pos.xz);
	float s = 1.0 - smoothstep(radius * 0.55, radius, dist);
	s *= 1.0 - smoothstep(0.1, 0.55, m.r);
	s *= 1.0 - 0.45 * m.g;
	s *= 1.0 - 0.8 * m.b;
	s *= step(water_level + 0.1, h);
	s *= smoothstep(14.0, 16.8, length(wxz-arena));
	// A fase decide quanto capim aparece (o corte é sobre os tufos de menos sorte).
	s *= step(clamp(0.18 * (2.0 - grama), 0.0, 0.9), r3);

	float a = r2 * 6.2831;
	float ca = cos(a);
	float sa = sin(a);
	vec3 v = VERTEX;
	v.xz = vec2(v.x * ca - v.z * sa, v.x * sa + v.z * ca);
	float mancha = textureLod(noise_tex, wxz * 0.045, 0.0).r;
	s *= smoothstep(0.26, 0.42, mancha);
	float tall = (0.44 + r1 * 0.95 - m.g * 0.3) * mix(0.68, 1.16, mancha);
	float t = clamp(v.y / 0.6, 0.0, 1.0);
	v.y *= tall;

	// Vento em rajadas que atravessam o campo.
	float wave = sin(TIME * 1.6 + wxz.x * 0.21 + wxz.y * 0.13) * 0.5 + 0.5;
	float gust = sin(TIME * 0.45 - wxz.x * 0.03) * 0.5 + 0.5;
	vec2 wind = (vec2(0.7, 0.4) * (wave * 0.6 + gust * 0.5) * 0.28 + vec2(sin(TIME * 3.1 + r1 * 20.0), cos(TIME * 2.7 + r2 * 20.0)) * 0.03) * vento;

	// O jogador amassa o capim ao passar.
	vec2 away = wxz - player_pos.xz;
	float pd = length(away);
	vec2 push = pd > 0.001 ? away / pd * (1.0 - smoothstep(0.2, 1.1, pd)) * 0.45 : vec2(0.0);

	v.xz += (wind + push) * t * t;
	v.y -= length(push) * t * 0.35;
	v *= s;
	VERTEX = vec3(v.x + jitter.x, v.y + h, v.z + jitter.y);
	NORMAL = vec3(0.0, 1.0, 0.0);

	v_tip = t;
	v_var = r3;
	v_flower = step(0.985, r1) * step(0.5, t);
	float n1 = texture(noise_tex, wxz * 0.004).r;
	v_patch = smoothstep(0.3, 0.75, n1 + (mancha - 0.5) * 0.35);
}

void fragment() {
	vec3 field = mix(GREEN, GOLD, v_patch) * tint;
	vec3 tip = field * mix(1.25, 1.7, v_var);
	vec3 col = mix(field * 0.45, tip, v_tip);
	if (v_flower > 0.5 && v_tip > 0.85) {
		col = mix(vec3(0.95, 0.85, 0.3), vec3(0.95, 0.95, 0.9), v_var);
	}
	ALBEDO = col;
	ROUGHNESS = 0.8;
	BACKLIGHT = col * 0.6;
}
