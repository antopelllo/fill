extends SceneTree

## Prüft das Bild in „Weitere Optionen“ im Eltern-Generator:
## - Bild lässt sich setzen und wieder entfernen,
## - bei ausgeschalteten „Weiteren Optionen“ wird das Bild nicht übernommen,
## - ein neuer Task erbt das Bild nicht.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-image godot --headless --path . \
##     --script res://tools/check_task_image.gd

const IMAGE := "res://assets/ui/pictures/wetter/sonne.png"


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if scene == null:
		printerr("check_task_image: TaskGenerator.tscn lädt nicht.")
		quit(1)
		return
	var generator := scene.instantiate() as Node
	root.add_child(generator)
	await process_frame
	await process_frame
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.call("_on_new_task_pressed")
	await process_frame
	var option := generator.get("_task_type_option") as OptionButton
	var type_ids: Array = generator.get("_type_ids")
	var numpad_index := type_ids.find("numpad")
	if numpad_index < 0 or option == null:
		errors.append("Numpad-Typ fehlt im Generator.")
	else:
		option.select(numpad_index)
		generator.call("_on_task_type_selected", numpad_index)
		await process_frame
	var prompt_edit := generator.get("_task_prompt_edit") as TextEdit
	prompt_edit.text = "Wie viel ist 2 + 2?"
	var answer_edit := generator.get("_task_answer_edit") as LineEdit
	answer_edit.text = "4"
	var optional_toggle := generator.get("_optional_toggle") as CheckButton
	var image_edit := generator.get("_prompt_image_edit") as LineEdit
	if optional_toggle == null or image_edit == null:
		errors.append("Bild-Felder in „Weitere Optionen“ fehlen.")
	else:
		optional_toggle.button_pressed = true
		image_edit.text = IMAGE
		var with_image: Dictionary = generator.call("_collect_current_task")
		if str(with_image.get("prompt_image", "")) != IMAGE:
			errors.append("Bild wird nicht in die Aufgabe übernommen.")
		generator.call("_on_clear_prompt_image_pressed")
		var cleared: Dictionary = generator.call("_collect_current_task")
		if not str(cleared.get("prompt_image", "")).is_empty():
			errors.append("Bild lässt sich nicht entfernen.")
		if not image_edit.text.is_empty():
			errors.append("Bild-Pfad bleibt nach Entfernen stehen.")
		image_edit.text = IMAGE
		optional_toggle.button_pressed = false
		var hidden: Dictionary = generator.call("_collect_current_task")
		if not str(hidden.get("prompt_image", "")).is_empty():
			errors.append("Bild bleibt trotz ausgeschalteter Optionen in der Aufgabe.")
		# Typwechsel bei ausgeschalteten Optionen darf das Bild nicht zurückholen.
		if numpad_index >= 0:
			var keyboard_index := type_ids.find("keyboard")
			if keyboard_index >= 0:
				option.select(keyboard_index)
				generator.call("_on_task_type_selected", keyboard_index)
				await process_frame
				var switched: Dictionary = generator.call("_collect_current_task")
				if not str(switched.get("prompt_image", "")).is_empty():
					errors.append("Typwechsel holt das ausgeblendete Bild zurück.")
				option.select(numpad_index)
				generator.call("_on_task_type_selected", numpad_index)
				await process_frame
		prompt_edit.text = "Wie viel ist 2 + 2?"
		answer_edit.text = "4"
		optional_toggle.button_pressed = true
		image_edit.text = IMAGE
		generator.call("_on_save_task_pressed")
		await process_frame
		var collection: Dictionary = generator.get("_collection")
		var tasks: Array = collection.get("tasks", [])
		if tasks.size() != 1:
			errors.append("Erste Aufgabe wurde nicht gespeichert (%d)." % tasks.size())
		elif str((tasks[0] as Dictionary).get("prompt_image", "")) != IMAGE:
			errors.append("Gespeicherte Aufgabe enthält das Bild nicht.")
		generator.call("_on_new_task_pressed")
		await process_frame
		if not image_edit.text.is_empty():
			errors.append("Neue Aufgabe übernimmt das alte Bild.")
		if optional_toggle.button_pressed:
			errors.append("Neue Aufgabe öffnet die optionalen Felder mit altem Zustand.")
		var new_option := generator.get("_task_type_option") as OptionButton
		var new_ids: Array = generator.get("_type_ids")
		var new_numpad := new_ids.find("numpad")
		if new_numpad >= 0 and new_option != null:
			new_option.select(new_numpad)
			generator.call("_on_task_type_selected", new_numpad)
			await process_frame
		var new_prompt := generator.get("_task_prompt_edit") as TextEdit
		new_prompt.text = "Wie viel ist 3 + 3?"
		var new_answer := generator.get("_task_answer_edit") as LineEdit
		new_answer.text = "6"
		generator.call("_on_save_task_pressed")
		await process_frame
		var tasks_after: Array = (generator.get("_collection") as Dictionary).get("tasks", [])
		if tasks_after.size() != 2:
			errors.append("Zweite Aufgabe wurde nicht gespeichert (%d)." % tasks_after.size())
		elif not str((tasks_after[1] as Dictionary).get("prompt_image", "")).is_empty():
			errors.append("Nachfolgende Aufgabe erbt das Bild.")
	generator.queue_free()
	await process_frame
	if errors.is_empty():
		print("check_task_image: OK (Bild entfernen, Optionen-Schalter, kein Erben)")
		quit(0)
		return
	for message in errors:
		printerr("check_task_image: " + message)
	quit(1)
