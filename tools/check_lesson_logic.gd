extends SceneTree

## Golden-Master-Test für die reinen Text-/Hinweis-/Sprachhelfer der
## LessonShell (TaskHintBuilder, TaskCopy, TaskSpeech).
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-lesson-logic godot --headless --path . \
##     --script res://tools/check_lesson_logic.gd
## Golden neu schreiben:
##   ... --script res://tools/check_lesson_logic.gd -- --write-golden

const GOLDEN_PATH := "res://tools/fixtures/lesson_logic_golden.json"
const TASK_TYPES_PATH := "res://data/task_types.json"

var _shell: Control


func _init() -> void:
	_run.call_deferred()


func _canonical(value: Variant) -> String:
	if value is Dictionary:
		var keys: Array[String] = []
		for key in (value as Dictionary).keys():
			keys.append(str(key))
		keys.sort()
		var parts: Array[String] = []
		for key in keys:
			parts.append(JSON.stringify(key) + ":" + _canonical((value as Dictionary)[key]))
		return "{" + ",".join(parts) + "}"
	if value is Array:
		var parts: Array[String] = []
		for item in (value as Array):
			parts.append(_canonical(item))
		return "[" + ",".join(parts) + "]"
	return JSON.stringify(value)


func _json_value(value: Variant) -> Variant:
	return JSON.parse_string(_canonical(value))


func _set_context(subject_id: String, task: Dictionary) -> void:
	_shell.set("_subject", {"id": subject_id, "display_name": subject_id})
	_shell.set("_task", task.duplicate(true))
	_shell.set("_scenario_index", 0)
	_shell.set("_scenario_steps", [])


func _capture_hints(subject_id: String, task: Dictionary) -> Dictionary:
	_set_context(subject_id, task)
	return {
		"hint_text": _shell.call("_hint_text"),
		"generated_hint": _shell.call("_generated_hint"),
		"solution_answer_text": _shell.call("_solution_answer_text"),
		"speech_text": _shell.call("_speech_text"),
		"spoken_target": _shell.call("_spoken_target"),
		"spoken_button_label": _shell.call("_spoken_button_label", str(task.get("spoken", ""))),
		"choice_language": _shell.call("_choice_language"),
		"spoken_language": _shell.call("_spoken_language"),
		"speech_language": _shell.call("_speech_language"),
		"shows_count_marks": _shell.call("_task_shows_count_marks"),
		"has_scratchpad": _shell.call("_task_has_scratchpad"),
	}


func _task_from_config(type_id: String, type_data: Dictionary) -> Dictionary:
	var task := {
		"id": "golden_%s" % type_id,
		"type": type_id,
		"prompt": str(type_data.get("default_prompt", "Prüfaufgabe")),
		"answer": "",
		"spoken": "",
		"hint": "",
		"passage": "",
		"scratchpad": false,
	}
	for raw_field in (type_data.get("fields", []) as Array):
		if raw_field is Dictionary:
			var field := raw_field as Dictionary
			task[str(field.get("key", ""))] = field.get("default", "")
	var extras: Variant = type_data.get("extras", {})
	if extras is Dictionary:
		for key in (extras as Dictionary).keys():
			task[str(key)] = (extras as Dictionary)[key]
	return task


func _snapshot() -> Dictionary:
	var result := {"types": {}, "encouragement": {}, "grammar_hints": {}, "math_hints": {}, "speech_cases": {}, "solution_cases": {}, "grades": {}}
	var config: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TASK_TYPES_PATH)) as Dictionary
	var types: Dictionary = config.get("types", {}) as Dictionary
	for raw_type in (types as Dictionary).keys():
		var type_id := str(raw_type)
		var task := _task_from_config(type_id, types[raw_type] as Dictionary)
		result["types"][type_id] = _capture_hints("fill_deutsch", task)
		result["encouragement"][type_id] = _shell.call("_encouragement", type_id)

	var grammar_cases := [
		"Welches Wort ist ein Adjektiv?", "Welches Wort ist ein Nomen?", "Welches Wort ist ein Verb?",
		"Welcher Artikel passt?", "Was ist das Subjekt?", "Was ist das Prädikat?", "Was ist das Objekt?",
		"Welche Zeitform ist das?", "Ist das Einzahl oder Mehrzahl?", "Wie viele Silben hat das Wort?",
		"Ist das ein Vokal?", "Welcher Anlaut ist zu hören?", "Welche Wörter reimen sich?",
		"Welche Konjunktion verbindet die Sätze?", "Welches Satzglied ist „der Hund“?",
		"Welche Wortart ist „schnell“?",
	]
	for prompt in grammar_cases:
		var task := {"type": "choice", "prompt": prompt, "choices": ["a", "b"], "answer": "a"}
		_set_context("fill_deutsch", task)
		result["grammar_hints"][str(prompt)] = {"hint": _shell.call("_hint_text"), "generated": _shell.call("_generated_hint")}
	# Grammatikhinweis greift nur in Deutsch, nicht in anderen Fächern.
	_set_context("fill_math", {"type": "choice", "prompt": "Welches Wort ist ein Adjektiv?", "answer": "a"})
	result["grammar_hints"]["fremdfach"] = _shell.call("_hint_text")

	var math_prompts := [
		"Wie viele Einer hat die Zahl?",
		"Wie viel Uhr ist es?",
		"Wie viel fehlt bis zur Waage?",
		"Wo liegt die Zahl am Zahlenstrahl?",
		"Wie lang ist der Streifen?",
		"Wie viel Geld brauchst du in Cent?",
		"Runde auf die Zehnerstelle.",
		"Rechne schriftlich.",
		"Wie groß ist der Rest?",
		"Wie viele Meter sind das?",
		"Erkenne den Bruch.",
		"Wie ist der Durchschnitt?",
		"Wie groß ist der Umfang?",
		"Wie groß ist die Fläche?",
		"Ist die Zahl gerade?",
		"Wie heißt der Nachfolger?",
		"Welche Zahl ist größer?",
		"Ordne die Zahlen.",
		"Verdopple die Zahl.",
		"Setze die Reihe fort.",
		"Was fehlt?",
		"Wie viele Ecken hat die Form?",
		"Wie viel ist 12 geteilt durch 3?",
		"Wie viel ist 4 mal 3?",
		"Wie viel ist 10 minus 4?",
		"Wie viel ist 10 plus 4?",
		"Zähle die Punkte.",
		"Eine ganz andere Aufgabe.",
	]
	for prompt in math_prompts:
		var task := {"type": "visual_numpad", "prompt": prompt, "left": 2, "right": 3, "operator": "+", "answer": "5"}
		_set_context("fill_math", task)
		result["math_hints"][str(prompt)] = _shell.call("_hint_text")
	# Zählhilfe ohne Zählmarken.
	_set_context("fill_math", {"type": "numpad", "prompt": "Zähle die Punkte.", "answer": "3"})
	result["math_hints"]["zaehlen_ohne_marken"] = _shell.call("_hint_text")

	var speech_cases := {
		"choice_spoken_target": {
			"subject": "fill_deutsch",
			"task": {"type": "choice", "prompt": "Welches Wort hörst du?", "spoken": "Hund", "choices": ["Hund", "Katze"], "answer": "Hund"},
		},
		"choice_spoken_not_answer": {
			"subject": "fill_deutsch",
			"task": {"type": "choice", "prompt": "Welches Wort hörst du?", "spoken": "Vogel", "choices": ["Hund", "Katze"], "answer": "Hund"},
		},
		"choice_english": {
			"subject": "fill_english",
			"task": {"type": "choice", "prompt": "What is the color?", "spoken": "red", "choice_language": "en", "choices": ["red", "blue"], "answer": "red", "language": "en"},
		},
		"drag_spoken": {
			"subject": "fill_deutsch",
			"task": {"type": "drag", "prompt": "Hör zu und ziehe.", "spoken": "Haus", "choices": ["Haus", "Maus"], "answer": "Haus"},
		},
		"dictation_context": {
			"subject": "fill_deutsch",
			"task": {"type": "dictation", "prompt": "Schreibe das Wort.", "context": "Der Hund bellt.", "spoken": "bellt", "answer": "bellt", "passage": "Tiergeschichte"},
		},
		"dictation_answer_fallback": {
			"subject": "fill_deutsch",
			"task": {"type": "dictation", "prompt": "Schreibe das Wort.", "answer": "Hund"},
		},
		"scene_tap_command": {
			"subject": "fill_deutsch",
			"task": {"type": "scene_tap", "prompt": "Tippe auf das Bild.", "command": "Tippe auf den Hund."},
		},
		"scenario_step": {
			"subject": "fill_deutsch",
			"task": {"type": "scenario", "prompt": "Was tust du?", "spoken": "Szenario"},
		},
		"numpad_spoken": {
			"subject": "fill_math",
			"task": {"type": "numpad", "prompt": "Rechne.", "spoken": "Wie viel ist zwei plus drei?", "answer": "5"},
		},
		"keyboard_english": {
			"subject": "fill_english",
			"task": {"type": "keyboard", "prompt": "Write the word.", "language": "en", "answer": "dog", "prompt_language": ""},
		},
		"audio_language": {
			"subject": "fill_deutsch",
			"task": {"type": "audio", "prompt": "Hör zu.", "language": "en", "prompt_language": "de"},
		},
	}
	for key in speech_cases.keys():
		var entry: Dictionary = speech_cases[key]
		_set_context(str(entry["subject"]), entry["task"] as Dictionary)
		if key == "scenario_step":
			_shell.set("_scenario_steps", [{"prompt": "Du findest ein Portemonnaie."}])
			_shell.set("_scenario_index", 0)
		result["speech_cases"][key] = {
			"speech_text": _shell.call("_speech_text"),
			"spoken_target": _shell.call("_spoken_target"),
			"spoken_button_label": _shell.call("_spoken_button_label", str((entry["task"] as Dictionary).get("spoken", ""))),
			"choice_language": _shell.call("_choice_language"),
			"spoken_language": _shell.call("_spoken_language"),
			"speech_language": _shell.call("_speech_language"),
			"prompt_is_listening": _shell.call("_prompt_is_listening"),
		}

	var solution_cases := {
		"sort_bins": {"type": "sort_bins", "answer": "b1:a,c|b2:d", "bins": [
			{"id": "b1", "label": "Nomen"}, {"id": "b2", "label": "Verben"},
		]},
		"place_parts": {"type": "place_parts", "answer": "s1:p1|s2:p2"},
		"plain": {"type": "choice", "answer": "a|b"},
		"empty": {"type": "choice"},
	}
	for key in solution_cases.keys():
		_set_context("fill_deutsch", solution_cases[key])
		result["solution_cases"][key] = _shell.call("_solution_answer_text")

	for grade in [-2, 0, 1, 2, 3, 4, 9]:
		result["grades"][str(grade)] = _shell.call("_grade_label", grade)
	return result


func _run() -> void:
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		printerr("check_lesson_logic: LessonShell.tscn lädt nicht.")
		quit(1)
		return
	_shell = scene.instantiate() as Control
	root.add_child(_shell)
	await process_frame
	await process_frame
	var snapshot := _snapshot()
	var serialized := JSON.stringify(_json_value(snapshot), "\t", false) + "\n"
	_shell.queue_free()

	if OS.get_cmdline_user_args().has("--write-golden"):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/fixtures"))
		var out := FileAccess.open(GOLDEN_PATH, FileAccess.WRITE)
		if out == null:
			printerr("check_lesson_logic: Golden kann nicht geschrieben werden.")
			quit(1)
			return
		out.store_string(serialized)
		out.close()
		print("check_lesson_logic: Golden geschrieben (%d Bytes)." % serialized.length())
		quit(0)
		return
	if not FileAccess.file_exists(GOLDEN_PATH):
		printerr("check_lesson_logic: Golden fehlt: %s" % GOLDEN_PATH)
		quit(1)
		return
	var expected := FileAccess.get_file_as_string(GOLDEN_PATH)
	if expected != serialized:
		var expected_lines := expected.split("\n")
		var actual_lines := serialized.split("\n")
		var shown := 0
		for index in range(mini(expected_lines.size(), actual_lines.size())):
			if expected_lines[index] != actual_lines[index]:
				printerr("check_lesson_logic: Abweichung Zeile %d:\n  erwartet: %s\n  aktuell:  %s" % [index + 1, expected_lines[index], actual_lines[index]])
				shown += 1
				if shown >= 10:
					break
		if shown == 0:
			printerr("check_lesson_logic: Länge weicht ab (erwartet %d, aktuell %d Bytes)." % [expected.length(), serialized.length()])
		quit(1)
		return
	# Vorlesetexte: Lücken und Pfeile werden zu Pausen statt „Unterstrich“/„Pfeil“.
	var tts_script: Variant = load("res://src/autoload/TTSManager.gd")
	var speech_cases := {
		"Ziehe das richtige Wort in die Lücke: Der ___ bellt.": "Ziehe das richtige Wort in die Lücke: Der … bellt.",
		"Welches Satzzeichen fehlt? „Das ist toll_“": "Welches Satzzeichen fehlt? „Das ist toll …“",
		"Ziehe die Mehrzahl: ein Baum → ___.": "Ziehe die Mehrzahl: ein Baum – ….",
		"Ohne Lücke.": "Ohne Lücke.",
	}
	for raw in speech_cases:
		var cleaned := str(tts_script.clean_for_speech(raw))
		if cleaned != str(speech_cases[raw]):
			printerr("check_lesson_logic: Vorlesetext „%s“ wird zu „%s“ statt „%s“." % [raw, cleaned, speech_cases[raw]])
			quit(1)
			return
	# Hörwort und englischer Lesetext bekommen ihre eigene Stimme.
	var listen_task := {"type": "choice", "prompt": "Welches Wort hörst du?", "spoken": "apple", "spoken_language": "en", "answer": "apple", "choices": ["apple", "dog"]}
	var passage_task := {"type": "choice", "prompt": "Wer ist Tom?", "passage": "Tom is my friend.", "language": "en", "answer": "a friend", "choices": ["a friend", "a dog"]}
	var reading_task := {"type": "choice", "prompt": "Lies und tippe auf das passende Bild: Der Hund läuft.", "speech_prompt": "Lies den Satz und tippe auf das passende Bild.", "answer": "Hund", "choices": ["Hund", "Katze"]}
	var german_task := {"type": "choice", "prompt": "Welches Tier bellt?", "answer": "Hund", "choices": ["Hund", "Katze"]}
	var part_cases := [
		[listen_task, [["Welches Wort hörst du?", "de"], ["apple", "en"]]],
		[passage_task, [["Tom is my friend.", "en"], ["Wer ist Tom?", "de"]]],
		[reading_task, [["Lies den Satz und tippe auf das passende Bild.", "de"]]],
		[german_task, [["Welches Tier bellt?", "de"]]],
		[{"type": "scene_tap", "prompt": "Hör zu und tippe auf das richtige Bild.", "spoken": "water", "spoken_language": "en", "answer": "water"}, [["Hör zu und tippe auf das richtige Bild.", "de"], ["water", "en"]]],
	]
	for case in part_cases:
		var parts := TaskSpeech.speech_parts(case[0] as Dictionary)
		if JSON.stringify(parts) != JSON.stringify(case[1]):
			printerr("check_lesson_logic: Vorlese-Teile %s statt %s." % [JSON.stringify(parts), JSON.stringify(case[1])])
			quit(1)
			return
	# Auswahlaufgaben vergleichen exakt: Schreibweise ist dort oft der Lerninhalt.
	var nomen_task := {"type": "choice", "answer": "Hund", "choices": ["Hund", "hund", "HUND"]}
	var spot_task := {"type": "spot_error", "answer": "1:essen", "wrong_index": 1, "fix_choices": ["eßen", "essen"]}
	var parent_task := {"type": "choice", "answer": "hund", "choices": ["Hund", "Katze"]}
	var typed_task := {"type": "keyboard", "answer": "Haus"}
	var answer_cases := [
		[nomen_task, "Hund", true], [nomen_task, "hund", false], [nomen_task, "HUND", false],
		[spot_task, "1:essen", true], [spot_task, "1:eßen", false],
		[parent_task, "Hund", true], [typed_task, "haus", true],
	]
	for case in answer_cases:
		var correct := LessonAnswerCheck.is_correct(str(case[1]), case[0] as Dictionary)
		if correct != bool(case[2]):
			printerr("check_lesson_logic: Antwort „%s“ bei %s gilt als %s." % [case[1], str(case[0]), "richtig" if correct else "falsch"])
			quit(1)
			return
	print("check_lesson_logic: OK (Golden identisch, Vorlesetexte bereinigt, Auswahl exakt).")
	quit(0)
