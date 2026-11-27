extends SceneTree

# Prüft zwei UI-Details der LessonShell, die reine Szenen-Rauchtests nicht
# abdecken: die ausblendbare Kopfzeile und den zugänglichen Namen von
# Memory-Karten ohne sichtbaren Text.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-ui godot --headless --path . \
#     --script res://tools/check_lesson_ui.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		printerr("check_lesson_ui: LessonShell.tscn lädt nicht.")
		quit(1)
		return
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame

	var toggle := shell.get_node_or_null("TopBar/HBox/HeaderToggle")
	var restore := shell.get_node_or_null("HeaderRestore")
	if toggle == null or restore == null:
		errors.append("Header-Toggle oder Restore-Button fehlt.")
	else:
		shell.call("_on_header_toggle")
		await process_frame
		if shell.get_node("TopBar").visible:
			errors.append("Kopfzeile bleibt beim Ausblenden sichtbar.")
		if not restore.visible:
			errors.append("Restore-Button wird beim Ausblenden nicht sichtbar.")
		shell.call("_on_header_toggle")
		await process_frame
		if not shell.get_node("TopBar").visible:
			errors.append("Kopfzeile bleibt beim Einblenden verborgen.")
		if restore.visible:
			errors.append("Restore-Button bleibt beim Einblenden sichtbar.")

	var memory_task := {
		"type": "memory",
		"prompt": "Memory: Welches Wort passt zum Bild?",
		"choice_language": "de",
		"pairs": [{
			"left": {
				"value": "img_hund",
				"label": "",
				"image": "res://assets/ui/animals/hund.png"
			},
			"right": {
				"value": "Hund",
				"label": "Hund"
			}
		}],
		"answer": "img_hund:Hund"
	}
	shell.call("set_task", memory_task, 0, 10)
	await process_frame
	var cards: Array = shell.get("_match_cards")
	if cards.size() != 2:
		errors.append("Memory-Karten wurden nicht aufgebaut (%d)." % cards.size())
	var image_card: Dictionary = {}
	for card in cards:
		var button := card.get("button") as Button
		if button == null:
			errors.append("Memory-Karte ohne Button.")
			continue
		if button.accessibility_name != "Memory-Karte":
			errors.append("Verdeckte Memory-Karte verrät ihren Inhalt: %s" % button.accessibility_name)
		if str(card.get("value", "")) == "img_hund":
			image_card = card
	if image_card.is_empty():
		errors.append("Bildkarte img_hund nicht gefunden.")
	else:
		shell.call("_reveal_match_card", image_card)
		await process_frame
		var image_button := image_card.get("button") as Button
		if image_button.accessibility_name != "Hund":
			errors.append("Aufgedeckte Bildkarte hat keinen lesbaren Namen: %s" % image_button.accessibility_name)

	var animal_task := {
		"type": "audio",
		"prompt": "Hör zu: Welches Tier macht dieses Geräusch?",
		"animal": "hund",
		"answer": "Hund",
		"choices": [
			{"value": "Hund", "label": "Hund", "image": "res://assets/ui/animals/hund.png"},
			{"value": "Katze", "label": "Katze", "image": "res://assets/ui/animals/katze.png"},
			{"value": "Kuh", "label": "Kuh", "image": "res://assets/ui/animals/kuh.png"},
			{"value": "Ente", "label": "Ente", "image": "res://assets/ui/animals/ente.png"}
		]
	}
	shell.call("set_task", animal_task, 0, 10)
	await process_frame
	var animal_choices: Array = shell.get("_choice_buttons")
	if animal_choices.size() != 4:
		errors.append("Tierstimmen-Aufgabe baut %d statt 4 Antworten auf." % animal_choices.size())
	var animal_actions: Array = shell.get("_action_buttons")
	if animal_actions.is_empty() or str((animal_actions[0] as Button).text) != "Tierstimme anhören":
		errors.append("Tierstimmen-Aufgabe hat keinen „Tierstimme anhören“-Button.")
	shell.call("_play_task_audio")
	await process_frame
	var sfx := root.get_node_or_null("/root/SFXManager")
	if sfx == null:
		errors.append("SFXManager fehlt.")
	else:
		var cache: Dictionary = sfx.get("_cache")
		if not cache.has("animal:hund"):
			errors.append("Tierstimme wurde nicht über SFXManager geladen.")

	shell.queue_free()
	if errors.is_empty():
		print("check_lesson_ui: OK")
		quit(0)
		return
	for message in errors:
		printerr("check_lesson_ui: " + message)
	quit(1)
