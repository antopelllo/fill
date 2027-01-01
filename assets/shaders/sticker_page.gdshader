shader_type canvas_item;
render_mode unshaded;

// Seite im Stickerbuch: Karopapier wie im Schulheft (die Zeichnungen für Fill
// entstehen auf solchem Papier), mit Papierkorn, leicht ungleich gedrucktem
// Raster und Schatten zum Buchfalz. `spine_side` = 1.0 heißt Falz rechts
// (linke Seite), -1.0 Falz links (rechte Seite). Grundfarbe = ColorRect-Farbe.

uniform float spine_side = 1.0;
uniform float spine_shade = 0.17;
uniform float grid_spacing = 22.0;
uniform vec4 grid_color : source_color = vec4(0.50, 0.66, 0.82, 0.17);
uniform vec2 page_size = vec2(540.0, 600.0);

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
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 px = UV * page_size;
	vec3 paper = v_modulate.rgb;

	// Papierfasern und Korn.
	float fibers = noise(px * vec2(0.06, 0.5)) * 0.5 + noise(px * 0.15) * 0.5;
	float grain = hash(floor(px * 0.8));
	paper *= 0.975 + fibers * 0.03 + grain * 0.015;

	// Karoraster: dünne Linien, Druckfarbe leicht ungleichmäßig.
	vec2 cell = abs(mod(px + vec2(3.0), grid_spacing) - grid_spacing * 0.5);
	float line = smoothstep(grid_spacing * 0.5 - 1.2, grid_spacing * 0.5 - 0.2, max(cell.x, cell.y));
	float ink = grid_color.a * (0.75 + noise(px * 0.04) * 0.5);
	paper = mix(paper, grid_color.rgb, line * ink);

	// Schatten zum Falz und leichte Wölbung am Außenrand.
	float to_spine = spine_side > 0.0 ? 1.0 - UV.x : UV.x;
	float spine = 1.0 - smoothstep(0.0, 0.14, to_spine);
	paper *= 1.0 - spine * spine * spine_shade;
	float outer = 1.0 - smoothstep(0.0, 0.04, 1.0 - to_spine);
	paper *= 1.0 - outer * 0.05;
	float edge_y = 1.0 - smoothstep(0.0, 0.025, min(UV.y, 1.0 - UV.y));
	paper *= 1.0 - edge_y * 0.04;

	COLOR = vec4(paper, v_modulate.a);
}
