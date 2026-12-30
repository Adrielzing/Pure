shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec3 color : source_color = vec3(1.0, 0.8, 0.45);
uniform float pixels = 24.0;

void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = (floor(UV * pixels) + 0.5) / pixels * 2.0 - 1.0;
	float d = length(p) * (1.0 + 0.05 * sin(TIME * 9.0));
	float ball = step(d, 0.62);
	float halo = step(d, 0.95) * 0.28;
	ALBEDO = mix(color * 1.3, vec3(1.7, 1.6, 1.4), step(d, 0.36));
	ALPHA = max(ball, halo);
}
