extends SceneTree

const RUNS := 50
const TASKS_PER_SECTION := 10


func _init() -> void:
	var errors: Array[String] = []
	var checked_sections := 0
	var checked_tasks := 0
	for grade in range(5):
		var sections := MathGenerator.get_sections(grade)
		if sections.is_empty():
			errors.append("K%d: keine Abschnitte" % grade)
			continue
		for section_index in sections.size():
			var section: Dictionary = sections[section_index] as Dictionary
			var section_id := str(section.get("id", "?"))
			for run in range(RUNS):
				var tasks := MathGenerator.generate_section(grade, TASKS_PER_SECTION, section_index)
				checked_sections += 1
				if tasks.size() != TASKS_PER_SECTION:
					errors.append("K%d %s: %d statt %d Aufgaben" % [grade, section_id, tasks.size(), TASKS_PER_SECTION])
					continue
				var prompts: Dictionary = {}
				for task in tasks:
					checked_tasks += 1
					var prompt := str(task.get("prompt", ""))
					if prompt.is_empty():
						errors.append("K%d %s: leerer Prompt" % [grade, section_id])
					elif prompts.has(prompt):
						errors.append("K%d %s: doppelter Prompt: %s" % [grade, section_id, prompt])
					else:
						prompts[prompt] = true
					if prompt.length() > 180:
						errors.append("K%d %s: Prompt zu lang: %s" % [grade, section_id, prompt])
					var task_type := str(task.get("type", ""))
					var answer := str(task.get("answer", ""))
					if task_type == "numpad" or task_type == "visual_numpad" or task_type == "drag_count":
						if not answer.is_valid_int():
							errors.append("K%d %s: keine Zahl: %s" % [grade, section_id, prompt])
						else:
							var value := int(answer)
							if value < 0:
								errors.append("K%d %s: negativ: %s" % [grade, section_id, prompt])
							if str(value).length() > 6:
								errors.append("K%d %s: mehr als 6 Ziffern: %s" % [grade, section_id, prompt])
					elif task_type == "number_line":
						if not answer.is_valid_int():
							errors.append("K%d %s: number_line ohne Zahl: %s" % [grade, section_id, prompt])
						elif int(answer) < int(task.get("min", 0)) or int(answer) > int(task.get("max", 0)):
							errors.append("K%d %s: number_line außerhalb: %s" % [grade, section_id, prompt])
					elif task_type == "balance":
						if not answer.is_valid_int():
							errors.append("K%d %s: balance ohne Zahl: %s" % [grade, section_id, prompt])
					elif task_type == "clock_set":
						var clock_re := RegEx.create_from_string("^[0-9]{2}:[0-9]{2}$")
						if clock_re.search(answer) == null:
							errors.append("K%d %s: clock_set ungültig: %s" % [grade, section_id, answer])
					elif task_type == "money_pay":
						if not answer.is_valid_int():
							errors.append("K%d %s: money_pay ohne Zahl: %s" % [grade, section_id, prompt])
					elif task_type == "bar_model":
						if not answer.is_valid_int():
							errors.append("K%d %s: bar_model ohne Zahl: %s" % [grade, section_id, prompt])
						var bar_choices: Variant = task.get("choices", [])
						if not (bar_choices is Array) or not (bar_choices as Array).has(answer):
							errors.append("K%d %s: bar_model Antwort fehlt in Choices: %s" % [grade, section_id, prompt])
					elif task_type == "choice" or task_type == "visual_choice":
						var choices_value: Variant = task.get("choices", [])
						if not (choices_value is Array):
							errors.append("K%d %s: Choices fehlen: %s" % [grade, section_id, prompt])
							continue
						var choices: Array = choices_value as Array
						var values: Array[String] = []
						for choice in choices:
							var value := _choice_value(choice)
							if values.has(value):
								errors.append("K%d %s: doppelte Choice: %s" % [grade, section_id, prompt])
							values.append(value)
						if values.size() < 3:
							errors.append("K%d %s: weniger als 3 Choices: %s" % [grade, section_id, prompt])
						if not values.has(answer):
							errors.append("K%d %s: Antwort nicht in Choices: %s" % [grade, section_id, prompt])
					else:
						errors.append("K%d %s: unbekannter Typ %s: %s" % [grade, section_id, task_type, prompt])
	if errors.is_empty():
		print("check_math OK: %d Abschnitte, %d Aufgaben, 0 Fehler" % [checked_sections, checked_tasks])
		quit(0)
	else:
		for error in errors.slice(0, 80):
			print("FAIL ", error)
		print("check_math FAIL: %d Fehler" % errors.size())
		quit(1)


func _choice_value(choice: Variant) -> String:
	if choice is Dictionary:
		return str((choice as Dictionary).get("value", ""))
	return str(choice)
