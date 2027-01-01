@tool
class_name HomeNameTag
extends Button

## Kleines Namensschild unter einem Fächer-Schild (oder an der Wimmel-Tür).
## Die Optik (Label, Rahmen, Fortschrittsbalken) steht in `HomeView.tscn` und
## lässt sich im Editor frei verschieben. Dieses Skript aktualisiert nur den
## Fortschrittsbalken.

@export var subject_id: String = ""
@export var with_progress: bool = true:
	set(value):
		with_progress = value
		_apply_progress_visibility()


func _ready() -> void:
	_apply_progress_visibility()
	_apply_editor_text()


func set_progress(ratio: float) -> void:
	var track := get_node_or_null("ProgressTrack") as Control
	var fill := get_node_or_null("ProgressFill") as Control
	if track == null or fill == null:
		return
	fill.position = track.position
	fill.size = Vector2(track.size.x * clampf(ratio, 0.0, 1.0), track.size.y)
	fill.visible = ratio > 0.0


func _apply_progress_visibility() -> void:
	if not is_node_ready():
		return
	var track := get_node_or_null("ProgressTrack") as Control
	var fill := get_node_or_null("ProgressFill") as Control
	if track != null:
		track.visible = with_progress
	if fill != null and not with_progress:
		fill.visible = false


func _apply_editor_text() -> void:
	if not Engine.is_editor_hint():
		return
	var label := get_node_or_null("Label") as Label
	if label != null and tooltip_text.is_empty():
		tooltip_text = label.text
