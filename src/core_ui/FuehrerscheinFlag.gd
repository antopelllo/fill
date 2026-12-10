class_name FuehrerscheinFlag
extends Button

const FLAG_TEXTURE := preload("res://assets/ui/fuehrerschein/decor/flag_finish.png")
const CHECK_BADGE := preload("res://assets/ui/fuehrerschein/badges/check.png")
const LOCK_BADGE := preload("res://assets/ui/fuehrerschein/badges/lock.png")

var _base: TextureRect
var _badge: TextureRect
var _state := "locked"
var _pulse: Tween
var _built := false


func _ready() -> void:
	_ensure_built()
	_apply()


func setup(state: String) -> void:
	_state = state
	_ensure_built()
	_apply()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	custom_minimum_size = Vector2(150, 150)
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
	add_theme_stylebox_override("focus", FillTheme.focus_style(24))
	_base = TextureRect.new()
	_base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_base.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_base.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_base.texture = FLAG_TEXTURE
	_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_base)
	_badge = TextureRect.new()
	_badge.position = Vector2(112, 8)
	_badge.size = Vector2(32, 32)
	_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_badge.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.visible = false
	add_child(_badge)
	resized.connect(_update_pivot)
	_update_pivot()


func _update_pivot() -> void:
	pivot_offset = size * 0.5


func _apply() -> void:
	if not _built:
		return
	_kill_pulse()
	_badge.visible = false
	disabled = false
	modulate = Color.WHITE
	match _state:
		"passed":
			_badge.texture = CHECK_BADGE
			_badge.visible = true
			tooltip_text = "Prüfung bestanden"
			accessibility_name = "Prüfung bestanden"
		"ready":
			tooltip_text = "Prüfung starten"
			accessibility_name = "Prüfung starten"
			_start_pulse()
		_:
			modulate = Color(0.72, 0.72, 0.72, 0.9)
			_badge.texture = LOCK_BADGE
			_badge.position = Vector2(58, 112)
			_badge.size = Vector2(34, 34)
			_badge.visible = true
			disabled = true
			tooltip_text = "Erst alle Module abschließen"
			accessibility_name = "Prüfung gesperrt. Erst alle Module abschließen"


func _start_pulse() -> void:
	if SaveManager.is_reduced_motion():
		return
	pivot_offset = size * 0.5
	_pulse = create_tween().set_loops()
	_pulse.tween_property(self, "scale", Vector2(1.05, 1.05), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse.tween_property(self, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _kill_pulse() -> void:
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	_pulse = null
	scale = Vector2.ONE


func _exit_tree() -> void:
	_kill_pulse()
