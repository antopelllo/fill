class_name DropZone
extends PanelContainer

signal dropped(value: String)
signal count_changed(count: int)
signal slot_activated

var _label: Label
var _count_mode := false
var _order_slot := false
var _value := ""
var _accepting := true
var _max_items := 6
var _item_texture: Texture2D
var _item_plural := "Zitronen"
var _container_label := "Korb"
var _items: Array[Texture2D] = []
var _title_label: Label
var _item_row: HBoxContainer
var _hint_label: Label


func _ready() -> void:
	if _count_mode:
		_build_count_ui()
	else:
		_build_single_ui()


func setup_order_slot() -> void:
	_order_slot = true
	if is_node_ready():
		_build_single_ui()


func setup_count_mode(texture: Texture2D, max_items: int, item_plural: String, container_label: String) -> void:
	_count_mode = true
	_item_texture = texture
	_max_items = maxi(1, max_items)
	_item_plural = item_plural
	_container_label = container_label
	if is_node_ready():
		_build_count_ui()


func _build_single_ui() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	custom_minimum_size = Vector2(120, 68) if _order_slot else Vector2(380, 84)
	_apply_panel_style()
	_label = Label.new()
	_label.text = "?" if _order_slot else "Ziehe die richtige Antwort hierher"
	FillTheme.style_label(_label, 20 if _order_slot else 18, FillTheme.TEAL_DEEP, true)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)


func _build_count_ui() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	custom_minimum_size = Vector2(560, 132)
	_apply_panel_style()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_title_label, 20, FillTheme.TEAL_DEEP)
	box.add_child(_title_label)
	_item_row = HBoxContainer.new()
	_item_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_item_row.add_theme_constant_override("separation", 4)
	_item_row.custom_minimum_size = Vector2(0, 44)
	_item_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_item_row)
	_hint_label = Label.new()
	_hint_label.text = "Ziehe %s hierher" % _item_plural
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(_hint_label, 14, FillTheme.MUTED, false)
	box.add_child(_hint_label)
	_refresh_count()


func _apply_panel_style() -> void:
	var style := FillTheme.rounded_style(Color(1, 1, 1, 0.68), 20, 16, 10)
	style.border_color = FillTheme.TEAL_DEEP
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	add_theme_stylebox_override("panel", style)


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not _accepting:
		return false
	if not (data is Dictionary) or not (data as Dictionary).has("value"):
		return false
	if _count_mode:
		return _items.size() < _max_items
	return true


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not _accepting:
		return
	var payload := data as Dictionary
	if _count_mode:
		var incoming := _item_texture
		var raw_texture: Variant = payload.get("image", null)
		if raw_texture is Texture2D:
			incoming = raw_texture as Texture2D
		if incoming == null or _items.size() >= _max_items:
			return
		_items.append(incoming)
		_refresh_count()
		count_changed.emit(_items.size())
		dropped.emit(str(_items.size()))
		return
	var value := str(payload.get("value", ""))
	set_value(value)
	dropped.emit(value)


func add_item() -> void:
	if not _accepting or not _count_mode:
		return
	if _item_texture == null or _items.size() >= _max_items:
		return
	_items.append(_item_texture)
	_refresh_count()
	count_changed.emit(_items.size())
	dropped.emit(str(_items.size()))


func clear_count() -> void:
	if not _count_mode:
		return
	_items.clear()
	_refresh_count()
	count_changed.emit(0)


func get_count() -> int:
	return _items.size()


func set_enabled_state(enabled: bool) -> void:
	_accepting = enabled
	modulate = Color.WHITE if enabled else Color(1, 1, 1, 0.7)


func set_drop_enabled(enabled: bool) -> void:
	_accepting = enabled


func set_value(value: String) -> void:
	_value = value
	if _label == null:
		return
	_label.text = value
	if _order_slot:
		FillTheme.style_label(_label, 18, FillTheme.TEAL_DEEP, true)
	else:
		FillTheme.style_title(_label, 24, FillTheme.TEAL_DEEP)


func clear_value() -> void:
	_value = ""
	if _label == null:
		return
	if _order_slot:
		_label.text = "?"
		FillTheme.style_label(_label, 20, FillTheme.MUTED, true)
	else:
		_label.text = "Ziehe die richtige Antwort hierher"
		FillTheme.style_label(_label, 18, FillTheme.TEAL_DEEP, true)


func get_value() -> String:
	return _value


func _gui_input(event: InputEvent) -> void:
	if not _order_slot:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
			slot_activated.emit()
			accept_event()
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			slot_activated.emit()
			accept_event()


func _refresh_count() -> void:
	if _title_label == null or _item_row == null or _hint_label == null:
		return
	_title_label.text = "%s: %d" % [_container_label, _items.size()]
	for child in _item_row.get_children():
		_item_row.remove_child(child)
		child.queue_free()
	for texture in _items:
		var icon := TextureRect.new()
		icon.texture = texture
		FillTheme.apply_icon_filter(icon, texture)
		icon.custom_minimum_size = Vector2(40, 40)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_item_row.add_child(icon)
	_hint_label.visible = _items.is_empty()
