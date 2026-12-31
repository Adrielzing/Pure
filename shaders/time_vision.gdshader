shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform vec3 era_color : source_color = vec3(1.0);
uniform float strength = 0.0;
uniform float reach = 5.2;
uniform float half_angle = 0.56;
uniform vec3 eye_position = vec3(0.0);
uniform vec2 aim = vec2(0.0, 1.0);
uniform vec3 camera_position = vec3(0.0, 8.0, 14.0);
uniform vec3 camera_right = vec3(1.0, 0.0, 0.0);
uniform vec3 camera_up = vec3(0.0, 1.0, 0.0);
uniform vec3 camera_forward = vec3(0.0, 0.0, -1.0);
uniform float lens = 0.25;

vec2 ground_offset(vec3 ray, float height) {
	float t = (eye_position.y + height - camera_position.y) / min(ray.y, -0.001);
	vec2 p = camera_position.xz + ray.xz * t - eye_position.xz;
	return (floor(p * 16.0) + 0.5) / 16.0;
}

float cone(vec2 p, float grow) {
	float d = length(p);
	float angle = acos(clamp(dot(p / max(d, 0.001), aim), -1.0, 1.0));
	return step(d, reach + grow) * step(angle * d, half_angle * d + grow);
}

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 view = vec2(SCREEN_UV.x * 2.0 - 1.0, 1.0 - SCREEN_UV.y * 2.0) * lens;
	vec3 ray = camera_forward + camera_right * view.x * aspect + camera_up * view.y;
	vec2 ground = ground_offset(ray, 0.0);
	float seen = 0.0;
	float grown = 0.0;
	for (int i = 0; i < 3; i++) {
		vec2 p = ground_offset(ray, float(i) * 0.35);
		seen = max(seen, cone(p, 0.0));
		grown = max(grown, cone(p, 0.09));
	}
	vec3 upright = camera_position + ray * (eye_position.z - camera_position.z) / min(ray.z, -0.001) - eye_position;
	upright = (floor(upright * 24.0) + 0.5) / 24.0;
	float body = step(length(vec2(upright.x / 0.48, (upright.y - 0.75) / 0.9)), 1.0);
	float edge = grown - seen;
	vec3 color = texture(screen, SCREEN_UV).rgb;
	float gray = dot(color, vec3(0.3, 0.59, 0.11));
	float wave = pow(0.5 + 0.5 * sin(length(ground) * 5.0 - TIME * 5.0), 6.0);
	// Lifts the dark tones most, so bright things keep their drawing.
	vec3 lit = 1.0 - pow(1.0 - clamp(mix(color, gray * era_color * 1.5, 0.22), 0.0, 1.0), vec3(1.65));
	vec3 visible = lit + era_color * (0.03 + 0.06 * wave) * (1.0 - lit);
	vec3 result = mix(color, visible, seen);
	result = mix(result, color, body);
	result += era_color * edge * 0.9 * (1.0 - body);
	COLOR = vec4(mix(color, result, strength), 1.0);
}
