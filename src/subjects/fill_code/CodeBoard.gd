class_name CodeBoard
extends Control

## Spielfeld von FillCode: 5×5-Garten mit Fill als freier Figur.
##
## Das Brett kennt nur Darstellung und Animation. Die Spielregeln stehen in
## `CodeSimulator`; der Runner spielt dessen Ereignisse hier ab. Fehlt eine
## Textur, zeichnet das Brett eine einfache Ersatzgrafik – es bleibt immer
## benutzbar (Tests, Creator-Pakete).

signal cell_pressed(cell: Vector2i)
signal collected(cell: Vector2i)

const GRID := 5
const PAD := 14.0
const MARGIN_CELLS := 0.16
const ASSET_DIR := "res://assets/ui/code/board/"
const TEXTURE_FILES := {
	"meadow": "board_meadow.webp",
	"bush": "obj_bush.webp",
	"rock": "obj_rock.webp",
	"pond": "obj_pond.webp",
	"ice": "obj_ice.webp",
	"jump": "obj_jump.webp",
	"goal": "obj_glass.webp",
	"lemon": "obj_lemon.webp",
	"sign": "obj_sign.webp",
	# Winter-Welt (Abschnittsfeld "world": "winter")
	"w_meadow": "winter_meadow.webp",
	"w_bush": "winter_bush.webp",
	"w_rock": "winter_rock.webp",
	"w_key": "winter_key.webp",
	"w_door_closed": "winter_door_closed.webp",
	"w_door_open": "winter_door_open.webp",
	"w_switch_up": "winter_switch_up.webp",
	"w_switch_down": "winter_switch_down.webp",
	"w_bridge": "winter_bridge.webp",
	"w_fox": "winter_fox.webp",
}
const WINTER_KEYS := ["w_meadow", "w_bush", "w_rock", "w_key", "w_door_closed", "w_door_open", "w_switch_up", "w_switch_down", "w_bridge", "w_fox"]
const FILL_IDLE := preload("res://assets/mascot/fill_idle.png")
const FILL_RUN := preload("res://assets/mascot/fill_run_side.png")
const FILL_BACK := preload("res://assets/mascot/fill_back.png")
const WIGGLE_ANGLE := 0.07
const FILL_JUMP := preload("res://assets/mascot/fill_jump_side.png")
const FILL_CHEER := preload("res://assets/mascot/fill_cheer.png")
const FILL_SAD := preload("res://assets/mascot/fill_sad.png")
const FILL_THINK := preload("res://assets/mascot/fill_thinking.png")
const FACING_VECTORS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const CONFETTI_COLORS := [Color("#FFD93D"), Color("#3BE0DC"), Color("#FF8A65"), Color("#C94F6D"), Color("#3E8E5A")]

static var _texture_cache: Dictionary = {}
static var _style_cache: Dictionary = {}

var interactive := false
var motion_enabled := true
var speed_scale := 1.0
var cell_size := 96.0
var grid_origin := Vector2.ZERO

var start_cell := Vector2i.ZERO
var goal_cell := Vector2i.ZERO
var fill_cell := Vector2i.ZERO
var fill_facing := 0
var walls: Dictionary = {}
var water: Dictionary = {}
var ice: Dictionary = {}
var jump_tiles: Dictionary = {}
var remaining: Dictionary = {}
var trail: Dictionary = {}
var marks: Dictionary = {}
var show_facing := true

var _initial_start := Vector2i.ZERO
var _initial_facing := 0
var _initial_water: Dictionary = {}
var _initial_ice: Dictionary = {}
var _initial_jump: Dictionary = {}
var _initial_remaining: Dictionary = {}
var world := "garden"
var keys_left: Dictionary = {}
var doors: Dictionary = {}
var switches: Dictionary = {}
var bridges: Dictionary = {}
var has_key := false
var switched := false
var fox_path: Array[Vector2i] = []
var _initial_keys: Dictionary = {}
var _fox_pos := Vector2(-1.0, -1.0)
var _fox_flip := false
var _total_collectibles := 0
var _goal_active := false
var _offsets: Dictionary = {}
var _fill: Control
var _sprite: TextureRect
var _arrow: FacingArrow
var _time := 0.0
var _busy_tween: Tween
var _trail_alpha := 1.0
var _effects: Control


class FacingArrow extends Control:
	var facing := 0
	var pulse := 0.0

	func _draw() -> void:
		var center := size * 0.5
		var length := minf(size.x, size.y) * 0.5
		var direction := Vector2.from_angle(float(facing) * PI * 0.5)
		var normal := Vector2(-direction.y, direction.x)
		var tip := center + direction * length * (0.95 + pulse * 0.08)
		var back := center + direction * length * 0.15
		var points := PackedVector2Array([tip, back + normal * length * 0.62, back - normal * length * 0.62])
		draw_colored_polygon(points, Color("#FFD93D"))
		var outline := PackedVector2Array([tip, back + normal * length * 0.62, back - normal * length * 0.62, tip])
		draw_polyline(outline, Color("#0F4A54"), 3.0, true)


var _step_toggle := true


func _init() -> void:
	clip_contents = false
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_PASS
	custom_minimum_size = Vector2(300, 300)
	_effects = Control.new()
	_effects.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_effects.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fill = Control.new()
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sprite = TextureRect.new()
	_sprite.texture = FILL_IDLE
	_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sprite.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fill.add_child(_sprite)
	_arrow = FacingArrow.new()
	_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill.add_child(_arrow)
	add_child(_fill)
	add_child(_effects)


func _ready() -> void:
	_layout()
	set_process(true)


func _process(delta: float) -> void:
	if not motion_enabled:
		return
	_time += delta
	_arrow.pulse = 0.5 + 0.5 * sin(_time * 5.0)
	_arrow.queue_redraw()
	if not remaining.is_empty() or _goal_active:
		queue_redraw()


static func _style(bg: Color, radius: int, border: Color = Color(0, 0, 0, 0), border_width: int = 0, shadow: int = 0) -> StyleBoxFlat:
	var key := "%s|%d|%s|%d|%d" % [bg.to_html(true), radius, border.to_html(true), border_width, shadow]
	if _style_cache.has(key):
		return _style_cache[key]
	var style := FillTheme.rounded_style(bg, radius, 0, 0)
	style.anti_aliasing = true
	if border_width > 0:
		style.border_color = border
		style.set_border_width_all(border_width)
	if shadow > 0:
		style.shadow_color = Color(0.04, 0.15, 0.18, 0.22)
		style.shadow_size = shadow
		style.shadow_offset = Vector2(0, shadow * 0.5)
	_style_cache[key] = style
	return style


## Textur der aktuellen Welt: Winter-Welt zuerst („w_…“), sonst der Garten.
func _tex(name: String) -> Texture2D:
	if world == "winter" and TEXTURE_FILES.has("w_" + name):
		var winter := texture_for("w_" + name)
		if winter != null:
			return winter
		if name in ["meadow", "bush", "rock"]:
			return texture_for(name)
		return null
	return texture_for(name)


static func texture_for(name: String) -> Texture2D:
	if _texture_cache.has(name):
		return _texture_cache[name]
	var texture: Texture2D = null
	var file := str(TEXTURE_FILES.get(name, ""))
	if not file.is_empty() and ResourceLoader.exists(ASSET_DIR + file):
		texture = load(ASSET_DIR + file) as Texture2D
	_texture_cache[name] = texture
	return texture


# ------------------------------------------------------------ Aufbau

## Übernimmt die Felder einer Aufgabe (Vector2i-Listen oder rohe Zellen).
func setup(task: Dictionary) -> void:
	world = "winter" if str(task.get("world", "garden")) == "winter" else "garden"
	_initial_keys = _cells(task.get("keys", []))
	doors = _cells(task.get("doors", []))
	switches = _cells(task.get("switches", []))
	bridges = _cells(task.get("bridges", []))
	fox_path = []
	var fox_value: Variant = task.get("fox_path", [])
	if fox_value is Array:
		for entry in (fox_value as Array):
			var fox_cell := CodeSimulator.parse_cell(entry)
			if fox_cell.x >= 0:
				fox_path.append(fox_cell)
	start_cell = CodeSimulator.parse_cell(task.get("start", Vector2i.ZERO))
	goal_cell = CodeSimulator.parse_cell(task.get("goal", Vector2i.ZERO))
	_initial_facing = maxi(0, CodeSimulator.FACING_NAMES.find(str(task.get("facing", "east")).to_lower()))
	walls = _cells(task.get("walls", []))
	_initial_water = _cells(task.get("water", []))
	_initial_ice = _cells(task.get("ice", []))
	_initial_jump = _cells(task.get("jump", []))
	_initial_remaining = _cells(task.get("collectibles", []))
	_initial_remaining.erase(start_cell)
	_initial_remaining.erase(goal_cell)
	_total_collectibles = _initial_remaining.size()
	_initial_start = start_cell
	marks.clear()
	reset_to_start()


func reset_to_start() -> void:
	if is_instance_valid(_busy_tween):
		_busy_tween.kill()
	water = _initial_water.duplicate()
	ice = _initial_ice.duplicate()
	jump_tiles = _initial_jump.duplicate()
	remaining = _initial_remaining.duplicate()
	keys_left = _initial_keys.duplicate()
	has_key = false
	switched = false
	_fox_flip = false
	_fox_pos = Vector2(fox_path[0]) if not fox_path.is_empty() else Vector2(-1.0, -1.0)
	trail.clear()
	_trail_alpha = 1.0
	_offsets.clear()
	_goal_active = false
	fill_cell = _initial_start
	fill_facing = _initial_facing
	for child in _effects.get_children():
		child.queue_free()
	_set_pose(FILL_IDLE)
	_apply_facing_visual()
	_place_fill(fill_cell)
	queue_redraw()


func remaining_count() -> int:
	return remaining.size()


## Wie viele Zitronen in diesem Lauf schon eingesammelt wurden.
func collected_count() -> int:
	return maxi(0, _initial_remaining.size() - remaining.size())


func total_collectibles() -> int:
	return _total_collectibles


func clear_marks() -> void:
	if marks.is_empty():
		return
	marks.clear()
	queue_redraw()


func set_marks(new_marks: Dictionary) -> void:
	marks = new_marks.duplicate()
	queue_redraw()


func set_fill_state(cell: Vector2i, facing: int) -> void:
	fill_cell = cell
	fill_facing = facing
	_apply_facing_visual()
	_place_fill(cell)
	queue_redraw()


func set_pose(name: String) -> void:
	match name:
		"cheer":
			_set_pose(FILL_CHEER)
		"sad":
			_set_pose(FILL_SAD)
		"think":
			_set_pose(FILL_THINK)
		_:
			_set_pose(FILL_IDLE)
			_apply_facing_visual()


func set_walls(new_walls: Dictionary) -> void:
	walls = new_walls.duplicate()
	queue_redraw()


func set_special(new_water: Dictionary, new_ice: Dictionary, new_jump: Dictionary) -> void:
	water = new_water.duplicate()
	ice = new_ice.duplicate()
	jump_tiles = new_jump.duplicate()
	queue_redraw()


func set_trail_cell(cell: Vector2i) -> void:
	trail[cell] = true
	queue_redraw()


func fill_global_center() -> Vector2:
	return get_global_transform() * (_fill.position + _fill.size * 0.5)


func cell_global_center(cell: Vector2i) -> Vector2:
	return get_global_transform() * _cell_center(cell)


func cell_global_rect(cell: Vector2i) -> Rect2:
	var rect := _cell_rect(cell)
	return Rect2(get_global_transform() * rect.position, rect.size)


func cell_at_local(point: Vector2) -> Vector2i:
	var relative := (point - grid_origin) / cell_size
	var cell := Vector2i(floori(relative.x), floori(relative.y))
	if cell.x < 0 or cell.y < 0 or cell.x >= GRID or cell.y >= GRID:
		return Vector2i(-1, -1)
	return cell


# ------------------------------------------------------------ Layout

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout()


func _layout() -> void:
	var available := minf(size.x, size.y) - PAD
	cell_size = maxf(40.0, floorf(available / (GRID + MARGIN_CELLS * 2.0)))
	var board_size := cell_size * GRID
	grid_origin = Vector2(floorf((size.x - board_size) * 0.5), floorf((size.y - board_size) * 0.5))
	var holder := cell_size * 1.22
	_fill.size = Vector2(holder, holder)
	_fill.pivot_offset = Vector2(holder * 0.5, holder * 0.9)
	_arrow.size = Vector2(cell_size * 0.42, cell_size * 0.42)
	_place_fill(fill_cell)
	queue_redraw()


func _cell_rect(cell: Vector2i) -> Rect2:
	return Rect2(grid_origin + Vector2(cell) * cell_size, Vector2(cell_size, cell_size))


func _cell_center(cell: Vector2i) -> Vector2:
	return grid_origin + (Vector2(cell) + Vector2(0.5, 0.5)) * cell_size


func _fill_position(cell: Vector2i) -> Vector2:
	var holder := _fill.size
	return Vector2(
		grid_origin.x + (cell.x + 0.5) * cell_size - holder.x * 0.5,
		grid_origin.y + (cell.y + 1.0) * cell_size - holder.y + cell_size * 0.08
	)


func _place_fill(cell: Vector2i) -> void:
	_fill.position = _fill_position(cell)
	_update_arrow()


func _update_arrow() -> void:
	_arrow.visible = show_facing
	_arrow.facing = fill_facing
	var holder := _fill.size
	var offsets := [Vector2(0.98, 0.52), Vector2(0.5, 1.02), Vector2(0.02, 0.52), Vector2(0.5, -0.02)]
	var anchor: Vector2 = offsets[fill_facing]
	_arrow.position = Vector2(holder.x * anchor.x, holder.y * anchor.y) - _arrow.size * 0.5
	_arrow.queue_redraw()


func _set_pose(texture: Texture2D) -> void:
	_sprite.texture = texture


func _apply_facing_visual() -> void:
	# Seitenansicht für links/rechts, Vorderansicht sonst; West = gespiegelt.
	var side := fill_facing == 0 or fill_facing == 2
	if side:
		_sprite.texture = FILL_RUN
	elif fill_facing == 3:
		_sprite.texture = FILL_BACK
	else:
		_sprite.texture = FILL_IDLE
	_sprite.pivot_offset = _sprite.size * 0.5
	_sprite.rotation = 0.0
	_sprite.scale = Vector2(-1.0 if fill_facing == 2 else 1.0, 1.0)
	_update_arrow()


# ------------------------------------------------------------ Zeichnen

## Zeichnet eine Textur im Seitenverhältnis so groß wie möglich in `box`.
## `bottom_anchor`: unten bündig statt mittig.
func _draw_fitted(texture: Texture2D, box: Rect2, bottom_anchor: bool = false) -> void:
	var tex_size := texture.get_size()
	var factor := minf(box.size.x / tex_size.x, box.size.y / tex_size.y)
	var draw_size := tex_size * factor
	var origin := Vector2(box.position.x + (box.size.x - draw_size.x) * 0.5, box.position.y + (box.size.y - draw_size.y) * (1.0 if bottom_anchor else 0.5))
	draw_texture_rect(texture, Rect2(origin, draw_size), false)


func _draw() -> void:
	var margin := cell_size * MARGIN_CELLS
	var board_rect := Rect2(grid_origin - Vector2(margin, margin), Vector2(cell_size * GRID, cell_size * GRID) + Vector2(margin, margin) * 2.0)
	var meadow := _tex("meadow")
	var frame := _style(Color("#CFE7B0"), 30, Color("#7FAE5C"), 0 if meadow != null else 5, 12)
	draw_style_box(frame, board_rect)
	if meadow != null:
		draw_texture_rect(meadow, board_rect, false)
	for y in GRID:
		for x in GRID:
			_draw_cell_ground(Vector2i(x, y))
	for y in GRID:
		for x in GRID:
			_draw_cell_object(Vector2i(x, y))
	if not fox_path.is_empty():
		_draw_fox(grid_origin + _fox_pos * cell_size)
	_draw_collect_counter(board_rect)


func _draw_cell_ground(cell: Vector2i) -> void:
	var rect := _cell_rect(cell).grow(-3.0)
	var even := (cell.x + cell.y) % 2 == 0
	var pad := _style(Color(1, 1, 1, 0.20 if even else 0.10), 18, Color(1, 1, 1, 0.34), 2)
	var is_water := (water.has(cell) and not ice.has(cell)) or (bridges.has(cell) and not switched)
	draw_style_box(pad, rect)
	if trail.has(cell) and cell != fill_cell:
		var center := _cell_center(cell)
		var step := cell_size * 0.12
		draw_circle(center + Vector2(-step, step * 0.4), step * 0.62, Color(0.45, 0.32, 0.08, 0.30 * _trail_alpha))
		draw_circle(center + Vector2(step, -step * 0.4), step * 0.62, Color(0.45, 0.32, 0.08, 0.30 * _trail_alpha))
	if is_water:
		_draw_water_tile(cell, rect, false)
	elif ice.has(cell):
		_draw_water_tile(cell, rect, true)
	if bridges.has(cell) and switched:
		_draw_bridge(rect)
	if marks.has(cell):
		draw_style_box(_style(marks[cell], 18), rect)


func _draw_bridge(rect: Rect2) -> void:
	var texture := _tex("bridge")
	if texture != null:
		_draw_fitted(texture, Rect2(rect.position + Vector2(-0.04, 0.02) * cell_size, Vector2(1.08, 0.96) * cell_size))
		return
	draw_style_box(_style(Color("#B98A52"), 12, Color("#7A5530"), 3), rect.grow(-6.0))
	for index in 4:
		var x := rect.position.x + cell_size * (0.2 + 0.2 * index)
		draw_line(Vector2(x, rect.position.y + cell_size * 0.12), Vector2(x, rect.end.y - cell_size * 0.12), Color("#7A5530"), 3.0)


func _draw_water_tile(cell: Vector2i, rect: Rect2, is_ice: bool) -> void:
	var texture := texture_for("ice" if is_ice else "pond")
	if texture != null:
		_draw_fitted(texture, Rect2(rect.position + Vector2(-0.04, 0.04) * cell_size, Vector2(1.08, 0.90) * cell_size))
		return
	var base := Color("#C9F0FF") if is_ice else Color("#8FD3F4")
	var edge := Color("#58B9E0") if is_ice else Color("#2E9BC4")
	draw_style_box(_style(base, 18, edge, 3), rect)
	var center := rect.get_center()
	if is_ice:
		draw_line(center + Vector2(-0.25, 0.20) * cell_size, center + Vector2(0.05, -0.25) * cell_size, Color(1, 1, 1, 0.8), 3.0, true)
		draw_line(center + Vector2(-0.05, 0.28) * cell_size, center + Vector2(0.25, -0.10) * cell_size, Color(1, 1, 1, 0.6), 3.0, true)
	else:
		for row in 2:
			var y := center.y + (row - 0.5) * cell_size * 0.26
			draw_arc(Vector2(center.x - cell_size * 0.12, y), cell_size * 0.12, PI * 1.1, PI * 1.9, 8, Color(1, 1, 1, 0.7), 3.0, true)
			draw_arc(Vector2(center.x + cell_size * 0.12, y), cell_size * 0.12, PI * 1.1, PI * 1.9, 8, Color(1, 1, 1, 0.7), 3.0, true)


func _draw_cell_object(cell: Vector2i) -> void:
	var offset: Vector2 = _offsets.get(cell, Vector2.ZERO)
	var rect := _cell_rect(cell)
	if walls.has(cell):
		_draw_wall(rect, cell, offset)
	elif jump_tiles.has(cell):
		_draw_jump_stone(rect, offset)
	if cell == _initial_start:
		var sign_texture := _tex("sign")
		if sign_texture != null:
			_draw_fitted(sign_texture, Rect2(rect.position + Vector2(0.02, 0.0) * cell_size, Vector2(0.40, 0.56) * cell_size), true)
	if doors.has(cell):
		_draw_door(rect)
	if switches.has(cell):
		_draw_switch(rect)
	if keys_left.has(cell):
		_draw_key(rect)
	if cell == goal_cell:
		_draw_goal(rect)
	if remaining.has(cell):
		_draw_lemon(rect)



func _draw_door(rect: Rect2) -> void:
	var open := has_key
	var texture := _tex("door_open" if open else "door_closed")
	if texture != null:
		_draw_fitted(texture, Rect2(rect.position + Vector2(-0.06, -0.14) * cell_size, Vector2(1.12, 1.14) * cell_size), true)
		return
	var frame := rect.grow(-cell_size * 0.12)
	draw_style_box(_style(Color("#C9A978") if not open else Color("#E6D7B5"), 10, Color("#7A5530"), 4), frame)
	if not open:
		draw_circle(frame.get_center() + Vector2(frame.size.x * 0.22, 0.0), cell_size * 0.05, Color("#F2C200"))


func _draw_switch(rect: Rect2) -> void:
	var texture := _tex("switch_down" if switched else "switch_up")
	if texture != null:
		_draw_fitted(texture, Rect2(rect.position + Vector2(0.06, 0.12) * cell_size, Vector2(0.88, 0.80) * cell_size), true)
		return
	var center := rect.get_center() + Vector2(0.0, cell_size * 0.12)
	draw_circle(center, cell_size * 0.26, Color("#8A94A6"))
	draw_circle(center + Vector2(0.0, -0.04 * cell_size if not switched else 0.02 * cell_size), cell_size * 0.17, Color("#E04B4B") if not switched else Color("#6FBF73"))


func _draw_key(rect: Rect2) -> void:
	var texture := _tex("key")
	if texture != null:
		_draw_fitted(texture, Rect2(rect.position + Vector2(0.14, 0.10) * cell_size, Vector2(0.72, 0.72) * cell_size))
		return
	var center := rect.get_center()
	draw_circle(center + Vector2(-0.10, 0.0) * cell_size, cell_size * 0.12, Color("#F2C200"))
	draw_rect(Rect2(center + Vector2(-0.02, -0.03) * cell_size, Vector2(0.28, 0.06) * cell_size), Color("#F2C200"))


func _draw_fox(origin: Vector2) -> void:
	var rect := Rect2(origin, Vector2(cell_size, cell_size))
	var texture := _tex("fox")
	if texture != null:
		var box := Rect2(rect.position + Vector2(-0.04, -0.10) * cell_size, Vector2(1.08, 1.0) * cell_size)
		if _fox_flip:
			draw_set_transform(Vector2(box.position.x * 2.0 + box.size.x, 0.0), 0.0, Vector2(-1, 1))
			_draw_fitted(texture, box, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			_draw_fitted(texture, box, true)
		return
	var center := rect.get_center() + Vector2(0.0, cell_size * 0.08)
	draw_circle(center, cell_size * 0.28, Color("#F4F8FF"))
	draw_circle(center + Vector2(0.18, -0.12) * cell_size, cell_size * 0.14, Color("#F4F8FF"))
	draw_arc(center, cell_size * 0.28, 0.0, TAU, 20, Color("#7DA7D9"), 3.0, true)


func _draw_wall(rect: Rect2, cell: Vector2i, offset: Vector2) -> void:
	var bush := _tex("bush")
	var rock := _tex("rock")
	var texture := bush if (cell.x * 3 + cell.y * 5) % 2 == 0 else rock
	if texture == null:
		texture = bush if bush != null else rock
	if texture != null:
		_draw_fitted(texture, Rect2(rect.position + offset + Vector2(-0.08, -0.16) * cell_size, Vector2(1.16, 1.18) * cell_size), true)
		return
	draw_style_box(_style(Color("#3E8E5A"), 26, Color("#26703F"), 4), Rect2(rect.position + offset, rect.size).grow(-4.0))
	draw_circle(rect.get_center() + offset + Vector2(-0.18, -0.12) * cell_size, cell_size * 0.12, Color("#7CC38C"))
	draw_circle(rect.get_center() + offset + Vector2(0.16, 0.10) * cell_size, cell_size * 0.10, Color("#7CC38C"))


func _draw_jump_stone(rect: Rect2, offset: Vector2) -> void:
	var texture := _tex("jump")
	if texture != null:
		_draw_fitted(texture, Rect2(rect.position + offset + Vector2(-0.04, 0.02) * cell_size, Vector2(1.08, 0.94) * cell_size))
		return
	draw_style_box(_style(FillTheme.YELLOW, 18, FillTheme.ORANGE, 4), Rect2(rect.position + offset, rect.size).grow(-6.0))
	var center := rect.get_center() + offset
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0, -0.26) * cell_size, center + Vector2(-0.22, 0.04) * cell_size, center + Vector2(0.22, 0.04) * cell_size
	]), Color("#7A5200"))
	draw_rect(Rect2(center + Vector2(-0.08, 0.0) * cell_size, Vector2(0.16, 0.24) * cell_size), Color("#7A5200"))


func _draw_goal(rect: Rect2) -> void:
	var pulse := 1.0 + (0.04 * sin(_time * 3.0) if motion_enabled else 0.0)
	if _goal_active:
		pulse += 0.08
	var texture := _tex("goal")
	var center := rect.get_center() + Vector2(0, 0.02) * cell_size
	if texture != null:
		var box_size := Vector2(0.92, 1.10) * cell_size * pulse
		_draw_fitted(texture, Rect2(Vector2(rect.get_center().x - box_size.x * 0.5, rect.end.y - box_size.y + cell_size * 0.04), box_size), true)
		return
	var glow := Color(0.78, 0.96, 0.78, 0.65)
	draw_circle(center, cell_size * 0.40 * pulse, glow)
	var glass := PackedVector2Array([
		center + Vector2(-0.20, -0.26) * cell_size, center + Vector2(0.20, -0.26) * cell_size,
		center + Vector2(0.14, 0.26) * cell_size, center + Vector2(-0.14, 0.26) * cell_size
	])
	draw_colored_polygon(glass, Color("#FFE680"))
	draw_polyline(PackedVector2Array([glass[0], glass[3], glass[2], glass[1], glass[0]]), Color("#2E7D32"), 4.0, true)
	draw_line(center + Vector2(0.06, -0.20) * cell_size, center + Vector2(0.20, -0.40) * cell_size, Color("#C62828"), 4.0, true)


func _draw_lemon(rect: Rect2) -> void:
	var bob := sin(_time * 3.0 + float(rect.position.x) * 0.02) * cell_size * 0.025 if motion_enabled else 0.0
	var center := rect.get_center() + Vector2(0, bob - cell_size * 0.02)
	var texture := _tex("lemon")
	if texture != null:
		var side := cell_size * 0.62
		_draw_fitted(texture, Rect2(center - Vector2(side, side) * 0.5, Vector2(side, side)))
		return
	draw_circle(center, cell_size * 0.21, Color("#FFD93D"))
	draw_arc(center, cell_size * 0.21, 0.0, TAU, 20, Color("#D99A00"), 3.0, true)
	draw_circle(center + Vector2(-0.07, -0.07) * cell_size, cell_size * 0.05, Color(1, 1, 1, 0.7))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -0.20) * cell_size, center + Vector2(0.14, -0.30) * cell_size, center + Vector2(0.06, -0.14) * cell_size
	]), Color("#3E8E5A"))


func _draw_collect_counter(board_rect: Rect2) -> void:
	if _total_collectibles <= 0:
		return
	var font := FillTheme.bold_font()
	var done := _total_collectibles - remaining.size()
	var label := "%d/%d" % [done, _total_collectibles]
	var pill := Rect2(board_rect.position + Vector2(10, 10), Vector2(104, 38))
	draw_style_box(_style(Color(1, 1, 1, 0.92), 19, Color("#D99A00"), 2), pill)
	draw_circle(pill.position + Vector2(20, 19), 10.0, Color("#FFD93D"))
	draw_arc(pill.position + Vector2(20, 19), 10.0, 0.0, TAU, 16, Color("#D99A00"), 2.0, true)
	draw_string(font, pill.position + Vector2(38, 27), label, HORIZONTAL_ALIGNMENT_LEFT, 60, 20, FillTheme.TEAL_DEEP)


# ------------------------------------------------------------ Eingabe

func _gui_input(event: InputEvent) -> void:
	if not interactive:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			var cell := cell_at_local(mouse.position)
			if cell.x >= 0:
				accept_event()
				cell_pressed.emit(cell)
	elif event is InputEventKey:
		var key := event as InputEventKey
		if not key.pressed or key.echo:
			return
		var direction := Vector2i.ZERO
		match key.keycode:
			KEY_RIGHT, KEY_D:
				direction = Vector2i(1, 0)
			KEY_DOWN, KEY_S:
				direction = Vector2i(0, 1)
			KEY_LEFT, KEY_A:
				direction = Vector2i(-1, 0)
			KEY_UP, KEY_W:
				direction = Vector2i(0, -1)
		if direction != Vector2i.ZERO:
			accept_event()
			cell_pressed.emit(fill_cell + direction)


# ------------------------------------------------------------ Animation

func _duration(base: float) -> float:
	return maxf(0.05, base * speed_scale)


func _wait(seconds: float) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(seconds).timeout


func _tween_fill(target: Vector2, seconds: float, hop: float, wiggle: bool = false) -> void:
	if not motion_enabled or not is_inside_tree():
		_fill.position = target
		await _wait(0.10)
		return
	var from := _fill.position
	var tween := create_tween()
	_busy_tween = tween
	tween.tween_method(func(progress: float) -> void:
		_fill.position = from.lerp(target, progress) + Vector2(0.0, -sin(progress * PI) * hop)
		if wiggle:
			# Wackeln im Takt der Schritte: links, rechts, links …
			_sprite.rotation = sin(progress * PI) * WIGGLE_ANGLE * (1.0 if _step_toggle else -1.0)
	, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	_sprite.rotation = 0.0
	_step_toggle = not _step_toggle


## Spielt ein Ereignis des Simulators ab.
func play_event(event: Dictionary) -> void:
	match str(event.get("type", "")):
		"turn":
			await animate_turn(int(event.get("facing", fill_facing)))
		"move":
			await animate_move(event.get("cells", []), str(event.get("kind", "walk")), event.get("collected", []))
		"check":
			await animate_check(bool(event.get("result", false)))
		"fox_move":
			await animate_fox(event.get("from", Vector2i.ZERO), event.get("to", Vector2i.ZERO))
		"wait":
			await animate_wait()
		"place_jump":
			await animate_place("jump", event.get("target", Vector2i.ZERO))
		"place_ice":
			await animate_place("ice", event.get("target", Vector2i.ZERO))
		"crash":
			await animate_crash(str(event.get("reason", "")), event.get("target", fill_cell))


## Zeigt kurz „?“ über Fill, dann „Ja“ oder „Nein“ (Ergebnis einer Wenn-Prüfung).
func animate_check(answer: bool) -> void:
	var label := Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = "?"
	label.add_theme_font_override("font", FillTheme.bold_font())
	label.add_theme_font_size_override("font_size", maxi(24, int(cell_size * 0.34)))
	label.add_theme_color_override("font_color", Color("#A3235F"))
	label.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.95))
	label.add_theme_constant_override("outline_size", 6)
	label.size = Vector2(cell_size, cell_size * 0.5)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = _fill.position + Vector2(0.0, -cell_size * 0.42)
	_effects.add_child(label)
	if not motion_enabled or not is_inside_tree():
		label.text = "Ja" if answer else "Nein"
		label.add_theme_color_override("font_color", Color("#1E7B3A") if answer else Color("#C0392B"))
		await _wait(0.25)
		label.queue_free()
		return
	await _wait(0.18)
	label.text = "Ja" if answer else "Nein"
	label.add_theme_color_override("font_color", Color("#1E7B3A") if answer else Color("#C0392B"))
	var tween := create_tween()
	tween.tween_property(label, "position:y", label.position.y - cell_size * 0.12, _duration(0.25))
	tween.parallel().tween_property(label, "modulate:a", 0.0, _duration(0.25)).set_delay(_duration(0.12))
	await tween.finished
	label.queue_free()


## Der Eisfuchs gleitet auf das nächste Feld.
func animate_fox(from_cell: Vector2i, to_cell: Vector2i) -> void:
	if to_cell.x > from_cell.x:
		_fox_flip = false
	elif to_cell.x < from_cell.x:
		_fox_flip = true
	var target := Vector2(to_cell)
	if not motion_enabled or not is_inside_tree():
		_fox_pos = target
		queue_redraw()
		await _wait(0.10)
		return
	var from_pos := Vector2(from_cell)
	var tween := create_tween()
	_busy_tween = tween
	tween.tween_method(func(progress: float) -> void:
		_fox_pos = from_pos.lerp(target, progress)
		queue_redraw()
	, 0.0, 1.0, _duration(0.28)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	_fox_pos = target
	queue_redraw()


## Fill wartet: kurzes Kopfneigen.
func animate_wait() -> void:
	if not motion_enabled or not is_inside_tree():
		await _wait(0.10)
		return
	var tween := create_tween()
	_busy_tween = tween
	_fill.pivot_offset = Vector2(_fill.size.x * 0.5, _fill.size.y * 0.9)
	tween.tween_property(_fill, "rotation", -0.10, _duration(0.12))
	tween.tween_property(_fill, "rotation", 0.10, _duration(0.12))
	tween.tween_property(_fill, "rotation", 0.0, _duration(0.10))
	await tween.finished


func animate_turn(facing: int) -> void:
	fill_facing = facing
	_apply_facing_visual()
	if motion_enabled and is_inside_tree():
		var tween := create_tween()
		_busy_tween = tween
		_fill.pivot_offset = Vector2(_fill.size.x * 0.5, _fill.size.y * 0.9)
		tween.tween_property(_fill, "rotation", 0.18, _duration(0.07))
		tween.tween_property(_fill, "rotation", -0.14, _duration(0.08))
		tween.tween_property(_fill, "rotation", 0.0, _duration(0.07))
		await tween.finished
	else:
		await _wait(0.10)
	queue_redraw()


func animate_move(cells: Array, kind: String, collected_cells: Array) -> void:
	if cells.is_empty():
		return
	var previous := fill_cell
	for index in cells.size():
		var cell: Vector2i = cells[index]
		var delta := cell - previous
		if delta.x != 0 or delta.y != 0:
			var facing_index := FACING_VECTORS.find(Vector2i(signi(delta.x), signi(delta.y)))
			if facing_index >= 0 and facing_index != fill_facing:
				fill_facing = facing_index
				_apply_facing_visual()
		if kind == "jump":
			_sprite.texture = FILL_JUMP if (fill_facing == 0 or fill_facing == 2) else FILL_IDLE
		trail[previous] = true
		var seconds := _duration(0.30)
		var hop := cell_size * 0.12
		if kind == "slide":
			seconds = _duration(0.15)
			hop = 0.0
		elif kind == "jump":
			seconds = _duration(0.24)
			hop = cell_size * 0.55
		await _tween_fill(_fill_position(cell), seconds, hop, kind == "walk")
		fill_cell = cell
		previous = cell
		if keys_left.has(cell):
			keys_left.erase(cell)
			has_key = true
		if switches.has(cell) and not switched:
			switched = true
		if collected_cells.has(cell):
			animate_collect(cell)
		queue_redraw()
	_apply_facing_visual()


func animate_collect(cell: Vector2i) -> void:
	if remaining.has(cell):
		remaining.erase(cell)
	collected.emit(cell)
	queue_redraw()
	if not motion_enabled or not is_inside_tree():
		return
	var spark := TextureRect.new()
	spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var texture := texture_for("lemon")
	if texture != null:
		spark.texture = texture
		spark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		spark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var side := cell_size * 0.62
	spark.size = Vector2(side, side)
	spark.position = _cell_center(cell) - spark.size * 0.5
	spark.pivot_offset = spark.size * 0.5
	if texture == null:
		var dot := ColorRect.new()
		dot.color = Color("#FFD93D")
		dot.size = spark.size * 0.7
		dot.position = spark.size * 0.15
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spark.add_child(dot)
	_effects.add_child(spark)
	var margin := cell_size * MARGIN_CELLS
	var target := grid_origin - Vector2(margin, margin) + Vector2(30, 29) - spark.size * 0.5
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(spark, "position", target, _duration(0.45)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(spark, "scale", Vector2(0.45, 0.45), _duration(0.45))
	tween.tween_property(spark, "modulate:a", 0.0, _duration(0.45)).set_delay(_duration(0.2))
	tween.chain().tween_callback(spark.queue_free)


func animate_place(kind: String, target: Vector2i) -> void:
	if kind == "ice":
		water.erase(target)
		ice[target] = true
	else:
		jump_tiles[target] = true
	queue_redraw()
	if motion_enabled and is_inside_tree():
		_spawn_sparkles(_cell_center(target), Color("#FFFFFF") if kind == "ice" else Color("#FFD93D"), 8)
	await _wait(_duration(0.34) if motion_enabled else 0.12)


func animate_crash(reason: String, target: Vector2i) -> void:
	_set_pose(FILL_THINK)
	var direction := Vector2(target - fill_cell)
	if motion_enabled and is_inside_tree():
		var origin := _fill.position
		var bump := origin + direction * cell_size * 0.30
		var tween := create_tween()
		_busy_tween = tween
		tween.tween_property(_fill, "position", bump, _duration(0.09)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(_fill, "position", origin, _duration(0.16)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if walls.has(target):
			_wiggle_cell(target, direction)
		elif reason == "wasser":
			_spawn_sparkles(_cell_center(target), Color("#58B9E0"), 10)
		marks[target] = Color(0.9, 0.2, 0.2, 0.35)
		queue_redraw()
		await tween.finished
	else:
		marks[target] = Color(0.9, 0.2, 0.2, 0.35)
		queue_redraw()
		await _wait(0.2)
	await _wait(_duration(0.12))
	_apply_facing_visual()


func _wiggle_cell(cell: Vector2i, push: Vector2) -> void:
	var tween := create_tween()
	tween.tween_method(func(progress: float) -> void:
		_offsets[cell] = push.normalized() * sin(progress * PI * 4.0) * cell_size * 0.05 * (1.0 - progress)
		queue_redraw()
	, 0.0, 1.0, _duration(0.4))
	tween.tween_callback(func() -> void:
		_offsets.erase(cell)
		queue_redraw()
	)


## Jubel am Ziel: Fill hüpft, Konfetti regnet (bei reduzierter Bewegung nur Pose).
func play_goal_celebration() -> void:
	_set_pose(FILL_CHEER)
	_sprite.scale = Vector2.ONE
	_goal_active = true
	queue_redraw()
	if not motion_enabled or not is_inside_tree():
		return
	var base := _fill.position
	var tween := create_tween()
	_busy_tween = tween
	for _jump in 2:
		tween.tween_property(_fill, "position", base + Vector2(0, -cell_size * 0.32), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(_fill, "position", base, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_spawn_confetti(_cell_center(goal_cell), 26)


func _spawn_confetti(origin: Vector2, amount: int) -> void:
	for index in amount:
		var piece := ColorRect.new()
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		piece.color = CONFETTI_COLORS[index % CONFETTI_COLORS.size()]
		var side := randf_range(7.0, 12.0)
		piece.size = Vector2(side, side * randf_range(0.6, 1.4))
		piece.position = origin - piece.size * 0.5
		piece.pivot_offset = piece.size * 0.5
		piece.rotation = randf() * TAU
		_effects.add_child(piece)
		var angle := randf_range(-PI * 0.95, -PI * 0.05)
		var spread := Vector2.from_angle(angle) * randf_range(cell_size * 0.6, cell_size * 1.6)
		var duration := randf_range(0.7, 1.2)
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(piece, "position", origin + spread + Vector2(0, cell_size * 0.9), duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_property(piece, "rotation", piece.rotation + randf_range(-6.0, 6.0), duration)
		tween.tween_property(piece, "modulate:a", 0.0, duration * 0.4).set_delay(duration * 0.6)
		tween.chain().tween_callback(piece.queue_free)


func _spawn_sparkles(origin: Vector2, color: Color, amount: int) -> void:
	for index in amount:
		var dot := ColorRect.new()
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.color = color
		dot.size = Vector2(8, 8)
		dot.position = origin - dot.size * 0.5
		_effects.add_child(dot)
		var angle := TAU * float(index) / float(amount)
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(dot, "position", origin + Vector2.from_angle(angle) * cell_size * 0.45, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(dot, "modulate:a", 0.0, 0.4)
		tween.chain().tween_callback(dot.queue_free)


## Fill gleitet nach einem Fehlversuch zurück zum Start; die Spur verblasst.
func glide_back_to_start() -> void:
	var target := _fill_position(_initial_start)
	if motion_enabled and is_inside_tree() and (fill_cell != _initial_start or not trail.is_empty()):
		var from := _fill.position
		var tween := create_tween()
		_busy_tween = tween
		tween.tween_method(func(progress: float) -> void:
			_fill.position = from.lerp(target, progress)
			_trail_alpha = 1.0 - progress
			queue_redraw()
		, 0.0, 1.0, _duration(0.35)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tween.finished
	reset_to_start()


static func _cells(value: Variant) -> Dictionary:
	var result := {}
	if value is Array:
		for entry in (value as Array):
			var cell := CodeSimulator.parse_cell(entry)
			if cell.x >= 0 and cell.y >= 0 and cell.x < GRID and cell.y < GRID:
				result[cell] = true
	return result
