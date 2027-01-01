extends SceneTree

# Prüft den reinen Programm-Simulator (CodeSimulator):
# - jede lösbare Aufgabe aus code_k1–k4 hat eine Lösung ≤ max_commands,
# - gespeicherte Lösungen / Parsons-Programme erreichen das Ziel,
# - Debug-Startprogramme lösen die Aufgabe NICHT, Vorhersage-Antworten stimmen,
# - Altformat (`repeat` an Einzelbefehlen) und Wiederhole-Blöcke verhalten sich gleich,
# - Wiederhole-Blöcke zählen nicht selbst gegen das Befehlslimit,
# - Spezialsteine (Eis, Sprung) funktionieren mit Ereignissen,
# - Bedingungen: until_goal, if, Endlos-Schutz, Zählregel, mehrere Gärten.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_simulator.gd

const GRADES := [1, 2, 3, 4]

var _errors: Array[String] = []
var _checked := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	for grade in GRADES:
		_check_grade(grade)
	_check_equivalence()
	_check_counting()
	_check_specials_events()
	_check_functions()
	_check_absolute()
	_check_conditions()
	_check_winter()
	_finish()


func _tasks_of_grade(grade: int) -> Array[Dictionary]:
	var path := "res://data/lessons/code_k%d.json" % grade
	var file := FileAccess.open(path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var tasks: Array[Dictionary] = []
	for raw_section in (parsed as Dictionary).get("sections", []):
		var section: Dictionary = raw_section
		for raw_task in section.get("tasks", []):
			var task: Dictionary = loader._normalize_task(raw_task as Dictionary, section)
			if not task.is_empty():
				tasks.append(task)
	return tasks


func _check_grade(grade: int) -> void:
	var tasks := _tasks_of_grade(grade)
	if tasks.is_empty():
		_errors.append("Klasse %d: keine Aufgaben geladen." % grade)
	for task in tasks:
		var task_id := str(task.get("id", "?"))
		var mode := str(task.get("mode", "move"))
		var sim := CodeSimulator.from_task(task)
		var limit := int(task.get("max_commands", 8))
		var allow_loops := bool(task.get("loops", true))
		var absolute := str(task.get("controls", "turn")) == "absolute"
		match mode:
			"move", "collect", "loop":
				_checked += 1
				var solution: Array = task.get("solution", [])
				if int(task.get("function_limit", 0)) > 0:
					_check_function_task(task, sim, limit)
					continue
				if CodeSimulator.contains_condition(solution) or not (task.get("variants", []) as Array).is_empty():
					_check_condition_task(task)
					continue
				if sim.has_specials():
					if solution.is_empty():
						_errors.append("%s: Spezialaufgabe ohne Lösung." % task_id)
						continue
					var normalized := CodeSimulator.normalize_program(solution)
					var result := sim.run(normalized)
					if not bool(result.get("success", false)):
						_errors.append("%s: gespeicherte Lösung scheitert (%s)." % [task_id, result.get("reason", result.get("outcome", ""))])
					if CodeSimulator.count_commands(normalized) > limit:
						_errors.append("%s: Lösung überschreitet das Limit." % task_id)
				else:
					var found := sim.solve(limit, allow_loops, absolute)
					if found.is_empty():
						_errors.append("%s: Solver findet keine Lösung ≤ %d." % [task_id, limit])
						continue
					var run_result := sim.run(found)
					if not bool(run_result.get("success", false)):
						_errors.append("%s: Solver-Lösung scheitert (%s)." % [task_id, run_result.get("outcome", "")])
					if CodeSimulator.count_commands(found) > limit:
						_errors.append("%s: Solver-Lösung zu lang." % task_id)
					if not solution.is_empty():
						var stored := sim.run(CodeSimulator.normalize_program(solution))
						if not bool(stored.get("success", false)):
							_errors.append("%s: gespeicherte Lösung scheitert." % task_id)
					var par := int(task.get("par", 0))
					if par > 0:
						# Python (Validator/Generator) und GDScript müssen dasselbe Minimum finden.
						var stored_program := CodeSimulator.normalize_program(solution)
						var uses_loops := CodeSimulator.contains_repeat(stored_program) and allow_loops
						if CodeSimulator.count_commands(stored_program) != par:
							_errors.append("%s: par %d passt nicht zur Lösung." % [task_id, par])
						if par > 1 and not sim.solve(par - 1, uses_loops, absolute).is_empty():
							_errors.append("%s: GDScript findet ein kürzeres Programm als par %d." % [task_id, par])
						var best := sim.solve(par, uses_loops, absolute)
						if best.is_empty() or CodeSimulator.count_commands(best) != par:
							_errors.append("%s: GDScript-Löser erreicht par %d nicht." % [task_id, par])
			"debug":
				_checked += 1
				var debug_program := CodeSimulator.normalize_program(task.get("initial_commands", []))
				var debug_result := sim.run(debug_program)
				if bool(debug_result.get("success", false)):
					_errors.append("%s: Debug-Startprogramm löst die Aufgabe bereits." % task_id)
				var debug_found := sim.solve(limit, allow_loops, absolute)
				if debug_found.is_empty():
					_errors.append("%s: Debug-Aufgabe nicht lösbar." % task_id)
			"predict":
				_checked += 1
				var predict_program := CodeSimulator.normalize_program(task.get("initial_commands", []))
				var predict_result := sim.run(predict_program)
				if str(predict_result.get("outcome", "")) != str(task.get("answer", "")):
					_errors.append("%s: Vorhersage %s statt %s." % [task_id, predict_result.get("outcome", ""), task.get("answer", "")])
			"parsons":
				_checked += 1
				var parsons_program := CodeSimulator.normalize_program(task.get("program", []))
				var parsons_result := sim.run(parsons_program)
				if not bool(parsons_result.get("success", false)):
					_errors.append("%s: Parsons-Programm löst nicht." % task_id)
				if CodeSimulator.count_commands(parsons_program) > limit:
					_errors.append("%s: Parsons-Programm überschreitet das Limit." % task_id)
			_:
				pass


func _check_function_task(task: Dictionary, sim: CodeSimulator, limit: int) -> void:
	var task_id := str(task.get("id", "?"))
	var main_program := CodeSimulator.normalize_program(task.get("solution", []))
	var spell := CodeSimulator.normalize_program(task.get("solution_function", []))
	if main_program.is_empty() or spell.is_empty():
		_errors.append("%s: Zauberspruch-Aufgabe ohne Lösung." % task_id)
		return
	sim.function_body = spell
	var result := sim.run(main_program)
	if not bool(result.get("success", false)):
		_errors.append("%s: Zauberspruch-Lösung scheitert (%s)." % [task_id, result.get("reason", result.get("outcome", ""))])
	if CodeSimulator.count_commands(main_program) > limit:
		_errors.append("%s: Hauptprogramm überschreitet das Limit." % task_id)
	if CodeSimulator.count_commands(spell) > int(task.get("function_limit", 0)):
		_errors.append("%s: Zauberspruch ist zu lang." % task_id)
	sim.function_body = []
	if not sim.solve(limit, true).is_empty():
		_errors.append("%s: Aufgabe ist auch ohne Zauberspruch im Limit lösbar." % task_id)


func _simple_task() -> Dictionary:
	return {
		"start": Vector2i(0, 0), "goal": Vector2i(4, 0), "facing": "east",
		"walls": [], "collectibles": []
	}


func _check_equivalence() -> void:
	var task := _simple_task()
	var sim := CodeSimulator.from_task(task)
	var legacy := [{"kind": "forward", "repeat": 4}]
	var block := [{"kind": "repeat", "times": 4, "body": [{"kind": "forward"}]}]
	var flat := [{"kind": "forward"}, {"kind": "forward"}, {"kind": "forward"}, {"kind": "forward"}]
	for variant in [legacy, block, flat]:
		var result := sim.run(variant)
		if not bool(result.get("success", false)) or result.get("cell") != Vector2i(4, 0):
			_errors.append("Äquivalenz: Variante erreicht das Ziel nicht (%s)." % str(variant))
	# Quadrat: Wiederhole 4× [Vorwärts, Rechts] endet auf dem Startfeld.
	var square := [{"kind": "repeat", "times": 4, "body": [{"kind": "forward"}, {"kind": "right"}]}]
	var square_task := {"start": Vector2i(1, 1), "goal": Vector2i(1, 2), "facing": "east"}
	var square_sim := CodeSimulator.from_task(square_task)
	var square_result := square_sim.run(square)
	if square_result.get("cell") != Vector2i(1, 1) or int(square_result.get("facing")) != 0:
		_errors.append("Äquivalenz: Quadrat endet nicht auf dem Startfeld.")
	# Mauer: crash-Ereignis und Ergebnis Wand.
	var wall_task := _simple_task()
	wall_task["walls"] = [Vector2i(2, 0)]
	var wall_sim := CodeSimulator.from_task(wall_task)
	var wall_result := wall_sim.run(legacy)
	if str(wall_result.get("outcome")) != "Wand" or str(wall_result.get("reason")) != "mauer":
		_errors.append("Mauer: erwartet Wand/mauer, erhalten %s/%s." % [wall_result.get("outcome"), wall_result.get("reason")])
	var last: Dictionary = (wall_result.get("events") as Array).back()
	if str(last.get("type")) != "crash" or last.get("target") != Vector2i(2, 0):
		_errors.append("Mauer: letztes Ereignis ist kein crash auf (2,0).")
	# Sterne: eingesammelt bzw. verpasst.
	var star_task := _simple_task()
	star_task["collectibles"] = [Vector2i(2, 0)]
	if not bool(CodeSimulator.from_task(star_task).run(legacy).get("success", false)):
		_errors.append("Sterne: Weg über den Stern ist nicht erfolgreich.")
	star_task["collectibles"] = [Vector2i(2, 1)]
	var miss_result := CodeSimulator.from_task(star_task).run(legacy)
	if str(miss_result.get("outcome")) != "Nicht am Ziel" or (miss_result.get("remaining") as Array).size() != 1:
		_errors.append("Sterne: fehlender Stern wird nicht gemeldet.")
	# Ereignis-Pfade: Block-Inhalt trägt [Blockindex, Innenindex].
	var events: Array = sim.run(block).get("events")
	if events.size() != 4 or (events[0] as Dictionary).get("path") != [0, 0]:
		_errors.append("Ereignisse: Block-Pfad [0,0] fehlt.")


func _check_counting() -> void:
	var program := [
		{"kind": "forward"},
		{"kind": "repeat", "times": 3, "body": [{"kind": "forward"}, {"kind": "right"}]},
		{"kind": "left"}
	]
	if CodeSimulator.count_commands(program) != 4:
		_errors.append("Zählen: erwartet 4 Befehle, erhalten %d." % CodeSimulator.count_commands(program))
	if CodeSimulator.has_empty_repeat(program):
		_errors.append("Zählen: Block ist nicht leer.")
	if not CodeSimulator.has_empty_repeat([{"kind": "repeat", "times": 2, "body": []}]):
		_errors.append("Zählen: leerer Block wird nicht erkannt.")
	var nested := CodeSimulator.normalize_command({
		"kind": "repeat", "times": 2,
		"body": [{"kind": "repeat", "times": 2, "body": [{"kind": "forward"}]}, {"kind": "forward"}]
	})
	if (nested.get("body") as Array).size() != 1:
		_errors.append("Normalisieren: verschachtelte Schleife wurde nicht entfernt.")


func _check_specials_events() -> void:
	var found := false
	for task in _tasks_of_grade(1):
		if str(task.get("id", "")) != "code_k1_s07_t01":
			continue
		found = true
		var sim := CodeSimulator.from_task(task)
		var result := sim.run(CodeSimulator.normalize_program(task.get("solution", [])))
		var types: Array[String] = []
		for event in result.get("events", []):
			types.append(str((event as Dictionary).get("type", "")))
		if not types.has("place_ice") or not bool(result.get("success", false)):
			_errors.append("Spezial: Eisstein-Lösung läuft nicht (%s)." % str(types))
		var blocked := sim.run([{"kind": "forward"}, {"kind": "forward"}])
		if str(blocked.get("reason")) != "wasser":
			_errors.append("Spezial: Wasser blockiert nicht (%s)." % blocked.get("reason"))
	if not found:
		_errors.append("Spezial: Aufgabe code_k1_s07_t01 fehlt.")


func _check_functions() -> void:
	var task := _simple_task()
	task["function"] = [{"kind": "forward"}, {"kind": "forward"}]
	var sim := CodeSimulator.from_task(task)
	var result := sim.run([{"kind": "call"}, {"kind": "call"}])
	if str(result.get("outcome")) != "Ziel":
		_errors.append("Unterprogramm: zweimal Aufruf erreicht das Ziel nicht (%s)." % result.get("outcome"))
	var events: Array = result.get("events")
	if events.is_empty() or str((events[0] as Dictionary).get("scope")) != "fn" or (events[0] as Dictionary).get("call_path") != [0]:
		_errors.append("Unterprogramm: Ereignisse tragen nicht scope/call_path.")
	var no_function := CodeSimulator.from_task(_simple_task())
	var broken := no_function.run([{"kind": "call"}])
	if str(broken.get("reason")) != "kein_unterprogramm":
		_errors.append("Unterprogramm: Aufruf ohne Unterprogramm meldet %s." % broken.get("reason"))


func _check_absolute() -> void:
	var task := {"start": Vector2i(0, 0), "goal": Vector2i(2, 1), "facing": "east"}
	var sim := CodeSimulator.from_task(task)
	var program := [
		{"kind": "go", "dir": "east"}, {"kind": "go", "dir": "east"}, {"kind": "go", "dir": "south"}
	]
	var result := sim.run(program)
	if str(result.get("outcome")) != "Ziel":
		_errors.append("Feste Pfeile: Programm erreicht das Ziel nicht (%s)." % result.get("outcome"))
	var found := sim.solve(4, false, true)
	if found.size() != 3:
		_errors.append("Feste Pfeile: Solver liefert %d statt 3 Befehle." % found.size())
	if not bool(sim.run(found).get("success", false)):
		_errors.append("Feste Pfeile: Solver-Lösung scheitert.")


## Bedingungs-Aufgaben: gespeicherte Lösung gewinnt in jedem Garten; ohne
## Bedingungen (nur Einzelbefehle/Schleifen) reicht das Limit nie für alle Gärten.
func _check_condition_task(task: Dictionary) -> void:
	var task_id := str(task.get("id", "?"))
	var limit := int(task.get("max_commands", 8))
	var solution := CodeSimulator.normalize_program(task.get("solution", []))
	if solution.is_empty():
		_errors.append("%s: Bedingungs-Aufgabe ohne Lösung." % task_id)
		return
	var variants: Array = task.get("variants", [])
	if variants.is_empty():
		variants = [task]
	if CodeSimulator.count_commands(solution) > limit:
		_errors.append("%s: Lösung überschreitet das Limit." % task_id)
	if int(task.get("par", 0)) != CodeSimulator.count_commands(solution):
		_errors.append("%s: par %d passt nicht zur Lösung (%d)." % [task_id, int(task.get("par", 0)), CodeSimulator.count_commands(solution)])
	var garden := 0
	for variant in variants:
		garden += 1
		var outcome := CodeSimulator.from_task(variant as Dictionary).run(solution)
		if not bool(outcome.get("success", false)):
			_errors.append("%s: Lösung scheitert in Garten %d (%s)." % [task_id, garden, outcome.get("reason", outcome.get("outcome", ""))])
	# Dass kein bedingungsloses Programm für alle Gärten reicht, prüft der Python-Validator.


## Winter-Welt (gleiche Fälle wie `tools/check_code_conditions.py`): Tür, Brücke, Eisfuchs, Warten.
func _check_winter() -> void:
	var corridor := {"start": Vector2i(0, 2), "goal": Vector2i(4, 2), "facing": "east"}
	var four: Array = [{"kind": "forward"}, {"kind": "forward"}, {"kind": "forward"}, {"kind": "forward"}]
	var door := corridor.duplicate(true)
	door["doors"] = [Vector2i(2, 2)]
	door["keys"] = [Vector2i(1, 1)]
	if str(CodeSimulator.from_task(door).run(four).get("reason")) != "tuer":
		_errors.append("Winter: Tür ohne Schlüssel blockiert nicht.")
	var key_run := CodeSimulator.from_task(door).run([
		{"kind": "forward"}, {"kind": "left"}, {"kind": "forward"}, {"kind": "right"}, {"kind": "forward"}, {"kind": "forward"}
	])
	if bool(key_run.get("crashed", false)):
		_errors.append("Winter: Tür bleibt nach dem Schlüssel zu (%s)." % key_run.get("reason"))
	var key_event_seen := false
	for event in key_run.get("events", []):
		if bool((event as Dictionary).get("key", false)):
			key_event_seen = true
	if not key_event_seen:
		_errors.append("Winter: Kein Move-Ereignis meldet den Schlüssel.")
	var bridge := corridor.duplicate(true)
	bridge["water"] = [Vector2i(2, 0), Vector2i(2, 1), Vector2i(2, 3), Vector2i(2, 4)]
	bridge["bridges"] = [Vector2i(2, 2)]
	bridge["switches"] = [Vector2i(0, 1)]
	if str(CodeSimulator.from_task(bridge).run(four).get("reason")) != "bruecke":
		_errors.append("Winter: Brücke ohne Schalter blockiert nicht.")
	var switched := CodeSimulator.from_task(bridge).run([
		{"kind": "left"}, {"kind": "forward"}, {"kind": "right"}, {"kind": "forward"}, {"kind": "right"}, {"kind": "forward"}, {"kind": "forward"}, {"kind": "forward"}
	])
	if str(switched.get("reason")) == "bruecke":
		_errors.append("Winter: Brücke bleibt nach dem Schalter zu.")
	var fox := corridor.duplicate(true)
	fox["fox_path"] = [Vector2i(2, 2), Vector2i(2, 3)]
	if str(CodeSimulator.from_task(fox).run(four).get("reason")) != "fuchs":
		_errors.append("Winter: Zusammenstoß mit dem Eisfuchs wird nicht erkannt.")
	var waited := CodeSimulator.from_task(fox).run([
		{"kind": "forward"}, {"kind": "wait"}, {"kind": "forward"}, {"kind": "forward"}, {"kind": "forward"}
	])
	if str(waited.get("outcome")) != "Ziel":
		_errors.append("Winter: Mit Warten kommt Fill am Fuchs vorbei nicht ans Ziel (%s)." % waited.get("outcome"))
	var fox_events := 0
	for event in waited.get("events", []):
		if str((event as Dictionary).get("type", "")) == "fox_move":
			fox_events += 1
	if fox_events != 5:
		_errors.append("Winter: %d Fuchs-Schritte statt 5." % fox_events)
	if str(CodeSimulator.from_task(corridor).run([{"kind": "wait"}]).get("reason")) != "kein_fuchs":
		_errors.append("Winter: Warten ohne Fuchs wird nicht abgelehnt.")
	var turned := CodeSimulator.from_task(fox).run([{"kind": "left"}, {"kind": "right"}])
	for event in turned.get("events", []):
		if str((event as Dictionary).get("type", "")) == "fox_move":
			_errors.append("Winter: Drehen bewegt den Eisfuchs.")
	var swap := corridor.duplicate(true)
	swap["start"] = Vector2i(1, 2)
	swap["fox_path"] = [Vector2i(2, 2), Vector2i(1, 2)]
	if str(CodeSimulator.from_task(swap).run([{"kind": "forward"}]).get("reason")) != "fuchs":
		_errors.append("Winter: Feldertausch mit dem Fuchs wird nicht erkannt.")
	if CodeSimulator.count_commands([{"kind": "wait"}, {"kind": "repeat", "times": 2, "body": [{"kind": "wait"}]}]) != 2:
		_errors.append("Winter: Warten zählt nicht als normaler Befehl.")
	if not CodeSimulator.from_task(door).has_specials() or CodeSimulator.from_task(corridor).has_specials():
		_errors.append("Winter: has_specials stimmt nicht.")


func _check_conditions() -> void:
	var loop_if := {"kind": "until_goal", "body": [
		{"kind": "if", "cond": "path_ahead", "then": [{"kind": "forward"}], "else": [{"kind": "right"}]}
	]}
	# Gang nach Osten: path_ahead ist wahr, bis die Wand kommt.
	var corridor := {"start": Vector2i(0, 0), "goal": Vector2i(4, 0), "facing": "east"}
	var sim := CodeSimulator.from_task(corridor)
	var result := sim.run([loop_if])
	if str(result.get("outcome")) != "Ziel":
		_errors.append("until_goal/if: Gang endet mit %s statt Ziel." % result.get("outcome"))
	var checks := 0
	for event in result.get("events", []):
		if str((event as Dictionary).get("type", "")) == "check":
			checks += 1
			if str(event.get("cond", "")) != "path_ahead" or not bool(event.get("result", false)):
				_errors.append("check-Ereignis falsch: %s" % event)
			if (event.get("path", []) as Array) != [0, 0]:
				_errors.append("check-Pfad %s statt [0, 0]." % [event.get("path", [])])
	if checks != 4:
		_errors.append("%d check-Ereignisse statt 4." % checks)
	# Busch voraus: dann biegt Fill ab (links), sonst geradeaus.
	var bush_task := {"start": Vector2i(0, 2), "goal": Vector2i(2, 0), "facing": "east", "walls": [Vector2i(2, 2)]}
	var bush_sim := CodeSimulator.from_task(bush_task)
	var bush_program := [
		{"kind": "forward"},
		{"kind": "if", "cond": "bush_ahead", "then": [{"kind": "left"}], "else": [{"kind": "forward"}]},
		{"kind": "forward"}, {"kind": "forward"}, {"kind": "right"}, {"kind": "forward"}
	]
	var bush_result := bush_sim.run(bush_program)
	var first_check := {}
	for event in bush_result.get("events", []):
		if str((event as Dictionary).get("type", "")) == "check":
			first_check = event
	if not bool(first_check.get("result", false)) or str(first_check.get("cond", "")) != "bush_ahead":
		_errors.append("bush_ahead am Busch nicht wahr: %s" % first_check)
	if str(bush_result.get("outcome")) != "Ziel":
		_errors.append("Busch-Programm endet mit %s statt Ziel." % bush_result.get("outcome"))
	# Wasser, Zitrone und freier Weg
	var mixed := {"start": Vector2i(0, 0), "goal": Vector2i(4, 4), "facing": "east",
		"water": [Vector2i(1, 0)], "collectibles": [Vector2i(0, 1)]}
	var mixed_sim := CodeSimulator.from_task(mixed)
	mixed_sim.begin_live()
	if not mixed_sim.check_condition("water_ahead") or mixed_sim.check_condition("path_ahead") or mixed_sim.check_condition("bush_ahead"):
		_errors.append("Bedingungen vor dem Wasser stimmen nicht.")
	mixed_sim.live_set_facing(1)
	if not mixed_sim.check_condition("lemon_ahead") or not mixed_sim.check_condition("path_ahead"):
		_errors.append("Bedingungen vor der Zitrone stimmen nicht.")
	mixed_sim.live_set_facing(3)
	if mixed_sim.check_condition("path_ahead") or mixed_sim.check_condition("bush_ahead"):
		_errors.append("Am Rand ist der Weg frei oder ein Busch.")
	# Endlos-Schutz
	var circle := CodeSimulator.from_task(corridor).run([{"kind": "until_goal", "body": [{"kind": "right"}]}])
	if str(circle.get("reason")) != "im_kreis":
		_errors.append("until_goal ohne Fortschritt meldet %s statt im_kreis." % circle.get("reason"))
	if (circle.get("events", []) as Array).size() > CodeSimulator.MAX_UNTIL + 2:
		_errors.append("Endlos-Schutz greift zu spät (%d Ereignisse)." % (circle.get("events", []) as Array).size())
	# Zählregel und Hilfsfunktionen
	if CodeSimulator.count_commands([loop_if]) != 2:
		_errors.append("Zählregel: until_goal mit if(dann, sonst) zählt %d statt 2." % CodeSimulator.count_commands([loop_if]))
	var empty_if := {"kind": "if", "cond": "path_ahead", "then": [], "else": []}
	if CodeSimulator.count_commands([empty_if]) != 1:
		_errors.append("Zählregel: leeres if zählt nicht 1.")
	if not CodeSimulator.has_empty_if([empty_if]) or not CodeSimulator.has_empty_if([{"kind": "until_goal", "body": [empty_if]}]):
		_errors.append("Leeres if wird nicht erkannt.")
	if CodeSimulator.has_empty_if([loop_if]):
		_errors.append("Gefülltes if gilt als leer.")
	if not CodeSimulator.has_empty_repeat([{"kind": "until_goal", "body": []}]):
		_errors.append("Leere until_goal-Schleife wird nicht erkannt.")
	if not CodeSimulator.contains_condition([loop_if]) or CodeSimulator.contains_condition([{"kind": "forward"}]):
		_errors.append("contains_condition stimmt nicht.")
	if CodeSimulator.canonical(loop_if) != "until[if:path_ahead[forward|right]]":
		_errors.append("canonical: %s" % CodeSimulator.canonical(loop_if))
	# Normalisieren: ungültige Bedingung fliegt raus, Schleifen im Zweig auch.
	if not CodeSimulator.normalize_command({"kind": "if", "cond": "quatsch"}).is_empty():
		_errors.append("Ungültige Bedingung wird akzeptiert.")
	var cleaned := CodeSimulator.normalize_command({"kind": "if", "cond": "bush_ahead", "then": [{"kind": "repeat", "times": 2, "body": [{"kind": "forward"}]}, {"kind": "left"}]})
	if (cleaned.get("then", []) as Array).size() != 1:
		_errors.append("Schleife im if-Zweig bleibt erhalten.")
	var nested := CodeSimulator.normalize_command({"kind": "until_goal", "body": [{"kind": "until_goal", "body": [{"kind": "forward"}]}, {"kind": "forward"}]})
	if (nested.get("body", []) as Array).size() != 1:
		_errors.append("until_goal in until_goal bleibt erhalten.")
	# Mehrere Gärten
	var multi := {
		"start": Vector2i(0, 0), "goal": Vector2i(4, 0), "facing": "east",
		"starts": [{"x": 0, "y": 0}, {"x": 0, "y": 1, "facing": "east", "goal": {"x": 4, "y": 1}, "walls": [{"x": 2, "y": 1}]}]
	}
	var variants := CodeSimulator.variant_tasks(multi)
	if variants.size() != 2 or (variants[1] as Dictionary).has("starts"):
		_errors.append("variant_tasks liefert %d Gärten." % variants.size())
	elif CodeSimulator.parse_cell((variants[1] as Dictionary).get("start")) != Vector2i(0, 1) or CodeSimulator.parse_cell((variants[1] as Dictionary).get("goal")) != Vector2i(4, 1):
		_errors.append("variant_tasks übernimmt Start oder Ziel nicht.")
	elif ((variants[0] as Dictionary).get("walls", []) as Array).size() != 0:
		_errors.append("Der erste Garten erbt die Wand des zweiten.")
	if CodeSimulator.variant_tasks(corridor).size() != 1:
		_errors.append("Aufgabe ohne starts hat nicht genau einen Garten.")
	_checked += 1


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_simulator: OK (%d Aufgaben, Äquivalenz, Zählregel, Spezialsteine, Unterprogramm, Pfeile)" % _checked)
		quit(0)
		return
	for message in _errors:
		printerr("check_code_simulator: " + message)
	quit(1)
