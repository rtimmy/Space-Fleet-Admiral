shader_type canvas_item;
render_mode blend_add;
// A painting far behind the title screen's sector. Only its light is added to the sky, so the nebulae
// and stars drift in front of it. It fades out toward the menu and the other edges.

uniform sampler2D painting : filter_linear_mipmap, repeat_disable;
/// Width over height, of the painting and of the screen.
uniform float painting_aspect = 1.765;
uniform float aspect = 1.6;
/// Where its left edge lies and how tall it is, in heights of the screen.
uniform float shift = 0.2;
uniform float tall = 1.0;
uniform float strength = 0.4;
/// Where the menu's side is dark, and where the painting is fully there, in heights too.
uniform float dark_until = 0.32;
uniform float clear_from = 0.8;
/// How many screen pixels each scanline takes up, gap included, as in the sky.
uniform float line_step = 4.0;
uniform vec3 shadow = vec3(0.012, 0.035, 0.065);
uniform vec3 middle = vec3(0.20, 0.42, 0.60);
uniform vec3 light = vec3(0.72, 0.86, 0.96);

void fragment() {
	// A very wide screen needs a larger painting to reach its right edge.
	float height = max(tall, (aspect - shift) / painting_aspect);
	vec2 at = vec2((UV.x * aspect - shift) / (height * painting_aspect), UV.y / height);
	float gray = dot(texture(painting, at).rgb, vec3(0.299, 0.587, 0.114));
	// Black adds nothing, so dark figures stand out only against what is lit behind them.
	vec3 color = mix(vec3(0.0), middle, smoothstep(0.02, 0.6, pow(gray, 0.8)));
	color = mix(color, light, smoothstep(0.5, 1.0, gray));
	float mask = smoothstep(dark_until, clear_from, UV.x * aspect) * smoothstep(0.0, 0.12, at.x);
	mask *= smoothstep(1.0, 0.6, UV.y) * smoothstep(1.0, 0.85, at.y) * mix(0.6, 1.0, smoothstep(0.0, 0.2, UV.y));
	mask *= 1.0 - 0.35 * step(line_step * 0.5, mod(FRAGCOORD.y, line_step));
	COLOR = vec4(color * strength * mask, COLOR.a);
}
