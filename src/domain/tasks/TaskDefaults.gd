class_name TaskDefaults
extends RefCounted

static func available_types(subject_id: String, include_type: String = "") -> Array[String]:
	var types: Array[String] = []
	if subject_id == "fill_code":
		types.append("code")
		return types
	for type_id in TaskTypeConfig.TYPE_ORDER:
		if type_id == "code":
			continue
		# „An die richtige Stelle“ braucht JSON-Teile/Felder und ist für den
		# Eltern-Generator zu technisch. Bestehende Aufgaben bleiben über
		# include_type bearbeitbar; der HTML-Creator bietet den Typ weiter an.
		if type_id == "place_parts" and include_type != "place_parts":
			continue
		types.append(str(type_id))
	return types


static func first_available_type(subject_id: String) -> String:
	var types := available_types(subject_id)
	return types[0] if not types.is_empty() else "choice"


static func type_label(type_id: String) -> String:
	var type_data: Dictionary = TaskTypeConfig.TASK_TYPES.get(type_id, {})
	return str(type_data.get("label", type_id))


static func type_fields(type_id: String) -> Array:
	var type_data: Dictionary = TaskTypeConfig.TASK_TYPES.get(type_id, {})
	var fields: Variant = type_data.get("fields", [])
	return fields if fields is Array else []


static func default_task(type_id: String, common: Dictionary = {}) -> Dictionary:
	var type_data: Dictionary = TaskTypeConfig.TASK_TYPES.get(type_id, {})
	var task := {
		"type": type_id,
		"prompt": str(common.get("prompt", type_data.get("default_prompt", ""))),
		"spoken": str(common.get("spoken", "")),
		"hint": str(common.get("hint", "")),
		"passage": str(common.get("passage", "")),
		"prompt_image": str(common.get("prompt_image", "")),
		"answer": str(common.get("answer", "")),
		"scratchpad": bool(common.get("scratchpad", false)),
		"case_sensitive": bool(common.get("case_sensitive", false)),
		"shuffle": bool(common.get("shuffle", true))
	}
	for raw_field in type_fields(type_id):
		if not (raw_field is Dictionary):
			continue
		var field := raw_field as Dictionary
		var key := str(field.get("key", ""))
		if key.is_empty():
			continue
		task[key] = deep_copy(field.get("default", empty_for_kind(str(field.get("kind", "text")))))
	var extras: Variant = type_data.get("extras", {})
	if extras is Dictionary:
		for key in (extras as Dictionary).keys():
			task[str(key)] = deep_copy((extras as Dictionary)[key])
	if type_id == "size_tap":
		task["items"] = TaskAnswerCalculator.make_size_tap_items(
			str(task.get("shape", "dot")),
			str(task.get("target", "largest")),
			int(task.get("count", 6)),
			str(task.get("image", ""))
		)
		task["answer"] = TaskAnswerCalculator.size_tap_answer(task)
	return task


static func empty_for_kind(kind: String) -> Variant:
	match kind:
		"lines", "csv", "choices", "color_choices", "pairs", "json", "sort_bins", "scene_items", "story_cards", "story_questions", "scenario_steps", "criteria", "points", "spot_error", "coins":
			return []
		"int", "float", "index1", "euro":
			return 0
		"bool":
			return false
		"cell":
			return {"x": 0, "y": 0}
		_:
			return ""


static func deep_copy(value: Variant) -> Variant:
	if value is Dictionary:
		return (value as Dictionary).duplicate(true)
	if value is Array:
		return (value as Array).duplicate(true)
	return value


static func learn_quiz_facts(task: Dictionary) -> Array[String]:
	var facts: Array[String] = []
	var raw_items: Variant = task.get("info_items", [])
	if raw_items is Array:
		for raw in (raw_items as Array):
			for line in str(raw).split("\n", false):
				var text := line.strip_edges()
				if not text.is_empty() and not facts.has(text):
					facts.append(text)
	if facts.is_empty():
		for line in str(task.get("info", "")).split("\n", false):
			var text := line.strip_edges()
			if not text.is_empty() and not facts.has(text):
				facts.append(text)
	return facts
