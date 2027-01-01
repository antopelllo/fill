class_name PaperEffects
extends RefCounted

## Gemeinsame, prozedural erzeugte Texturen und Materialien für die wenigen
## Wasserfarben-Shader. Die Texturen sind klein und werden nur einmal erzeugt.

const GRAIN_SHADER := preload("res://assets/shaders/paper_grain.gdshader")
const CERTIFICATE_SHADER := preload("res://assets/shaders/certificate_shine.gdshader")
const REVEAL_SHADER := preload("res://assets/shaders/watercolor_reveal.gdshader")

static var _grain_texture: Texture2D
static var _wash_texture: Texture2D


static func grain_texture() -> Texture2D:
	if _grain_texture == null:
		_grain_texture = _make_noise_texture(64, 0.32, 2, 20261210)
	return _grain_texture


static func wash_texture() -> Texture2D:
	if _wash_texture == null:
		_wash_texture = _make_noise_texture(128, 0.035, 4, 20261211)
	return _wash_texture


static func make_grain_material(strength: float = 0.02, scale: float = 7.0, vignette: float = 0.04) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = GRAIN_SHADER
	material.set_shader_parameter("grain_texture", grain_texture())
	material.set_shader_parameter("grain_strength", strength)
	material.set_shader_parameter("grain_scale", scale)
	material.set_shader_parameter("vignette_strength", vignette)
	return material


static func make_certificate_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = CERTIFICATE_SHADER
	material.set_shader_parameter("grain_texture", grain_texture())
	material.set_shader_parameter("grain_strength", 0.015)
	material.set_shader_parameter("grain_scale", 6.0)
	material.set_shader_parameter("shine_position", -0.4)
	material.set_shader_parameter("shine_strength", 0.32)
	material.set_shader_parameter("vignette_strength", 0.035)
	return material


static func make_reveal_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = REVEAL_SHADER
	material.set_shader_parameter("wash_texture", wash_texture())
	material.set_shader_parameter("progress", 1.3)
	return material


static func _make_noise_texture(size: int, frequency: float, octaves: int, seed_value: int) -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = frequency
	noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	noise.fractal_octaves = octaves
	noise.fractal_gain = 0.55
	noise.fractal_lacunarity = 2.0

	var image := Image.create(size, size, false, Image.FORMAT_L8)
	for y in size:
		for x in size:
			var value := clampf(noise.get_noise_2d(float(x), float(y)) * 0.5 + 0.5, 0.0, 1.0)
			image.set_pixel(x, y, Color(value, value, value, 1.0))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
