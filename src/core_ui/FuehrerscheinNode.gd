class_name FuehrerscheinNode
extends Button

const BASE_DONE := "res://assets/ui/fuehrerschein/node_current.png"
const BASE_CURRENT := "res://assets/ui/fuehrerschein/node_exam.png"
const BASE_OPEN := "res://assets/ui/fuehrerschein/node_paper.png"
const ICON_DIR := "res://assets/ui/fuehrerschein/icons/"
const CHECK_BADGE := preload("res://assets/ui/fuehrerschein/badges/check.png")
const LOCK_BADGE := preload("res://assets/ui/fuehrerschein/badges/lock.png")
const LEAF_SPRIG := preload("res://assets/ui/fuehrerschein/decor/leaf_sprig.png")
const NODE_GLOW := preload("res://assets/ui/fuehrerschein/decor/node_glow.png")
const NUMBER_PLATE := preload("res://assets/ui/fuehrerschein/decor/nummernschild.png")

var _glow: TextureRect
var _leaf: TextureRect
var _base: TextureRect
var _icon_back: Panel
var _icon: TextureRect
var _number: Label
var _badge: TextureRect
var _stars: Label
var _data: Dictionary = {}
var _pulse: Tween
var _built := false


func _ready() -> void:
	_ensure_built()
	_apply()


func setup(data: Dictionary) -> void:
	_data = data
	_ensure_built()
	_apply()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	custom_minimum_size = Vector2(104, 104)
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
	add_theme_stylebox_override("focus", FillTheme.focus_style(48))
	_glow = TextureRect.new()
	_glow.position = Vector2(-44, -44)
	_glow.size = Vector2(192, 192)
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_glow.texture = NODE_GLOW
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.visible = false
	add_child(_glow)
	# Blattwerk um 90° nach links gedreht unter dem Knoten.
	_leaf = TextureRect.new()
	_leaf.position = Vector2(13, 78)
	_leaf.size = Vector2(78, 52)
	_leaf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_leaf.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_leaf.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_leaf.texture = LEAF_SPRIG
	_leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_leaf.visible = false
	add_child(_leaf)
	_base = TextureRect.new()
	_base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_base.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_base.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_base)
	_icon_back = Panel.new()
	_icon_back.position = Vector2(22, 22)
	_icon_back.size = Vector2(60, 60)
	_icon_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon_back.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color(1.0, 0.99, 0.95, 0.68), 30, 0, 0))
	_icon_back.visible = false
	add_child(_icon_back)
	_icon = TextureRect.new()
	_icon.position = Vector2(24, 24)
	_icon.size = Vector2(56, 56)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon)
	# Handgezeichnetes Nummernschild als Hintergrund für die Modulnummer.
	_number = Label.new()
	_number.position = Vector2(30.5, 77)
	_number.size = Vector2(43, 21)
	_number.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_number.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_number.visible = false
	add_child(_number)
	_badge = TextureRect.new()
	_badge.size = Vector2(30, 30)
	_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_badge.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.visible = false
	add_child(_badge)
	_stars = Label.new()
	_stars.position = Vector2(10, 98)
	_stars.size = Vector2(84, 22)
	_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stars.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stars.add_theme_font_override("font", FillTheme.bold_font())
	_stars.add_theme_font_size_override("font_size", 13)
	_stars.add_theme_color_override("font_color", Color("#7A5200"))
	_stars.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color(1.0, 0.97, 0.82, 0.95), 11, 4, 0))
	_stars.visible = false
	add_child(_stars)
	resized.connect(_update_pivot)
	_update_pivot()


func _update_pivot() -> void:
	pivot_offset = size * 0.5


func _apply() -> void:
	if not _built or _data.is_empty():
		return
	_kill_pulse()
	var state := str(_data.get("state", "open"))
	var title := str(_data.get("title", "Modul"))
	var index := int(_data.get("index", -1))
	var icon_key := str(_data.get("icon", ""))
	var base_path := BASE_OPEN
	var state_text := ""
	_glow.visible = false
	_leaf.visible = false
	_icon_back.visible = false
	_number.visible = false
	_badge.visible = false
	var stars_text := str(_data.get("stars_text", ""))
	_stars.text = stars_text
	_stars.visible = not stars_text.is_empty()
	_icon.modulate = Color.WHITE
	modulate = Color.WHITE
	disabled = false
	_badge.position = Vector2(72, 2)
	_icon.texture = _load_texture(ICON_DIR + icon_key + ".png")
	if state == "done":
		base_path = BASE_DONE
		_leaf.visible = true
		_icon_back.visible = true
		_badge.texture = CHECK_BADGE
		_badge.visible = true
		state_text = "Erledigt"
	elif state == "current":
		base_path = BASE_CURRENT
		_glow.visible = true
		_leaf.visible = true
		_icon_back.visible = true
		_number.text = str(index + 1)
		_number.add_theme_font_override("font", FillTheme.bold_font())
		_number.add_theme_font_size_override("font_size", 13)
		_number.add_theme_color_override("font_color", FillTheme.WHITE)
		_number.add_theme_color_override("font_outline_color", FillTheme.TEAL_DEEP)
		_number.add_theme_constant_override("outline_size", 4)
		var number_plate := StyleBoxTexture.new()
		number_plate.texture = NUMBER_PLATE
		_number.add_theme_stylebox_override("normal", number_plate)
		_number.visible = true
		_start_pulse()
		state_text = "Jetzt"
	else:
		_icon.modulate = Color(0.58, 0.58, 0.58, 0.85)
		_badge.texture = LOCK_BADGE
		_badge.size = Vector2(34, 34)
		_badge.position = Vector2(35, 68)
		_badge.visible = true
		modulate = Color(0.9, 0.9, 0.9, 0.95)
		disabled = true
		state_text = "Noch nicht freigeschaltet"
	if state != "open":
		_badge.size = Vector2(30, 30)
	_base.texture = _load_texture(base_path)
	if not stars_text.is_empty():
		state_text += ", " + stars_text.replace("★", "Sterne:")
	tooltip_text = "%s · %s" % [title, state_text]
	accessibility_name = "%s, %s" % [title, state_text]


func _load_texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


func _start_pulse() -> void:
	if SaveManager.is_reduced_motion():
		return
	pivot_offset = size * 0.5
	_pulse = create_tween().set_loops()
	_pulse.tween_property(self, "scale", Vector2(1.055, 1.055), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse.tween_property(self, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _kill_pulse() -> void:
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	_pulse = null
	scale = Vector2.ONE


func _exit_tree() -> void:
	_kill_pulse()
