shader_type spatial;
// A twinkling star that always faces the camera.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.92, 0.6);
uniform float intensity = 2.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float a = TIME * 0.6;
	vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
	float core = exp(-dot(p, p) * 18.0);
	float rays = exp(-abs(q.x) * 40.0) * exp(-abs(q.y) * 3.0)
		+ exp(-abs(q.y) * 40.0) * exp(-abs(q.x) * 3.0);
	// Matches the light pulse in bracelet.gd.
	float twinkle = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(TIME * 2.7), 3.0);
	float glow = (core + rays * 0.8) * twinkle;
	ALBEDO = color * intensity;
	ALPHA = clamp(glow, 0.0, 1.0);
}
