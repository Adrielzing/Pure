shader_type spatial;

uniform sampler2D lava_texture : source_color, filter_nearest, repeat_enable;
uniform float phase = 0.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 cell = floor(world_position.xz * 24.0);
	vec2 flow = cell + vec2(floor(sin(cell.y * 0.12 + phase) * 2.0), -floor(phase * 14.0));
	vec3 color = texture(lava_texture, (flow + 0.5) / 48.0).rgb;
	ALBEDO = color * 0.3;
	EMISSION = color * 0.9;
	ROUGHNESS = 0.8;
}
