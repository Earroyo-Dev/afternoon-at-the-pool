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

	ALBEDO = color;
	ROUGHNESS = deck ? 0.8 : 0.3;
}
