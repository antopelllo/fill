extends LessonControllerBase

# Temporäre Demo-Szene: zeigt alle neuen Puzzle-Arten direkt hintereinander.
#   godot --path . res://tools/PuzzleDemo.tscn

const SOUND_LESSON := "res://data/lessons/deutsch_k0.json"
const SOUND_SECTION := "de_k0_s11"
const TASKS_PER_KIND := 2


func _get_subject_id() -> String:
	return "fill_math"


func _ready() -> void:
	super._ready()
	_add_demo_next_button()


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and (key.keycode == KEY_RIGHT or key.keycode == KEY_N):
			_demo_next()
			get_viewport().set_input_as_handled()


func _add_demo_next_button() -> void:
	if shell == null or shell.actions_column == null:
		return
	var button := Button.new()
	button.text = "Nächste Aufgabe ▶"
	button.tooltip_text = "Demo: überspringt die aktuelle Aufgabe (auch mit der Pfeiltaste rechts)"
	button.custom_minimum_size = Vector2(0, 46)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, Color("#DDF4F7"), FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(button, 16, FillTheme.TEAL_DEEP)
	button.pressed.connect(_demo_next)
	shell.actions_column.add_child(button)
	shell.actions_column.move_child(button, 0)


func _demo_next() -> void:
	if not _session_active or not _accepting:
		return
	SFXManager.play_click()
	_advance()


func _build_tasks(_grade_value: int) -> Array[Dictionary]:
	DisplayServer.window_set_title("Fill – Neue Puzzles")
	var tasks: Array[Dictionary] = []
	tasks.append_array(_math_tasks(0, 9, "number_house"))
	tasks.append_array(_math_tasks(0, 10, "missing_number"))
	tasks.append_array(_math_tasks(1, 15, "clock_read"))
	tasks.append_array(_math_tasks(0, 8, "number_trace"))
	tasks.append_array(_sound_tasks())
	return tasks


func _math_tasks(grade: int, section_index: int, kind: String) -> Array[Dictionary]:
	var picked: Array[Dictionary] = []
	for task in MathGenerator.generate_section(grade, 10, section_index):
		if str(task.get("puzzle_kind", "")) != kind:
			continue
		picked.append(task)
		if picked.size() >= TASKS_PER_KIND:
			break
	return picked


func _sound_tasks() -> Array[Dictionary]:
	var picked: Array[Dictionary] = []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOUND_LESSON))
	if not (parsed is Dictionary):
		return picked
	var sections: Variant = (parsed as Dictionary).get("sections", [])
	if not (sections is Array):
		return picked
	for raw_section in (sections as Array):
		if not (raw_section is Dictionary):
			continue
		var section := raw_section as Dictionary
		if str(section.get("id", "")) != SOUND_SECTION:
			continue
		for task in LessonLoader.load_tasks_from_section(section, "de"):
			if str(task.get("puzzle_kind", "")) != "sound_picture":
				continue
			picked.append(task)
			if picked.size() >= TASKS_PER_KIND:
				break
		break
	return picked
