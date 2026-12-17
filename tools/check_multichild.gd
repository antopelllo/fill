extends SceneTree

## Prüft die Mehrkind-Spielstände: Anlegen, Wechseln, isolierte Daten,
## Obergrenze und Persistenz.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-multichild godot --headless --path . \
##     --script res://tools/check_multichild.gd

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	if sm == null:
		printerr("check_multichild: SaveManager fehlt")
		quit(1)
		return
	sm.complete_profile_setup("Lena", "girl", 2)
	sm.set_daily_learning_minutes(10)
	sm.set_root("coins", 10, true)
	sm.advance_section("fill_math", 2)
	sm.record_daily_answer(true)
	sm.record_daily_time(120.0)

	var first_id: String = str(sm.get_active_child_id())
	if first_id.is_empty():
		_errors.append("Erstes Kind hat keine ID")
	var children: Array = sm.get_child_profiles()
	if children.size() != 1:
		_errors.append("Erwartet 1 Kind, gefunden %d" % children.size())

	var second_id: String = str(sm.add_child_profile("Max", "avatar_002", 0))
	if second_id.is_empty():
		_errors.append("Zweites Kind konnte nicht angelegt werden")
	if str(sm.get_active_child_id()) != second_id:
		_errors.append("Nach dem Anlegen ist Max nicht aktiv")
	if str(sm.get_profile_name()) != "Max":
		_errors.append("Max-Profil fehlt: " + str(sm.get_profile_name()))
	if int(sm.get_root("coins", -1)) != 0:
		_errors.append("Max startet nicht mit 0 Münzen")
	if int(sm.get_section_index("fill_math", 2)) != 0:
		_errors.append("Max erbt Mathematik-Fortschritt")
	if int(sm.get_recent_totals(7).get("questions", -1)) != 0:
		_errors.append("Max erbt Wochenaufgaben")

	sm.set_daily_learning_minutes(20)
	sm.set_root("coins", 5, true)
	sm.advance_section("fill_deutsch", 0)
	sm.record_daily_answer(false)
	sm.record_daily_time(60.0)

	if not bool(sm.switch_child(first_id)):
		_errors.append("Wechsel zu Lena fehlgeschlagen")
	if str(sm.get_profile_name()) != "Lena":
		_errors.append("Lena-Profil nach Rückwechsel falsch: " + str(sm.get_profile_name()))
	if int(sm.get_root("coins", -1)) != 10:
		_errors.append("Lena-Münzen nicht isoliert: %d" % int(sm.get_root("coins", -1)))
	if int(sm.get_daily_learning_minutes()) != 10:
		_errors.append("Lena-Zeitbudget nicht isoliert: %d" % int(sm.get_daily_learning_minutes()))
	if int(sm.get_section_index("fill_math", 2)) != 1:
		_errors.append("Lena-Mathe-Fortschritt verloren")
	if int(sm.get_recent_totals(7).get("questions", -1)) != 1:
		_errors.append("Lena-Wochenaufgaben verloren")

	if not bool(sm.switch_child(second_id)):
		_errors.append("Wechsel zu Max fehlgeschlagen")
	if int(sm.get_root("coins", -1)) != 5:
		_errors.append("Max-Münzen nicht isoliert: %d" % int(sm.get_root("coins", -1)))
	if int(sm.get_daily_learning_minutes()) != 20:
		_errors.append("Max-Zeitbudget nicht isoliert: %d" % int(sm.get_daily_learning_minutes()))
	if int(sm.get_section_index("fill_deutsch", 0)) != 1:
		_errors.append("Max-Deutsch-Fortschritt verloren")
	if int(sm.get_recent_totals(7).get("questions", -1)) != 1:
		_errors.append("Max-Wochenaufgaben verloren")

	var third_id: String = str(sm.add_child_profile("Nora", "girl", 1))
	var fourth_id: String = str(sm.add_child_profile("Ben", "boy", 3))
	if third_id.is_empty() or fourth_id.is_empty():
		_errors.append("Kinder 3 und 4 konnten nicht angelegt werden")
	if not str(sm.add_child_profile("Fuenftes", "girl", 0)).is_empty():
		_errors.append("Kind-Limit 4 wurde nicht eingehalten")
	if sm.get_child_profiles().size() != 4:
		_errors.append("Es sind nicht genau 4 Kinder gespeichert")
	if not bool(sm.switch_child(first_id)):
		_errors.append("Wechsel nach Limit-Test fehlgeschlagen")

	sm.save_data()
	sm.load_data()
	if str(sm.get_active_child_id()) != first_id:
		_errors.append("Aktives Kind überlebt Speichern/Laden nicht")
	if str(sm.get_profile_name()) != "Lena":
		_errors.append("Lena nach Neuladen nicht aktiv")
	if sm.get_child_profiles().size() != 4:
		_errors.append("Kinderliste überlebt Speichern/Laden nicht")

	# Löschen: inaktives Kind, dann aktives Kind (wechselt automatisch),
	# das letzte Kind bleibt geschützt.
	if not bool(sm.remove_child_profile(fourth_id)):
		_errors.append("Inaktives Kind konnte nicht gelöscht werden")
	if sm.get_child_profiles().size() != 3:
		_errors.append("Nach Löschen fehlt die erwartete Kinderzahl (3)")
	if str(sm.get_active_child_id()) != first_id:
		_errors.append("Löschen eines inaktiven Kindes wechselt das aktive Kind")
	if not bool(sm.remove_child_profile(first_id)):
		_errors.append("Aktives Kind konnte nicht gelöscht werden")
	if sm.get_child_profiles().size() != 2:
		_errors.append("Nach Löschen des aktiven Kindes fehlt die erwartete Kinderzahl (2)")
	if str(sm.get_active_child_id()) == first_id or str(sm.get_active_child_id()).is_empty():
		_errors.append("Nach Löschen des aktiven Kindes wurde kein Ersatzkind aktiv")
	var remaining_two: Array = sm.get_child_profiles()
	var active_after_delete := str(sm.get_active_child_id())
	var other_id := ""
	for child in remaining_two:
		if str(child.get("id", "")) != active_after_delete:
			other_id = str(child.get("id", ""))
			break
	if not bool(sm.remove_child_profile(other_id)):
		_errors.append("Zweites Kind konnte nicht gelöscht werden")
	if sm.get_child_profiles().size() != 1:
		_errors.append("Nach Löschen sollten 1 Kind übrig sein")
	var last_id := str(sm.get_active_child_id())
	if bool(sm.remove_child_profile(last_id)):
		_errors.append("Letztes Kind durfte gelöscht werden")
	if sm.get_child_profiles().size() != 1:
		_errors.append("Letztes Kind ist nach verbotenem Löschen verschwunden")

	if _errors.is_empty():
		print("check_multichild: OK (4 Kinder, isolierte Daten, Wechsel, Löschen, Persistenz)")
		quit(0)
		return
	for error in _errors:
		printerr("check_multichild: " + error)
	quit(1)
