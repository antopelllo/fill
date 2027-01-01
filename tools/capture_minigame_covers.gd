extends SceneTree

## Nimmt die Hub-Cover der drei Mini-Games direkt aus dem laufenden Spiel auf:
## Das Spiel startet, ein kleiner Autopilot spielt ein paar Sekunden, dann
## wird ein herangezoomter Ausschnitt mit Fill in der Mitte gespeichert (ohne
## HUD). Die Cover bestehen damit nur aus den gezeichneten Sprites und dem
## Karo-Himmel des Spiels.
##
## Aufruf (braucht ein Fenster, nicht --headless):
##   FILL_SAVE_DIR=/tmp/fill_covers godot --path . --resolution 2560x1440 \
##     --script res://tools/capture_minigame_covers.gd
##
## Mit COVER_ONLY=fill_catcher (usw.) wird nur ein Cover neu aufgenommen.
##
## Ergebnis: assets/ui/minigames/covers/{fill_flight,lemon_jump,fill_catcher}.png

const OUT_DIR := "res://assets/ui/minigames/covers/"
## Fenster in doppelter Auflösung: Das Spiel sieht weiter 1280×720
## (Stretch-Modus canvas_items), die Sprites werden aber scharf gezeichnet.
const WINDOW := Vector2i(2560, 1440)
## Ausschnitt (16:9, in Spiel-Pixeln) um Fill je Spiel, etwa 3,6–4× herangezoomt.
const CROPS := {"fill_flight": Vector2(352, 198), "lemon_jump": Vector2(320, 180), "fill_catcher": Vector2(352, 198)}
const OUT_SIZE := Vector2i(640, 360)
const GAMES := {
	"fill_flight": "res://src/minigames/fill_flight/FillFlight.tscn",
	"lemon_jump": "res://src/minigames/lemon_jump/LemonJump.tscn",
	"fill_catcher": "res://src/minigames/fill_catcher/FillCatcher.tscn",
}


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = WINDOW
	var save: Node = root.get_node("/root/SaveManager")
	save.reset_data()
	save.complete_profile_setup("Fill", "girl", 1)
	root.get_node("/root/CoinManager").call("add_coins", 10)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var failed := false
	var only := OS.get_environment("COVER_ONLY")
	for game_id in GAMES:
		if not only.is_empty() and only != game_id:
			continue
		var ok := await _capture(game_id, str(GAMES[game_id]))
		failed = failed or not ok
	quit(1 if failed else 0)


func _capture(game_id: String, scene_path: String) -> bool:
	var game := (load(scene_path) as PackedScene).instantiate()
	root.add_child(game)
	if game is Control:
		(game as Control).set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _frames(10)
	# Feste Zufallszahlen, damit die Cover bei jedem Lauf gleich ausfallen.
	var rng = game.get("_rng")
	if rng is RandomNumberGenerator:
		(rng as RandomNumberGenerator).seed = 20261227
	game.call("_start_game")
	# Countdown abwarten.
	var waited := 0
	while int(game.get("_state")) != 2 and waited < 600:
		await process_frame
		waited += 1
	var hud := game.get_node_or_null("HUD")
	if hud != null:
		hud.set("visible", false)
	var center := Vector2.ZERO
	match game_id:
		"fill_flight":
			center = await _play_flight(game)
		"lemon_jump":
			center = await _play_jump(game)
		_:
			center = await _play_catcher(game)
	if center == Vector2.ZERO:
		push_error("capture_minigame_covers: %s – kein guter Moment gefunden" % game_id)
		game.queue_free()
		await _frames(3)
		return false
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var view := root.get_visible_rect().size
	var factor := float(image.get_width()) / view.x
	var crop: Vector2 = CROPS[game_id]
	var origin := (center - crop * 0.5).clamp(Vector2.ZERO, view - crop)
	var cover := image.get_region(Rect2i(Vector2i((origin * factor).round()), Vector2i((crop * factor).round())))
	cover.resize(OUT_SIZE.x, OUT_SIZE.y, Image.INTERPOLATE_LANCZOS)
	var path := OUT_DIR + game_id + ".png"
	cover.save_png(ProjectSettings.globalize_path(path))
	print("capture_minigame_covers: %s" % path)
	game.queue_free()
	await _frames(3)
	return true


## Fill Flight: fliegt ein paar Röhren lang mit Autopilot, dann wird das
## Spiel angehalten und Fill direkt vor die Lücke der nächsten Röhre gesetzt.
func _play_flight(game: Node) -> Vector2:
	var player := game.get("player") as Node2D
	var spawner := game.get("spawner") as Node2D
	spawner.get("_rng").set("seed", 20261227)
	var flapped := 0
	for frame in 1200:
		await process_frame
		if int(game.get("_state")) != 2:
			return Vector2.ZERO
		var next_pipe := _next_pipe(player, spawner)
		var target := 360.0 if next_pipe == null else float(next_pipe.get("gap_center")) + 18.0
		flapped -= 1
		if player.position.y > target and float(player.get("velocity_y")) > 0.0 and flapped <= 0:
			player.call("flap")
			flapped = 8
		if frame > 420 and next_pipe != null and not bool(next_pipe.get("moving")):
			game.set("_state", 0)
			var gap := float(next_pipe.get("gap_center"))
			# Für das Foto eine etwas engere Lücke, damit beide Röhren ins Bild passen.
			next_pipe.set("gap_height", 138.0)
			next_pipe.queue_redraw()
			next_pipe.position.x = player.position.x + 80.0
			player.position.y = gap + 4.0
			var clouds := game.get("clouds") as CanvasItem
			if clouds != null:
				clouds.visible = false
			player.rotation = -0.12
			# Eine Zitrone mitten in der Lücke, wie eine Einladung.
			var lemon := next_pipe.get("lemon") as Sprite2D
			if lemon == null or not is_instance_valid(lemon):
				lemon = Sprite2D.new()
				lemon.texture = FlightObstacleSpawner.LEMON_TEXTURE
				lemon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				lemon.scale = Vector2.ONE * FlightObstacleSpawner.LEMON_SCALE
				next_pipe.add_child(lemon)
			lemon.position = Vector2(FlightObstacleSpawner.PIPE_WIDTH * 0.5, gap - 4.0)
			lemon.rotation = 0.35
			# Funken und Flug-Effekte ausklingen lassen.
			await _frames(70)
			return Vector2(player.position.x + 44.0, gap)
	return Vector2.ZERO


func _next_pipe(player: Node2D, spawner: Node2D) -> Node2D:
	var next_pipe: Node2D = null
	for pipe in spawner.get("_pipes"):
		var node := pipe as Node2D
		if is_instance_valid(node) and node.position.x + 88.0 > player.position.x - 30.0:
			if next_pipe == null or node.position.x < next_pipe.position.x:
				next_pipe = node
	return next_pipe


## Lemon Jump: Fill hüpft über die ersten Plattformen; aufgenommen wird kurz
## vor dem höchsten Punkt eines Sprungs.
func _play_jump(game: Node) -> Vector2:
	var player := game.get("player") as CharacterBody2D
	var last_y := player.global_position.y
	for frame in 600:
		await process_frame
		if int(game.get("_state")) != 2:
			return Vector2.ZERO
		var y := player.global_position.y
		var rising := y < last_y
		last_y = y
		if frame > 240 and rising and player.velocity.y > -60.0:
			return player.get_global_transform_with_canvas().origin + Vector2(0, -10)
	return Vector2.ZERO


## Fill Catcher: Nach ein paar Sekunden Spiel wird angehalten und über Fill
## ein kleiner Regen aus Zitrone, Stern, Münze und Zeituhr verteilt.
func _play_catcher(game: Node) -> Vector2:
	var player := game.get("player") as Control
	var area := game.get("game_area") as Control
	await _frames(300)
	if int(game.get("_state")) != 2:
		return Vector2.ZERO
	game.set("_state", 0)
	var items: Array = game.get("_items")
	for item in items:
		if is_instance_valid(item):
			(item as Node).queue_free()
	items.clear()
	var fill_center := player.position + player.size * 0.5
	var rain := [
		[FallingItem.Kind.LEMON, 24.0, Vector2(4, -112)],
		[FallingItem.Kind.STAR, 26.0, Vector2(-112, -86)],
		[FallingItem.Kind.COIN, 22.0, Vector2(118, -74)],
		[FallingItem.Kind.CLOCK, 26.0, Vector2(84, -132)],
		[FallingItem.Kind.LEMON, 24.0, Vector2(-62, -134)],
	]
	for entry in rain:
		var item := FallingItem.new()
		item.setup(entry[0], entry[1])
		area.add_child(item)
		item.position = fill_center + (entry[2] as Vector2) - item.size * 0.5
		item.rotation = randf_range(-0.4, 0.4)
		item.fall_speed = 0.0
	await _frames(6)
	return area.global_position + fill_center + Vector2(0, -60)


func _frames(count: int) -> void:
	for index in count:
		await process_frame
