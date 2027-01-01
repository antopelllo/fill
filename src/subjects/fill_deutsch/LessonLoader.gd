class_name LessonLoader
extends RefCounted

const FILE_PREFIXES := {
	"fill_deutsch": "deutsch",
	"fill_english": "english",
	"fill_sachunterricht": "sachunterricht",
	"fill_medienkompetenz": "medien"
}
const TASKS_PER_SESSION := 10


static func get_lesson_path(subject_id: String, grade: int) -> String:
	var prefix := str(FILE_PREFIXES.get(subject_id, subject_id.trim_prefix("fill_")))
	return "res://data/lessons/%s_k%d.json" % [prefix, grade]


static func load_subject(subject_id: String, grade: int) -> Dictionary:
	var path := get_lesson_path(subject_id, grade)
	var data: Dictionary = {}
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null:
			var text := file.get_as_text()
			file.close()
			var parsed: Variant = JSON.parse_string(text)
			if parsed is Dictionary:
				data = parsed as Dictionary
			else:
				push_warning("LessonLoader: Ungültiges JSON in " + path)
	else:
		push_warning("LessonLoader: Datei fehlt: " + path)
	var sections_value: Variant = data.get("sections", [])
	var sections: Array = []
	if sections_value is Array:
		sections = (sections_value as Array).duplicate()
	if TaskLibrary.is_enabled():
		sections.append_array(TaskLibrary.get_sections(subject_id, grade))
	if is_instance_valid(ContentPacks):
		sections = ContentPacks.merge_sections(sections, subject_id, grade)
	data["sections"] = sections
	return data


static func get_section_count(subject_id: String, grade: int) -> int:
	var data := load_subject(subject_id, grade)
	var sections_value: Variant = data.get("sections", [])
	if not (sections_value is Array):
		return 0
	return (sections_value as Array).size()


static func get_section_index_by_id(subject_id: String, grade: int, section_id: String) -> int:
	var data := load_subject(subject_id, grade)
	var sections_value: Variant = data.get("sections", [])
	if not (sections_value is Array):
		return -1
	var sections: Array = sections_value as Array
	for index in sections.size():
		var entry: Variant = sections[index]
		if entry is Dictionary and str((entry as Dictionary).get("id", "")) == section_id:
			return index
	return -1


static func load_tasks_by_id(subject_id: String, grade: int, section_id: String) -> Array[Dictionary]:
	var index := get_section_index_by_id(subject_id, grade, section_id)
	if index < 0:
		return []
	return load_tasks(subject_id, grade, index)


static func load_tasks(subject_id: String, grade: int, preferred_section: int = 0) -> Array[Dictionary]:
	var data := load_subject(subject_id, grade)
	var lesson_language := str(data.get("language", "de"))
	var tasks: Array[Dictionary] = []
	var sections_value: Variant = data.get("sections", [])
	if not (sections_value is Array):
		return tasks
	var sections: Array = sections_value as Array
	if sections.is_empty():
		return tasks
	var section_index := posmod(preferred_section, sections.size())
	var section_value: Variant = sections[section_index]
	if not (section_value is Dictionary):
		return tasks
	var section := section_value as Dictionary
	tasks = prepare_section_tasks(section, lesson_language)
	return tasks


static func prepare_section_tasks(section: Dictionary, lesson_language: String = "de") -> Array[Dictionary]:
	var tasks := load_tasks_from_section(section, lesson_language)
	tasks = _select_tasks(tasks, bool(section.get("ordered", false)))
	for task in tasks:
		_shuffle_choices(task)
	return tasks


static func load_tasks_from_section(section: Dictionary, lesson_language: String = "de") -> Array[Dictionary]:
	var tasks: Array[Dictionary] = []
	var language := str(section.get("_generated_language", lesson_language))
	var section_case_sensitive := bool(section.get("case_sensitive", false))
	var raw_tasks: Variant = section.get("tasks", [])
	if not (raw_tasks is Array):
		return tasks
	for raw_task in raw_tasks:
		if not (raw_task is Dictionary):
			continue
		var task := (raw_task as Dictionary).duplicate(true)
		var task_type_hint := str(task.get("type", section.get("type", "choice"))).to_lower()
		if not task.has("prompt"):
			continue
		if not task.has("answer") and task_type_hint != "wimmel":
			continue
		task["language"] = language
		task["section_id"] = str(section.get("id", ""))
		task["section_title"] = str(section.get("title", ""))
		if not task.has("case_sensitive"):
			task["case_sensitive"] = section_case_sensitive
		if not task.has("type"):
			task["type"] = str(section.get("type", "choice"))
		task["prompt"] = str(task.get("prompt", ""))
		if not task.has("answer"):
			task["answer"] = "wimmel" if task_type_hint == "wimmel" else ""
		task["answer"] = str(task.get("answer", ""))
		task["spoken"] = str(task.get("spoken", ""))
		if task.has("choices") and not (task["choices"] is Array):
			task["choices"] = []
		tasks.append(task)
	return tasks


static func _select_tasks(tasks: Array[Dictionary], ordered: bool) -> Array[Dictionary]:
	if tasks.size() <= TASKS_PER_SESSION:
		if not ordered:
			tasks.shuffle()
		return tasks
	if ordered:
		var ordered_selection: Array[Dictionary] = []
		for index in TASKS_PER_SESSION:
			ordered_selection.append(tasks[index])
		return ordered_selection
	# Typbewusste Auswahl: kein Typ soll eine 10er-Runde dominieren,
	# solange der Aufgabenpool genug Abwechslung bietet.
	var indices: Array[int] = []
	for index in tasks.size():
		indices.append(index)
	indices.shuffle()
	var selected_indices: Array[int] = []
	var type_counts: Dictionary = {}
	for index in indices:
		var type := str(tasks[index].get("type", "choice"))
		if int(type_counts.get(type, 0)) >= 5:
			continue
		selected_indices.append(index)
		type_counts[type] = int(type_counts.get(type, 0)) + 1
		if selected_indices.size() == TASKS_PER_SESSION:
			break
	if selected_indices.size() < TASKS_PER_SESSION:
		for index in indices:
			if selected_indices.has(index):
				continue
			selected_indices.append(index)
			if selected_indices.size() == TASKS_PER_SESSION:
				break
	var selected: Array[Dictionary] = []
	for index in selected_indices:
		selected.append(tasks[index])
	selected.shuffle()
	return selected


static func _shuffle_choices(task: Dictionary) -> void:
	if not bool(task.get("shuffle", true)):
		return
	var choices_value: Variant = task.get("choices", [])
	if not (choices_value is Array):
		return
	var choices: Array = choices_value as Array
	if choices.size() < 2:
		return
	var shuffled := choices.duplicate()
	shuffled.shuffle()
	task["choices"] = shuffled
