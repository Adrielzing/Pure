shader_type spatial;

#include "res://shaders/abstraction_wave.gdshaderinc"

uniform sampler2D water_texture : source_color, filter_nearest, repeat_enable;
uniform float texels_per_unit = 24.0;
uniform float texture_size = 48.0;
uniform float phase = 0.0;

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
	vec2 cell = floor(world_position.xz * texels_per_unit);
	vec2 flow = cell + vec2(floor(sin(cell.y * 0.12 + phase * 1.2) * 2.0), -floor(phase * 14.0));
	vec2 counter = cell.yx * 0.7 + vec2(floor(phase * 5.0), -floor(phase * 8.0));
	vec3 base = texture(water_texture, (flow + 0.5) / texture_size).rgb;
	vec3 detail = texture(water_texture, (floor(counter) + 0.5) / texture_size).rgb;
	float foam = step(0.62, min(base.g, detail.g + 0.22));
	ALBEDO = abstract_tint(mix(base, detail, 0.3) * 0.75, side);
	EMISSION = mix(vec3(0.9, 1.0, 0.95), mix(tint_a, tint_b, side), mix(amount_a, amount_b, side) * 0.6) * foam * 0.25;
	EMISSION += abstract_grid(world_position, edge, TIME);
	ROUGHNESS = 0.12;
	METALLIC = 0.25;
	SPECULAR = 0.7;
}
