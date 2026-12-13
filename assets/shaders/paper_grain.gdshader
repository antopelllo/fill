shader_type canvas_item;
render_mode unshaded;

// Sehr dezentes Papierkorn für große Wasserfarben-Hintergründe.
// Keine Screen-Textur, keine Schleifen: eine kleine gekachelte Rauschtextur
// und eine optionale, weiche Vignette.

uniform sampler2D grain_texture : hint_default_white, filter_linear, repeat_enable;
uniform float grain_strength : hint_range(0.0, 0.15) = 0.02;
uniform float grain_scale : hint_range(1.0, 24.0) = 7.0;
uniform float vignette_strength : hint_range(0.0, 0.25) = 0.04;
uniform vec4 grain_tint : source_color = vec4(1.0, 0.985, 0.95, 1.0);

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float grain = texture(grain_texture, UV * grain_scale).r;
	float shade = mix(1.0 - grain_strength, 1.0 + grain_strength, grain);
	vec3 color = base.rgb * shade;
	color = mix(color, color * grain_tint.rgb, 0.18);

	vec2 centered = UV - vec2(0.5);
	float vignette = smoothstep(0.34, 0.82, length(centered) * 1.25);
	color *= 1.0 - vignette * vignette_strength;

	COLOR = vec4(color, base.a);
}
