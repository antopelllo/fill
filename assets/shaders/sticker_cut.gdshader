shader_type canvas_item;
render_mode unshaded;

// Sticker mit weißem Stanzrand und Schlagschatten, wie ein echter Aufkleber.
// Die Sticker-Bilder reichen fast bis an den Rand. Deshalb wird das Motiv
// um `pad` verkleinert, damit Rand und Schatten Platz haben.

uniform float pad = 0.09;
uniform float border = 0.032;
uniform vec4 border_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 shadow_color : source_color = vec4(0.30, 0.22, 0.10, 0.32);
uniform vec2 shadow_offset = vec2(0.012, 0.022);
uniform float shine = 0.0;
// Glitzer-Sticker: langsamer Regenbogen-Schimmer für seltene Sticker.
uniform float holo = 0.0;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

vec2 art_uv(vec2 uv) {
	return (uv - vec2(pad)) / (1.0 - 2.0 * pad);
}

float inside(vec2 a) {
	return step(0.0, a.x) * step(0.0, a.y) * step(a.x, 1.0) * step(a.y, 1.0);
}

void fragment() {
	vec2 a = art_uv(UV);
	vec4 base = texture(TEXTURE, a) * inside(a);
	float outline_alpha = base.a;
	vec2 s = art_uv(UV - shadow_offset);
	float shadow_alpha = texture(TEXTURE, s).a * inside(s);
	for (int i = 0; i < 16; i++) {
		float angle = float(i) * 0.392699;
		vec2 dir = vec2(cos(angle), sin(angle)) * border / (1.0 - 2.0 * pad);
		vec2 o1 = a + dir;
		vec2 o2 = a + dir * 0.5;
		outline_alpha = max(outline_alpha, texture(TEXTURE, o1).a * inside(o1));
		outline_alpha = max(outline_alpha, texture(TEXTURE, o2).a * inside(o2));
		vec2 s1 = s + dir;
		shadow_alpha = max(shadow_alpha, texture(TEXTURE, s1).a * inside(s1));
	}
	float outline = smoothstep(0.15, 0.55, outline_alpha);
	float shadow = smoothstep(0.1, 0.6, shadow_alpha) * shadow_color.a;

	vec3 color = mix(shadow_color.rgb, border_color.rgb, outline);
	float alpha = max(shadow, outline);

	vec3 motif = base.rgb;
	if (shine > 0.0) {
		float sweep = fract(UV.x * 0.7 + UV.y * 0.45 - TIME * 0.55);
		float band = smoothstep(0.42, 0.52, sweep) * (1.0 - smoothstep(0.52, 0.64, sweep));
		motif += vec3(1.0, 0.93, 0.55) * band * 0.55 * shine;
	}
	if (holo > 0.0) {
		float wave = UV.x * 1.3 + UV.y * 0.8 + sin(TIME * 0.7) * 0.35;
		vec3 rainbow = 0.5 + 0.5 * cos(6.2831 * (wave + vec3(0.0, 0.33, 0.67)));
		float glint = pow(max(0.0, sin(wave * 9.0 - TIME * 1.6)), 6.0);
		motif = mix(motif, motif * 0.75 + rainbow * 0.4, 0.22 * holo);
		motif += vec3(1.0) * glint * 0.25 * holo;
	}
	color = mix(color, motif, base.a);
	alpha = max(alpha, base.a);
	COLOR = vec4(color, alpha) * v_modulate;
}
