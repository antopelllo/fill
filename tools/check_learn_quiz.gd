extends SceneTree

# Prüft den Aufgabentyp Lernkarten-Quiz (learn_quiz):
# - Merksätze werden im Generator-Vorschaubereich angezeigt und sind anhörbar,
# - info_items und info werden zusammengeführt bzw. aufgefangen,
# - leere Merksätze werden bei der Validierung abgelehnt,
# - der Wissen-Kasten in LessonShell zeigt die Merksätze (auch Fallback info).
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-learn-quiz godot --headless --path . \
#     --script res://tools/check_learn_quiz.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var tg_scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if tg_scene == null:
		_fail(["TaskGenerator.tscn lädt nicht."])
		return
	var generator := tg_scene.instantiate()
	root.add_child(generator)
	await process_frame
	await process_frame

	var draft: Dictionary = generator.call("_default_task", "learn_quiz") as Dictionary
	draft["prompt"] = "Was stimmt?"
	draft["choices"] = ["Richtig", "Falsch"]
	draft["answer"] = "Richtig"
	draft["info_title"] = "Forscherwissen"
	draft["info"] = "Merk eins."
	draft["info_items"] = ["Merk eins.", "Merk zwei."]
	generator.set("_draft", draft)
	generator.call("_show_task_editor", "Neue Aufgabe")
	generator.call("_fill_task_form")
	await process_frame
	await process_frame

	var collected: Dictionary = generator.call("_collect_current_task") as Dictionary
	var validation := str(generator.call("_validate_task", collected))
	if not validation.is_empty():
		errors.append("Gültige learn_quiz-Aufgabe wird abgelehnt: " + validation)
	if not (collected.get("info_items", []) is Array) or (collected.get("info_items", []) as Array).size() != 2:
		errors.append("info_items wird nicht gesammelt: %s" % str(collected.get("info_items")))
	if str(collected.get("info", "")) != "Merk eins.":
		errors.append("info wird nicht gesammelt: %s" % str(collected.get("info")))

	var preview := generator.get("_preview_host") as Node
	var preview_text := _collect_text(preview)
	if not preview_text.contains("Forscherwissen") or not preview_text.contains("Merk eins.") or not preview_text.contains("Merk zwei."):
		errors.append("Merksätze fehlen in der Generator-Vorschau: " + preview_text)
	if _find_button(preview, "Merksätze anhören") == null:
		errors.append("Vorlese-Button fehlt in der Generator-Vorschau.")

	var no_facts := draft.duplicate(true)
	no_facts["info"] = ""
	no_facts["info_items"] = []
	if str(generator.call("_validate_task", no_facts)).is_empty():
		errors.append("learn_quiz ohne Merksatz wird nicht abgelehnt.")

	# Nur info_items ausgefüllt -> info wird für Export/Validator ergänzt.
	var only_items: Dictionary = generator.call("_default_task", "learn_quiz") as Dictionary
	only_items["prompt"] = "Was stimmt?"
	only_items["choices"] = ["Richtig", "Falsch"]
	only_items["answer"] = "Richtig"
	only_items["info"] = ""
	only_items["info_items"] = ["Nur Zeile eins.", "Nur Zeile zwei."]
	generator.set("_draft", only_items)
	generator.call("_fill_task_form")
	await process_frame
	var normalized: Dictionary = generator.call("_collect_current_task") as Dictionary
	if str(normalized.get("info", "")).strip_edges().is_empty():
		errors.append("info wird nicht aus info_items ergänzt.")
	if str(generator.call("_validate_task", normalized)).contains("Merksatz"):
		errors.append("normalisierte learn_quiz-Aufgabe wird als merksatzlos abgelehnt.")

	generator.queue_free()
	await process_frame

	# LessonShell: Wissen-Kasten mit Merksätzen und Fallback.
	var shell_scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if shell_scene == null:
		errors.append("LessonShell.tscn lädt nicht.")
	else:
		var shell := shell_scene.instantiate()
		root.add_child(shell)
		shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		await process_frame
		await process_frame
		shell.call("setup", {"id": "fill_sachunterricht", "display_name": "Sachunterricht"})
		var task := {
			"type": "learn_quiz",
			"prompt": "Was stimmt?",
			"spoken": "Was stimmt?",
			"info_title": "Forscherwissen",
			"info": "Merk eins.",
			"info_items": ["Merk eins.", "Merk zwei."],
			"choices": ["Richtig", "Falsch"],
			"answer": "Richtig"
		}
		shell.call("set_task", task, 0, 1)
		await process_frame
		await process_frame
		var knowledge := shell.get("_knowledge_button") as Button
		if knowledge == null or not knowledge.visible:
			errors.append("Wissen-Button fehlt oder ist unsichtbar.")
		else:
			if knowledge.icon == null or knowledge.icon.resource_path != "res://assets/ui/icon_wissen_gezeichnet.png":
				errors.append("Wissen-Button nutzt nicht das handgezeichnete Buch-Icon.")
			if knowledge.texture_filter != CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS:
				errors.append("Wissen-Buch-Icon wird nicht linear mit Mipmaps gefiltert.")
			knowledge.pressed.emit()
			await process_frame
			await process_frame
			var popup := shell.get("_knowledge_popup") as Control
			var popup_text := _collect_text(popup)
			if not popup_text.contains("Forscherwissen") or not popup_text.contains("Merk eins.") or not popup_text.contains("Merk zwei."):
				errors.append("Merksätze fehlen im Wissen-Kasten: " + popup_text)
			if _find_button(popup, "Alle Merksätze anhören") == null:
				errors.append("Button „Alle Merksätze anhören“ fehlt.")
			if _find_button(popup, "Merk eins.") == null or _find_button(popup, "Merk zwei.") == null:
				errors.append("Einzelne Merksatz-Buttons fehlen.")
			shell.call("_close_knowledge_popup")
			await process_frame
		# Fallback: info_items enthält nur Leerzeichen, info hat Text.
		var fallback_task := task.duplicate(true)
		fallback_task["info_title"] = "Wissen"
		fallback_task["info_items"] = ["", "   "]
		fallback_task["info"] = "Nur der Merksatz."
		shell.call("set_task", fallback_task, 0, 1)
		await process_frame
		var fallback_facts: Array = shell.call("_knowledge_facts") as Array
		if fallback_facts.size() != 1 or str(fallback_facts[0]) != "Nur der Merksatz.":
			errors.append("Fallback auf info bei leeren info_items funktioniert nicht: %s" % str(fallback_facts))
		shell.call("_open_knowledge_popup")
		await process_frame
		var fallback_popup := shell.get("_knowledge_popup") as Control
		if not _collect_text(fallback_popup).contains("Nur der Merksatz."):
			errors.append("Fallback-Merksatz fehlt im Wissen-Kasten.")
		shell.call("_close_knowledge_popup")
		shell.queue_free()
		await process_frame

	if errors.is_empty():
		print("check_learn_quiz: OK (Vorschau, Fallback, Validierung, Wissen-Kasten)")
		quit(0)
		return
	_fail(errors)


func _collect_text(node: Node) -> String:
	if node == null:
		return ""
	var text := ""
	if node is Label:
		text += str((node as Label).text) + "\n"
	elif node is Button:
		text += str((node as Button).text) + "\n"
	for child in node.get_children():
		text += _collect_text(child)
	return text


func _find_button(node: Node, text_part: String) -> Button:
	if node == null:
		return null
	if node is Button and str((node as Button).text).contains(text_part):
		return node as Button
	for child in node.get_children():
		var found := _find_button(child, text_part)
		if found != null:
			return found
	return null


func _fail(errors: Array[String]) -> void:
	for message in errors:
		printerr("check_learn_quiz: " + message)
	quit(1)
