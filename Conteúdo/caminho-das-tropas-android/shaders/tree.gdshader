// Araucárias, arbustos e pedras (instanciados via MultiMesh).
// O vento move a copa conforme a altura; INSTANCE_CUSTOM.r dá variação de tom por árvore.
shader_type spatial;
render_mode diffuse_burley, cull_disabled;

uniform vec3 albedo : source_color = vec3(0.12, 0.2, 0.08);
uniform vec3 albedo2 : source_color = vec3(0.18, 0.24, 0.1);
uniform float sway = 0.25;
uniform float sway_start = 10.0;
uniform float sway_span = 10.0;
uniform float roughness = 0.85;
uniform float backlight = 0.0;
uniform vec2 detail_scale = vec2(2.0, 1.0);
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;

varying float v_tint;
uniform bool geada = false;
varying float topo;

void vertex() {
	vec3 wp = MODEL_MATRIX[3].xyz;
	float h = clamp((VERTEX.y - sway_start) / sway_span, 0.0, 1.6);
	float ph = wp.x * 0.07 + wp.z * 0.05;
	float gust = sin(TIME * 0.31 + wp.x * 0.008 + wp.z * 0.006) * 0.5 + 0.5;
	float amp = sway * h * h * (0.4 + gust);
	VERTEX.x += (sin(TIME * 1.05 + ph) * 0.65 + sin(TIME * 2.4 + ph * 1.7 + VERTEX.y) * 0.2) * amp;
	VERTEX.z += (cos(TIME * 0.85 + ph * 1.3) * 0.5 + sin(TIME * 2.1 + VERTEX.x) * 0.15) * amp;
	v_tint = INSTANCE_CUSTOM.r;
	topo = (MODEL_NORMAL_MATRIX * NORMAL).y;
}

void fragment() {
	vec3 base = mix(albedo, albedo2, v_tint);
	float n = texture(noise_tex, UV * detail_scale).r;
	ALBEDO = base * (0.7 + 0.6 * n) * COLOR.r;
	if (geada) {
		float gelo = smoothstep(-0.09, 0.65, topo + (n - 0.5) * 0.72);
		ALBEDO = mix(ALBEDO * vec3(0.75, 0.86, 1.12), vec3(0.52, 0.65, 0.77), gelo * 0.88);
	}
	ROUGHNESS = roughness;
	BACKLIGHT = base * backlight;
}
