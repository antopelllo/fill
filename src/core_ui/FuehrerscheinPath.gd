class_name FuehrerscheinPath
extends Control

signal node_pressed(kind: String, index: int)

const PATH_DATA := "res://data/fuehrerschein_paths.json"
const NODE_SIZE := 104.0
const FLAG_SIZE := Vector2(150, 150)
const LEFT := 20.0
const RIGHT_INSET := 30.0
const AMPLITUDE := 50.0
const WAVES := 1.15
const MAX_STEP := 200.0
const MIN_STEP := 135.0
const MAX_SPAN := 800.0
const EDGE := 24.0
const MIN_SCALE := 0.66
const FIT_REFERENCE := 120.0

var _nodes: Array[Dictionary] = []
var _node_views: Array[Control] = []
var _scheme_id := "medien"
var _path_table: Array = []


func _ready() -> void:
	resized.connect(_position_all)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(nodes: Array[Dictionary], scheme_id: String) -> void:
	_nodes = nodes.duplicate(true)
	_scheme_id = scheme_id
	_load_path_table()
	_rebuild()


func _load_path_table() -> void:
	_path_table.clear()
	if not FileAccess.file_exists(PATH_DATA):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH_DATA))
	if not (parsed is Dictionary):
		return
	var table: Variant = (parsed as Dictionary).get(_scheme_id, [])
	if table is Array:
		_path_table = table as Array


func get_node_count() -> int:
	return _node_views.size()


func _rebuild() -> void:
	for child in get_children():
		child.queue_free()
	_node_views.clear()
	for index in _nodes.size():
		var data: Dictionary = _nodes[index]
		var kind := str(data.get("kind", "module"))
		if kind == "exam":
			var flag := FuehrerscheinFlag.new()
			flag.setup(str(data.get("state", "locked")))
			flag.pressed.connect(_on_node_pressed.bind("exam", -1))
			add_child(flag)
			_node_views.append(flag)
		else:
			var node := FuehrerscheinNode.new()
			node.setup(data)
			node.pressed.connect(_on_node_pressed.bind("module", int(data.get("index", -1))))
			add_child(node)
			_node_views.append(node)
	_position_all()


func _path_y(x_local: float) -> float:
	if not _path_table.is_empty():
		var first: Array = _path_table[0] as Array
		var last: Array = _path_table[_path_table.size() - 1] as Array
		if x_local <= float(first[0]):
			return float(first[1])
		if x_local >= float(last[0]):
			return float(last[1])
		for index in range(_path_table.size() - 1):
			var a: Array = _path_table[index] as Array
			var b: Array = _path_table[index + 1] as Array
			var x0 := float(a[0])
			var x1 := float(b[0])
			if x_local >= x0 and x_local <= x1:
				var t := 0.0 if is_equal_approx(x0, x1) else (x_local - x0) / (x1 - x0)
				return lerpf(float(a[1]), float(b[1]), t)
	var base_y := minf(100.0, size.y * 0.5)
	var t := (x_local - LEFT) / maxf(1.0, size.x - RIGHT_INSET - LEFT)
	return base_y + sin(t * TAU * WAVES) * AMPLITUDE


## Verteilt die Stationen so, dass alle auf den Pfad passen: Reicht der Platz nicht
## für den Wunschabstand, rücken die Stationen näher und werden etwas kleiner
## (mindestens `MIN_SCALE`, damit Tippflächen groß genug bleiben).
func _position_all() -> void:
	if _node_views.is_empty():
		return
	var count := _node_views.size()
	var step := 0.0
	var start := size.x * 0.5
	var node_scale := 1.0
	if count > 1:
		step = clampf(MAX_SPAN / float(count - 1), MIN_STEP, MAX_STEP)
		var usable := maxf(320.0, size.x - 2.0 * EDGE)
		var fit_step := (usable - NODE_SIZE * MIN_SCALE) / float(count - 1)
		if fit_step < step:
			step = fit_step
			node_scale = clampf(step / FIT_REFERENCE, MIN_SCALE, 1.0)
		start = size.x * 0.5 - step * float(count - 1) * 0.5
	for index in _node_views.size():
		var x := start + step * float(index)
		var y := _path_y(x)
		var view := _node_views[index]
		if view is FuehrerscheinFlag:
			view.size = FLAG_SIZE
			view.pivot_offset = FLAG_SIZE * Vector2(0.5, 1.0)
			view.scale = Vector2(node_scale, node_scale)
			view.position = Vector2(x - FLAG_SIZE.x * 0.5 - 25.0 * node_scale, y - 125.0)
		else:
			view.size = Vector2(NODE_SIZE, NODE_SIZE)
			view.pivot_offset = Vector2(NODE_SIZE, NODE_SIZE) * 0.5
			view.scale = Vector2(node_scale, node_scale)
			view.position = Vector2(x - NODE_SIZE * 0.5, y - NODE_SIZE * 0.5)


## Gesamtbreite der Stationen (für Tests): linkester und rechtester Rand.
func get_extent() -> Vector2:
	var left := INF
	var right := -INF
	for view in _node_views:
		var visual_width := view.size.x * view.scale.x
		var center := view.position.x + view.size.x * 0.5
		left = minf(left, center - visual_width * 0.5)
		right = maxf(right, center + visual_width * 0.5)
	return Vector2(left, right)


func _on_node_pressed(kind: String, index: int) -> void:
	SFXManager.play_pop()
	node_pressed.emit(kind, index)
