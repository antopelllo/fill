@tool
class_name HomeNotebook
extends Control

## Aufgeschlagenes Heft im Hauptmenü: Falz mit Spiralbindung in der Mitte,
## ein leichter Schatten zur Bindung hin und je Seite ein roter Heftrand.
## Das Karopapier selbst kommt vom `Background` (HubDecor) und füllt jeden
## Bildschirm; dieses Control liegt auf der 1280×720-Bühne.

@export var fold_x := 640.0:
	set(value):
		fold_x = value
		queue_redraw()
@export var top := 104.0:
	set(value):
		top = value
		queue_redraw()
@export var bottom := 716.0:
	set(value):
		bottom = value
		queue_redraw()
@export var ring_gap := 36.0:
	set(value):
		ring_gap = value
		queue_redraw()
## So weit laufen Falz und Spirale über die Bühne hinaus (4:3, 16:10).
@export var overscan := 600.0:
	set(value):
		overscan = value
		queue_redraw()
@export var page_margin := 34.0:
	set(value):
		page_margin = value
		queue_redraw()

const MARGIN_LINE := Color(0.86, 0.36, 0.36, 0.40)
const RING := Color("#8C8F96")
const RING_LIGHT := Color("#D9DBDF")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	# Schatten zur Bindung hin (Seiten wölben sich leicht nach innen).
	for index in 10:
		var alpha := 0.05 * (1.0 - float(index) / 10.0)
		draw_rect(Rect2(fold_x - 3.0 - index * 3.0, top - overscan, 3.0, bottom - top + overscan * 2.0), Color(0.25, 0.18, 0.08, alpha))
		draw_rect(Rect2(fold_x + index * 3.0, top - overscan, 3.0, bottom - top + overscan * 2.0), Color(0.25, 0.18, 0.08, alpha))
	draw_line(Vector2(fold_x, top - overscan), Vector2(fold_x, bottom + overscan), Color(0.25, 0.18, 0.08, 0.22), 1.6)
	# Roter Heftrand je Seite.
	draw_line(Vector2(page_margin, top - overscan), Vector2(page_margin, bottom + overscan), MARGIN_LINE, 2.0)
	draw_line(Vector2(fold_x + page_margin, top - overscan), Vector2(fold_x + page_margin, bottom + overscan), MARGIN_LINE, 2.0)
	# Spiralbindung: Lochpaar und Drahtring.
	var y := top + ring_gap * 0.5 - ceilf(overscan / ring_gap) * ring_gap
	while y < bottom + overscan:
		for side in [-1.0, 1.0]:
			draw_circle(Vector2(fold_x + side * 12.0, y), 4.2, Color(0.30, 0.24, 0.16, 0.55))
		draw_arc(Vector2(fold_x, y - 1.0), 13.0, PI * 1.08, PI * 1.92, 14, Color(0.15, 0.12, 0.08, 0.25), 5.0, true)
		draw_arc(Vector2(fold_x, y - 2.0), 13.0, PI * 1.08, PI * 1.92, 14, RING, 3.6, true)
		draw_arc(Vector2(fold_x, y - 2.6), 12.6, PI * 1.25, PI * 1.6, 8, RING_LIGHT, 1.4, true)
		y += ring_gap
