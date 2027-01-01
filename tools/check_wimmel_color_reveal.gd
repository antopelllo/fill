extends SceneTree

## Headless-Test fürs Einfärben handgezeichneter Wimmelbilder.
##
## Prüft die handgezeichnete Medienwerkstatt (Schwarz-Weiß, Hitboxen treffen
## ihr eigenes Objekt) und das Einfärben: Mit einer ausgemalten Fassung
## (`scene_image_color`) färbt sich jedes gefundene Objekt ein, Funde aus
## früheren Aufträgen sind sofort farbig, und sind alle Objekte gefunden,
## wird das ganze Bild farbig. Ohne Farbfassung bleibt alles wie bisher.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/opencode/wimmel-color-save \
##     godot --headless --path . --script res://tools/check_wimmel_color_reveal.gd

var _errors: Array[String] = []
var _store: Node
var _save: Node
var _canvas_script: GDScript
var _reveal_seconds := 1.0
var _full_seconds := 2.0


func _init() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("FEHLER: " + message)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout
	await process_frame


func _run() -> void:
	await process_frame
	var save_manager: Node = root.get_node_or_null("/root/SaveManager")
	if save_manager == null:
		_check(false, "SaveManager fehlt.")
		_finish()
		return
	_store = root.get_node_or_null("/root/WimmelStore")
	_save = save_manager
	# Zur Laufzeit laden: WimmelCanvas nutzt Autoloads, die beim Kompilieren
	# eines --script-Tests noch nicht bekannt sind.
	_canvas_script = load("res://src/minigames/wimmel/WimmelCanvas.gd")
	var constants := _canvas_script.get_script_constant_map()
	_reveal_seconds = float(constants.get("REVEAL_SECONDS", 1.0))
	_full_seconds = float(constants.get("FULL_REVEAL_SECONDS", 2.0))
	save_manager.call("reset_data")
	save_manager.call("set_tts_enabled", false)
	save_manager.call("set_tts_autoplay", false)

	var scene := _medien_scene()
	_check(not scene.is_empty(), "Szene „medien“ fehlt im Katalog.")
	if scene.is_empty():
		_finish()
		return
	_check(str(scene.get("title", "")) == "Medienwerkstatt", "Medienwerkstatt hat den falschen Titel.")
	var meta: Dictionary = scene.get("meta", {})
	_check(str(meta.get("license", "")) == "MIT", "Medienwerkstatt ist nicht als Handzeichnung (MIT) eingetragen.")
	var size_value: Array = scene.get("image_size", [])
	var texture := _store.call("load_texture", str(scene.get("scene_image", ""))) as Texture2D
	_check(texture != null, "Schwarz-Weiß-Bild der Medienwerkstatt lädt nicht.")
	if texture != null:
		_check(texture.get_width() == int(size_value[0]) and texture.get_height() == int(size_value[1]), "image_size passt nicht zum Bild.")

	await _check_hitboxes(scene)
	# Vorschul-Szene: Linienzeichnung mit vorhandener ausgemalter Fassung.
	var garden := _scene_by_id("zitronengarten")
	_check(not garden.is_empty(), "Szene „zitronengarten“ fehlt im Katalog.")
	if not garden.is_empty():
		_check(int(garden.get("grade", -1)) == 0, "Zitronengarten ist nicht für die Vorschule.")
		var garden_color := _store.call("load_texture", str(garden.get("scene_image_color", ""))) as Texture2D
		var garden_bw := _store.call("load_texture", str(garden.get("scene_image", ""))) as Texture2D
		_check(garden_color != null and garden_bw != null and garden_color.get_size() == garden_bw.get_size(), "Zitronengarten: Farbfassung fehlt oder hat eine andere Größe.")
		await _check_hitboxes(garden, 17)
	await _check_canvas_unit()
	await _check_game_without_color(scene)
	await _check_game_with_color(scene)
	_finish()


func _medien_scene() -> Dictionary:
	return _scene_by_id("medien")


func _scene_by_id(scene_id: String) -> Dictionary:
	for entry in WimmelCatalog.get_scenes():
		if str((entry as Dictionary).get("id", "")) == scene_id:
			return WimmelSchema.normalize(entry as Dictionary)
	return {}


## Jeder Hitbox-Mittelpunkt muss das eigene Objekt treffen (keine Überdeckung).
func _check_hitboxes(scene: Dictionary, expected_items: int = 16) -> void:
	var canvas = _canvas_script.new()
	canvas.size = Vector2(1280, 768)
	root.add_child(canvas)
	await process_frame
	var size_value: Array = scene.get("image_size", [])
	var image_size := Vector2(float(size_value[0]), float(size_value[1]))
	canvas.set_image(_store.call("load_texture", str(scene.get("scene_image", ""))), image_size)
	var items := WimmelSchema.get_items(scene)
	canvas.set_items(items)
	_check(items.size() == expected_items, "%s hat %d statt %d Objekte." % [scene.get("title", ""), items.size(), expected_items])
	for item in items:
		var item_id := str(item.get("id", ""))
		var rect: Array = (item.get("hitbox", {}) as Dictionary).get("rect", [])
		var area := float(rect[2]) * float(rect[3])
		var center := Vector2(float(rect[0]) + float(rect[2]) * 0.5, float(rect[1]) + float(rect[3]) * 0.5) * image_size
		var center_hit: Dictionary = canvas.call("_find_item_at", center)
		# Kleine Objekte: die Mitte trifft sich selbst. Große Flächen (Baum,
		# Haus) dürfen kleinere Objekte enthalten, müssen aber auf mindestens
		# einem Viertel ihrer Fläche selbst antippbar bleiben.
		if area < 0.05:
			_check(str(center_hit.get("id", "")) == item_id, "Hitbox-Mitte von %s trifft %s." % [item_id, center_hit.get("id", "nichts")])
		var own := 0
		var samples := 0
		for sx in 9:
			for sy in 9:
				var point := Vector2(float(rect[0]) + float(rect[2]) * (0.05 + 0.9 * sx / 8.0), float(rect[1]) + float(rect[3]) * (0.05 + 0.9 * sy / 8.0)) * image_size
				samples += 1
				if str((canvas.call("_find_item_at", point) as Dictionary).get("id", "")) == item_id:
					own += 1
		_check(own * 4 >= samples, "%s ist nur auf %d von %d Stellen antippbar." % [item_id, own, samples])
	canvas.queue_free()
	await process_frame


func _check_canvas_unit() -> void:
	var canvas = _canvas_script.new()
	canvas.size = Vector2(640, 400)
	root.add_child(canvas)
	await process_frame
	var base := Image.create(64, 40, false, Image.FORMAT_RGBA8)
	base.fill(Color.WHITE)
	var color := Image.create(64, 40, false, Image.FORMAT_RGBA8)
	color.fill(Color(0.9, 0.3, 0.2))
	canvas.set_image(ImageTexture.create_from_image(base), Vector2(64, 40))
	var items: Array[Dictionary] = [
		{"id": "a", "hitbox": {"shape": "rect", "rect": [0.1, 0.1, 0.2, 0.2]}},
		{"id": "b", "hitbox": {"shape": "polygon", "points": [[0.6, 0.6], [0.9, 0.6], [0.8, 0.9]]}},
	]
	canvas.set_items(items)
	canvas.reveal_item("a", true)
	_check(not canvas.has_color_reveal() and canvas.get_revealed_ids().has("a"), "Canvas merkt sich Funde ohne Farbbild nicht.")
	canvas.set_color_image(null)
	_check(canvas.get_revealed_ids().is_empty(), "Ohne Farbbild bleiben Einfärbe-Reste stehen.")
	canvas.set_color_image(ImageTexture.create_from_image(color))
	_check(canvas.has_color_reveal(), "Canvas erkennt das Farbbild nicht.")
	canvas.reveal_item("a", true)
	_check(canvas.get_reveal_progress("a") < 0.5, "Einfärben springt sofort auf voll statt einzublenden.")
	_check(bool(canvas.call("_reveal_animating")), "Einfärben startet keine Animation.")
	await _wait(_reveal_seconds + 0.2)
	_check(is_equal_approx(canvas.get_reveal_progress("a"), 1.0), "Objekt ist nach der Animation nicht voll farbig.")
	# Die Spieluhr läuft weiter, gezeichnet wird aber nur noch beim Animieren.
	_check(not bool(canvas.call("_reveal_animating")), "Animation läuft nach dem Einfärben weiter.")
	canvas.reveal_item("b", false)
	_check(is_equal_approx(canvas.get_reveal_progress("b"), 1.0), "Sofort-Einfärben (ohne Animation) klappt nicht.")
	_check(canvas.get_reveal_progress("fehlt") == 0.0 and not canvas.is_fully_revealed(), "Nicht gefundenes Objekt ist farbig.")
	canvas.reveal_all(true)
	await _wait(_full_seconds + 0.2)
	_check(canvas.is_fully_revealed() and is_equal_approx(canvas.get_full_reveal_progress(), 1.0), "Ganzes Bild wird nicht farbig.")
	_check(is_equal_approx(canvas.get_reveal_progress("fehlt"), 1.0), "Nach dem Vollfärben bleiben Bereiche grau.")
	canvas.queue_free()
	await process_frame


func _new_game(scene: Dictionary, persist: bool = true) -> Node:
	var game: Node = load("res://src/minigames/wimmel/WimmelGame.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.call("setup", scene, true, 0, persist, false)
	await process_frame
	return game


func _check_game_without_color(scene: Dictionary) -> void:
	var game := await _new_game(scene)
	var canvas = game.get("_canvas")
	if scene.has("scene_image_color"):
		_check(canvas.has_color_reveal(), "Eingetragene Farbfassung wird nicht geladen.")
	else:
		_check(not canvas.has_color_reveal(), "Ohne Farbfassung ist das Einfärben aktiv.")
		game.call("_on_intro_start")
		await process_frame
		var targets: Array = (WimmelSchema.get_missions(scene)[0] as Dictionary).get("targets", [])
		game.call("_on_item_tapped", str(targets[0]))
		game.call("_on_fact_continue")
		await process_frame
		_check(canvas.get_revealed_ids().is_empty(), "Ohne Farbfassung wird trotzdem eingefärbt.")
	game.queue_free()
	await process_frame


func _check_game_with_color(scene: Dictionary) -> void:
	# Testfassung: das Schwarz-Weiß-Bild eingefärbt, nur im Testordner.
	var base := (_store.call("load_texture", str(scene.get("scene_image", ""))) as Texture2D).get_image()
	base.convert(Image.FORMAT_RGBA8)
	var tinted := Image.create(base.get_width(), base.get_height(), false, Image.FORMAT_RGBA8)
	tinted.fill(Color(0.55, 0.85, 0.95))
	tinted.blend_rect(base, Rect2i(Vector2i.ZERO, base.get_size()), Vector2i.ZERO)
	var color_path := OS.get_user_data_dir().path_join("wimmel_color_test.png")
	tinted.save_png(color_path)
	var colored := scene.duplicate(true)
	colored["scene_image_color"] = color_path
	var validation := WimmelSchema.validate(colored, true)
	_check(bool(validation.get("ok", false)), "Szene mit Farbfassung ist ungültig: %s" % str(validation.get("errors", [])))

	var scene_id := str(scene.get("id", ""))
	var items := WimmelSchema.get_items(scene)
	var missions := WimmelSchema.get_missions(scene)
	var first_targets: Array = (missions[0] as Dictionary).get("targets", [])

	_save.call("reset_data")
	_save.call("set_tts_enabled", false)
	# 1) Neuer Fund färbt sich ein (animiert), andere bleiben grau.
	var game := await _new_game(colored)
	var canvas = game.get("_canvas")
	_check(canvas.has_color_reveal(), "Farbfassung wird im Spiel nicht geladen.")
	_check(canvas.get_revealed_ids().is_empty(), "Neues Spiel startet schon teilweise farbig.")
	game.call("_on_intro_start")
	await process_frame
	var first_id := str(first_targets[0])
	game.call("_on_item_tapped", first_id)
	_check(canvas.get_revealed_ids().has(first_id), "Gefundenes Objekt wird nicht eingefärbt.")
	_check(canvas.get_reveal_progress(first_id) < 0.5, "Einfärben im Spiel ist nicht animiert.")
	_check(canvas.get_revealed_ids().size() == 1 and not canvas.is_fully_revealed(), "Es färben sich mehr Objekte als gefunden.")
	game.call("_on_fact_continue")
	await process_frame
	game.queue_free()
	await process_frame

	# 2) Funde aus anderen Aufträgen (Fundbuch) sind beim nächsten Start sofort farbig.
	for index in items.size() - 1:
		WimmelProgress.record_album(scene_id, items[index])
	game = await _new_game(colored)
	canvas = game.get("_canvas")
	_check(canvas.get_revealed_ids().size() == items.size() - 1, "Frühere Funde sind beim Start nicht farbig (%d von %d)." % [canvas.get_revealed_ids().size(), items.size() - 1])
	_check(is_equal_approx(canvas.get_reveal_progress(str(items[0].get("id", ""))), 1.0), "Frühere Funde blenden erneut ein statt sofort farbig zu sein.")
	_check(not canvas.is_fully_revealed(), "Bild ist farbig, obwohl ein Objekt fehlt.")

	# 3) Letztes Objekt gefunden -> ganzes Bild wird farbig.
	var last_id := str(items[items.size() - 1].get("id", ""))
	var last_mission := -1
	for index in missions.size():
		var mission := missions[index] as Dictionary
		if ((mission.get("targets", []) as Array).has(last_id)) and str(mission.get("mode", "find")) != "listen":
			last_mission = index
			break
	_check(last_mission >= 0, "Kein Such-Auftrag enthält %s." % last_id)
	game.queue_free()
	await process_frame
	if last_mission >= 0:
		game = await _new_game(colored)
		game.call("_on_intro_choose_mission", last_mission)
		await process_frame
		canvas = game.get("_canvas")
		game.call("_on_item_tapped", last_id)
		_check(canvas.is_fully_revealed(), "Nach dem letzten Fund wird das Bild nicht ganz farbig.")
		_check(canvas.get_full_reveal_progress() < 0.5, "Vollfärben ist nicht animiert.")
		await _wait(_full_seconds + 0.2)
		_check(is_equal_approx(canvas.get_full_reveal_progress(), 1.0), "Vollfärben endet nicht bei 100 %.")
		game.queue_free()
		await process_frame

	# 4) Vorschau ohne Speichern nutzt das Fundbuch nicht.
	game = await _new_game(colored, false)
	canvas = game.get("_canvas")
	_check(canvas.get_revealed_ids().is_empty(), "Vorschau ohne Speichern färbt aus dem Fundbuch ein.")
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(color_path)


func _finish() -> void:
	if _errors.is_empty():
		print("check_wimmel_color_reveal: OK – Handzeichnung, Hitboxen, Einfärben einzeln/aus dem Fundbuch/ganzes Bild.")
		quit(0)
	else:
		printerr("check_wimmel_color_reveal: %d Fehler." % _errors.size())
		quit(1)
