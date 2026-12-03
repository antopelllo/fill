extends Node

# Startet den Vorschul-Modus „Programmieren: Tippe den Weg“.
#   godot --path . res://tools/CodeTapDemo.tscn
# Am besten mit FILL_SAVE_DIR=/tmp/... starten, damit der echte Lernstand
# unberührt bleibt.

func _ready() -> void:
	var grade := 0
	var raw_grade := OS.get_environment("FILL_CODE_GRADE").strip_edges()
	if raw_grade.is_valid_int():
		grade = clampi(int(raw_grade), 0, 4)
	if grade == 0:
		DisplayServer.window_set_title("Fill – Programmieren (Vorschule)")
	else:
		DisplayServer.window_set_title("Fill – Programmieren (Klasse %d)" % grade)
	if SaveManager.get_profile_name().is_empty():
		SaveManager.complete_profile_setup("Demo", "neutral", grade)
	else:
		SaveManager.set_selected_grade(grade)
	var raw_section := OS.get_environment("FILL_CODE_SECTION").strip_edges()
	var section := 0
	if raw_section.is_valid_int():
		section = maxi(0, int(raw_section))
	for _index in section:
		SaveManager.advance_section("fill_code", grade)
	call_deferred("_open")


func _open() -> void:
	get_tree().change_scene_to_file("res://src/subjects/fill_code/CodeRunner.tscn")
