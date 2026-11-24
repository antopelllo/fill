extends LessonControllerBase


func _get_subject_id() -> String:
	return "fill_medienkompetenz"


func _build_tasks(grade: int) -> Array[Dictionary]:
	var section_count := LessonLoader.get_section_count(_subject_id, grade)
	var preferred_section := SaveManager.get_section_index(_subject_id, grade)
	if section_count > 0:
		preferred_section = posmod(preferred_section, section_count)
	return LessonLoader.load_tasks(_subject_id, grade, preferred_section)
