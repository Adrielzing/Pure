uniform vec3 tint_a : source_color = vec3(1.0);
uniform vec3 tint_b : source_color = vec3(1.0);
uniform float amount_a = 0.0;
uniform float amount_b = 0.0;
uniform float present_a = 1.0;
uniform float present_b = 1.0;
uniform vec3 wave_center = vec3(0.0);
uniform float wave_radius = 1000.0;
uniform float wave_glow = 0.0;
instance uniform float highlight = 0.0;

float wave_side(vec3 world, out float edge) {
	vec2 cell = (floor(world.xz * 24.0) + 0.5) / 24.0;
	vec2 away = cell - wave_center.xz;
	float jitter = fract(sin(dot(floor(world.xz * 6.0), vec2(12.99, 78.23))) * 43758.5) * 0.35;
	float d = length(away) + jitter;
	edge = (1.0 - smoothstep(0.0, 0.45, abs(d - wave_radius))) * wave_glow;
	return step(d, wave_radius);
}

vec3 abstract_tint(vec3 color, float side) {
	float light = dot(color, vec3(0.25, 0.55, 0.2));
	return mix(color, mix(tint_a, tint_b, side) * light * 2.4, mix(amount_a, amount_b, side));
}

vec3 abstract_grid(vec3 world, float edge, float time) {
	vec2 g = fract(world.xz * 2.0);
	float grid = max(step(g.x, 0.09), step(g.y, 0.09));
	float pulse = 0.6 + 0.4 * sin(time * 3.0 - world.z * 1.5);
	return vec3(0.35, 1.0, 0.93) * (edge * 1.6 + highlight * grid * pulse * 0.45);
}
