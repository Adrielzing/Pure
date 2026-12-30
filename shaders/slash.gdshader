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
	float near = clamp(along, 0.0, 1.0);
	// A crescent: a point at the tail, widest just behind the blade.
	float width = outer * 0.42 * pow(near, 0.8) * smoothstep(0.0, 0.10, 1.0 - near + 0.04);
	float edge = outer * mix(0.94, 1.0, near);
	float inner = edge - width;
	float inside = step(0.0, along) * step(inner, d) * step(d, edge);
	float rim = smoothstep(inner, edge, d);
	vec2 cell = mod(floor(p * 24.0), 2.0);
	float grain = (cell.x + cell.y * 2.0 + 0.5) / 4.0;
	// The tail breaks up into pixels instead of just fading.
	inside *= step(grain, near * 2.2 * fade + 0.05);
	vec3 body = mix(color * 0.7, color, step(0.4, rim));
	ALBEDO = mix(body, vec3(1.3), step(0.74, rim) * step(0.3, near));
	ALPHA = inside * fade * mix(0.35, 0.9, step(0.4, rim) * near);
	if (inside < 0.5) {
		discard;
	}
}
