class_name ParentSwitch
extends Button

## Ein-/Aus-Schalter für den Elternbereich (Pille mit Knopf + "An"/"Aus").
## Bleibt ein normaler Button: `pressed` feuert wie gewohnt, der Zustand wird
## vom Aufrufer mit set_on() gesetzt (Quelle der Wahrheit ist der Spielstand).

const TRACK := Vector2(56, 32)

var is_on := false
var _knob := 0.0:
	set(value):
		_knob = value
		queue_redraw()
var _tween: Tween


func _init() -> void:
	text = ""
	flat = true
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(104, 44)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for state in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)


func set_on(value: bool, animate: bool = true) -> void:
	is_on = value
	tooltip_text = "Eingeschaltet – tippen zum Ausschalten" if value else "Ausgeschaltet – tippen zum Einschalten"
	var target := 1.0 if value else 0.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if not animate or not is_inside_tree() or SaveManager.is_reduced_motion():
		_knob = target
		return
	_tween = create_tween()
	_tween.tween_property(self, "_knob", target, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var track_rect := Rect2(Vector2(size.x - TRACK.x, (size.y - TRACK.y) * 0.5), TRACK)
	var color := ParentUI.SWITCH_OFF.lerp(ParentUI.SWITCH_ON, _knob)
	if disabled:
		color = color.lerp(Color.WHITE, 0.55)
	elif is_hovered():
		color = color.lightened(0.06)
	draw_style_box(FillTheme.rounded_style(color, int(TRACK.y * 0.5), 0, 0), track_rect)
	var radius := TRACK.y * 0.5 - 4.0
	var left := track_rect.position.x + 4.0 + radius
	var right := track_rect.end.x - 4.0 - radius
	var center := Vector2(lerpf(left, right, _knob), track_rect.get_center().y)
	draw_circle(center + Vector2(0, 1.5), radius, Color(0, 0, 0, 0.14))
	draw_circle(center, radius, Color.WHITE)
	var font := FillTheme.bold_font()
	if font != null:
		var label := "An" if is_on else "Aus"
		var label_color := ParentUI.SWITCH_ON if is_on else FillTheme.MUTED
		var font_size := ParentUI.SIZE_BODY
		var text_width := track_rect.position.x - 8.0
		var baseline := track_rect.get_center().y + font.get_ascent(font_size) * 0.5 - 2.0
		draw_string(font, Vector2(0, baseline), label, HORIZONTAL_ALIGNMENT_RIGHT, text_width, font_size, label_color)
	if has_focus():
		var focus := FillTheme.focus_style(int(TRACK.y * 0.5) + 3)
		draw_style_box(focus, track_rect.grow(3.0))
