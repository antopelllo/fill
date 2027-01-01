class_name CodeBlock
extends Button

## Ein Befehls-Block mit gezeichnetem Symbol (ohne Bilddateien).
##
## Derselbe Block wird in der Palette, im Programm und als Ablage-Feld benutzt,
## damit Kinder ihn überall wiedererkennen. Farben nach Art:
## Bewegung = blau, Drehen = lila, Schleife = orange, Spezialsteine = gelb/eis,
## Unterprogramm = grün.
##
## Varianten: "palette" (groß, mit Beschriftung), "chip" (im Programm, nur
## Symbol), "slot" (leeres Feld), "header" (Kopf eines Wiederhole-Blocks),
## "done" (Haken, beendet die Schleife), "cond" und "branch" (Bedingung und
## „dann“/„sonst“-Feld eines Wenn-Blocks).

signal dropped(payload: Dictionary, target: Dictionary)

const PALETTE_SIZE := Vector2(112, 108)
const CHIP_SIZE := Vector2(72, 72)
const HEADER_SIZE := Vector2(96, 52)
const DONE_SIZE := Vector2(72, 72)
const MIN_FONT := 16

const KIND_COLORS := {
	"forward": {"bg": Color("#D8F0FF"), "ink": Color("#1769E0")},
	"go": {"bg": Color("#D8F0FF"), "ink": Color("#1769E0")},
	"left": {"bg": Color("#E9DDFB"), "ink": Color("#6B2FBF")},
	"right": {"bg": Color("#E9DDFB"), "ink": Color("#6B2FBF")},
	"repeat": {"bg": Color("#FFE0B3"), "ink": Color("#B85C00")},
	"until_goal": {"bg": Color("#FFE0B3"), "ink": Color("#B85C00")},
	"if": {"bg": Color("#FFD9EC"), "ink": Color("#A3235F")},
	"cond": {"bg": Color("#FFD9EC"), "ink": Color("#A3235F")},
	"branch": {"bg": Color("#FFF0F7"), "ink": Color("#A3235F")},
	"place_jump": {"bg": Color("#FFF1A8"), "ink": Color("#7A5200")},
	"place_ice": {"bg": Color("#D6F2FF"), "ink": Color("#1B7FA8")},
	"call": {"bg": Color("#D3F2D6"), "ink": Color("#26703F")},
	"wait": {"bg": Color("#DCE6F2"), "ink": Color("#3E5C7E")},
	"done": {"bg": Color("#D3F2D6"), "ink": Color("#26703F")},
}
const COND_LABELS := {"path_ahead": "Weg", "bush_ahead": "Busch", "water_ahead": "Wasser", "lemon_ahead": "Zitrone"}
const COND_SPOKEN := {
	"path_ahead": "der Weg vor mir frei ist",
	"bush_ahead": "vor mir ein Busch ist",
	"water_ahead": "vor mir Wasser ist",
	"lemon_ahead": "vor mir eine Zitrone liegt",
}
const COND_ORDER := ["path_ahead", "bush_ahead", "water_ahead", "lemon_ahead"]
const DIR_ROTATION := {"east": PI * 0.5, "south": PI, "west": -PI * 0.5, "north": 0.0}
const DIR_NAMES := {"east": "Rechts", "south": "Runter", "west": "Links", "north": "Hoch"}

static var _style_cache: Dictionary = {}

var command: Dictionary = {}
var variant := "chip"
var block_state := "normal"
var badge_text := ""
var caption := ""
var drag_enabled := false
var drop_enabled := false
var drop_target: Dictionary = {}
var source_path: Array = []
var _pulse := 0.0


static func label_for(cmd: Dictionary) -> String:
	match str(cmd.get("kind", "")):
		"forward":
			return "Vorwärts"
		"left":
			return "Links"
		"right":
			return "Rechts"
		"go":
			return str(DIR_NAMES.get(str(cmd.get("dir", "east")), "Weiter"))
		"repeat":
			return "Wiederhole"
		"until_goal":
			return "Bis Ziel"
		"if":
			return "Wenn"
		"place_jump":
			return "Sprungstein"
		"place_ice":
			return "Eisstein"
		"call":
			return "Zauber"
		"wait":
			return "Warten"
	return ""


static func spoken_for(cmd: Dictionary) -> String:
	var kind := str(cmd.get("kind", ""))
	if kind == "repeat":
		return "Wiederhole %d mal" % int(cmd.get("times", 2))
	if kind == "until_goal":
		return "Wiederhole, bis Fill am Ziel ist"
	if kind == "if":
		return "Wenn %s" % str(COND_SPOKEN.get(str(cmd.get("cond", "")), ""))
	if kind == "cond":
		return "Bedingung: wenn %s. Tippen wechselt sie." % str(COND_SPOKEN.get(str(cmd.get("cond", "")), ""))
	if kind == "branch":
		var inner: Variant = cmd.get("cmd", {})
		var inner_text := spoken_for(inner as Dictionary) if inner is Dictionary and not (inner as Dictionary).is_empty() else "nichts"
		return "%s: %s. Tippen wechselt den Befehl." % ["Dann" if str(cmd.get("branch", "then")) == "then" else "Sonst", inner_text]
	if kind == "go":
		return "Geh nach %s" % str(DIR_NAMES.get(str(cmd.get("dir", "east")), "")).to_lower()
	if kind == "forward":
		return "Vorwärts"
	if kind == "left":
		return "Nach links drehen"
	if kind == "right":
		return "Nach rechts drehen"
	if kind == "place_jump":
		return "Sprungstein legen"
	if kind == "place_ice":
		return "Eisstein legen"
	if kind == "call":
		return "Zauberspruch"
	if kind == "wait":
		return "Warten: Fill bleibt stehen, der Fuchs zieht weiter"
	return label_for(cmd)


static func make(cmd: Dictionary, block_variant: String = "chip") -> CodeBlock:
	var block := CodeBlock.new()
	block.setup(cmd, block_variant)
	return block


func setup(cmd: Dictionary, block_variant: String) -> void:
	command = cmd.duplicate(true)
	variant = block_variant
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	text = ""
	flat = true
	clip_text = false
	for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	custom_minimum_size = _size_for_variant()
	size = custom_minimum_size
	var spoken := spoken_for(cmd) if variant != "slot" else "Freies Feld"
	tooltip_text = spoken
	if "accessibility_name" in self:
		set("accessibility_name", spoken)
	queue_redraw()


func _size_for_variant() -> Vector2:
	match variant:
		"palette":
			return PALETTE_SIZE
		"header":
			return HEADER_SIZE
		"done":
			return DONE_SIZE
		_:
			return CHIP_SIZE


func set_block_state(state: String) -> void:
	if block_state == state:
		return
	block_state = state
	queue_redraw()


func set_badge(value: String) -> void:
	badge_text = value
	queue_redraw()


func set_times(times: int) -> void:
	command["times"] = times
	tooltip_text = spoken_for(command)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER or what == NOTIFICATION_MOUSE_EXIT \
			or what == NOTIFICATION_FOCUS_ENTER or what == NOTIFICATION_FOCUS_EXIT \
			or what == NOTIFICATION_RESIZED:
		queue_redraw()


# ------------------------------------------------------------ Zeichnen

func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if rect.size.x < 4.0 or rect.size.y < 4.0:
		return
	var kind := str(command.get("kind", ""))
	var colors: Dictionary = KIND_COLORS.get(kind, KIND_COLORS["forward"])
	var ink: Color = colors["ink"]
	var bg: Color = colors["bg"]
	var radius := 12
	if variant == "slot":
		_draw_slot(rect)
		return
	if variant == "cond" or variant == "branch":
		_draw_if_part(rect, kind)
		return
	var border := ink
	var border_width := 3
	var alpha := 1.0
	if disabled:
		alpha = 0.45
	match block_state:
		"active":
			bg = bg.lightened(0.25)
			border = Color("#F2A900")
			border_width = 6
		"done":
			alpha = 0.62
		"error":
			bg = Color("#FFD9D6")
			border = FillTheme.ERROR
			border_width = 6
		"selected":
			border = FillTheme.TEAL_DEEP
			border_width = 6
		"hint":
			bg = bg.lightened(0.3)
			border = Color("#F28C00")
			border_width = 7
		"used":
			alpha = 0.35
	var hovered := is_hovered() and not disabled
	if hovered and block_state == "normal":
		bg = bg.lightened(0.12)
	if get_draw_mode() == DRAW_PRESSED and not disabled:
		bg = bg.darkened(0.08)
	# Ausgeschnittenes Papierkärtchen: Buntpapier, Filzstift-Rand, Schatten.
	var felt := block_state == "normal" or block_state == "done" or block_state == "used"
	var style := _style(bg, border, 0 if felt else border_width, radius)
	var lift := 4.0 if variant == "palette" or variant == "header" else 3.0
	if get_draw_mode() == DRAW_PRESSED and not disabled:
		lift = 1.0
	draw_style_box(_style(Color(0.2, 0.13, 0.05, 0.22 * alpha), Color(0, 0, 0, 0), 0, radius), Rect2(Vector2(2, lift), rect.size))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_style_box(style, rect)
	if felt:
		PaperDraw.marker(self, PaperDraw.wobble_rect(rect.grow(-1.5), _felt_seed(kind), 0.9, float(radius)), ink, 2.6)
	var icon_rect := rect.grow(-10.0)
	var font := FillTheme.bold_font()
	if variant == "palette":
		icon_rect = Rect2(rect.position + Vector2(10, 8), Vector2(rect.size.x - 20, rect.size.y - 8 - 28))
		var label := caption if not caption.is_empty() else label_for(command)
		var packed_body: Array = command.get("body", []) if kind == "repeat" else []
		if caption.is_empty() and packed_body.size() == 1:
			label = label_for(packed_body[0])
		draw_string(font, Vector2(0, rect.size.y - 10), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, MIN_FONT, ink)
	elif variant == "header":
		icon_rect = Rect2(rect.position + Vector2(8, 8), Vector2(rect.size.y - 16, rect.size.y - 16))
		var times_text := "×%d" % int(command.get("times", 2)) if kind == "repeat" else "Ziel"
		draw_string(font, Vector2(rect.size.y - 2, rect.size.y * 0.5 + 9.0), times_text, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - rect.size.y, 26 if kind == "repeat" else 22, ink)
	if variant == "done":
		_draw_check(icon_rect, ink)
	else:
		_draw_icon(kind, icon_rect, ink, str(command.get("dir", "")))
	if block_state == "done":
		_draw_done_mark(rect)
	var shown_badge := badge_text
	if shown_badge.is_empty() and kind == "repeat" and variant != "header" \
			and not (command.get("body", []) as Array).is_empty():
		shown_badge = "×%d" % int(command.get("times", 2))
	if not shown_badge.is_empty():
		_draw_badge(rect, shown_badge, ink)
	if has_focus():
		draw_style_box(FillTheme.focus_style(radius), rect.grow(3.0))
	if alpha < 1.0:
		# Abdunkeln über einen halbtransparenten Weißfilm statt modulate,
		# damit Rahmen und Symbol gemeinsam ausbleichen.
		draw_style_box(_style(Color(1, 1, 1, 1.0 - alpha), Color(0, 0, 0, 0), 0, radius), rect)


func _felt_seed(kind: String) -> int:
	return kind.hash() % 997 + int(size.x) + (7 if variant == "palette" else 0)


func _style(bg: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var key := "%s|%s|%d|%d" % [bg.to_html(true), border.to_html(true), border_width, radius]
	if _style_cache.has(key):
		return _style_cache[key]
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	_style_cache[key] = style
	return style


func _draw_slot(rect: Rect2) -> void:
	var cursor := block_state == "cursor"
	var color := Color("#F2A900") if cursor else Color("#B4A58A")
	if cursor:
		draw_style_box(_style(Color(1.0, 0.95, 0.7, 0.55), Color(0, 0, 0, 0), 0, 16), rect)
	_draw_dashed_rect(rect.grow(-3.0), color, 3.0 if cursor else 2.0)
	if cursor:
		var center := rect.get_center()
		draw_line(center + Vector2(-9, 0), center + Vector2(9, 0), color, 4.0, true)
		draw_line(center + Vector2(0, -9), center + Vector2(0, 9), color, 4.0, true)
	if has_focus():
		draw_style_box(FillTheme.focus_style(16), rect.grow(2.0))


func _draw_dashed_rect(rect: Rect2, color: Color, width: float) -> void:
	var radius := 14.0
	var left := rect.position.x
	var right := rect.end.x
	var top := rect.position.y
	var bottom := rect.end.y
	_dashed_line(Vector2(left + radius, top), Vector2(right - radius, top), color, width)
	_dashed_line(Vector2(left + radius, bottom), Vector2(right - radius, bottom), color, width)
	_dashed_line(Vector2(left, top + radius), Vector2(left, bottom - radius), color, width)
	_dashed_line(Vector2(right, top + radius), Vector2(right, bottom - radius), color, width)
	draw_arc(Vector2(left + radius, top + radius), radius, PI, PI * 1.5, 8, color, width, true)
	draw_arc(Vector2(right - radius, top + radius), radius, PI * 1.5, PI * 2.0, 8, color, width, true)
	draw_arc(Vector2(right - radius, bottom - radius), radius, 0.0, PI * 0.5, 8, color, width, true)
	draw_arc(Vector2(left + radius, bottom - radius), radius, PI * 0.5, PI, 8, color, width, true)


func _dashed_line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	var length := from.distance_to(to)
	if length < 1.0:
		return
	var direction := (to - from) / length
	var dash := 9.0
	var gap := 6.0
	var cursor := 0.0
	while cursor < length:
		var end := minf(cursor + dash, length)
		draw_line(from + direction * cursor, from + direction * end, color, width, true)
		cursor += dash + gap


func _draw_badge(rect: Rect2, value: String, ink: Color) -> void:
	var font := FillTheme.bold_font()
	var badge_size := Vector2(maxf(34.0, 12.0 * value.length() + 14.0), 26)
	var badge_rect := Rect2(Vector2(rect.end.x - badge_size.x + 6.0, rect.position.y - 6.0), badge_size)
	draw_style_box(_style(Color.WHITE, ink, 2, 13), badge_rect)
	draw_string(font, Vector2(badge_rect.position.x, badge_rect.position.y + 20.0), value, HORIZONTAL_ALIGNMENT_CENTER, badge_size.x, MIN_FONT, ink)


func _draw_done_mark(rect: Rect2) -> void:
	var center := rect.end - Vector2(14, 14)
	draw_circle(center, 10.0, FillTheme.SUCCESS)
	draw_polyline(PackedVector2Array([center + Vector2(-5, 0), center + Vector2(-1.5, 4), center + Vector2(5, -4)]), Color.WHITE, 2.5, true)


func _draw_check(rect: Rect2, color: Color) -> void:
	var c := rect.get_center()
	var s := minf(rect.size.x, rect.size.y) * 0.5
	draw_polyline(PackedVector2Array([c + Vector2(-0.6, 0.0) * s, c + Vector2(-0.2, 0.45) * s, c + Vector2(0.6, -0.45) * s]), color, maxf(4.0, s * 0.28), true)


func _draw_icon(kind: String, rect: Rect2, color: Color, dir: String) -> void:
	var center := rect.get_center()
	var s := minf(rect.size.x, rect.size.y)
	if kind == "repeat" and variant != "header":
		# Ein gepackter Block zeigt den Befehl darin; sein Zähler steht im Abzeichen.
		var body: Array = command.get("body", [])
		if body.size() == 1:
			var inner: Dictionary = body[0]
			kind = str(inner.get("kind", "forward"))
			dir = str(inner.get("dir", ""))
	match kind:
		"forward":
			_draw_arrow_up(center, s, color)
		"go":
			draw_set_transform(center, float(DIR_ROTATION.get(dir, 0.0)), Vector2.ONE)
			_draw_arrow_up(Vector2.ZERO, s, color)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"right":
			_draw_turn_arrow(center, s, color, false)
		"left":
			_draw_turn_arrow(center, s, color, true)
		"repeat":
			_draw_repeat(center, s, color)
		"until_goal":
			_draw_until_goal(center, s, color)
		"if":
			_draw_diamond(center, s, color)
		"place_jump":
			_draw_jump(center, s, color)
		"place_ice":
			_draw_snowflake(center, s, color)
		"call":
			_draw_star(center, s * 0.5, color)
		"wait":
			_draw_hourglass(center, s, color)


func _draw_arrow_up(center: Vector2, s: float, color: Color) -> void:
	var head := PackedVector2Array([
		center + Vector2(0, -0.48) * s,
		center + Vector2(-0.30, -0.10) * s,
		center + Vector2(0.30, -0.10) * s
	])
	draw_colored_polygon(head, color)
	draw_rect(Rect2(center + Vector2(-0.11, -0.12) * s, Vector2(0.22, 0.56) * s), color)


func _draw_turn_arrow(center: Vector2, s: float, color: Color, mirrored: bool) -> void:
	if mirrored:
		draw_set_transform(Vector2(center.x * 2.0, 0.0), 0.0, Vector2(-1, 1))
	var arc_center := center + Vector2(0, 0.10) * s
	var radius := 0.30 * s
	var width := maxf(4.0, s * 0.13)
	_arc_arrow(arc_center, radius, PI * 1.02, PI * 1.93, s, color, width)
	draw_line(arc_center + Vector2(-radius, 0.0), arc_center + Vector2(-radius, 0.26 * s), color, width, true)
	if mirrored:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_repeat(center: Vector2, s: float, color: Color) -> void:
	var radius := 0.27 * s
	var width := maxf(4.0, s * 0.12)
	_arc_arrow(center, radius, PI * 0.15, PI * 0.95, s * 0.8, color, width)
	_arc_arrow(center, radius, PI * 1.15, PI * 1.95, s * 0.8, color, width)


func _draw_until_goal(center: Vector2, s: float, color: Color) -> void:
	_draw_repeat(center, s * 1.05, color)
	# Fähnchen in der Mitte: das Ziel.
	var pole_top := center + Vector2(-0.05, -0.20) * s
	var pole_bottom := center + Vector2(-0.05, 0.20) * s
	draw_line(pole_top, pole_bottom, color, maxf(3.0, s * 0.07), true)
	draw_colored_polygon(PackedVector2Array([pole_top, pole_top + Vector2(0.24, 0.07) * s, pole_top + Vector2(0, 0.15) * s]), color)


func _draw_diamond(center: Vector2, s: float, color: Color) -> void:
	var r := 0.40 * s
	var points := PackedVector2Array([center + Vector2(0, -r), center + Vector2(r, 0), center + Vector2(0, r), center + Vector2(-r, 0)])
	draw_colored_polygon(points, color.lightened(0.55))
	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, color, maxf(3.0, s * 0.08), true)
	draw_string(FillTheme.bold_font(), center + Vector2(-0.12, 0.13) * s, "?", HORIZONTAL_ALIGNMENT_CENTER, 0.24 * s, int(0.4 * s), color)


## Bedingungs-Feld und „dann“/„sonst“-Feld eines Wenn-Blocks.
func _draw_if_part(rect: Rect2, kind: String) -> void:
	var ink := Color("#A3235F")
	var bg := Color("#FFD9EC") if kind == "cond" else Color("#FFF0F7")
	if block_state == "active":
		bg = bg.lightened(0.25)
	elif block_state == "error":
		bg = Color("#FFD9D6")
	var border := ink
	var border_width := 3
	if block_state == "active":
		border = Color("#F2A900")
		border_width = 6
	elif block_state == "error":
		border = FillTheme.ERROR
		border_width = 6
	elif block_state == "selected" or block_state == "hint":
		border = FillTheme.TEAL_DEEP if block_state == "selected" else Color("#F28C00")
		border_width = 6
	if get_draw_mode() == DRAW_PRESSED and not disabled:
		bg = bg.darkened(0.08)
	elif is_hovered() and not disabled:
		bg = bg.lightened(0.1)
	draw_style_box(_style(bg, border, border_width, 14), rect)
	var font := FillTheme.bold_font()
	if kind == "cond":
		var cond := str(command.get("cond", "path_ahead"))
		var icon_rect := Rect2(rect.position + Vector2(8, 4), Vector2(rect.size.x - 16, rect.size.y - 28))
		_draw_cond_icon(cond, icon_rect.get_center(), minf(icon_rect.size.x, icon_rect.size.y))
		draw_string(font, Vector2(0, rect.size.y - 8), str(COND_LABELS.get(cond, "")), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, MIN_FONT, ink)
	else:
		var caption_text := "dann" if str(command.get("branch", "then")) == "then" else "sonst"
		draw_string(font, Vector2(0, 19), caption_text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, MIN_FONT, ink)
		var inner: Variant = command.get("cmd", {})
		var area := Rect2(rect.position + Vector2(12, 24), Vector2(rect.size.x - 24, rect.size.y - 30))
		if inner is Dictionary and not (inner as Dictionary).is_empty():
			var inner_data := inner as Dictionary
			var saved := command
			command = inner_data
			_draw_icon(str(inner_data.get("kind", "forward")), area, ink, str(inner_data.get("dir", "")))
			command = saved
		else:
			_draw_dashed_rect(area, Color(ink.r, ink.g, ink.b, 0.55), 2.0)
	if has_focus():
		draw_style_box(FillTheme.focus_style(14), rect.grow(3.0))


func _draw_cond_icon(cond: String, center: Vector2, s: float) -> void:
	match cond:
		"path_ahead":
			for index in 3:
				draw_circle(center + Vector2(0, (1 - index) * 0.30) * s, 0.09 * s, Color("#8A6A3B"))
		"bush_ahead":
			var green := Color("#3F8F4A")
			draw_circle(center + Vector2(-0.18, 0.06) * s, 0.20 * s, green)
			draw_circle(center + Vector2(0.18, 0.06) * s, 0.20 * s, green.darkened(0.08))
			draw_circle(center + Vector2(0.0, -0.10) * s, 0.22 * s, green.lightened(0.1))
		"water_ahead":
			var blue := Color("#2C86D6")
			for row in 2:
				var points := PackedVector2Array()
				for step in 13:
					var t := float(step) / 12.0
					points.append(center + Vector2((t - 0.5) * 0.8, (row - 0.5) * 0.32 + sin(t * TAU) * 0.07) * s)
				draw_polyline(points, blue, maxf(3.0, s * 0.09), true)
		"lemon_ahead":
			var yellow := Color("#F2C200")
			draw_circle(center + Vector2(0, 0.02) * s, 0.30 * s, yellow)
			draw_circle(center + Vector2(0.28, -0.06) * s, 0.06 * s, yellow)
			draw_circle(center + Vector2(-0.28, 0.10) * s, 0.06 * s, yellow)
			draw_arc(center + Vector2(0, 0.02) * s, 0.30 * s, 0.0, TAU, 24, Color("#B88A00"), 2.0, true)


func _draw_hourglass(center: Vector2, s: float, color: Color) -> void:
	var half := 0.30 * s
	var top := PackedVector2Array([center + Vector2(-half, -0.40 * s), center + Vector2(half, -0.40 * s), center + Vector2(0, 0)])
	var bottom := PackedVector2Array([center + Vector2(-half, 0.40 * s), center + Vector2(half, 0.40 * s), center + Vector2(0, 0)])
	draw_colored_polygon(top, color.lightened(0.35))
	draw_colored_polygon(bottom, color)
	var width := maxf(3.0, s * 0.08)
	draw_line(center + Vector2(-half - 0.04 * s, -0.40 * s), center + Vector2(half + 0.04 * s, -0.40 * s), color, width, true)
	draw_line(center + Vector2(-half - 0.04 * s, 0.40 * s), center + Vector2(half + 0.04 * s, 0.40 * s), color, width, true)


func _draw_jump(center: Vector2, s: float, color: Color) -> void:
	var width := maxf(4.0, s * 0.12)
	var arc_center := center + Vector2(0, 0.16) * s
	_arc_arrow(arc_center, 0.32 * s, PI * 1.08, PI * 1.92, s, color, width)
	draw_rect(Rect2(center + Vector2(-0.38, 0.32) * s, Vector2(0.76, 0.11) * s), color)


## Zeichnet einen Kreisbogen von `from_angle` bis `to_angle` (im Uhrzeigersinn
## auf dem Bildschirm) mit einer Pfeilspitze am Ende.
func _arc_arrow(arc_center: Vector2, radius: float, from_angle: float, to_angle: float, s: float, color: Color, width: float) -> void:
	draw_arc(arc_center, radius, from_angle, to_angle, 28, color, width, true)
	var end_point := arc_center + Vector2(cos(to_angle), sin(to_angle)) * radius
	var tangent := Vector2(-sin(to_angle), cos(to_angle))
	var normal := Vector2(-tangent.y, tangent.x)
	var tip := end_point + tangent * 0.26 * s
	draw_colored_polygon(PackedVector2Array([tip, end_point + normal * 0.21 * s, end_point - normal * 0.21 * s]), color)


func _draw_snowflake(center: Vector2, s: float, color: Color) -> void:
	var width := maxf(3.5, s * 0.1)
	var radius := 0.40 * s
	for index in 3:
		var axis := Vector2.from_angle(PI / 3.0 * index + PI / 6.0)
		draw_line(center - axis * radius, center + axis * radius, color, width, true)
		for sign_value in [-1.0, 1.0]:
			var tip: Vector2 = center + axis * radius * sign_value
			for turn in [-0.65, 0.65]:
				var branch: Vector2 = (-axis * sign_value).rotated(turn) * 0.17 * s
				draw_line(tip, tip + branch, color, width * 0.75, true)


func _draw_star(center: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index in 10:
		var angle := -PI * 0.5 + PI / 5.0 * index
		var r := radius if index % 2 == 0 else radius * 0.45
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	draw_colored_polygon(points, color)


# ------------------------------------------------------------ Ziehen & Ablegen

## Daten, die beim Ziehen mitgegeben werden (leer, wenn der Block nicht ziehbar ist).
func build_drag_payload() -> Dictionary:
	if not drag_enabled or disabled or command.is_empty():
		return {}
	var payload := {"code_cmd": command.duplicate(true)}
	if not source_path.is_empty():
		payload["from_path"] = source_path.duplicate()
	return payload


func _get_drag_data(_at_position: Vector2) -> Variant:
	var payload := build_drag_payload()
	if payload.is_empty():
		return null
	var preview_block := CodeBlock.make(command, "chip")
	preview_block.modulate = Color(1, 1, 1, 0.88)
	preview_block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_block.position = -preview_block.custom_minimum_size * 0.5
	var holder := Control.new()
	holder.add_child(preview_block)
	set_drag_preview(holder)
	return payload


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not drop_enabled or disabled or not (data is Dictionary):
		return false
	var payload := data as Dictionary
	if not payload.has("code_cmd"):
		return false
	var cmd: Dictionary = payload["code_cmd"]
	if str(cmd.get("kind", "")) in ["repeat", "until_goal", "call"] and int(drop_target.get("container", -1)) >= 0:
		return false
	return true


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data is Dictionary:
		dropped.emit(data as Dictionary, drop_target.duplicate())
