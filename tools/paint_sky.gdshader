shader_type canvas_item;
// Paints the sky behind the maps for tools/paint_sky.gd. Longitude runs across and latitude up, both along the galaxy. R: starlight, G: dust, B: warmth.
float hash(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float noise(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(hash(i), hash(i + vec3(1,0,0)), f.x), mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x), mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p, int n) { float s = 0.0; float a = 0.5; for (int i = 0; i < n; i++) { s += a * noise(p); p = p * 2.03 + vec3(17.1, 9.2, 5.7); a *= 0.52; } return s; }
uniform vec2 tile; uniform vec2 share;
void fragment() {
	vec2 uv = (tile + UV) * share;
	float lon = (uv.x - 0.5) * TAU; float lat = (0.5 - uv.y) * PI;
	vec3 d = vec3(cos(lat) * cos(lon), cos(lat) * sin(lon), sin(lat));
	vec3 warp = vec3(fbm(d * 4.0, 6), fbm(d * 4.0 + 31.0, 6), fbm(d * 4.0 + 67.0, 6)) - 0.5;
	float b = lat + (fbm(d * 1.7 + 5.0, 3) - 0.5) * 0.10;
	float center = exp(-lon * lon / 0.60);
	float uneven = fbm(d * 3.1 + 40.0, 4);
	float width = 0.075 + 0.085 * center + 0.07 * uneven;
	float band = exp(-pow(abs(b) / width, 1.5));
	float clouds = fbm(d * vec3(9.0, 9.0, 16.0) + warp * 1.4, 8);
	float light = band * (0.42 + 0.58 * center) * (0.35 + 1.25 * smoothstep(0.25, 0.75, clouds));
	light += exp(-abs(b) / 0.30) * 0.10 * (0.5 + clouds);
	light += exp(-(lon * lon / 0.05 + b * b / 0.012)) * 0.28;
	// Dark lanes down the middle, torn into threads.
	float lane_b = b + (fbm(d * 5.0 + 12.0, 6) - 0.5) * 0.13 + 0.012;
	float ridge = 1.0 - abs(2.0 * fbm(d * vec3(8.0, 8.0, 20.0) + warp * 2.4 + 90.0, 9) - 0.97);
	float dust = smoothstep(0.62, 0.98, ridge) * exp(-lane_b * lane_b / 0.0075);
	dust = max(dust, 0.9 * exp(-lane_b * lane_b / 0.0007) * smoothstep(0.30, 0.62, fbm(d * 10.0 + warp * 2.0 + 7.0, 8)));
	dust = max(dust, 0.5 * smoothstep(0.80, 1.0, ridge) * exp(-b * b / 0.03));
	COLOR = vec4(clamp(light, 0.0, 1.0), clamp(dust, 0.0, 1.0), clamp(center * band * 0.9 + 0.35 * dust * band, 0.0, 1.0), 1.0);
}
