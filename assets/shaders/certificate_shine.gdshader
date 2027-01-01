shader_type canvas_item;
render_mode unshaded;

// Goldener Lichtstreifen für das Zertifikat. Wird nur auf dem Hintergrund
// verwendet, damit Texte und das Siegel unangetastet bleiben.

uniform sampler2D grain_texture : hint_default_white, filter_linear, repeat_enable;
uniform float grain_strength : hint_range(0.0, 0.05) = 0.015;
uniform float grain_scale : hint_range(1.0, 24.0) = 6.0;
uniform float shine_position = -0.4;
uniform float shine_width : hint_range(0.01, 0.35) = 0.09;
uniform float shine_strength : hint_range(0.0, 0.5) = 0.32;
uniform vec4 shine_color : source_color = vec4(1.0, 0.92, 0.55, 1.0);
uniform float vignette_strength : hint_range(0.0, 0.25) = 0.035;

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float grain = texture(grain_texture, UV * grain_scale).r;
	vec3 color = base.rgb * mix(1.0 - grain_strength, 1.0 + grain_strength, grain);

	float diagonal = (UV.x + UV.y) * 0.5;
	float lower = smoothstep(shine_position - shine_width, shine_position, diagonal);
	float upper = 1.0 - smoothstep(shine_position, shine_position + shine_width, diagonal);
	float band = lower * upper;
	color = mix(color, shine_color.rgb, band * shine_strength);

	float core_width = shine_width * 0.34;
	float core_lower = smoothstep(shine_position - core_width, shine_position, diagonal);
	float core_upper = 1.0 - smoothstep(shine_position, shine_position + core_width, diagonal);
	color = mix(color, vec3(1.0, 0.97, 0.82), core_lower * core_upper * 0.14);

	vec2 centered = UV - vec2(0.5);
	float vignette = smoothstep(0.34, 0.82, length(centered) * 1.25);
	color *= 1.0 - vignette * vignette_strength;

	COLOR = vec4(color, base.a);
}
