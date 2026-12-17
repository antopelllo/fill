class_name TaskSpeech
extends RefCounted

static func choice_language(task: Dictionary) -> String:
	var explicit := str(task.get("choice_language", "")).strip_edges()
	if not explicit.is_empty():
		return explicit
	return str(task.get("language", "de"))


static func spoken_language(task: Dictionary) -> String:
	var explicit := str(task.get("spoken_language", "")).strip_edges()
	if not explicit.is_empty():
		return explicit
	var task_type := str(task.get("type", "choice")).to_lower()
	if task_type == "audio" or task_type == "dictation":
		return str(task.get("language", "de"))
	return "de"


static func speech_language(task: Dictionary) -> String:
	var prompt_language := str(task.get("prompt_language", "")).strip_edges()
	if not prompt_language.is_empty():
		return prompt_language
	var task_type := str(task.get("type", "choice")).to_lower()
	if task_type == "dictation" or task_type == "keyboard" or task_type == "numpad" or task_type == "visual_numpad" or task_type == "drag_count":
		return spoken_language(task)
	return "de"


static func prompt_is_listening(task: Dictionary) -> bool:
	var prompt := str(task.get("prompt", "")).to_lower()
	for cue in ["welches wort hörst du", "welches geräusch hörst du", "hör zu", "höre zu", "listen", "hear", "sound"]:
		if prompt.contains(cue):
			return true
	return false


static func spoken_button_label(task: Dictionary, spoken: String) -> String:
	if choice_language(task).begins_with("en"):
		return "Listen"
	return "Satz anhören" if spoken.contains(" ") else "Wort anhören"


static func spoken_target(task: Dictionary) -> String:
	var task_type := str(task.get("type", "choice")).to_lower()
	if task_type not in ["choice", "drag", "visual_choice", "color_choice"]:
		return ""
	if not prompt_is_listening(task):
		return ""
	var spoken := str(task.get("spoken", "")).strip_edges()
	if spoken.is_empty():
		return ""
	var prompt := str(task.get("prompt", "")).strip_edges()
	if spoken.to_lower() == prompt.to_lower():
		return ""
	var accepted: Array[String] = []
	var answer := str(task.get("answer", "")).strip_edges()
	if not answer.is_empty():
		accepted.append(answer)
	var extra: Variant = task.get("answers", [])
	if extra is Array:
		for item in extra:
			accepted.append(str(item).strip_edges())
	for candidate in accepted:
		for part in candidate.split("|"):
			if part.strip_edges().to_lower() == spoken.to_lower():
				return spoken
	return ""


static func speech_text(task: Dictionary, scenario_index: int = 0, scenario_steps: Array = []) -> String:
	var task_type := str(task.get("type", "choice")).to_lower()
	var spoken := str(task.get("spoken", "")).strip_edges()
	var text := ""
	if task_type == "dictation" and spoken.is_empty():
		# Im Eltern-Generator ist das Diktatwort die Lösung; ein eigener
		# Vorlesetext ist optional. Ohne diesen Fallback würde bei solchen
		# Aufgaben weder Kontext noch Lösung vorgelesen.
		spoken = str(task.get("answer", "")).strip_edges()
	if (task_type == "dictation" or task_type == "keyboard") and not spoken.is_empty():
		var context := str(task.get("context", "")).strip_edges()
		if context.is_empty():
			text = spoken
		else:
			text = context + " " + spoken + "."
	elif task_type == "scene_tap":
		var command := str(task.get("command", spoken)).strip_edges()
		text = command if not command.is_empty() else str(task.get("prompt", spoken)).strip_edges()
	elif task_type == "scenario" and scenario_index < scenario_steps.size():
		var setup := str(task.get("prompt", spoken)).strip_edges()
		var step: Dictionary = scenario_steps[scenario_index]
		var step_text := str(step.get("prompt", "")).strip_edges()
		text = (setup + " " + step_text).strip_edges() if not step_text.is_empty() else setup
	elif (task_type == "numpad" or task_type == "visual_numpad" or task_type == "drag_count") and not spoken.is_empty():
		text = spoken
	else:
		text = str(task.get("prompt", spoken)).strip_edges()
	if task_type in ["choice", "drag", "visual_choice", "color_choice"]:
		var spoken_target := spoken_target(task)
		if not spoken_target.is_empty():
			text = (text + " " + spoken_target).strip_edges()
	var passage := str(task.get("passage", "")).strip_edges()
	if not passage.is_empty():
		return passage + " " + text
	return text
