shader_type canvas_item;
render_mode unshaded;

// Karopapier-Himmel der Mini-Games (`PaperSky`). Die Farben kommen je nach
// Tageszeit aus GDScript; `scroll` verschiebt Raster und Papierkorn, damit
// sich das Blatt mit dem Spiel bewegt. Die Linien sind über fwidth geglättet,
// damit beim Skalieren und Scrollen nichts flimmert.

uniform vec2 view_size = vec2(1280.0, 720.0);
uniform vec2 scroll = vec2(0.0);
uniform float grid_spacing = 36.0;
uniform vec4 paper_top : source_color = vec4(1.0, 0.95, 0.85, 1.0);
uniform vec4 paper_bottom : source_color = vec4(1.0, 0.98, 0.93, 1.0);
uniform vec4 grid_color : source_color = vec4(0.47, 0.62, 0.80, 0.26);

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
	vec2 px = UV * view_size;
	vec2 p = px + scroll;
	vec3 paper = mix(paper_top.rgb, paper_bottom.rgb, smoothstep(0.0, 1.0, UV.y));

	// Papierfasern, wandern mit dem Blatt.
	float fibers = noise(p * vec2(0.05, 0.4)) * 0.5 + noise(p * 0.12) * 0.5;
	paper *= 0.975 + fibers * 0.035;

	// Karoraster: Abstand zur nächsten Linie, geglättet.
	vec2 cell = abs(mod(p, grid_spacing) - grid_spacing * 0.5);
	float dist = grid_spacing * 0.5 - max(cell.x, cell.y);
	float aa = max(fwidth(p.x), 0.35);
	float line = 1.0 - smoothstep(0.55, 0.55 + aa * 1.3, dist);
	float ink = grid_color.a * (0.8 + noise(p * 0.03) * 0.4);
	paper = mix(paper, grid_color.rgb, line * ink);

	// Leichte Abdunklung zu den Rändern, wie ein Blatt unter einer Lampe.
	vec2 centered = UV - vec2(0.5);
	paper *= 1.0 - dot(centered, centered) * 0.16;

	COLOR = vec4(paper, 1.0);
}
