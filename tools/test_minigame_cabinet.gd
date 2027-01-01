extends Control

var _errors: Array[String] = []


func _check(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("test_minigame_cabinet: " + message)


func _ready() -> void:
	CoinManager.add_coins(1)
	MinigameCabinet.pending_game_path = "res://src/minigames/fill_flight/FillFlight.tscn"
	var packed := load("res://src/core_ui/MinigameCabinet.tscn") as PackedScene
	_check(packed != null, "Cabinet-Szene fehlt")
	if packed == null:
		_finish()
		return
	var cabinet := packed.instantiate() as MinigameCabinet
	add_child(cabinet)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var screen := cabinet.get("_screen") as SubViewport
	var container := cabinet.get("_container") as SubViewportContainer
	var game := cabinet.get("_game") as Node
	_check(screen != null, "SubViewport fehlt")
	_check(container != null and container.visible, "Screen-Container fehlt")
	_check(game != null, "Mini-Game wurde nicht geladen")
	var expected := MinigameCabinet.game_size_for(cabinet.get_viewport_rect().size)
	_check(screen.size == expected, "SubViewport passt nicht zum Bildschirmformat: %s statt %s" % [screen.size, expected])
	_check(screen.size.x >= 1280 and screen.size.y >= 720, "Spielfläche muss mindestens 1280x720 sein")
	_check(container.size.x > 100.0 and container.size.y > 50.0, "Screen wurde nicht skaliert")
	# Formate: 16:9 bleibt 1280x720, 4:3 wird höher, 20:9 breiter, Extreme werden begrenzt.
	_check(MinigameCabinet.game_size_for(Vector2(1920, 1080)) == Vector2i(1280, 720), "16:9 muss 1280x720 ergeben")
	_check(MinigameCabinet.game_size_for(Vector2(1024, 768)) == Vector2i(1280, 960), "4:3 muss 1280x960 ergeben")
	_check(MinigameCabinet.game_size_for(Vector2(2400, 1080)) == Vector2i(1600, 720), "20:9 muss 1600x720 ergeben")
	_check(MinigameCabinet.game_size_for(Vector2(3840, 1080)) == Vector2i(1680, 720), "Sehr breite Bildschirme werden auf 21:9 begrenzt")
	_check(MinigameCabinet.game_size_for(Vector2(1000, 1000)) == Vector2i(1280, 960), "Sehr hohe Bildschirme werden auf 4:3 begrenzt")
	var screen_rect_now: Rect2 = cabinet.get("_screen_rect")
	var view := cabinet.get_viewport_rect().size
	_check(is_equal_approx(screen_rect_now.size.x, view.x) or is_equal_approx(screen_rect_now.size.y, view.y), "Spiel füllt den Bildschirm nicht aus (kein Fernseher mehr)")
	var sky := game.get_node_or_null("Background") as PaperSky if game != null else null
	_check(sky != null, "Fill Flight hat keinen Karo-Himmel (PaperSky)")
	_check(game != null and game.get_node_or_null("Ground") is PaperGround, "Fill Flight hat keinen Boden (PaperGround)")
	# Tageszeit folgt den Punkten: 0 = Morgen, 10 = Mittag, 20 = Abend, 30 = Nacht, 40 = wieder Morgen.
	if sky != null and game != null:
		for case in [[0, "Morgen"], [10, "Mittag"], [20, "Abend"], [30, "Nacht"], [40, "Morgen"]]:
			game.set("_score", int(case[0]))
			game.call("_update_daylight")
			sky.snap_to(sky.day)
			_check(sky.phase_name() == str(case[1]), "Fill Flight bei %d Punkten: %s statt %s" % [int(case[0]), sky.phase_name(), str(case[1])])
		_check(sky.night_amount() < 0.05, "Am Morgen darf keine Nacht sein")
		game.set("_score", 30)
		game.call("_update_daylight")
		sky.snap_to(sky.day)
		_check(sky.night_amount() > 0.9, "Bei 30 Punkten muss Nacht sein")
		game.set("_score", 0)
		game.call("_update_daylight")
		sky.snap_to(0.0)
	# Start-/Ergebniskarte als Papierzettel mit Titel auf Klebeband.
	if game != null:
		_check(game.get_node_or_null("Overlay/Center/Card/PaperBack") != null, "Fill-Flight-Karte ist kein Papierzettel (GameCard)")
		var card_title := game.get("overlay_title") as Label
		_check(card_title != null and card_title.get_parent().name == "TitleTape", "Kartentitel steht nicht auf Klebeband")
		var how_to := game.get_node_or_null("Overlay/Center/Card/VBox/Tutorial") 
		if how_to != null:
			var preview := how_to.find_child("HowTo", true, false) as GameHowTo
			_check(preview != null and preview.game == "flight", "„So geht's“ zeigt keine Fill-Flight-Vorschau (GameHowTo)")
	var readme := FileAccess.get_file_as_string("res://assets/ui/minigames/sprites/README.md")
	for slot_name in MinigameArt.SLOTS:
		_check(readme.contains("`%s.png`" % slot_name), "Mini-Game-Grafik %s fehlt in assets/ui/minigames/sprites/README.md" % slot_name)
	var game_overlay := game.get("overlay") as Control if game != null else null
	if game_overlay != null:
		game_overlay.visible = false
	await get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/opencode/minigame_cabinet.png")
	print("cabinet screen rect: ", cabinet.get("_screen_rect"))

	# Input forwarding: click the in-game primary button and expect the game
	# to leave the menu state.
	game_overlay.visible = true
	await get_tree().process_frame
	var primary := game.get_node_or_null("Overlay/Center/Card/VBox/Buttons/PrimaryButton") as Button
	_check(primary != null, "Start-Button im Spiel fehlt")
	if primary != null and not primary.disabled:
		var screen_rect: Rect2 = cabinet.get("_screen_rect")
		var scale_value := screen_rect.size.x / float(screen.size.x)
		var target := screen_rect.position + primary.get_global_rect().get_center() * scale_value
		var window_scale := Vector2(get_window().size) / get_viewport_rect().size
		var physical_target := target * window_scale
		var motion := InputEventMouseMotion.new()
		motion.position = physical_target
		get_viewport().push_input(motion)
		var down := InputEventMouseButton.new()
		down.button_index = MOUSE_BUTTON_LEFT
		down.pressed = true
		down.position = physical_target
		get_viewport().push_input(down)
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = physical_target
		get_viewport().push_input(up)
		await get_tree().process_frame
		await get_tree().process_frame
		var state := int(game.get("_state"))
		_check(state != 0, "Input wurde nicht an das Mini-Game weitergegeben")
		print("game state after forwarded click: ", state)
	cabinet.queue_free()
	await get_tree().process_frame
	for path in [
		"res://src/minigames/lemon_jump/LemonJump.tscn",
		"res://src/minigames/fill_catcher/FillCatcher.tscn",
	]:
		MinigameCabinet.pending_game_path = path
		var other := packed.instantiate() as MinigameCabinet
		add_child(other)
		await get_tree().process_frame
		await get_tree().process_frame
		_check(other.get("_game") != null, "Spiel im Cabinet lädt nicht: " + path)
		var other_game := other.get("_game") as Node
		if other_game != null:
			var sky_path := "Background/Sky" if path.contains("lemon_jump") else "Background"
			_check(other_game.get_node_or_null(sky_path) is PaperSky, "Karo-Himmel fehlt: " + path)
			if path.contains("fill_catcher"):
				_check(other_game.get_node_or_null("Counter") is PaperGround, "Theke fehlt in Fill Catcher")
				var area := other_game.get_node("GameArea") as Control
				_check(area.size.x <= 1280.0 + 0.5, "Fill-Catcher-Spielfläche ist breiter als 1280")
		other.queue_free()
		await get_tree().process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("OK: minigame cabinet")
		get_tree().quit(0)
	else:
		for error in _errors:
			printerr("test_minigame_cabinet: " + error)
		get_tree().quit(1)
