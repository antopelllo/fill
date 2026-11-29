extends LessonControllerBase

# Temporäre Demo-Szene: startet direkt mit einer place_parts-Sektion.
# Über Umgebungsvariablen kann pro Fenster ein anderes Board geöffnet werden:
#   FILL_PLACE_LESSON=res://data/lessons/sachunterricht_k3.json
#   FILL_PLACE_SECTION=su_k3_s07

const DEFAULT_LESSON := "res://data/lessons/sachunterricht_k0.json"
const DEFAULT_SECTION := "su_k0_s05"


func _get_subject_id() -> String:
	return "fill_sachunterricht"


func _build_tasks(_grade_value: int) -> Array[Dictionary]:
	var lesson_path := OS.get_environment("FILL_PLACE_LESSON").strip_edges()
	if lesson_path.is_empty():
		lesson_path = DEFAULT_LESSON
	var wanted_section := OS.get_environment("FILL_PLACE_SECTION").strip_edges()
	if wanted_section.is_empty():
		wanted_section = DEFAULT_SECTION
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(lesson_path))
	if not (parsed is Dictionary):
		return []
	var sections: Variant = (parsed as Dictionary).get("sections", [])
	if not (sections is Array):
		return []
	var section: Dictionary = {}
	for raw_section in (sections as Array):
		if raw_section is Dictionary and str((raw_section as Dictionary).get("id", "")) == wanted_section:
			section = raw_section as Dictionary
			break
	if section.is_empty():
		return []
	var section_title := str(section.get("title", "An die richtige Stelle")).replace(" an die richtige Stelle", "")
	DisplayServer.window_set_title("Fill – " + section_title)
	var tasks := LessonLoader.load_tasks_from_section(section, "de")
	var place_tasks: Array[Dictionary] = []
	var other_tasks: Array[Dictionary] = []
	for task in tasks:
		if str(task.get("type", "")).to_lower() == "place_parts":
			place_tasks.append(task)
		else:
			other_tasks.append(task)
	place_tasks.append_array(other_tasks)
	return place_tasks
