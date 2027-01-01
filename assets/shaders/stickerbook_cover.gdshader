shader_type canvas_item;
render_mode unshaded;

// Pappeinband des Stickerbuchs: Graupappe/Kraftpapier mit Fasern, Flecken und
// abgestoßenen, dunkleren Kanten. Grundfarbe = ColorRect-Farbe.

uniform vec2 cover_size = vec2(1150.0, 620.0);
uniform float corner_radius = 22.0;

varying vec4 v_modulate;

void vertex() {
	v_modulate = COLOR;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 px = UV * cover_size;
	// Abgerundete Ecken.
	vec2 q = abs(px - cover_size * 0.5) - (cover_size * 0.5 - vec2(corner_radius));
	float dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - corner_radius;
	float mask = 1.0 - smoothstep(-1.0, 0.5, dist);

	vec3 color = v_modulate.rgb;
	float blotch = noise(px * 0.012) * 0.6 + noise(px * 0.04) * 0.4;
	color *= 0.9 + blotch * 0.14;
	float fibers = noise(px * vec2(0.9, 0.08));
	color *= 0.97 + fibers * 0.05;
	color += (hash(floor(px)) - 0.5) * 0.035;
	// Dunklere, abgegriffene Kante.
	float edge = 1.0 - smoothstep(0.0, 14.0, -dist);
	color *= 1.0 - edge * 0.22;

	COLOR = vec4(color, v_modulate.a * mask);
}
