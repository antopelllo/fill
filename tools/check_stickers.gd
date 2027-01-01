extends SceneTree

# Prüft Katalog, Set-/Klassen-/Meister-Sticker, Münzbelohnungen,
# Neu-Markierung und die stille Migration alter Abschnitts-Sticker.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/opencode/check-stickers godot --headless --path . \
#     --script res://tools/check_stickers.gd

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var save: Node = root.get_node_or_null("/root/SaveManager")
	var reward: Node = root.get_node_or_null("/root/RewardManager")
	var coins: Node = root.get_node_or_null("/root/CoinManager")
	if save == null or reward == null or coins == null:
		printerr("check_stickers: Autoloads fehlen.")
		quit(1)
		return
	save.reset_data()
	save.complete_profile_setup("Lena", "girl", 0)
	await process_frame

	var catalog: Array = reward.call("get_catalog")
	if catalog.size() != 44:
		_errors.append("Katalog hat %d statt 44 Sticker." % catalog.size())
	for entry in catalog:
		var art := str((entry as Dictionary).get("art", ""))
		if art.is_empty() or not ResourceLoader.exists(art):
			_errors.append("Sticker-Art fehlt: %s" % art)
	var trophy_even := str(reward.call("weekly_trophy_art", 0))
	var trophy_odd := str(reward.call("weekly_trophy_art", 1))
	if trophy_even == trophy_odd:
		_errors.append("Wochen-Trophäen-Varianten wechseln nicht.")
	for trophy_art in [trophy_even, trophy_odd]:
		if not ResourceLoader.exists(trophy_art):
			_errors.append("Wochen-Trophäen-Art fehlt: %s" % trophy_art)

	# Wochenauftrag während der Belohnungsprüfung stilllegen.
	var week := int(Time.get_unix_time_from_system() / 604800)
	save.set_root("weekly_quest", {"week": week, "sections": 0, "rewarded": true})

	var start_coins := int(coins.call("get_coins"))
	_complete_grade_subject(reward, "fill_math", 0)
	if not bool(reward.call("has_sticker", "set_math_k0")):
		_errors.append("Mathe K0 wurde nach allen Abschnitten nicht freigeschaltet.")
	if int(coins.call("get_coins")) != start_coins + 2:
		_errors.append("Mathe-K0-Sticker hat nicht 2 Münzen gegeben.")
	if int(reward.call("get_new_sticker_count")) < 1:
		_errors.append("Neuer Sticker wurde nicht als neu markiert.")
	reward.call("mark_sticker_seen", "set_math_k0")
	if int(reward.call("get_new_sticker_count")) != 0:
		_errors.append("Sticker bleibt nach dem Ansehen neu.")

	var before_grade := int(coins.call("get_coins"))
	for subject_id in ["fill_deutsch", "fill_sachunterricht", "fill_code", "fill_medienkompetenz"]:
		_complete_grade_subject(reward, subject_id, 0)
	if not bool(reward.call("has_sticker", "grade_k0")):
		_errors.append("Klassen-Medaille K0 wurde nicht freigeschaltet.")
	if int(coins.call("get_coins")) <= before_grade:
		_errors.append("Klassen-Medaille hat keine Münzen gegeben.")

	var before_mastery := int(coins.call("get_coins"))
	for grade in [1, 2, 3, 4]:
		_complete_grade_subject(reward, "fill_math", grade)
	if not bool(reward.call("has_sticker", "mastery_math")):
		_errors.append("Mathe-Meister wurde nicht freigeschaltet.")
	if int(coins.call("get_coins")) <= before_mastery:
		_errors.append("Meister-Sticker hat keine Münzen gegeben.")

	# Code-Sterne: erst wenn jeder Code-Abschnitt der Klasse 25+ Sterne hat.
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var sections: int = int(loader.call("get_section_count", 1))
	var last_tasks: Array = []
	for section_index in sections:
		var tasks: Array = loader.call("load_tasks", 1, section_index)
		last_tasks = tasks
		for index in tasks.size():
			# 8 Level mit 3 Sternen = 24 → noch zu wenig; der Rest kommt unten.
			save.call("submit_code_stars", str((tasks[index] as Dictionary).get("id", "")), 3 if index < 8 else 0)
	reward.call("check_code_star_stickers", 1)
	if bool(reward.call("has_sticker", "code_stars_k1")):
		_errors.append("Code-Sterne K1 schon mit 24 Sternen je Abschnitt freigeschaltet.")
	var before_stars := int(coins.call("get_coins"))
	for section_index in sections:
		var tasks: Array = loader.call("load_tasks", 1, section_index)
		save.call("submit_code_stars", str((tasks[8] as Dictionary).get("id", "")), 1)
	if bool(reward.call("check_code_star_stickers", 1)) == false or not bool(reward.call("has_sticker", "code_stars_k1")):
		_errors.append("Code-Sterne K1 wird mit 25 Sternen je Abschnitt nicht freigeschaltet.")
	if int(coins.call("get_coins")) != before_stars + 5:
		_errors.append("Code-Sterne K1 hat nicht 5 Münzen gegeben (%d)." % (int(coins.call("get_coins")) - before_stars))
	if bool(reward.call("check_code_star_stickers", 1)) or int(coins.call("get_coins")) != before_stars + 5:
		_errors.append("Code-Sterne K1 wird doppelt ausgezahlt.")
	if bool(reward.call("has_sticker", "code_stars_k2")):
		_errors.append("Code-Sterne K2 wird ohne Sterne freigeschaltet.")
	if last_tasks.is_empty():
		_errors.append("Klasse 1 hat keine Code-Level.")

	# Migration: alte Abschnitts-Sticker dürfen Sets freischalten, aber keine
	# Münzen rückwirkend gutschreiben und nicht als neu erscheinen.
	save.reset_data()
	save.complete_profile_setup("Lena", "girl", 0)
	var old_stickers: Dictionary = {}
	for section in MathGenerator.get_sections(0):
		var section_id := str((section as Dictionary).get("id", ""))
		old_stickers[section_id] = {
			"subject": "fill_math",
			"title": str((section as Dictionary).get("title", section_id)),
			"kind": "section",
			"date": int(Time.get_unix_time_from_system())
		}
	save.set_root("stickers", old_stickers)
	save.set_root("weekly_quest", {"week": week, "sections": 0, "rewarded": true})
	var coins_before_migration := int(coins.call("get_coins"))
	reward.call("_migrate_legacy_stickers")
	if not bool(reward.call("has_sticker", "set_math_k0")):
		_errors.append("Migration hat Mathe K0 nicht freigeschaltet.")
	if int(coins.call("get_coins")) != coins_before_migration:
		_errors.append("Migration hat rückwirkend Münzen gutgeschrieben.")
	if int(reward.call("get_new_sticker_count")) != 0:
		_errors.append("Migration hat Sticker als neu markiert.")

	var unlock: Control = load("res://src/core_ui/StickerUnlockView.tscn").instantiate()
	root.add_child(unlock)
	await process_frame
	var unlock_sticker: Dictionary = (catalog[0] as Dictionary).duplicate(true)
	var unlock_stickers: Array[Dictionary] = [unlock_sticker]
	unlock.call("setup", unlock_stickers, int(unlock_sticker.get("coins", 0)))
	for i in 3:
		await process_frame
	if (unlock.get("_stickers") as Array).size() != 1:
		_errors.append("StickerUnlockView nimmt den Sticker nicht an.")
	var continued := [false]
	unlock.continue_requested.connect(func() -> void: continued[0] = true)
	var continue_button := unlock.get_node("Center/Card/VBox/Buttons/ContinueButton") as Button
	continue_button.pressed.emit()
	await process_frame
	if not bool(continued[0]):
		_errors.append("StickerUnlockView sendet kein continue_requested.")
	unlock.queue_free()
	await process_frame

	# Wochen-Trophäen: alte Spielstände ohne art-Feld bekommen je Woche eine
	# der beiden gezeichneten Varianten; beide wechseln sich ab.
	save.reset_data()
	save.complete_profile_setup("Lena", "girl", 0)
	save.set_root("stickers", {
		"quest_1": {"subject": "quest", "title": "Wochen-Trophäe", "kind": "quest", "date": 1},
		"quest_2": {"subject": "quest", "title": "Wochen-Trophäe", "kind": "quest", "date": 2},
	})
	var quests: Array = reward.call("get_quest_stickers")
	if quests.size() != 2:
		_errors.append("get_quest_stickers liefert alte Trophäen nicht.")
	else:
		var quest_arts: Dictionary = {}
		for quest in quests:
			var q := quest as Dictionary
			var art := str(q.get("art", ""))
			if art.is_empty() or not ResourceLoader.exists(art):
				_errors.append("Wochen-Trophäe ohne gültige Art: %s" % str(q.get("id", "")))
			quest_arts[art] = true
		if quest_arts.size() != 2:
			_errors.append("Wochen-Trophäen wechseln ihre Varianten nicht.")
	save.reset_data()
	if _errors.is_empty():
		print("check_stickers: OK")
		quit(0)
	else:
		for error in _errors:
			printerr("check_stickers: " + error)
		quit(1)


func _complete_grade_subject(reward: Node, subject_id: String, grade: int) -> void:
	var sections: Array = []
	if subject_id == "fill_math":
		sections = MathGenerator.get_sections(grade)
	else:
		var prefix: String = str({
			"fill_deutsch": "deutsch",
			"fill_english": "english",
			"fill_sachunterricht": "sachunterricht",
			"fill_medienkompetenz": "medien"
		}.get(subject_id, subject_id.trim_prefix("fill_")))
		var path := "res://data/lessons/%s_k%d.json" % [prefix, grade]
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path)) as Dictionary
		sections = data.get("sections", []) as Array
	for section in sections:
		var entry: Dictionary = section as Dictionary
		reward.call(
			"record_section_completed",
			subject_id,
			str(entry.get("id", "")),
			str(entry.get("title", "")),
			grade
		)
