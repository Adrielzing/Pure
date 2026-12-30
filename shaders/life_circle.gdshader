shader_type canvas_item;

uniform float life = 1.0;
uniform float trail = 1.0;
uniform float hurt = 0.0;
uniform float pixels = 60.0;

void fragment() {
	vec2 p = (floor(UV * pixels) + 0.5) / pixels - 0.5;
	float d = length(p) * pixels;
	float turn = fract(atan(p.x, -p.y) / TAU + 1.0);
	vec3 full = mix(vec3(0.91, 0.23, 0.25), vec3(0.95, 0.72, 0.22), smoothstep(0.2, 0.5, life));
	full = mix(full, vec3(0.36, 0.83, 0.42), smoothstep(0.5, 0.8, life));
	float light = 1.0 + 0.3 * step(25.0, d) - 0.25 * step(d, 21.5);
	vec4 color = vec4(0.0);
	if (d < 29.5) {
		color = vec4(0.11, 0.08, 0.19, 0.94);
	}
	if (d < 28.7 && d > 27.4) {
		color = vec4(1.0, 0.83, 0.35, 1.0);
	}
	if (d < 26.6 && d > 19.5) {
		vec3 bar = vec3(0.26, 0.19, 0.31);
		bar = mix(bar, vec3(1.0, 0.95, 0.85), step(turn, trail) * step(0.001, trail));
		bar = mix(bar, full * light, step(turn, life) * step(0.001, life));
		color = vec4(bar, 1.0);
	}
	color.rgb = mix(color.rgb, vec3(1.0), hurt * 0.6);
	COLOR = color;
}
