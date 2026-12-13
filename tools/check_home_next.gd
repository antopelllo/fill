extends SceneTree

## Prüft, dass das „Weiter“-Schild im Hauptmenü die zuletzt gestartete
## Lektion (Fach, Klasse, Abschnittstitel) anzeigt und bei Datenänderungen
## aktualisiert wird.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-home-next godot --headless --path . \
##     --script res://tools/check_home_next.gd

var _failures: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _check_label(home: Node, save_manager: Node, subject_registry: Node, subject_id: String, grade: int) -> void:
	var continue_button: Variant = home.get("_continue_button")
	if continue_button == null:
		_failures.append("Continue-Schild fehlt")
		return
	var label: Variant = continue_button.get("_label")
	if label == null:
		_failures.append("Continue-Label fehlt")
		return
	var section_index := int(save_manager.call("get_section_index", subject_id, grade))
	var expected := str(subject_registry.call("get_section_title", subject_id, grade, section_index))
	var actual := str(label.text)
	if not actual.contains(expected.substr(0, 12)):
		_failures.append("Schild zeigt '%s', erwartet '%s'" % [actual, expected])
	if int(home.get("_next_grade")) != grade:
		_failures.append("Schild-Klasse ist %d, erwartet %d" % [int(home.get("_next_grade")), grade])


func _run() -> void:
	var save_manager := root.get_node_or_null("/root/SaveManager")
	var subject_registry := root.get_node_or_null("/root/SubjectRegistry")
	if save_manager == null or subject_registry == null:
		printerr("check_home_next: Autoloads fehlen")
		quit(1)
		return
	save_manager.call("advance_section", "fill_sachunterricht", 1)
	save_manager.call("set_last_lesson", "fill_sachunterricht", 1, "su_k1_s02", "Tiere & Lebensräume", "regular")
	var scene := load("res://src/core_ui/HomeView.tscn") as PackedScene
	var home := scene.instantiate()
	root.add_child(home)
	await process_frame
	await process_frame
	await process_frame
	_check_label(home, save_manager, subject_registry, "fill_sachunterricht", 1)

	save_manager.call("advance_section", "fill_deutsch", 2)
	save_manager.call("set_last_lesson", "fill_deutsch", 2, "de_k2_s02", "Wörter mit ie und äu", "regular")
	home.call("_refresh_all")
	await process_frame
	_check_label(home, save_manager, subject_registry, "fill_deutsch", 2)

	save_manager.call("advance_section", "fill_deutsch", 3)
	save_manager.call("set_last_lesson", "fill_deutsch", 3, "de_k3_s01", "Wörter und Wortfamilien", "regular")
	home.call("_refresh_all")
	await process_frame
	_check_label(home, save_manager, subject_registry, "fill_deutsch", 3)

	if _failures.is_empty():
		print("check_home_next: OK (Fach, Klasse und Abschnitt aktualisieren sich)")
		quit(0)
		return
	for failure in _failures:
		printerr("check_home_next: " + failure)
	quit(1)
