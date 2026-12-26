shader_type canvas_item;
// The sky behind the maps: the Milky Way and faint stars, infinitely far away, under scanlines.
// The painting holds starlight in red, dust in green and warmth in blue, laid out along the galaxy.

uniform sampler2D milky_way : filter_linear, repeat_enable;
/// Turns a direction seen by the camera into one along the galaxy.
uniform mat3 to_galaxy;
/// The size of the view, and how far the eye is from it, in screen pixels.
uniform vec2 view = vec2(1100.0, 830.0);
uniform float focal = 900.0;
/// How many screen pixels each scanline takes up, gap included.
uniform float line_step = 4.0;
uniform vec3 ground : source_color = vec3(0.02, 0.043, 0.078);
uniform vec3 cool = vec3(0.36, 0.56, 0.88);
uniform vec3 warm = vec3(0.74, 0.66, 0.72);
uniform float glow = 0.26;
uniform float star_light = 0.42;
uniform float line_depth = 0.30;

float random(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

// Stars on the faces of a cube around the eye, at most one to a cell and clear of its edges.
float stars(vec3 ray, float cells, float share) {
	vec3 size = abs(ray);
	float side = size.x > size.y && size.x > size.z ? 0.0 : size.y > size.z ? 1.0 : 2.0;
	vec3 facing = side == 0.0 ? ray.yzx : side == 1.0 ? ray.zxy : ray;
	vec2 place = facing.xy / abs(facing.z) * cells;
	vec3 cell = vec3(floor(place), side * 2.0 + step(0.0, facing.z) + cells);
	float chance = random(cell);
	if (chance > share) {
		return 0.0;
	}
	vec2 at = 0.2 + 0.6 * vec2(random(cell + 11.3), random(cell + 27.9));
	float away = length(fract(place) - at) / cells * focal;
	float bright = pow(random(cell + 53.1), 5.0);
	return (0.25 + bright) * smoothstep(1.3 + bright * 0.5, 0.2, away);
}

void fragment() {
	vec2 at = (UV - 0.5) * view;
	vec3 ray = normalize(to_galaxy * vec3(at.x, -at.y, -focal));
	vec3 sky = texture(milky_way, vec2(atan(ray.y, ray.x) / TAU + 0.5, 0.5 - asin(clamp(ray.z, -1.0, 1.0)) / PI)).rgb;
	float light = sky.r * (1.0 - 0.85 * sky.g);
	vec3 color = ground * 0.8 + mix(cool, warm, sky.b) * light * glow;
	float seen = stars(ray, 34.0, 0.30) + 0.7 * stars(ray, 90.0, 0.06 + 0.8 * light);
	color += mix(vec3(0.75, 0.86, 1.0), vec3(1.0, 0.88, 0.75), sky.b) * seen * star_light;
	color *= 1.0 - line_depth * step(line_step * 0.5, mod(FRAGCOORD.y, line_step));
	// Hides the steps between such dark shades.
	color += (random(vec3(FRAGCOORD.xy, 1.0)) - 0.5) / 255.0;
	COLOR = vec4(color, 1.0);
}
