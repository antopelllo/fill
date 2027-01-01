shader_type canvas_item;
render_mode unshaded;

// Goldener Lichtstreifen über einem gezeichneten Papierzettel („Meine
// Lektionen“). Zeichnet nur den Streifen selbst, der Zettel darunter bleibt
// unverändert.

uniform float shine_position = -0.4;
uniform float shine_width : hint_range(0.01, 0.35) = 0.09;
uniform float shine_strength : hint_range(0.0, 0.8) = 0.38;
uniform vec4 shine_color : source_color = vec4(1.0, 0.88, 0.45, 1.0);

void fragment() {
	float diagonal = (UV.x + UV.y) * 0.5;
	float lower = smoothstep(shine_position - shine_width, shine_position, diagonal);
	float upper = 1.0 - smoothstep(shine_position, shine_position + shine_width, diagonal);
	float core = shine_width * 0.34;
	float core_band = smoothstep(shine_position - core, shine_position, diagonal)
		* (1.0 - smoothstep(shine_position, shine_position + core, diagonal));
	vec3 color = mix(shine_color.rgb, vec3(1.0, 0.97, 0.82), core_band * 0.5);
	COLOR = vec4(color, lower * upper * shine_strength);
}
