class_name HeartArt
extends Control

## Handgezeichnete Herzen des Projektauftraggebers für die Lebensanzeige:
## gefüllt = volles Leben, Umriss = verlorenes Leben.

const FULL_TEXTURE := preload("res://assets/ui/minigames/sprites/heart_full.png")
const EMPTY_TEXTURE := preload("res://assets/ui/minigames/sprites/heart_empty.png")

var filled := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	custom_minimum_size = Vector2(22, 20)
	queue_redraw()


func _draw() -> void:
	var texture := FULL_TEXTURE if filled else EMPTY_TEXTURE
	draw_texture_rect(texture, Rect2(Vector2.ZERO, size), false)
