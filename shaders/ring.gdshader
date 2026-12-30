shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec3 color : source_color = vec3(1.0);
uniform float progress = 0.0;
uniform float size = 5.0;
uniform float rays = 0.0;

void fragment() {
	vec2 p = (floor((UV - 0.5) * size * 24.0) + 0.5) / 24.0;
	float d = length(p) / (size * 0.5);
	float ring = step(progress * 0.8, d) * step(d, progress);
	float beam = step(0.55, fract(atan(p.y, p.x) / TAU * 16.0)) * step(d, progress * 0.8) * rays;
	ALBEDO = color * 1.5;
	ALPHA = max(ring, beam * 0.7) * (1.0 - progress);
}
