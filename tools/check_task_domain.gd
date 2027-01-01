extends SceneTree

## Golden-Master-Test für die Domänenlogik des Aufgaben-Generators
## (TaskTypeConfig, TaskDefaults, TaskValidator, TaskAnswerCalculator).
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-task-domain godot --headless --path . \
##     --script res://tools/check_task_domain.gd
## Golden neu schreiben (nur nach bewusster Verhaltensänderung):
##   ... --script res://tools/check_task_domain.gd -- --write-golden

const GOLDEN_PATH := "res://tools/fixtures/task_domain_golden.json"

var _generator: Control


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


func _helper(name: String, args: Array = []) -> Variant:
	return _generator.callv(name, args)


func _domain_snapshot() -> Dictionary:
	var constants: Dictionary = _generator.get_script().get_script_constant_map()
	var types: Dictionary = constants.get("TASK_TYPES", {})
	var order: Array = constants.get("TYPE_ORDER", [])
	var result := {"types": {}, "order": order, "helpers": {}, "validations": {}}

	for raw_type in (types as Dictionary).keys():
		var type_id := str(raw_type)
		var default_task: Dictionary = _generator.call("_default_task", type_id) as Dictionary
		var entry := {
			"default": default_task,
			"default_answer": _generator.call("_compute_answer", default_task),
			"default_validation": _generator.call("_validate_task", default_task),
			"type_label": _generator.call("_type_label", type_id),
			"type_fields": _generator.call("_type_fields", type_id),
		}
		var prompted: Dictionary = default_task.duplicate(true)
		prompted["prompt"] = "Prüfaufgabe zu %s?" % type_id
		entry["prompt_answer"] = _generator.call("_compute_answer", prompted)
		entry["prompt_validation"] = _generator.call("_validate_task", prompted)
		result["types"][type_id] = entry

	_generator.set("_subject_id", "fill_deutsch")
	result["available_deutsch"] = _generator.call("_available_types")
	result["available_deutsch_include_place_parts"] = _generator.call("_available_types", "place_parts")
	_generator.set("_subject_id", "fill_code")
	result["available_code"] = _generator.call("_available_types")
	_generator.set("_subject_id", "fill_deutsch")

	var helpers: Dictionary = {}
	for shape in ["dot", "bar", "ring", "image"]:
		for target in ["largest", "smallest", "thickest", "thinnest"]:
			for count in [4, 6]:
				var items: Array = _generator.call("_make_size_tap_items", shape, target, count, "res://assets/ui/icon_lemon.png")
				var task := {"type": "size_tap", "shape": shape, "target": target, "items": items}
				var answer: String = _generator.call("_size_tap_answer", task)
				var rects: Array = []
				for item in items:
					rects.append(_generator.call("_size_tap_hit_rect", item, shape))
				helpers["size_tap/%s/%s/%d" % [shape, target, count]] = {
					"items": items,
					"answer": answer,
					"rects": rects,
				}

	var compute_cases := {
		"order": {"type": "order", "tiles": ["a", "b", "c"], "joiner": "-"},
		"match_pairs": {"type": "match_pairs", "pairs": [
			{"left": {"value": "b"}, "right": {"value": "2"}},
			{"left": {"value": "a"}, "right": {"value": "1"}},
		]},
		"spot_error": {"type": "spot_error", "tokens": ["Das", "ist", "falsch", "."], "wrong_index": 2, "fix_choices": ["richtig"], "fix_answer": "richtig"},
		"spot_error_legacy": {"type": "spot_error", "tokens": ["Das", "ist", "falsch", "."], "wrong_index": 1, "fix_choices": ["alt"], "answer": "1:alt"},
		"spot_error_first_fix": {"type": "spot_error", "tokens": ["Das", "ist", "falsch", "."], "wrong_index": 2, "fix_choices": ["neu", "alt"]},
		"number_line": {"type": "number_line", "target": 50},
		"balance": {"type": "balance", "left": 5, "right": 5},
		"bar_model": {"type": "bar_model", "parts": [3, 4, 5], "unknown": 1},
		"clock_set": {"type": "clock_set", "hour": 7, "minute": 5},
		"money_pay": {"type": "money_pay", "price_cents": 350},
		"trace": {"type": "trace", "glyph": "3"},
		"tap_rhythm": {"type": "tap_rhythm", "taps": 2},
		"visual_numpad_plus": {"type": "visual_numpad", "left": 3, "right": 2, "operator": "+"},
		"visual_numpad_minus": {"type": "visual_numpad", "left": 3, "right": 5, "operator": "-"},
		"visual_numpad_empty": {"type": "visual_numpad", "left": 3, "right": 2, "operator": ""},
		"visual_choice_question": {"type": "visual_choice", "left": 3, "right": 2, "operator": "?"},
		"visual_choice_equal": {"type": "visual_choice", "left": 2, "right": 2, "operator": "?"},
		"story": {"type": "story", "cards": [{"value": "b"}, {"value": "a"}], "questions": [{"answer": "x"}, {"answer": "y"}]},
		"sort_bins": {"type": "sort_bins", "bins": [{"id": "b1"}, {"id": "b2"}], "tiles": [
			{"value": "x", "bin": "b1"}, {"value": "y", "bin": "b2"}, {"value": "z", "bin": "b1"},
		]},
		"experiment": {"type": "experiment", "predict_answer": "p", "explain_answer": "e"},
		"experiment_partial": {"type": "experiment", "predict_answer": "p", "explain_answer": ""},
		"scenario": {"type": "scenario", "steps": [{"answer": "a"}, {"answer": "b"}]},
		"source_check": {"type": "source_check", "criteria": [
			{"id": "c2", "correct": true}, {"id": "c1", "correct": true}, {"id": "c3", "correct": false},
		]},
		"scene_tap": {"type": "scene_tap", "answer": "bild_a"},
		"place_parts": {"type": "place_parts", "slots": [
			{"id": "s2", "piece": "p1"}, {"id": "s1", "piece": "p2"},
		]},
		"puzzle_number_house_left": {"type": "puzzle", "puzzle_kind": "number_house", "roof": 10, "left": 4, "right": 6, "missing": "left"},
		"puzzle_number_house_right": {"type": "puzzle", "puzzle_kind": "number_house", "roof": 10, "left": 4, "right": 6, "missing": "right"},
		"puzzle_missing_number_a": {"type": "puzzle", "puzzle_kind": "missing_number", "equation": ["4", "+", "?", "=", "10"]},
		"puzzle_missing_number_b": {"type": "puzzle", "puzzle_kind": "missing_number", "equation": ["?", "-", "3", "=", "5"]},
		"puzzle_missing_number_invalid": {"type": "puzzle", "puzzle_kind": "missing_number", "equation": ["?", "+", "?", "=", "5"]},
		"puzzle_clock_read": {"type": "puzzle", "puzzle_kind": "clock_read", "clock_hour": 3, "clock_minute": 5},
		"puzzle_number_trace": {"type": "puzzle", "puzzle_kind": "number_trace", "glyph": "7"},
		"puzzle_sound_picture": {"type": "puzzle", "puzzle_kind": "sound_picture", "animal": "hund"},
	}
	for key in compute_cases.keys():
		helpers["answer/" + str(key)] = _generator.call("_compute_answer", compute_cases[key])

	_generator.set("_subject_id", "fill_english")
	helpers["answer/puzzle_sound_picture_english"] = _generator.call("_compute_answer", compute_cases["puzzle_sound_picture"])
	_generator.set("_subject_id", "fill_deutsch")

	helpers["puzzle/tokens_array"] = _generator.call("_puzzle_equation_tokens", {"equation": ["1", "+", "2", "=", "3"]})
	helpers["puzzle/tokens_text"] = _generator.call("_puzzle_equation_tokens", {"equation": " 1 + 2 = 3 "})
	helpers["puzzle/split_equation"] = _generator.call("_split_equation_text", " 4 + ? = 10 ")
	var bad_equation: Array[String] = ["4", "+", "?", "=", "10", "x"]
	helpers["puzzle/parse_null"] = _generator.call("_parse_puzzle_equation", bad_equation)

	helpers["spot/tokens_to_sentence"] = _generator.call("_tokens_to_sentence", ["„", "Hallo", ",", "Welt", "!", "“"])
	helpers["spot/sentence_to_tokens"] = _generator.call("_sentence_to_tokens", " „Hallo, Welt!“ (Test) ")
	helpers["spot/display"] = _generator.call("_spot_answer_display", "3:Fehler")
	helpers["spot/display_numeric"] = _generator.call("_spot_answer_display", "abc")
	helpers["spot/fix_answer"] = _generator.call("_spot_fix_answer", {"answer": "2:richtig", "fix_answer": "direkt"})
	helpers["spot/fix_answer_legacy"] = _generator.call("_spot_fix_answer", {"answer": "2:richtig"})
	helpers["spot/fix_answer_empty"] = _generator.call("_spot_fix_answer", {})
	helpers["spot/learn_quiz_facts"] = _generator.call("_learn_quiz_facts", {"info": "A\nB\nA", "info_items": ["C", "D\nC"]})
	helpers["spot/learn_quiz_facts_fallback"] = _generator.call("_learn_quiz_facts", {"info": "A\nB"})

	helpers["format/coin_label_100"] = _generator.call("_format_coin_label", 100)
	helpers["format/coin_label_50"] = _generator.call("_format_coin_label", 50)
	helpers["format/euro_cents"] = _generator.call("_format_euro_cents", 305)
	helpers["format/parse_euro_comma"] = _generator.call("_parse_euro_cents", "3,05 €")
	helpers["format/parse_euro_int"] = _generator.call("_parse_euro_cents", "7")
	helpers["format/parse_euro_invalid"] = _generator.call("_parse_euro_cents", "abc")
	helpers["format/items_to_lines"] = _generator.call("_items_to_lines", ["a", "b"])
	helpers["format/items_to_lines_scalar"] = _generator.call("_items_to_lines", "abc")
	helpers["format/items_to_csv"] = _generator.call("_items_to_csv", ["a", "b"])
	for kind in ["lines", "csv", "choices", "color_choices", "pairs", "json", "sort_bins", "scene_items", "story_cards", "story_questions", "scenario_steps", "criteria", "points", "spot_error", "coins", "int", "float", "index1", "euro", "bool", "cell", "text", "dropdown"]:
		helpers["empty_for_kind/" + kind] = _generator.call("_empty_for_kind", kind)
	helpers["deep_copy/array"] = _generator.call("_deep_copy", [1, {"a": [2]}])
	helpers["deep_copy/scalar"] = _generator.call("_deep_copy", "x")
	result["helpers"] = helpers

	var validation_cases := {
		"missing_prompt": {"type": "choice", "prompt": ""},
		"generic_prompt": {"type": "choice", "prompt": "Wähle die richtige Antwort.", "choices": ["a", "b"], "answer": "a"},
		"teach_fill_generic": {"type": "teach_fill", "prompt": "Was passt?", "choices": ["a", "b"], "answer": "a"},
		"teach_fill_context": {"type": "teach_fill", "prompt": "Was passt?", "passage": "Der Hund bellt.", "choices": ["a", "b"], "answer": "a"},
		"audio_missing_source": {"type": "audio", "prompt": "Hör zu und tippe.", "choices": ["a", "b"], "answer": "a"},
		"choice_missing_answer": {"type": "choice", "prompt": "Welche Zahl ist gerade?", "choices": ["1", "3"], "answer": "2"},
		"color_choice_one": {"type": "color_choice", "prompt": "Drücke auf Rot.", "choices": [{"value": "rot", "label": "Rot", "color": "#E53935"}], "answer": "rot"},
		"color_choice_invalid_hex": {"type": "color_choice", "prompt": "Drücke auf Rot.", "choices": [
			{"value": "rot", "label": "Rot", "color": "rot"}, {"value": "blau", "label": "Blau", "color": "#1E88E5"},
		], "answer": "rot"},
		"color_choice_duplicate": {"type": "color_choice", "prompt": "Drücke auf Rot.", "choices": [
			{"value": "rot", "label": "Rot", "color": "#E53935"}, {"value": "rot2", "label": "Rot2", "color": "#e53935"},
		], "answer": "rot"},
		"color_choice_not_marked": {"type": "color_choice", "prompt": "Drücke auf Rot.", "choices": [
			{"value": "rot", "label": "Rot", "color": "#E53935"}, {"value": "blau", "label": "Blau", "color": "#1E88E5"},
		], "answer": "gruen"},
		"visual_choice_bad_op": {"type": "visual_choice", "prompt": "Welche Zahl?", "choices": ["2", "3"], "answer": "2", "operator": "*"},
		"visual_choice_image": {"type": "visual_choice", "prompt": "Welche Zahl?", "choices": [{"value": "2", "image": "x.png"}, "3"], "answer": "2"},
		"visual_choice_not_int": {"type": "visual_choice", "prompt": "Welche Zahl?", "choices": ["zwei", "3"], "answer": "3"},
		"visual_choice_missing": {"type": "visual_choice", "prompt": "Welche Zahl?", "choices": ["2", "3"], "answer": "4"},
		"order_one": {"type": "order", "prompt": "Bringe in Reihenfolge.", "tiles": ["a"]},
		"pairs_empty": {"type": "match_pairs", "prompt": "Finde die Paare.", "pairs": []},
		"sort_bins_empty": {"type": "sort_bins", "prompt": "Sortiere.", "bins": [], "tiles": []},
		"scene_tap_missing": {"type": "scene_tap", "prompt": "Tippe das richtige Bild.", "items": [{"id": "a"}], "answer": "b"},
		"story_one_card": {"type": "story", "prompt": "Bringe in Ordnung.", "cards": [{"id": "a"}]},
		"story_question_bad": {"type": "story", "prompt": "Bringe in Ordnung.", "cards": [{"id": "a"}, {"id": "b"}], "questions": [{"choices": ["x"], "answer": "y"}]},
		"spot_missing_tokens": {"type": "spot_error", "prompt": "Finde den Fehler.", "tokens": [], "fix_choices": []},
		"spot_bad_answer": {"type": "spot_error", "prompt": "Finde den Fehler.", "tokens": ["a", "b"], "wrong_index": 1, "fix_choices": ["x"], "fix_answer": "x", "answer": "0:x"},
		"number_line_bad": {"type": "number_line", "prompt": "Wo liegt die Zahl?", "min": 10, "max": 10},
		"balance_empty": {"type": "balance", "prompt": "Waage", "weights": []},
		"bar_model_bad_unknown": {"type": "bar_model", "prompt": "Balken", "parts": [1, 2], "unknown": 5, "choices": ["1"], "answer": "1"},
		"clock_set_bad_minute": {"type": "clock_set", "prompt": "Uhr", "hour": 24, "minute": 3},
		"money_pay_zero": {"type": "money_pay", "prompt": "Zahle", "price_cents": 0, "coins": []},
		"trace_one": {"type": "trace", "prompt": "Spure nach", "waypoints": [[0, 0]]},
		"tap_rhythm_zero": {"type": "tap_rhythm", "prompt": "Klatsche", "taps": 0},
		"experiment_bad": {"type": "experiment", "prompt": "Experiment", "predict_choices": ["a"], "explain_choices": ["b"], "predict_answer": "c", "explain_answer": "b"},
		"scenario_bad": {"type": "scenario", "prompt": "Szenario", "steps": [{"choices": ["a"], "answer": "b"}]},
		"source_no_correct": {"type": "source_check", "prompt": "Quelle", "criteria": [{"id": "a", "correct": false}]},
		"puzzle_unknown": {"type": "puzzle", "prompt": "Puzzle", "puzzle_kind": "nein"},
		"puzzle_house_bad": {"type": "puzzle", "prompt": "Haus", "puzzle_kind": "number_house", "roof": 5, "left": 3, "right": 3, "missing": "left", "answer": "3"},
		"puzzle_clock_bad": {"type": "puzzle", "prompt": "Uhr", "puzzle_kind": "clock_read", "clock_hour": 13, "clock_minute": 5, "answer": "13:05", "choices": ["1:00", "2:00", "3:00"]},
		"puzzle_clock_choices": {"type": "puzzle", "prompt": "Uhr", "puzzle_kind": "clock_read", "clock_hour": 3, "clock_minute": 5, "answer": "03:05", "choices": ["03:00", "03:05"]},
		"puzzle_trace_bad": {"type": "puzzle", "prompt": "Zahl", "puzzle_kind": "number_trace", "glyph": "10", "answer": "10", "waypoints": [[0, 0], [1, 1], [2, 2]]},
		"puzzle_sound_bad": {"type": "puzzle", "prompt": "Geräusch", "puzzle_kind": "sound_picture", "animal": "unbekannt", "choices": ["a", "b"], "answer": "a"},
		"place_parts_mismatch": {"type": "place_parts", "prompt": "Ordne zu", "pieces": [{"id": "p1"}, {"id": "p2"}], "slots": [{"id": "s1", "piece": "p1", "rect": [0, 0, 1, 1]}, {"id": "s2", "piece": "p1", "rect": [0, 0, 1, 1]}]},
		"code_same": {"type": "code", "prompt": "Ziel", "start": {"x": 1, "y": 1}, "goal": {"x": 1, "y": 1}},
		"code_outside": {"type": "code", "prompt": "Ziel", "start": {"x": -1, "y": 1}, "goal": {"x": 1, "y": 1}},
		"scratchpad_not_bool": {"type": "choice", "prompt": "Frage", "scratchpad": "ja"},
	}
	for key in validation_cases.keys():
		result["validations"][key] = _generator.call("_validate_task", validation_cases[key])
	result["validation_inputs"] = validation_cases
	return result


func _run() -> void:
	var scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if scene == null:
		printerr("check_task_domain: TaskGenerator.tscn lädt nicht.")
		quit(1)
		return
	_generator = scene.instantiate() as Control
	root.add_child(_generator)
	await process_frame
	await process_frame
	var snapshot := _domain_snapshot()
	var serialized := JSON.stringify(_json_value(snapshot), "\t", false) + "\n"
	var type_count := (_generator.get_script().get_script_constant_map().get("TASK_TYPES", {}) as Dictionary).size()
	_generator.queue_free()

	if OS.get_cmdline_user_args().has("--write-golden"):
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tools/fixtures"))
		var out := FileAccess.open(GOLDEN_PATH, FileAccess.WRITE)
		if out == null:
			printerr("check_task_domain: Golden kann nicht geschrieben werden.")
			quit(1)
			return
		out.store_string(serialized)
		out.close()
		print("check_task_domain: Golden geschrieben (%d Bytes)." % serialized.length())
		quit(0)
		return
	if not FileAccess.file_exists(GOLDEN_PATH):
		printerr("check_task_domain: Golden fehlt: %s" % GOLDEN_PATH)
		quit(1)
		return
	var expected := FileAccess.get_file_as_string(GOLDEN_PATH)
	if expected != serialized:
		var expected_lines := expected.split("\n")
		var actual_lines := serialized.split("\n")
		var shown := 0
		for index in range(mini(expected_lines.size(), actual_lines.size())):
			if expected_lines[index] != actual_lines[index]:
				printerr("check_task_domain: Abweichung Zeile %d:\n  erwartet: %s\n  aktuell:  %s" % [index + 1, expected_lines[index], actual_lines[index]])
				shown += 1
				if shown >= 10:
					break
		if shown == 0:
			printerr("check_task_domain: Länge weicht ab (erwartet %d, aktuell %d Bytes)." % [expected.length(), serialized.length()])
		quit(1)
		return
	print("check_task_domain: OK (Golden identisch, %d Typen)." % type_count)
	quit(0)
