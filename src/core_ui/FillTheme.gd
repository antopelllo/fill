class_name FillTheme
extends RefCounted

const YELLOW := Color("#FFD93D")
const LEMON := Color("#FFD93D")
const LEMON_DARK := Color("#D99A00")
const TEAL_DEEP := Color("#0F4A54")
const HEADER_TEAL := Color("#0E6E78")
const TEAL_STRONG := Color("#0B7A85")
const TEAL := Color("#0E8C99")
const AQUA := Color("#3BE0DC")
const INK := Color("#24323A")
const MUTED := Color("#53656E")
const OFF_WHITE := Color("#FFF8E7")
const CREAM := Color("#FFF8E7")
const PAPER := Color("#FFFDF6")
const WHITE := Color("#FFFFFF")
const LEAF := Color("#3E8E5A")
const LEAF_DARK := Color("#26703F")
const SKY := Color("#8ED8E8")
const CORAL := Color("#FF8A65")
const BERRY := Color("#C94F6D")
const SUCCESS := Color("#2E7D32")
const CHECK_GREEN := Color("#467F5D")
const ERROR := Color("#C62828")
const BLUE := Color("#1769E0")
const ORANGE := Color("#B85C00")
const RED := Color("#C62828")
const PURPLE := Color("#6B2FBF")
const MEDIA_PURPLE := Color("#6C5CE7")
const CODE_INDIGO := Color("#5B5BD6")
const MATH_TEAL := Color("#0E8C99")
const DEUTSCH_AMBER := Color("#B85C00")
const ENGLISH_BLUE := Color("#2457C5")
const SACH_GREEN := Color("#26703F")
const SOFT_TEAL := Color("#DDF4F7")
const NEUTRAL_BG := Color("#E4E9EC")
const BORDER_MUTED := Color("#D3DDE2")
const PANEL_SOFT := Color("#F4F8F9")
const PANEL_LIGHT := Color("#F7FBFC")
const PALE_TEAL := Color("#DDE8EB")

const SUBJECT_STYLES := {
	"fill_math": {
		"name": "Mathe",
		"subtitle": "Rechnen mit Fill",
		"bg": Color("#DDF4F7"),
		"accent": Color("#0E8C99"),
		"soft": Color("#BDEAF2"),
		"illustration": "res://assets/ui/home/icons/animated/mathe.png"
	},
	"fill_deutsch": {
		"name": "Deutsch",
		"subtitle": "Lesen und Schreiben",
		"bg": Color("#FFF3D6"),
		"accent": Color("#B85C00"),
		"soft": Color("#FFE7B0"),
		"illustration": "res://assets/ui/home/icons/animated/deutsch.png"
	},
	"fill_english": {
		"name": "Englisch",
		"subtitle": "Erste englische Wörter",
		"bg": Color("#E3ECFF"),
		"accent": Color("#2457C5"),
		"soft": Color("#C9D9FF"),
		"illustration": "res://assets/ui/home/icons/animated/englisch.png"
	},
	"fill_code": {
		"name": "Programmieren",
		"subtitle": "Logik und kleine Rätsel",
		"bg": Color("#E8E8FF"),
		"accent": Color("#5B5BD6"),
		"soft": Color("#CFCFFF"),
		"illustration": "res://assets/ui/home/icons/animated/code_small.png"
	},
	"fill_sachunterricht": {
		"name": "Sachunterricht",
		"subtitle": "Natur und Technik",
		"bg": Color("#E3F6E5"),
		"accent": Color("#26703F"),
		"soft": Color("#C8EFCE"),
		"illustration": "res://assets/ui/home/icons/animated/sach.png"
	},
	"fill_medienkompetenz": {
		"name": "Medien",
		"subtitle": "Digital und sicher",
		"bg": Color("#F0E4FF"),
		"accent": Color("#6C5CE7"),
		"soft": Color("#DFC8FF"),
		"illustration": "res://assets/ui/home/icons/animated/medien.png"
	}
}

const AVATARS := {
	"girl": "res://assets/ui/profile/avatar_girl.png",
	"boy": "res://assets/ui/profile/avatar_boy.png",
	"neutral": "res://assets/ui/profile/avatar_neutral.png"
}

const AVATAR_DIR := "res://assets/ui/profile/avatars/png/"

# Austauschpunkt für die Art-Bible-Displayschrift (Fredoka, OFL).
# Fehlt die Datei, bleibt Noto Sans Bold der ruhige Fallback.
const DISPLAY_FONT_PATH := "res://assets/fonts/Fredoka-SemiBold.ttf"

static var _theme: Theme
static var _font_regular: Font
static var _font_bold: Font
static var _font_display: Font
static var _fallback_fonts: Array[Font] = []


static func _get_fallback_fonts() -> Array[Font]:
	if _fallback_fonts.is_empty():
		var symbols := load("res://assets/fonts/NotoSansSymbols2-Regular.ttf") as Font
		var math := load("res://assets/fonts/NotoSansMath-Regular.ttf") as Font
		if symbols != null:
			_fallback_fonts.append(symbols)
		if math != null:
			_fallback_fonts.append(math)
	return _fallback_fonts


static func regular_font() -> Font:
	if _font_regular == null:
		var font := load("res://assets/fonts/NotoSans-Regular.ttf") as FontFile
		if font != null:
			font.fallbacks = _get_fallback_fonts()
			font.allow_system_fallback = false
		_font_regular = font
	return _font_regular


static func bold_font() -> Font:
	if _font_bold == null:
		var font := load("res://assets/fonts/NotoSans-Bold.ttf") as FontFile
		if font != null:
			font.fallbacks = _get_fallback_fonts()
			font.allow_system_fallback = false
		_font_bold = font
	return _font_bold


static func display_font() -> Font:
	if _font_display == null:
		if ResourceLoader.exists(DISPLAY_FONT_PATH):
			var font := load(DISPLAY_FONT_PATH) as FontFile
			if font != null:
				font.fallbacks = _get_fallback_fonts()
				font.allow_system_fallback = false
				_font_display = font
		if _font_display == null:
			_font_display = bold_font()
	return _font_display


static func get_theme() -> Theme:
	if _theme != null:
		return _theme
	var theme := Theme.new()
	theme.default_font = regular_font()
	theme.default_font_size = 22
	theme.set_color("font_color", "Label", INK)
	theme.set_font("font", "Button", display_font())
	theme.set_font_size("font_size", "Button", 23)
	theme.set_color("font_color", "Button", INK)
	theme.set_color("font_hover_color", "Button", INK)
	theme.set_color("font_pressed_color", "Button", INK)
	theme.set_color("font_focus_color", "Button", INK)
	theme.set_stylebox("normal", "Button", rounded_style(WHITE, 20, 18, 12))
	theme.set_stylebox("hover", "Button", rounded_style(Color("#FFF7D6"), 20, 18, 12))
	theme.set_stylebox("pressed", "Button", rounded_style(Color("#FFE9A3"), 20, 18, 12))
	theme.set_stylebox("disabled", "Button", rounded_style(Color("#E4E9EC"), 20, 18, 12))
	theme.set_stylebox("focus", "Button", focus_style(20))
	theme.set_stylebox("panel", "PanelContainer", card_style())
	theme.set_stylebox("panel", "Panel", card_style())
	theme.set_stylebox("panel", "TabContainer", rounded_style(WHITE, 24, 20, 18))
	theme.set_stylebox("tab_selected", "TabContainer", rounded_style(WHITE, 16, 18, 8))
	theme.set_stylebox("tab_unselected", "TabContainer", rounded_style(Color("#DDE8EB"), 16, 18, 8))
	theme.set_stylebox("tab_hovered", "TabContainer", rounded_style(Color("#EAF3F5"), 16, 18, 8))
	theme.set_color("font_selected_color", "TabContainer", TEAL_DEEP)
	theme.set_color("font_unselected_color", "TabContainer", MUTED)
	theme.set_color("font_hovered_color", "TabContainer", TEAL_DEEP)
	theme.set_font("font", "TabContainer", bold_font())
	theme.set_font_size("font_size", "TabContainer", 18)
	_theme = theme
	return _theme


static func rounded_style(background: Color, radius: int = 24, margin_x: int = 16, margin_y: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = margin_x
	style.content_margin_right = margin_x
	style.content_margin_top = margin_y
	style.content_margin_bottom = margin_y
	return style


static func card_style() -> StyleBoxFlat:
	var style := rounded_style(WHITE, 26, 22, 18)
	style.shadow_color = Color(0.04, 0.15, 0.18, 0.13)
	style.shadow_size = 10
	style.shadow_offset = Vector2(0, 5)
	return style


static func focus_style(radius: int = 22) -> StyleBoxFlat:
	var style := rounded_style(Color(1, 1, 1, 0), radius, 0, 0)
	style.border_color = TEAL_DEEP
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	return style


static func apply_button_skin(button: Button, base_color: Color, text_color: Color = INK, radius: int = 24) -> void:
	var normal := rounded_style(base_color, radius, 18, 12)
	normal.shadow_color = Color(0.04, 0.15, 0.18, 0.12)
	normal.shadow_size = 5
	normal.shadow_offset = Vector2(0, 3)
	var hover := rounded_style(base_color.lightened(0.07), radius, 18, 12)
	hover.shadow_color = Color(0.04, 0.15, 0.18, 0.14)
	hover.shadow_size = 7
	hover.shadow_offset = Vector2(0, 4)
	var pressed := rounded_style(base_color.darkened(0.09), radius, 18, 12)
	var focus := focus_style(radius)
	focus.border_color = text_color if text_color != INK else TEAL_DEEP
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_pressed_color", text_color)
	button.add_theme_color_override("font_focus_color", text_color)


static func style_button_text(button: Button, size: int, color: Color = INK) -> void:
	button.add_theme_font_override("font", display_font())
	button.add_theme_font_size_override("font_size", size)
	button.add_theme_color_override("font_color", color)
	button.add_theme_color_override("font_hover_color", color)
	button.add_theme_color_override("font_pressed_color", color)
	button.add_theme_color_override("font_focus_color", color)


static var _slider_knob: Texture2D
static var _slider_knob_disabled: Texture2D


static func _make_slider_knob(fill: Color, border: Color) -> Texture2D:
	var size := 30
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var center := Vector2(size * 0.5 - 0.5, size * 0.5 - 0.5)
	for y in size:
		for x in size:
			var distance := Vector2(x, y).distance_to(center)
			if distance <= 12.2:
				image.set_pixel(x, y, fill)
			elif distance <= 14.0:
				image.set_pixel(x, y, border)
	return ImageTexture.create_from_image(image)


static func style_slider(slider: HSlider) -> void:
	slider.add_theme_stylebox_override("slider", rounded_style(Color("#DDE8EB"), 7, 0, 5))
	slider.add_theme_stylebox_override("grabber_area", rounded_style(TEAL_STRONG, 7, 0, 5))
	slider.add_theme_stylebox_override("grabber_area_highlight", rounded_style(TEAL, 7, 0, 5))
	if _slider_knob == null:
		_slider_knob = _make_slider_knob(TEAL_STRONG, TEAL_DEEP)
	if _slider_knob_disabled == null:
		_slider_knob_disabled = _make_slider_knob(Color("#C5D0D5"), Color("#9AA9B0"))
	slider.add_theme_icon_override("grabber", _slider_knob)
	slider.add_theme_icon_override("grabber_highlight", _slider_knob)
	slider.add_theme_icon_override("grabber_disabled", _slider_knob_disabled)


static func style_label(label: Label, size: int, color: Color = INK, bold: bool = false) -> void:
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_font_override("font", display_font())


## Die handgezeichneten Icons (Münze, Stern, Gamepad, Schloss, Haus, Glühbirne,
## Lautsprecher, Zitrone mit Krone, Wissen-Buch, Herz, Haken, Kreuz, Play,
## Wiederholen, Ball, die neuen Bildbibliotheks-Motive und die
## Wasserfarben-Fächer-Icons aus dem Hauptmenü, je mit Mipmaps) werden in
## kleinen Größen linear gefiltert, damit sie sauber bleiben. Pixelart-Icons
## bleiben beim projektweiten Nearest-Filter.
static func apply_icon_filter(item: CanvasItem, texture: Texture2D) -> void:
	if item == null or texture == null:
		return
	var path := texture.resource_path
	if path == "res://assets/ui/icon_coin.png" \
			or path == "res://assets/ui/icon_stern_gezeichnet.png" \
			or path == "res://assets/ui/icon_gamepad_gezeichnet.png" \
			or path == "res://assets/ui/icon_lock_gezeichnet.png" \
			or path == "res://assets/ui/icon_lock.png" \
			or path == "res://assets/ui/icon_home.png" \
			or path == "res://assets/ui/icon_bulb.png" \
			or path == "res://assets/ui/icon_speaker.png" \
			or path == "res://assets/ui/icon_check.png" \
			or path == "res://assets/ui/icon_cross.png" \
			or path == "res://assets/ui/icon_play.png" \
			or path == "res://assets/ui/icon_play_white.png" \
			or path == "res://assets/ui/icon_herz_gezeichnet.png" \
			or path == "res://assets/ui/icon_zitrone_gezeichnet.png" \
			or path == "res://assets/ui/icon_wissen_gezeichnet.png" \
			or path == "res://assets/ui/icon_wiederholen_gezeichnet.png" \
			or path == "res://assets/ui/home/ornament_leaf.png" \
			or path == "res://assets/ui/pictures/dinge/ball.png" \
			or path == "res://assets/ui/pictures/dinge/uhr.png" \
			or path == "res://assets/ui/pictures/dinge/schluessel.png" \
			or path == "res://assets/ui/pictures/formen/wuerfel.png" \
			or path == "res://assets/ui/pictures/schule/buch.png" \
			or path == "res://assets/ui/pictures/medien/handy.png" \
			or path == "res://assets/ui/pictures/medien/radio.png" \
			or path.begins_with("res://assets/ui/home/icons/animated/") \
			or path.ends_with("/item_coin.png"):
		item.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


static func style_title(label: Label, size: int, color: Color = INK) -> void:
	style_label(label, size, color, true)


static func subject_style(subject_id: String) -> Dictionary:
	if SUBJECT_STYLES.has(subject_id):
		return (SUBJECT_STYLES[subject_id] as Dictionary).duplicate(true)
	return {
		"name": "Fach",
		"subtitle": "",
		"bg": Color("#DDF4F7"),
		"accent": TEAL_DEEP,
		"soft": Color("#BDEAF2"),
		"illustration": ""
	}


static func subject_color(subject: Dictionary) -> Color:
	var subject_id := str(subject.get("id", ""))
	if SUBJECT_STYLES.has(subject_id):
		return subject_style(subject_id)["accent"] as Color
	return Color.from_string(str(subject.get("color", "#1769E0")), BLUE)


static func subject_display_name(subject_id: String, fallback: String = "") -> String:
	var style := subject_style(subject_id)
	var name := str(style.get("name", ""))
	if not name.is_empty() and name != "Fach":
		return name
	return fallback if not fallback.is_empty() else subject_id


static func subject_illustration(subject_id: String) -> Texture2D:
	var style := subject_style(subject_id)
	var path := str(style.get("illustration", ""))
	if not path.is_empty() and ResourceLoader.exists(path):
		return load(path) as Texture2D
	# Erweiterungen mit eigener Fach-ID können weiterhin icon_<id>.png nutzen.
	var suffix := subject_id.trim_prefix("fill_")
	var fallback := "res://assets/ui/icon_%s.png" % suffix
	if ResourceLoader.exists(fallback):
		return load(fallback) as Texture2D
	return null


## Alle Ansichten (Klassenauswahl, Lektionskopf, Fachkacheln, Sticker,
## Lernbericht, Führerschein) nutzen dieselben Fächer-Icons wie das Hauptmenü.
static func subject_icon(subject_id: String) -> Texture2D:
	return subject_illustration(subject_id)


static func avatar_texture(avatar_id: String) -> Texture2D:
	var path := ""
	if AvatarCatalog.is_valid_id(avatar_id):
		path = AVATAR_DIR + avatar_id + ".png"
	elif AVATARS.has(avatar_id):
		path = str(AVATARS[avatar_id])
	else:
		path = str(AVATARS["girl"])
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


static func avatar_ids() -> Array[String]:
	return ["girl", "boy", "neutral"]
