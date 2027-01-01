class_name ProgressTracker
extends Control

var _items: Array[PanelContainer] = []
var _results: Array[int] = []
var _current := -1
var _total := 10


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _total <= 0:
		_total = 10
	if _items.is_empty():
		setup(10)


func setup(total: int) -> void:
	_total = maxi(1, total)
	_current = -1
	_results.clear()
	for index in _total:
		_results.append(0)
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_items.clear()
	if custom_minimum_size.y <= 0.0:
		custom_minimum_size = Vector2(180, 14)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 1)
	add_child(row)
	for index in _total:
		var item := PanelContainer.new()
		item.custom_minimum_size = Vector2(10, 12)
		item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.tooltip_text = "Aufgabe %d" % (index + 1)
		row.add_child(item)
		_items.append(item)
	_apply_styles()


func set_current(index: int) -> void:
	_current = index
	_apply_styles()


func mark(index: int, correct: bool) -> void:
	if index < 0 or index >= _results.size():
		return
	_results[index] = 1 if correct else 2
	_apply_styles()


func reset() -> void:
	for index in _results.size():
		_results[index] = 0
	_current = -1
	_apply_styles()


func _apply_styles() -> void:
	for index in _items.size():
		var item := _items[index]
		var style: StyleBoxFlat
		if _results[index] == 1:
			style = FillTheme.rounded_style(FillTheme.TEAL_STRONG, 4, 0, 0)
		elif _results[index] == 2:
			style = FillTheme.rounded_style(FillTheme.ERROR, 4, 0, 0)
		elif index == _current:
			style = FillTheme.rounded_style(FillTheme.TEAL, 4, 0, 0)
		else:
			style = FillTheme.rounded_style(Color("#DDE8EB"), 4, 0, 0)
		item.add_theme_stylebox_override("panel", style)
