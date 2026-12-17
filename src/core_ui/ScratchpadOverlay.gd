class_name ScratchpadOverlay
extends Control

## Vollbild-Notizblatt für Rechenwege und Skizzen: Kästchenpapier mit Stift,
## Radierer, Löschen und Fertig. Die Striche bleiben beim Schließen und
## erneuten Öffnen innerhalb derselben Aufgabe erhalten.

signal closed

const PAPER_MARGIN := 14
const BUTTON_HEIGHT := 62

var _canvas: ScratchpadCanvas
var _prompt_label: Label
var _pen_button: Button
var _eraser_button: Button
var _clear_button: Button
var _done_button: Button
var _safe_frame: MarginContainer
var _prompt_text := ""
var _ui_built := false


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 200
	_build_ui()
	_apply_prompt()
	_apply_safe_margins()
	_update_tool_styles()
	_update_clear_enabled()
	resized.connect(_apply_safe_margins)


func setup(prompt_text: String = "") -> void:
	_prompt_text = prompt_text.strip_edges()
	if _ui_built:
		_apply_prompt()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and key.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_done_pressed()
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventMouseButton or event is InputEventMouseMotion:
		# Ereignisse gehören der Zeichenfläche bzw. den Buttons; nichts an die
		# verdeckte LessonShell dahinter weiterreichen.
		pass


func _build_ui() -> void:
	if _ui_built:
		return
	_ui_built = true
	var dim := ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.03, 0.09, 0.11, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	_safe_frame = MarginContainer.new()
	_safe_frame.name = "SafeFrame"
	_safe_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_safe_frame.add_theme_constant_override("margin_left", PAPER_MARGIN)
	_safe_frame.add_theme_constant_override("margin_top", PAPER_MARGIN)
	_safe_frame.add_theme_constant_override("margin_right", PAPER_MARGIN)
	_safe_frame.add_theme_constant_override("margin_bottom", PAPER_MARGIN)
	add_child(_safe_frame)

	var card := PanelContainer.new()
	card.name = "Card"
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var card_style := FillTheme.rounded_style(Color("#FFFFFF"), 26, 14, 10)
	card_style.shadow_color = Color(0.02, 0.08, 0.10, 0.32)
	card_style.shadow_size = 18
	card_style.shadow_offset = Vector2(0, 7)
	card.add_theme_stylebox_override("panel", card_style)
	_safe_frame.add_child(card)

	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)

	var header := HBoxContainer.new()
	header.name = "Header"
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)
	var title := Label.new()
	title.name = "TitleLabel"
	title.text = "Notizblatt"
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	FillTheme.style_title(title, 24, FillTheme.TEAL_DEEP)
	header.add_child(title)
	_prompt_label = Label.new()
	_prompt_label.name = "PromptLabel"
	_prompt_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prompt_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_prompt_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_prompt_label.clip_text = true
	FillTheme.style_label(_prompt_label, 16, FillTheme.MUTED, false)
	header.add_child(_prompt_label)

	_canvas = ScratchpadCanvas.new()
	_canvas.name = "ScratchpadCanvas"
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.custom_minimum_size = Vector2(0, 240)
	_canvas.ink_changed.connect(_on_ink_changed)
	box.add_child(_canvas)

	var toolbar := HBoxContainer.new()
	toolbar.name = "Toolbar"
	toolbar.add_theme_constant_override("separation", 10)
	box.add_child(toolbar)
	_pen_button = _make_button("Stift", "ToolPen", FillTheme.WHITE, FillTheme.TEAL_DEEP)
	_pen_button.tooltip_text = "Mit dem Stift schreiben oder zeichnen"
	_pen_button.accessibility_name = "Stift"
	_pen_button.pressed.connect(_on_pen_pressed)
	toolbar.add_child(_pen_button)
	_eraser_button = _make_button("Radieren", "ToolEraser", FillTheme.WHITE, FillTheme.TEAL_DEEP)
	_eraser_button.tooltip_text = "Geschriebenes radieren"
	_eraser_button.accessibility_name = "Radieren"
	_eraser_button.pressed.connect(_on_eraser_pressed)
	toolbar.add_child(_eraser_button)
	_clear_button = _make_button("Löschen", "ClearButton", Color("#E4E9EC"), FillTheme.INK)
	_clear_button.tooltip_text = "Das ganze Notizblatt leeren"
	_clear_button.accessibility_name = "Löschen"
	_clear_button.pressed.connect(_on_clear_pressed)
	_clear_button.add_theme_stylebox_override("disabled", FillTheme.rounded_style(Color("#EDF1F3"), 16, 18, 12))
	_clear_button.add_theme_color_override("font_disabled_color", Color("#9BABB2"))
	toolbar.add_child(_clear_button)
	_done_button = _make_button("Fertig", "DoneButton", FillTheme.TEAL_DEEP, FillTheme.WHITE)
	_done_button.tooltip_text = "Notizblatt schließen und zurück zur Aufgabe"
	_done_button.accessibility_name = "Fertig"
	_done_button.pressed.connect(_on_done_pressed)
	toolbar.add_child(_done_button)


func _make_button(text: String, node_name: String, background: Color, foreground: Color) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = text
	button.custom_minimum_size = Vector2(0, BUTTON_HEIGHT)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, background, foreground, 16)
	FillTheme.style_button_text(button, 19, foreground)
	return button


func _apply_safe_margins() -> void:
	if _safe_frame == null:
		return
	var safe := Vector4.ZERO
	var layout := get_node_or_null("/root/LayoutManager")
	if layout != null and layout.has_method("safe_insets"):
		var value: Variant = layout.call("safe_insets", size)
		if value is Vector4:
			safe = value as Vector4
	_safe_frame.add_theme_constant_override("margin_left", int(roundf(maxf(float(PAPER_MARGIN), safe.x + 8.0))))
	_safe_frame.add_theme_constant_override("margin_top", int(roundf(maxf(float(PAPER_MARGIN), safe.y + 8.0))))
	_safe_frame.add_theme_constant_override("margin_right", int(roundf(maxf(float(PAPER_MARGIN), safe.z + 8.0))))
	_safe_frame.add_theme_constant_override("margin_bottom", int(roundf(maxf(float(PAPER_MARGIN), safe.w + 8.0))))


func _apply_prompt() -> void:
	if _prompt_label == null:
		return
	_prompt_label.text = _prompt_text if not _prompt_text.is_empty() else "Kästchenpapier zum Rechnen"
	_prompt_label.visible = true


func _play_click() -> void:
	var sfx := get_node_or_null("/root/SFXManager")
	if sfx != null and sfx.has_method("play_click"):
		sfx.call("play_click")


func _on_pen_pressed() -> void:
	if _canvas == null:
		return
	_play_click()
	_canvas.set_tool(ScratchpadCanvas.Tool.PEN)
	_update_tool_styles()


func _on_eraser_pressed() -> void:
	if _canvas == null:
		return
	_play_click()
	_canvas.set_tool(ScratchpadCanvas.Tool.ERASER)
	_update_tool_styles()


func _on_clear_pressed() -> void:
	if _canvas == null or not _canvas.has_ink():
		return
	_play_click()
	_canvas.clear_canvas()
	_update_clear_enabled()


func _on_done_pressed() -> void:
	_play_click()
	closed.emit()


func _on_ink_changed(_has_ink: bool) -> void:
	_update_clear_enabled()


func _update_tool_styles() -> void:
	if _pen_button == null or _eraser_button == null or _canvas == null:
		return
	var pen_active := _canvas.tool == ScratchpadCanvas.Tool.PEN
	_style_tool_button(_pen_button, pen_active)
	_style_tool_button(_eraser_button, not pen_active)


func _style_tool_button(button: Button, active: bool) -> void:
	if active:
		FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 16)
		FillTheme.style_button_text(button, 19, FillTheme.WHITE)
	else:
		FillTheme.apply_button_skin(button, Color("#DDF4F7"), FillTheme.TEAL_DEEP, 16)
		FillTheme.style_button_text(button, 19, FillTheme.TEAL_DEEP)
	for state in ["normal", "hover", "pressed"]:
		var style := button.get_theme_stylebox(state) as StyleBoxFlat
		if style != null:
			style.border_color = FillTheme.TEAL_DEEP if active else Color("#BFDCE2")
			var width := 3 if active else 2
			style.border_width_left = width
			style.border_width_right = width
			style.border_width_top = width
			style.border_width_bottom = width


func _update_clear_enabled() -> void:
	if _clear_button == null or _canvas == null:
		return
	_clear_button.disabled = not _canvas.has_ink()
