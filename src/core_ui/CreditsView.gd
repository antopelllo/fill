class_name CreditsView
extends Control

signal closed

const PROJECT_URL := "https://github.com/antopelllo/fill"
const ISSUES_URL := "https://github.com/antopelllo/fill/issues"
const PRIVACY_URL := "https://antopelllo.github.io/fill/privacy.html"

const LICENSE_ENTRIES := [
	{"label": "Fill – MIT-Lizenz (Code + eigene Pixelart + Musik)", "path": "res://LICENSE"},
	{"label": "Lern-Musik „Fill's Lernzeit“ – MIT", "path": "res://LICENSES/MUSIC.md"},
	{"label": "Fill Art License 1.0 (Recraft-Kunst-Assets)", "path": "res://LICENSES/FILL-ART-LICENSE-1.0.txt"},
	{"label": "Kunst-Assets – Herkunft und Dateiliste", "path": "res://LICENSES/ART-ASSETS.md"},
	{"label": "Godot Engine – MIT", "path": "res://LICENSES/MIT-Godot.txt"},
	{"label": "Noto-Schriften – OFL 1.1", "path": "res://LICENSES/OFL-1.1.txt"},
	{"label": "Piper – MIT", "path": "res://LICENSES/MIT-Piper.txt"},
	{"label": "Web-Stimmen – CC0 / CC BY 4.0", "path": "res://LICENSES/TTS-VOICES.md"},
	{"label": "Web-TTS – MIT", "path": "res://LICENSES/MIT-WebTTS.txt"},
	{"label": "espeak-ng – GPLv3+", "path": "res://LICENSES/GPL-3.0.txt"},
	{"label": "Quellenangebot (GPLv3)", "path": "res://LICENSES/SOURCE-OFFER.md"},
	{"label": "Hinweise zu Fremdkomponenten", "path": "res://THIRD-PARTY-NOTICES.md"},
	{"label": "Tierstimmen – CC0 / Public Domain / CC BY", "path": "res://LICENSES/ANIMAL-SOUNDS.md"},
	{"label": "Geräusche – CC0 (Fahrzeuge, Berufe, Natur, Alltag)", "path": "res://LICENSES/SOUNDS.md"},
	{"label": "Wimmel-Suchgeräusche – CC0 / CC BY-SA / Public Domain", "path": "res://LICENSES/WIMMEL_SOUNDS.md"},
]

var _license_select: OptionButton
var _license_text: TextEdit
var _license_paths: Array[String] = []
var _info_button: Button
var _license_button: Button
var _info_panel: Control
var _license_panel: Control


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	_select_initial_license()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_left = 24
	center.offset_top = 16
	center.offset_right = -24
	center.offset_bottom = -16
	add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(1080, 640)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	box.add_child(header)

	var fill := TextureRect.new()
	fill.custom_minimum_size = Vector2(64, 64)
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.texture = load("res://assets/mascot/hd/fill_wave.png") as Texture2D
	fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(fill)

	var title_box := VBoxContainer.new()
	title_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	header.add_child(title_box)

	var title := Label.new()
	title.text = "Über Fill & Lizenzen"
	FillTheme.style_title(title, 26, FillTheme.TEAL_DEEP)
	title_box.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Version %s · Code & eigene Musik MIT · Kunst-Assets FAL 1.0 · werbefrei · kein Tracking" % _version_string()
	FillTheme.style_label(subtitle, 14, FillTheme.MUTED, false)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(subtitle)

	var close_button := Button.new()
	close_button.text = "Zurück"
	close_button.custom_minimum_size = Vector2(130, 48)
	close_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(close_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 22)
	FillTheme.style_button_text(close_button, 17, FillTheme.WHITE)
	close_button.pressed.connect(_close)
	header.add_child(close_button)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 1)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	divider.color = Color("#DCE5E8")
	box.add_child(divider)

	var switch_row := HBoxContainer.new()
	switch_row.add_theme_constant_override("separation", 8)
	box.add_child(switch_row)

	_info_button = Button.new()
	_info_button.text = "Über Fill"
	_info_button.custom_minimum_size = Vector2(200, 42)
	_info_button.focus_mode = Control.FOCUS_ALL
	_info_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_info_button.pressed.connect(_show_info_panel)
	switch_row.add_child(_info_button)

	_license_button = Button.new()
	_license_button.text = "Lizenztexte"
	_license_button.custom_minimum_size = Vector2(200, 42)
	_license_button.focus_mode = Control.FOCUS_ALL
	_license_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_license_button.pressed.connect(_show_license_panel)
	switch_row.add_child(_license_button)

	var info_scroll := TouchScrollContainer.new()
	info_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(info_scroll)
	_info_panel = info_scroll

	var content := HBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 24)
	info_scroll.add_child(content)

	var left_column := VBoxContainer.new()
	left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_column.add_theme_constant_override("separation", 8)
	content.add_child(left_column)

	var right_column := VBoxContainer.new()
	right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_column.add_theme_constant_override("separation", 8)
	content.add_child(right_column)

	_add_section(left_column, "Fill", "Werbefreie Lern-App für Vorschule bis Klasse 4. "
		+ "Der Quellcode, die eigene Pixelart und die eigene Lern-Musik "
		+ "„Fill's Lernzeit“ stehen unter der MIT-Lizenz. "
		+ "Ein Teil der Illustrationen (Fill-Posen, Home-Bühne, Führerschein, "
		+ "Zertifikat) wurde mit KI-Unterstützung (Recraft) erstellt und steht "
		+ "unter der Fill Art License 1.0. "
		+ "Copyright (c) 2026 Fill contributors.")
	_add_credit_section(left_column)
	_add_section(left_column, "Godot Engine", "Godot Engine 4.7.2 (MIT-Lizenz), "
		+ "Copyright (c) Godot Engine contributors.")
	_add_section(left_column, "Schriften", "Noto Sans, Noto Sans Math und Noto Sans Symbols 2 – "
		+ "SIL Open Font License 1.1.")
	_add_section(right_column, "Sprachausgabe", _tts_text())
	_add_section(right_column, "Bilder und Ton", "Eigene Pixelart mit .aseprite-Quellen "
		+ "sowie eigene Handzeichnungen (siehe Credits). "
		+ "Ein Teil der Illustrationen wurde mit KI-Unterstützung (Recraft) "
		+ "erstellt; diese Assets stehen unter der Fill Art License 1.0, der "
		+ "Code unter MIT. Details unter „Lizenztexte“ → „Kunst-Assets“. "
		+ "Die eigene Lern-Musik „Fill's Lernzeit“ steht unter MIT. "
		+ "Soundeffekte werden zur Laufzeit erzeugt. Tierstimmen: 17 freie Aufnahmen "
		+ "(CC0, Public Domain, CC BY 3.0/4.0); Geräusche: 18 CC0-Aufnahmen "
		+ "(Fahrzeuge, Berufe, Natur, Alltag). Urheber und Lizenzen unter "
		+ "„Lizenztexte“ → „Tierstimmen“ bzw. „Geräusche“.")
	_add_section(right_column, "Datenschutz", "Keine Werbung, keine In-App-Käufe, kein Tracking, "
		+ "keine Netzwerkverbindung. Alle Daten bleiben lokal auf diesem Gerät (save_data.json).")
	_add_contact_section(right_column)

	_license_panel = VBoxContainer.new()
	_license_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_license_panel.add_theme_constant_override("separation", 8)
	_license_panel.visible = false
	box.add_child(_license_panel)

	var license_hint := Label.new()
	license_hint.text = "Die vollständigen Lizenztexte. Der Text ist markier- und kopierbar."
	license_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(license_hint, 13, FillTheme.MUTED, false)
	_license_panel.add_child(license_hint)

	_license_select = OptionButton.new()
	_license_select.custom_minimum_size = Vector2(340, 44)
	_license_select.focus_mode = Control.FOCUS_ALL
	_license_select.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_license_select, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	_license_panel.add_child(_license_select)

	_license_text = TextEdit.new()
	_license_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_license_text.custom_minimum_size = Vector2(0, 260)
	_license_text.editable = false
	_license_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_license_text.scroll_fit_content_height = false
	_license_text.add_theme_font_size_override("font_size", 13)
	_license_text.add_theme_color_override("font_color", FillTheme.INK)
	_license_text.add_theme_color_override("font_readonly_color", FillTheme.INK)
	_license_text.add_theme_color_override("font_selected_color", FillTheme.WHITE)
	_license_text.add_theme_color_override("selection_color", FillTheme.TEAL)
	_license_text.add_theme_color_override("caret_color", FillTheme.INK)
	_license_text.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#F3F7F8"), 14, 12, 10))
	_license_text.add_theme_stylebox_override("read_only", FillTheme.rounded_style(Color("#F3F7F8"), 14, 12, 10))
	_license_panel.add_child(_license_text)

	_license_select.item_selected.connect(_on_license_selected)
	_show_info_panel()


func _show_info_panel() -> void:
	if not is_instance_valid(_info_panel) or not is_instance_valid(_license_panel):
		return
	_info_panel.visible = true
	_license_panel.visible = false
	_style_switch(_info_button, true)
	_style_switch(_license_button, false)


func _show_license_panel() -> void:
	if not is_instance_valid(_info_panel) or not is_instance_valid(_license_panel):
		return
	_info_panel.visible = false
	_license_panel.visible = true
	_style_switch(_info_button, false)
	_style_switch(_license_button, true)


func _style_switch(button: Button, active: bool) -> void:
	if active:
		FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 16)
		FillTheme.style_button_text(button, 16, FillTheme.WHITE)
	else:
		FillTheme.apply_button_skin(button, Color("#E4E9EC"), FillTheme.INK, 16)
		FillTheme.style_button_text(button, 16, FillTheme.INK)



func _add_section(parent: VBoxContainer, heading: String, body: String) -> void:
	var title := Label.new()
	title.text = heading
	FillTheme.style_title(title, 18, FillTheme.TEAL_DEEP)
	parent.add_child(title)
	parent.add_child(_make_body_label(body))


func _add_credit_section(parent: VBoxContainer) -> void:
	var title := Label.new()
	title.text = "Credits"
	FillTheme.style_title(title, 18, FillTheme.TEAL_DEEP)
	parent.add_child(title)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)

	var heart := TextureRect.new()
	heart.texture = load("res://assets/ui/icon_herz_gezeichnet.png") as Texture2D
	FillTheme.apply_icon_filter(heart, heart.texture)
	heart.custom_minimum_size = Vector2(48, 64)
	heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	heart.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	heart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(heart)

	var credit := _make_body_label(
		"Antonino Filippello – Projektidee, Entwicklung, Gestaltung und Grafikdesign.")
	credit.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(credit)


func _make_body_label(body: String) -> RichTextLabel:
	var label := RichTextLabel.new()
	label.bbcode_enabled = false
	label.text = body
	label.fit_content = true
	label.scroll_active = false
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("normal_font_size", 14)
	label.add_theme_color_override("default_color", FillTheme.INK)
	return label


func _add_contact_section(parent: VBoxContainer) -> void:
	_add_section(parent, "Kontakt & Rechtliches",
		"Fill ist ein privates, nicht-kommerzielles Open-Source-Projekt. Der "
		+ "Quellcode steht unter der MIT-Lizenz; die mit Recraft erstellten "
		+ "Kunst-Assets stehen unter der Fill Art License 1.0. "
		+ "Kontakt, Fehlerberichte und Wünsche bitte über die GitHub-Issues. "
		+ "Es gibt keine Werbung, keine In-App-Käufe und kein Tracking. "
		+ "Die Datenschutzerklärung gilt auch für die Store- und Web-Version.")
	var links := HFlowContainer.new()
	links.add_theme_constant_override("h_separation", 8)
	links.add_theme_constant_override("v_separation", 6)
	parent.add_child(links)
	_add_link_button(links, "GitHub-Issues", ISSUES_URL)
	_add_link_button(links, "Datenschutz", PRIVACY_URL)
	_add_link_button(links, "Quellcode", PROJECT_URL)


func _add_link_button(parent: Control, text: String, url: String) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 38)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = url
	FillTheme.apply_button_skin(button, Color("#E6EEF1"), FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(button, 13, FillTheme.TEAL_DEEP)
	button.pressed.connect(func() -> void:
		var sfx := get_node_or_null("/root/SFXManager")
		if sfx != null:
			sfx.call("play_click")
		OS.shell_open(url)
	)
	parent.add_child(button)


func _tts_text() -> String:
	if OS.has_feature("web"):
		return ("Im Browser: Web Speech API oder Piper-WASM. Piper (MIT), "
			+ "espeak-ng im Piper-Paket (GPLv3+), ONNX Runtime (MIT). "
			+ "Stimmen: de_DE-thorsten-medium (CC0) und en_GB-cori-medium "
			+ "(Cori Samuel / Hi-Fi TTS, CC BY 4.0, NVIDIA). "
			+ "Namensnennung: LICENSES/TTS-VOICES.md. "
			+ "Das Quellenangebot zur GPL-Komponente liegt unter LICENSES/SOURCE-OFFER.md.")
	if OS.get_name() == "Android":
		return "Android-System-Sprachausgabe. Es werden keine GPL-Binaries mitgeliefert."
	return ("System-Sprachausgabe (spd-say) oder optionales Piper-Paket (Linux, nicht Teil "
		+ "der Standard-Auslieferung). Piper: MIT; espeak-ng: GPLv3+; "
		+ "Stimmen: Thorsten high (CC0), Cori high (LibriVox, public domain).")


func _version_string() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "1.0"))


func _select_initial_license() -> void:
	for entry in LICENSE_ENTRIES:
		var path := str(entry.get("path", ""))
		if not FileAccess.file_exists(path):
			continue
		_license_paths.append(path)
		_license_select.add_item(str(entry.get("label", path.get_file())))
	if _license_paths.is_empty():
		_license_select.add_item("Lizenztexte nicht gefunden")
		_license_select.disabled = true
		_license_text.text = "Die Lizenzdateien sind in dieser Auslieferung nicht enthalten."
		return
	_license_select.select(0)
	_on_license_selected(0)


func _on_license_selected(index: int) -> void:
	if index < 0 or index >= _license_paths.size():
		return
	var text := FileAccess.get_file_as_string(_license_paths[index])
	if text.is_empty():
		text = "Die Lizenzdatei konnte nicht gelesen werden."
	_license_text.text = text
	_license_text.scroll_vertical = 0


func _close() -> void:
	closed.emit()
	queue_free()
