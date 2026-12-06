shader_type spatial;
// Pool water surface, visible from above and below.
render_mode blend_mix, cull_disabled, depth_draw_never, specular_schlick_ggx;

uniform vec3 shallow_color : source_color = vec3(0.30, 0.82, 0.82);
uniform vec3 grazing_color : source_color = vec3(0.10, 0.50, 0.60);
uniform float clarity : hint_range(0.0, 1.0) = 0.6;
uniform float wave_height = 0.03;
uniform float wave_scale = 0.7;
uniform float wave_speed = 0.8;
uniform float normal_strength = 6.0;

float wave(vec2 p, float t) {
	return sin(p.x * wave_scale * 2.1 + t) * 0.5
		+ sin(p.y * wave_scale * 1.7 - t * 1.3) * 0.35
		+ sin((p.x + p.y) * wave_scale * 3.3 + t * 0.7) * 0.15;
}

void vertex() {
	vec2 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	float t = TIME * wave_speed;
	VERTEX.y += wave(p, t) * wave_height;
	float e = 0.1;
	float dx = wave(p + vec2(e, 0.0), t) - wave(p - vec2(e, 0.0), t);
	float dz = wave(p + vec2(0.0, e), t) - wave(p - vec2(0.0, e), t);
	float k = wave_height * normal_strength / (2.0 * e);
	NORMAL = normalize(vec3(-dx * k, 1.0, -dz * k));
}

void fragment() {
	float facing = abs(dot(NORMAL, VIEW));
	float fresnel = pow(1.0 - clamp(facing, 0.0, 1.0), 3.0);
	ALBEDO = mix(shallow_color, grazing_color, fresnel);
	ROUGHNESS = 0.05;
	SPECULAR = 0.6;
	ALPHA = mix(clarity, 0.95, fresnel);
}
