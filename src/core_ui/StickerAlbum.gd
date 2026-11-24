class_name StickerAlbum
extends Control

signal back_requested

@onready var grid: GridContainer = $Center/Card/VBox/Scroll/Grid
@onready var quest_label: Label = $Center/Card/VBox/Quest
@onready var empty_label: Label = $Center/Card/VBox/Empty
@onready var back_button: Button = $Center/Card/VBox/Footer/BackButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.style_title($Center/Card/VBox/Title, 30, FillTheme.TEAL_DEEP)
	FillTheme.style_label(quest_label, 16, FillTheme.INK, true)
	FillTheme.style_label(empty_label, 16, FillTheme.MUTED, false)
	FillTheme.apply_button_skin(back_button, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(back_button, 18, FillTheme.INK)
	back_button.pressed.connect(func() -> void: back_requested.emit())
	_populate()


func _populate() -> void:
	for child in grid.get_children():
		grid.remove_child(child)
		child.queue_free()
	var stickers := RewardManager.get_stickers()
	var quest := RewardManager.get_weekly_quest()
	var sections := int(quest.get("sections", 0))
	if bool(quest.get("rewarded", false)):
		quest_label.text = "Wochenauftrag geschafft! Bonus-Sticker verdient."
	else:
		quest_label.text = "Wochenauftrag: %d/%d Abschnitte – Belohnung: Extra-Sticker" % [mini(sections, RewardManager.QUEST_TARGET), RewardManager.QUEST_TARGET]
	empty_label.visible = stickers.is_empty()
	var scroll := get_node_or_null("Center/Card/VBox/Scroll") as ScrollContainer
	if scroll != null:
		scroll.custom_minimum_size = Vector2(0, 170 if stickers.is_empty() else 320)
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER if stickers.size() <= 3 else ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
		grid.columns = 3 if stickers.size() <= 3 else 4
		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if stickers.size() <= 3 else Control.SIZE_EXPAND_FILL
	if stickers.is_empty():
		for index in 3:
			grid.add_child(_empty_sticker_card())
	for sticker in stickers:
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(160, 150)
		card.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F4F8F9"), 18, 8, 8))
		var box := VBoxContainer.new()
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation", 4)
		card.add_child(box)
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(64, 64)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = _sticker_icon(sticker)
		box.add_child(icon)
		var label := Label.new()
		label.text = str(sticker.get("title", "Sticker"))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size = Vector2(142, 0)
		FillTheme.style_label(label, 15, FillTheme.INK, true)
		box.add_child(label)
		grid.add_child(card)


func _empty_sticker_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(160, 150)
	card.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F8FAFB"), 18, 8, 8))
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(56, 56)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = load("res://assets/ui/pictures/dinge/stern.png") as Texture2D
	icon.modulate = Color(1, 1, 1, 0.25)
	box.add_child(icon)
	var label := Label.new()
	label.text = "Frei"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(label, 15, FillTheme.MUTED, true)
	box.add_child(label)
	return card


func _sticker_icon(sticker: Dictionary) -> Texture2D:
	if str(sticker.get("kind", "")) == "quest":
		return load("res://assets/ui/icon_trophy.png") as Texture2D
	var subject := str(sticker.get("subject", ""))
	var icon := FillTheme.subject_icon(subject)
	if icon != null:
		return icon
	return load("res://assets/ui/icon_coin.png") as Texture2D
