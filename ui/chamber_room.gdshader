shader_type canvas_item;
// A gray painting of a council chamber in three tones, kept dim enough to sit behind the
// council's panel. The floor is dimmed further. The council screen sets the tones: the portraits'
// navy to pale blue in the center, shifting with the state's alignment.

uniform float strength = 0.62;
uniform vec3 shadow = vec3(0.012, 0.035, 0.065);
uniform vec3 middle = vec3(0.20, 0.42, 0.60);
uniform vec3 light = vec3(0.72, 0.86, 0.96);

void fragment() {
	float gray = pow(texture(TEXTURE, UV).r, 0.8);
	vec3 color = mix(shadow, middle, smoothstep(0.03, 0.6, gray));
	color = mix(color, light, smoothstep(0.5, 1.0, gray));
	float lit = strength * mix(1.0, 0.45, smoothstep(0.5, 0.9, UV.y));
	COLOR = vec4(mix(shadow, color, lit), 1.0);
}
