extends SceneTree

## Prüft die Waage-Aufgabe: Der Prüfen-Knopf muss nach dem Legen von Gewichten
## aktiv werden und die richtige Summe übernehmen.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-balance godot --headless --path . \
##     --script res://tools/check_balance.gd

var _submitted := ""


func _on_submitted(value: String) -> void:
	_submitted = value


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var task := {
		"type": "balance",
		"prompt": "Waage: Links liegen 8. Bringe sie ins Gleichgewicht.",
		"spoken": "Bringe die Waage ins Gleichgewicht. Links liegen 8.",
		"answer": "8",
		"left": 8,
		"weights": [1, 2, 3, 5]
	}
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		printerr("check_balance: LessonShell.tscn lädt nicht.")
		quit(1)
		return
	root.size = Vector2i(1280, 720)
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	shell.call("setup", {"id": "fill_math", "display_name": "Mathe"})
	shell.call("set_task", task, 0, 10)
	await process_frame
	await process_frame
	var confirm := shell.get("_confirm_button") as Button
	if confirm == null:
		errors.append("Waage hat keinen Prüfen-Knopf.")
	else:
		if not confirm.disabled:
			errors.append("Prüfen-Knopf ist vor dem Legen von Gewichten aktiv.")
		var weight_5: Button = null
		var weight_3: Button = null
		for entry in shell.get("_action_buttons"):
			if entry is Button:
				var button := entry as Button
				if button.text == "5":
					weight_5 = button
				elif button.text == "3":
					weight_3 = button
		if weight_5 == null or weight_3 == null:
			errors.append("Gewichts-Knöpfe 3 und 5 fehlen.")
		else:
			weight_5.pressed.emit()
			weight_3.pressed.emit()
			await process_frame
			if confirm.disabled:
				errors.append("Prüfen-Knopf bleibt nach 5 + 3 = 8 gesperrt.")
			if str(shell.get("_selected_value")) != "8":
				errors.append("Waage übernimmt die Summe nicht: %s" % str(shell.get("_selected_value")))
			shell.answer_submitted.connect(_on_submitted)
			confirm.pressed.emit()
			await process_frame
			if _submitted != "8":
				errors.append("Waage sendet die Antwort nicht: '%s'." % _submitted)
	if errors.is_empty():
		print("check_balance: OK (Prüfen-Knopf wird nach Gewichten aktiv)")
		quit(0)
		return
	for message in errors:
		printerr("check_balance: " + message)
	quit(1)
