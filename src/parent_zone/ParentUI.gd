class_name ParentUI
extends RefCounted

## Gemeinsame Bausteine für den Elternbereich: Karten, Zeilen, Ampel-Bewertung.
## Eine Schriftgrößen-Skala, ein Kartenstil – damit Bericht, Einstellungen und
## Werkzeuge gleich aussehen.

const SIZE_PAGE := 26
const SIZE_CARD_TITLE := 20
const SIZE_ROW_TITLE := 16
const SIZE_BODY := 15
const SIZE_HINT := 14
const SIZE_SMALL := 13

const PAGE_BG := Color("#F2F6F7")
const DIVIDER := Color("#E3EAED")
const SWITCH_ON := Color("#2E8B57")
const SWITCH_OFF := Color("#C9D3D8")

## Ampel-Stufen. Eine Stelle für alle Grenzen, damit Bericht und Export
## dieselbe Sprache sprechen.
const MIN_QUESTIONS := 3
const LEVELS := {
	"super": {"label": "Sehr gut", "color": Color("#2E8B57"), "soft": Color("#E2F4E8"), "text": Color("#1E6B40")},
	"good": {"label": "Gut", "color": Color("#6DAE3C"), "soft": Color("#EDF6E2"), "text": Color("#3F6E1C")},
	"practice": {"label": "Übt noch", "color": Color("#E0A21B"), "soft": Color("#FFF3D6"), "text": Color("#7A5200")},
	"help": {"label": "Braucht Hilfe", "color": Color("#DC6B4F"), "soft": Color("#FDE8E2"), "text": Color("#9B3A2A")},
	"none": {"label": "Noch nicht geübt", "color": Color("#B4C1C7"), "soft": Color("#EEF2F3"), "text": Color("#6A7C84")},
}


static func rating_key(accuracy: float, questions: int) -> String:
	if questions < MIN_QUESTIONS:
		return "none"
	if accuracy >= 0.85:
		return "super"
	if accuracy >= 0.65:
		return "good"
	if accuracy >= 0.45:
		return "practice"
	return "help"


static func rating(accuracy: float, questions: int) -> Dictionary:
	var key := rating_key(accuracy, questions)
	var level: Dictionary = (LEVELS[key] as Dictionary).duplicate()
	level["key"] = key
	return level


static func card_style(background: Color = Color.WHITE) -> StyleBoxFlat:
	var style := FillTheme.rounded_style(background, 22, 20, 16)
	style.shadow_color = Color(0.04, 0.15, 0.18, 0.07)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 2)
	return style


## Karte mit optionalem Titel und Hinweis. Inhalt kommt in card_body(card).
static func make_card(title: String = "", hint: String = "", background: Color = Color.WHITE) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", card_style(background))
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	card.add_child(body)
	card.set_meta("body", body)
	if not title.is_empty():
		var head := VBoxContainer.new()
		head.add_theme_constant_override("separation", 2)
		body.add_child(head)
		head.add_child(title_label(title, SIZE_CARD_TITLE, FillTheme.TEAL_DEEP))
		if not hint.is_empty():
			head.add_child(hint_label(hint))
	return card


static func card_body(card: Control) -> VBoxContainer:
	return card.get_meta("body") as VBoxContainer


static func title_label(text: String, size: int = SIZE_ROW_TITLE, color: Color = FillTheme.INK) -> Label:
	var label := Label.new()
	label.text = text
	FillTheme.style_title(label, size, color)
	return label


static func body_label(text: String, size: int = SIZE_BODY, color: Color = FillTheme.INK) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(label, size, color, false)
	return label


static func hint_label(text: String, size: int = SIZE_HINT) -> Label:
	return body_label(text, size, FillTheme.MUTED)


static func divider() -> ColorRect:
	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(0, 1)
	line.color = DIVIDER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


## Einstellungszeile: Titel + Hinweis links, Bedienelement rechts.
static func setting_row(parent: Container, title: String, hint: String, control: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.custom_minimum_size = Vector2(0, 48)
	parent.add_child(row)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_box.add_theme_constant_override("separation", 0)
	row.add_child(text_box)
	text_box.add_child(title_label(title, SIZE_ROW_TITLE, FillTheme.INK))
	if not hint.is_empty():
		var hint_text := hint_label(hint)
		hint_text.name = "Hint"
		text_box.add_child(hint_text)
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(control)
	return row


static func pill(text: String, background: Color, foreground: Color, size: int = SIZE_SMALL) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.mouse_filter = Control.MOUSE_FILTER_PASS
	chip.add_theme_stylebox_override("panel", FillTheme.rounded_style(background, 14, 12, 4))
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(label, size, foreground)
	chip.add_child(label)
	return chip


static func rating_pill(level: Dictionary, size: int = SIZE_SMALL) -> PanelContainer:
	return pill(str(level.get("label", "")), level.get("soft", Color.WHITE) as Color, level.get("text", FillTheme.INK) as Color, size)


static func bar(ratio: float, color: Color, height: int = 14, track: Color = Color("#E7EEF1")) -> ProgressBar:
	var progress := ProgressBar.new()
	progress.custom_minimum_size = Vector2(0, height)
	progress.max_value = 100.0
	progress.value = clampf(ratio, 0.0, 1.0) * 100.0
	progress.show_percentage = false
	progress.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	progress.mouse_filter = Control.MOUSE_FILTER_PASS
	var radius := int(height / 2.0)
	progress.add_theme_stylebox_override("background", FillTheme.rounded_style(track, radius, 0, 0))
	progress.add_theme_stylebox_override("fill", FillTheme.rounded_style(color, radius, 0, 0))
	return progress


static func icon(texture: Texture2D, edge: int = 32) -> TextureRect:
	var rect := TextureRect.new()
	rect.custom_minimum_size = Vector2(edge, edge)
	rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.texture = texture
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


## kind: "primary" | "soft" | "outline" | "danger"
static func button(text: String, kind: String = "soft", min_height: int = 44) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, min_height)
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var base := Color("#E8F6F8")
	var fg := FillTheme.TEAL_DEEP
	match kind:
		"primary":
			base = FillTheme.TEAL_STRONG
			fg = FillTheme.WHITE
		"outline":
			base = FillTheme.WHITE
		"danger":
			base = Color("#FDEBE7")
			fg = Color("#9B3A2A")
	FillTheme.apply_button_skin(b, base, fg, 16)
	FillTheme.style_button_text(b, SIZE_BODY, fg)
	b.add_theme_stylebox_override("disabled", FillTheme.rounded_style(Color("#EEF2F3"), 16, 18, 12))
	b.add_theme_color_override("font_disabled_color", Color("#A6B4B8"))
	return b


static func style_select(option: OptionButton, min_width: int = 0, font_size: int = SIZE_BODY) -> void:
	option.custom_minimum_size = Vector2(min_width, 44)
	option.focus_mode = Control.FOCUS_ALL
	option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	option.add_theme_font_override("font", FillTheme.bold_font())
	option.add_theme_font_size_override("font_size", font_size)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		option.add_theme_color_override(state, FillTheme.TEAL_DEEP)
	option.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#EEF6F7"), 16, 14, 6))
	option.add_theme_stylebox_override("hover", FillTheme.rounded_style(Color("#E2F1F3"), 16, 14, 6))
	option.add_theme_stylebox_override("pressed", FillTheme.rounded_style(Color("#D5EAED"), 16, 14, 6))
	option.add_theme_stylebox_override("focus", FillTheme.focus_style(16))


static func switch(enabled: bool) -> ParentSwitch:
	var toggle := ParentSwitch.new()
	toggle.set_on(enabled, false)
	return toggle


static func format_minutes(total_seconds: int) -> String:
	if total_seconds <= 0:
		return "0 Min"
	if total_seconds >= 3600:
		var hours := int(total_seconds / 3600.0)
		var minutes := int((total_seconds % 3600) / 60.0)
		return "%d Std %d Min" % [hours, minutes] if minutes > 0 else "%d Std" % hours
	return "%d Min" % maxi(1, int(round(float(total_seconds) / 60.0)))
