class_name CodeProgramBar
extends PanelContainer

## Programmleiste mit festen Feldern (Slots), Einfügemarke und Wiederhole-Blöcken.
##
## - Die Leiste zeigt genau `limit` Befehlsfelder; freie Felder sind gestrichelt.
## - Neue Befehle landen an der Einfügemarke (gelbes Feld). Ein Tipp auf ein
##   freies Feld setzt die Marke dorthin.
## - Einen Befehl antippen wählt ihn aus: „Weg“, „Tauschen“, „Davor“.
## - Befehle lassen sich aus der Palette und innerhalb der Leiste ziehen.
## - Wiederhole-Blöcke zählen nicht selbst gegen das Limit, nur ihre Befehle.
##
## - Mit `allow_conditions` gibt es zusätzlich „Wiederhole bis Ziel“ (wie eine
##   Schleife, ohne Zahl) und Wenn-Blöcke: Bedingung, „dann“- und „sonst“-Feld
##   werden durch Antippen weitergeschaltet.
##
## Das Programm ist eine Liste von Befehlen im Format von `CodeSimulator`.

signal program_changed(program: Array)
signal message(text: String)
signal selection_changed(path: Array)
signal activated

const MAX_PROGRAM_COMMANDS := 20
const MAX_HISTORY := 60
const CHIP_SLOT := 80.0

var program: Array = []
var limit := 8
var editable := true
var locked := false
var allow_loops := true
var allow_conditions := false
var conditions: Array = []
var scope_name := "main"
var compact := false
var show_empty_slots := false

var _cursor_container := -1
var _cursor_index := 0
var _selected_path: Array = []
var _replace_path: Array = []
var _history: Array = []
var _blocks: Dictionary = {}
var _headers: Dictionary = {}
var _active_key := ""
var _hint_key := ""
var _hint_tween: Tween
var _last_width := 0.0
var _rebuild_queued := false
var _is_active := true
var _slot_blocks: Array[CodeBlock] = []
var _remove_buttons: Array[Button] = []

var _title_label: Label
var _count_label: Label
var _scroll: ScrollContainer
var _flow: HFlowContainer
var _tool_row: HBoxContainer
var _remove_button: Button
var _swap_button: Button
var _before_button: Button


static func is_loop(command: Dictionary) -> bool:
	return str(command.get("kind", "")) in CodeSimulator.LOOP_KINDS


## Papier-Karte im Stil von `lesson_card.png` (Wasserfarben-Papier mit feiner Kante).
static func paper_style(radius: int = 22, margin_x: int = 12, margin_y: int = 8, tint: Color = Color("#FFFBEF")) -> StyleBoxFlat:
	var card := FillTheme.rounded_style(tint, radius, margin_x, margin_y)
	card.border_color = Color("#E7D9B6")
	card.set_border_width_all(2)
	card.shadow_color = Color(0.04, 0.15, 0.18, 0.13)
	card.shadow_size = 7
	card.shadow_offset = Vector2(0, 3)
	card.anti_aliasing = true
	return card


func _init() -> void:
	add_theme_stylebox_override("panel", paper_style())
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	header.custom_minimum_size = Vector2(0, 42)
	box.add_child(header)
	_title_label = Label.new()
	_title_label.text = "Dein Programm"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_title(_title_label, 20, FillTheme.TEAL_DEEP)
	header.add_child(_title_label)
	_count_label = Label.new()
	_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(_count_label, 18, FillTheme.MUTED, true)
	header.add_child(_count_label)
	_tool_row = HBoxContainer.new()
	_tool_row.add_theme_constant_override("separation", 6)
	_tool_row.visible = false
	header.add_child(_tool_row)
	_before_button = _make_tool_button("Davor", FillTheme.WHITE, FillTheme.TEAL_DEEP)
	_before_button.pressed.connect(_on_before_pressed)
	_swap_button = _make_tool_button("Tauschen", FillTheme.WHITE, FillTheme.TEAL_DEEP)
	_swap_button.pressed.connect(_on_swap_pressed)
	_remove_button = _make_tool_button("Weg", FillTheme.ERROR, FillTheme.WHITE)
	_remove_button.pressed.connect(_on_remove_pressed)
	for button in [_before_button, _swap_button, _remove_button]:
		_tool_row.add_child(button)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.custom_minimum_size = Vector2(0, CHIP_SLOT)
	box.add_child(_scroll)
	_flow = HFlowContainer.new()
	_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_flow.add_theme_constant_override("h_separation", 8)
	_flow.add_theme_constant_override("v_separation", 8)
	_scroll.add_child(_flow)
	_rebuild()


func _make_tool_button(label_text: String, base: Color, text_color: Color) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(0, 40)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, base, text_color, 14)
	FillTheme.style_button_text(button, 16, text_color)
	return button


# ------------------------------------------------------------ Öffentliche API

func configure(new_limit: int, is_editable: bool, loops_allowed: bool, title: String = "Dein Programm", compact_layout: bool = false, empty_slots: bool = false) -> void:
	limit = clampi(new_limit, 1, MAX_PROGRAM_COMMANDS)
	editable = is_editable
	allow_loops = loops_allowed
	compact = compact_layout
	show_empty_slots = empty_slots
	locked = false
	_title_label.text = title
	_history.clear()
	_selected_path = []
	_replace_path = []
	_active_key = ""
	program = []
	_cursor_container = -1
	_cursor_index = 0
	_rebuild()
	program_changed.emit(get_program())


func set_program(new_program: Array, keep_history: bool = false) -> void:
	if not keep_history:
		_history.clear()
	program = CodeSimulator.normalize_program(new_program)
	limit = clampi(maxi(limit, CodeSimulator.count_commands(program)), 1, MAX_PROGRAM_COMMANDS)
	_selected_path = []
	_replace_path = []
	_cursor_container = -1
	_cursor_index = program.size()
	_rebuild()
	program_changed.emit(get_program())


func get_program() -> Array:
	return program.duplicate(true)


func count() -> int:
	return CodeSimulator.count_commands(program)


func is_empty() -> bool:
	return program.is_empty()


func is_full() -> bool:
	return count() >= mini(limit, MAX_PROGRAM_COMMANDS)


func can_undo() -> bool:
	return not _history.is_empty()


func set_locked(value: bool) -> void:
	if locked == value:
		return
	locked = value
	if locked:
		_selected_path = []
		_replace_path = []
		_refresh_selection_visuals()
	# Ohne Neuaufbau, damit die Hervorhebung des letzten Laufs stehen bleibt.
	for key in _blocks:
		var block: CodeBlock = _blocks[key]
		if is_instance_valid(block):
			block.drag_enabled = editable and not locked
	for key in _headers:
		var header: CodeBlock = _headers[key]
		if is_instance_valid(header):
			header.drag_enabled = editable and not locked
	for button in _remove_buttons:
		if is_instance_valid(button):
			button.disabled = locked
	for slot in _slot_blocks:
		if is_instance_valid(slot):
			slot.set_block_state("normal" if locked else str(slot.get_meta("rest_state", "normal")))
	_refresh_tools()


## Hebt die Leiste optisch hervor, wenn sie das Ziel der Palette ist.
func set_active(value: bool) -> void:
	_is_active = value
	var card := paper_style(22, 12, 8, Color("#FFFBEF") if value else Color("#F6F1E2"))
	if value and scope_name == "fn":
		card.border_color = Color("#26703F")
		card.set_border_width_all(3)
	add_theme_stylebox_override("panel", card)


## Liefert "" wenn das Programm laufen darf, sonst einen Grund-Code.
func check_runnable() -> String:
	if program.is_empty():
		return "leer"
	if CodeSimulator.has_empty_repeat(program):
		return "schleife_leer"
	if CodeSimulator.has_empty_if(program):
		return "wenn_leer"
	return ""


func first_empty_repeat() -> int:
	for index in program.size():
		var command: Dictionary = program[index]
		if is_loop(command) and (command.get("body", []) as Array).is_empty():
			return index
	return -1


func describe() -> String:
	return _describe_list(program)


func get_block(path: Array) -> CodeBlock:
	return _blocks.get(_key(path)) as CodeBlock


func block_count() -> int:
	return _blocks.size()


## Fügt einen Befehl an der Einfügemarke ein (oder ersetzt den markierten).
func add_command(cmd: Dictionary) -> Dictionary:
	if locked or not editable:
		return {"ok": false, "reason": "locked"}
	var command := CodeSimulator.normalize_command(cmd)
	if command.is_empty():
		return {"ok": false, "reason": "invalid"}
	var kind := str(command.get("kind", ""))
	if not _replace_path.is_empty():
		var target_path := _replace_path.duplicate()
		_replace_path = []
		if kind in CodeSimulator.LOOP_KINDS or kind == "if" or is_loop(_get_cmd(target_path)) or str(_get_cmd(target_path).get("kind", "")) == "if":
			_announce("Diesen Block kann man nicht tauschen. Nimm „Weg“.")
			_refresh_tools()
			return {"ok": false, "reason": "invalid"}
		return replace_path(target_path, command)
	if kind == "if" and not allow_conditions:
		return {"ok": false, "reason": "invalid"}
	if kind == "until_goal" and not allow_conditions:
		return {"ok": false, "reason": "invalid"}
	if kind == "repeat" or kind == "until_goal":
		if kind == "repeat" and not allow_loops:
			return {"ok": false, "reason": "invalid"}
		var top_index := clampi(_cursor_index, 0, program.size())
		if _cursor_container >= 0:
			top_index = _cursor_container + 1
		var result := insert_at(-1, top_index, command)
		if bool(result.get("ok", false)):
			_cursor_container = top_index
			_cursor_index = (command.get("body", []) as Array).size()
			_rebuild()
			_announce("Lege jetzt Befehle in die Schleife. Mit dem Haken bist du fertig.")
		return result
	var index := _cursor_index
	var list := _list_for(_cursor_container)
	index = clampi(index, 0, list.size())
	var inserted := insert_at(_cursor_container, index, command)
	if bool(inserted.get("ok", false)):
		_cursor_index = index + 1
		_rebuild()
	return inserted


func insert_at(container: int, index: int, cmd: Dictionary) -> Dictionary:
	if locked or not editable:
		return {"ok": false, "reason": "locked"}
	var command := CodeSimulator.normalize_command(cmd)
	if command.is_empty():
		return {"ok": false, "reason": "invalid"}
	var kind := str(command.get("kind", ""))
	if kind in CodeSimulator.LOOP_KINDS and container >= 0:
		return {"ok": false, "reason": "nested"}
	if kind == "repeat" and not allow_loops:
		return {"ok": false, "reason": "nested"}
	if (kind == "until_goal" or kind == "if") and not allow_conditions:
		return {"ok": false, "reason": "invalid"}
	if kind == "call" and (container >= 0 or scope_name == "fn"):
		return {"ok": false, "reason": "nested"}
	var added := CodeSimulator.count_commands([command])
	var capacity := mini(limit, MAX_PROGRAM_COMMANDS)
	if kind in CodeSimulator.LOOP_KINDS and added == 0:
		# Ein leerer Block braucht noch Platz für mindestens einen Befehl.
		if count() >= capacity:
			_announce_limit()
			return {"ok": false, "reason": "limit"}
	elif count() + added > capacity:
		_announce_limit()
		return {"ok": false, "reason": "limit" if count() >= limit else "max"}
	_push_history()
	var list := _list_for(container)
	index = clampi(index, 0, list.size())
	list.insert(index, command)
	_after_change()
	return {"ok": true, "reason": ""}


func remove_path(path: Array) -> bool:
	if locked or not editable or path.is_empty():
		return false
	var list := _list_for(-1 if path.size() == 1 else int(path[0]))
	var index := int(path[path.size() - 1])
	if index < 0 or index >= list.size():
		return false
	_push_history()
	list.remove_at(index)
	_selected_path = []
	_replace_path = []
	_cursor_container = -1 if path.size() == 1 else int(path[0])
	_cursor_index = index
	_after_change()
	return true


func replace_path(path: Array, cmd: Dictionary) -> Dictionary:
	if locked or not editable or path.is_empty():
		return {"ok": false, "reason": "locked"}
	var command := CodeSimulator.normalize_command(cmd)
	if command.is_empty() or str(command.get("kind", "")) in ["repeat", "until_goal", "if"]:
		return {"ok": false, "reason": "invalid"}
	var list := _list_for(-1 if path.size() == 1 else int(path[0]))
	var index := int(path[path.size() - 1])
	if index < 0 or index >= list.size():
		return {"ok": false, "reason": "invalid"}
	_push_history()
	list[index] = command
	_selected_path = []
	_replace_path = []
	_after_change()
	return {"ok": true, "reason": ""}


func move_path(from_path: Array, container: int, index: int) -> bool:
	if locked or not editable or from_path.is_empty():
		return false
	var from_container := -1 if from_path.size() == 1 else int(from_path[0])
	var from_index := int(from_path[from_path.size() - 1])
	var source := _list_for(from_container)
	if from_index < 0 or from_index >= source.size():
		return false
	var command: Dictionary = source[from_index]
	if str(command.get("kind", "")) in ["repeat", "until_goal", "call"] and container >= 0:
		return false
	var same_list := container == from_container
	var target_container := container
	# Wird ein Top-Level-Eintrag vor dem Ziel-Block entfernt, rutscht dieser nach vorn.
	if from_container == -1 and container >= 0 and from_index < container:
		target_container -= 1
	_push_history()
	source.remove_at(from_index)
	var target := _list_for(target_container)
	if same_list and index > from_index:
		index -= 1
	index = clampi(index, 0, target.size())
	target.insert(index, command)
	_selected_path = []
	_replace_path = []
	_cursor_container = target_container
	_cursor_index = index + 1
	_after_change()
	return true


func set_times(block_index: int, times: int) -> void:
	if locked or not editable or block_index < 0 or block_index >= program.size():
		return
	var command: Dictionary = program[block_index]
	if str(command.get("kind", "")) != "repeat":
		return
	_push_history()
	command["times"] = clampi(times, CodeSimulator.MIN_REPEAT_TIMES, CodeSimulator.MAX_REPEAT_TIMES)
	_after_change()


func undo() -> bool:
	if locked or not editable or _history.is_empty():
		return false
	program = _history.pop_back()
	_selected_path = []
	_replace_path = []
	_cursor_container = -1
	_cursor_index = program.size()
	_after_change()
	return true


func clear() -> bool:
	if locked or not editable or program.is_empty():
		return false
	_push_history()
	program = []
	_selected_path = []
	_replace_path = []
	_cursor_container = -1
	_cursor_index = 0
	_after_change()
	return true


## Ersetzt das ganze Programm (zurücknehmbar mit `undo`).
func replace_program(new_program: Array) -> bool:
	if locked or not editable:
		return false
	_push_history()
	program = CodeSimulator.normalize_program(new_program)
	_selected_path = []
	_replace_path = []
	_cursor_container = -1
	_cursor_index = program.size()
	_after_change()
	return true


## Markiert einen Befehl als „stimmt noch nicht“ (orange, pulsierend).
func mark_hint(path: Array) -> void:
	clear_hint()
	if path.is_empty():
		return
	var block := _blocks.get(_key(path)) as CodeBlock
	if block == null and path.size() == 1:
		block = _headers.get(int(path[0])) as CodeBlock
	if block == null or not is_instance_valid(block):
		return
	_hint_key = _key(path)
	block.set_block_state("hint")
	if is_inside_tree() and not SaveManager.is_reduced_motion():
		block.pivot_offset = block.size * 0.5
		_hint_tween = create_tween().set_loops()
		_hint_tween.tween_property(block, "scale", Vector2(1.12, 1.12), 0.35)
		_hint_tween.tween_property(block, "scale", Vector2.ONE, 0.35)
	if is_inside_tree() and _scroll != null:
		_scroll.ensure_control_visible(block)


func clear_hint() -> void:
	if is_instance_valid(_hint_tween):
		_hint_tween.kill()
	_hint_tween = null
	if _hint_key.is_empty():
		return
	var block := _blocks.get(_hint_key) as CodeBlock
	if block != null and is_instance_valid(block):
		block.scale = Vector2.ONE
		block.set_block_state("normal")
	_hint_key = ""


func get_header(block_index: int) -> CodeBlock:
	return _headers.get(block_index) as CodeBlock


## Beendet die Schleife an `block_index` (wie der grüne Haken).
func finish_loop(block_index: int) -> void:
	_on_loop_done_pressed(block_index)


func has_hint() -> bool:
	return not _hint_key.is_empty()


func select_path(path: Array) -> void:
	_selected_path = path.duplicate()
	_replace_path = []
	_refresh_selection_visuals()
	_refresh_tools()
	selection_changed.emit(_selected_path)


func clear_selection() -> void:
	if _selected_path.is_empty() and _replace_path.is_empty():
		return
	_selected_path = []
	_replace_path = []
	_refresh_selection_visuals()
	_refresh_tools()
	selection_changed.emit(_selected_path)


func selected_path() -> Array:
	return _selected_path.duplicate()


func set_cursor(container: int, index: int) -> void:
	_cursor_container = container
	var list := _list_for(container)
	_cursor_index = clampi(index, 0, list.size())
	_selected_path = []
	_replace_path = []
	_rebuild()


func cursor_state() -> Dictionary:
	return {"container": _cursor_container, "index": _cursor_index}


# ------------------------------------------------------------ Hervorhebung beim Lauf

func clear_highlight() -> void:
	clear_hint()
	_active_key = ""
	for key in _blocks:
		var block: CodeBlock = _blocks[key]
		if is_instance_valid(block):
			block.set_block_state("normal")
			block.scale = Vector2.ONE
	for key in _headers:
		var header: CodeBlock = _headers[key]
		if is_instance_valid(header):
			header.set_block_state("normal")


## Markiert den Befehl `path` als aktiv; den vorherigen als erledigt.
func highlight(path: Array, state: String = "active") -> void:
	var key := _key(path)
	if state == "active":
		if not _active_key.is_empty() and _active_key != key and _blocks.has(_active_key):
			var previous: CodeBlock = _blocks[_active_key]
			if is_instance_valid(previous):
				previous.set_block_state("done")
				previous.scale = Vector2.ONE
		_active_key = key
	var block := _blocks.get(key) as CodeBlock
	if block == null or not is_instance_valid(block):
		return
	block.set_block_state(state)
	block.pivot_offset = block.size * 0.5
	block.scale = Vector2(1.12, 1.12) if state == "active" else Vector2.ONE
	if path.size() > 1:
		var header := _headers.get(int(path[0])) as CodeBlock
		if header != null and is_instance_valid(header):
			header.set_block_state("active" if state == "active" else state)
	if is_inside_tree() and _scroll != null:
		_scroll.ensure_control_visible(block)


func mark_error(path: Array) -> void:
	highlight(path, "error")


# ------------------------------------------------------------ Aufbau

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		var width := size.x
		if absf(width - _last_width) > 24.0:
			_last_width = width
			_rebuild_deferred()


func _rebuild_deferred() -> void:
	if _rebuild_queued:
		return
	_rebuild_queued = true
	_do_deferred_rebuild.call_deferred()


func _do_deferred_rebuild() -> void:
	_rebuild_queued = false
	if is_inside_tree():
		_rebuild()


func _rebuild() -> void:
	if _flow == null:
		return
	if is_instance_valid(_hint_tween):
		_hint_tween.kill()
	_hint_tween = null
	_hint_key = ""
	for child in _flow.get_children():
		_flow.remove_child(child)
		child.queue_free()
	_blocks.clear()
	_headers.clear()
	_slot_blocks.clear()
	_remove_buttons.clear()
	_active_key = ""
	var total := count()
	var capacity := mini(limit, MAX_PROGRAM_COMMANDS)
	var free_slots := maxi(0, capacity - total)
	_count_label.text = "%d/%d" % [total, capacity] if (editable or show_empty_slots) else ""
	_count_label.visible = (editable or show_empty_slots) and not _has_selection()
	var cursor_top := _cursor_container < 0
	for index in program.size():
		if editable and cursor_top and _cursor_index == index and free_slots > 0 and not locked:
			_flow.add_child(_make_slot({"container": -1, "index": index}, true))
			free_slots -= 1
		var command: Dictionary = program[index]
		if is_loop(command):
			_flow.add_child(_make_loop_frame(index, command))
		elif str(command.get("kind", "")) == "if":
			_flow.add_child(_make_if_frame([index], command, {"container": -1, "index": index}))
		else:
			_flow.add_child(_make_chip([index], command, {"container": -1, "index": index}))
	if editable or show_empty_slots:
		var show_cursor_end := editable and cursor_top and _cursor_index >= program.size() and not locked
		for slot_number in free_slots:
			_flow.add_child(_make_slot({"container": -1, "index": program.size()}, show_cursor_end and slot_number == 0))
	_refresh_tools()
	_refresh_selection_visuals()


func _make_chip(path: Array, command: Dictionary, target: Dictionary) -> CodeBlock:
	var chip := CodeBlock.make(command, "chip")
	chip.drop_target = target
	chip.drop_enabled = editable
	chip.drag_enabled = editable and not locked
	chip.source_path = path.duplicate()
	_apply_size(chip, CodeBlock.CHIP_SIZE)
	chip.dropped.connect(_on_block_dropped)
	if editable:
		chip.pressed.connect(_on_chip_pressed.bind(path.duplicate()))
	else:
		chip.focus_mode = Control.FOCUS_NONE
		chip.mouse_default_cursor_shape = Control.CURSOR_ARROW
	_blocks[_key(path)] = chip
	return chip


func _apply_size(block: CodeBlock, base: Vector2) -> void:
	var factor := 0.88 if compact else 1.0
	block.custom_minimum_size = (base * factor).round()
	block.size = block.custom_minimum_size
	# Fließende Zeilen dürfen die Blöcke nicht auf Zeilenhöhe strecken.
	block.size_flags_vertical = Control.SIZE_SHRINK_CENTER


func _make_slot(target: Dictionary, is_cursor: bool) -> CodeBlock:
	var slot := CodeBlock.make({"kind": "forward"}, "slot")
	_apply_size(slot, CodeBlock.CHIP_SIZE)
	slot.drop_target = target
	slot.drop_enabled = true
	slot.dropped.connect(_on_block_dropped)
	var rest_state := "cursor" if is_cursor else "normal"
	slot.set_meta("rest_state", rest_state)
	slot.set_block_state("normal" if locked else rest_state)
	slot.pressed.connect(_on_slot_pressed.bind(target.duplicate()))
	_slot_blocks.append(slot)
	return slot


func _make_loop_frame(block_index: int, command: Dictionary) -> Control:
	var body: Array = command.get("body", [])
	var frame := PanelContainer.new()
	var style := FillTheme.rounded_style(Color("#FFF1DC"), 22, 8, 6)
	style.border_color = Color("#B85C00")
	style.set_border_width_all(3)
	frame.add_theme_stylebox_override("panel", style)
	var chip_width := CodeBlock.CHIP_SIZE.x * (0.88 if compact else 1.0)
	var available := maxf(_flow.size.x, size.x - 40.0)
	if available < 200.0:
		available = 520.0
	var cursor_inside := _cursor_container == block_index
	var body_slots := body.size() + (1 if editable else 0) + (1 if cursor_inside and editable else 0)
	var wanted := CodeBlock.HEADER_SIZE.x + body_slots * (chip_width + 8.0) + 40.0
	frame.custom_minimum_size.x = minf(maxf(wanted, 220.0), available)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	frame.add_child(row)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 4)
	left.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(left)
	var header := CodeBlock.make(command, "header")
	_apply_size(header, CodeBlock.HEADER_SIZE)
	header.drop_target = {"container": -1, "index": block_index}
	header.drop_enabled = editable
	header.drag_enabled = editable and not locked
	header.source_path = [block_index]
	header.dropped.connect(_on_block_dropped)
	if str(command.get("kind", "")) == "until_goal":
		header.tooltip_text = "Wiederhole, bis Fill am Ziel ist."
	else:
		header.tooltip_text = "Wiederhole %d mal. Tippen ändert die Zahl." % int(command.get("times", 2))
	if editable and str(command.get("kind", "")) == "repeat":
		header.pressed.connect(_on_header_pressed.bind(block_index))
	else:
		header.focus_mode = Control.FOCUS_NONE
		header.mouse_default_cursor_shape = Control.CURSOR_ARROW
	_headers[block_index] = header
	left.add_child(header)
	if editable:
		var remove := Button.new()
		remove.text = "Weg"
		remove.custom_minimum_size = Vector2(header.custom_minimum_size.x, 32)
		remove.tooltip_text = "Schleife entfernen"
		remove.focus_mode = Control.FOCUS_ALL
		remove.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(remove, FillTheme.WHITE, FillTheme.ERROR, 12)
		FillTheme.style_button_text(remove, 16, FillTheme.ERROR)
		remove.disabled = locked
		remove.pressed.connect(_on_loop_remove_pressed.bind(block_index))
		_remove_buttons.append(remove)
		left.add_child(remove)
	var body_flow := HFlowContainer.new()
	body_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_flow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body_flow.add_theme_constant_override("h_separation", 8)
	body_flow.add_theme_constant_override("v_separation", 8)
	row.add_child(body_flow)
	for body_index in body.size():
		if editable and cursor_inside and _cursor_index == body_index and not locked and count() < limit:
			body_flow.add_child(_make_slot({"container": block_index, "index": body_index}, true))
		var inner: Dictionary = body[body_index]
		if str(inner.get("kind", "")) == "if":
			body_flow.add_child(_make_if_frame([block_index, body_index], inner, {"container": block_index, "index": body_index}))
		else:
			body_flow.add_child(_make_chip([block_index, body_index], inner, {"container": block_index, "index": body_index}))
	if editable:
		var end_is_cursor := cursor_inside and _cursor_index >= body.size() and not locked
		if count() < limit or body.is_empty() or end_is_cursor:
			body_flow.add_child(_make_slot({"container": block_index, "index": body.size()}, end_is_cursor))
		if cursor_inside:
			var done := CodeBlock.make({"kind": "done"}, "done")
			_apply_size(done, CodeBlock.CHIP_SIZE)
			done.tooltip_text = "Schleife fertig"
			done.pressed.connect(_on_loop_done_pressed.bind(block_index))
			body_flow.add_child(done)
	return frame


## Wenn-Block: Bedingung, „dann“- und „sonst“-Feld. Jedes Feld schaltet beim Tippen weiter.
func _make_if_frame(path: Array, command: Dictionary, target: Dictionary) -> Control:
	var frame := PanelContainer.new()
	var style := FillTheme.rounded_style(Color("#FFEAF4"), 20, 8, 6)
	style.border_color = Color("#A3235F")
	style.set_border_width_all(3)
	frame.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	frame.add_child(row)
	var title := Label.new()
	title.text = "Wenn"
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_title(title, 18, Color("#A3235F"))
	row.add_child(title)
	var cond_block := CodeBlock.make({"kind": "cond", "cond": str(command.get("cond", "path_ahead"))}, "cond")
	_apply_size(cond_block, CodeBlock.CHIP_SIZE)
	row.add_child(cond_block)
	for branch in ["then", "else"]:
		var list: Array = command.get(branch, [])
		var inner: Dictionary = list[0] if not list.is_empty() else {}
		var branch_block := CodeBlock.make({"kind": "branch", "branch": branch, "cmd": inner}, "branch")
		_apply_size(branch_block, CodeBlock.CHIP_SIZE)
		row.add_child(branch_block)
		if editable:
			branch_block.pressed.connect(_on_if_branch_pressed.bind(path.duplicate(), branch))
		else:
			branch_block.focus_mode = Control.FOCUS_NONE
			branch_block.mouse_default_cursor_shape = Control.CURSOR_ARROW
	if editable:
		cond_block.pressed.connect(_on_if_cond_pressed.bind(path.duplicate()))
		var remove := Button.new()
		remove.text = "Weg"
		remove.custom_minimum_size = Vector2(64, 40)
		remove.tooltip_text = "Wenn-Block entfernen"
		remove.focus_mode = Control.FOCUS_ALL
		remove.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(remove, FillTheme.WHITE, FillTheme.ERROR, 12)
		FillTheme.style_button_text(remove, 16, FillTheme.ERROR)
		remove.disabled = locked
		remove.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		remove.pressed.connect(remove_path.bind(path.duplicate()))
		_remove_buttons.append(remove)
		row.add_child(remove)
	else:
		cond_block.focus_mode = Control.FOCUS_NONE
		cond_block.mouse_default_cursor_shape = Control.CURSOR_ARROW
	# Der Bedingungs-Teil trägt die Hervorhebung des ganzen Blocks.
	_blocks[_key(path)] = cond_block
	return frame


## Schaltet die Bedingung eines Wenn-Blocks weiter (nur erlaubte, in der Reihenfolge der Aufgabe).
func cycle_if_cond(path: Array) -> bool:
	var command := _get_cmd(path)
	if locked or not editable or str(command.get("kind", "")) != "if":
		return false
	var options := _condition_options()
	var next_index := (options.find(str(command.get("cond", ""))) + 1) % options.size()
	_push_history()
	command["cond"] = options[next_index]
	_after_change()
	_announce("Wenn %s." % str(CodeBlock.COND_SPOKEN.get(options[next_index], "")))
	return true


## Schaltet „dann“ oder „sonst“ weiter: nichts → Vorwärts → Links → Rechts → nichts.
func cycle_if_branch(path: Array, branch: String) -> bool:
	var command := _get_cmd(path)
	if locked or not editable or str(command.get("kind", "")) != "if" or not (branch in ["then", "else"]):
		return false
	var cycle := ["", "forward", "left", "right"]
	var list: Array = command.get(branch, [])
	var current := str((list[0] as Dictionary).get("kind", "")) if not list.is_empty() else ""
	var next_kind := str(cycle[(cycle.find(current) + 1) % cycle.size()])
	var needed := 0 if next_kind.is_empty() else 1
	var used_elsewhere := count() - CodeSimulator.count_commands([command])
	var other: Array = command.get("else" if branch == "then" else "then", [])
	var new_cost := maxi(1, other.size() + needed)
	if used_elsewhere + new_cost > mini(limit, MAX_PROGRAM_COMMANDS):
		_announce_limit()
		return false
	_push_history()
	command[branch] = [] if next_kind.is_empty() else [{"kind": next_kind}]
	_after_change()
	return true


func _condition_options() -> Array:
	var options: Array = []
	for cond in conditions:
		if str(cond) in CodeSimulator.CONDITIONS and not options.has(str(cond)):
			options.append(str(cond))
	if options.is_empty():
		options = CodeSimulator.CONDITIONS.duplicate()
	return options


func _on_if_cond_pressed(path: Array) -> void:
	if locked or not editable:
		return
	activated.emit()
	cycle_if_cond(path)


func _on_if_branch_pressed(path: Array, branch: String) -> void:
	if locked or not editable:
		return
	activated.emit()
	cycle_if_branch(path, branch)


func _has_selection() -> bool:
	return not _selected_path.is_empty() and editable and not locked


func _refresh_tools() -> void:
	var has_selection := _has_selection()
	_tool_row.visible = has_selection
	_count_label.visible = (editable or show_empty_slots) and not has_selection
	if has_selection:
		var selected := _get_cmd(_selected_path)
		_swap_button.disabled = str(selected.get("kind", "")) in ["repeat", "until_goal", "if"]
		_swap_button.text = "Tauschen" if _replace_path.is_empty() else "Wähle neu …"


func _refresh_selection_visuals() -> void:
	for key in _blocks:
		var block: CodeBlock = _blocks[key]
		if is_instance_valid(block):
			block.set_block_state("selected" if key == _key(_selected_path) and not _selected_path.is_empty() else "normal")


# ------------------------------------------------------------ Ereignisse

func _on_chip_pressed(path: Array) -> void:
	if locked or not editable:
		return
	activated.emit()
	if _key(path) == _key(_selected_path):
		clear_selection()
		return
	select_path(path)


func _on_slot_pressed(target: Dictionary) -> void:
	if locked or not editable:
		return
	activated.emit()
	_cursor_container = int(target.get("container", -1))
	_cursor_index = int(target.get("index", 0))
	_selected_path = []
	_replace_path = []
	_rebuild()
	selection_changed.emit(_selected_path)


func _on_header_pressed(block_index: int) -> void:
	if locked or not editable or block_index >= program.size():
		return
	var command: Dictionary = program[block_index]
	var times := int(command.get("times", 2)) + 1
	if times > CodeSimulator.MAX_REPEAT_TIMES:
		times = CodeSimulator.MIN_REPEAT_TIMES
	set_times(block_index, times)
	_announce("Die Schleife läuft jetzt %d Mal." % times)


func _on_loop_done_pressed(block_index: int) -> void:
	if locked or not editable:
		return
	_cursor_container = -1
	_cursor_index = mini(block_index + 1, program.size())
	_rebuild()


func _on_loop_remove_pressed(block_index: int) -> void:
	remove_path([block_index])


func _on_remove_pressed() -> void:
	if _selected_path.is_empty():
		return
	remove_path(_selected_path)


func _on_swap_pressed() -> void:
	if _selected_path.is_empty():
		return
	_replace_path = _selected_path.duplicate()
	_refresh_tools()
	_announce("Tippe jetzt den neuen Befehl an.")


func _on_before_pressed() -> void:
	if _selected_path.is_empty():
		return
	var path := _selected_path.duplicate()
	_cursor_container = -1 if path.size() == 1 else int(path[0])
	_cursor_index = int(path[path.size() - 1])
	_selected_path = []
	_replace_path = []
	_rebuild()
	selection_changed.emit(_selected_path)
	_announce("Der nächste Befehl landet vor diesem Feld.")


func _on_block_dropped(payload: Dictionary, target: Dictionary) -> void:
	activated.emit()
	var container := int(target.get("container", -1))
	var index := int(target.get("index", 0))
	if payload.has("from_path"):
		if not move_path(payload["from_path"], container, index):
			_announce("Das passt dort nicht hin.")
		return
	var command: Dictionary = payload.get("code_cmd", {})
	var result := insert_at(container, index, command)
	if bool(result.get("ok", false)):
		_cursor_container = container
		_cursor_index = index + 1
		if is_loop(command):
			_cursor_container = index
			_cursor_index = (command.get("body", []) as Array).size()
		_rebuild()


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return editable and not locked and data is Dictionary and (data as Dictionary).has("code_cmd")


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data is Dictionary:
		_on_block_dropped(data as Dictionary, {"container": -1, "index": program.size()})


# ------------------------------------------------------------ Hilfen

func _after_change() -> void:
	_fix_cursor()
	_rebuild()
	program_changed.emit(get_program())


func _fix_cursor() -> void:
	if _cursor_container >= program.size():
		_cursor_container = -1
	if _cursor_container >= 0:
		var command: Dictionary = program[_cursor_container]
		if not is_loop(command):
			_cursor_container = -1
	var list := _list_for(_cursor_container)
	_cursor_index = clampi(_cursor_index, 0, list.size())


func _push_history() -> void:
	_history.append(program.duplicate(true))
	if _history.size() > MAX_HISTORY:
		_history.pop_front()


func _list_for(container: int) -> Array:
	if container < 0 or container >= program.size():
		return program
	var command: Dictionary = program[container]
	if not is_loop(command):
		return program
	return command["body"]


func _get_cmd(path: Array) -> Dictionary:
	if path.is_empty():
		return {}
	var list := _list_for(-1 if path.size() == 1 else int(path[0]))
	var index := int(path[path.size() - 1])
	if index < 0 or index >= list.size():
		return {}
	return list[index]


func _key(path: Array) -> String:
	var parts: PackedStringArray = []
	for part in path:
		parts.append(str(int(part)))
	return ".".join(parts)


func _announce(text: String) -> void:
	message.emit(text)


func _announce_limit() -> void:
	if limit <= 1:
		_announce("Du hast nur einen Befehl." + (" Nutze eine Schleife!" if allow_loops else ""))
	elif count() >= MAX_PROGRAM_COMMANDS:
		_announce("Mehr Befehle passen nicht in die Leiste.")
	else:
		_announce("Du hast nur %d Befehle.%s" % [limit, " Nutze eine Schleife!" if allow_loops else ""])


func _describe_list(list: Array) -> String:
	var parts: PackedStringArray = []
	for item in list:
		var command: Dictionary = item
		if str(command.get("kind", "")) == "repeat":
			parts.append("Wiederhole %d Mal: %s" % [int(command.get("times", 2)), _describe_list(command.get("body", []))])
		elif str(command.get("kind", "")) == "until_goal":
			parts.append("Wiederhole bis zum Ziel: %s" % _describe_list(command.get("body", [])))
		elif str(command.get("kind", "")) == "if":
			parts.append("Wenn %s dann %s sonst %s" % [str(CodeBlock.COND_SPOKEN.get(str(command.get("cond", "")), "")), _describe_list(command.get("then", [])) if not (command.get("then", []) as Array).is_empty() else "nichts", _describe_list(command.get("else", [])) if not (command.get("else", []) as Array).is_empty() else "nichts"])
		else:
			parts.append(CodeBlock.spoken_for(command))
	return ", ".join(parts)
