class_name TaskCopy
extends RefCounted

static func encouragement(task_type: String) -> String:
	match task_type:
		"dictation", "keyboard":
			return "Hör gut zu!"
		"audio", "scene_tap":
			return "Hör genau hin!"
		"learn_quiz":
			return "Lies erst die Merksätze."
		"choice", "visual_choice", "color_choice", "drag", "drag_count", "order", "memory", "match_pairs", "sort_bins", "size_tap":
			return "Schau genau hin!"
		"story":
			return "Bring die Bilder in Ordnung."
		"place_parts":
			return "Ordne die Teile!"
		"puzzle":
			return "Knoble weiter!"
		_:
			return "Du schaffst das!"


static func grade_label(grade: int) -> String:
	return ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"][clampi(grade, 0, 4)]


static func solution_answer_text(task: Dictionary) -> String:
	if str(task.get("type", "")).to_lower() == "sort_bins":
		var labels: Dictionary = {}
		for raw_bin in task.get("bins", []):
			if raw_bin is Dictionary:
				var bin_data := raw_bin as Dictionary
				labels[str(bin_data.get("id", ""))] = str(bin_data.get("label", bin_data.get("id", "")))
		var parts: Array[String] = []
		for raw_part in str(task.get("answer", "")).split("|", false):
			var split := str(raw_part).split(":", true, 1)
			if split.size() != 2:
				continue
			var bin_label := str(labels.get(split[0], split[0]))
			parts.append("%s: %s" % [bin_label, split[1].replace(",", ", ")])
		if not parts.is_empty():
			return " · ".join(parts)
	return str(task.get("answer", "")).replace("|", " · ")


static func task_has_scratchpad(task: Dictionary) -> bool:
	var value: Variant = task.get("scratchpad", false)
	return typeof(value) == TYPE_BOOL and bool(value)
