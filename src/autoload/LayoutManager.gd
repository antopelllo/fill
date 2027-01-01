extends Node

## Keeps the UI comfortably inside any screen: sizes/centers the desktop
## window, adds responsive outer margins and respects mobile safe areas.

const META := "responsive_margins"
const MIN_WINDOW := Vector2i(960, 540)
const WINDOW_COVERAGE := 0.9

var _frames: Array[Dictionary] = []


func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		_fit_desktop_window()
	get_tree().node_added.connect(_on_node_added)
	get_tree().root.size_changed.connect(_refresh)
	_scan(get_tree().root)
	call_deferred("_refresh")


func _fit_desktop_window() -> void:
	if OS.has_feature("web") or OS.has_feature("mobile"):
		return
	if OS.has_environment("FILL_NO_WINDOW_FIT"):
		return
	if OS.get_cmdline_args().has("--resolution"):
		return
	var window := get_window()
	if window == null:
		return
	window.min_size = MIN_WINDOW
	var screen := DisplayServer.window_get_current_screen()
	var usable := DisplayServer.screen_get_usable_rect(screen)
	if usable.size.x <= 0 or usable.size.y <= 0:
		return
	var target := Vector2(usable.size) * WINDOW_COVERAGE
	target.x = clampf(roundf(target.x), MIN_WINDOW.x, float(usable.size.x))
	target.y = clampf(roundf(target.y), MIN_WINDOW.y, float(usable.size.y))
	var new_size := Vector2i(target)
	window.size = new_size
	window.position = usable.position + (usable.size - new_size) / 2


func _scan(node: Node) -> void:
	_on_node_added(node)
	for child in node.get_children():
		_scan(child)


func _on_node_added(node: Node) -> void:
	if node is MarginContainer and node.has_meta(META):
		call_deferred("_track", node)


func _track(frame: MarginContainer) -> void:
	if not is_instance_valid(frame) or not frame.is_inside_tree():
		return
	for entry in _frames:
		if entry["node"] == frame:
			_apply(frame, entry["base"])
			return
	var base := Vector4(
		float(frame.get_theme_constant("margin_left")),
		float(frame.get_theme_constant("margin_top")),
		float(frame.get_theme_constant("margin_right")),
		float(frame.get_theme_constant("margin_bottom"))
	)
	_frames.append({"node": frame, "base": base})
	_apply(frame, base)


func _refresh() -> void:
	var alive: Array[Dictionary] = []
	for entry in _frames:
		var frame = entry["node"]
		if is_instance_valid(frame) and frame.is_inside_tree():
			alive.append(entry)
			_apply(frame, entry["base"])
	_frames = alive


func _apply(frame: MarginContainer, base: Vector4) -> void:
	var viewport := get_viewport()
	if viewport == null:
		return
	var visible_size := viewport.get_visible_rect().size
	if visible_size.x <= 0.0 or visible_size.y <= 0.0:
		return
	var safe := _safe_insets(visible_size)
	var mode: Variant = frame.get_meta(META)
	var extra_x := 0.0
	var extra_y := 0.0
	if mode is bool and mode:
		extra_x = clampf(visible_size.x * 0.028, 18.0, 56.0)
		extra_y = clampf(minf(visible_size.x, visible_size.y) * 0.03, 14.0, 44.0)
	frame.add_theme_constant_override(
		"margin_left",
		int(roundf(maxf(base.x, maxf(extra_x, safe.x + 12.0))))
	)
	frame.add_theme_constant_override(
		"margin_top",
		int(roundf(maxf(base.y, maxf(extra_y, safe.y + 8.0))))
	)
	frame.add_theme_constant_override(
		"margin_right",
		int(roundf(maxf(base.z, maxf(extra_x, safe.z + 12.0))))
	)
	frame.add_theme_constant_override(
		"margin_bottom",
		int(roundf(maxf(base.w, maxf(extra_y, safe.w + 8.0))))
	)


func safe_insets(visible_size: Vector2) -> Vector4:
	return _safe_insets(visible_size)


func _safe_insets(visible_size: Vector2) -> Vector4:
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	var window_size := DisplayServer.window_get_size()
	var screen := DisplayServer.screen_get_size()
	var safe := DisplayServer.get_display_safe_area()
	if window_size.x <= 0 or window_size.y <= 0 or screen.x <= 0 or screen.y <= 0:
		return Vector4.ZERO
	if safe.size.x <= 0 or safe.size.y <= 0:
		return Vector4.ZERO
	var scale := float(window_size.x) / visible_size.x
	if scale <= 0.0:
		return Vector4.ZERO
	return Vector4(
		maxf(float(safe.position.x) / scale, 0.0),
		maxf(float(safe.position.y) / scale, 0.0),
		maxf(float(screen.x - safe.end.x) / scale, 0.0),
		maxf(float(screen.y - safe.end.y) / scale, 0.0)
	)
