extends LessonControllerBase

# Demo-Szene für das Vorschul-Spiel „Groß, klein, dick, dünn“.
#   godot --path . res://tools/SizeTapDemo.tscn
# Die Pfeiltaste rechts (oder N) überspringt eine Aufgabe.

const LESSON := "res://data/lessons/sachunterricht_k0.json"
const SECTION := "su_k0_s06"


func _get_subject_id() -> String:
	return "fill_sachunterricht"


func _ready() -> void:
	super._ready()
	if shell != null:
		shell.subject_tagline.text = "Vorschule"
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
	DisplayServer.window_set_title("Fill – Groß, klein, dick, dünn")
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LESSON))
	if not (parsed is Dictionary):
		return []
	var sections: Variant = (parsed as Dictionary).get("sections", [])
	if not (sections is Array):
		return []
	var section: Dictionary = {}
	for raw_section in (sections as Array):
		if raw_section is Dictionary and str((raw_section as Dictionary).get("id", "")) == SECTION:
			section = raw_section as Dictionary
			break
	if section.is_empty():
		return []
	return LessonLoader.load_tasks_from_section(section, "de")
