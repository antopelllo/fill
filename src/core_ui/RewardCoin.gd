class_name RewardCoin
extends Control

signal finished


func _ready() -> void:
	custom_minimum_size = Vector2(64, 64)
	size = Vector2(64, 64)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	pivot_offset = size * 0.5


func play(from_global: Vector2, to_global: Vector2) -> void:
	if SaveManager.is_reduced_motion():
		global_position = to_global - size * 0.5
		modulate.a = 1.0
		SFXManager.play_coin()
		var hold := create_tween()
		hold.tween_interval(0.35)
		hold.tween_property(self, "modulate:a", 0.0, 0.2)
		hold.tween_callback(_finish)
		return
	global_position = from_global - size * 0.5
	modulate.a = 1.0
	scale = Vector2(0.4, 0.4)
	rotation = -0.3
	SFXManager.play_coin()
	var mid := Vector2(lerpf(from_global.x, to_global.x, 0.45), minf(from_global.y, to_global.y) - 140.0)
	var move := create_tween()
	move.tween_property(self, "global_position", mid - size * 0.5, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	move.tween_property(self, "global_position", to_global - size * 0.5, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	move.tween_callback(_finish)
	var pop := create_tween()
	pop.tween_property(self, "scale", Vector2(1.25, 1.25), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(self, "scale", Vector2(1.0, 1.0), 0.2)
	pop.parallel().tween_property(self, "rotation", TAU, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var fade := create_tween()
	fade.tween_interval(0.68)
	fade.tween_property(self, "modulate:a", 0.0, 0.22)


func _finish() -> void:
	finished.emit()
	queue_free()
