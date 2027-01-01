class_name MedalArt
extends Control

## Kleine gezeichnete Medaille für das Ergebnis-Overlay.

var medal := "Gold"

const COLORS := {
	"Bronze": Color("#C87533"),
	"Silber": Color("#9FAEB4"),
	"Gold": Color("#F0B429"),
}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(70, 70)


func _draw() -> void:
	var color: Color = COLORS.get(medal, COLORS["Gold"])
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5

	# Ordensband
	var ribbon := PackedVector2Array([
		Vector2(center.x - radius * 0.42, radius * 0.06),
		Vector2(center.x - radius * 0.16, radius * 0.42),
		Vector2(center.x + radius * 0.16, radius * 0.42),
		Vector2(center.x + radius * 0.42, radius * 0.06),
		Vector2(center.x + radius * 0.20, radius * 0.32),
		Vector2(center.x - radius * 0.20, radius * 0.32),
	])
	draw_colored_polygon(ribbon, Color("#1769E0"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(center.x - radius * 0.42, radius * 0.06),
		Vector2(center.x - radius * 0.16, radius * 0.42),
		Vector2(center.x - radius * 0.02, radius * 0.42),
		Vector2(center.x - radius * 0.24, radius * 0.06),
	]), Color("#3CA6FF"))

	draw_circle(center + Vector2(0, radius * 0.04), radius * 0.50, Color(0.15, 0.10, 0.02, 0.18))
	draw_circle(center + Vector2(0, radius * 0.01), radius * 0.48, color)
	draw_arc(center + Vector2(0, radius * 0.01), radius * 0.48, 0.0, TAU, 48, color.darkened(0.28), 3.0, true)
	draw_arc(center + Vector2(0, radius * 0.01), radius * 0.37, 0.0, TAU, 40, Color(1, 1, 1, 0.35), 2.0, true)

	var star := PackedVector2Array()
	var star_center := center + Vector2(0, radius * 0.02)
	for index in 10:
		var angle := -PI * 0.5 + PI * float(index) / 5.0
		var star_radius := radius * 0.22 if index % 2 == 0 else radius * 0.10
		star.append(star_center + Vector2(cos(angle), sin(angle)) * star_radius)
	draw_colored_polygon(star, Color("#FFF6D6"))
