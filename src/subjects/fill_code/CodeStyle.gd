class_name CodeStyle
extends RefCounted

## Heft-Look für FillCode: Zettel, Papierknöpfe, Klebeband und Filzstift-
## Farben. Passt zum Rechenpapier im Hintergrund (`HubDecor`, 16 px) und zum
## Code-Führerschein („Eisenbahn auf Rechenpapier“).

const INK := Color("#3B3226")
const PRINT := Color("#7A6446")
const PAPER := Color("#FFFCF2")
const PAPER_DIM := Color("#F4EEDD")
const NOTE := Color("#FFF4BD")
const BUTTON_PAPER := Color("#FFF8E7")
const BUTTON_KRAFT := Color("#EFE4CC")
const BUTTON_OFF := Color("#E2D9C8")
const BUTTON_YELLOW := Color("#FFD94A")
const GO_GREEN := Color("#3F8F4E")
const STOP_RED := Color("#C9534B")
const TAPE_TEAL := Color("#7FC8C0")
const TAPE_YELLOW := Color("#F6C945")
const TAPE_PINK := Color("#F2A7B8")
const TAPE_BLUE := Color("#9CC3EA")
const SHADOW := Color(0.2, 0.13, 0.05, 0.24)


## Zettel aus Papier: cremefarben, dünner Filzstift-Rand, flacher Schatten.
static func paper(radius: int = 10, margin_x: int = 12, margin_y: int = 8, tint: Color = PAPER) -> StyleBoxFlat:
	var card := FillTheme.rounded_style(_paper_tint(tint), mini(radius, 12), margin_x, margin_y)
	card.border_color = Color(PRINT, 0.55)
	card.set_border_width_all(2)
	card.shadow_color = SHADOW
	card.shadow_size = 3
	card.shadow_offset = Vector2(2, 4)
	card.anti_aliasing = true
	return card


## Gelber Notizzettel (Aufgabe, Tipps).
static func note(margin_x: int = 18, margin_y: int = 10) -> StyleBoxFlat:
	var style := paper(4, margin_x, margin_y, NOTE)
	style.border_color = Color(PRINT, 0.35)
	style.set_border_width_all(1)
	return style


## Knopf aus Tonpapier. Farben der alten Knöpfe werden auf Papierfarben
## übertragen (weiß → Papier, grau → Packpapier, grün → Filzstift-Grün …).
static func button(target: Button, base: Color, text_color: Color = INK, radius: int = 16) -> void:
	var color := paper_color(base)
	var r := mini(radius, 16)
	var normal := FillTheme.rounded_style(color, r, 16, 10)
	normal.border_color = Color(PRINT, 0.75)
	normal.set_border_width_all(2)
	normal.shadow_color = SHADOW
	normal.shadow_size = 3
	normal.shadow_offset = Vector2(2, 4)
	normal.anti_aliasing = true
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = color.lightened(0.10)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = color.darkened(0.08)
	pressed.shadow_offset = Vector2(1, 1)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = BUTTON_OFF
	disabled.border_color = Color(PRINT, 0.35)
	disabled.shadow_size = 0
	var focus := FillTheme.focus_style(r)
	focus.border_color = INK
	target.add_theme_stylebox_override("normal", normal)
	target.add_theme_stylebox_override("hover", hover)
	target.add_theme_stylebox_override("pressed", pressed)
	target.add_theme_stylebox_override("disabled", disabled)
	target.add_theme_stylebox_override("focus", focus)
	for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		target.add_theme_color_override(key, text_color)
	target.add_theme_color_override("font_disabled_color", Color(PRINT, 0.8))


static func paper_color(base: Color) -> Color:
	if base.is_equal_approx(FillTheme.WHITE) or base.is_equal_approx(FillTheme.PAPER):
		return BUTTON_PAPER
	if base.is_equal_approx(FillTheme.NEUTRAL_BG) or base.is_equal_approx(Color("#E4E9EC")):
		return BUTTON_KRAFT
	if base.is_equal_approx(FillTheme.SUCCESS):
		return GO_GREEN
	if base.is_equal_approx(FillTheme.ERROR):
		return STOP_RED
	if base.is_equal_approx(FillTheme.YELLOW):
		return BUTTON_YELLOW
	return base


static func _paper_tint(tint: Color) -> Color:
	if tint.is_equal_approx(Color("#FFFBEF")) or tint.is_equal_approx(FillTheme.WHITE):
		return PAPER
	if tint.is_equal_approx(Color("#F6F1E2")):
		return PAPER_DIM
	return tint


## Klebt zwei (oder einen) Klebestreifen an die oberen Ecken einer Karte.
static func tape(panel: Control, color: Color = TAPE_TEAL, seed_value: int = 1, single: bool = false) -> void:
	if panel == null or panel.has_node("TapeDeco"):
		return
	var deco := Tapes.new()
	deco.name = "TapeDeco"
	deco.color = color
	deco.seed_value = seed_value
	deco.single = single
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco.z_index = 1
	panel.add_child(deco)


## Klebestreifen über den oberen Ecken; zeichnet über die Innenränder hinaus.
class Tapes:
	extends Control

	var color := TAPE_TEAL
	var seed_value := 1
	var single := false

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		var pad := Vector2.ZERO
		var panel := get_parent() as Control
		if panel != null:
			var box := panel.get_theme_stylebox("panel")
			if box != null:
				pad = Vector2(box.content_margin_left, box.content_margin_top)
		var top_left := -pad
		var width := size.x + pad.x * 2.0
		if single:
			_strip(top_left + Vector2(width * 0.5, 0.0), -0.05 + 0.06 * float(seed_value % 3), 0)
			return
		_strip(top_left + Vector2(18.0, 6.0), -0.62, 0)
		_strip(top_left + Vector2(width - 18.0, 6.0), 0.62, 1)

	func _strip(at: Vector2, angle: float, index: int) -> void:
		var tape_size := Vector2(60, 19)
		draw_set_transform(at, angle, Vector2.ONE)
		var polygon := PaperDraw.tape_polygon(tape_size, seed_value * 3 + index)
		var shifted := PackedVector2Array()
		for point in polygon:
			shifted.append(point - tape_size * 0.5)
		draw_colored_polygon(shifted, Color(color, 0.62))
		var sx := -tape_size.x * 0.5 + 6.0
		while sx < tape_size.x * 0.5 - 10.0:
			draw_line(Vector2(sx, tape_size.y * 0.5 - 2.0), Vector2(sx + 9.0, -tape_size.y * 0.5 + 2.0), Color(1, 1, 1, 0.25), 3.0, true)
			sx += 14.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
