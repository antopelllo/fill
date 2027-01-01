shader_type canvas_item;
render_mode unshaded;

// Wasserfarben-Übergang: Eine weiche, unregelmäßige Papierkante deckt die
// Szene ab und gibt sie anschließend wieder frei. Keine Screen-Textur.

uniform sampler2D wash_texture : hint_default_white, filter_linear, repeat_disable;
uniform float progress = 1.3;
uniform float softness : hint_range(0.02, 0.35) = 0.12;
uniform vec4 paper_color : source_color = vec4(0.925, 0.847, 0.706, 1.0);
uniform vec4 edge_color : source_color = vec4(0.816, 0.694, 0.529, 1.0);

void fragment() {
	float noise = texture(wash_texture, UV).r;
	float mask = smoothstep(progress - softness, progress + softness, noise);
	float edge = 1.0 - abs(mask * 2.0 - 1.0);
	float fiber = texture(wash_texture, UV * 9.0).r;

	vec3 color = mix(paper_color.rgb, edge_color.rgb, edge * 0.38);
	color *= 0.98 + fiber * 0.04;
	COLOR = vec4(color, mask);
}
