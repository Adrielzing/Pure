shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

instance uniform float highlight = 0.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 g = fract(world_position * 3.0 + 0.013);
	float lines = max(max(step(g.x, 0.08), step(g.y, 0.08)), step(g.z, 0.08));
	float scan = step(0.6, fract(world_position.y * 4.0 - TIME * 1.2));
	ALBEDO = vec3(0.3, 1.0, 0.92) * highlight * (lines * 0.5 + scan * 0.12);
}
