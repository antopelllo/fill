extends LessonControllerBase


func _get_subject_id() -> String:
	return "fill_math"


func _build_tasks(grade: int) -> Array[Dictionary]:
	var base_count := MathGenerator.get_section_count(grade)
	var generated: Array[Dictionary] = []
	if TaskLibrary.is_enabled():
		generated.append_array(TaskLibrary.get_sections(_subject_id, grade))
	if is_instance_valid(ContentPacks):
		generated.append_array(ContentPacks.get_sections(_subject_id, grade))
	var section_count := base_count + generated.size()
	if section_count <= 0:
		return []
	var preferred_section := posmod(SaveManager.get_section_index(_subject_id, grade), section_count)
	if preferred_section >= base_count:
		var generated_section: Dictionary = generated[preferred_section - base_count]
		return LessonLoader.prepare_section_tasks(generated_section, str(generated_section.get("_generated_language", "de")))
	var stats := AnalyticsManager.get_stats(_subject_id)
	var total_questions := int(stats.get("total_questions", 0))
	MathGenerator.difficulty = 1.0
	if total_questions >= 20:
		var accuracy := AnalyticsManager.get_accuracy(_subject_id)
		MathGenerator.difficulty = clampf(0.8 + accuracy * 0.4, 0.8, 1.15)
	return MathGenerator.generate_section(grade, 10, preferred_section)
