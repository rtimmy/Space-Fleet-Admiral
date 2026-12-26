shader_type canvas_item;
// A gray portrait shown as if on the console: deep navy to pale blue in the center, shifting
// with the state's alignment, with faint scanlines.

uniform float side = 44.0;
uniform vec3 shadow = vec3(0.012, 0.035, 0.065);
uniform vec3 middle = vec3(0.20, 0.42, 0.60);
uniform vec3 light = vec3(0.72, 0.86, 0.96);
uniform vec3 edge = vec3(0.17, 0.33, 0.48);

void fragment() {
	float gray = pow(min(texture(TEXTURE, UV).r * 1.3, 1.0), 0.75);
	vec3 color = mix(shadow, middle, smoothstep(0.03, 0.6, gray));
	color = mix(color, light, smoothstep(0.5, 1.0, gray));
	color *= 1.0 - 0.08 * step(2.0, mod(floor(UV.y * side), 3.0));
	vec2 inset = min(UV, 1.0 - UV) * side;
	COLOR = vec4(min(inset.x, inset.y) < 1.0 ? edge : color, 1.0);
}
