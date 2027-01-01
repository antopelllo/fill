shader_type canvas_item;
render_mode unshaded;

// Zerbröselnder Bruch-Effekt für die zerbrechliche Plattform in Lemon Jump:
// Die Bruchfassung bleibt kurz sichtbar und löst sich dann mit leuchtender
// Kante, kurzem Aufblitzen und kleinen Funken von unten nach oben auf.

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 edge_color : source_color = vec4(1.0, 0.87, 0.42, 1.0);
uniform vec4 flash_color : source_color = vec4(1.0, 0.98, 0.9, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 local = fract(p);
	vec2 blend = local * local * (3.0 - 2.0 * local);
	float a = hash(cell);
	float b = hash(cell + vec2(1.0, 0.0));
	float c = hash(cell + vec2(0.0, 1.0));
	float d = hash(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, blend.x), mix(c, d, blend.x), blend.y);
}

float crumble_noise(vec2 p) {
	float value = value_noise(p) * 0.58;
	value += value_noise(p * 2.17 + vec2(4.1, 1.7)) * 0.27;
	value += value_noise(p * 4.31 + vec2(9.2, 5.3)) * 0.15;
	return value;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV) * COLOR;
	if (progress <= 0.0001 && flash <= 0.0001) {
		COLOR = base;
	} else {
		float field = crumble_noise(UV * vec2(13.0, 7.0));
		float height_bias = (1.0 - UV.y) * 0.28;
		float threshold = progress * 1.65 - 0.22;
		float remaining = field + height_bias - threshold;
		float visible = smoothstep(0.0, 0.035, remaining);
		float rim = (1.0 - smoothstep(0.0, 0.11, remaining)) * smoothstep(-0.02, 0.02, remaining);
		float pulse = 0.82 + 0.18 * sin(TIME * 22.0 + field * 18.0);
		float sparkle = step(0.92, hash(floor(UV * vec2(72.0, 36.0)) + floor(TIME * 26.0)));

		vec3 color = base.rgb;
		color = mix(color, edge_color.rgb, clamp(rim * 0.9, 0.0, 1.0));
		color += edge_color.rgb * rim * 0.45 * pulse;
		color += flash_color.rgb * sparkle * rim * 0.7;
		color = mix(color, flash_color.rgb, clamp(flash, 0.0, 1.0) * 0.8);
		COLOR = vec4(color, base.a * visible);
	}
}
