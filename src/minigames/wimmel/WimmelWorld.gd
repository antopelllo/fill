class_name WimmelWorld
extends Control

## Katalog der eingebauten Wimmelbilder. Eltern-eigene Wimmelbilder
## erscheinen bewusst nur unter "Meine Lektionen", nicht hier.

const HUB_SCENE := "res://src/core_ui/MinigameHubScreen.tscn"
const GAME_SCENE := preload("res://src/minigames/wimmel/WimmelGame.tscn")
const FILL_THINKING := preload("res://assets/mascot/hd/fill_thinking.png")

const SPEAK_TEXT := ("Willkommen in Fills Wimmelwelt. Suche Dinge, höre kurze Fakten "
	+ "und sammle Sterne. Tippe auf ein Bild, um zu starten.")

var _cards_host: HFlowContainer
var _game: WimmelGame
var _attribution_label: Label
var _stars_label: Label
var _album_overlay: Control


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	_refresh()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(_game):
			return
		_on_back_pressed()


func _build() -> void:
	var background := ColorRect.new()
	background.color = Color("#FFF8E7")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	margin.add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0, 58)
	header.add_theme_constant_override("separation", 12)
	root.add_child(header)
	var back := _make_button("", FillTheme.WHITE, FillTheme.TEAL_DEEP, 54)
	back.name = "BackButton"
	back.custom_minimum_size = Vector2(58, 54)
	back.tooltip_text = "Zurück zum Spielplatz"
	back.accessibility_name = "Zurück zum Spielplatz"
	back.pressed.connect(_on_back_pressed)
	GameKit.add_home_icon(back, 7.0)
	header.add_child(back)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 0)
	header.add_child(title_box)
	var title := Label.new()
	title.text = "Fills Wimmelwelt"
	FillTheme.style_title(title, 30, FillTheme.TEAL_DEEP)
	title_box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Suchen, finden, staunen."
	FillTheme.style_label(subtitle, 15, FillTheme.MUTED, false)
	title_box.add_child(subtitle)
	var album_button := _make_button("Fundbuch", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 44)
	album_button.pressed.connect(_show_album)
	header.add_child(album_button)
	var speaker := _make_button("Vorlesen", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 44)
	speaker.pressed.connect(_on_speak_pressed)
	header.add_child(speaker)
	_stars_label = Label.new()
	_stars_label.custom_minimum_size = Vector2(110, 0)
	_stars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stars_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_title(_stars_label, 17, FillTheme.TEAL_DEEP)
	header.add_child(_stars_label)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 16)
	root.add_child(content)

	var info_panel := PanelContainer.new()
	info_panel.custom_minimum_size = Vector2(260, 0)
	info_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFFDF6"), 22, 16, 14))
	content.add_child(info_panel)
	var info_box := VBoxContainer.new()
	info_box.add_theme_constant_override("separation", 12)
	info_panel.add_child(info_box)
	var fill := TextureRect.new()
	fill.texture = FILL_THINKING
	fill.custom_minimum_size = Vector2(150, 150)
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_box.add_child(fill)
	var info_title := Label.new()
	info_title.text = "So geht's"
	info_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(info_title, 22, FillTheme.TEAL_DEEP)
	info_box.add_child(info_title)
	var info_text := Label.new()
	info_text.text = "1. Auftrag aussuchen\n2. Dinge antippen\n3. Fakt anhören\n4. Sterne sammeln"
	info_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(info_text, 17, FillTheme.INK, false)
	info_box.add_child(info_text)
	var info_hint := Label.new()
	info_hint.text = "Ziehen und zoomen ist erlaubt. Es gibt keinen Zeitdruck."
	info_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(info_hint, 13, FillTheme.MUTED, false)
	info_box.add_child(info_hint)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_box.add_child(spacer)
	var privacy := Label.new()
	privacy.text = "Alles bleibt auf diesem Gerät."
	privacy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(privacy, 12, FillTheme.MUTED, false)
	info_box.add_child(privacy)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	_cards_host = HFlowContainer.new()
	_cards_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_host.alignment = FlowContainer.ALIGNMENT_CENTER
	_cards_host.add_theme_constant_override("h_separation", 16)
	_cards_host.add_theme_constant_override("v_separation", 16)
	scroll.add_child(_cards_host)

	_attribution_label = Label.new()
	_attribution_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_attribution_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(_attribution_label, 11, FillTheme.MUTED, false)
	root.add_child(_attribution_label)


func _refresh() -> void:
	for child in _cards_host.get_children():
		_cards_host.remove_child(child)
		child.queue_free()
	var scenes := WimmelCatalog.get_scenes()
	if scenes.is_empty():
		var empty := Label.new()
		empty.text = "Noch kein Wimmelbild vorhanden."
		FillTheme.style_title(empty, 22, FillTheme.TEAL_DEEP)
		_cards_host.add_child(empty)
		return
	var test_attribution := ""
	var total_stars := 0
	for scene in scenes:
		_cards_host.add_child(_build_card(scene))
		total_stars += WimmelProgress.scene_stars(str(scene.get("id", "")))
		if bool(scene.get("_catalog_test", false)):
			test_attribution = str(scene.get("_catalog_attribution", ""))
	_attribution_label.text = test_attribution if not test_attribution.is_empty() else "Bilder und Fakten von Fill."
	_stars_label.text = "★ %d" % total_stars


func _build_card(scene: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(282, 286)
	var card_style := FillTheme.rounded_style(FillTheme.WHITE, 24, 16, 12)
	card_style.shadow_color = Color(0.04, 0.15, 0.18, 0.13)
	card_style.shadow_size = 10
	card_style.shadow_offset = Vector2(0, 5)
	card.add_theme_stylebox_override("panel", card_style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	var image_wrap := PanelContainer.new()
	image_wrap.custom_minimum_size = Vector2(250, 128)
	image_wrap.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E8E2D5"), 16, 0, 0))
	box.add_child(image_wrap)
	var image_host := Control.new()
	image_host.custom_minimum_size = Vector2(250, 128)
	image_host.clip_contents = true
	image_wrap.add_child(image_host)
	var image := TextureRect.new()
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var thumbnail := str(scene.get("_catalog_thumbnail", ""))
	if not thumbnail.is_empty() and ResourceLoader.exists(thumbnail):
		image.texture = load(thumbnail) as Texture2D
	else:
		image.texture = WimmelStore.load_texture(str(scene.get("scene_image", "")))
	image_host.add_child(image)
	if bool(scene.get("_catalog_test", false)):
		var badge := PanelContainer.new()
		badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		badge.offset_left = -94
		badge.offset_top = 8
		badge.offset_right = -8
		badge.offset_bottom = 34
		badge.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color(1.0, 0.85, 0.35, 0.96), 12, 8, 2))
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		image_host.add_child(badge)
		var badge_label := Label.new()
		badge_label.text = "TESTBILD"
		badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(badge_label, 11, FillTheme.TEAL_DEEP, true)
		badge.add_child(badge_label)
	var title := Label.new()
	title.text = str(scene.get("title", "Wimmelbild"))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(title, 18, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var sub := Label.new()
	var grade := int(scene.get("grade", 0))
	var missions := WimmelCatalog.mission_count(scene)
	sub.text = "%s · %d %s" % [
		WimmelSchema.level_label(grade),
		missions,
		"Auftrag" if missions == 1 else "Aufträge"
	]
	FillTheme.style_label(sub, 12, FillTheme.MUTED, false)
	box.add_child(sub)
	var stars := WimmelProgress.scene_stars(str(scene.get("id", "")))
	var star_label := Label.new()
	star_label.text = "★ %d von %d Sternen" % [stars, missions * 3]
	FillTheme.style_label(star_label, 13, FillTheme.TEAL_DEEP, true)
	box.add_child(star_label)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var play := _make_button("Spielen", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 42)
	play.pressed.connect(_open_scene.bind(scene))
	box.add_child(play)
	return card


func _open_scene(scene: Dictionary) -> void:
	SFXManager.play_click()
	if is_instance_valid(_game):
		return
	_game = GAME_SCENE.instantiate() as WimmelGame
	if _game == null:
		return
	add_child(_game)
	_game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_game.z_index = 40
	_game.closed.connect(_on_game_closed)
	_game.back_requested.connect(_on_game_closed)
	_game.setup(scene, true, 0, true, false)


func _on_game_closed() -> void:
	if is_instance_valid(_album_overlay):
		_album_overlay.visible = false
	if is_instance_valid(_game):
		_game.queue_free()
	_game = null
	TTSManager.stop()
	_refresh()


func _show_album() -> void:
	SFXManager.play_click()
	if is_instance_valid(_album_overlay):
		_album_overlay.queue_free()
		_album_overlay = null
	var builtin_ids := {}
	for scene in WimmelCatalog.get_scenes():
		builtin_ids[str(scene.get("id", ""))] = true
	var entries: Array[Dictionary] = []
	for entry in WimmelProgress.get_album():
		if builtin_ids.has(str(entry.get("scene_id", ""))):
			entries.append(entry)
	_album_overlay = Control.new()
	_album_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_album_overlay.z_index = 50
	_album_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_album_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.10, 0.12, 0.60)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_album_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_album_overlay.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(760, 560)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var top := HBoxContainer.new()
	box.add_child(top)
	var title := Label.new()
	title.text = "Fills Fundbuch"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	FillTheme.style_title(title, 28, FillTheme.TEAL_DEEP)
	top.add_child(title)
	var close := _make_button("Schließen", Color("#E4E9EC"), FillTheme.INK, 40)
	close.pressed.connect(_close_album)
	top.add_child(close)
	var intro := Label.new()
	intro.text = "Diese Fakten hast du schon entdeckt. Tippe auf „Vorlesen“, um sie noch einmal zu hören."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(intro, 14, FillTheme.MUTED, false)
	box.add_child(intro)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 7)
	scroll.add_child(list)
	if entries.is_empty():
		var empty := Label.new()
		empty.text = "Noch keine Fakten gesammelt. Spiele ein Wimmelbild und finde die ersten Dinge!"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(empty, 17, FillTheme.MUTED, false)
		list.add_child(empty)
	else:
		for entry in entries:
			var row := PanelContainer.new()
			row.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFF8E7"), 12, 10, 7))
			list.add_child(row)
			var row_box := VBoxContainer.new()
			row_box.add_theme_constant_override("separation", 2)
			row.add_child(row_box)
			var label := Label.new()
			label.text = str(entry.get("label", "Etwas"))
			FillTheme.style_title(label, 17, FillTheme.TEAL_DEEP)
			row_box.add_child(label)
			var fact := Label.new()
			fact.text = str(entry.get("fact", ""))
			fact.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			FillTheme.style_label(fact, 14, FillTheme.INK, false)
			row_box.add_child(fact)
			var speak_row := HBoxContainer.new()
			speak_row.alignment = BoxContainer.ALIGNMENT_END
			row_box.add_child(speak_row)
			var speak := _make_button("Vorlesen", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 32)
			speak.custom_minimum_size = Vector2(110, 32)
			speak.size_flags_horizontal = Control.SIZE_SHRINK_END
			speak.pressed.connect(_speak_album_fact.bind(str(entry.get("fact", ""))))
			speak_row.add_child(speak)
	_album_overlay.visible = true


func _close_album() -> void:
	TTSManager.stop()
	if is_instance_valid(_album_overlay):
		_album_overlay.queue_free()
		_album_overlay = null


func _speak_album_fact(text: String) -> void:
	SFXManager.play_click()
	if TTSManager.is_speaking():
		TTSManager.stop()
		return
	if not text.strip_edges().is_empty():
		TTSManager.speak(text, "de")


func _on_speak_pressed() -> void:
	SFXManager.play_click()
	if TTSManager.is_speaking():
		TTSManager.stop()
		return
	TTSManager.speak(SPEAK_TEXT, "de")


func _on_back_pressed() -> void:
	SFXManager.play_click()
	TTSManager.stop()
	if is_instance_valid(_album_overlay):
		_close_album()
		return
	if is_instance_valid(_game):
		_on_game_closed()
		return
	SceneTransition.change_scene(HUB_SCENE)


func _make_button(text: String, color: Color, text_color: Color, min_height: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, min_height)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, color, text_color, int(min_height / 2))
	FillTheme.style_button_text(button, 16, text_color)
	return button
