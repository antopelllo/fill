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


## Sprache eines Lesetextes: `passage_language`, sonst die Aufgabensprache.
static func passage_language(task: Dictionary) -> String:
	var explicit := str(task.get("passage_language", "")).strip_edges()
	if not explicit.is_empty():
		return explicit
	for key in ["language", "choice_language"]:
		var value := str(task.get(key, "")).strip_edges()
		if not value.is_empty():
			return value
	return speech_language(task)


## Vorlesen in Teilen mit eigener Stimme: [[Text, Sprache], …]. So liest die
## deutsche Stimme die Anweisung und die englische das Hörwort bzw. den Lesetext.
static func speech_parts(task: Dictionary, scenario_index: int = 0, scenario_steps: Array = []) -> Array:
	var language := speech_language(task)
	var text := speech_text(task, scenario_index, scenario_steps)
	var task_type := str(task.get("type", "choice")).to_lower()
	if task_type == "scene_tap" and not task.has("command") and str(task.get("speech_prompt", "")).strip_edges().is_empty():
		# Hör-Tippaufgabe: deutsche Anweisung, dann das Zielwort in seiner Sprache.
		var target_word := str(task.get("spoken", "")).strip_edges()
		var target_language := spoken_language(task)
		var instruction := str(task.get("prompt", "")).strip_edges()
		if not target_word.is_empty() and target_language != language and not instruction.is_empty():
			return [[instruction, language], [target_word, target_language]]
	var parts: Array = []
	var passage := str(task.get("passage", "")).strip_edges()
	if not passage.is_empty() and text.begins_with(passage + " "):
		var passage_lang := passage_language(task)
		if passage_lang != language:
			parts.append([passage, passage_lang])
			text = text.substr(passage.length() + 1).strip_edges()
	var target := spoken_target(task)
	var target_lang := spoken_language(task)
	if not target.is_empty() and target_lang != language and text.ends_with(" " + target):
		var head := text.substr(0, text.length() - target.length()).strip_edges()
		parts.append([head, language])
		parts.append([target, target_lang])
	else:
		parts.append([text, language])
	if parts.size() == 1 and passage.is_empty():
		return parts
	# Benachbarte Teile gleicher Sprache zusammenfassen.
	var merged: Array = []
	for part in parts:
		if not merged.is_empty() and str(merged[-1][1]) == str(part[1]):
			merged[-1][0] = str(merged[-1][0]) + " " + str(part[0])
		else:
			merged.append(part)
	return merged


static func speech_text(task: Dictionary, scenario_index: int = 0, scenario_steps: Array = []) -> String:
	var task_type := str(task.get("type", "choice")).to_lower()
	var spoken := str(task.get("spoken", "")).strip_edges()
	var text := ""
	# Leseübungen: `speech_prompt` ersetzt beim Vorlesen den Aufgabentext, damit
	# z. B. „Lies und tippe …: Der Hund läuft.“ nur die Anweisung vorliest.
	var speech_prompt := str(task.get("speech_prompt", "")).strip_edges()
	if not speech_prompt.is_empty() and task_type != "dictation" and task_type != "keyboard":
		var override_passage := str(task.get("passage", "")).strip_edges()
		return speech_prompt if override_passage.is_empty() else override_passage + " " + speech_prompt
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
