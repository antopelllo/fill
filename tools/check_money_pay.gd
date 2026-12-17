extends SceneTree

## Prüft „Geld bezahlen“:
## - der Eltern-Generator übernimmt die ausgewählten Münzen (nicht leer),
## - der Prüfen-Knopf der LessonShell wird nach dem Legen von Münzen aktiv,
## - Zurücksetzen sperrt ihn wieder,
## - die richtige Summe wird übernommen,
## - der Mathe-Lehrpfad K2 enthält den Abschnitt „Geld bezahlen“.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-money godot --headless --path . \
##     --script res://tools/check_money_pay.gd

var _submitted := ""


func _on_submitted(value: String) -> void:
	_submitted = value


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var task := {
		"type": "money_pay",
		"prompt": "Bezahle 3,00 € passend.",
		"spoken": "Bezahle 3 Euro passend.",
		"answer": "300",
		"price_cents": 300,
		"coins": [10, 20, 50, 100, 200]
	}
	await _check_generator(task, errors)
	await _check_shell(task, errors)
	_check_math_section(errors)
	if errors.is_empty():
		print("check_money_pay: OK (Generator-Münzen, Prüfen-Knopf, Mathe-Abschnitt)")
		quit(0)
		return
	for message in errors:
		printerr("check_money_pay: " + message)
	quit(1)


func _check_generator(task: Dictionary, errors: Array[String]) -> void:
	var scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if scene == null:
		errors.append("TaskGenerator.tscn lädt nicht.")
		return
	var generator := scene.instantiate() as Node
	root.add_child(generator)
	await process_frame
	await process_frame
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.call("_on_new_task_pressed")
	await process_frame
	var type_ids: Array = generator.get("_type_ids")
	var type_index := type_ids.find("money_pay")
	if type_index < 0:
		errors.append("Eltern-Generator bietet money_pay nicht an.")
		generator.queue_free()
		return
	var type_option := generator.get("_task_type_option") as OptionButton
	type_option.select(type_index)
	generator.call("_on_task_type_selected", type_index)
	await process_frame
	var controls: Dictionary = generator.get("_field_controls")
	var coin_controls: Variant = controls.get("coins", [])
	if not (coin_controls is Array) or (coin_controls as Array).is_empty():
		errors.append("Eltern-Generator baut keine Münz-Auswahl.")
	else:
		var selected_count := 0
		for entry in (coin_controls as Array):
			if entry is Dictionary:
				var check := (entry as Dictionary).get("check") as BaseButton
				if check != null and check.button_pressed:
					selected_count += 1
		if selected_count < 5:
			errors.append("Standard-Münzen sind nicht vorausgewählt (%d)." % selected_count)
	var paid_toggle := controls.get("show_paid_total") as BaseButton
	if paid_toggle == null:
		errors.append("Eltern-Generator bietet die Option „Bezahlt-Summe anzeigen“ nicht an.")
	elif not paid_toggle.button_pressed:
		errors.append("Option „Bezahlt-Summe anzeigen“ ist nicht standardmäßig aktiv.")
	var collected: Variant = generator.call("_collect_coins", "coins")
	if not (collected is Array) or (collected as Array).is_empty():
		errors.append("_collect_coins liefert trotz Auswahl eine leere Liste.")
	var prompt_edit := generator.get("_task_prompt_edit") as TextEdit
	if prompt_edit != null:
		prompt_edit.text = "Bezahle 3,00 € passend."
	generator.call("_on_auto_answer_pressed")
	var built: Dictionary = generator.call("_collect_current_task")
	if built.is_empty():
		errors.append("Eltern-Generator liest die money_pay-Aufgabe nicht: %s" % str(generator.get("_form_error")))
	else:
		var coins: Variant = built.get("coins", [])
		if not (coins is Array) or (coins as Array).size() != 5:
			errors.append("Eltern-Generator übernimmt die Münzen nicht (%s)." % str(coins))
		var validation := str(generator.call("_validate_task", built))
		if not validation.is_empty():
			errors.append("Eltern-Generator lehnt gültige money_pay-Aufgabe ab: " + validation)
		if not LessonAnswerCheck.is_correct(str(built.get("answer", "")), task):
			errors.append("Eltern-Generator-Antwort passt nicht: %s" % str(built.get("answer", "")))
		if not bool(built.get("show_paid_total", false)):
			errors.append("Eltern-Generator übernimmt die Option „Bezahlt-Summe anzeigen“ nicht.")
	generator.queue_free()
	await process_frame


func _check_shell(task: Dictionary, errors: Array[String]) -> void:
	root.size = Vector2i(1280, 720)
	var shell: Node = load("res://src/core_ui/LessonShell.tscn").instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	shell.call("setup", {"id": "fill_math", "display_name": "Mathe"})
	shell.call("set_task", task, 0, 10)
	await process_frame
	await process_frame
	var confirm := shell.get("_confirm_button") as Button
	if confirm == null:
		errors.append("money_pay hat keinen Prüfen-Knopf.")
		shell.queue_free()
		return
	if not confirm.disabled:
		errors.append("Prüfen-Knopf ist vor dem Bezahlen aktiv.")
	var paid_label := shell.get("_money_label") as Label
	if paid_label == null or not paid_label.text.begins_with("Bezahlt:"):
		errors.append("Bezahlt-Summe ist bei Standardaufgabe nicht sichtbar.")
	var euro_1: Button = null
	var euro_2: Button = null
	var reset_button: Button = null
	for entry in shell.get("_action_buttons"):
		if not (entry is Button):
			continue
		var button := entry as Button
		if button.text == "1 €":
			euro_1 = button
		elif button.text == "2 €":
			euro_2 = button
		elif button.text == "Zurücksetzen":
			reset_button = button
	if euro_1 == null or euro_2 == null or reset_button == null:
		errors.append("Münz-Knöpfe oder Zurücksetzen fehlen.")
	else:
		euro_1.pressed.emit()
		euro_2.pressed.emit()
		await process_frame
		if confirm.disabled:
			errors.append("Prüfen-Knopf bleibt nach 1 € + 2 € gesperrt.")
		if str(shell.get("_selected_value")) != "300":
			errors.append("money_pay übernimmt 3,00 € nicht: %s" % str(shell.get("_selected_value")))
		reset_button.pressed.emit()
		await process_frame
		if not confirm.disabled:
			errors.append("Prüfen-Knopf bleibt nach Zurücksetzen aktiv.")
		euro_1.pressed.emit()
		euro_2.pressed.emit()
		await process_frame
		shell.answer_submitted.connect(_on_submitted)
		confirm.pressed.emit()
		await process_frame
		if _submitted != "300":
			errors.append("money_pay sendet die Antwort nicht: '%s'." % _submitted)
	shell.queue_free()
	await process_frame

	var hidden_task := task.duplicate(true)
	hidden_task["show_paid_total"] = false
	var hidden_shell: Node = load("res://src/core_ui/LessonShell.tscn").instantiate()
	root.add_child(hidden_shell)
	await process_frame
	await process_frame
	hidden_shell.call("setup", {"id": "fill_math", "display_name": "Mathe"})
	hidden_shell.call("set_task", hidden_task, 0, 10)
	await process_frame
	await process_frame
	var hidden_label := hidden_shell.get("_money_label") as Label
	if hidden_label == null or hidden_label.text.contains("Bezahlt"):
		errors.append("Bezahlt-Summe ist bei show_paid_total=false nicht ausgeblendet.")
	var hidden_confirm := hidden_shell.get("_confirm_button") as Button
	var hidden_euro_1: Button = null
	var hidden_euro_2: Button = null
	for entry in hidden_shell.get("_action_buttons"):
		if entry is Button:
			var button := entry as Button
			if button.text == "1 €":
				hidden_euro_1 = button
			elif button.text == "2 €":
				hidden_euro_2 = button
	if hidden_confirm == null or hidden_euro_1 == null or hidden_euro_2 == null:
		errors.append("money_pay ohne Bezahlt-Summe baut die Bedienung nicht vollständig auf.")
	else:
		hidden_euro_1.pressed.emit()
		hidden_euro_2.pressed.emit()
		await process_frame
		if hidden_confirm.disabled:
			errors.append("Prüfen-Knopf bleibt ohne Bezahlt-Summe gesperrt.")
	hidden_shell.queue_free()
	await process_frame


func _check_math_section(errors: Array[String]) -> void:
	var found_index := -1
	var sections := MathGenerator.get_sections(2)
	for index in sections.size():
		if str((sections[index] as Dictionary).get("id", "")) == "k2_s15":
			found_index = index
			break
	if found_index < 0:
		errors.append("Mathe K2: Abschnitt k2_s15 „Geld bezahlen“ fehlt.")
		return
	var tasks := MathGenerator.generate_section(2, 10, found_index)
	if tasks.size() != 10:
		errors.append("Mathe K2: k2_s15 liefert %d statt 10 Aufgaben." % tasks.size())
	for task in tasks:
		if str(task.get("type", "")) != "money_pay":
			errors.append("Mathe K2: k2_s15 enthält falschen Typ %s." % str(task.get("type", "")))
			break
		if not str(task.get("answer", "")).is_valid_int():
			errors.append("Mathe K2: money_pay-Antwort ist keine Zahl.")
			break
		if bool(task.get("show_paid_total", true)):
			errors.append("Mathe K2: Bezahlt-Summe ist nicht ausgeblendet.")
			break
