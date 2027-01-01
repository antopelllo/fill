class_name WimmelWorld
extends Control

## Katalog der eingebauten Wimmelbilder. Eltern-eigene Wimmelbilder
## erscheinen bewusst nur unter "Meine Lektionen", nicht hier.
##
## Heft-Look wie Spiele-Auswahl und „Meine Lektionen“: Karopapier
## (`HubDecor`), Titel auf Klebeband, Bildkarten als Zettel mit dem
## Wimmelbild als eingeklebtem Polaroid (`HubDecor.Photo`), Papierknöpfe.

const HUB_SCENE := "res://src/core_ui/MinigameHubScreen.tscn"
const GAME_SCENE := preload("res://src/minigames/wimmel/WimmelGame.tscn")
const FILL_THINKING := preload("res://assets/mascot/hd/fill_thinking.png")
const Decor := preload("res://src/core_ui/stickerbook/StickerbookDecor.gd")
const TITLE_TAPE := Color("#9ED58A")
## Klebestreifen der Bildkarten, der Reihe nach.
const CARD_TAPES: Array[Color] = [Color("#6FA8DC"), Color("#7CC08A"), Color("#F2A33A"), Color("#B39DDB"), Color("#E57B8C")]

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
	# Heft-Look wie Spiele-Auswahl, Stickerbuch und „Meine Lektionen“.
	var paper := HubDecor.new()
	paper.name = "PaperDesk"
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(paper)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 44)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_bottom", 8)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size = Vector2(0, 72)
	header.add_theme_constant_override("separation", 14)
	root.add_child(header)
	var back := _make_button("", GameCard.BUTTON_PAPER, 72)
	back.name = "BackButton"
	back.custom_minimum_size = Vector2(72, 72)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	back.tooltip_text = "Zurück zum Spielplatz"
	back.accessibility_name = "Zurück zum Spielplatz"
	back.pressed.connect(_on_back_pressed)
	GameKit.add_home_icon(back, 12.0)
	header.add_child(back)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_box.add_theme_constant_override("separation", 2)
	header.add_child(title_box)
	var tape := Decor.TapeTitle.new()
	tape.name = "TitleTape"
	tape.color = TITLE_TAPE
	tape.seed_value = 29
	tape.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tape.add_theme_constant_override("margin_left", 26)
	tape.add_theme_constant_override("margin_right", 26)
	title_box.add_child(tape)
	var title := Label.new()
	title.text = "Fills Wimmelwelt"
	FillTheme.style_title(title, 34, GameCard.INK)
	tape.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Suchen, finden, staunen."
	FillTheme.style_label(subtitle, 17, GameCard.PRINT, false)
	title_box.add_child(subtitle)
	var stars_note := PanelContainer.new()
	stars_note.name = "StarsNote"
	stars_note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stars_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var note := GameCard.note_style()
	note.content_margin_left = 16
	note.content_margin_right = 16
	note.content_margin_top = 8
	note.content_margin_bottom = 8
	stars_note.add_theme_stylebox_override("panel", note)
	header.add_child(stars_note)
	_stars_label = Label.new()
	_stars_label.custom_minimum_size = Vector2(80, 0)
	_stars_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stars_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_title(_stars_label, 20, GameCard.INK)
	stars_note.add_child(_stars_label)
	var album_button := _make_button("Fundbuch", GameCard.BUTTON_PAPER, 64)
	album_button.custom_minimum_size = Vector2(150, 64)
	album_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	album_button.pressed.connect(_show_album)
	header.add_child(album_button)
	var speaker := _make_button("Vorlesen", GameCard.BUTTON_PAPER, 64)
	speaker.custom_minimum_size = Vector2(150, 64)
	speaker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	speaker.pressed.connect(_on_speak_pressed)
	header.add_child(speaker)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 20)
	root.add_child(content)

	# „So geht's“ als gelber Notizzettel mit Fill.
	var info_panel := PanelContainer.new()
	info_panel.name = "HowToNote"
	info_panel.custom_minimum_size = Vector2(250, 0)
	info_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var info_style := GameCard.note_style()
	info_style.content_margin_left = 18
	info_style.content_margin_right = 18
	info_style.content_margin_top = 16
	info_style.content_margin_bottom = 16
	info_panel.add_theme_stylebox_override("panel", info_style)
	content.add_child(info_panel)
	var info_box := VBoxContainer.new()
	info_box.add_theme_constant_override("separation", 8)
	info_panel.add_child(info_box)
	var fill := TextureRect.new()
	fill.texture = FILL_THINKING
	fill.custom_minimum_size = Vector2(130, 130)
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_box.add_child(fill)
	var info_title := Label.new()
	info_title.text = "So geht's"
	info_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(info_title, 24, GameCard.INK)
	info_box.add_child(info_title)
	var info_text := Label.new()
	info_text.text = "1. Auftrag aussuchen\n2. Dinge antippen\n3. Fakt anhören\n4. Sterne sammeln"
	info_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(info_text, 18, GameCard.INK, false)
	info_box.add_child(info_text)
	var info_hint := Label.new()
	info_hint.text = "Ziehen und zoomen ist erlaubt. Kein Zeitdruck!"
	info_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(info_hint, 16, GameCard.PRINT, false)
	info_box.add_child(info_hint)
	var privacy := Label.new()
	privacy.text = "Alles bleibt auf diesem Gerät."
	privacy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(privacy, 16, GameCard.PRINT, false)
	info_box.add_child(privacy)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	# Innenabstand für Schatten, Klebestreifen und schiefe Zettel.
	var inner := MarginContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("margin_left", 6)
	inner.add_theme_constant_override("margin_top", 12)
	inner.add_theme_constant_override("margin_right", 14)
	inner.add_theme_constant_override("margin_bottom", 14)
	scroll.add_child(inner)
	_cards_host = HFlowContainer.new()
	_cards_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards_host.alignment = FlowContainer.ALIGNMENT_CENTER
	_cards_host.add_theme_constant_override("h_separation", 22)
	_cards_host.add_theme_constant_override("v_separation", 26)
	inner.add_child(_cards_host)

	_attribution_label = Label.new()
	_attribution_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_attribution_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(_attribution_label, 16, GameCard.PRINT, false)
	root.add_child(_attribution_label)


func _refresh() -> void:
	for child in _cards_host.get_children():
		_cards_host.remove_child(child)
		child.queue_free()
	var scenes := WimmelCatalog.get_scenes()
	if scenes.is_empty():
		var empty := Label.new()
		empty.text = "Noch kein Wimmelbild vorhanden."
		FillTheme.style_title(empty, 22, GameCard.INK)
		_cards_host.add_child(empty)
		return
	var test_attribution := ""
	var total_stars := 0
	var index := 0
	for scene in scenes:
		_cards_host.add_child(_build_card(scene, index))
		index += 1
		total_stars += WimmelProgress.scene_stars(str(scene.get("id", "")))
		if bool(scene.get("_catalog_test", false)):
			test_attribution = str(scene.get("_catalog_attribution", ""))
	# Angekündigte Szenen stehen hinter den spielbaren, ohne Vorschaubild.
	for entry in WimmelCatalog.get_coming_soon():
		_cards_host.add_child(_build_coming_soon_card(entry, index))
		index += 1
	_attribution_label.text = test_attribution if not test_attribution.is_empty() else "Bilder und Fakten von Fill."
	_stars_label.text = "★ %d" % total_stars


func _build_card(scene: Dictionary, index: int = 0) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(278, 0)
	var tape_color: Color = CARD_TAPES[index % CARD_TAPES.size()]
	GameCard.dress_card(card, tape_color, 41 + index * 7, false, Vector4(34, 18, 20, 16))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	var photo := HubDecor.Photo.new()
	photo.name = "Photo"
	photo.custom_minimum_size = Vector2(224, 140)
	photo.tape_color = tape_color
	photo.seed_value = 13 + index * 5
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var thumbnail := str(scene.get("_catalog_thumbnail", ""))
	if not thumbnail.is_empty() and ResourceLoader.exists(thumbnail):
		photo.texture = load(thumbnail) as Texture2D
	else:
		photo.texture = WimmelStore.load_texture(str(scene.get("scene_image", "")))
	box.add_child(photo)
	if bool(scene.get("_catalog_test", false)):
		var badge := PanelContainer.new()
		badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		badge.offset_left = -110
		badge.offset_top = 14
		badge.offset_right = -10
		badge.offset_bottom = 42
		badge.rotation = deg_to_rad(4.0)
		var badge_style := FillTheme.rounded_style(GameCard.BUTTON_YELLOW, 8, 8, 2)
		badge_style.border_color = Color(GameCard.STAMP_RED, 0.75)
		badge_style.set_border_width_all(2)
		badge.add_theme_stylebox_override("panel", badge_style)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		photo.add_child(badge)
		var badge_label := Label.new()
		badge_label.text = "TESTBILD"
		badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(badge_label, 16, GameCard.STAMP_RED, true)
		badge.add_child(badge_label)
	var title := Label.new()
	title.text = str(scene.get("title", "Wimmelbild"))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(title, 20, GameCard.INK)
	box.add_child(title)
	var sub := Label.new()
	var grade := int(scene.get("grade", 0))
	var missions := WimmelCatalog.mission_count(scene)
	sub.text = "%s · %d %s" % [
		WimmelSchema.level_label(grade),
		missions,
		"Auftrag" if missions == 1 else "Aufträge"
	]
	FillTheme.style_label(sub, 16, GameCard.PRINT, false)
	box.add_child(sub)
	var stars := WimmelProgress.scene_stars(str(scene.get("id", "")))
	var star_label := Label.new()
	star_label.text = "★ %d von %d Sternen" % [stars, missions * 3]
	FillTheme.style_label(star_label, 16, GameCard.INK, true)
	box.add_child(star_label)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 4)
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var play := _make_button("Spielen", GameCard.BUTTON_YELLOW, 64, 22)
	play.pressed.connect(_open_scene.bind(scene))
	box.add_child(play)
	return card


## Karte für eine angekündigte Szene: leeres Polaroid mit Stempel
## „Coming soon“, Titel und Klassenstufe, kein Spielen-Knopf.
func _build_coming_soon_card(entry: Dictionary, index: int = 0) -> Control:
	var card := PanelContainer.new()
	card.name = "ComingSoon_%s" % str(entry.get("id", ""))
	card.custom_minimum_size = Vector2(278, 0)
	card.modulate = Color(1, 1, 1, 0.82)
	var tape_color: Color = CARD_TAPES[index % CARD_TAPES.size()]
	GameCard.dress_card(card, tape_color, 41 + index * 7, false, Vector4(34, 18, 20, 16))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	var photo := HubDecor.Photo.new()
	photo.name = "Photo"
	photo.custom_minimum_size = Vector2(224, 140)
	photo.tape_color = tape_color
	photo.seed_value = 13 + index * 5
	box.add_child(photo)
	var stamp := Label.new()
	stamp.name = "ComingSoonLabel"
	stamp.text = "Coming soon"
	stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stamp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stamp.rotation = deg_to_rad(-6.0)
	stamp.pivot_offset = Vector2(112, 70)
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(stamp, 26, GameCard.STAMP_RED)
	photo.add_child(stamp)
	var title := Label.new()
	title.text = str(entry.get("title", "Wimmelbild"))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(title, 20, GameCard.INK)
	box.add_child(title)
	var sub := Label.new()
	sub.text = "%s · bald da" % WimmelSchema.level_label(int(entry.get("grade", 0)))
	FillTheme.style_label(sub, 16, GameCard.PRINT, false)
	box.add_child(sub)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 4)
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var soon := _make_button("Coming soon", GameCard.BUTTON_YELLOW, 64, 22)
	soon.disabled = true
	soon.focus_mode = Control.FOCUS_NONE
	box.add_child(soon)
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
	dim.color = GameCard.DIM_COLOR
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_album_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_album_overlay.add_child(center)
	# Das Fundbuch ist ein Heftzettel mit zwei Klebestreifen.
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(780, 560)
	center.add_child(card)
	GameCard.dress_card(card, TITLE_TAPE, 61, true, Vector4(48, 28, 32, 22))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	box.add_child(top)
	var title_tape := Decor.TapeTitle.new()
	title_tape.color = TITLE_TAPE
	title_tape.seed_value = 37
	title_tape.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(title_tape)
	var title := Label.new()
	title.text = "Fills Fundbuch"
	FillTheme.style_title(title, 28, GameCard.INK)
	title_tape.add_child(title)
	var top_spacer := Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(top_spacer)
	var close := _make_button("Schließen", GameCard.BUTTON_PAPER, 64)
	close.custom_minimum_size = Vector2(150, 64)
	close.pressed.connect(_close_album)
	top.add_child(close)
	var intro := Label.new()
	intro.text = "Diese Fakten hast du schon entdeckt. Tippe auf „Vorlesen“, um sie noch einmal zu hören."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(intro, 17, GameCard.PRINT, false)
	box.add_child(intro)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)
	if entries.is_empty():
		var empty_fill := TextureRect.new()
		empty_fill.texture = FILL_THINKING
		empty_fill.custom_minimum_size = Vector2(170, 170)
		empty_fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		empty_fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		empty_fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		empty_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		list.add_child(empty_fill)
		var empty := Label.new()
		empty.text = "Noch keine Fakten gesammelt. Spiele ein Wimmelbild und finde die ersten Dinge!"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(empty, 18, GameCard.PRINT, false)
		list.add_child(empty)
	else:
		for entry in entries:
			var row := PanelContainer.new()
			var row_style := GameCard.note_style()
			row_style.content_margin_left = 16
			row_style.content_margin_right = 12
			row_style.content_margin_top = 10
			row_style.content_margin_bottom = 10
			row.add_theme_stylebox_override("panel", row_style)
			list.add_child(row)
			var row_box := HBoxContainer.new()
			row_box.add_theme_constant_override("separation", 12)
			row.add_child(row_box)
			var text_box := VBoxContainer.new()
			text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			text_box.add_theme_constant_override("separation", 2)
			row_box.add_child(text_box)
			var label := Label.new()
			label.text = str(entry.get("label", "Etwas"))
			FillTheme.style_title(label, 19, GameCard.INK)
			text_box.add_child(label)
			var fact := Label.new()
			fact.text = str(entry.get("fact", ""))
			fact.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			FillTheme.style_label(fact, 17, GameCard.INK, false)
			text_box.add_child(fact)
			var speak := _make_button("Vorlesen", GameCard.BUTTON_PAPER, 64, 17)
			speak.custom_minimum_size = Vector2(130, 64)
			speak.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			speak.pressed.connect(_speak_album_fact.bind(str(entry.get("fact", ""))))
			row_box.add_child(speak)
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


func _make_button(text: String, color: Color, min_height: int, font_size: int = 18) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, min_height)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	GameCard.paper_button(button, color, font_size)
	return button
