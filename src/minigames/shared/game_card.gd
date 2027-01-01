class_name GameCard
extends RefCounted

## Start-, Ergebnis- und Pausenkarte der Mini-Games im Heft-Look: ein
## Zettel aus Karopapier mit rotem Heftrand, Filzstift-Kontur und zwei
## Klebestreifen. Der Titel steht auf Washi-Tape, „Neuer Bestwert!“ ist ein
## Stempel, die Knöpfe sind aus Papier. Passt zum Karo-Himmel (PaperSky)
## und zum Stickerbuch.
##
## `dress_overlay()` einmal in `_ready()`, `refresh()` nach jedem Füllen
## der Karte (Texte, Tutorial, Medaille und Knöpfe ändern sich je Modus).

const Decor := preload("res://src/core_ui/stickerbook/StickerbookDecor.gd")
const INK := Color("#3B3226")
const PRINT := Color("#7A6446")
const PAPER := Color("#FFFCF2")
const STAMP_RED := Color("#C24E4E")
const DIM_COLOR := Color(0.17, 0.12, 0.07, 0.42)
const BUTTON_YELLOW := Color("#FFD94A")
const BUTTON_PAPER := Color("#FFF8E7")
const BUTTON_OFF := Color("#E2D9C8")
const NOTE_YELLOW := Color("#FFF4BD")
## Innenabstand des Zettels (links, oben, rechts, unten).
const PAD := Vector4(38, 24, 32, 20)
## Platz, der über und unter dem Zettel frei bleibt (Klebeband, Schatten).
const SCREEN_MARGIN := 40.0


## Dimmer, Zettel und Titel-Klebeband für ein Spiel-Overlay
## (`Overlay/Dimmer`, `Overlay/Center/Card/VBox/Title`).
static func dress_overlay(overlay: Control, tape_color: Color, seed_value: int = 1) -> void:
	if overlay == null:
		return
	var dimmer := overlay.get_node_or_null("Dimmer") as ColorRect
	if dimmer != null:
		dimmer.color = DIM_COLOR
	var card := overlay.get_node_or_null("Center/Card") as PanelContainer
	if card == null:
		return
	dress_card(card, tape_color, seed_value)
	var title := card.get_node_or_null("VBox/Title") as Label
	if title != null:
		put_on_tape(title, tape_color, seed_value)
	var fill := card.get_node_or_null("VBox/FillImage") as Control
	if fill != null:
		fill.custom_minimum_size = Vector2(112, 112)
	# Container setzen Skalierung beim Anordnen zurück: erst danach anpassen.
	var parent := card.get_parent() as Container
	if parent != null:
		parent.sort_children.connect(func() -> void: (func() -> void: _fit(card)).call_deferred())
	refresh(overlay)


## Macht aus einer PanelContainer-Karte einen Papierzettel.
## corner_tapes: zwei Klebestreifen an den oberen Ecken.
## padding: Innenabstand (links, oben, rechts, unten); Standard `PAD`.
static func dress_card(card: PanelContainer, tape_color: Color, seed_value: int = 1, corner_tapes: bool = true, padding: Vector4 = PAD) -> void:
	if card == null or card.has_node("PaperBack"):
		return
	var style := StyleBoxEmpty.new()
	style.content_margin_left = padding.x
	style.content_margin_top = padding.y
	style.content_margin_right = padding.z
	style.content_margin_bottom = padding.w
	card.add_theme_stylebox_override("panel", style)
	var back := PaperBack.new()
	back.name = "PaperBack"
	back.tape_color = tape_color
	back.seed_value = seed_value
	back.corner_tapes = corner_tapes
	back.show_behind_parent = true
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(back)
	card.move_child(back, 0)


## Setzt eine Überschrift auf ein Stück Klebeband (Label bleibt dasselbe
## Objekt, damit Spiel-Skripte weiter `text` setzen können).
static func put_on_tape(title: Label, tape_color: Color, seed_value: int = 1) -> void:
	var parent := title.get_parent()
	if parent == null or parent.name == "TitleTape":
		return
	var holder := CenterContainer.new()
	holder.name = "TitleHolder"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(holder)
	parent.move_child(holder, title.get_index())
	var tape := Decor.TapeTitle.new()
	tape.name = "TitleTape"
	tape.color = tape_color
	tape.seed_value = seed_value * 7 + 3
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(tape)
	title.reparent(tape, false)
	title.add_theme_color_override("font_color", INK)
	tape.add_theme_constant_override("margin_left", 26)
	tape.add_theme_constant_override("margin_right", 26)


## Nach jedem Füllen der Karte: Farben, Stempel, Tutorial-Zettel, Knöpfe.
static func refresh(overlay: Control) -> void:
	if overlay == null:
		return
	var vbox := overlay.get_node_or_null("Center/Card/VBox") as VBoxContainer
	if vbox == null:
		return
	_ink(vbox.get_node_or_null("Message"), INK)
	_ink(vbox.get_node_or_null("Score"), INK)
	var highscore := vbox.get_node_or_null("Highscore") as Label
	if highscore != null:
		_stamp_highscore(highscore)
	var tutorial := vbox.get_node_or_null("Tutorial") as PanelContainer
	if tutorial != null:
		tutorial.add_theme_stylebox_override("panel", note_style())
		for label in tutorial.find_children("*", "Label", true, false):
			_ink(label, INK)
	var medal := vbox.get_node_or_null("MedalRow")
	if medal != null:
		for label in medal.find_children("*", "Label", true, false):
			_ink(label, INK)
	var primary := vbox.get_node_or_null("Buttons/PrimaryButton") as Button
	if primary != null:
		paper_button(primary, BUTTON_OFF if primary.disabled else BUTTON_YELLOW, 22)
	var menu := vbox.get_node_or_null("Buttons/MenuButton") as Button
	if menu != null:
		paper_button(menu, BUTTON_PAPER, 20)


## Knopf aus Tonpapier mit Filzstift-Rand und Schatten.
static func paper_button(button: Button, color: Color, font_size: int = 20) -> void:
	var normal := FillTheme.rounded_style(color, 16, 18, 8)
	normal.border_color = Color(PRINT, 0.75)
	normal.set_border_width_all(2)
	normal.shadow_color = Color(0.2, 0.13, 0.05, 0.28)
	normal.shadow_size = 3
	normal.shadow_offset = Vector2(2, 4)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = color.lightened(0.12)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = color.darkened(0.08)
	pressed.shadow_offset = Vector2(1, 1)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = BUTTON_OFF
	disabled.border_color = Color(PRINT, 0.35)
	disabled.shadow_size = 0
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", FillTheme.focus_style(16))
	FillTheme.style_button_text(button, font_size, INK)
	button.add_theme_color_override("font_disabled_color", Color(PRINT, 0.8))


## Gelber Notizzettel (für „So geht's“).
static func note_style() -> StyleBoxFlat:
	var style := FillTheme.rounded_style(NOTE_YELLOW, 4, 14, 10)
	style.border_color = Color(PRINT, 0.3)
	style.set_border_width_all(1)
	style.shadow_color = Color(0.2, 0.13, 0.05, 0.16)
	style.shadow_size = 3
	style.shadow_offset = Vector2(1, 3)
	return style


## Zu hohe Zettel (lange Anleitung, kleiner Bildschirm) passend verkleinern.
static func _fit(card: Control) -> void:
	if not is_instance_valid(card):
		return
	var area := card.get_parent_area_size()
	var needed := card.size.y
	var factor := 1.0
	if needed > 1.0 and area.y > 1.0:
		factor = clampf((area.y - SCREEN_MARGIN * 2.0) / needed, 0.7, 1.0)
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(factor, factor)


static func _ink(node: Node, color: Color) -> void:
	if node is Label:
		(node as Label).add_theme_color_override("font_color", color)


## „Neuer Bestwert!“ als roter Stempel, sonst eine leise Notiz.
static func _stamp_highscore(label: Label) -> void:
	var is_new := label.text.begins_with("Neuer Bestwert")
	label.add_theme_color_override("font_color", STAMP_RED if is_new else PRINT)
	label.add_theme_font_override("font", FillTheme.bold_font() if is_new else FillTheme.regular_font())
	label.add_theme_font_size_override("font_size", 22 if is_new else 16)
	var stamp := label.get_node_or_null("StampRing") as StampRing
	if is_new and stamp == null:
		stamp = StampRing.new()
		stamp.name = "StampRing"
		stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stamp.show_behind_parent = true
		label.add_child(stamp)
	if stamp != null:
		stamp.visible = is_new


## Papierzettel hinter dem Karteninhalt (zeichnet über die Innenränder hinaus).
class PaperBack:
	extends Control

	const GRID := 24.0
	const GRID_COLOR := Color(0.47, 0.62, 0.80, 0.22)
	const MARGIN_LINE := Color(0.86, 0.36, 0.36, 0.42)

	var tape_color := Color("#F6C945")
	var seed_value := 1
	var corner_tapes := true

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		# Der Zettel füllt die ganze Karte, also auch ihre Innenabstände.
		var pad := GameCard.PAD
		var card := get_parent() as Control
		if card != null:
			var box := card.get_theme_stylebox("panel")
			if box != null:
				pad = Vector4(box.content_margin_left, box.content_margin_top, box.content_margin_right, box.content_margin_bottom)
		var rect := Rect2(Vector2(-pad.x, -pad.y), size + Vector2(pad.x + pad.z, pad.y + pad.w))
		if rect.size.x < 40.0 or rect.size.y < 40.0:
			return
		var outline := PaperDraw.torn_rect(rect, seed_value, 1.3)
		var shadow := PackedVector2Array()
		for point in outline:
			shadow.append(point + Vector2(4, 7))
		draw_colored_polygon(shadow, Color(0.12, 0.08, 0.03, 0.26))
		draw_colored_polygon(outline, GameCard.PAPER)
		# Karoraster wie im Schulheft.
		var x := rect.position.x + GRID * 0.5
		while x < rect.end.x - 4.0:
			draw_line(Vector2(x, rect.position.y + 4.0), Vector2(x, rect.end.y - 4.0), GRID_COLOR, 1.0)
			x += GRID
		var y := rect.position.y + GRID * 0.5
		while y < rect.end.y - 4.0:
			draw_line(Vector2(rect.position.x + 4.0, y), Vector2(rect.end.x - 4.0, y), GRID_COLOR, 1.0)
			y += GRID
		# Roter Heftrand links.
		var margin_x := rect.position.x + 24.0
		draw_line(Vector2(margin_x, rect.position.y + 3.0), Vector2(margin_x, rect.end.y - 3.0), MARGIN_LINE, 2.0)
		PaperDraw.marker(self, PaperDraw.wobble_rect(rect, seed_value + 5, 1.2, 12.0), Color(GameCard.PRINT, 0.6), 2.2)
		# Zwei Klebestreifen halten den Zettel fest.
		if not corner_tapes:
			return
		_tape(rect.position + Vector2(18.0, 4.0), -0.62, 0)
		_tape(Vector2(rect.end.x - 18.0, rect.position.y + 4.0), 0.62, 1)

	func _tape(at: Vector2, angle: float, index: int) -> void:
		var tape_size := Vector2(96, 26)
		draw_set_transform(at, angle, Vector2.ONE)
		var polygon := PaperDraw.tape_polygon(tape_size, seed_value * 3 + index)
		var shifted := PackedVector2Array()
		for point in polygon:
			shifted.append(point - tape_size * 0.5)
		draw_colored_polygon(shifted, Color(tape_color, 0.6))
		var stripe := Color(1, 1, 1, 0.25)
		var sx := -tape_size.x * 0.5 + 6.0
		while sx < tape_size.x * 0.5 - 10.0:
			draw_line(Vector2(sx, tape_size.y * 0.5 - 2.0), Vector2(sx + 10.0, -tape_size.y * 0.5 + 2.0), stripe, 3.0, true)
			sx += 15.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Doppelring um den Bestwert-Stempel.
class StampRing:
	extends Control

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		get_parent().resized.connect(queue_redraw)

	func _draw() -> void:
		var label := get_parent() as Label
		if label == null:
			return
		var font := label.get_theme_font("font")
		var font_size := label.get_theme_font_size("font_size")
		var text_w := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var rect := Rect2(Vector2((size.x - text_w) * 0.5 - 16.0, -2.0), Vector2(text_w + 32.0, size.y + 4.0))
		var ink := Color(GameCard.STAMP_RED, 0.7)
		PaperDraw.marker(self, PaperDraw.wobble_rect(rect, 61, 1.0, 10.0), ink, 2.4)
		PaperDraw.marker(self, PaperDraw.wobble_rect(rect.grow(-4.0), 62, 0.8, 8.0), Color(ink, 0.45), 1.2)
