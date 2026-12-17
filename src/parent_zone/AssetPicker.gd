class_name AssetPicker
extends Control

signal asset_selected(path: String)
signal cancelled

const INDEX_PATH := "res://data/picture_index.json"
const IMAGE_ROOTS := ["res://assets/ui", "res://assets/mascot"]
const AUDIO_ROOTS := ["res://assets/audio"]

var _mode := "image"
var _entries: Array[Dictionary] = []
var _filtered: Array[Dictionary] = []
var _search: LineEdit
var _category: OptionButton
var _grid: GridContainer
var _scroll: ScrollContainer
var _empty_label: Label
var _count_label: Label


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 220
	_build()
	_load_entries()
	_refresh()


func open(mode: String = "image") -> void:
	_mode = "audio" if mode == "audio" else "image"
	_load_entries()
	_refresh()
	_search.grab_focus()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.10, 0.12, 0.68)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 44)
	margin.add_theme_constant_override("margin_top", 36)
	margin.add_theme_constant_override("margin_right", 44)
	margin.add_theme_constant_override("margin_bottom", 36)
	add_child(margin)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	margin.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	box.add_child(header)
	var title := Label.new()
	title.text = "Asset auswählen"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	FillTheme.style_title(title, 24, FillTheme.TEAL_DEEP)
	header.add_child(title)
	var close := Button.new()
	close.text = "Schließen"
	close.custom_minimum_size = Vector2(130, 44)
	close.focus_mode = Control.FOCUS_ALL
	close.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(close, Color("#E4E9EC"), FillTheme.INK, 16)
	FillTheme.style_button_text(close, 16, FillTheme.INK)
	close.pressed.connect(_cancel)
	header.add_child(close)
	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 10)
	box.add_child(toolbar)
	_search = LineEdit.new()
	_search.placeholder_text = "Suchen…"
	_search.custom_minimum_size = Vector2(0, 46)
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.add_theme_font_size_override("font_size", 18)
	_search.add_theme_color_override("font_color", FillTheme.INK)
	_search.add_theme_color_override("font_placeholder_color", FillTheme.MUTED)
	_search.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#F4F8F9"), 14, 14, 8))
	var focus_style := FillTheme.rounded_style(FillTheme.WHITE, 14, 14, 8)
	focus_style.border_color = FillTheme.TEAL_STRONG
	focus_style.border_width_left = 2
	focus_style.border_width_right = 2
	focus_style.border_width_top = 2
	focus_style.border_width_bottom = 2
	_search.add_theme_stylebox_override("focus", focus_style)
	_search.text_changed.connect(_on_search_changed)
	toolbar.add_child(_search)
	_category = OptionButton.new()
	_category.custom_minimum_size = Vector2(210, 46)
	_category.focus_mode = Control.FOCUS_ALL
	_category.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_category, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(_category, 15, FillTheme.TEAL_DEEP)
	_category.item_selected.connect(func(_index: int) -> void: _refresh())
	toolbar.add_child(_category)
	_scroll = TouchScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	_scroll.add_child(_grid)
	_empty_label = Label.new()
	_empty_label.text = "Keine Dateien gefunden."
	_empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_empty_label.visible = false
	FillTheme.style_label(_empty_label, 18, FillTheme.MUTED, false)
	box.add_child(_empty_label)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	box.add_child(footer)
	_count_label = Label.new()
	_count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	FillTheme.style_label(_count_label, 14, FillTheme.MUTED, false)
	footer.add_child(_count_label)
	var cancel := Button.new()
	cancel.text = "Abbrechen"
	cancel.custom_minimum_size = Vector2(160, 46)
	cancel.focus_mode = Control.FOCUS_ALL
	cancel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(cancel, Color("#E4E9EC"), FillTheme.INK, 16)
	FillTheme.style_button_text(cancel, 16, FillTheme.INK)
	cancel.pressed.connect(_cancel)
	footer.add_child(cancel)


func _load_entries() -> void:
	_entries.clear()
	var seen: Dictionary = {}
	if _mode == "audio":
		for root in AUDIO_ROOTS:
			_collect_files(root, ["ogg", "wav"], "Audio", seen)
	else:
		var index := _read_index()
		for raw_entry in index:
			if not (raw_entry is Dictionary):
				continue
			var entry := raw_entry as Dictionary
			var path := str(entry.get("path", ""))
			if path.is_empty() or not ResourceLoader.exists(path):
				continue
			var label := str(entry.get("de", path.get_file().get_basename()))
			var english := str(entry.get("en", ""))
			var category := str(entry.get("category", "Bilder"))
			_entries.append({
				"path": path,
				"label": label,
				"display": label,
				"category": _category_label(category),
				"search": "%s %s %s %s" % [label, english, category, path]
			})
			seen[path] = true
		for root in IMAGE_ROOTS:
			_collect_files(root, ["png"], "Bilder", seen)
	_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var category_a := str(a.get("category", ""))
		var category_b := str(b.get("category", ""))
		if category_a == category_b:
			return str(a.get("display", "")).to_lower() < str(b.get("display", "")).to_lower()
		return category_a < category_b
	)


func _refresh_categories() -> void:
	var previous := ""
	if _category.selected >= 0:
		previous = _category.get_item_text(_category.selected)
	_category.clear()
	_category.add_item("Alle Kategorien")
	var categories: Array[String] = []
	for entry in _entries:
		var category := str(entry.get("category", "Bilder"))
		if not categories.has(category):
			categories.append(category)
	categories.sort()
	for category in categories:
		_category.add_item(category)
	for index in _category.item_count:
		if _category.get_item_text(index) == previous:
			_category.select(index)
			return
	_category.select(0)


func _refresh() -> void:
	_refresh_categories()
	var category := _category.get_item_text(_category.selected) if _category.selected >= 0 else "Alle Kategorien"
	var query := _search.text.strip_edges().to_lower()
	_filtered.clear()
	for entry in _entries:
		if category != "Alle Kategorien" and str(entry.get("category", "")) != category:
			continue
		if not query.is_empty() and not str(entry.get("search", "")).to_lower().contains(query):
			continue
		_filtered.append(entry)
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for entry in _filtered:
		_grid.add_child(_make_asset_button(entry))
	if _mode == "audio":
		_grid.columns = 2
	else:
		var available_width := get_viewport_rect().size.x - 160.0
		_grid.columns = clampi(int(available_width / 186.0), 2, 5)
	_empty_label.visible = _filtered.is_empty()
	_count_label.text = "%d %s" % [_filtered.size(), "Bilder" if _mode == "image" else "Audiodateien"]


func _make_asset_button(entry: Dictionary) -> Button:
	var path := str(entry.get("path", ""))
	var display := str(entry.get("display", path.get_file().get_basename()))
	var button := Button.new()
	button.custom_minimum_size = Vector2(176, 132) if _mode == "image" else Vector2(400, 52)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = path
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 16)
	if _mode == "image":
		var image := TextureRect.new()
		image.texture = load(path) as Texture2D
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.offset_left = 10.0
		image.offset_top = 8.0
		image.offset_right = -10.0
		image.offset_bottom = -38.0
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(image)
		var label := Label.new()
		label.text = display
		label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		label.offset_left = 6.0
		label.offset_top = -32.0
		label.offset_right = -6.0
		label.offset_bottom = -4.0
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.clip_text = true
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_label(label, 13, FillTheme.INK, true)
		button.add_child(label)
	else:
		button.text = path.get_file()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.pressed.connect(_select.bind(path))
	return button


func _select(path: String) -> void:
	SFXManager.play_pop()
	asset_selected.emit(path)
	queue_free()


func _cancel() -> void:
	SFXManager.play_click()
	cancelled.emit()
	queue_free()


func _on_search_changed(_text: String) -> void:
	_refresh()


func _read_index() -> Array:
	var file := FileAccess.open(INDEX_PATH, FileAccess.READ)
	if file == null:
		return []
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	return parsed if parsed is Array else []


func _collect_files(root: String, extensions: Array, category: String, seen: Dictionary) -> void:
	var dir := DirAccess.open(root)
	if dir == null:
		return
	dir.list_dir_begin()
	var name := dir.get_next()
	while not name.is_empty():
		if name.begins_with("."):
			name = dir.get_next()
			continue
		var path := root.path_join(name)
		if dir.current_is_dir():
			_collect_files(path, extensions, category, seen)
		else:
			var extension := name.get_extension().to_lower()
			if extensions.has(extension) and not seen.has(path):
				seen[path] = true
				var label := name.get_basename().replace("_", " ").capitalize()
				_entries.append({
					"path": path,
					"label": label,
					"display": label,
					"category": category,
					"search": "%s %s" % [label, path]
				})
		name = dir.get_next()
	dir.list_dir_end()


func _category_label(category: String) -> String:
	match category:
		"animals":
			return "Tiere"
		"berufe":
			return "Berufe"
		"dinge":
			return "Dinge"
		"essen":
			return "Essen"
		"formen":
			return "Formen"
		"forschen":
			return "Forschen"
		"gefuehle":
			return "Gefühle"
		"kleidung":
			return "Kleidung"
		"koerper":
			return "Körper"
		"medien":
			return "Medien"
		"raeume":
			return "Räume"
		"schule":
			return "Schule"
		"wetter":
			return "Wetter"
		_:
			return category.capitalize()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_cancel()
		get_viewport().set_input_as_handled()