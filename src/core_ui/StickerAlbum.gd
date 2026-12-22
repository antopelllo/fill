class_name StickerAlbum
extends Control

signal back_requested

const NEW_SHADER := preload("res://assets/shaders/sticker_new.gdshader")
const LOCK_ICON := preload("res://assets/ui/icon_lock.png")
const TROPHY_ART := preload("res://assets/ui/stickers/weekly_trophy.png")
const GRADE_LABELS := ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]
const RARITY_STYLES := {
	"common": {"bg": Color("#FAF4E4"), "border": Color("#E0CE9F")},
	"rare": {"bg": Color("#EEF3FF"), "border": Color("#A9C0E8")},
	"legendary": {"bg": Color("#F7EDFF"), "border": Color("#C7A6E8")},
	"locked": {"bg": Color("#F8FAFB"), "border": Color("#D7E2E7")}
}

@onready var scroll: ScrollContainer = $Center/Card/VBox/Scroll
@onready var content: VBoxContainer = $Center/Card/VBox/Scroll/Content
@onready var subtitle: Label = $Center/Card/VBox/Subtitle
@onready var empty_label: Label = $Center/Card/VBox/Empty
@onready var back_button: Button = $Center/Card/VBox/Footer/BackButton

var _new_material: ShaderMaterial


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.style_title($Center/Card/VBox/Title, 30, FillTheme.TEAL_DEEP)
	FillTheme.style_label(subtitle, 15, FillTheme.MUTED, false)
	FillTheme.style_label(empty_label, 16, FillTheme.MUTED, false)
	FillTheme.apply_button_skin(back_button, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(back_button, 18, FillTheme.INK)
	back_button.pressed.connect(func() -> void: back_requested.emit())
	RewardManager.rewards_changed.connect(_on_rewards_changed)
	resized.connect(_layout)
	_populate()
	_layout()


func _on_rewards_changed() -> void:
	call_deferred("_populate")


func _layout() -> void:
	if scroll == null:
		return
	scroll.custom_minimum_size = Vector2(0, clampf(size.y - 210.0, 220.0, 430.0))


func _populate() -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	var catalog := RewardManager.get_catalog()
	var count := RewardManager.get_sticker_count()
	var total := RewardManager.get_total_sticker_count()
	var new_count := RewardManager.get_new_sticker_count()
	subtitle.text = "%d/%d gesammelt" % [count, total]
	if new_count > 0:
		subtitle.text += " · %d neu" % new_count
		subtitle.add_theme_color_override("font_color", FillTheme.LEMON_DARK)
	else:
		subtitle.add_theme_color_override("font_color", FillTheme.MUTED)
	empty_label.visible = catalog.is_empty()
	if catalog.is_empty():
		empty_label.text = "Keine Sticker-Daten gefunden."
		return
	for grade in range(5):
		_add_grade_section(grade, catalog)
	_add_mastery_section(catalog)
	_add_code_stars_section(catalog)
	_add_quest_section()


func _add_grade_section(grade: int, catalog: Array[Dictionary]) -> void:
	var entries: Array[Dictionary] = []
	for entry in catalog:
		if str(entry.get("kind", "")) == "subject_grade" and int(entry.get("grade", -1)) == grade:
			entries.append(entry)
	if entries.is_empty():
		return
	var earned := 0
	for entry in entries:
		if RewardManager.has_sticker(str(entry.get("id", ""))):
			earned += 1
	content.add_child(_section_header(GRADE_LABELS[grade], "%d/%d" % [earned, entries.size()]))
	var grid := GridContainer.new()
	grid.columns = maxi(1, entries.size())
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for entry in entries:
		grid.add_child(_sticker_card(entry, false))
	var grade_entry := _catalog_entry(catalog, "grade", grade)
	if not grade_entry.is_empty():
		content.add_child(_grade_banner(grade_entry))


func _add_mastery_section(catalog: Array[Dictionary]) -> void:
	var entries: Array[Dictionary] = []
	for entry in catalog:
		if str(entry.get("kind", "")) == "mastery":
			entries.append(entry)
	if entries.is_empty():
		return
	var earned := 0
	for entry in entries:
		if RewardManager.has_sticker(str(entry.get("id", ""))):
			earned += 1
	content.add_child(_section_header("Meister-Sticker", "%d/%d" % [earned, entries.size()]))
	var grid := GridContainer.new()
	grid.columns = maxi(1, entries.size())
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for entry in entries:
		grid.add_child(_sticker_card(entry, false))


func _add_code_stars_section(catalog: Array[Dictionary]) -> void:
	var entries: Array[Dictionary] = []
	for entry in catalog:
		if str(entry.get("kind", "")) == "code_stars":
			entries.append(entry)
	if entries.is_empty():
		return
	var earned := 0
	for entry in entries:
		if RewardManager.has_sticker(str(entry.get("id", ""))):
			earned += 1
	content.add_child(_section_header("Code-Sterne", "%d/%d" % [earned, entries.size()]))
	var hint := Label.new()
	hint.text = "Hole in jedem Code-Abschnitt einer Klasse mindestens 25 von 30 Sternen."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 14, FillTheme.MUTED, false)
	content.add_child(hint)
	var grid := GridContainer.new()
	grid.columns = maxi(1, entries.size())
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for entry in entries:
		grid.add_child(_sticker_card(entry, false))


func _add_quest_section() -> void:
	var quests := RewardManager.get_quest_stickers()
	var quest := RewardManager.get_weekly_quest()
	var sections := mini(int(quest.get("sections", 0)), RewardManager.QUEST_TARGET)
	var subtitle_text := "%d/%d Abschnitte" % [sections, RewardManager.QUEST_TARGET]
	content.add_child(_section_header("Wochen-Trophäen", subtitle_text))
	if quests.is_empty():
		var hint := Label.new()
		hint.text = "Schaffe 3 Abschnitte in einer Woche – dann gibt es die erste Wochen-Trophäe."
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(hint, 14, FillTheme.MUTED, false)
		content.add_child(hint)
		return
	var grid := GridContainer.new()
	grid.columns = mini(quests.size(), 6)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	var shown := mini(quests.size(), 6)
	for index in shown:
		grid.add_child(_quest_card(quests[index]))
	if quests.size() > shown:
		var more := Label.new()
		more.text = "… und %d weitere Wochen-Trophäen" % (quests.size() - shown)
		FillTheme.style_label(more, 13, FillTheme.MUTED, false)
		content.add_child(more)


func _catalog_entry(catalog: Array[Dictionary], kind: String, grade: int) -> Dictionary:
	for entry in catalog:
		if str(entry.get("kind", "")) == kind and int(entry.get("grade", -1)) == grade:
			return entry
	return {}


func _section_header(title: String, progress: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = title
	FillTheme.style_title(label, 20, FillTheme.TEAL_DEEP)
	row.add_child(label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	var value := Label.new()
	value.text = progress
	FillTheme.style_label(value, 14, FillTheme.MUTED, true)
	row.add_child(value)
	return row


func _sticker_card(entry: Dictionary, wide: bool) -> Button:
	var sticker_id := str(entry.get("id", ""))
	var earned := RewardManager.has_sticker(sticker_id)
	var sticker := _saved_sticker(sticker_id)
	var new_sticker := earned and not bool(sticker.get("seen", true))
	var card := Button.new()
	card.custom_minimum_size = Vector2(156 if wide else 132, 176 if wide else 158)
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.tooltip_text = _sticker_tooltip(entry, sticker, earned)
	var style := _card_style(entry, earned, new_sticker)
	card.add_theme_stylebox_override("normal", style)
	card.add_theme_stylebox_override("hover", style)
	card.add_theme_stylebox_override("pressed", style)
	card.add_theme_stylebox_override("disabled", style)
	card.add_theme_stylebox_override("focus", FillTheme.focus_style(16))
	card.disabled = not earned
	card.pressed.connect(_on_sticker_pressed.bind(sticker_id, earned))
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 6
	box.offset_top = 6
	box.offset_right = -6
	box.offset_bottom = -6
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(104, 104) if wide else Vector2(86, 86)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = _art_texture(entry)
	if not earned:
		icon.modulate = Color(0.35, 0.35, 0.35, 0.22)
	elif new_sticker:
		icon.material = _shader_material()
	box.add_child(icon)
	var label := Label.new()
	label.text = str(entry.get("short_title", entry.get("title", "Sticker"))) if earned else "???"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.max_lines_visible = 2
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(label, 13, FillTheme.INK if earned else FillTheme.MUTED, true)
	box.add_child(label)
	if not earned:
		var lock := TextureRect.new()
		lock.texture = LOCK_ICON
		FillTheme.apply_icon_filter(lock, LOCK_ICON)
		lock.custom_minimum_size = Vector2(22, 22)
		lock.size = Vector2(22, 22)
		lock.position = Vector2(8, 8)
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(lock)
	if new_sticker:
		card.add_child(_new_badge())
	return card


func _grade_banner(entry: Dictionary) -> Button:
	var sticker_id := str(entry.get("id", ""))
	var earned := RewardManager.has_sticker(sticker_id)
	var sticker := _saved_sticker(sticker_id)
	var new_sticker := earned and not bool(sticker.get("seen", true))
	var card := Button.new()
	card.custom_minimum_size = Vector2(0, 74)
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.tooltip_text = _sticker_tooltip(entry, sticker, earned)
	var style := _card_style(entry, earned, new_sticker)
	card.add_theme_stylebox_override("normal", style)
	card.add_theme_stylebox_override("hover", style)
	card.add_theme_stylebox_override("pressed", style)
	card.add_theme_stylebox_override("disabled", style)
	card.add_theme_stylebox_override("focus", FillTheme.focus_style(16))
	card.disabled = not earned
	card.pressed.connect(_on_sticker_pressed.bind(sticker_id, earned))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10
	row.offset_top = 6
	row.offset_right = -12
	row.offset_bottom = -6
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(56, 56)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.texture = _art_texture(entry)
	if not earned:
		icon.modulate = Color(0.35, 0.35, 0.35, 0.22)
	elif new_sticker:
		icon.material = _shader_material()
	row.add_child(icon)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_constant_override("separation", 0)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(box)
	var title := Label.new()
	title.text = str(entry.get("title", "Klassen-Medaille")) if earned else "Klassen-Medaille: %s" % str(entry.get("short_title", ""))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(title, 17, FillTheme.TEAL_DEEP if earned else FillTheme.MUTED)
	box.add_child(title)
	var hint := Label.new()
	hint.text = "Geschafft am %s" % _date_label(sticker) if earned else "Alle Fächer dieser Klasse abschließen."
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(hint, 12, FillTheme.MUTED, false)
	box.add_child(hint)
	if new_sticker:
		card.add_child(_new_badge())
	return card


func _quest_card(sticker: Dictionary) -> Button:
	var card := Button.new()
	card.custom_minimum_size = Vector2(132, 158)
	card.focus_mode = Control.FOCUS_ALL
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.tooltip_text = "%s · %s" % [str(sticker.get("title", "Wochen-Trophäe")), _date_label(sticker)]
	var style := _card_style({"rarity": "legendary"}, true, false)
	card.add_theme_stylebox_override("normal", style)
	card.add_theme_stylebox_override("hover", style)
	card.add_theme_stylebox_override("pressed", style)
	card.add_theme_stylebox_override("focus", FillTheme.focus_style(16))
	card.pressed.connect(_on_sticker_pressed.bind(str(sticker.get("id", "")), true))
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 6
	box.offset_top = 6
	box.offset_right = -6
	box.offset_bottom = -6
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(86, 86)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = TROPHY_ART
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not bool(sticker.get("seen", true)):
		icon.material = _shader_material()
	box.add_child(icon)
	var label := Label.new()
	label.text = "Wochen-Trophäe"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(label, 13, FillTheme.INK, true)
	box.add_child(label)
	if not bool(sticker.get("seen", true)):
		card.add_child(_new_badge())
	return card


func _card_style(entry: Dictionary, earned: bool, new_sticker: bool) -> StyleBoxFlat:
	var rarity := str(entry.get("rarity", "common"))
	var colors: Dictionary = RARITY_STYLES.get(rarity, RARITY_STYLES["common"]) if earned else RARITY_STYLES["locked"]
	var style := FillTheme.rounded_style(colors["bg"] as Color, 16, 6, 6)
	style.border_color = FillTheme.LEMON if new_sticker else colors["border"] as Color
	style.border_width_left = 3 if new_sticker else 2
	style.border_width_right = 3 if new_sticker else 2
	style.border_width_top = 3 if new_sticker else 2
	style.border_width_bottom = 3 if new_sticker else 2
	return style


func _art_texture(entry: Dictionary) -> Texture2D:
	var art := str(entry.get("art", ""))
	if not art.is_empty() and ResourceLoader.exists(art):
		return load(art) as Texture2D
	var subject_id := str(entry.get("subject_id", ""))
	var icon := FillTheme.subject_icon(subject_id)
	return icon if icon != null else LOCK_ICON


func _saved_sticker(sticker_id: String) -> Dictionary:
	var stickers: Dictionary = SaveManager.get_root("stickers", {})
	var entry: Variant = stickers.get(sticker_id, null)
	return (entry as Dictionary).duplicate(true) if entry is Dictionary else {}


func _sticker_tooltip(entry: Dictionary, sticker: Dictionary, earned: bool) -> String:
	if not earned:
		return "Noch nicht gesammelt: %s" % str(entry.get("title", "Sticker"))
	var parts: Array[String] = [str(entry.get("title", "Sticker"))]
	if sticker.has("date"):
		parts.append("Gesammelt am %s" % _date_label(sticker))
	var coins := int(entry.get("coins", 0))
	if coins > 0:
		parts.append("+%d Münzen" % coins)
	return " · ".join(parts)


func _date_label(sticker: Dictionary) -> String:
	var raw := int(sticker.get("date", 0))
	if raw <= 0:
		return "–"
	var date := Time.get_datetime_dict_from_unix_time(raw)
	return "%02d.%02d.%04d" % [int(date.get("day", 1)), int(date.get("month", 1)), int(date.get("year", 2026))]


func _shader_material() -> ShaderMaterial:
	if _new_material == null:
		_new_material = ShaderMaterial.new()
		_new_material.shader = NEW_SHADER
	return _new_material


func _new_badge() -> Label:
	var badge := Label.new()
	badge.text = "NEU"
	badge.anchor_left = 1.0
	badge.anchor_right = 1.0
	badge.offset_left = -50.0
	badge.offset_right = -8.0
	badge.offset_top = 6.0
	badge.offset_bottom = 26.0
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_font_override("font", FillTheme.bold_font())
	badge.add_theme_font_size_override("font_size", 10)
	badge.add_theme_color_override("font_color", FillTheme.TEAL_DEEP)
	badge.add_theme_stylebox_override("normal", FillTheme.rounded_style(FillTheme.LEMON, 8, 4, 2))
	return badge


func _on_sticker_pressed(sticker_id: String, earned: bool) -> void:
	if not earned:
		return
	if not RewardManager.has_sticker(sticker_id):
		return
	RewardManager.mark_sticker_seen(sticker_id)
