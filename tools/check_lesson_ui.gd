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

	if shell.get_node_or_null("GoalBar") != null:
		errors.append("LessonShell: untere Übungsziel-Leiste ist noch vorhanden.")

	var bubble := shell.get_node_or_null("Main/HBox/MascotColumn/SpeechBubble") as PanelContainer
	var tail := shell.get_node_or_null("Main/HBox/MascotColumn/SpeechBubble/Tail") as Polygon2D
	if bubble == null or tail == null:
		errors.append("LessonShell: Sprechblasen-Zipfel fehlt.")
	else:
		shell.call("_position_speech_tail")
		await process_frame
		var expected_tail := Vector2(bubble.size.x * 0.5, bubble.size.y - 1.0)
		if tail.position.distance_to(expected_tail) > 1.0:
			errors.append("LessonShell: Sprechblasen-Zipfel sitzt nicht unten mittig (%s statt %s)." % [str(tail.position), str(expected_tail)])
		var points_down := false
		for point in tail.polygon:
			if point.y > 8.0:
				points_down = true
				break
		if not points_down:
			errors.append("LessonShell: Sprechblasen-Zipfel zeigt nicht nach unten zu Fill.")
		if tail.color != Color(0.867, 0.957, 0.969, 1):
			errors.append("LessonShell: Sprechblasen-Zipfel hat nicht die Sprechblasenfarbe.")

	# Aufgabenfeld im Heft-Look (Karopapier-Zettel).
	if shell.get_node_or_null("Main/HBox/TaskColumn/TaskCard/PaperBack") == null:
		errors.append("LessonShell: Aufgabenfeld ist kein Karopapier-Zettel (GameCard.PaperBack).")

	var save_manager := root.get_node_or_null("/root/SaveManager")
	var coin_pill := shell.get_node_or_null("TopBar/HBox/CoinPill") as Control
	if save_manager != null and coin_pill != null:
		save_manager.call("set_minigames_enabled", false)
		shell.call("_on_coins_changed", 3)
		if coin_pill.visible:
			errors.append("LessonShell: Münzanzeige bleibt bei ausgeschalteten Mini-Spielen sichtbar.")
		save_manager.call("set_minigames_enabled", true)
		shell.call("_on_coins_changed", 3)
		if not coin_pill.visible:
			errors.append("LessonShell: Münzanzeige bleibt nach dem Einschalten der Mini-Spiele verborgen.")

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

	var sound_task := {
		"type": "audio",
		"prompt": "Hör zu: Welches Bild passt zu diesem Geräusch?",
		"animal": "auto",
		"answer": "Auto",
		"choices": [
			{"value": "Auto", "label": "Auto", "image": "res://assets/ui/pictures/dinge/auto.png"},
			{"value": "Fahrrad", "label": "Fahrrad", "image": "res://assets/ui/pictures/dinge/fahrrad.png"},
			{"value": "Schiff", "label": "Schiff", "image": "res://assets/ui/pictures/dinge/schiff.png"},
			{"value": "Ball", "label": "Ball", "image": "res://assets/ui/pictures/dinge/ball.png"}
		]
	}
	shell.call("set_task", sound_task, 0, 10)
	await process_frame
	var sound_actions: Array = shell.get("_action_buttons")
	if sound_actions.is_empty() or str((sound_actions[0] as Button).text) != "Geräusch anhören":
		errors.append("Geräusch-Aufgabe hat keinen „Geräusch anhören“-Button.")
	shell.call("_play_task_audio")
	await process_frame
	if sfx != null:
		var cache_after: Dictionary = sfx.get("_cache")
		if not cache_after.has("animal:auto"):
			errors.append("Geräusch 'auto' wurde nicht über SFXManager geladen.")

	var word_audio_task := {
		"type": "audio",
		"prompt": "Welches Wort hörst du?",
		"spoken": "spielen",
		"language": "de",
		"choice_language": "de",
		"choices": ["Stern", "spielen", "Schule"],
		"answer": "spielen"
	}
	shell.call("set_task", word_audio_task, 0, 10)
	await process_frame
	var word_audio_found := false
	for action in shell.get("_action_buttons"):
		if action is Button and str((action as Button).text) == "Wort anhören":
			word_audio_found = true
			break
	if not word_audio_found:
		errors.append("Wort-Audio-Aufgabe hat keinen „Wort anhören“-Button.")
	var word_choices: Array = shell.get("_choice_buttons")
	if word_choices.size() != 3:
		errors.append("Wort-Audio-Aufgabe baut %d statt 3 Antworten auf." % word_choices.size())

	var word_drag_task := {
		"type": "drag",
		"prompt": "Welches Wort hörst du? Ziehe es in das Feld.",
		"spoken": "Stern",
		"language": "de",
		"choice_language": "de",
		"choices": ["Schule", "Stern", "spielen"],
		"answer": "Stern"
	}
	shell.call("set_task", word_drag_task, 0, 10)
	await process_frame
	var word_drag_found := false
	for action in shell.get("_action_buttons"):
		if action is Button and str((action as Button).text) == "Wort anhören":
			word_drag_found = true
			break
	if not word_drag_found:
		errors.append("Wort-Drag-Aufgabe hat keinen „Wort anhören“-Button.")

	var tip_task := {
		"type": "choice",
		"prompt": "Was ist richtig?",
		"choices": ["A", "B"],
		"answer": "A"
	}
	shell.call("set_task", tip_task, 0, 10)
	await process_frame
	shell.call("_on_hint_pressed")
	await process_frame
	await process_frame
	var tip_bubble := shell.get("_speech_bubble_panel") as Control
	var tip_button := shell.get("_hint_button") as Control
	if tip_bubble != null and tip_button != null:
		if tip_bubble.get_global_rect().intersects(tip_button.get_global_rect()):
			errors.append("Tipp-Text überdeckt den Tipp-Button.")
		if tip_bubble.size.y > 220.0:
			errors.append("Tipp-Text wird zu hoch (%d px)." % int(tip_bubble.size.y))

	var order_task := {
		"type": "order",
		"prompt": "Bringe die Kacheln in die richtige Reihenfolge.",
		"tiles": ["Eins", "Zwei", "Drei"],
		"joiner": " → ",
		"answer": "Eins → Zwei → Drei"
	}
	shell.call("set_task", order_task, 0, 10)
	await process_frame
	await process_frame
	var order_tiles: Array = shell.get("_order_tiles")
	if order_tiles.size() != 3:
		errors.append("Order-Aufgabe baut %d statt 3 Kacheln auf." % order_tiles.size())
	elif order_tiles.size() >= 2:
		var first_y := (order_tiles[0] as Control).global_position.y
		for index in range(1, order_tiles.size()):
			if absf((order_tiles[index] as Control).global_position.y - first_y) > 2.0:
				errors.append("Order-Kacheln liegen untereinander statt nebeneinander.")
				break

	var story_task := {
		"type": "story",
		"prompt": "Ordne von oben nach unten.",
		"cards": [
			{"value": "Hut", "label": "Hut", "image": "res://assets/ui/pictures/dinge/hut.png"},
			{"value": "Jacke", "label": "Jacke", "image": "res://assets/ui/pictures/dinge/jacke.png"},
			{"value": "Hose", "label": "Hose", "image": "res://assets/ui/pictures/dinge/hose.png"},
		],
		"answer": "Hut>Jacke>Hose|"
	}
	var story_cards: Array = []
	for attempt in 8:
		shell.call("set_task", story_task, 0, 10)
		await process_frame
		await process_frame
		story_cards = shell.get("_story_cards")
		if story_cards.size() != 3:
			errors.append("Story-Aufgabe baut %d statt 3 Karten auf." % story_cards.size())
			break
		var input_values: Array[String] = []
		for card in story_task["cards"]:
			input_values.append(str(card.get("value", "")))
		var shuffled := false
		for index in story_cards.size():
			if str(story_cards[index].get("value", "")) != input_values[index]:
				shuffled = true
				break
		if shuffled:
			break
	if story_cards.size() == 3:
		for index in story_cards.size():
			var story_card: Dictionary = story_cards[index]
			var story_button := story_card.get("button") as Button
			var story_badge := story_card.get("badge") as Label
			if story_button == null or story_badge == null:
				errors.append("Story-Karte %d hat keinen Button oder kein Badge." % index)
				continue
			story_button.emit_signal("pressed")
			await process_frame
			var story_order: Array = shell.get("_story_order")
			if story_order.is_empty() or int(story_order.back()) != index:
				errors.append("Story-Karte %d wurde einem falschen Index zugeordnet." % index)
			if story_badge.text != str(index + 1):
				errors.append("Story-Karte %d zeigt Nummer „%s“ statt %d." % [
					index, story_badge.text, index + 1
				])

	var listening_drag := {
		"type": "drag",
		"prompt": "Welches Wort hörst du? Ziehe es in das Feld.",
		"spoken": "Stern",
		"choice_language": "de",
		"answer": "Stern",
		"choices": ["Schule", "Stern", "spielen"]
	}
	shell.call("set_task", listening_drag, 0, 10)
	await process_frame
	if str(shell.call("_spoken_target")) != "Stern":
		errors.append("Hör-Drag-Aufgabe erkennt das gesprochene Ziel nicht.")
	var drag_audio := false
	for action in shell.get("_action_buttons"):
		if action is Button and str((action as Button).text) == "Wort anhören":
			drag_audio = true
			break
	if not drag_audio:
		errors.append("Hör-Drag-Aufgabe hat keinen „Wort anhören“-Button.")
	var drag_speech := str(shell.call("_speech_text"))
	if not drag_speech.contains("Stern"):
		errors.append("Vorlesen der Hör-Drag-Aufgabe enthält das Zielwort nicht.")
	var drag_hint := str(shell.call("_hint_text"))
	if drag_hint.contains("Anfang gehört") or not drag_hint.contains("ziehe"):
		errors.append("Drag-Tipp verweist aufs Sortieren statt aufs Ziehen.")

	var listening_choice := {
		"type": "choice",
		"prompt": "Listen and choose the correct picture.",
		"spoken": "cat",
		"spoken_language": "en",
		"choice_language": "en",
		"answer": "cat",
		"choices": [
			{"value": "cat", "label": "cat", "image": "res://assets/ui/animals/katze.png"},
			{"value": "dog", "label": "dog", "image": "res://assets/ui/animals/hund.png"},
		]
	}
	shell.call("set_task", listening_choice, 0, 10)
	await process_frame
	var choice_audio := false
	for action in shell.get("_action_buttons"):
		if action is Button and str((action as Button).text) == "Listen":
			choice_audio = true
			break
	if not choice_audio:
		errors.append("Englische Hör-Auswahl hat keinen „Listen“-Button.")

	var plain_drag := {
		"type": "drag",
		"prompt": "Ziehe das richtige Wort in die Lücke: Der Hund ___ laut.",
		"spoken": "Ziehe das richtige Wort in die Lücke: Der Hund ___ laut.",
		"choice_language": "de",
		"answer": "bellt",
		"choices": ["bellt", "schläft", "fliegt"]
	}
	shell.call("set_task", plain_drag, 0, 10)
	await process_frame
	var plain_hint := str(shell.call("_hint_text"))
	if plain_hint.contains("Anfang gehört") or not plain_hint.contains("ziehe"):
		errors.append("Normaler Drag-Tipp ist nicht aufgabenbezogen.")

	shell.set("_subject", {"id": "fill_math"})
	var count_task := {
		"type": "visual_numpad",
		"prompt": "Wie viele Zitronen sind es?",
		"spoken": "Wie viele Zitronen sind es?",
		"answer": "3",
		"icon": "res://assets/ui/icon_lemon.png",
		"left": 3,
		"right": 0,
		"operator": "",
		"unit_singular": "Zitrone",
		"unit_plural": "Zitronen"
	}
	shell.call("set_task", count_task, 0, 10)
	await process_frame
	var count_marks: Array = []
	for action in shell.get("_action_buttons"):
		if action is Button and (action as Button).toggle_mode:
			count_marks.append(action)
	if count_marks.size() != 3:
		errors.append("Zählaufgabe baut %d statt 3 Abstreich-Marken auf." % count_marks.size())
	else:
		var first_mark := count_marks[0] as Button
		if first_mark == null or not first_mark.toggle_mode:
			errors.append("Abstreich-Marke ist kein umschaltbarer Button.")
		elif first_mark.get_child_count() < 2 or not (first_mark.get_child(1) is Line2D):
			errors.append("Abstreich-Marke hat keinen Streich-Strich.")
		else:
			first_mark.button_pressed = true
			await process_frame
			if not (first_mark.get_child(1) as Line2D).visible:
				errors.append("Abstreich-Strich wird beim Antippen nicht sichtbar.")
	var count_hint := str(shell.call("_hint_text"))
	if not count_hint.contains("streiche sie ab"):
		errors.append("Zählaufgabe nennt das Abstreichen nicht im Tipp.")
	var word_task := {
		"type": "numpad",
		"prompt": "Mia hat 3 Äpfel. Wie viele Äpfel hat sie?",
		"answer": "3"
	}
	shell.call("set_task", word_task, 0, 10)
	await process_frame
	var word_hint := str(shell.call("_hint_text"))
	if word_hint.contains("abstreichen"):
		errors.append("Textaufgabe ohne Bilder verweist aufs Abstreichen.")

	var sort_task := {
		"type": "sort_bins",
		"prompt": "Sortiere: stimmt oder stimmt nicht?",
		"bins": [
			{"id": "stimmt", "label": "stimmt"},
			{"id": "stimmt_nicht", "label": "stimmt nicht"}
		],
		"tiles": [
			{"value": "A", "label": "A", "bin": "stimmt"},
			{"value": "B", "label": "B", "bin": "stimmt"},
			{"value": "C", "label": "C", "bin": "stimmt"},
			{"value": "D", "label": "D", "bin": "stimmt_nicht"},
			{"value": "E", "label": "E", "bin": "stimmt_nicht"}
		],
		"answer": "stimmt:A,B,C|stimmt_nicht:D,E"
	}
	var sort_shuffled := false
	for attempt in 8:
		shell.call("set_task", sort_task, 0, 10)
		await process_frame
		await process_frame
		var sort_tiles: Array = shell.get("_sort_tiles")
		if sort_tiles.size() != 5:
			errors.append("Sortier-Aufgabe baut %d statt 5 Kacheln auf." % sort_tiles.size())
			break
		var sort_values: Array[String] = []
		for sort_tile in sort_tiles:
			sort_values.append(str(sort_tile.get("value", "")))
		if " ".join(sort_values) != "A B C D E":
			sort_shuffled = true
			break
	if not sort_shuffled:
		errors.append("Sortier-Kacheln werden nicht gemischt.")
	if not LessonAnswerCheck.is_correct("stimmt:C,A,B|stimmt_nicht:E,D", sort_task):
		errors.append("Sortier-Antwort ist von der Kachelreihenfolge abhängig.")
	if LessonAnswerCheck.is_correct("stimmt:A,B,D|stimmt_nicht:C,E", sort_task):
		errors.append("Falsch einsortierte Kachel wird als richtig gewertet.")

	shell.queue_free()
	if errors.is_empty():
		print("check_lesson_ui: OK")
		quit(0)
		return
	for message in errors:
		printerr("check_lesson_ui: " + message)
	quit(1)
