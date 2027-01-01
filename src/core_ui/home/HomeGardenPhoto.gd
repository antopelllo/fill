@tool
class_name HomeGardenPhoto
extends Control

## Die handgezeichnete Gartenzeichnung als eingeklebtes Foto: weißer Rand
## (unten breiter, mit Bildunterschrift), Schatten, zwei Klebestreifen und
## eine leichte Schräglage. Das Bild wird mittig zugeschnitten, damit es
## das Foto ganz füllt.

@export var texture: Texture2D:
	set(value):
		texture = value
		queue_redraw()
@export var tilt_degrees := -1.2:
	set(value):
		tilt_degrees = value
		queue_redraw()
@export var border := 12.0:
	set(value):
		border = value
		queue_redraw()
@export var bottom_border := 40.0:
	set(value):
		bottom_border = value
		queue_redraw()
@export var caption := "Fills Garten":
	set(value):
		caption = value
		queue_redraw()
@export var tape_color := Color("#7FC8C0"):
	set(value):
		tape_color = value
		queue_redraw()
## Weicher Papierschleier über der Zeichnung (0 = aus), damit sie ruhiger wirkt.
@export_range(0.0, 0.5, 0.01) var veil := 0.0:
	set(value):
		veil = value
		queue_redraw()

const INK := Color("#3B3226")
const PRINT := Color("#7A6446")
const PHOTO_PAPER := Color("#FFFEF9")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


## Rechteck, in dem die Zeichnung liegt (ohne Rand), in lokalen Koordinaten.
func image_rect() -> Rect2:
	return Rect2(Vector2(border, border), Vector2(size.x - border * 2.0, size.y - border - bottom_border))


func _draw() -> void:
	var center := size * 0.5
	draw_set_transform(center, deg_to_rad(tilt_degrees), Vector2.ONE)
	var frame := Rect2(-center, size)
	draw_rect(Rect2(frame.position + Vector2(5, 7), frame.size), Color(0.18, 0.12, 0.05, 0.22))
	draw_rect(frame, PHOTO_PAPER)
	var inner := image_rect()
	inner.position -= center
	if texture != null:
		var tex_size := texture.get_size()
		var target_ratio := inner.size.x / maxf(1.0, inner.size.y)
		var region := Rect2(Vector2.ZERO, tex_size)
		if tex_size.x / tex_size.y > target_ratio:
			region.size.x = tex_size.y * target_ratio
			region.position.x = (tex_size.x - region.size.x) * 0.5
		else:
			region.size.y = tex_size.x / target_ratio
			region.position.y = (tex_size.y - region.size.y) * 0.5
		draw_texture_rect_region(texture, inner, region)
	else:
		draw_rect(inner, Color("#DCEFC4"))
	if veil > 0.0:
		draw_rect(inner, Color(1.0, 0.99, 0.95, veil))
	draw_rect(inner, Color(0.2, 0.15, 0.08, 0.25), false, 1.2)
	PaperDraw.marker(self, PaperDraw.wobble_rect(frame, 71, 0.8, 3.0), Color(PRINT, 0.35), 1.4)
	if not caption.is_empty():
		var font := FillTheme.bold_font()
		var font_size := 18
		var text_size := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var base := Vector2(-text_size.x * 0.5, frame.end.y - (bottom_border - font_size) * 0.5 - 4.0)
		draw_string(font, base, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(INK, 0.72))
	_tape(frame.position + Vector2(26, 2), -0.6, 0)
	_tape(Vector2(frame.end.x - 26, frame.position.y + 2), 0.6, 1)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _tape(at: Vector2, angle: float, index: int) -> void:
	var tape_size := Vector2(96, 28)
	var base := Transform2D(deg_to_rad(tilt_degrees), size * 0.5)
	draw_set_transform_matrix(base * Transform2D(angle, at))
	var polygon := PaperDraw.tape_polygon(tape_size, 40 + index)
	var shifted := PackedVector2Array()
	for point in polygon:
		shifted.append(point - tape_size * 0.5)
	draw_colored_polygon(shifted, Color(tape_color, 0.62))
	var sx := -tape_size.x * 0.5 + 6.0
	while sx < tape_size.x * 0.5 - 10.0:
		draw_line(Vector2(sx, tape_size.y * 0.5 - 2.0), Vector2(sx + 10.0, -tape_size.y * 0.5 + 2.0), Color(1, 1, 1, 0.25), 3.0, true)
		sx += 15.0
	draw_set_transform(size * 0.5, deg_to_rad(tilt_degrees), Vector2.ONE)
