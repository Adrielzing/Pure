shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_disable;
uniform bool inked = false;
uniform vec4 tint : source_color = vec4(0.0);
uniform vec3 edge : source_color = vec3(1.0);
uniform float edge_power = 1.5;
uniform float melt = 0.0;
uniform float melt_way = 0.0;
uniform vec2 span = vec2(0.0, 1.0);
uniform vec2 cut_normal = vec2(0.0);
uniform vec2 cut_center = vec2(0.0);
uniform float cut_side = 0.0;
uniform float cut_glow = 0.0;
uniform float flash = 0.0;

void fragment() {
	vec2 size = vec2(textureSize(albedo_texture, 0));
	vec4 color = texture(albedo_texture, UV);
	vec2 texel = 1.0 / size;
	if (inked && color.a < 0.5) {
		vec2 sides[4] = {vec2(0.0, 1.0), vec2(0.0, -1.0), vec2(1.0, 0.0), vec2(-1.0, 0.0)};
		for (int i = 0; i < 4; i++) {
			vec4 near = texture(albedo_texture, UV + sides[i] * texel);
			if (near.a > 0.5) {
				vec3 ink = pow(near.rgb, vec3(1.0 / 2.2)) * vec3(0.28, 0.22, 0.28) + vec3(0.031, 0.024, 0.063);
				color = vec4(pow(ink, vec3(2.2)), 1.0);
				break;
			}
		}
	}
	vec2 spot = floor(UV * size);
	float grain = fract(sin(dot(spot, vec2(12.9898, 78.233))) * 43758.5453);
	float height = clamp((spot.y / size.y - span.x) / max(span.y - span.x, 0.01), 0.0, 1.0);
	float along = melt_way > 0.0 ? height : 1.0 - height;
	float order = mix(grain, along, abs(melt_way)) * 0.98 + 0.02;
	if (order < melt * 1.03) {
		discard;
	}
	vec3 shine = vec3(0.0);
	color.rgb = mix(color.rgb, tint.rgb * (0.45 + dot(color.rgb, vec3(0.6))), tint.a);
	if (melt > 0.0 && order < melt * 1.03 + 0.09) {
		color.rgb = edge;
		shine = edge * edge_power;
	}
	if (cut_side != 0.0) {
		float away = dot(spot + 0.5 - cut_center, cut_normal) * cut_side;
		if (away < 0.0) {
			discard;
		}
		if (away < 1.6) {
			color.rgb = mix(color.rgb, edge, cut_glow);
			shine += edge * edge_power * cut_glow;
		}
	}
	ALBEDO = color.rgb;
	ALPHA = color.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	EMISSION = shine + mix(vec3(1.0), edge, 0.4) * flash;
	ROUGHNESS = 1.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 0.35, 1.0, 0.0)).xyz);
}

void light() {
	float facing = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR * mix(facing, 1.0, 0.65) * 0.85 / PI;
}
