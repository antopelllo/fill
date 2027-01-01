class_name FlightDecor
extends Control

## Himmel-Deko für Fill Flight: handgezeichneter Heißluftballon und ein paar
## Vögel. Bewusst ruhig, damit die Röhren und Fill die Hauptrolle behalten.

const BALLOON_TEXTURE := preload("res://assets/ui/minigames/sprites/balloon.png")
const BALLOON_SIZE := Vector2(84.0, 160.0)

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	_draw_balloon(Vector2(size.x * 0.86, size.y * 0.25 + sin(_time * 0.55) * 7.0))
	_draw_bird(Vector2(size.x * 0.24, size.y * 0.16 + sin(_time * 0.9) * 2.0), 0.8)
	_draw_bird(Vector2(size.x * 0.31, size.y * 0.21 + sin(_time * 0.7 + 1.0) * 2.0), 0.55)
	_draw_bird(Vector2(size.x * 0.68, size.y * 0.12 + sin(_time * 0.8 + 2.0) * 2.0), 0.45)


func _draw_balloon(center: Vector2) -> void:
	draw_texture_rect(
		BALLOON_TEXTURE,
		Rect2(center - BALLOON_SIZE * 0.5, BALLOON_SIZE),
		false
	)


func _draw_bird(center: Vector2, scale_value: float) -> void:
	var size_value := 16.0 * scale_value
	var color := Color(0.16, 0.38, 0.42, 0.48)
	# Die Flügelbögen sind um 180° gedreht um die Mitte gezeichnet, damit die
	# Vögel nicht auf dem Kopf stehen.
	draw_set_transform(center, PI, Vector2.ONE)
	draw_arc(Vector2(-size_value * 0.5, 0), size_value * 0.55, PI * 0.15, PI * 0.95, 12, color, 2.0, true)
	draw_arc(Vector2(size_value * 0.5, 0), size_value * 0.55, PI * 0.05, PI * 0.85, 12, color, 2.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
