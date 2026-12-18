// Água dos lagos: cor pela profundidade, espuma na margem, ondulação com dois mapas de normais.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D normal_a : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D normal_b : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear;
uniform vec3 shallow : source_color = vec3(0.18, 0.26, 0.22);
uniform vec3 deep : source_color = vec3(0.03, 0.07, 0.08);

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

	float depth = texture(depth_tex, SCREEN_UV).r;
	vec4 upos = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	upos.xyz /= upos.w;
	float diff = clamp(VERTEX.z - upos.z, 0.0, 50.0);

	float d = clamp(diff / 1.6, 0.0, 1.0);
	vec3 col = mix(shallow, deep, d);
	float foam = (1.0 - smoothstep(0.0, 0.22, diff)) * 0.5;
	col = mix(col, vec3(0.75, 0.75, 0.7), foam);
	if (iapo) {
		vec3 corrente = texture(normal_a, uv2 + vec2(0.0, TIME * 0.12)).rgb;
		float crista = smoothstep(0.60, 0.77, corrente.g + NORMAL_MAP.r * 0.18);
		col = mix(col, vec3(0.68, 0.82, 0.79), crista * 0.78);
		NORMAL_MAP_DEPTH = 1.15;
	}
	ALBEDO = col;
	ALPHA = clamp(0.45 + d * 0.5 + foam, 0.0, 0.97);
	ROUGHNESS = 0.06;
	METALLIC = 0.0;
	SPECULAR = 0.6;
}
