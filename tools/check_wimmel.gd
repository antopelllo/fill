extends SceneTree

## Headless-Test für Fills Wimmelwelt.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-wimmel-save \
##   FILL_WIMMEL_DIR=/tmp/fill-wimmel-assets \
##   FILL_LESSONS_DIR=/tmp/fill-wimmel-lessons \
##     godot --headless --path . --script res://tools/check_wimmel.gd

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("FEHLER: " + message)


func _run() -> void:
	await process_frame
	var save_manager: Node = root.get_node_or_null("/root/SaveManager")
	var task_library: Node = root.get_node_or_null("/root/TaskLibrary")
	var coin_manager: Node = root.get_node_or_null("/root/CoinManager")
	var lesson_launch: Node = root.get_node_or_null("/root/LessonLaunchManager")
	var wimmel_store: Node = root.get_node_or_null("/root/WimmelStore")
	_check(save_manager != null and task_library != null and coin_manager != null and wimmel_store != null, "Autoloads fehlen.")
	if save_manager == null or task_library == null or coin_manager == null or wimmel_store == null:
		_finish()
		return
	save_manager.call("set_tts_enabled", false)
	save_manager.call("set_tts_autoplay", false)
	task_library.call("set_enabled", true)

	var scenes := WimmelCatalog.get_scenes()
	_check(scenes.size() >= 1, "Der Wimmel-Katalog ist leer.")
	if scenes.is_empty():
		_finish()
		return
	var scene: Dictionary = scenes[0]
	var validation := WimmelSchema.validate(scene, true)
	_check(bool(validation.get("ok", false)), "Testszene ist ungültig: %s" % str(validation.get("errors", [])))
	var missions := WimmelSchema.get_missions(scene)
	_check(missions.size() >= 1, "Testszene hat keine Mission.")
	var first_mission := missions[0]
	var targets: Array = first_mission.get("targets", [])
	_check(targets.size() >= 2, "Erste Mission hat zu wenige Ziele.")

	var invalid := scene.duplicate(true)
	var invalid_items: Array = invalid.get("items", [])
	for index in invalid_items.size():
		if str((invalid_items[index] as Dictionary).get("id", "")) == str(targets[0]):
			(invalid_items[index] as Dictionary)["fact"] = ""
			break
	invalid["items"] = invalid_items
	var invalid_result := WimmelSchema.validate(invalid, true)
	_check(not bool(invalid_result.get("ok", false)), "Fehlender Fakt wurde nicht erkannt.")

	var world: Node = load("res://src/minigames/wimmel/WimmelWorld.tscn").instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	var cards_host: Node = world.get("_cards_host")
	_check(cards_host != null, "WimmelWorld baut keinen Kartenbereich.")
	if cards_host != null:
		_check((cards_host as Node).get_child_count() >= 1, "WimmelWorld zeigt keine Karte.")
		# Spielbare Szenen zuerst, danach „Coming soon“ ohne Vorschaubild.
		var coming := WimmelCatalog.get_coming_soon()
		_check(coming.size() >= 1, "Katalog kündigt keine Szene an.")
		_check((cards_host as Node).get_child_count() == scenes.size() + coming.size(), "WimmelWorld zeigt nicht alle Karten.")
		var seen_soon := false
		for card_index in (cards_host as Node).get_child_count():
			var card := (cards_host as Node).get_child(card_index)
			var is_soon := str(card.name).begins_with("ComingSoon_")
			if is_soon:
				seen_soon = true
				var soon_photo := card.find_child("Photo", true, false)
				_check(soon_photo != null and soon_photo.get("texture") == null, "Coming-soon-Karte zeigt ein Vorschaubild.")
				var soon_label := card.find_child("ComingSoonLabel", true, false) as Label
				_check(soon_label != null and soon_label.text == "Coming soon", "Coming-soon-Karte ohne Schriftzug.")
				var soon_buttons := card.find_children("*", "Button", true, false)
				for soon_button in soon_buttons:
					_check((soon_button as Button).disabled, "Coming-soon-Karte lässt sich spielen.")
			else:
				_check(not seen_soon, "Spielbare Szene steht hinter einer Coming-soon-Karte.")
				var play_photo := card.find_child("Photo", true, false)
				_check(play_photo != null and play_photo.get("texture") != null, "Spielbare Szene hat kein Vorschaubild.")
	var world_back := world.find_child("BackButton", true, false) as Button
	if world_back == null:
		_check(false, "WimmelWorld: Zurück-Button fehlt.")
	else:
		var world_icon := world_back.get_node_or_null("HomeIcon") as TextureRect
		_check(str(world_back.text).is_empty() and world_icon != null and world_icon.texture != null and world_icon.texture.resource_path == "res://assets/ui/icon_home.png", "WimmelWorld: Zurück-Button nutzt nicht das Haus-Icon.")
		_check(world_icon != null and world_icon.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "WimmelWorld: Haus-Icon wird nicht linear mit Mipmaps gefiltert.")
	if cards_host != null:
		world.call("_show_album")
		await process_frame
		_check(world.get("_album_overlay") != null, "Fundbuch öffnet sich nicht.")
		world.call("_close_album")
		await process_frame
	world.queue_free()
	await process_frame

	var game_scene := load("res://src/minigames/wimmel/WimmelGame.tscn")
	var game = game_scene.instantiate()
	root.add_child(game)
	await process_frame
	game.setup(scene, true, 0, true, false)
	await process_frame
	_check(bool(game.get("_ui_built")), "WimmelGame hat keine UI gebaut.")
	var game_back := game.find_child("BackButton", true, false) as Button
	if game_back == null:
		_check(false, "WimmelGame: Zurück-Button fehlt.")
	else:
		var game_icon := game_back.get_node_or_null("HomeIcon") as TextureRect
		_check(str(game_back.text).is_empty() and game_icon != null and game_icon.texture != null and game_icon.texture.resource_path == "res://assets/ui/icon_home.png", "WimmelGame: Zurück-Button nutzt nicht das Haus-Icon.")
		_check(game_icon != null and game_icon.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, "WimmelGame: Haus-Icon wird nicht linear mit Mipmaps gefiltert.")
	_check(bool(game.get("_intro_overlay").visible), "Intro ist nicht sichtbar.")
	game._on_intro_start()
	await process_frame
	_check(not bool(game.get("_locked")), "Spiel ist nach dem Intro gesperrt.")
	var tray_host: Node = game.get("_tray_host")
	_check(tray_host != null and tray_host.get_child_count() == targets.size(), "Ziel-Leiste zeigt nicht alle Ziele.")
	if tray_host != null and tray_host.get_child_count() > 0:
		_check(tray_host.get_child(0) is Button, "Zielvorschauen sind nicht antippbar.")
	var preview_item := WimmelSchema.find_item(scene, str(targets[0]))
	game._on_target_preview_requested(preview_item)
	await process_frame
	_check(bool(game.get("_target_overlay").visible), "Großvorschau öffnet sich nicht.")
	game._close_target_preview()
	await process_frame
	_check(not bool(game.get("_target_overlay").visible), "Großvorschau schließt nicht.")
	var wrong_item_id := ""
	for item in WimmelSchema.get_items(scene):
		if not targets.has(str(item.get("id", ""))) and not str(item.get("wrong_hint", "")).strip_edges().is_empty():
			wrong_item_id = str(item.get("id", ""))
			break
	_check(not wrong_item_id.is_empty(), "Testszene hat kein Nicht-Ziel mit Hinweis.")
	if not wrong_item_id.is_empty():
		game._on_item_tapped(wrong_item_id)
	await process_frame
	_check(not bool(game.get("_fact_overlay").visible), "Nicht-Ziel öffnet eine Wissenskarte.")
	_check(bool(game.get("_toast_panel").visible), "Nicht-Ziel zeigt keinen freundlichen Hinweis.")

	var coins_before: int = int(coin_manager.call("get_coins"))
	for target in targets:
		game._on_item_tapped(str(target))
		_check(bool(game.get("_fact_overlay").visible), "Wissenskarte fehlt für Ziel %s." % str(target))
		game._on_fact_continue()
		await process_frame
	await process_frame
	await process_frame
	_check(bool(game.get("_result_overlay").visible), "Ergebnisansicht fehlt nach dem letzten Fund.")
	_check(WimmelProgress.is_completed(str(scene.get("id", "")), str(first_mission.get("id", "mission_1"))), "Fortschritt wurde nicht abgeschlossen.")
	_check(WimmelProgress.get_stars(str(scene.get("id", "")), str(first_mission.get("id", "mission_1"))) == 3, "Sterne wurden nicht korrekt vergeben.")
	_check(int(coin_manager.call("get_coins")) == coins_before + 2, "Münzen wurden nicht genau einmal vergeben.")

	var coins_after_first: int = int(coin_manager.call("get_coins"))
	game._on_retry_pressed()
	await process_frame
	for target in targets:
		game._on_item_tapped(str(target))
		game._on_fact_continue()
		await process_frame
	await process_frame
	await process_frame
	_check(int(coin_manager.call("get_coins")) == coins_after_first, "Wiederholung hat erneut Münzen vergeben.")
	game.queue_free()
	await process_frame

	# Hörsuche: Schema, Tonwiedergabe und Ablauf
	var listen_scene: Dictionary = {}
	var listen_index := -1
	for candidate_scene in scenes:
		var candidate_missions := WimmelSchema.get_missions(candidate_scene)
		for candidate_index in candidate_missions.size():
			if WimmelSchema.is_listen_mission(candidate_missions[candidate_index]):
				listen_scene = candidate_scene
				listen_index = candidate_index
				break
		if not listen_scene.is_empty():
			break
	_check(not listen_scene.is_empty() and listen_index >= 0, "Keine Hörsuche im Katalog.")
	if not listen_scene.is_empty() and listen_index >= 0:
		var listen_missions := WimmelSchema.get_missions(listen_scene)
		var listen_mission: Dictionary = listen_missions[listen_index]
		var listen_targets: Array = listen_mission.get("targets", [])
		_check(listen_targets.size() >= 2, "Hörsuche hat zu wenige Ziele.")
		for target in listen_targets:
			var target_item := WimmelSchema.find_item(listen_scene, str(target))
			_check(not str(target_item.get("sound", "")).strip_edges().is_empty(), "Hör-Ziel ohne Ton: %s" % str(target))
		var invalid_listen := listen_scene.duplicate(true)
		var invalid_raw_items: Variant = invalid_listen.get("items", [])
		if invalid_raw_items is Array:
			for raw_item in (invalid_raw_items as Array):
				if raw_item is Dictionary and str((raw_item as Dictionary).get("id", "")) == str(listen_targets[0]):
					(raw_item as Dictionary)["sound"] = ""
					break
		var invalid_listen_result := WimmelSchema.validate(invalid_listen, true)
		_check(not bool(invalid_listen_result.get("ok", false)), "Hör-Auftrag ohne Ton wurde nicht abgelehnt.")
		var listen_game = game_scene.instantiate()
		root.add_child(listen_game)
		await process_frame
		listen_game.setup(listen_scene, true, listen_index, false, false)
		await process_frame
		listen_game._on_intro_start()
		await process_frame
		await process_frame
		_check(bool(listen_game.get("_listen_mode")), "Hörsuche ist nicht im Hör-Modus.")
		var listen_sound_button: Button = listen_game.get("_sound_button") as Button
		_check(listen_sound_button != null and listen_sound_button.visible, "Ton-Knopf ist in der Hörsuche nicht sichtbar.")
		var listen_current: Dictionary = listen_game.call("_current_listen_item")
		_check(str(listen_current.get("id", "")) == str(listen_targets[0]), "Erster Suchton zeigt nicht auf das erste Ziel.")
		var listen_player: AudioStreamPlayer = listen_game.get("_sound_player") as AudioStreamPlayer
		_check(listen_player != null and listen_player.stream != null, "Suchton wurde nicht geladen.")
		var wrong_listen_id := str(listen_targets[1])
		listen_game._on_item_tapped(wrong_listen_id)
		await process_frame
		_check(not bool(listen_game.get("_fact_overlay").visible), "Falscher Ton öffnet eine Wissenskarte.")
		_check(bool(listen_game.get("_toast_panel").visible), "Falscher Ton zeigt keinen Hinweis.")
		for target in listen_targets:
			listen_game._on_item_tapped(str(target))
			_check(bool(listen_game.get("_fact_overlay").visible), "Hör-Ziel öffnet keine Wissenskarte: %s" % str(target))
			listen_game._on_fact_continue()
			await process_frame
			await process_frame
		_check(bool(listen_game.get("_result_overlay").visible), "Hörsuche zeigt kein Ergebnis.")
		listen_game.queue_free()
		await process_frame

	var stretch := str(wimmel_store.call("get_storage_root"))
	var temp_image_path := "/tmp/fill-wimmel-test-image.png"
	var image := Image.create(800, 600, false, Image.FORMAT_RGBA8)
	image.fill(Color("#F0C040"))
	image.save_png(temp_image_path)
	var imported: Dictionary = wimmel_store.call("import_image_from_path", temp_image_path)
	_check(bool(imported.get("ok", false)), "Bildimport ist fehlgeschlagen: %s" % str(imported.get("message", "")))
	if bool(imported.get("ok", false)):
		var imported_path := str(imported.get("image_path", ""))
		_check(FileAccess.file_exists(imported_path), "Importiertes Bild fehlt.")
		_check(wimmel_store.call("load_texture", imported_path) != null, "Importiertes Bild ist nicht ladbar.")
		wimmel_store.call("delete_asset", imported_path)
		_check(not FileAccess.file_exists(imported_path), "Bild wurde nicht gelöscht.")
	DirAccess.remove_absolute(temp_image_path)
	_check(stretch.begins_with("/tmp") or stretch.begins_with("user://"), "Unerwarteter Wimmel-Speicherpfad.")

	var task := scene.duplicate(true)
	task["id"] = "wimmel_test_custom"
	task["title"] = "Eltern-Test"
	task["meta"] = {"source": "parent"}
	var section := {
		"id": "wimmel_test_section",
		"title": "Eltern-Test",
		"instruction": str(task.get("prompt", "")),
		"type": "wimmel",
		"tasks": [task]
	}
	var saved: Dictionary = task_library.call("save_collection", "fill_sachunterricht", 2, section)
	_check(bool(saved.get("ok", false)), "Eltern-Wimmelbild konnte nicht gespeichert werden.")
	var catalog: Array = lesson_launch.call("get_catalog")
	var found_custom := false
	for entry in catalog:
		if str(entry.get("title", "")) == "Eltern-Test":
			found_custom = true
			break
	_check(found_custom, "Eltern-Wimmelbild erscheint nicht in Meine Lektionen.")
	var section_path := str(saved.get("path", ""))
	if not section_path.is_empty():
		var loaded: Dictionary = task_library.call("get_collection", section_path)
		var loaded_sections: Array = loaded.get("sections", [])
		_check(loaded_sections.size() == 1, "Eltern-Sammlung hat keine Sektion.")
		if loaded_sections.size() == 1:
			var loaded_tasks: Array = (loaded_sections[0] as Dictionary).get("tasks", [])
			_check(loaded_tasks.size() == 1, "Eltern-Wimmelbild fehlt in der Sammlung.")
			var loader_script: Script = load("res://src/subjects/fill_deutsch/LessonLoader.gd")
			var prepared: Array = loader_script.call("prepare_section_tasks", loaded_sections[0] as Dictionary, "de") if loader_script != null else []
			_check(prepared.size() == 1, "LessonLoader überspringt das Wimmelbild.")
		task_library.call("delete_collection", section_path)

	var editor_scene := load("res://src/parent_zone/WimmelEditorView.tscn")
	var editor = editor_scene.instantiate()
	root.add_child(editor)
	await process_frame
	editor.setup_existing(scene, "fill_sachunterricht", 2, "", "", "Testszene")
	await process_frame
	_check(bool(editor.get("_editor_view").visible), "Wimmel-Editor öffnet die Bearbeitungsansicht nicht.")
	var editor_canvas = editor.get("_canvas")
	if editor_canvas != null and not (editor_canvas.items as Array).is_empty():
		var moved_rect: Array = (editor_canvas.items[0] as Dictionary).get("hitbox", {}).get("rect", [])
		if moved_rect.size() == 4:
			moved_rect[0] = 0.12
			(editor_canvas.items[0] as Dictionary)["hitbox"]["rect"] = moved_rect
			editor.call("_on_canvas_item_changed", 0)
			var view_items: Array = editor.get("_items")
			var view_rect: Array = (view_items[0] as Dictionary).get("hitbox", {}).get("rect", [])
			_check(view_rect.size() == 4 and abs(float(view_rect[0]) - 0.12) < 0.001, "Hotspot-Verschiebung wird nicht in die Editor-Daten übernommen.")
	var title_edit: LineEdit = editor.get("_title_edit")
	var prompt_edit: TextEdit = editor.get("_prompt_edit")
	if title_edit != null:
		title_edit.text = "Editor-Test"
	if prompt_edit != null:
		prompt_edit.text = "Finde vier große Dinge."
	var editor_saved := [false]
	editor.saved.connect(func() -> void: editor_saved[0] = true)
	editor.call("_save_current")
	await process_frame
	await process_frame
	_check(bool(editor_saved[0]), "Wimmel-Editor hat nicht gespeichert.")
	var editor_path := ""
	for payload in task_library.call("get_all_collections"):
		var sections_value: Variant = (payload as Dictionary).get("sections", [])
		if sections_value is Array:
			for raw_section in (sections_value as Array):
				if raw_section is Dictionary and str((raw_section as Dictionary).get("title", "")) == "Editor-Test":
					editor_path = str((payload as Dictionary).get("_generated_path", ""))
	if not editor_path.is_empty():
		task_library.call("delete_collection", editor_path)
	_check(not editor_path.is_empty(), "Editor-Test wurde nicht in TaskLibrary gefunden.")
	editor.queue_free()
	await process_frame

	var new_image_path := "/tmp/fill-wimmel-new-image.png"
	var new_image := Image.create(800, 600, false, Image.FORMAT_RGBA8)
	new_image.fill(Color("#8ED8E8"))
	new_image.save_png(new_image_path)
	var new_editor = editor_scene.instantiate()
	root.add_child(new_editor)
	await process_frame
	new_editor.call("_on_file_selected", new_image_path)
	await process_frame
	_check(bool(new_editor.get("_editor_view").visible), "Neues Wimmelbild öffnet den Editor nicht.")
	var new_title: LineEdit = new_editor.get("_title_edit")
	var new_prompt: TextEdit = new_editor.get("_prompt_edit")
	if new_title != null:
		new_title.text = "Neues Elternbild"
	if new_prompt != null:
		new_prompt.text = "Finde zwei Dinge."
	new_editor.call("_on_rect_drawn", Rect2(0.1, 0.1, 0.2, 0.2))
	await process_frame
	var new_label: LineEdit = new_editor.get("_item_label_edit")
	var new_fact: TextEdit = new_editor.get("_item_fact_edit")
	if new_label != null:
		new_label.text = "das erste Ding"
	if new_fact != null:
		new_fact.text = "Das erste Ding ist ein Test."
	new_editor.call("_on_item_fields_changed")
	new_editor.call("_on_rect_drawn", Rect2(0.6, 0.6, 0.2, 0.2))
	await process_frame
	if new_label != null:
		new_label.text = "das zweite Ding"
	if new_fact != null:
		new_fact.text = "Das zweite Ding ist auch ein Test."
	new_editor.call("_on_item_fields_changed")
	var new_saved := [false]
	new_editor.saved.connect(func() -> void: new_saved[0] = true)
	new_editor.call("_save_current")
	await process_frame
	await process_frame
	_check(bool(new_saved[0]), "Neues Elternbild wurde nicht gespeichert.")
	var new_path := ""
	for payload in task_library.call("get_all_collections"):
		var sections_value: Variant = (payload as Dictionary).get("sections", [])
		if sections_value is Array:
			for raw_section in (sections_value as Array):
				if raw_section is Dictionary and str((raw_section as Dictionary).get("title", "")) == "Neues Elternbild":
					new_path = str((payload as Dictionary).get("_generated_path", ""))
	if not new_path.is_empty():
		task_library.call("delete_collection", new_path)
	_check(not new_path.is_empty(), "Neues Elternbild wurde nicht in TaskLibrary gefunden.")
	var new_asset := str(new_editor.get("_scene_image_path"))
	if not new_asset.is_empty():
		wimmel_store.call("delete_asset_if_unused", new_asset)
	new_editor.queue_free()
	DirAccess.remove_absolute(new_image_path)
	await process_frame

	var pack_path := "/tmp/fill-wimmel-test.fillwimmel"
	var pack_script: Script = load("res://src/minigames/wimmel/WimmelPack.gd")
	var export_result: Dictionary = pack_script.call("export_task", scene, str(scene.get("scene_image", "")), pack_path) if pack_script != null else {}
	_check(bool(export_result.get("ok", false)), "Wimmel-Paket konnte nicht exportiert werden: %s" % str(export_result.get("message", "")))
	_check(FileAccess.file_exists(pack_path), "Exportiertes Wimmel-Paket fehlt.")
	var import_result: Dictionary = pack_script.call("import_pack", pack_path, wimmel_store) if pack_script != null else {}
	_check(bool(import_result.get("ok", false)), "Wimmel-Paket konnte nicht importiert werden: %s" % str(import_result.get("message", "")))
	if bool(import_result.get("ok", false)):
		var imported_task: Dictionary = import_result.get("task", {})
		var imported_section := {
			"id": "wimmel_import_test",
			"title": str(imported_task.get("title", "Import-Test")),
			"instruction": str(imported_task.get("prompt", "")),
			"type": "wimmel",
			"tasks": [imported_task]
		}
		var imported_saved: Dictionary = task_library.call("save_collection", str(imported_task.get("subject", "fill_sachunterricht")), int(imported_task.get("grade", 2)), imported_section)
		_check(bool(imported_saved.get("ok", false)), "Importiertes Wimmelbild konnte nicht als Lektion gespeichert werden.")
		if bool(imported_saved.get("ok", false)):
			task_library.call("delete_collection", str(imported_saved.get("path", "")))
		wimmel_store.call("delete_asset_if_unused", str(imported_task.get("scene_image", "")))
	DirAccess.remove_absolute(pack_path)

	var shell = load("res://src/core_ui/LessonShell.tscn").instantiate()
	root.add_child(shell)
	await process_frame
	shell.setup({"id": "fill_sachunterricht", "display_name": "Sachunterricht"})
	var shell_completed := [false]
	shell.wimmel_completed.connect(func() -> void: shell_completed[0] = true)
	shell.set_task(scene, 0, 1)
	await process_frame
	var shell_game = shell.get("_wimmel_game")
	_check(shell_game != null, "LessonShell hängt das Wimmelspiel nicht ein.")
	if shell_game != null:
		shell_game._on_intro_start()
		await process_frame
		for target in targets:
			shell_game._on_item_tapped(str(target))
			shell_game._on_fact_continue()
			await process_frame
		await process_frame
		await process_frame
		_check(bool(shell_game.get("_result_overlay").visible), "Wimmelspiel in der Lektion zeigt kein Ergebnis.")
		shell_game._on_completed_pressed()
		await process_frame
	_check(bool(shell_completed[0]), "LessonShell meldet den Wimmelabschluss nicht.")
	shell.queue_free()
	await process_frame

	await process_frame
	await process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_wimmel: OK – Katalog, Spiel, Fakten, Fortschritt, Münzen, Import, Lektion und Editor funktionieren.")
		quit(0)
	else:
		printerr("check_wimmel: %d Fehler." % _errors.size())
		quit(1)
