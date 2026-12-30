shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec3 color : source_color = vec3(1.0);
uniform float pole = 1.0;
uniform float heading = 0.0;
uniform float half_angle = 0.7;
uniform float reach = 7.5;
uniform float strength = 0.0;

void fragment() {
	vec2 p = (floor((UV - 0.5) * reach * 2.0 * 24.0) + 0.5) / 24.0;
	float d = length(p);
	float side = abs(mod(atan(p.x, -p.y) - heading + PI, TAU) - PI);
	float inside = step(side, half_angle) * step(d, reach) * step(0.5, d);
	float wave = step(0.78, fract(d * 0.9 + TIME * 2.2 * pole));
	float rim = step(half_angle - 0.05 / max(d * 0.35, 0.2), side);
	ALBEDO = color * 1.3;
	ALPHA = inside * strength * (0.06 + 0.42 * wave * (1.0 - d / reach) + 0.25 * rim);
}
