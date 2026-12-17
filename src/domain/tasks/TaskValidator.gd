class_name TaskValidator
extends RefCounted

static func validate_size_tap(task: Dictionary) -> String:
	var shape := str(task.get("shape", "dot")).to_lower()
	if shape != "dot" and shape != "bar" and shape != "ring" and shape != "image":
		return "Größen tippen: Bitte eine Form wählen."
	var target := str(task.get("target", "largest")).to_lower()
	if target != "smallest" and target != "largest" and target != "thinnest" and target != "thickest":
		return "Größen tippen: Bitte ein Ziel wählen."
	if (shape == "dot" or shape == "image") and target != "smallest" and target != "largest":
		return "Punkte und Bilder unterstützen nur „größte“ oder „kleinste“."
	if (shape == "bar" or shape == "ring") and target != "thinnest" and target != "thickest":
		return "Balken und Ringe unterstützen nur „dickste“ oder „dünnste“."
	var items_value: Variant = task.get("items", [])
	if not (items_value is Array) or (items_value as Array).size() < 4 or (items_value as Array).size() > 12:
		return "Größen tippen: Bitte 4 bis 12 Formen anlegen."
	var items := items_value as Array
	var ids := {}
	var values: Array[float] = []
	var rects: Array[Rect2] = []
	for raw_item in items:
		if not (raw_item is Dictionary):
			return "Größen tippen: Jede Form muss ein JSON-Objekt sein."
		var item := raw_item as Dictionary
		var item_id := str(item.get("id", "")).strip_edges()
		if item_id.is_empty():
			return "Größen tippen: Jede Form braucht eine ID."
		if ids.has(item_id):
			return "Größen tippen: Die IDs müssen eindeutig sein."
		ids[item_id] = true
		if not item.has("x") or not item.has("y"):
			return "Größen tippen: Jede Form braucht x und y."
		match shape:
			"bar":
				var width := float(item.get("w", 0.0))
				var height := float(item.get("h", 0.0))
				if width < 40.0 or width > 560.0 or height < 3.0 or height > 40.0:
					return "Größen tippen: Balken brauchen w zwischen 40 und 560 und h zwischen 3 und 40."
				values.append(height)
			"ring":
				var radius := float(item.get("r", 0.0))
				var thickness := float(item.get("t", 0.0))
				if radius < 10.0 or radius > 55.0 or thickness < 2.0 or thickness > 30.0:
					return "Größen tippen: Ringe brauchen r zwischen 10 und 55 und t zwischen 2 und 30."
				values.append(thickness)
			"image":
				var image_size := float(item.get("size", 0.0))
				if image_size < 20.0 or image_size > 130.0:
					return "Größen tippen: Bilder brauchen eine Größe zwischen 20 und 130."
				values.append(image_size)
			_:
				var dot_size := float(item.get("size", 0.0))
				if dot_size < 6.0 or dot_size > 48.0:
					return "Größen tippen: Punkte brauchen eine Größe zwischen 6 und 48."
				values.append(dot_size)
		var rect := TaskAnswerCalculator.size_tap_hit_rect(item, shape)
		if rect.position.x < 0.0 or rect.position.y < 0.0 or rect.end.x > 620.0 or rect.end.y > 360.0:
			return "Größen tippen: Eine Form ragt aus dem Spielfeld."
		rects.append(rect)
	var extreme := values[0]
	for value in values:
		if target == "smallest" or target == "thinnest":
			extreme = minf(extreme, value)
		else:
			extreme = maxf(extreme, value)
	if values.count(extreme) != 1:
		return "Größen tippen: Die Zielform muss die einzige mit dieser Größe sein."
	for first in range(rects.size()):
		for second in range(first + 1, rects.size()):
			if rects[first].intersects(rects[second]):
				return "Größen tippen: Die Formen dürfen sich nicht überlappen."
	var answer := str(task.get("answer", "")).strip_edges()
	if answer != TaskAnswerCalculator.size_tap_answer(task):
		return "Größen tippen: Die Lösung passt nicht zur Zielform."
	return ""


static func validate(task: Dictionary) -> String:
	var type_id := str(task.get("type", "choice"))
	if task.has("scratchpad") and typeof(task.get("scratchpad")) != TYPE_BOOL:
		return "Die Notizblatt-Option muss wahr oder falsch sein."
	var prompt_text := str(task.get("prompt", "")).strip_edges()
	var prompt_lower := prompt_text.to_lower()
	var spoken_text := str(task.get("spoken", "")).strip_edges()
	var animal_id := str(task.get("animal", "")).strip_edges()
	var audio_ref := str(task.get("audio_path", task.get("audio", ""))).strip_edges()
	var has_context := false
	for key in ["passage", "context", "info", "explanation", "command", "prompt_image"]:
		if not str(task.get(key, "")).strip_edges().is_empty():
			has_context = true
			break
	if prompt_text.is_empty():
		return "Bitte einen Aufgabentext eingeben."
	var generic_prompts := [
		"wähle die richtige antwort.",
		"ziehe das richtige wort in das feld.",
		"ziehe die richtige antwort in das feld.",
		"choose the correct answer.",
		"drag the correct answer.",
		"drag the correct picture.",
		"drücke auf die richtige farbe.",
		"tap the correct color.",
	]
	if prompt_lower in generic_prompts:
		return "Der Aufgabentext ist nur eine allgemeine Anweisung. Bitte die eigentliche Frage ergänzen."
	if type_id == "teach_fill" and prompt_lower in ["welches wort passt?", "was passt?"] and not has_context:
		return "Bitte einen Satz oder eine Erklärung angeben, zu dem das Wort passt."
	var listening := false
	for cue in ["welches wort hörst du", "welches geräusch hörst du", "hör zu", "höre zu", "listen", "hear", "sound"]:
		if prompt_lower.contains(cue):
			listening = true
			break
	var instruction_like := false
	for prefix in ["hör", "hoer", "listen", "choose", "drag", "wähle", "waehle", "tippe", "drücke", "druecke"]:
		if spoken_text.to_lower().begins_with(prefix):
			instruction_like = true
			break
	var answer_text := str(task.get("answer", "")).strip_edges().to_lower()
	var spoken_is_answer := not spoken_text.is_empty() and spoken_text.to_lower() == answer_text
	if listening and type_id in ["choice", "drag"] and animal_id.is_empty() and audio_ref.is_empty():
		if spoken_text.is_empty() or spoken_text.to_lower() == prompt_lower or (instruction_like and not spoken_is_answer):
			return "Bitte das gesprochene Zielwort eintragen, das vorgelesen werden soll."
	if type_id == "audio" and animal_id.is_empty() and audio_ref.is_empty():
		if spoken_text.is_empty() or spoken_text.to_lower() == prompt_lower or (instruction_like and not spoken_is_answer):
			return "Bitte ein Tiergeräusch, eine Audiodatei oder ein gesprochenes Zielwort angeben."
	if not animal_id.is_empty() and not AnimalSounds.has_sound(animal_id):
		return "Das gewählte Geräusch ist unbekannt."
	var choices_value: Variant = task.get("choices", [])
	var choices: Array = choices_value as Array if choices_value is Array else []
	match type_id:
		"color_choice":
			if choices.size() < 2:
				return "Bitte mindestens zwei Farben anlegen."
			if choices.size() > 12:
				return "Bitte höchstens zwölf Farben anlegen."
			var color_answer := str(task.get("answer", "")).strip_edges().to_lower()
			var color_found := false
			var seen_colors: Dictionary = {}
			for raw_choice in choices:
				if not (raw_choice is Dictionary):
					return "Jede Farbe braucht Name und Hex-Farbwert."
				var color_choice := raw_choice as Dictionary
				var color_label := str(color_choice.get("label", color_choice.get("value", ""))).strip_edges()
				var color_value := str(color_choice.get("value", color_label)).strip_edges()
				var color_hex := str(color_choice.get("color", "")).strip_edges()
				if color_label.is_empty() or color_value.is_empty():
					return "Bitte jede Farbe benennen."
				if not Color.html_is_valid(color_hex):
					return "Farbe „%s“ hat keinen gültigen Hex-Wert (z. B. #E53935)." % color_label
				if seen_colors.has(color_hex.to_upper()):
					return "Bitte keine Farbe doppelt anlegen."
				seen_colors[color_hex.to_upper()] = true
				if color_value.to_lower() == color_answer or color_label.to_lower() == color_answer:
					color_found = true
			if not color_found:
				return "Die richtige Farbe muss als Antwort markiert sein."
		"choice", "audio", "drag", "teach_fill", "learn_quiz":
			if choices.size() < 2:
				return "Bitte mindestens zwei Antwortmöglichkeiten anlegen."
			var answer := str(task.get("answer", "")).strip_edges().to_lower()
			var found := false
			for raw_choice in choices:
				if raw_choice is Dictionary:
					if str((raw_choice as Dictionary).get("value", "")).strip_edges().to_lower() == answer:
						found = true
						break
				elif str(raw_choice).strip_edges().to_lower() == answer:
					found = true
					break
			if not found:
				return "Die richtige Antwort muss eine der Antwortmöglichkeiten sein."
			if type_id == "learn_quiz" and TaskDefaults.learn_quiz_facts(task).is_empty():
				return "Bitte mindestens einen Merksatz eintragen."
		"visual_choice":
			if choices.size() < 2:
				return "Bitte mindestens zwei Zahlen als Antwortmöglichkeiten anlegen."
			var vc_answer := str(task.get("answer", "")).strip_edges().to_lower()
			var vc_operator := str(task.get("operator", "+")).strip_edges()
			if vc_operator not in ["+", "-", "?", ""]:
				return "Das Rechenzeichen muss +, -, ? oder leer sein."
			var vc_found := false
			for raw_choice in choices:
				var vc_value := ""
				var vc_label := ""
				if raw_choice is Dictionary:
					var vc_choice := raw_choice as Dictionary
					vc_value = str(vc_choice.get("value", vc_choice.get("label", ""))).strip_edges()
					vc_label = str(vc_choice.get("label", vc_value)).strip_edges()
					if not str(vc_choice.get("image", "")).strip_edges().is_empty() or not str(vc_choice.get("color", "")).strip_edges().is_empty():
						return "Bei „Bilder + Auswahl“ bitte Zahlen als Antworten verwenden, keine Bilder oder Farbfelder."
				else:
					vc_value = str(raw_choice).strip_edges()
					vc_label = vc_value
				if vc_value.is_empty() and vc_label.is_empty():
					return "Bitte keine leere Antwortmöglichkeit anlegen."
				if vc_operator != "?" and not vc_value.is_valid_int() and not vc_label.is_valid_int():
					return "Bei „Bilder + Auswahl“ bitte Zahlen als Antwortmöglichkeiten eintragen (oder ? für Vergleichsaufgaben)."
				if vc_value.to_lower() == vc_answer or vc_label.to_lower() == vc_answer:
					vc_found = true
			if not vc_found:
				return "Die richtige Zahl muss eine der Antwortmöglichkeiten sein."
		"size_tap":
			var size_tap_error := validate_size_tap(task)
			if not size_tap_error.is_empty():
				return size_tap_error
		"order":
			var tiles_value: Variant = task.get("tiles", [])
			if not (tiles_value is Array) or (tiles_value as Array).size() < 2:
				return "Bitte mindestens zwei Kacheln anlegen."
		"match_pairs", "memory":
			var pairs_value: Variant = task.get("pairs", [])
			if not (pairs_value is Array) or (pairs_value as Array).is_empty():
				return "Bitte mindestens ein Paar anlegen."
		"sort_bins":
			var bins_value: Variant = task.get("bins", [])
			var sort_tiles: Variant = task.get("tiles", [])
			if not (bins_value is Array) or (bins_value as Array).is_empty():
				return "Bitte mindestens einen Korb anlegen."
			if not (sort_tiles is Array) or (sort_tiles as Array).is_empty():
				return "Bitte mindestens eine Karte anlegen."
		"scene_tap":
			var items_value: Variant = task.get("items", [])
			var scene_image := str(task.get("scene_image", ""))
			if (not (items_value is Array) or (items_value as Array).is_empty()) and scene_image.is_empty():
				return "Bitte Bilder oder ein Szenenbild angeben."
			if items_value is Array and not (items_value as Array).is_empty():
				var scene_answer := str(task.get("answer", ""))
				var scene_found := false
				for raw_item in (items_value as Array):
					if raw_item is Dictionary and str((raw_item as Dictionary).get("id", "")) == scene_answer:
						scene_found = true
						break
				if not scene_found:
					return "Bitte beim richtigen Bild „richtig“ markieren."
		"story":
			var cards_value: Variant = task.get("cards", [])
			if not (cards_value is Array) or (cards_value as Array).size() < 2:
				return "Bitte mindestens zwei Geschichten-Karten anlegen."
			var questions_value: Variant = task.get("questions", [])
			if questions_value is Array:
				for raw_question in (questions_value as Array):
					if not (raw_question is Dictionary):
						continue
					var question := raw_question as Dictionary
					var question_choices: Variant = question.get("choices", [])
					var question_answer := str(question.get("answer", "")).strip_edges()
					if not (question_choices is Array) or (question_choices as Array).is_empty():
						return "Bitte zu jeder Geschichte-Frage Antworten anlegen."
					if question_answer.is_empty() or not (question_choices as Array).has(question_answer):
						return "Bitte bei jeder Geschichte-Frage die richtige Antwort angeben."
		"spot_error":
			var tokens_value: Variant = task.get("tokens", [])
			var fixes_value: Variant = task.get("fix_choices", [])
			if not (tokens_value is Array) or (tokens_value as Array).is_empty():
				return "Bitte den Satz eintragen."
			if not (fixes_value is Array) or (fixes_value as Array).is_empty():
				return "Bitte die richtige Korrektur eintragen."
			var wrong_index := int(task.get("wrong_index", -1))
			if wrong_index < 0 or wrong_index >= (tokens_value as Array).size():
				return "Bitte das falsche Wort auswählen."
			var fix_answer := TaskAnswerCalculator.spot_fix_answer(task)
			if fix_answer.is_empty():
				return "Bitte die richtige Korrektur eintragen."
			if not (fixes_value as Array).has(fix_answer):
				return "Die richtige Korrektur muss unter den Vorschlägen sein."
			var expected_answer := "%d:%s" % [wrong_index, fix_answer]
			if str(task.get("answer", "")).strip_edges() != expected_answer:
				return "Die Lösung passt nicht zu Wort und Korrektur."
		"number_line":
			if int(task.get("max", 0)) <= int(task.get("min", 0)):
				return "Das Maximum muss größer als das Minimum sein."
		"balance":
			var weights_value: Variant = task.get("weights", [])
			if not (weights_value is Array) or (weights_value as Array).is_empty():
				return "Bitte mindestens ein Gewicht angeben."
		"bar_model":
			var parts_value: Variant = task.get("parts", [])
			if not (parts_value is Array) or (parts_value as Array).size() < 2:
				return "Bitte mindestens zwei Teile angeben."
			var unknown := int(task.get("unknown", -1))
			if unknown < 0 or unknown >= (parts_value as Array).size():
				return "Der unbekannte Teil liegt außerhalb des Balkens."
			var bar_choices: Variant = task.get("choices", [])
			if not (bar_choices is Array) or (bar_choices as Array).is_empty():
				return "Bitte Antwortmöglichkeiten für den Balken angeben."
			var bar_answer := str(task.get("answer", "")).strip_edges().to_lower()
			var bar_found := false
			for raw_choice in (bar_choices as Array):
				if str(raw_choice).strip_edges().to_lower() == bar_answer:
					bar_found = true
					break
			if not bar_found:
				return "Die richtige Antwort muss eine der Balken-Antworten sein."
		"clock_set":
			var clock_hour := int(task.get("hour", 0))
			var clock_minute := int(task.get("minute", 0))
			if clock_hour < 0 or clock_hour > 23:
				return "Die Stunde muss zwischen 0 und 23 liegen."
			if clock_minute < 0 or clock_minute > 55 or clock_minute % 5 != 0:
				return "Die Minute muss ein 5er-Schritt zwischen 0 und 55 sein."
		"money_pay":
			var coins_value: Variant = task.get("coins", [])
			if int(task.get("price_cents", 0)) <= 0:
				return "Bitte einen Preis größer als 0 Euro eintragen."
			if not (coins_value is Array) or (coins_value as Array).is_empty():
				return "Bitte mindestens eine Münze angeben."
		"trace":
			var waypoints_value: Variant = task.get("waypoints", [])
			if not (waypoints_value is Array) or (waypoints_value as Array).size() < 2:
				return "Bitte mindestens zwei Wegpunkte angeben."
		"tap_rhythm":
			if int(task.get("taps", 0)) < 1:
				return "Bitte mindestens eine Silbe angeben."
		"experiment":
			var predict_value: Variant = task.get("predict_choices", [])
			var explain_value: Variant = task.get("explain_choices", [])
			if not (predict_value is Array) or (predict_value as Array).is_empty():
				return "Bitte mindestens eine Vermutung anlegen."
			if not (explain_value is Array) or (explain_value as Array).is_empty():
				return "Bitte mindestens eine Erklärung anlegen."
			if not (predict_value as Array).has(str(task.get("predict_answer", ""))):
				return "Die richtige Vermutung muss oben vorkommen."
			if not (explain_value as Array).has(str(task.get("explain_answer", ""))):
				return "Die richtige Erklärung muss oben vorkommen."
		"scenario":
			var steps_value: Variant = task.get("steps", [])
			if not (steps_value is Array) or (steps_value as Array).is_empty():
				return "Bitte mindestens einen Schritt anlegen."
			for raw_step in (steps_value as Array):
				if not (raw_step is Dictionary):
					continue
				var step := raw_step as Dictionary
				var step_choices: Variant = step.get("choices", [])
				var step_answer := str(step.get("answer", "")).strip_edges()
				if not (step_choices is Array) or (step_choices as Array).is_empty():
					return "Bitte zu jedem Schritt Antworten anlegen."
				if step_answer.is_empty() or not (step_choices as Array).has(step_answer):
					return "Bitte bei jedem Schritt die richtige Antwort angeben."
		"source_check":
			var criteria_value: Variant = task.get("criteria", [])
			if not (criteria_value is Array) or (criteria_value as Array).is_empty():
				return "Bitte mindestens ein Prüfkriterium anlegen."
			var has_correct := false
			for raw_criterion in (criteria_value as Array):
				if raw_criterion is Dictionary and bool((raw_criterion as Dictionary).get("correct", false)):
					has_correct = true
					break
			if not has_correct:
				return "Bitte mindestens einen Prüfpunkt als „muss geprüft werden“ markieren."
		"puzzle":
			var puzzle_kind := str(task.get("puzzle_kind", ""))
			var puzzle_answer := str(task.get("answer", "")).strip_edges()
			match puzzle_kind:
				"number_house":
					var roof := int(task.get("roof", 0))
					var left := int(task.get("left", 0))
					var right := int(task.get("right", 0))
					if roof < 2 or left < 0 or right < 0 or left + right != roof:
						return "Zahlenhaus: Die Dachzahl muss linkes Fenster + rechtes Fenster ergeben."
					var missing := str(task.get("missing", "right"))
					if missing != "left" and missing != "right":
						return "Zahlenhaus: Bitte die fehlende Seite auswählen."
					var expected := left if missing == "left" else right
					if puzzle_answer != str(expected):
						return "Zahlenhaus: Die Lösung muss die fehlende Seite sein."
				"missing_number":
					var value: Variant = TaskAnswerCalculator.parse_puzzle_equation(TaskAnswerCalculator.puzzle_equation_tokens(task))
					if value == null:
						return "Fehlende Zahl: Bitte eine Rechnung wie „4 + ? = 10“ eintragen."
					if puzzle_answer != str(value):
						return "Fehlende Zahl: Die Lösung passt nicht zur Rechnung."
				"clock_read":
					var hour := int(task.get("clock_hour", 0))
					var minute := int(task.get("clock_minute", 0))
					if hour < 1 or hour > 12:
						return "Uhrzeit: Die Stunde muss zwischen 1 und 12 liegen."
					if minute < 0 or minute > 59 or minute % 5 != 0:
						return "Uhrzeit: Die Minute muss durch 5 teilbar sein."
					var expected_time := "%02d:%02d" % [hour, minute]
					if puzzle_answer != expected_time:
						return "Uhrzeit: Die Lösung muss %s sein." % expected_time
					var clock_choices: Variant = task.get("choices", [])
					if not (clock_choices is Array) or (clock_choices as Array).size() < 3:
						return "Uhrzeit: Bitte mindestens drei Zeitangaben anlegen."
					var clock_found := false
					for raw_choice in (clock_choices as Array):
						var choice_value := str((raw_choice as Dictionary).get("value", "")) if raw_choice is Dictionary else str(raw_choice)
						if choice_value == puzzle_answer:
							clock_found = true
							break
					if not clock_found:
						return "Uhrzeit: Die Lösung muss unter den Zeitangaben sein."
				"number_trace":
					var glyph := str(task.get("glyph", "")).strip_edges()
					if not glyph.is_valid_int() or glyph.length() != 1:
						return "Zahl nachspuren: Bitte eine Ziffer 0–9 wählen."
					var waypoints: Variant = task.get("waypoints", [])
					if not (waypoints is Array) or (waypoints as Array).size() < 3:
						return "Zahl nachspuren: Bitte mindestens drei Wegpunkte angeben."
					if puzzle_answer != glyph:
						return "Zahl nachspuren: Die Lösung muss die Ziffer sein."
				"sound_picture":
					var sound_animal_id := str(task.get("animal", "")).strip_edges()
					if sound_animal_id.is_empty() or not AnimalSounds.has_sound(sound_animal_id):
						return "Geräusch zu Bild: Bitte ein Geräusch wählen."
					var sound_choices: Variant = task.get("choices", [])
					if not (sound_choices is Array) or (sound_choices as Array).size() < 2:
						return "Geräusch zu Bild: Bitte mindestens zwei Bilder anlegen."
					var sound_found := false
					for raw_choice in (sound_choices as Array):
						var choice_value := str((raw_choice as Dictionary).get("value", "")) if raw_choice is Dictionary else str(raw_choice)
						if choice_value == puzzle_answer:
							sound_found = true
							break
					if not sound_found:
						return "Geräusch zu Bild: Die Lösung muss unter den Bildern sein."
				_:
					return "Bitte eine Puzzle-Art wählen."
		"place_parts":
			var place_pieces: Variant = task.get("pieces", [])
			var place_slots: Variant = task.get("slots", [])
			if not (place_pieces is Array) or (place_pieces as Array).size() < 2:
				return "Bitte mindestens zwei Teile als JSON anlegen."
			if not (place_slots is Array) or (place_slots as Array).size() < 2:
				return "Bitte mindestens zwei Felder als JSON anlegen."
			var piece_counts: Dictionary = {}
			for raw_piece in (place_pieces as Array):
				if not (raw_piece is Dictionary):
					return "Jedes Teil muss ein JSON-Objekt sein."
				var piece := raw_piece as Dictionary
				var piece_id := str(piece.get("id", "")).strip_edges()
				if piece_id.is_empty():
					return "Jedes Teil braucht eine ID."
				var piece_value := str(piece.get("value", piece_id)).strip_edges()
				if piece_value.is_empty():
					piece_value = piece_id
				piece_counts[piece_value] = int(piece_counts.get(piece_value, 0)) + 1
			var slot_counts: Dictionary = {}
			for raw_slot in (place_slots as Array):
				if not (raw_slot is Dictionary):
					return "Jedes Feld muss ein JSON-Objekt sein."
				var slot := raw_slot as Dictionary
				var slot_id := str(slot.get("id", "")).strip_edges()
				var slot_piece := str(slot.get("piece", "")).strip_edges()
				if slot_id.is_empty() or not piece_counts.has(slot_piece):
					return "Jedes Feld braucht eine ID und ein bekanntes Teil."
				slot_counts[slot_piece] = int(slot_counts.get(slot_piece, 0)) + 1
				var rect_value: Variant = slot.get("rect", [])
				if not (rect_value is Array) or (rect_value as Array).size() != 4:
					return "Jedes Feld braucht rect mit vier Zahlen."
			if piece_counts != slot_counts:
				return "Die Anzahl der Teile und Felder pro Wert muss übereinstimmen."
		"code":
			var start: Dictionary = task.get("start", {}) as Dictionary
			var goal: Dictionary = task.get("goal", {}) as Dictionary
			var start_x := int(start.get("x", -1))
			var start_y := int(start.get("y", -1))
			var goal_x := int(goal.get("x", -1))
			var goal_y := int(goal.get("y", -1))
			if start_x < 0 or start_x > 4 or start_y < 0 or start_y > 4:
				return "Der Start muss im 5×5-Feld liegen."
			if goal_x < 0 or goal_x > 4 or goal_y < 0 or goal_y > 4:
				return "Das Ziel muss im 5×5-Feld liegen."
			if start_x == goal_x and start_y == goal_y:
				return "Start und Ziel dürfen nicht gleich sein."
	return ""
