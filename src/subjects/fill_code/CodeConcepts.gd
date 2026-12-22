class_name CodeConcepts
extends RefCounted

## Programmier-Konzepte für den Elternbericht: Welche Aufgabe übt welches Konzept,
## und wie gut „sitzt“ es (Ampel aus Erstversuch-Quote, Tipps und gezeigter Lösung).

const ORDER := ["sequence", "turn", "collect", "loop", "debug", "predict", "function", "condition", "stones", "winter"]
const LABELS := {
	"sequence": "Befehle in Reihenfolge",
	"turn": "Drehen und Abbiegen",
	"collect": "Zitronen sammeln",
	"loop": "Wiederhole-Blöcke",
	"debug": "Fehlersuche",
	"predict": "Vorhersagen",
	"function": "Zaubersprüche",
	"condition": "Bedingungen (Wenn und Bis)",
	"stones": "Steine und Wasser",
	"winter": "Schlüssel, Schalter und Fuchs",
}
const MIN_TASKS := 3
const GOOD_RATIO := 0.7
const OK_RATIO := 0.4


## Konzept einer (normalisierten) Aufgabe.
static func concept_for_task(task: Dictionary) -> String:
	var mode := str(task.get("mode", "move"))
	if not (task.get("variants", []) as Array).is_empty() or bool(task.get("until_goal", false)) or not (task.get("conditions", []) as Array).is_empty():
		return "condition"
	if not (task.get("keys", []) as Array).is_empty() or not (task.get("switches", []) as Array).is_empty() or not (task.get("fox_path", []) as Array).is_empty():
		return "winter"
	if int(task.get("function_limit", 0)) > 0 or not (task.get("function", []) as Array).is_empty():
		return "function"
	var inventory: Variant = task.get("inventory", {})
	var has_stones := inventory is Dictionary and (int((inventory as Dictionary).get("jump", 0)) > 0 or int((inventory as Dictionary).get("ice", 0)) > 0)
	if has_stones or not (task.get("water", []) as Array).is_empty() or not (task.get("ice", []) as Array).is_empty() or not (task.get("jump", []) as Array).is_empty():
		return "stones"
	match mode:
		"predict":
			return "predict"
		"debug":
			return "debug"
		"loop":
			return "loop"
		"collect":
			return "collect"
		"parsons", "trace_path", "tap_path":
			return "sequence"
	if str(task.get("controls", "turn")) == "absolute":
		return "sequence"
	return "turn"


## Neuer Zählerstand eines Konzepts nach einer Aufgabe.
static func updated_entry(entry: Dictionary, first_try: bool, attempts: int, hints_used: int, solution_shown: bool, stars: int) -> Dictionary:
	var result := {
		"tasks": int(entry.get("tasks", 0)) + 1,
		"first_try": int(entry.get("first_try", 0)) + (1 if first_try else 0),
		"attempts": int(entry.get("attempts", 0)) + maxi(0, attempts),
		"hint_tasks": int(entry.get("hint_tasks", 0)) + (1 if hints_used >= 2 else 0),
		"shown": int(entry.get("shown", 0)) + (1 if solution_shown else 0),
		"stars": int(entry.get("stars", 0)) + clampi(stars, 0, 3),
		"last": int(Time.get_unix_time_from_system()),
	}
	return result


## Ampel: {"state": "none"|"sitzt"|"uebt"|"hakt", "ratio": float, "level": ParentUI-Stufe}.
static func rating(entry: Dictionary) -> Dictionary:
	var tasks := int(entry.get("tasks", 0))
	if tasks < MIN_TASKS:
		return {"state": "none", "ratio": 0.0, "level": "none"}
	var ratio := float(int(entry.get("first_try", 0))) / float(tasks)
	ratio -= 0.35 * float(int(entry.get("shown", 0))) / float(tasks)
	ratio -= 0.15 * float(int(entry.get("hint_tasks", 0))) / float(tasks)
	ratio = clampf(ratio, 0.0, 1.0)
	if ratio >= GOOD_RATIO:
		return {"state": "sitzt", "ratio": ratio, "level": "super"}
	if ratio >= OK_RATIO:
		return {"state": "uebt", "ratio": ratio, "level": "practice"}
	return {"state": "hakt", "ratio": ratio, "level": "help"}


## Alle Konzept-Zähler eines Kindes (über alle Klassen zusammengefasst).
static func collect_entries() -> Dictionary:
	var merged: Dictionary = {}
	for grade in range(5):
		var stats := SaveManager.get_grade_stats("fill_code", grade)
		var concepts: Variant = stats.get("concepts", {})
		if not (concepts is Dictionary):
			continue
		for key in (concepts as Dictionary):
			var entry: Variant = (concepts as Dictionary)[key]
			if not (entry is Dictionary):
				continue
			var sum: Dictionary = merged.get(key, {})
			for field in ["tasks", "first_try", "attempts", "hint_tasks", "shown", "stars"]:
				sum[field] = int(sum.get(field, 0)) + int((entry as Dictionary).get(field, 0))
			sum["last"] = maxi(int(sum.get("last", 0)), int((entry as Dictionary).get("last", 0)))
			merged[key] = sum
	return merged


## Zeilen für den Bericht in fester Reihenfolge: [{id, label, tasks, first_try, state, level}].
static func report_rows() -> Array[Dictionary]:
	var entries := collect_entries()
	var rows: Array[Dictionary] = []
	for id in ORDER:
		if not entries.has(id):
			continue
		var entry: Dictionary = entries[id]
		var rated := rating(entry)
		rows.append({
			"id": id,
			"label": str(LABELS.get(id, id)),
			"tasks": int(entry.get("tasks", 0)),
			"first_try": int(entry.get("first_try", 0)),
			"hint_tasks": int(entry.get("hint_tasks", 0)),
			"shown": int(entry.get("shown", 0)),
			"state": str(rated["state"]),
			"level": str(rated["level"]),
			"ratio": float(rated["ratio"]),
		})
	return rows


## Das schwächste Konzept (hakt vor übt noch; mindestens MIN_TASKS Aufgaben) oder {}.
static func weakest(rows: Array[Dictionary]) -> Dictionary:
	var best: Dictionary = {}
	for row in rows:
		var state := str(row.get("state", "none"))
		if state != "hakt" and state != "uebt":
			continue
		if best.is_empty() or float(row.get("ratio", 1.0)) < float(best.get("ratio", 1.0)):
			best = row
	return best


## Ein Satz in Alltagssprache für Eltern.
static func sentence(child_name: String, rows: Array[Dictionary]) -> String:
	var good: Array[String] = []
	var hard: Array[String] = []
	for row in rows:
		match str(row.get("state", "none")):
			"sitzt":
				good.append(str(row.get("label", "")))
			"hakt":
				hard.append(str(row.get("label", "")))
	if good.is_empty() and hard.is_empty():
		return "Noch zu wenig Aufgaben, um etwas Genaues zu sagen. Nach ein paar Level erscheint hier eine Einschätzung."
	var parts: Array[String] = []
	if not good.is_empty():
		parts.append("%s klappt bei %s schon gut" % [_join(good), child_name])
	if not hard.is_empty():
		parts.append("bei %s braucht %s noch oft Tipps" % [_join(hard), child_name])
	var text := ", ".join(parts)
	return text.substr(0, 1).to_upper() + text.substr(1) + "."


## Erster Abschnitt der aktuellen Klasse, der das Konzept übt (für den Wochenplan).
static func section_for_concept(concept: String, grade: int) -> Dictionary:
	var count := CodeLessonLoader.get_section_count(grade)
	for index in count:
		var tasks := CodeLessonLoader.load_tasks(grade, index)
		if tasks.is_empty():
			continue
		if concept_for_task(tasks[0]) == concept:
			return {"section_index": index, "section_title": str(tasks[0].get("section_title", ""))}
	return {}


static func _join(items: Array[String]) -> String:
	if items.size() <= 1:
		return "".join(items)
	return ", ".join(items.slice(0, items.size() - 1)) + " und " + items[items.size() - 1]
