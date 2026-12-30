shader_type spatial;

#include "res://shaders/abstraction_wave.gdshaderinc"

uniform sampler2D ice_texture : source_color, filter_nearest, repeat_enable;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float edge;
	float side = wave_side(world_position, edge);
	if (mix(present_a, present_b, side) < 0.5) {
		discard;
	}
	vec3 color = texture(ice_texture, world_position.xz * 0.5).rgb;
	ALBEDO = abstract_tint(color * 0.85, side);
	EMISSION = abstract_grid(world_position, edge, TIME) + ALBEDO * 0.08;
	ROUGHNESS = 0.08;
	SPECULAR = 0.8;
}
