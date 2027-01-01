class_name CertificateEmblem
extends VBoxContainer

## Führerscheinkarte über der Reise, im Code gezeichnet (kein Bild):
## - Medien: Presseausweis am Umhängeband mit Fill als Passfoto.
## - Code: Lochkarte; pro geschafftem Modul ist ein Loch gestanzt.
## Gesperrt ist die Karte nur eine graue Bleistiftskizze mit Schloss,
## nach dem Zertifikat ist sie bunt, pulsiert leicht und ist antippbar.

signal pressed

const LOCK_BADGE := preload("res://assets/ui/fuehrerschein/badges/lock.png")
const PHOTO := preload("res://assets/mascot/fill_idle.png")
const CARD_SIZE := Vector2(210, 150)

var _button: Button
var _card: LicenseCard
var _badge: TextureRect
var _title: Label
var _state: Label
var _unlocked := false
var _pulse: Tween
var _built := false
var show_labels := false


func _ready() -> void:
	_ensure_built()
	_apply()


## style: "press" (Medien) oder "punch" (Code).
func setup_card(style: String, accent: Color, grade_label: String, icons: Array[Texture2D], done: int, total: int) -> void:
	_ensure_built()
	_card.style = style
	_card.accent = accent
	_card.grade_label = grade_label
	_card.icons = icons
	_card.done = done
	_card.total = total
	_card.queue_redraw()


func set_state(unlocked: bool, state_text: String, tooltip: String) -> void:
	_unlocked = unlocked
	_ensure_built()
	if _state != null:
		_state.text = state_text
		_state.add_theme_color_override("font_color", FillTheme.LEAF_DARK if unlocked else FillTheme.MUTED)
	if _button != null:
		_button.disabled = not unlocked
		_button.tooltip_text = tooltip
		_button.accessibility_name = "Führerscheinkarte. " + tooltip
		_button.focus_mode = Control.FOCUS_ALL if unlocked else Control.FOCUS_NONE
	_apply()
	if unlocked:
		_start_pulse()
	else:
		_kill_pulse()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 2)
	custom_minimum_size = Vector2(220, 200 if show_labels else 170)
	_button = Button.new()
	_button.custom_minimum_size = CARD_SIZE + Vector2(0, 10)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.focus_mode = Control.FOCUS_ALL
	_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for state in ["normal", "hover", "pressed", "disabled"]:
		_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_button.add_theme_stylebox_override("focus", FillTheme.focus_style(16))
	_button.pressed.connect(func() -> void: pressed.emit())
	add_child(_button)
	_card = LicenseCard.new()
	_card.name = "LicenseCard"
	_card.photo = PHOTO
	_card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_button.add_child(_card)
	_badge = TextureRect.new()
	_badge.position = CARD_SIZE - Vector2(30, 24)
	_badge.size = Vector2(38, 38)
	_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_badge.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_badge.texture = LOCK_BADGE
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_button.add_child(_badge)
	_title = Label.new()
	_title.text = "Dein Zertifikat"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.visible = show_labels
	FillTheme.style_title(_title, 16, FillTheme.TEAL_DEEP)
	add_child(_title)
	_state = Label.new()
	_state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_state.visible = show_labels
	FillTheme.style_label(_state, 16, FillTheme.MUTED, false)
	add_child(_state)


func _apply() -> void:
	if not _built:
		return
	_card.unlocked = _unlocked
	_card.queue_redraw()
	_badge.visible = not _unlocked


func _start_pulse() -> void:
	if SaveManager.is_reduced_motion():
		return
	_kill_pulse()
	if _card == null:
		return
	_card.pivot_offset = _card.size * 0.5
	_pulse = create_tween().set_loops()
	_pulse.tween_property(_card, "scale", Vector2(1.04, 1.04), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse.tween_property(_card, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _kill_pulse() -> void:
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	_pulse = null
	if _card != null:
		_card.scale = Vector2.ONE


func _exit_tree() -> void:
	_kill_pulse()


## Die gezeichnete Karte selbst.
class LicenseCard:
	extends Control

	const PENCIL := Color(0.36, 0.30, 0.22, 0.55)
	const GRAY := Color(0.62, 0.60, 0.57)

	var style := "press"
	var accent := Color("#6C5CE7")
	var grade_label := ""
	var icons: Array[Texture2D] = []
	var done := 0
	var total := 0
	var unlocked := false
	var photo: Texture2D

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _color(value: Color) -> Color:
		if unlocked:
			return value
		var gray := value.get_luminance()
		return Color(lerpf(gray, 1.0, 0.35), lerpf(gray, 1.0, 0.35), lerpf(gray, 1.0, 0.35), value.a * 0.85)

	func _draw() -> void:
		var rect := Rect2(Vector2(4, 12), size - Vector2(8, 16))
		if rect.size.x < 60.0:
			return
		if style == "punch":
			_draw_punch(rect)
		else:
			_draw_press(rect)

	func _outline(points: PackedVector2Array, width: float = 2.2) -> void:
		if unlocked:
			PaperDraw.marker(self, points, Color(GameCard.INK, 0.75), width)
		else:
			PaperDraw.dashed(self, points, PENCIL, 1.8, 7.0, 4.0)

	func _shadow(points: PackedVector2Array) -> void:
		if not unlocked:
			return
		var shadow := PackedVector2Array()
		for point in points:
			shadow.append(point + Vector2(3, 5))
		draw_colored_polygon(shadow, Color(0.12, 0.08, 0.03, 0.22))

	func _photo(rect: Rect2) -> void:
		draw_rect(rect, _color(Color("#DDF1FF")))
		if photo != null:
			# Nur der Kopf als Passfoto (oberer Teil der Pose).
			var source := Vector2(photo.get_width(), photo.get_height())
			var region := Rect2(Vector2(source.x * 0.12, 0), Vector2(source.x * 0.76, source.x * 0.76 * rect.size.y / rect.size.x))
			draw_texture_rect_region(photo, rect, region, Color(1, 1, 1, 1.0 if unlocked else 0.35))
		draw_rect(rect, Color(GameCard.PRINT, 0.6) if unlocked else PENCIL, false, 1.4)

	func _text(text: String, at: Vector2, font_size: int, color: Color, bold := true) -> void:
		var font := FillTheme.bold_font() if bold else FillTheme.regular_font()
		draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, _color(color))

	## Medien: Presseausweis am Umhängeband.
	func _draw_press(rect: Rect2) -> void:
		var band := _color(accent.lightened(0.2))
		draw_line(Vector2(rect.position.x + 54, rect.position.y + 4), Vector2(rect.get_center().x - 14, -14), band, 7.0, true)
		draw_line(Vector2(rect.end.x - 54, rect.position.y + 4), Vector2(rect.get_center().x + 14, -14), band, 7.0, true)
		var outline := PaperDraw.torn_rect(rect, 5, 0.8)
		_shadow(outline)
		draw_colored_polygon(outline, _color(Color("#FFFDF6")))
		var header := Rect2(rect.position + Vector2(3, 3), Vector2(rect.size.x - 6, 30))
		draw_rect(header, _color(accent))
		_text("PRESSE", header.position + Vector2(12, 22), 18, Color.WHITE)
		_text("Medien", header.position + Vector2(header.size.x - 74, 22), 16, Color(1, 1, 1, 0.85), false)
		# Clip am Band.
		draw_rect(Rect2(Vector2(rect.get_center().x - 12, rect.position.y - 8), Vector2(24, 14)), _color(Color("#C9C1B2")))
		var photo_rect := Rect2(rect.position + Vector2(12, 42), Vector2(56, 66))
		_photo(photo_rect)
		_text(grade_label, Vector2(photo_rect.end.x + 12, photo_rect.position.y + 20), 18, GameCard.INK)
		_text("Führerschein", Vector2(photo_rect.end.x + 12, photo_rect.position.y + 42), 16, GameCard.PRINT, false)
		_draw_icon_row(Vector2(photo_rect.end.x + 12, photo_rect.position.y + 52), rect.end.x - photo_rect.end.x - 24)
		_outline(PaperDraw.wobble_rect(rect, 6, 0.8, 8.0))

	## Code: Lochkarte mit abgeschnittener Ecke.
	func _draw_punch(rect: Rect2) -> void:
		var cut := 20.0
		var outline := PackedVector2Array([
			rect.position + Vector2(cut, 0), Vector2(rect.end.x, rect.position.y), rect.end,
			Vector2(rect.position.x, rect.end.y), rect.position + Vector2(0, cut)
		])
		_shadow(outline)
		draw_colored_polygon(outline, _color(Color("#F7E9BF")))
		# Spalten-Linien wie auf einer echten Lochkarte.
		var x := rect.position.x + 16.0
		while x < rect.end.x - 6.0:
			draw_line(Vector2(x, rect.position.y + 34), Vector2(x, rect.end.y - 6), _color(Color(accent, 0.15)), 1.0)
			x += 12.0
		_text("CODE", rect.position + Vector2(cut + 8, 24), 18, accent.darkened(0.2))
		_text(grade_label, Vector2(rect.position.x + 92, rect.position.y + 24), 16, GameCard.INK, false)
		# Löcher: eins pro Modul, gestanzt = geschafft.
		var count := maxi(1, total)
		var cols := mini(count, 6)
		for index in count:
			var col := index % cols
			var row := index / cols
			var hole := Rect2(Vector2(rect.position.x + 14 + col * 20, rect.position.y + 44 + row * 26), Vector2(10, 18))
			if index < done:
				draw_rect(hole, _color(Color(GameCard.INK, 0.85)))
			else:
				draw_rect(hole, _color(Color(accent, 0.45)), false, 1.4)
		var photo_rect := Rect2(Vector2(rect.end.x - 66, rect.position.y + 38), Vector2(54, 62))
		_photo(photo_rect)
		_text("Führerschein", Vector2(rect.position.x + 14, rect.end.y - 10), 16, GameCard.PRINT, false)
		var closed := outline.duplicate()
		closed.append(outline[0])
		_outline(closed)

	func _draw_icon_row(at: Vector2, width: float) -> void:
		if icons.is_empty():
			return
		var icon_size := 20.0
		var per_row := maxi(1, int(width / (icon_size + 4.0)))
		for index in icons.size():
			var icon := icons[index]
			if icon == null:
				continue
			var p := at + Vector2((index % per_row) * (icon_size + 4.0), (index / per_row) * (icon_size + 3.0))
			var stamped := unlocked or index < done
			draw_texture_rect(icon, Rect2(p, Vector2(icon_size, icon_size)), false, Color(1, 1, 1, 1.0 if stamped else 0.3))
