extends SceneTree

# Prüft den Münz-Bonus von FillCode:
# - 10 perfekte Level (erster Versuch, 3 Sterne) ergeben genau 3 Münzen,
# - dasselbe Level zählt nur einmal als perfekt,
# - gelöste, aber nicht perfekte Level zählen nicht,
# - `claim_code_bonus` zahlt jede Runde nur einmal aus,
# - jedes Kind hat seinen eigenen Zähler,
# - im Runner erscheint der Bonus-Bildschirm mit +3 Münzen,
# - bei ausgeschalteten Mini-Spielen wird der Bonus still gutgeschrieben.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_bonus.gd

var _errors: Array[String] = []
var _save: Node
var _coins: Node


func _init() -> void:
	_run.call_deferred()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)


func _wait_until(callable: Callable, seconds: float = 10.0) -> bool:
	var waited := 0.0
	while waited < seconds:
		if callable.call():
			return true
		await create_timer(0.1).timeout
		waited += 0.1
	return bool(callable.call())


func _perfect_count() -> int:
	return int((_save.call("get_code_perfect") as Dictionary).get("count", 0))


func _run() -> void:
	root.size = Vector2i(1280, 720)
	_save = root.get_node_or_null("SaveManager")
	_coins = root.get_node_or_null("CoinManager")
	if _save == null or _coins == null:
		_finish("SaveManager oder CoinManager fehlt.")
		return
	_save.complete_profile_setup("Erstes", "neutral", 2)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)

	# 1) Speicherlogik
	_expect(_perfect_count() == 0, "Neues Kind hat schon perfekte Level.")
	_expect(int(_save.call("code_perfect_until_bonus")) == 10, "Bis zum Bonus fehlen nicht 10.")
	for index in 9:
		var outcome: Dictionary = _save.call("record_code_level", "b_%d" % index, true, 3, true)
		_expect(bool(outcome.get("new_perfect", false)), "Level %d zählt nicht als perfekt." % index)
		_expect(not bool(outcome.get("bonus_ready", false)), "Bonus ist nach %d Leveln schon fällig." % (index + 1))
	_expect(_perfect_count() == 9, "Nach 9 perfekten Leveln steht %d im Zähler." % _perfect_count())
	_expect(int(_save.call("code_perfect_until_bonus")) == 1, "Es fehlt nicht genau 1 Level.")
	# Wiederholung zählt nicht doppelt
	var again: Dictionary = _save.call("record_code_level", "b_0", true, 3, true)
	_expect(not bool(again.get("new_perfect", false)) and _perfect_count() == 9, "Wiederholtes Level zählt doppelt.")
	# Gelöst mit 2 Sternen zählt nicht
	var good: Dictionary = _save.call("record_code_level", "b_good", true, 2, false)
	_expect(bool(good.get("first_solved", false)) and not bool(good.get("new_perfect", false)), "2-Sterne-Level zählt als perfekt.")
	_expect(_perfect_count() == 9, "2-Sterne-Level erhöht den Zähler.")
	# Nicht gelöst wird ignoriert
	var failed: Dictionary = _save.call("record_code_level", "b_fail", false, 0, false)
	_expect(not bool(failed.get("first_solved", false)), "Ungelöstes Level wird gespeichert.")
	_expect(int(_save.call("claim_code_bonus")) == 0, "Bonus wird vor 10 perfekten Leveln ausgezahlt.")
	# Das zehnte perfekte Level macht den Bonus fällig
	var tenth: Dictionary = _save.call("record_code_level", "b_9", true, 3, true)
	_expect(bool(tenth.get("bonus_ready", false)), "Das 10. perfekte Level macht den Bonus nicht fällig.")
	_expect(int(_save.call("claim_code_bonus")) == 1, "Der Bonus wird nicht genau einmal fällig.")
	_expect(int(_save.call("claim_code_bonus")) == 0, "Der Bonus wird doppelt ausgezahlt.")
	_expect(int(_save.call("code_perfect_until_bonus")) == 10, "Nach dem Bonus fehlen nicht wieder 10.")
	_expect(int(_save.call("get_code_solved_count", ["b_0", "b_good", "b_fail", "unbekannt"])) == 2, "Gelöst-Zähler stimmt nicht.")

	# 2) Zweites Kind: eigener Stand, erstes Kind behält seinen
	var second_child := str(_save.call("add_child_profile", "Zweites", "avatar_001", 2))
	_expect(not second_child.is_empty(), "Zweites Kind lässt sich nicht anlegen.")
	var first_child := ""
	for child in _save.call("get_child_profiles"):
		if str((child as Dictionary).get("id", "")) != second_child:
			first_child = str((child as Dictionary).get("id", ""))
	_save.call("switch_child", second_child)
	_expect(_perfect_count() == 0, "Zweites Kind teilt den Bonus-Zähler.")
	_expect(not bool((_save.call("get_code_level", "b_0") as Dictionary).get("solved", false)), "Zweites Kind teilt gelöste Level.")
	_save.call("record_code_level", "b_0", true, 3, true)
	_expect(_perfect_count() == 1, "Zweites Kind zählt sein perfektes Level nicht.")
	_save.call("switch_child", first_child)
	_expect(_perfect_count() == 10, "Erstes Kind hat nach dem Wechsel %d statt 10 perfekte Level." % _perfect_count())

	# 3) Runner: Bonus-Bildschirm und Münzen
	_save.reset_data()
	_save.complete_profile_setup("Drittes", "neutral", 2)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)
	_save.set_selected_grade(2)
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var tasks: Array = loader.load_tasks(2, 0)
	# 9 Level sind schon perfekt gelöst, das 10. kommt im Runner dazu.
	var last_index := tasks.size() - 1
	for index in last_index:
		_save.call("record_code_level", str((tasks[index] as Dictionary).get("id", "")), true, 3, true)
	_expect(_perfect_count() == 9, "Vorbereitung: %d perfekte Level statt 9." % _perfect_count())
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene
	var runner := scene.instantiate()
	root.add_child(runner)
	await process_frame
	await process_frame
	await process_frame
	_expect(int(runner.get("_index")) == last_index, "Runner startet nicht beim letzten offenen Level (%d)." % int(runner.get("_index")))
	var coins_before := int(_coins.call("get_coins"))
	var program: Array = runner.call("_solution_program")
	_expect(not program.is_empty(), "Keine Lösung für das letzte Level.")
	(runner.get("program_bar") as Control).call("replace_program", program)
	(runner.get("run_button") as Button).pressed.emit()
	var bonus_view: Control = runner.get("bonus_view")
	_expect(await _wait_until(func() -> bool: return bonus_view.visible), "Der Bonus-Bildschirm erscheint nicht.")
	_expect(await _wait_until(func() -> bool: return bool(bonus_view.call("is_finished"))), "Der Bonus-Bildschirm wird nicht fertig.")
	_expect(int(_coins.call("get_coins")) == coins_before + 3, "Münzen: %d statt %d." % [int(_coins.call("get_coins")), coins_before + 3])
	_expect(_perfect_count() == 10, "Nach dem Runner-Lauf stehen %d perfekte Level." % _perfect_count())
	var continue_button: Button = null
	for node in bonus_view.find_children("*", "Button", true, false):
		continue_button = node as Button
	_expect(continue_button != null and not continue_button.disabled, "„Weiter“ im Bonus-Bildschirm ist gesperrt.")
	_expect(continue_button != null and continue_button.size.y >= 58.0, "„Weiter“ im Bonus-Bildschirm ist zu klein.")
	if continue_button != null:
		continue_button.pressed.emit()
	_expect(await _wait_until(func() -> bool: return not bonus_view.visible), "Der Bonus-Bildschirm schließt nicht.")
	_expect(int(_save.call("claim_code_bonus")) == 0, "Bonus wurde nicht vollständig ausgezahlt.")
	_expect(int(_coins.call("get_coins")) == coins_before + 3, "Münzen ändern sich nach dem Schließen.")

	runner.queue_free()
	await process_frame

	# 4) Mini-Spiele aus: Bonus wird still gutgeschrieben, ohne Bonus-Bildschirm.
	_save.reset_data()
	_save.complete_profile_setup("Viertes", "neutral", 2)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)
	_save.set_selected_grade(2)
	_save.set_minigames_enabled(false)
	for index in last_index:
		_save.call("record_code_level", str((tasks[index] as Dictionary).get("id", "")), true, 3, true)
	var quiet_runner := scene.instantiate()
	root.add_child(quiet_runner)
	await process_frame
	await process_frame
	await process_frame
	var quiet_before := int(_coins.call("get_coins"))
	var quiet_program: Array = quiet_runner.call("_solution_program")
	(quiet_runner.get("program_bar") as Control).call("replace_program", quiet_program)
	(quiet_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int((_save.call("get_code_perfect") as Dictionary).get("rewarded", 0)) == 1), "Bonus wird bei ausgeschalteten Mini-Spielen nicht verbucht.")
	_expect(int(_coins.call("get_coins")) >= quiet_before + 3, "Bonus-Münzen fehlen bei ausgeschalteten Mini-Spielen (%d statt mindestens %d)." % [int(_coins.call("get_coins")), quiet_before + 3])
	_expect(int(_save.call("claim_code_bonus")) == 0, "Bonus bleibt bei ausgeschalteten Mini-Spielen offen.")
	_expect(not (quiet_runner.get("bonus_view") as Control).visible, "Bonus-Bildschirm erscheint trotz ausgeschalteter Mini-Spiele.")
	_save.set_minigames_enabled(true)
	quiet_runner.queue_free()
	await process_frame
	_finish("")


func _finish(extra: String) -> void:
	if not extra.is_empty():
		_errors.append(extra)
	if _errors.is_empty():
		print("check_code_bonus: OK (10 perfekte Level = 3 Münzen, einmalig, pro Kind, Bildschirm)")
		quit(0)
		return
	for message in _errors:
		push_error("check_code_bonus: " + message)
		print("check_code_bonus: " + message)
	quit(1)
