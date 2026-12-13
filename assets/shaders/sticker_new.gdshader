shader_type canvas_item;
render_mode unshaded;

uniform float speed = 0.55;
uniform vec4 shine_color : source_color = vec4(1.0, 0.93, 0.55, 1.0);

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float visible = step(0.02, base.a);
	float sweep = fract(UV.x * 0.7 + UV.y * 0.45 - TIME * speed);
	float band = smoothstep(0.42, 0.52, sweep) * (1.0 - smoothstep(0.52, 0.64, sweep));
	float pulse = 0.5 + 0.5 * sin(TIME * 3.4);
	vec3 color = base.rgb + shine_color.rgb * band * 0.55 * visible;
	color = mix(color, color * 1.12 + vec3(0.035, 0.03, 0.0), pulse * 0.45 * visible);
	COLOR = vec4(color, base.a);
}
