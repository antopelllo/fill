class_name LessonAnswerCheck
extends RefCounted

## Gemeinsame Antwortprüfung für LessonControllerBase, ReviewRunner und den
## Testmodus im Aufgaben-Generator.


static func is_correct(given: String, task: Dictionary) -> bool:
	var accepted: Array = [str(task.get("answer", ""))]
	var extra: Variant = task.get("answers", [])
	if extra is Array:
		accepted.append_array(extra as Array)
	var case_sensitive := bool(task.get("case_sensitive", false))
	var is_sort_bins := str(task.get("type", "")).to_lower() == "sort_bins"
	if task.has("tolerance"):
		var tolerance := absf(float(task.get("tolerance", 0.0)))
		var given_number := given.strip_edges()
		if given_number.is_valid_float():
			for candidate in accepted:
				var expected_number := str(candidate).strip_edges()
				if expected_number.is_valid_float() and absf(given_number.to_float() - expected_number.to_float()) <= tolerance:
					return true
	if _requires_exact_choice(task, accepted):
		# Auswahlaufgaben: Das Kind tippt genau eine Option an. Groß-/Kleinschreibung
		# und ß sind hier oft der Lerninhalt („Hund“ vs. „hund“, „essen“ vs. „eßen“),
		# deshalb zählt nur die exakt gleiche Option.
		var picked := given.strip_edges()
		for candidate in accepted:
			if picked == str(candidate).strip_edges():
				return true
		return false
	for candidate in accepted:
		if is_sort_bins:
			if sort_bins_match(given, str(candidate), case_sensitive):
				return true
		elif answers_match(given, str(candidate), case_sensitive):
			return true
	return false


const EXACT_CHOICE_TYPES := ["choice", "drag", "audio", "visual_choice", "color_choice", "teach_fill"]


## Exakter Vergleich nur, wenn die Lösung wörtlich als Option vorkommt. Ältere oder
## im Eltern-Generator gebaute Aufgaben mit abweichender Schreibweise bleiben so lösbar.
static func _requires_exact_choice(task: Dictionary, accepted: Array) -> bool:
	var type_id := str(task.get("type", "")).to_lower()
	var options: Array[String] = []
	if type_id in EXACT_CHOICE_TYPES:
		var choices: Variant = task.get("choices", [])
		if choices is Array:
			for option in choices:
				options.append(str((option as Dictionary).get("value", "")) if option is Dictionary else str(option))
	elif type_id == "spot_error":
		var fixes: Variant = task.get("fix_choices", [])
		var wrong_index := int(task.get("wrong_index", -1))
		if fixes is Array:
			for option in fixes:
				var value := str((option as Dictionary).get("value", "")) if option is Dictionary else str(option)
				options.append("%d:%s" % [wrong_index, value])
	if options.is_empty():
		return false
	for candidate in accepted:
		if not options.has(str(candidate).strip_edges()):
			return false
	return true


## Bei Sortieraufgaben ist nur die Zuordnung entscheidend, nicht die
## Reihenfolge der Kacheln innerhalb eines Korbs.
static func sort_bins_match(given: String, expected: String, case_sensitive: bool = false) -> bool:
	var given_signature := _sort_bins_signature(given, case_sensitive)
	if given_signature.is_empty():
		return false
	return given_signature == _sort_bins_signature(expected, case_sensitive)


static func _sort_bins_signature(value: String, case_sensitive: bool) -> String:
	var bins: Array[String] = []
	for raw_part in value.split("|", false):
		var split := str(raw_part).split(":", true, 1)
		if split.size() != 2:
			return ""
		var entries: Array[String] = []
		for raw_entry in split[1].split(",", false):
			var entry := normalize_answer(str(raw_entry), case_sensitive)
			if not entry.is_empty():
				entries.append(entry)
		entries.sort()
		bins.append("%s:%s" % [normalize_answer(split[0], case_sensitive), ",".join(entries)])
	bins.sort()
	return "|".join(bins)


static func answers_match(given: String, expected: String, case_sensitive: bool = false) -> bool:
	var normalized_given := normalize_answer(given, case_sensitive)
	var normalized_expected := normalize_answer(expected, case_sensitive)
	if normalized_given.is_valid_int() and normalized_expected.is_valid_int():
		return int(normalized_given) == int(normalized_expected)
	return normalized_given == normalized_expected


static func normalize_answer(value: String, case_sensitive: bool = false) -> String:
	var text := value.strip_edges()
	if not case_sensitive:
		text = text.to_lower()
	text = text.replace("ß", "ss").replace("ẞ", "SS")
	while text.contains("  "):
		text = text.replace("  ", " ")
	return text
