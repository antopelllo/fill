class_name CodeLevelMap
extends Control

## Level-Karte eines FillCode-Abschnitts: 10 Knoten auf einem Gartenweg mit je
## 0–3 Sternen. Alle Level sind offen; das erste noch nicht gelöste ist
## hervorgehoben. Ein Tipp startet das Level (auch zum Wiederholen für mehr Sterne).

signal level_selected(index: int)
signal closed
signal build_requested

const LEVELS := 10
const NODE_SIZE := 78.0
const PAPER := Color("#FFFBEF")

var _levels: Array[Dictionary] = []
var _title := ""
var _perfect_missing := 10
var _star_total := 0
var _star_possible := 0
var _buttons: Array[Button] = []
var _highlight_index := 0
var _title_label: Label
var _sum_label: Label
var _bonus_label: Label
var _go_button: Button
var _close_button: Button
var _build_button: Button
var _card: PanelContainer
var _canvas: Control


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 100
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.17, 0.12, 0.07, 0.45)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(920, 540)
	_card.add_theme_stylebox_override("panel", CodeProgramBar.paper_style(32, 24, 18, PAPER))
	CodeStyle.tape(_card, CodeStyle.TAPE_TEAL, 31)
	center.add_child(_card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	_card.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)
	_title_label = Label.new()
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_title(_title_label, 30, FillTheme.TEAL_DEEP)
	header.add_child(_title_label)
	_sum_label = Label.new()
	_sum_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_title(_sum_label, 24, Color("#B87800"))
	header.add_child(_sum_label)
	_canvas = Control.new()
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.custom_minimum_size = Vector2(0, 340)
	_canvas.draw.connect(_draw_path)
	_canvas.resized.connect(_layout_nodes)
	box.add_child(_canvas)
	_bonus_label = Label.new()
	_bonus_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(_bonus_label, 18, FillTheme.MUTED, false)
	box.add_child(_bonus_label)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(footer)
	_close_button = Button.new()
	_close_button.text = "Zurück"
	_close_button.custom_minimum_size = Vector2(180, 58)
	_close_button.focus_mode = Control.FOCUS_ALL
	_close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	CodeStyle.button(_close_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(_close_button, 20, FillTheme.INK)
	_close_button.pressed.connect(_on_close_pressed)
	footer.add_child(_close_button)
	_build_button = Button.new()
	_build_button.text = "Level bauen"
	_build_button.tooltip_text = "Baue dein eigenes Level"
	_build_button.custom_minimum_size = Vector2(220, 58)
	_build_button.focus_mode = Control.FOCUS_ALL
	_build_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	CodeStyle.button(_build_button, Color("#FFF1B8"), FillTheme.TEAL_DEEP, 22)
	FillTheme.style_button_text(_build_button, 20, FillTheme.TEAL_DEEP)
	_build_button.pressed.connect(_on_build_pressed)
	footer.add_child(_build_button)
	_go_button = Button.new()
	_go_button.custom_minimum_size = Vector2(300, 58)
	_go_button.focus_mode = Control.FOCUS_ALL
	_go_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	CodeStyle.button(_go_button, FillTheme.SUCCESS, FillTheme.WHITE, 22)
	FillTheme.style_button_text(_go_button, 22, FillTheme.WHITE)
	_go_button.pressed.connect(_on_go_pressed)
	footer.add_child(_go_button)


## `levels`: je Level {"id": String, "solved": bool, "stars": int, "perfect": bool}.
func setup(title: String, levels: Array[Dictionary], perfect_missing: int) -> void:
	_title = title
	_levels = levels
	_perfect_missing = perfect_missing
	_star_total = 0
	_star_possible = levels.size() * 3
	_highlight_index = -1
	for index in levels.size():
		_star_total += clampi(int(levels[index].get("stars", 0)), 0, 3)
		if _highlight_index < 0 and not bool(levels[index].get("solved", false)):
			_highlight_index = index
	var all_solved := _highlight_index < 0
	if all_solved:
		_highlight_index = 0
	_title_label.text = title
	_sum_label.text = "%d/%d Sterne" % [_star_total, _star_possible]
	_bonus_label.visible = SaveManager.is_minigames_enabled()
	if _bonus_label.visible:
		_bonus_label.text = "Noch %d perfekte Level bis zum Münz-Bonus!" % perfect_missing if perfect_missing > 1 else "Noch 1 perfektes Level bis zum Münz-Bonus!"
	_go_button.text = "Level 1 noch einmal" if all_solved else ("Los mit Level %d!" % (_highlight_index + 1))
	_rebuild_nodes()
	_canvas.queue_redraw()


func set_close_text(text: String) -> void:
	_close_button.text = text


func highlight_index() -> int:
	return _highlight_index


func node_button(index: int) -> Button:
	if index < 0 or index >= _buttons.size():
		return null
	return _buttons[index]


func star_total() -> int:
	return _star_total


func open_map() -> void:
	visible = true
	_go_button.grab_focus()


func close_map() -> void:
	visible = false


func _rebuild_nodes() -> void:
	for button in _buttons:
		if is_instance_valid(button):
			button.queue_free()
	_buttons.clear()
	for index in _levels.size():
		var button := Button.new()
		button.custom_minimum_size = Vector2(NODE_SIZE, NODE_SIZE)
		button.size = Vector2(NODE_SIZE, NODE_SIZE)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.flat = true
		button.text = ""
		for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		var level := _levels[index]
		var solved := bool(level.get("solved", false))
		var stars := clampi(int(level.get("stars", 0)), 0, 3)
		button.tooltip_text = "Level %d: %s, %d von 3 Sternen" % [index + 1, "geschafft" if solved else "noch offen", stars]
		button.accessibility_name = button.tooltip_text
		button.draw.connect(_draw_node.bind(button, index))
		button.pressed.connect(_on_node_pressed.bind(index))
		_canvas.add_child(button)
		_buttons.append(button)
	_layout_nodes()


## Gewellter Weg von links nach rechts über zwei Reihen (1–5 oben, 6–10 unten, rückwärts).
func _node_center(index: int) -> Vector2:
	var area := _canvas.size
	var columns := 5
	var row := 0 if index < columns else 1
	var column := index if row == 0 else (LEVELS - 1 - index)
	var margin_x := NODE_SIZE * 0.9
	var x := margin_x + (area.x - margin_x * 2.0) * float(column) / float(columns - 1)
	var y := area.y * (0.27 if row == 0 else 0.73)
	y += sin(float(index) * 1.3) * 12.0
	return Vector2(x, y)


func _layout_nodes() -> void:
	for index in _buttons.size():
		var button := _buttons[index]
		if is_instance_valid(button):
			button.position = _node_center(index) - button.size * 0.5
	if _canvas != null:
		_canvas.queue_redraw()


func _draw_path() -> void:
	if _levels.is_empty():
		return
	var points := PackedVector2Array()
	for index in LEVELS:
		points.append(_node_center(index))
	# Weicher Weg: Kurve über die Knoten, an der Wende (Level 5→6) im Bogen.
	var curve := PackedVector2Array()
	for index in LEVELS - 1:
		var from := points[index]
		var to := points[index + 1]
		var steps := 14
		for step in steps:
			var t := float(step) / float(steps)
			var point := from.lerp(to, t)
			if index == 4:
				var bulge := sin(t * PI) * 56.0
				point.x += bulge
			curve.append(point)
	curve.append(points[LEVELS - 1])
	# Gleise wie beim Code-Führerschein: Schwellen, zwei Schienen.
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var walked := 0.0
	for index in curve.size():
		var a := curve[maxi(0, index - 1)]
		var b := curve[mini(curve.size() - 1, index + 1)]
		var normal := (b - a).orthogonal().normalized()
		left.append(curve[index] + normal * 8.0)
		right.append(curve[index] - normal * 8.0)
		if index > 0:
			walked += curve[index].distance_to(curve[index - 1])
		if index == 0 or walked >= 16.0:
			walked = 0.0
			_canvas.draw_line(curve[index] + normal * 14.0, curve[index] - normal * 14.0, Color("#B08A5A", 0.8), 4.0, true)
	PaperDraw.marker(_canvas, left, Color(CodeStyle.INK, 0.65), 2.4)
	PaperDraw.marker(_canvas, right, Color(CodeStyle.INK, 0.65), 2.4)


func _draw_node(button: Button, index: int) -> void:
	var level := _levels[index]
	var solved := bool(level.get("solved", false))
	var stars := clampi(int(level.get("stars", 0)), 0, 3)
	var is_next := index == _highlight_index and not _all_solved()
	var center := Vector2(NODE_SIZE * 0.5, NODE_SIZE * 0.5 - 4.0)
	var radius := NODE_SIZE * 0.42
	var fill := Color("#FFE680") if solved else CodeStyle.PAPER
	var ring := CodeStyle.INK
	if is_next:
		button.draw_circle(center, radius + 9.0, Color(0.48, 0.42, 0.85, 0.30))
		fill = Color("#E4E1FF")
	button.draw_circle(center + Vector2(2, 4), radius, Color(0.2, 0.13, 0.05, 0.22))
	button.draw_circle(center, radius, fill)
	PaperDraw.marker(button, PaperDraw.circle_points(center, radius, index * 5 + 3, 0.9), ring, 3.4 if is_next else 2.6)
	var font := FillTheme.bold_font()
	var number := str(index + 1)
	button.draw_string(font, Vector2(0, center.y + 11.0), number, HORIZONTAL_ALIGNMENT_CENTER, NODE_SIZE, 30, CodeStyle.INK)
	if solved:
		var badge := center + Vector2(radius * 0.78, -radius * 0.78)
		button.draw_circle(badge, 12.0, Color("#7CC38C"))
		PaperDraw.marker(button, PaperDraw.circle_points(badge, 12.0, index + 40, 0.5), CodeStyle.INK, 2.0)
		PaperDraw.marker(button, PackedVector2Array([badge + Vector2(-5, 0), badge + Vector2(-1.5, 4), badge + Vector2(5, -4)]), CodeStyle.INK, 2.4)
	# Sterne unter dem Knoten
	for star_index in 3:
		var star_center := Vector2(NODE_SIZE * 0.5 + (star_index - 1) * 22.0, NODE_SIZE - 3.0)
		_draw_small_star(button, star_center, 9.0, star_index < stars)
	if button.has_focus():
		button.draw_arc(center, radius + 5.0, 0.0, TAU, 32, CodeStyle.INK, 3.0, true)


func _draw_small_star(target: Control, center: Vector2, radius: float, filled: bool) -> void:
	var points := PackedVector2Array()
	for index in 10:
		var angle := -PI * 0.5 + PI / 5.0 * index
		var r := radius if index % 2 == 0 else radius * 0.5
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	target.draw_colored_polygon(points, Color("#FFC21A") if filled else Color(0.75, 0.78, 0.8, 0.8))
	points.append(points[0])
	target.draw_polyline(points, Color("#B87800") if filled else Color("#9DB2B9"), 1.5, true)


func _all_solved() -> bool:
	for level in _levels:
		if not bool(level.get("solved", false)):
			return false
	return not _levels.is_empty()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_VISIBILITY_CHANGED:
		_layout_nodes()


func _on_node_pressed(index: int) -> void:
	SFXManager.play_click()
	level_selected.emit(index)


func _on_go_pressed() -> void:
	SFXManager.play_click()
	level_selected.emit(_highlight_index if not _all_solved() else 0)


func build_button() -> Button:
	return _build_button


func _on_build_pressed() -> void:
	SFXManager.play_click()
	build_requested.emit()


func _on_close_pressed() -> void:
	SFXManager.play_click()
	closed.emit()
