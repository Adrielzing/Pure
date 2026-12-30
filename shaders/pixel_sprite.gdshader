shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_disable;
uniform float wind = 0.0;
uniform float wrap : hint_range(0.0, 1.0) = 0.65;
uniform vec3 tint : source_color = vec3(1.0);
uniform sampler2D glow_texture : source_color, filter_nearest, repeat_disable, hint_default_black;
uniform float glow_energy = 0.0;
instance uniform float highlight = 0.0;
instance uniform float flash = 0.0;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float sway = sin(TIME * 1.4 + origin.x * 0.9 + origin.z * 0.6) + 0.4 * sin(TIME * 3.1 + origin.x * 2.0);
	VERTEX.x += sway * wind * pow(1.0 - UV.y, 1.5);
}

void fragment() {
	vec4 color = texture(albedo_texture, UV);
	ALBEDO = color.rgb * tint;
	ALPHA = color.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	float scan = step(0.5, fract(UV.y * float(textureSize(albedo_texture, 0).y) * 0.25 - TIME * 2.0));
	EMISSION = texture(glow_texture, UV).rgb * glow_energy + vec3(0.25, 0.95, 0.9) * highlight * (0.03 + 0.10 * scan);
	EMISSION += vec3(flash);
	ROUGHNESS = 1.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 0.35, 1.0, 0.0)).xyz);
}

void light() {
	float facing = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR * mix(facing, 1.0, wrap) * 0.85 / PI;
}
