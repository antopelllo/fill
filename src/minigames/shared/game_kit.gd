class_name GameKit
extends RefCounted

## Gemeinsame Bausteine für die drei Mini-Games:
## Vorlesen, "So geht's"-Karte, Medaillen, Touch-Hinweise und Hub-Navigation.

const SPEAKER_SCENE := preload("res://src/core_ui/SpeakerButton.tscn")
const HUB_SCENE := "res://src/core_ui/MinigameHubScreen.tscn"
const MAIN_SCENE := "res://main.tscn"
const ICON_HOME := preload("res://assets/ui/icon_home.png")


## Ersetzt den Text eines Zurück-Buttons durch das handgezeichnete Haus-Icon.
static func add_home_icon(button: Button, inset: float = 8.0) -> void:
	if button == null:
		return
	button.text = ""
	var icon := TextureRect.new()
	icon.name = "HomeIcon"
	icon.texture = ICON_HOME
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = inset
	icon.offset_top = inset
	icon.offset_right = -inset
	icon.offset_bottom = -inset
	FillTheme.apply_icon_filter(icon, ICON_HOME)
	button.add_child(icon)


## „So geht's“-Zettel mit animierter Spielvorschau (`GameHowTo`).
## game: "flight", "jump" oder "catcher"; mode: Bedienung (tap/hold/drag/tilt).
static func add_tutorial(parent: VBoxContainer, mode: String, lines: Array, speak_text: String, before: Control = null, game: String = "flight") -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "Tutorial"
	panel.add_theme_stylebox_override("panel", GameCard.note_style())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)

	var art := GameHowTo.new()
	art.name = "HowTo"
	art.game = game
	art.mode = mode
	art.custom_minimum_size = Vector2(176, 124)
	art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(art)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(column)

	var title := Label.new()
	title.text = "So geht's"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	FillTheme.style_title(title, 18, GameCard.INK)
	column.add_child(title)

	for line in lines:
		var label := Label.new()
		label.text = "• " + str(line)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(label, 15, GameCard.INK, false)
		column.add_child(label)

	var speak := make_speaker(speak_text)
	speak.custom_minimum_size = Vector2(146, 36)
	speak.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(speak)

	parent.add_child(panel)
	if before != null and is_instance_valid(before):
		parent.move_child(panel, before.get_index())
	return panel


static func make_speaker(text: String) -> SpeakerButton:
	var speaker := SPEAKER_SCENE.instantiate() as SpeakerButton
	if speaker == null:
		return null
	speaker.text = "Vorlesen"
	speaker.speak_requested.connect(func() -> void:
		TTSManager.speak(text, "de")
	)
	return speaker


static func add_result_speaker(parent: VBoxContainer, text: String, before: Control = null) -> void:
	var row := HBoxContainer.new()
	row.name = "ResultSpeakerRow"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var speak := make_speaker(text)
	speak.custom_minimum_size = Vector2(170, 40)
	row.add_child(speak)
	parent.add_child(row)
	if before != null and is_instance_valid(before):
		parent.move_child(row, before.get_index())


static func make_medal_row(medal: String) -> HBoxContainer:
	if medal.is_empty():
		return null
	var row := HBoxContainer.new()
	row.name = "MedalRow"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	var art := MedalArt.new()
	art.medal = medal
	art.custom_minimum_size = Vector2(58, 58)
	row.add_child(art)
	var label := Label.new()
	label.text = medal
	FillTheme.style_title(label, 24, FillTheme.TEAL_DEEP)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	return row


## Kurzer Hinweis beim Spielstart: gelber Notizzettel mit Mini-Vorschau.
static func show_touch_hint(parent: Control, text: String, mode: String, bottom_offset: float = 142.0, game: String = "flight") -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var panel := PanelContainer.new()
	panel.name = "TouchHint"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.z_index = 110
	panel.add_theme_stylebox_override("panel", GameCard.note_style())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	# Vorschau in voller Größe zeichnen und als Ganzes verkleinern (ein
	# Container würde die Skalierung zurücksetzen, deshalb ein Halter).
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.custom_minimum_size = Vector2(97, 68)
	row.add_child(holder)
	var art := GameHowTo.new()
	art.name = "HowTo"
	art.game = game
	art.mode = mode
	art.custom_minimum_size = Vector2(176, 124)
	art.size = Vector2(176, 124)
	art.scale = Vector2(0.55, 0.55)
	holder.add_child(art)
	var label := Label.new()
	label.text = text
	FillTheme.style_title(label, 18, GameCard.INK)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	parent.add_child(panel)
	var hint_size := Vector2(360, 84)
	panel.custom_minimum_size = hint_size
	panel.size = hint_size
	panel.position = Vector2(maxf(20.0, (parent.size.x - hint_size.x) * 0.5), maxf(80.0, parent.size.y - bottom_offset - 20.0))
	var tween := panel.create_tween()
	tween.tween_interval(3.2)
	tween.tween_property(panel, "modulate:a", 0.0, 0.45)
	tween.tween_callback(panel.queue_free)


static func clear_touch_hint(parent: Control) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	var hint := parent.get_node_or_null("TouchHint")
	if hint != null:
		hint.queue_free()


static func safe_insets(viewport_size: Vector2) -> Vector4:
	return LayoutManager.safe_insets(viewport_size)


static func stop_voice() -> void:
	TTSManager.stop()
