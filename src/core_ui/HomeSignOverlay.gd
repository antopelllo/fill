@tool
class_name HomeSignOverlay
extends Button

const GLOW_TEXTURE := preload("res://assets/ui/home/world/glow_soft.png")
const BRUSH_DAB := preload("res://assets/ui/home/world/brush_dab.png")
const SPARKLE_TEXTURE := preload("res://assets/ui/pictures/dinge/stern.png")
const LEAF_TEXTURE := preload("res://assets/ui/home/ornament_leaf.png")
const DEFAULT_TEXT_COLOR := Color("#1F4A45")
const RESTING_GLOW := 0.11

const FX_COLOR := {
	"fill_deutsch": Color("#F3B64A"),
	"fill_englisch": Color("#7CC8E8"),
	"fill_math": Color("#E98A6A"),
	"fill_code": Color("#7FC8BC"),
	"fill_sachunterricht": Color("#8FCB72"),
	"fill_medienkompetenz": Color("#D59AEA"),
}


@export_group("Schild")
@export var sign_id: String = "":
	set(value):
		sign_id = value
		_export_changed()
@export var sign_label: String = "":
	set(value):
		sign_label = value
		_export_changed()
@export var sign_spoken_label: String = "":
	set(value):
		sign_spoken_label = value
		_export_changed()
@export var show_label: bool = false:
	set(value):
		show_label = value
		_export_changed()
@export var sign_icon: Texture2D:
	set(value):
		sign_icon = value
		_export_changed()
@export var accent_color: Color = Color("#0F4A54"):
	set(value):
		accent_color = value
		_export_changed()
@export var content_rect: Rect2 = Rect2(0, 0, 0, 0):
	set(value):
		content_rect = value
		_export_changed()
@export var medallion_rect: Rect2 = Rect2(0, 0, 0, 0):
	set(value):
		medallion_rect = value
		_export_changed()
@export var icon_rect: Rect2 = Rect2(0, 0, 0, 0):
	set(value):
		icon_rect = value
		_export_changed()
@export var icon_rect_with_label: Rect2 = Rect2(0, 0, 0, 0):
	set(value):
		icon_rect_with_label = value
		_export_changed()
@export var label_rect: Rect2 = Rect2(0, 0, 0, 0):
	set(value):
		label_rect = value
		_export_changed()
@export var label_size: int = 20:
	set(value):
		label_size = value
		_export_changed()
@export var label_rotation_degrees: float = 0.0:
	set(value):
		label_rotation_degrees = value
		_export_changed()
@export var text_color: Color = Color("#1F4A45"):
	set(value):
		text_color = value
		_export_changed()
@export var progress_rect: Rect2 = Rect2(0, 0, 0, 0):
	set(value):
		progress_rect = value
		_export_changed()
@export var hover_kind: String = "pulse":
	set(value):
		hover_kind = value
		_export_changed()
@export var custom_tooltip: String = "":
	set(value):
		custom_tooltip = value
		_export_changed()

var _config: Dictionary = {}
var _glow: TextureRect
var _content: Control
var _medallion: TextureRect
var _icon_glow: TextureRect
var _flash: TextureRect
var _icon_holder: Control
var _icon_shadow: TextureRect
var _icon: TextureRect
var _fx_layer: Control
var _label: Label
var _progress_track: Panel
var _progress_fill: Panel
var _icon_rect := Rect2()
var _hovered := false
var _is_next := false
var _hover_tween: Tween
var _glow_tween: Tween
var _label_tween: Tween
var _showcase_tween: Tween
var _showcase_glow_tween: Tween
var _flash_tween: Tween


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	focus_entered.connect(_set_hovered.bind(true))
	focus_exited.connect(_set_hovered.bind(false))
	resized.connect(_update_pivots)
	_build()
	_update_pivots()
	if _config.is_empty():
		_config = _config_from_exports()
	if not _config.is_empty():
		_apply()


func _export_changed() -> void:
	if _content == null or not is_inside_tree():
		return
	_config = _config_from_exports()
	if not _config.is_empty():
		_apply()


func _config_from_exports() -> Dictionary:
	var spoken := sign_spoken_label if not sign_spoken_label.is_empty() else sign_label
	var config := {
		"subject_id": sign_id,
		"label": sign_label,
		"spoken_label": spoken,
		"show_label": show_label,
		"icon": sign_icon,
		"accent": accent_color,
		"content_rect": content_rect if content_rect.size.x > 0.0 and content_rect.size.y > 0.0 else Rect2(Vector2.ZERO, size),
		"medallion_rect": medallion_rect,
		"icon_rect": icon_rect,
		"label_rect": label_rect,
		"label_size": label_size,
		"label_rotation_degrees": label_rotation_degrees,
		"text_color": text_color,
		"progress_rect": progress_rect,
		"hover_kind": hover_kind,
	}
	if icon_rect_with_label.size.x > 0.0 and icon_rect_with_label.size.y > 0.0:
		config["icon_rect_with_label"] = icon_rect_with_label
	if not custom_tooltip.is_empty():
		config["tooltip"] = custom_tooltip
	elif not spoken.is_empty():
		config["tooltip"] = spoken
	return config


func setup(config: Dictionary) -> void:
	_config = config.duplicate(true)
	if is_node_ready():
		_apply()
	else:
		call_deferred("_apply")


func set_progress(done: int, total: int, is_next: bool) -> void:
	if _progress_track == null:
		return
	var safe_total := maxi(1, total)
	var ratio := clampf(float(done) / float(safe_total), 0.0, 1.0)
	var rect: Rect2 = _config.get("progress_rect", Rect2())
	var has_progress := rect.size.x > 0.0 and rect.size.y > 0.0
	_progress_track.visible = has_progress
	_progress_fill.visible = has_progress and ratio > 0.0
	if has_progress:
		_progress_fill.position = Vector2.ZERO
		_progress_fill.size = Vector2(rect.size.x * ratio, rect.size.y)
	_is_next = is_next
	_update_glow()
	var label := str(_config.get("spoken_label", _config.get("label", "")))
	tooltip_text = "%s · %d/%d" % [label, mini(done, safe_total), safe_total]
	accessibility_name = "%s öffnen, %d von %d geschafft" % [label, mini(done, safe_total), safe_total]


func set_label_text(text: String, tooltip: String = "") -> void:
	# Auch in der Konfiguration ablegen: setup() wendet die Konfiguration
	# ggf. erst verzögert an und würde sonst den alten Platzhaltertext
	# wieder über den bereits berechneten Text schreiben.
	_config["label"] = text
	_config["spoken_label"] = text
	var tip := tooltip if not tooltip.is_empty() else text
	_config["tooltip"] = tip
	if _label == null:
		return
	_label.text = text
	_apply_label_font()
	tooltip_text = tip
	accessibility_name = tip


func pulse_label() -> void:
	if _label == null or not _label.visible or SaveManager.is_reduced_motion():
		return
	if _label_tween != null and _label_tween.is_valid():
		_label_tween.kill()
	_label.pivot_offset = _label.size * 0.5
	_label.scale = Vector2.ONE
	_label_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_label_tween.tween_property(_label, "scale", Vector2(1.18, 1.18), 0.22)
	_label_tween.tween_interval(0.10)
	_label_tween.tween_property(_label, "scale", Vector2.ONE, 0.22)


func reset_label_scale() -> void:
	if _label_tween != null and _label_tween.is_valid():
		_label_tween.kill()
	if _label != null:
		_label.scale = Vector2.ONE


## Spielt die große, fachspezifische Icon-Animation genau einmal ab.
## HomeView ruft das reihum für ein Schild auf, damit nie alle Icons
## gleichzeitig tanzen.
func play_showcase() -> void:
	if _icon == null or _icon.texture == null:
		pulse_label()
		return
	if SaveManager.is_reduced_motion():
		return
	cancel_showcase()
	_label.pivot_offset = _label.size * 0.5
	pulse_label()
	_icon_holder.position = _icon_rect.position
	_icon_holder.rotation = 0.0
	_icon_holder.scale = Vector2.ONE
	_icon_holder.pivot_offset = _icon_rect.size * 0.5
	_icon_glow.pivot_offset = _icon_glow.size * 0.5
	_flash.pivot_offset = _flash.size * 0.5
	z_index = 4
	_showcase_glow_tween = create_tween()
	_showcase_glow_tween.tween_property(_icon_glow, "modulate:a", 0.72, 0.18)
	_showcase_glow_tween.tween_interval(0.52)
	_showcase_glow_tween.tween_property(_icon_glow, "modulate:a", RESTING_GLOW, 0.34)
	_showcase_tween = _build_showcase_tween(str(_config.get("subject_id", "")))


func cancel_showcase() -> void:
	if _showcase_tween != null and _showcase_tween.is_valid():
		_showcase_tween.kill()
	if _showcase_glow_tween != null and _showcase_glow_tween.is_valid():
		_showcase_glow_tween.kill()
	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()
	_showcase_tween = null
	_showcase_glow_tween = null
	_flash_tween = null
	if _icon_holder != null:
		_icon_holder.position = _icon_rect.position
		_icon_holder.rotation = 0.0
		_icon_holder.scale = Vector2.ONE
	if _icon_glow != null:
		_icon_glow.modulate.a = RESTING_GLOW
	if _flash != null:
		_flash.modulate.a = 0.0
	_clear_fx()
	z_index = 0


func _build_showcase_tween(subject_id: String) -> Tween:
	var tw := create_tween()
	var base_position := _icon_rect.position
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	match subject_id:
		"fill_deutsch":
			tw.tween_callback(_spawn_fx.bind("sparkle", Vector2(-_icon_rect.size.x * 0.46, -4.0), Vector2(-3.0, -15.0)))
			tw.tween_property(_icon_holder, "scale", Vector2(1.07, 1.05), 0.16)
			tw.parallel().tween_property(_icon_holder, "rotation", -0.09, 0.16)
			tw.tween_property(_icon_holder, "rotation", 0.055, 0.22)
			tw.parallel().tween_property(_icon_holder, "scale", Vector2(1.03, 1.05), 0.22)
			tw.tween_callback(_spawn_fx.bind("sparkle", Vector2(_icon_rect.size.x * 0.44, 2.0), Vector2(4.0, -17.0)))
			tw.tween_property(_icon_holder, "rotation", 0.0, 0.20)
			tw.parallel().tween_property(_icon_holder, "scale", Vector2.ONE, 0.20)
		"fill_englisch":
			tw.tween_property(_icon_holder, "scale", Vector2(0.96, 0.96), 0.09)
			tw.tween_property(_icon_holder, "scale", Vector2(1.08, 1.08), 0.30)
			tw.parallel().tween_property(_icon_holder, "rotation", 0.04, 0.30)
			tw.tween_callback(_spawn_speech_dots)
			tw.tween_property(_icon_holder, "scale", Vector2.ONE, 0.18)
			tw.parallel().tween_property(_icon_holder, "rotation", 0.0, 0.18)
		"fill_math":
			tw.tween_callback(_spawn_fx.bind("glyph_plus", Vector2(-_icon_rect.size.x * 0.42, -2.0), Vector2(-7.0, -18.0)))
			tw.tween_property(_icon_holder, "scale", Vector2(1.08, 0.92), 0.09)
			tw.tween_property(_icon_holder, "position", base_position + Vector2(0.0, -7.0), 0.13)
			tw.parallel().tween_property(_icon_holder, "scale", Vector2(0.96, 1.06), 0.13)
			tw.tween_property(_icon_holder, "position", base_position, 0.12)
			tw.parallel().tween_property(_icon_holder, "scale", Vector2.ONE, 0.12)
			tw.tween_callback(_spawn_fx.bind("glyph_minus", Vector2(_icon_rect.size.x * 0.40, 2.0), Vector2(7.0, -15.0)))
			tw.tween_property(_icon_holder, "position", base_position + Vector2(0.0, -4.0), 0.10)
			tw.tween_property(_icon_holder, "position", base_position, 0.12)
		"fill_code":
			tw.tween_callback(_spawn_fx.bind("sparkle", Vector2(-_icon_rect.size.x * 0.40, -1.0), Vector2(-5.0, -14.0)))
			tw.tween_property(_icon_holder, "scale", Vector2(1.08, 1.03), 0.10)
			tw.parallel().tween_property(_icon_holder, "rotation", -0.06, 0.10)
			tw.tween_property(_icon_holder, "rotation", 0.055, 0.15)
			tw.parallel().tween_property(_icon_holder, "position", base_position + Vector2(0.0, -4.0), 0.15)
			tw.tween_callback(_spawn_fx.bind("sparkle", Vector2(_icon_rect.size.x * 0.40, 0.0), Vector2(5.0, -14.0)))
			tw.tween_property(_icon_holder, "rotation", -0.025, 0.11)
			tw.parallel().tween_property(_icon_holder, "position", base_position, 0.11)
			tw.tween_property(_icon_holder, "rotation", 0.0, 0.13)
			tw.parallel().tween_property(_icon_holder, "scale", Vector2.ONE, 0.13)
		"fill_sachunterricht":
			tw.tween_callback(_spawn_fx.bind("leaf", Vector2(-_icon_rect.size.x * 0.40, 2.0), Vector2(-6.0, -13.0)))
			tw.tween_property(_icon_holder, "rotation", 0.10, 0.20)
			tw.parallel().tween_property(_icon_holder, "position", base_position + Vector2(3.0, 0.0), 0.20)
			tw.parallel().tween_property(_icon_holder, "scale", Vector2(1.05, 1.05), 0.20)
			tw.tween_property(_icon_holder, "rotation", -0.065, 0.24)
			tw.parallel().tween_property(_icon_holder, "position", base_position + Vector2(-2.0, 0.0), 0.24)
			tw.tween_callback(_spawn_fx.bind("leaf", Vector2(_icon_rect.size.x * 0.38, -6.0), Vector2(5.0, -15.0)))
			tw.tween_property(_icon_holder, "rotation", 0.0, 0.20)
			tw.parallel().tween_property(_icon_holder, "position", base_position, 0.20)
			tw.parallel().tween_property(_icon_holder, "scale", Vector2.ONE, 0.20)
		"fill_medienkompetenz":
			tw.tween_property(_icon_holder, "scale", Vector2(1.08, 1.08), 0.11)
			tw.parallel().tween_property(_icon_holder, "rotation", -0.035, 0.11)
			tw.tween_callback(_flash_burst)
			tw.tween_property(_icon_holder, "scale", Vector2.ONE, 0.32)
			tw.parallel().tween_property(_icon_holder, "rotation", 0.0, 0.32)
			tw.tween_callback(_spawn_fx.bind("sparkle", Vector2(-_icon_rect.size.x * 0.44, -8.0), Vector2(-5.0, -16.0)))
		_:
			tw.tween_property(_icon_holder, "scale", Vector2(1.06, 1.06), 0.16)
			tw.tween_property(_icon_holder, "scale", Vector2.ONE, 0.20)
	tw.tween_callback(_reset_showcase_transform)
	return tw


func _reset_showcase_transform() -> void:
	if _icon_holder == null:
		return
	_icon_holder.position = _icon_rect.position
	_icon_holder.rotation = 0.0
	_icon_holder.scale = Vector2.ONE
	z_index = 0


func _spawn_speech_dots() -> void:
	for index in 3:
		var dot := Panel.new()
		var dot_size := 9.0 + float(index) * 2.0
		dot.size = Vector2(dot_size, dot_size)
		dot.position = _icon_rect.position + Vector2(_icon_rect.size.x * 0.54 + index * 8.0, _icon_rect.size.y * 0.17)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.pivot_offset = dot.size * 0.5
		var color := Color("#3F8FB5")
		dot.add_theme_stylebox_override("panel", FillTheme.rounded_style(color, int(dot_size), 0, 0))
		dot.modulate.a = 0.0
		_fx_layer.add_child(dot)
		var tw := dot.create_tween().set_parallel(true)
		tw.tween_property(dot, "position", dot.position + Vector2(4.0, -10.0), 0.62).set_delay(index * 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_property(dot, "modulate:a", 1.0, 0.14).set_delay(index * 0.08)
		tw.tween_property(dot, "modulate:a", 0.0, 0.24).set_delay(0.34 + index * 0.08)
		tw.tween_property(dot, "scale", Vector2(0.45, 0.45), 0.30).set_delay(0.34 + index * 0.08)
		tw.chain().tween_callback(dot.queue_free)


func _spawn_fx(kind: String, offset: Vector2, drift: Vector2) -> void:
	if _fx_layer == null:
		return
	var center := _icon_rect.position + _icon_rect.size * 0.5 + offset
	var color: Color = FX_COLOR.get(str(_config.get("subject_id", "")), FillTheme.LEMON)
	match kind:
		"leaf":
			var leaf := TextureRect.new()
			leaf.texture = LEAF_TEXTURE
			leaf.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			leaf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			leaf.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			leaf.size = Vector2(14, 14)
			leaf.position = center - leaf.size * 0.5
			leaf.pivot_offset = leaf.size * 0.5
			leaf.modulate = Color(0.56, 0.80, 0.44, 0.0)
			leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_fx_layer.add_child(leaf)
			var leaf_tw := leaf.create_tween().set_parallel(true)
			leaf_tw.tween_property(leaf, "position", leaf.position + drift, 0.66).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			leaf_tw.tween_property(leaf, "rotation", 0.7, 0.66).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			leaf_tw.tween_property(leaf, "modulate:a", 0.9, 0.14)
			leaf_tw.tween_property(leaf, "modulate:a", 0.0, 0.26).set_delay(0.40)
			leaf_tw.chain().tween_callback(leaf.queue_free)
		"glyph_plus", "glyph_minus", "glyph_code_left", "glyph_code_right":
			var glyph := Label.new()
			match kind:
				"glyph_plus":
					glyph.text = "+"
				"glyph_minus":
					glyph.text = "−"
				"glyph_code_left":
					glyph.text = "<"
				_:
					glyph.text = ">"
			glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			glyph.size = Vector2(28, 28)
			glyph.position = center - glyph.size * 0.5
			glyph.pivot_offset = glyph.size * 0.5
			glyph.add_theme_font_override("font", FillTheme.display_font())
			glyph.add_theme_font_size_override("font_size", 17 if kind.begins_with("glyph_code") else 19)
			glyph.add_theme_color_override("font_color", color)
			glyph.add_theme_color_override("font_shadow_color", Color(0.1, 0.2, 0.15, 0.22))
			glyph.add_theme_constant_override("shadow_offset_x", 0)
			glyph.add_theme_constant_override("shadow_offset_y", 1)
			glyph.modulate.a = 0.0
			glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_fx_layer.add_child(glyph)
			var glyph_tw := glyph.create_tween().set_parallel(true)
			glyph_tw.tween_property(glyph, "position", glyph.position + drift, 0.68).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			glyph_tw.tween_property(glyph, "scale", Vector2(1.12, 1.12), 0.20)
			glyph_tw.tween_property(glyph, "modulate:a", 1.0, 0.14)
			glyph_tw.tween_property(glyph, "modulate:a", 0.0, 0.26).set_delay(0.42)
			glyph_tw.tween_property(glyph, "scale", Vector2(0.7, 0.7), 0.30).set_delay(0.38)
			glyph_tw.chain().tween_callback(glyph.queue_free)
		_:
			var star := TextureRect.new()
			star.texture = SPARKLE_TEXTURE
			star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			star.size = Vector2(15, 15)
			star.position = center - star.size * 0.5
			star.pivot_offset = star.size * 0.5
			star.modulate = Color(color.r, color.g, color.b, 0.0)
			star.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_fx_layer.add_child(star)
			var star_tw := star.create_tween().set_parallel(true)
			star_tw.tween_property(star, "position", star.position + drift, 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			star_tw.tween_property(star, "rotation", 0.9, 0.72).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			star_tw.tween_property(star, "scale", Vector2(1.15, 1.15), 0.18)
			star_tw.tween_property(star, "modulate:a", 1.0, 0.13)
			star_tw.tween_property(star, "modulate:a", 0.0, 0.28).set_delay(0.42)
			star_tw.tween_property(star, "scale", Vector2(0.42, 0.42), 0.34).set_delay(0.38)
			star_tw.chain().tween_callback(star.queue_free)


func _flash_burst() -> void:
	if _flash == null:
		return
	_flash.modulate = Color(1.0, 0.97, 0.86, 0.0)
	_flash.scale = Vector2(0.55, 0.55)
	_flash_tween = _flash.create_tween().set_parallel(true)
	var tw := _flash_tween
	tw.tween_property(_flash, "modulate:a", 0.85, 0.06)
	tw.tween_property(_flash, "scale", Vector2(1.35, 1.35), 0.30).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(_flash, "modulate:a", 0.0, 0.26).set_delay(0.10)
	for index in 3:
		var angle := -0.9 + float(index) * 0.9
		_spawn_fx("sparkle", Vector2(cos(angle), sin(angle)) * _icon_rect.size * 0.34, Vector2(cos(angle), sin(angle) - 0.4) * 16.0)


func _clear_fx() -> void:
	if _fx_layer == null:
		return
	for child in _fx_layer.get_children():
		child.queue_free()


func _build() -> void:
	_glow = TextureRect.new()
	_glow.texture = GLOW_TEXTURE
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_glow.modulate = Color(1, 1, 1, 0)
	_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glow.offset_left = -18.0
	_glow.offset_top = -18.0
	_glow.offset_right = 18.0
	_glow.offset_bottom = 18.0
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_glow)

	_content = Control.new()
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)

	_medallion = TextureRect.new()
	_medallion.texture = BRUSH_DAB
	_medallion.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_medallion.stretch_mode = TextureRect.STRETCH_SCALE
	_medallion.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_medallion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_medallion)

	_icon_glow = TextureRect.new()
	_icon_glow.texture = GLOW_TEXTURE
	_icon_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_icon_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_icon_glow.modulate = Color(1.0, 0.96, 0.80, 0.0)
	_icon_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_icon_glow)

	_flash = TextureRect.new()
	_flash.texture = GLOW_TEXTURE
	_flash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_flash.stretch_mode = TextureRect.STRETCH_SCALE
	_flash.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_flash.modulate = Color(1, 1, 1, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_flash)

	_icon_holder = Control.new()
	_icon_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_icon_holder)

	_icon_shadow = TextureRect.new()
	_icon_shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon_shadow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_icon_shadow.modulate = Color(0.12, 0.18, 0.14, 0.26)
	_icon_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_icon_shadow.offset_left = 2.0
	_icon_shadow.offset_top = 3.0
	_icon_shadow.offset_right = 2.0
	_icon_shadow.offset_bottom = 3.0
	_icon_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon_holder.add_child(_icon_shadow)

	_icon = TextureRect.new()
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_icon_holder.add_child(_icon)

	_fx_layer = Control.new()
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_fx_layer)

	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_label.clip_text = false
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_label)

	_progress_track = Panel.new()
	_progress_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_progress_track)
	_progress_fill = Panel.new()
	_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_track.add_child(_progress_fill)


func _apply() -> void:
	if _config.is_empty() or _content == null:
		return
	var size_value: Vector2 = _config.get("size", size)
	if _config.has("size"):
		custom_minimum_size = size_value
		size = size_value

	var accent: Color = _config.get("accent", FillTheme.TEAL_DEEP)
	var content_rect: Rect2 = _config.get("content_rect", Rect2(Vector2.ZERO, size_value))
	_content.pivot_offset = content_rect.position + content_rect.size * 0.5
	_content.rotation = 0.0

	var medallion_rect: Rect2 = _config.get("medallion_rect", Rect2())
	_medallion.visible = medallion_rect.size.x > 0.0 and medallion_rect.size.y > 0.0
	_medallion.position = medallion_rect.position
	_medallion.size = medallion_rect.size
	_medallion.modulate = Color(accent.r, accent.g, accent.b, 0.96)

	var label_rect: Rect2 = _config.get("label_rect", Rect2())
	var show_label := bool(_config.get("show_label", true)) and label_rect.size.x > 0.0 and label_rect.size.y > 0.0

	var icon_value: Variant = _config.get("icon", null)
	var has_icon := icon_value is Texture2D
	_icon.texture = icon_value if has_icon else null
	_icon_shadow.texture = icon_value if has_icon else null
	# Mit eingeblendetem Titel wird das kompaktere Icon-Rechteck benutzt;
	# so lässt sich die Beschriftung jederzeit ohne Überlappung zurückholen.
	var icon_rect_key := "icon_rect_with_label" if show_label and _config.has("icon_rect_with_label") else "icon_rect"
	_icon_rect = _config.get(icon_rect_key, Rect2())
	if _icon_rect.size.x <= 0.0 or _icon_rect.size.y <= 0.0:
		_icon_rect = Rect2(Vector2.ZERO, Vector2.ZERO)
	_icon_holder.visible = has_icon and _icon_rect.size.x > 0.0 and _icon_rect.size.y > 0.0
	_icon_holder.position = _icon_rect.position
	_icon_holder.size = _icon_rect.size
	_icon_holder.pivot_offset = _icon_rect.size * 0.5
	_icon_glow.visible = _icon_holder.visible
	_flash.visible = _icon_holder.visible
	var glow_side := maxf(_icon_rect.size.x, _icon_rect.size.y) * 1.62
	_icon_glow.position = _icon_rect.position + (_icon_rect.size - Vector2(glow_side, glow_side)) * 0.5
	_icon_glow.size = Vector2(glow_side, glow_side)
	_icon_glow.modulate = Color(1.0, 0.96, 0.80, RESTING_GLOW)
	var flash_side := maxf(_icon_rect.size.x, _icon_rect.size.y) * 2.15
	_flash.position = _icon_rect.position + (_icon_rect.size - Vector2(flash_side, flash_side)) * 0.5
	_flash.size = Vector2(flash_side, flash_side)
	_flash.modulate = Color(1, 1, 1, 0)

	_label.position = label_rect.position
	_label.size = label_rect.size
	_label.visible = show_label
	_label.rotation_degrees = float(_config.get("label_rotation_degrees", 0.0))
	_label.text = str(_config.get("label", ""))
	_label.add_theme_font_override("font", FillTheme.display_font())
	_apply_label_font()
	_label.add_theme_color_override("font_color", _config.get("text_color", DEFAULT_TEXT_COLOR))
	_label.add_theme_color_override("font_shadow_color", Color(0.08, 0.10, 0.07, 0.18))
	_label.add_theme_constant_override("shadow_offset_x", 0)
	_label.add_theme_constant_override("shadow_offset_y", 1)
	_label.add_theme_constant_override("outline_size", 0)

	var progress_rect: Rect2 = _config.get("progress_rect", Rect2())
	var has_progress := progress_rect.size.x > 0.0 and progress_rect.size.y > 0.0
	_progress_track.visible = has_progress
	_progress_fill.visible = has_progress
	_progress_track.position = progress_rect.position
	_progress_track.size = progress_rect.size
	_progress_fill.position = Vector2.ZERO
	_progress_fill.size = Vector2(0, progress_rect.size.y)
	# Der Balken dreht sich um denselben Punkt wie die Schrift (Mitte des
	# Label-Rechtecks), damit er bei gedrehten Schildern exakt parallel
	# unter dem Text sitzt und links/rechts gleich weit übersteht.
	var rotation_degrees_value := float(_config.get("label_rotation_degrees", 0.0))
	_progress_track.rotation_degrees = rotation_degrees_value
	if rotation_degrees_value != 0.0 and label_rect.size.x > 0.0 and label_rect.size.y > 0.0:
		var label_center := label_rect.position + label_rect.size * 0.5
		_progress_track.pivot_offset = label_center - progress_rect.position
	else:
		_progress_track.pivot_offset = progress_rect.size * 0.5
	if has_progress:
		_progress_track.add_theme_stylebox_override(
			"panel",
			FillTheme.rounded_style(Color(accent.r, accent.g, accent.b, 0.20), 2, 0, 0)
		)
		_progress_fill.add_theme_stylebox_override(
			"panel",
			FillTheme.rounded_style(accent, 2, 0, 0)
		)

	tooltip_text = str(_config.get("tooltip", _config.get("spoken_label", _config.get("label", ""))))
	accessibility_name = tooltip_text
	_update_pivots()
	_update_glow()


func _apply_label_font() -> void:
	if _label == null:
		return
	var font := FillTheme.display_font()
	var text := _label.text
	var max_size := int(_config.get("label_size", 20))
	var content_rect: Rect2 = _config.get("icon_rect", _config.get("content_rect", Rect2(Vector2.ZERO, size)))
	var face_width := maxf(1.0, _config.get("label_rect", content_rect).size.x)
	var fitted := max_size
	while fitted > 12:
		var measured := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fitted).x
		if measured * 1.22 <= face_width:
			break
		fitted -= 1
	_label.add_theme_font_size_override("font_size", fitted)


func _update_pivots() -> void:
	pivot_offset = size * 0.5
	if _icon_holder != null:
		_icon_holder.pivot_offset = _icon_rect.size * 0.5
	if _icon_glow != null:
		_icon_glow.pivot_offset = _icon_glow.size * 0.5
	if _flash != null:
		_flash.pivot_offset = _flash.size * 0.5
	if _label != null:
		_label.pivot_offset = _label.size * 0.5
	if _content != null:
		var content_rect: Rect2 = _config.get("content_rect", Rect2(Vector2.ZERO, size))
		_content.pivot_offset = content_rect.position + content_rect.size * 0.5


func _update_glow() -> void:
	if _glow == null:
		return
	var target := 0.0
	if _hovered:
		target = 0.42
	elif _is_next:
		target = 0.20
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()
	if Engine.is_editor_hint() or not is_inside_tree():
		_glow.modulate.a = target
		return
	_glow_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_glow_tween.tween_property(_glow, "modulate:a", target, 0.18)


func _set_hovered(hovered: bool) -> void:
	if _hovered == hovered:
		return
	_hovered = hovered
	_update_glow()
	if hovered:
		_start_hover_animation()
	else:
		_stop_hover_animation()


func _start_hover_animation() -> void:
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	if _icon == null or not _icon.visible:
		return
	var kind := str(_config.get("hover_kind", "pulse"))
	match kind:
		"swing":
			_hover_tween = create_tween().set_loops()
			_hover_tween.tween_property(_content, "scale", Vector2(1.025, 1.025), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_hover_tween.tween_property(_content, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"spin":
			_hover_tween = create_tween().set_loops()
			_hover_tween.tween_property(_icon, "rotation", 0.22, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_hover_tween.tween_property(_icon, "rotation", 0.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"glint":
			_hover_tween = create_tween().set_loops()
			_hover_tween.tween_property(_icon, "modulate", Color(1.35, 1.25, 0.9, 1), 0.35)
			_hover_tween.tween_property(_icon, "modulate", Color.WHITE, 0.55)
		_:
			_hover_tween = create_tween().set_loops()
			_hover_tween.tween_property(_icon, "scale", Vector2(1.08, 1.08), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_hover_tween.tween_property(_icon, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _stop_hover_animation() -> void:
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	if _content != null:
		_content.scale = Vector2.ONE
	if _icon != null:
		_icon.rotation = 0.0
		_icon.scale = Vector2.ONE
		_icon.modulate = Color.WHITE
