class_name TaskAnswerCalculator
extends RefCounted

static func compute_puzzle_answer(task: Dictionary, subject_id: String = "") -> String:
	var kind := str(task.get("puzzle_kind", ""))
	match kind:
		"number_house":
			var missing := str(task.get("missing", "right"))
			return str(int(task.get("left", 0)) if missing == "left" else int(task.get("right", 0)))
		"missing_number":
			var value: Variant = parse_puzzle_equation(puzzle_equation_tokens(task))
			return str(value) if value != null else ""
		"clock_read":
			return "%02d:%02d" % [int(task.get("clock_hour", 0)), int(task.get("clock_minute", 0))]
		"number_trace":
			return str(task.get("glyph", ""))
		"sound_picture":
			var animal_id := str(task.get("animal", "")).strip_edges()
			if not animal_id.is_empty() and AnimalSounds.has_sound(animal_id):
				return AnimalSounds.label(animal_id, "en" if subject_id == "fill_english" else "de")
	return ""


static func parse_puzzle_equation(tokens: Array[String]) -> Variant:
	if tokens.size() != 5:
		return null
	var a := tokens[0]
	var op := tokens[1]
	var b := tokens[2]
	var equals := tokens[3]
	var c := tokens[4]
	if equals != "=" or (op != "+" and op != "-"):
		return null
	var questions := 0
	for token in tokens:
		if token == "?":
			questions += 1
	if questions != 1:
		return null
	var value_a: Variant = int(a) if a.is_valid_int() else null
	var value_b: Variant = int(b) if b.is_valid_int() else null
	var value_c: Variant = int(c) if c.is_valid_int() else null
	if a == "?" and value_b != null and value_c != null:
		var result := int(value_c) - int(value_b) if op == "+" else int(value_c) + int(value_b)
		return result if result >= 0 else null
	if b == "?" and value_a != null and value_c != null:
		var result := int(value_c) - int(value_a) if op == "+" else int(value_a) - int(value_c)
		return result if result >= 0 else null
	return null


static func compute_answer(task: Dictionary, subject_id: String = "") -> String:
	var type_id := str(task.get("type", "choice"))
	match type_id:
		"size_tap":
			return size_tap_answer(task)
		"order":
			var tiles: Variant = task.get("tiles", [])
			if tiles is Array:
				var values: Array[String] = []
				for tile in tiles:
					values.append(str(tile))
				return str(task.get("joiner", "")).join(values)
		"match_pairs", "memory":
			var pairs: Variant = task.get("pairs", [])
			if pairs is Array:
				var parts: Array[String] = []
				for raw_pair in pairs:
					if not (raw_pair is Dictionary):
						continue
					var pair := raw_pair as Dictionary
					var left: Dictionary = pair.get("left", {}) as Dictionary
					var right: Dictionary = pair.get("right", {}) as Dictionary
					parts.append("%s:%s" % [str(left.get("value", "")), str(right.get("value", ""))])
				parts.sort()
				return "|".join(parts)
		"spot_error":
			var tokens: Variant = task.get("tokens", [])
			var fixes: Variant = task.get("fix_choices", [])
			var wrong_index := int(task.get("wrong_index", -1))
			if not (tokens is Array) or wrong_index < 0 or wrong_index >= (tokens as Array).size():
				return ""
			var fix_answer := spot_fix_answer(task)
			if not fix_answer.is_empty():
				return "%d:%s" % [wrong_index, fix_answer]
			if fixes is Array and (fixes as Array).size() > 0:
				return "%d:%s" % [wrong_index, str((fixes as Array)[0])]
			return ""
		"number_line":
			return str(int(task.get("target", 0)))
		"balance":
			return str(int(task.get("left", 0)))
		"bar_model":
			var parts: Variant = task.get("parts", [])
			var unknown := int(task.get("unknown", -1))
			if parts is Array and unknown >= 0 and unknown < (parts as Array).size():
				return str(int((parts as Array)[unknown]))
		"clock_set":
			return "%02d:%02d" % [int(task.get("hour", 0)), int(task.get("minute", 0))]
		"money_pay":
			return str(int(task.get("price_cents", 0)))
		"trace":
			return str(task.get("glyph", ""))
		"tap_rhythm":
			return str(int(task.get("taps", 0)))
		"visual_numpad", "visual_choice":
			var left := int(task.get("left", 0))
			var right := int(task.get("right", 0))
			var default_op := "+" if type_id == "visual_choice" else ""
			var op := str(task.get("operator", default_op)).strip_edges()
			if type_id == "visual_choice" and op == "?":
				if left > right:
					return "links"
				if right > left:
					return "rechts"
				return "gleich viele"
			match op:
				"-":
					return str(maxi(0, left - right))
				"":
					return str(left)
				_:
					return str(left + right)
		"story":
			var cards: Variant = task.get("cards", [])
			var questions: Variant = task.get("questions", [])
			if cards is Array and not (cards as Array).is_empty():
				var card_values: Array[String] = []
				for raw_card in cards:
					if raw_card is Dictionary:
						card_values.append(str((raw_card as Dictionary).get("value", "")))
				var answers: Array[String] = []
				if questions is Array:
					for raw_question in questions:
						if raw_question is Dictionary:
							answers.append(str((raw_question as Dictionary).get("answer", "")))
				return ">".join(card_values) + "|" + ">".join(answers)
		"sort_bins":
			var bins: Variant = task.get("bins", [])
			var tiles: Variant = task.get("tiles", [])
			if bins is Array and tiles is Array:
				var bin_parts: Array[String] = []
				for raw_bin in bins:
					if not (raw_bin is Dictionary):
						continue
					var bin_id := str((raw_bin as Dictionary).get("id", ""))
					var values: Array[String] = []
					for raw_tile in tiles:
						if raw_tile is Dictionary and str((raw_tile as Dictionary).get("bin", "")) == bin_id:
							values.append(str((raw_tile as Dictionary).get("value", "")))
					bin_parts.append("%s:%s" % [bin_id, ",".join(values)])
				return "|".join(bin_parts)
		"experiment":
			var predict_answer := str(task.get("predict_answer", "")).strip_edges()
			var explain_answer := str(task.get("explain_answer", "")).strip_edges()
			if not predict_answer.is_empty() and not explain_answer.is_empty():
				return "%s|%s" % [predict_answer, explain_answer]
		"scenario":
			var steps: Variant = task.get("steps", [])
			if steps is Array:
				var answers: Array[String] = []
				for raw_step in steps:
					if raw_step is Dictionary:
						answers.append(str((raw_step as Dictionary).get("answer", "")))
				if not answers.is_empty() and not "".join(answers).is_empty():
					return "|".join(answers)
		"source_check":
			var criteria: Variant = task.get("criteria", [])
			if criteria is Array:
				var selected: Array[String] = []
				for raw_criterion in criteria:
					if raw_criterion is Dictionary and bool((raw_criterion as Dictionary).get("correct", false)):
						selected.append(str((raw_criterion as Dictionary).get("id", "")))
				selected.sort()
				return "|".join(selected)
		"scene_tap":
			return str(task.get("answer", ""))
		"puzzle":
			return compute_puzzle_answer(task, subject_id)
		"place_parts":
			var place_slots: Variant = task.get("slots", [])
			if place_slots is Array:
				var place_parts: Array[String] = []
				for raw_slot in (place_slots as Array):
					if raw_slot is Dictionary:
						var slot := raw_slot as Dictionary
						place_parts.append("%s:%s" % [str(slot.get("id", "")), str(slot.get("piece", ""))])
				place_parts.sort()
				return "|".join(place_parts)
	return ""


static func puzzle_equation_tokens(task: Dictionary) -> Array[String]:
	var tokens: Array[String] = []
	var raw: Variant = task.get("equation", [])
	if raw is Array:
		for value in (raw as Array):
			tokens.append(str(value))
	elif raw is String:
		for value in str(raw).split(" ", false):
			tokens.append(str(value))
	return tokens


static func split_equation_text(text: String) -> Array[String]:
	var tokens: Array[String] = []
	for value in text.strip_edges().split(" ", false):
		tokens.append(str(value))
	return tokens


static func make_size_tap_items(shape: String, target: String, count: int, image_path: String = "") -> Array:
	var safe_shape := shape.to_lower()
	if safe_shape != "bar" and safe_shape != "ring" and safe_shape != "image":
		safe_shape = "dot"
	var safe_target := target.to_lower()
	if safe_shape == "bar" or safe_shape == "ring":
		if safe_target != "thinnest" and safe_target != "thickest":
			safe_target = "thickest"
	else:
		if safe_target != "smallest" and safe_target != "largest":
			safe_target = "largest"
	var safe_count := clampi(count, 4, 6)
	var positions := [
		Vector2(110, 92), Vector2(310, 86), Vector2(510, 98),
		Vector2(124, 262), Vector2(320, 256), Vector2(508, 250)
	]
	if safe_shape == "bar":
		positions = [
			Vector2(160, 70), Vector2(460, 75), Vector2(160, 180),
			Vector2(460, 185), Vector2(160, 290), Vector2(460, 295)
		]
	var values_by_target := {
		"largest": [18, 22, 26, 28, 32, 40],
		"smallest": [30, 24, 20, 16, 12, 8],
		"thickest": [8, 10, 14, 16, 20, 26],
		"thinnest": [24, 20, 16, 12, 8, 6]
	}
	var image_values := {
		"largest": [50, 62, 76, 58, 70, 110],
		"smallest": [100, 84, 72, 60, 48, 28]
	}
	var values: Array = []
	if safe_shape == "image":
		values = image_values.get(safe_target, image_values["largest"])
	else:
		values = values_by_target.get(safe_target, values_by_target["largest"])
	var widths := [140, 180, 220, 160, 200, 240]
	var radii := [30, 40, 50, 35, 45, 55]
	var items: Array = []
	for index in safe_count:
		var position: Vector2 = positions[index]
		var value := int(values[index])
		var item := {
			"id": "form_%d" % (index + 1),
			"x": int(position.x),
			"y": int(position.y)
		}
		match safe_shape:
			"bar":
				item["w"] = int(widths[index])
				item["h"] = value
			"ring":
				item["r"] = int(radii[index])
				item["t"] = value
			"image":
				item["size"] = value
				if not image_path.strip_edges().is_empty():
					item["image"] = image_path.strip_edges()
			_:
				item["size"] = value
		items.append(item)
	return items


static func size_tap_extreme_index(items: Array, shape: String, target: String) -> int:
	var values: Array[float] = []
	for raw_item in items:
		if not (raw_item is Dictionary):
			values.append(0.0)
			continue
		var item := raw_item as Dictionary
		match shape:
			"bar":
				values.append(float(item.get("h", 0)))
			"ring":
				values.append(float(item.get("t", 0)))
			_:
				values.append(float(item.get("size", 0)))
	if values.is_empty():
		return -1
	var extreme := values[0]
	var extreme_index := 0
	for index in range(1, values.size()):
		var better := values[index] < extreme if target in ["smallest", "thinnest"] else values[index] > extreme
		if better:
			extreme = values[index]
			extreme_index = index
	return extreme_index


static func size_tap_answer(task: Dictionary) -> String:
	var items_value: Variant = task.get("items", [])
	if not (items_value is Array) or (items_value as Array).is_empty():
		return ""
	var items := items_value as Array
	var shape := str(task.get("shape", "dot")).to_lower()
	var target := str(task.get("target", "largest")).to_lower()
	var index := size_tap_extreme_index(items, shape, target)
	if index < 0 or index >= items.size() or not (items[index] is Dictionary):
		return ""
	return str((items[index] as Dictionary).get("id", ""))


static func size_tap_hit_rect(item: Dictionary, shape: String) -> Rect2:
	var center := Vector2(float(item.get("x", 0.0)), float(item.get("y", 0.0)))
	match shape:
		"bar":
			var bar_width := maxf(float(item.get("w", 200.0)), 24.0)
			var bar_height := maxf(float(item.get("h", 10.0)), 52.0)
			return Rect2(center - Vector2(bar_width * 0.5, bar_height * 0.5), Vector2(bar_width, bar_height))
		"ring":
			var ring_radius := float(item.get("r", 32.0))
			var ring_thickness := float(item.get("t", 8.0))
			var ring_side := (ring_radius + ring_thickness * 0.5) * 2.0 + 16.0
			return Rect2(center - Vector2(ring_side * 0.5, ring_side * 0.5), Vector2(ring_side, ring_side))
		"image":
			var image_side := maxf(float(item.get("size", 48.0)), 56.0) + 12.0
			return Rect2(center - Vector2(image_side * 0.5, image_side * 0.5), Vector2(image_side, image_side))
		_:
			var dot_radius := maxf(float(item.get("size", 12.0)), 28.0) + 6.0
			return Rect2(center - Vector2(dot_radius, dot_radius), Vector2(dot_radius * 2.0, dot_radius * 2.0))


static func tokens_to_sentence(tokens: Array) -> String:
	var text := ""
	var no_space_before := [".", ",", "!", "?", ";", ":", "“", "”", ")", "]"]
	var no_space_after := ["„", "“", "(", "["]
	var glue_next := false
	for raw_token in tokens:
		var token := str(raw_token)
		if text.is_empty():
			text = token
		elif no_space_before.has(token):
			text += token
		elif glue_next:
			text += token
		else:
			text += " " + token
		glue_next = no_space_after.has(token)
	return text


static func sentence_to_tokens(sentence: String) -> Array:
	var tokens: Array = []
	var punctuation := [".", ",", "!", "?", ";", ":", "„", "“", "”", "(", ")"]
	for part in sentence.strip_edges().split(" ", false):
		var word := ""
		for char_index in part.length():
			var character := part.substr(char_index, 1)
			if punctuation.has(character):
				if not word.is_empty():
					tokens.append(word)
					word = ""
				tokens.append(character)
			else:
				word += character
		if not word.is_empty():
			tokens.append(word)
	return tokens


static func spot_fix_answer(task: Dictionary) -> String:
	var direct := str(task.get("fix_answer", "")).strip_edges()
	if not direct.is_empty():
		return direct
	var answer := str(task.get("answer", "")).strip_edges()
	var separator := answer.find(":")
	if separator >= 0:
		return answer.substr(separator + 1).strip_edges()
	return ""


static func spot_answer_display(answer: String) -> String:
	var parts := answer.strip_edges().split(":", true, 1)
	if parts.size() == 2 and str(parts[0]).is_valid_int():
		return "%d:%s" % [int(parts[0]) + 1, str(parts[1])]
	return answer
