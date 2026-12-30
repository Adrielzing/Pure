shader_type canvas_item;

uniform float strength = 0.55;

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.15, 1.0);
	COLOR = vec4(0.04, 0.02, 0.07, smoothstep(0.32, 0.82, length(p)) * strength);
}
