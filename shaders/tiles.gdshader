shader_type spatial;
// Pool tiles laid out in world space, with lane lines on the pool floor and
// sand-colored tiles on the deck.

uniform vec3 tile_color : source_color = vec3(0.86, 0.94, 0.96);
uniform vec3 grout_color : source_color = vec3(0.62, 0.74, 0.80);
uniform vec3 deck_color : source_color = vec3(0.90, 0.84, 0.72);
uniform vec3 deck_grout_color : source_color = vec3(0.74, 0.68, 0.58);
uniform vec3 lane_color : source_color = vec3(0.08, 0.16, 0.45);
uniform float tile_size = 0.25;
uniform float grout_width = 0.06;
uniform float lane_spacing = 4.0;
uniform float lane_width = 0.25;
uniform float lane_half_length = 10.5;
uniform float deck_height = 0.25;
uniform float water_level = 0.0;
uniform vec3 caustic_color : source_color = vec3(0.76, 0.96, 1.0);
uniform float caustic_strength = 0.24;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float tile_mask(vec2 p) {
	vec2 f = fract(p / tile_size);
	vec2 d = min(f, 1.0 - f);
	return step(grout_width * 0.5, min(d.x, d.y));
}

float caustic_web(vec2 p, float t) {
	vec2 p1 = vec2(p.x * 0.85 + p.y * 0.52, -p.x * 0.52 + p.y * 0.85);
	float w1 = sin(p1.x * 2.1 + t * 1.15) * cos(p1.y * 2.3 - t * 0.92);
	vec2 p2 = vec2(p.x * 0.42 - p.y * 0.91, p.x * 0.91 + p.y * 0.42);
	float w2 = sin(p2.x * 2.9 - t * 0.86) * cos(p2.y * 2.5 + t * 1.24);
	float ridge = clamp(1.0 - abs(w1 + w2 * 0.85), 0.0, 1.0);
	return ridge * ridge * ridge;
}

void fragment() {
	vec3 n = abs(world_normal);
	bool floor_facing = n.y > max(n.x, n.z);
	vec2 p = floor_facing ? world_position.xz : (n.x > n.z ? world_position.zy : world_position.xy);
	float tile = tile_mask(p);

	bool deck = world_position.y > deck_height;
	vec3 color = deck ? mix(deck_grout_color, deck_color, tile) : mix(grout_color, tile_color, tile);

	if (floor_facing && world_position.y < -1.0) {
		float offset = abs(mod(world_position.x + lane_spacing * 0.5, lane_spacing) - lane_spacing * 0.5);
		float lane = step(offset, lane_width * 0.5) * step(abs(world_position.z), lane_half_length);
		color = mix(color, lane_color, lane);
	}

	float depth_mask = smoothstep(water_level, water_level - 0.35, world_position.y);
	if (depth_mask > 0.001 && caustic_strength > 0.0) {
		float surface_factor = floor_facing ? 1.0 : 0.42;
		vec2 cp = world_position.xz + world_position.y * 0.25;
		float caustic = caustic_web(cp, TIME) * depth_mask * surface_factor * caustic_strength;
		color = mix(color, caustic_color, clamp(caustic * 1.15, 0.0, 0.45));
	}

	ALBEDO = color;
	ROUGHNESS = deck ? 0.8 : 0.3;
}
