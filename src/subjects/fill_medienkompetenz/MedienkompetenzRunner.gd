extends LessonControllerBase


func _get_subject_id() -> String:
	return "fill_medienkompetenz"


func _build_tasks(grade: int) -> Array[Dictionary]:
	var launch_mode := str(_launch.get("mode", ""))
	if launch_mode == "module":
		var section_id := str(_launch.get("section_id", ""))
		var module_tasks := LessonLoader.load_tasks_by_id(_subject_id, grade, section_id)
		if not module_tasks.is_empty():
			return module_tasks
	if launch_mode == "exam":
		return _build_exam_tasks(grade)
	var section_count := LessonLoader.get_section_count(_subject_id, grade)
	var preferred_section := SaveManager.get_section_index(_subject_id, grade)
	if section_count > 0:
		preferred_section = posmod(preferred_section, section_count)
	return LessonLoader.load_tasks(_subject_id, grade, preferred_section)


func _build_exam_tasks(grade: int) -> Array[Dictionary]:
	var scheme_id := str(_launch.get("scheme_id", ""))
	var level := FuehrerscheinManager.get_level(scheme_id, grade)
	var modules_value: Variant = level.get("modules", [])
	var modules: Array = []
	if modules_value is Array:
		modules = modules_value as Array
	if modules.is_empty():
		return []
	var target := FuehrerscheinManager.get_exam_question_count(scheme_id, grade)
	var per_module := maxi(1, int(ceil(float(target) / float(modules.size()))))
	var pool: Array[Dictionary] = []
	for module_value in modules:
		if not (module_value is Dictionary):
			continue
		var section_id := str((module_value as Dictionary).get("section_id", ""))
		var tasks := LessonLoader.load_tasks_by_id(_subject_id, grade, section_id)
		if tasks.is_empty():
			continue
		tasks.shuffle()
		for index in mini(per_module, tasks.size()):
			pool.append(tasks[index])
	pool.shuffle()
	if pool.size() > target:
		pool.resize(target)
	return pool
