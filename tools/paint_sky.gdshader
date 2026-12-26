shader_type canvas_item;
// Paints the sky behind the maps for tools/paint_sky.gd. Longitude runs across and latitude up.

const int COUNT = 22;
uniform vec2 tile;
uniform vec2 share;
/// Where each nebula is, and its radius in radians.
uniform vec4 places[COUNT];
/// Which way it is stretched, and how much.
uniform vec4 stretches[COUNT];
/// Its color, and its kind: 0 a cloud, 1 torn into threads, 2 a hollow shell.
uniform vec4 colors[COUNT];

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
			mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y),
			f.z);
}

float fbm(vec3 p, int octaves) {
	float sum = 0.0;
	float size = 0.5;
	for (int i = 0; i < octaves; i++) {
		sum += size * noise(p);
		p = p * 2.03 + vec3(17.1, 9.2, 5.7);
		size *= 0.52;
	}
	return sum;
}

void fragment() {
	vec2 uv = (tile + UV) * share;
	float lon = (uv.x - 0.5) * TAU;
	float lat = (0.5 - uv.y) * PI;
	vec3 ray = vec3(cos(lat) * cos(lon), cos(lat) * sin(lon), sin(lat));
	vec3 bend = vec3(fbm(ray * 3.5, 7), fbm(ray * 3.5 + 31.0, 7), fbm(ray * 3.5 + 67.0, 7)) - 0.5;
	float billows = fbm(ray * 7.0 + bend * 3.0 + 12.0, 8);
	float threads = 1.0 - abs(2.0 * fbm(ray * 6.0 + bend * 4.5 + 90.0, 9) - 0.97);
	float dust = smoothstep(0.46, 0.66, fbm(ray * 8.0 + bend * 3.5 + 50.0, 8));
	vec3 sky = vec3(0.0);
	for (int i = 0; i < COUNT; i++) {
		float radius = places[i].w;
		// The edge is pushed in and out, more so on a large one.
		vec3 off = ray - places[i].xyz + bend * radius * 1.5;
		float along = dot(off, stretches[i].xyz);
		off += stretches[i].xyz * along * (1.0 / stretches[i].w - 1.0);
		float away = length(off) / radius;
		if (away > 1.6 || dot(ray, places[i].xyz) < 0.0) {
			continue;
		}
		float body = exp(-away * away * 2.6);
		float light;
		if (colors[i].a < 0.5) {
			light = body * (0.25 + 1.3 * smoothstep(0.28, 0.72, billows));
		} else if (colors[i].a < 1.5) {
			light = body * (0.10 + 1.25 * smoothstep(0.62, 0.99, threads) + 0.35 * billows);
		} else {
			float rim = exp(-pow((away - 0.62) / 0.20, 2.0));
			light = rim * (0.12 + 0.95 * smoothstep(0.55, 0.98, threads) + 0.35 * billows) + 0.16 * body;
		}
		sky += colors[i].rgb * light * (1.0 - 0.8 * dust * smoothstep(1.3, 0.1, away));
	}
	COLOR = vec4(clamp(sky, 0.0, 1.0), 1.0);
}
