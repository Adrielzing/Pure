shader_type canvas_item;
// The sea in big pixels: layers of blue, light that falls in slanted curtains, far reefs and a floor with moving light.
// "top" is the depth at the upper edge of the picture; the floor is at "bed".

uniform vec2 size = vec2(400.0, 225.0);
uniform float top = 0.0;
uniform float bed = 330.0;
uniform float clock = 0.0;

const vec3 SURFACE = vec3(0.62, 0.95, 0.87);
const vec3 SHALLOW = vec3(0.24, 0.75, 0.82);
const vec3 MIDDLE = vec3(0.13, 0.50, 0.74);
const vec3 DEEP = vec3(0.12, 0.30, 0.58);

float dither(vec2 p) {
	ivec2 c = ivec2(mod(p, 4.0));
	int order[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(order[c.y * 4 + c.x]) + 0.5) / 16.0;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 water(float k) {
	vec3 tone = mix(SURFACE, SHALLOW, smoothstep(0.0, 0.16, k));
	tone = mix(tone, MIDDLE, smoothstep(0.12, 0.58, k));
	return mix(tone, DEEP, smoothstep(0.5, 1.05, k));
}

// Two nets of light that slide one over the other.
float net(vec2 p) {
	float a = abs(noise(p + vec2(clock * 0.35, clock * 0.1)) - 0.5);
	float b = abs(noise(p * 1.3 + vec2(4.0 - clock * 0.28, 7.0)) - 0.5);
	return smoothstep(0.1, 0.0, a) * 0.6 + smoothstep(0.1, 0.0, b) * 0.6;
}

float ridge(float x, float seed) {
	float high = noise(vec2(x * 0.018, seed)) * 58.0 + noise(vec2(x * 0.06, seed + 3.0)) * 20.0;
	// Now and then a tower of rock.
	return high + smoothstep(0.62, 0.72, noise(vec2(x * 0.035, seed + 9.0))) * 34.0;
}

void fragment() {
	vec2 p = floor(UV * size);
	float depth = p.y + top;
	float grain = dither(p);
	float wave = floor(sin(p.x * 0.055 + clock * 1.9) * 2.0 + sin(p.x * 0.15 - clock * 1.3) * 1.2);
	vec3 tone;
	if (depth < wave) {
		float up = clamp(-depth / 70.0, 0.0, 1.0);
		tone = mix(vec3(1.0, 0.86, 0.62), vec3(1.0, 0.64, 0.52), floor(up * 7.0 + grain) / 7.0);
	} else {
		float k = depth / bed;
		tone = water(floor(k * 22.0 + grain) / 22.0);

		// The sun, far up and to the right.
		float glow = exp(-length((p - vec2(size.x * 0.66, -top - 6.0)) * vec2(0.8, 1.0)) / 105.0);
		tone += vec3(0.42, 0.46, 0.34) * floor(glow * 9.0 + grain) / 9.0;

		// Reefs lost in the blue, from the furthest to the nearest.
		for (int i = 0; i < 3; i++) {
			float near = float(i);
			float line = bed + 6.0 - ridge(p.x + near * 210.0, near * 5.0 + 1.0) * (1.25 - near * 0.3) - 14.0 + near * 7.0;
			if (depth > line) {
				float lit = depth < line + 2.0 ? 0.1 : 0.0;
				float hole = noise(vec2(p.x, depth) * 0.13 + near * 5.0) > 0.62 ? 0.02 : 0.0;
				tone = mix(tone, vec3(0.10, 0.29, 0.54) - near * vec3(0.018, 0.05, 0.075), 0.46 + near * 0.14) + lit - hole;
			}
		}

		// Curtains of light.
		float slant = p.x + depth * 0.42;
		float ray = noise(vec2(slant * 0.028, clock * 0.13)) * 0.7 + noise(vec2(slant * 0.09 + 20.0, clock * 0.22)) * 0.45;
		ray = smoothstep(0.55, 1.0, ray) * (1.0 - 0.72 * clamp(k, 0.0, 1.0));
		tone += vec3(0.46, 0.55, 0.42) * floor(ray * 6.0 + grain) / 6.0;

		// Under the surface the light breaks in pieces.
		if (depth < 34.0) {
			float broken = net(vec2(p.x * 0.05, depth * 0.16)) * (1.0 - depth / 34.0);
			tone += vec3(0.4) * floor(broken * 4.0 + grain) / 4.0;
		}

		float floor_line = bed - 6.0 + floor(sin(p.x * 0.021 + 1.0) * 5.0 + sin(p.x * 0.07) * 2.0);
		if (depth > floor_line) {
			float down = (depth - floor_line) / 34.0;
			vec3 sand = mix(vec3(0.93, 0.83, 0.62), vec3(0.45, 0.45, 0.58), floor(clamp(down, 0.0, 1.0) * 8.0 + grain) / 8.0);
			float fold = sin((depth - floor_line) * 0.9 + sin(p.x * 0.05) * 3.0 + noise(p * vec2(0.05, 0.2)) * 5.0);
			sand -= step(0.72, fold) * vec3(0.09, 0.09, 0.06);
			sand *= hash(p) > 0.965 ? 0.82 : 1.0;
			sand += vec3(0.24, 0.27, 0.2) * step(0.5, net(vec2(p.x * 0.055, down * 3.4)) + grain * 0.15) * (1.0 - down * 0.5);
			tone = mix(sand, tone, 0.2);
			if (depth < floor_line + 2.0) {
				tone = vec3(1.0, 0.95, 0.76);
			}
		}
	}
	if (depth >= wave && depth < wave + 2.0) {
		tone = vec3(0.96, 1.0, 1.0);
	}
	COLOR = vec4(tone, 1.0);
}
