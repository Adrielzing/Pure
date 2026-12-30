shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec3 color : source_color = vec3(1.0);
uniform float head = 0.0;
uniform float tail = 1.5;
uniform float turn = 1.0;
uniform float outer = 1.7;
uniform float fade = 1.0;
uniform float size = 5.0;

void fragment() {
	vec2 p = vec2(UV.x - 0.5, 0.5 - UV.y) * size;
	p = (floor(p * 24.0) + 0.5) / 24.0;
	float behind = mod((head - atan(p.x, p.y)) * turn, TAU);
	float along = 1.0 - behind / max(tail, 0.001);
	float d = length(p);
	float inner = mix(outer * 0.92, outer * 0.42, clamp(along, 0.0, 1.0));
	float inside = step(0.0, along) * step(inner, d) * step(d, outer);
	float rim = smoothstep(inner, outer, d);
	ALBEDO = mix(color, vec3(1.25), step(0.86, rim) * step(0.35, along));
	ALPHA = inside * fade * mix(0.12, 0.75, clamp(along, 0.0, 1.0)) * mix(0.35, 1.0, step(0.5, rim));
	if (inside < 0.5) {
		discard;
	}
}
