extends Node

## Zentraler Szenenwechsel mit Wasserfarben-Übergang.
##
## Alle Szenenwechsel laufen über SceneTransition.change_scene(), damit der
## Übergang auch beim Wechsel zwischen unterschiedlichen Runnern erhalten
## bleibt. Der Autoload bleibt während des Szenenwechsels im Baum.

const COVER_SECONDS := 0.22
const REVEAL_SECONDS := 0.55

var _layer: CanvasLayer
var _overlay: ColorRect
var _material: ShaderMaterial
var _transitioning := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.name = "TransitionLayer"
	_layer.layer = 1000
	add_child(_layer)

	_overlay = ColorRect.new()
	_overlay.name = "WatercolorWipe"
	_overlay.color = Color.WHITE
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.visible = false
	_layer.add_child(_overlay)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_material = PaperEffects.make_reveal_material()
	_overlay.material = _material
	_set_progress(1.3)


func change_scene(path: String) -> bool:
	if _transitioning:
		return false
	if path.is_empty() or not ResourceLoader.exists(path):
		return false
	if SaveManager.is_reduced_motion():
		# Keine Wischbewegung, wenn reduzierte Bewegung aktiv ist.
		return get_tree().change_scene_to_file(path) == OK
	return await _run_wipe(_change_scene_now.bind(path))


func run_wipe(action: Callable) -> bool:
	# Für Overlays, die keinen echten Szenenwechsel auslösen (z. B. die
	# Klassenauswahl im Hauptmenü), aber denselben Wasserfarben-Übergang
	# bekommen sollen.
	if _transitioning:
		return false
	if not action.is_valid():
		return false
	if SaveManager.is_reduced_motion():
		action.call()
		return true
	return await _run_wipe(action)


func _change_scene_now(path: String) -> bool:
	return get_tree().change_scene_to_file(path) == OK


func _run_wipe(action: Callable) -> bool:
	if _transitioning:
		return false

	_transitioning = true
	_overlay.visible = true
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_set_progress(1.3)
	await _animate_progress(1.3, -0.3, COVER_SECONDS)

	var result: Variant = action.call()
	var ok := true
	if result is bool:
		ok = bool(result)
	if not ok:
		_overlay.visible = false
		_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_transitioning = false
		return false

	# Zwei Frames warten, damit die neue Szene bzw. das neue Overlay
	# aufgebaut und sichtbar ist, bevor der Vorhang wieder geöffnet wird.
	await get_tree().process_frame
	await get_tree().process_frame
	await _animate_progress(-0.3, 1.3, REVEAL_SECONDS)

	_overlay.visible = false
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transitioning = false
	return true


func is_transitioning() -> bool:
	return _transitioning


func _animate_progress(from_value: float, to_value: float, duration: float) -> void:
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(_set_progress, from_value, to_value, duration)
	await tween.finished


func _set_progress(value: float) -> void:
	if _material != null:
		_material.set_shader_parameter("progress", value)
