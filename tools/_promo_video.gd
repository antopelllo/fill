## Internes Dev-Werkzeug: nimmt das Vorstellungsvideo für den Play Store auf
## (ca. 44 s, 1920×1080, 30 fps). Gezeigt werden nur echte App-Bildschirme;
## Texteinblendungen, Tipp-Kreise und Seitenwischer legt dieses Skript darüber.
## Musik: assets/audio/music/minigame_jump_loop.ogg (MIT, 126 BPM) – die
## Schnitte liegen auf Taktgrenzen.
##
## Aufnahme und MP4 (H.264/AAC) in einem Schritt, Fenster nötig:
##   GODOT_BIN=… FFMPEG=… tools/make_promo_video.sh
## Das Skript setzt die Fenstergröße 1920×1080 über eine temporäre
## override.cfg und nutzt ein leeres Spielstand-Verzeichnis.
extends SceneTree

const FPS := 30
## Ein Takt bei 126 BPM im 4/4-Takt.
const BAR := 240.0 / 126.0
const MUSIC := "res://assets/audio/music/minigame_jump_loop.ogg"
const FONT_DISPLAY := "res://assets/fonts/NotoSans-Bold.ttf"
const FONT_BOLD := "res://assets/fonts/NotoSans-Bold.ttf"
const FILL_CHEER := "res://assets/mascot/hd/fill_cheer.png"
const FILL_WAVE := "res://assets/mascot/hd/fill_wave.png"

const PAPER := Color("#FDF8E8")
const GRID := Color("#D6DEDE")
const MARGIN := Color("#E89696")
const INK := Color("#342C24")
const PRINT := Color("#70604E")
const STAMP_RED := Color("#C24E4E")
const YELLOW := Color("#FFD94A")

const TASK_MATH := {
	"type": "numpad",
	"prompt": "Wie viel ist 7 + 5?",
	"answer": "12",
	"section_id": "promo_math",
	"section_title": "Plus und Minus",
}

const STICKER_IDS := [
	"set_math_k0", "set_deutsch_k0", "set_sach_k0", "set_code_k0",
	"set_medien_k0", "grade_k0", "set_math_k1", "set_deutsch_k1",
	"set_english_k1", "set_sach_k1", "set_code_k1", "set_medien_k1", "grade_k1",
]


## Karopapier wie im Heft.
class GridPaper extends Control:
	var margin_line := true

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), PAPER)
		var step := 24.0
		var x := 0.0
		while x < size.x:
			draw_line(Vector2(x, 0), Vector2(x, size.y), GRID, 1.0)
			x += step
		var y := 0.0
		while y < size.y:
			draw_line(Vector2(0, y), Vector2(size.x, y), GRID, 1.0)
			y += step
		if margin_line:
			draw_line(Vector2(44, 0), Vector2(44, size.y), MARGIN, 2.0)


## Papierbogen, der beim Szenenwechsel durchs Bild wischt.
class Wipe extends Control:
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var edge := 120.0
		var body := PackedVector2Array([
			Vector2(edge, 0), Vector2(size.x, 0), Vector2(size.x - edge, size.y), Vector2(0, size.y)
		])
		draw_colored_polygon(body, PAPER)
		var step := 24.0
		var y := 0.0
		while y < size.y:
			var t := y / size.y
			draw_line(Vector2(edge * (1.0 - t), y), Vector2(size.x - edge * t, y), GRID, 1.0)
			y += step
		# Gelber Klebestreifen an der Vorderkante.
		var band := PackedVector2Array([
			Vector2(edge - 6, 0), Vector2(edge + 30, 0), Vector2(30, size.y), Vector2(-6, size.y)
		])
		draw_colored_polygon(band, Color(YELLOW, 0.95))


## Tipp-Kreis: zeigt, wo „getippt“ wird.
class Ripple extends Control:
	var t := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		t += delta / 0.55
		if t >= 1.0:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var e := 1.0 - pow(1.0 - t, 3.0)
		draw_circle(Vector2.ZERO, 16.0, Color(1, 1, 1, 0.85 * (1.0 - t)))
		draw_circle(Vector2.ZERO, 16.0, Color(INK, 0.75 * (1.0 - t)), false, 3.0)
		draw_arc(Vector2.ZERO, 18.0 + 44.0 * e, 0.0, TAU, 48, Color(YELLOW, 1.0 - t), 6.0)


class Director extends Node:
	var stage: Control
	var cards: CanvasLayer
	var fx: CanvasLayer
	var caption_layer: CanvasLayer
	var wipe: Wipe
	var caption: PanelContainer
	var caption_label: Label
	var music: AudioStreamPlayer
	var save: Node
	var display_font: Font
	var bold_font: Font
	var _frame := 0
	var _zoom_tween: Tween

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		display_font = load(FONT_DISPLAY)
		bold_font = load(FONT_BOLD)
		save = get_node("/root/SaveManager")
		_prepare_save()
		_build_layers()
		_run.call_deferred()

	# --- Zeit in Bildern (unabhängig von time_scale und Rechenzeit) ---

	func _wait(seconds: float) -> void:
		var frames := maxi(1, roundi(seconds * FPS))
		for _i in frames:
			await get_tree().process_frame
			_frame += 1

	## Wartet bis zur angegebenen Videozeit (Sekunden seit Start).
	func _until(seconds: float) -> void:
		var target := roundi(seconds * FPS)
		while _frame < target:
			await get_tree().process_frame
			_frame += 1

	# --- Aufbau ---

	func _prepare_save() -> void:
		save.reset_data()
		save.complete_profile_setup("Lena", "girl", 2)
		save.set_code_tutorials_enabled(false)
		save.set_selected_grade(2)
		save.set_root("coins", 67, true)
		save.set_minigames_enabled(true)
		save.set_tts_autoplay(false)
		save.set_tts_enabled(false)
		# Die App-Musik schweigt; das Video hat seine eigene Musikspur.
		save.set_music_volume(0.0)
		var music_manager := get_node_or_null("/root/MusicManager")
		if music_manager != null:
			music_manager.call("set_volume", 0.0)
		save.submit_highscore("fill_flight", 18)
		save.submit_highscore("lemon_jump", 632)
		save.submit_highscore("fill_catcher", 234)
		for _i in 6:
			save.record_daily_answer(true)
		save.record_daily_answer(false)
		var rewards := get_node_or_null("/root/RewardManager")
		var stickers := {}
		var now := int(Time.get_unix_time_from_system())
		var unseen_left := 2
		for sticker_id in STICKER_IDS:
			var entry: Dictionary = rewards.call("get_catalog_entry", sticker_id) if rewards != null else {}
			if entry.is_empty():
				continue
			var data := entry.duplicate(true)
			data["date"] = now
			data["seen"] = unseen_left <= 0
			unseen_left -= 1
			stickers[sticker_id] = data
		save.set_root("stickers", stickers, true)
		_prepare_parent_data()
		save.save_data()

	func _prepare_parent_data() -> void:
		save.set_root("completed_sections", 16, true)
		save.set_root("section_progress", {
			"fill_math": {"2": 4}, "fill_deutsch": {"2": 2}, "fill_english": {"2": 1},
			"fill_sachunterricht": {"2": 3}, "fill_code": {"2": 2}, "fill_medienkompetenz": {"2": 1},
		}, true)
		var history := {}
		var samples := [[8, 6, 2, 540], [12, 9, 3, 720], [4, 2, 1, 210], [15, 13, 3, 840], [6, 4, 2, 360], [10, 8, 2, 600], [12, 9, 3, 720]]
		var now := int(Time.get_unix_time_from_system())
		for offset in range(7):
			var date_key := Time.get_date_string_from_unix_time(now - (6 - offset) * 86400)
			var sample: Array = samples[offset]
			history[date_key] = {"date": date_key, "questions": int(sample[0]), "correct": int(sample[1]), "sections": int(sample[2]), "time_seconds": int(sample[3])}
		save.set_root("daily_history", history, true)
		var grade_analytics := {
			"fill_math": {"2": {"total_questions": 30, "correct_answers": 25, "total_time_seconds": 1500, "sections_completed": 4, "sections_attempted": 5}},
			"fill_deutsch": {"2": {"total_questions": 18, "correct_answers": 11, "total_time_seconds": 900, "sections_completed": 2, "sections_attempted": 3}},
			"fill_english": {"2": {"total_questions": 10, "correct_answers": 5, "total_time_seconds": 420, "sections_completed": 1, "sections_attempted": 2}},
			"fill_sachunterricht": {"2": {"total_questions": 22, "correct_answers": 18, "total_time_seconds": 1100, "sections_completed": 3, "sections_attempted": 4}},
			"fill_code": {"2": {"total_questions": 14, "correct_answers": 8, "total_time_seconds": 700, "sections_completed": 2, "sections_attempted": 3}},
			"fill_medienkompetenz": {"2": {"total_questions": 9, "correct_answers": 6, "total_time_seconds": 500, "sections_completed": 1, "sections_attempted": 2}},
		}
		save.set_root("grade_analytics", grade_analytics, true)
		var subject_analytics := {}
		for subject_id in grade_analytics.keys():
			subject_analytics[subject_id] = grade_analytics[subject_id]["2"]
		save.set_root("subject_analytics", subject_analytics, true)

	func _build_layers() -> void:
		var root := get_tree().root
		stage = Control.new()
		stage.name = "Stage"
		stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child.call_deferred(stage)
		cards = CanvasLayer.new()
		cards.layer = 40
		root.add_child.call_deferred(cards)
		fx = CanvasLayer.new()
		fx.layer = 45
		root.add_child.call_deferred(fx)
		caption_layer = CanvasLayer.new()
		caption_layer.layer = 60
		root.add_child.call_deferred(caption_layer)
		var wipe_layer := CanvasLayer.new()
		wipe_layer.layer = 80
		root.add_child.call_deferred(wipe_layer)
		wipe = Wipe.new()
		wipe.size = Vector2(1560, 760)
		wipe.position = Vector2(1400, -20)
		wipe_layer.add_child(wipe)

		caption = PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = YELLOW
		style.set_corner_radius_all(12)
		style.content_margin_left = 30
		style.content_margin_right = 30
		style.content_margin_top = 10
		style.content_margin_bottom = 14
		style.shadow_color = Color(0.2, 0.14, 0.05, 0.28)
		style.shadow_size = 10
		style.shadow_offset = Vector2(4, 7)
		style.border_color = Color(INK, 0.85)
		style.set_border_width_all(3)
		caption.add_theme_stylebox_override("panel", style)
		caption_label = Label.new()
		caption_label.add_theme_font_override("font", display_font)
		caption_label.add_theme_font_size_override("font_size", 46)
		caption_label.add_theme_color_override("font_color", INK)
		caption.add_child(caption_label)
		caption.modulate.a = 0.0
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caption_layer.add_child(caption)

		music = AudioStreamPlayer.new()
		music.stream = load(MUSIC)
		music.volume_db = -2.0
		add_child(music)

	# --- Bausteine ---

	func _show_scene(node: Node) -> void:
		for child in stage.get_children():
			child.queue_free()
		stage.scale = Vector2.ONE
		stage.add_child(node)

	## Langsamer Zoom (Ken-Burns) auf die App, damit das Bild lebt.
	func _drift(seconds: float, amount: float = 0.035) -> void:
		if _zoom_tween != null and _zoom_tween.is_valid():
			_zoom_tween.kill()
		stage.pivot_offset = Vector2(640, 360)
		stage.scale = Vector2.ONE
		_zoom_tween = create_tween()
		_zoom_tween.tween_property(stage, "scale", Vector2.ONE * (1.0 + amount), seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	func _wipe_cover() -> void:
		wipe.position = Vector2(1400, -20)
		var tween := create_tween()
		tween.tween_property(wipe, "position:x", -140.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		await _wait(0.27)

	func _wipe_reveal() -> void:
		var tween := create_tween()
		tween.tween_property(wipe, "position:x", -1720.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	func _say(text: String, top := false) -> void:
		if caption.modulate.a > 0.01:
			await _unsay()
		caption_label.text = text
		caption.reset_size()
		await get_tree().process_frame
		_frame += 1
		var w := caption.get_combined_minimum_size().x
		var target := Vector2((1280.0 - w) * 0.5, 44.0 if top else 596.0)
		caption.pivot_offset = caption.get_combined_minimum_size() * 0.5
		caption.position = target + Vector2(0, -60 if top else 90)
		caption.rotation = deg_to_rad(-2.0)
		caption.scale = Vector2(0.85, 0.85)
		var tween := create_tween().set_parallel(true)
		tween.tween_property(caption, "position", target, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(caption, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(caption, "modulate:a", 1.0, 0.18)

	func _unsay() -> void:
		if caption.modulate.a <= 0.01:
			return
		var tween := create_tween()
		tween.tween_property(caption, "modulate:a", 0.0, 0.16)
		await _wait(0.17)

	func _ripple(screen_pos: Vector2) -> void:
		var ripple := Ripple.new()
		ripple.position = screen_pos
		fx.add_child(ripple)

	func _label(text: String, font: Font, size_px: int, color: Color) -> Label:
		var label := Label.new()
		label.text = text
		label.add_theme_font_override("font", font)
		label.add_theme_font_size_override("font_size", size_px)
		label.add_theme_color_override("font_color", color)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		return label

	func _pop_in(node: CanvasItem, seconds: float = 0.45, from_scale: float = 0.2) -> void:
		node.scale = Vector2.ONE * from_scale
		node.modulate.a = 0.0
		var tween := create_tween().set_parallel(true)
		tween.tween_property(node, "scale", Vector2.ONE, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(node, "modulate:a", 1.0, seconds * 0.4)

	func _mascot(path: String, height: float) -> TextureRect:
		var rect := TextureRect.new()
		rect.texture = load(path)
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.size = Vector2(height, height)
		rect.pivot_offset = Vector2(height * 0.5, height)
		return rect

	## Zentrierter Block auf Karopapier (Titel- und Abspannkarte).
	func _card_logo(card: Control, y: float, size_px: int) -> Control:
		var logo := Control.new()
		card.add_child(logo)
		var label := _label("Fill", display_font, size_px, INK)
		var text_size := display_font.get_string_size("Fill", HORIZONTAL_ALIGNMENT_LEFT, -1, size_px)
		var w := text_size.x
		var h := display_font.get_height(size_px)
		label.size = Vector2(w, h)
		var mark := ColorRect.new()
		mark.color = Color(YELLOW, 0.9)
		mark.size = Vector2(w + 60, h * 0.55)
		mark.position = Vector2(-30, h * 0.38)
		mark.rotation = deg_to_rad(-2.0)
		logo.add_child(mark)
		logo.add_child(label)
		logo.position = Vector2(640 - w * 0.5, y)
		logo.pivot_offset = Vector2(w * 0.5, h * 0.5)
		return logo

	# --- Ablauf ---

	func _run() -> void:
		await get_tree().process_frame
		music.play()
		await _intro()                 # 0 … 2 Takte
		await _home()                  # 2 … 4
		await _wimmel()                # 4 … 9
		await _math()                  # 9 … 11
		await _code()                  # 11 … 13
		await _flight()                # 13 … 16
		await _stickers()              # 16 … 18
		await _parents()               # 18 … 20
		await _outro()                 # 20 … 23
		get_tree().quit()

	func _intro() -> void:
		var card := GridPaper.new()
		card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cards.add_child(card)
		var fill := _mascot(FILL_CHEER, 300)
		fill.position = Vector2(640 - 150, 330)
		card.add_child(fill)
		var logo := _card_logo(card, 70, 150)
		var sub := _label("Lernen wie im eigenen Heft", display_font, 50, STAMP_RED)
		sub.size = Vector2(1280, 70)
		sub.position = Vector2(0, 262)
		card.add_child(sub)
		logo.modulate.a = 0.0
		sub.modulate.a = 0.0
		fill.modulate.a = 0.0
		await _wait(0.15)
		_pop_in(logo, 0.5)
		await _wait(0.45)
		_pop_in(fill, 0.55, 0.3)
		await _wait(0.35)
		var tween := create_tween()
		tween.tween_property(sub, "modulate:a", 1.0, 0.3)
		# Fill hüpft im Takt.
		var hop := create_tween().set_loops(3)
		hop.tween_property(fill, "position:y", 310.0, BAR / 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		hop.tween_property(fill, "position:y", 330.0, BAR / 4.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		await _until(BAR * 2.0 - 0.27)
		await _wipe_cover()
		card.queue_free()

	func _home() -> void:
		var scene: Node = load("res://main.tscn").instantiate()
		_show_scene(scene)
		await _wait(0.1)
		var home := scene.get_node_or_null("HomeView")
		if home != null and home.has_method("_pause_attention"):
			home.call("_pause_attention")
		_wipe_reveal()
		_drift(BAR * 2.0)
		await _wait(0.25)
		_say("Vorschule bis Klasse 4")
		await _until(BAR * 4.0 - 0.6)
		await _unsay()
		await _until(BAR * 4.0 - 0.27)
		await _wipe_cover()

	func _wimmel() -> void:
		var start := BAR * 4.0
		var game: Node = load("res://src/minigames/wimmel/WimmelGame.tscn").instantiate()
		_show_scene(game)
		await get_tree().process_frame
		_frame += 1
		game.call("setup", WimmelCatalog.get_scene("zitronengarten"), true, 0, false, false)
		await _wait(0.05)
		game.call("_on_intro_start")
		await _wait(0.05)
		_wipe_reveal()
		await _wait(0.25)
		_say("Suchen und finden …", true)
		var canvas: Control = game.get("_canvas")
		var plan := [["lemon_tree", 0.9, 1.9], ["sunflower", 3.0, 0.55], ["flower_pot", 3.9, 0.45], ["stump", 4.7, 0.45]]
		for step in plan:
			await _until(start + float(step[1]))
			var pos := _item_screen_pos(canvas, str(step[0]))
			_ripple(pos)
			await _wait(0.12)
			game.call("_on_item_tapped", str(step[0]))
			await _wait(float(step[2]))
			game.call("_on_fact_continue")
		# „Geschafft!“ mit Sternen, dann wird das ganze Bild bunt.
		await _until(start + 6.6)
		var result: Control = game.get("_result_overlay")
		if result != null:
			var fade := create_tween()
			fade.tween_property(result, "modulate:a", 0.0, 0.2)
		await _wait(0.2)
		if result != null:
			result.visible = false
		canvas.call("reveal_all", true)
		_say("… und alles wird bunt!", true)
		var zoom := create_tween()
		stage.pivot_offset = Vector2(640, 340)
		zoom.tween_property(stage, "scale", Vector2.ONE * 1.06, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await _until(BAR * 9.0 - 0.45)
		await _unsay()
		await _until(BAR * 9.0 - 0.27)
		await _wipe_cover()

	func _item_screen_pos(canvas: Control, item_id: String) -> Vector2:
		for item in (canvas.get("items") as Array):
			if str((item as Dictionary).get("id", "")) != item_id:
				continue
			var rect: Array = ((item as Dictionary).get("hitbox", {}) as Dictionary).get("rect", [])
			var image_size: Vector2 = canvas.get("image_size")
			var center := Vector2(float(rect[0]) + float(rect[2]) * 0.5, float(rect[1]) + float(rect[3]) * 0.5) * image_size
			var local: Vector2 = canvas.get("offset") + center * float(canvas.get("scale_value"))
			return canvas.get_global_transform_with_canvas() * local
		return Vector2(640, 360)

	func _math() -> void:
		var start := BAR * 9.0
		var shell: Node = load("res://src/core_ui/LessonShell.tscn").instantiate()
		_show_scene(shell)
		shell.call("setup", get_node("/root/SubjectRegistry").call("get_subject", "fill_math"))
		shell.call("set_task", TASK_MATH, 2, 10)
		await _wait(0.05)
		_wipe_reveal()
		_drift(BAR * 2.0, 0.03)
		await _wait(0.25)
		_say("Mathe, Deutsch, Englisch …")
		var pad: Variant = shell.get("_numpad")
		await _until(start + 1.0)
		if pad != null:
			pad.call("_append_digit", "1")
		await _until(start + 1.4)
		if pad != null:
			pad.call("_append_digit", "2")
		await _until(start + 1.9)
		shell.call("show_feedback", true)
		await _until(BAR * 11.0 - 0.6)
		await _unsay()
		await _until(BAR * 11.0 - 0.27)
		await _wipe_cover()

	func _code() -> void:
		var start := BAR * 11.0
		var runner: Node = load("res://src/subjects/fill_code/CodeRunner.tscn").instantiate()
		_show_scene(runner)
		await _wait(0.05)
		var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
		seed(2026)
		var tasks: Array[Dictionary] = []
		for task in loader.load_tasks(2, 6):
			tasks.append(task)
		var chosen := 0
		for index in tasks.size():
			var solution: Array = tasks[index].get("solution", [])
			var blocks := 0
			var wide_block := false
			for command in solution:
				if str((command as Dictionary).get("kind", "")) == "repeat":
					blocks += 1
					wide_block = wide_block or ((command as Dictionary).get("body", []) as Array).size() >= 2
			if blocks == 1 and wide_block and int(tasks[index].get("par", 0)) >= 3:
				chosen = index
				break
		runner.set("_tasks", tasks)
		runner.set("_session_active", true)
		runner.call("_load_task", chosen)
		await _wait(0.05)
		var bar: Node = runner.get("program_bar")
		bar.call("set_program", tasks[chosen].get("solution", []))
		_wipe_reveal()
		_drift(BAR * 2.0, 0.03)
		await _wait(0.25)
		_say("… Sachkunde, Medien und Code")
		await _until(start + 0.7)
		runner.call("_on_run_pressed")
		await _until(BAR * 13.0 - 0.6)
		await _unsay()
		await _until(BAR * 13.0 - 0.27)
		await _wipe_cover()

	func _flight() -> void:
		var scene: Node = load("res://src/minigames/fill_flight/FillFlight.tscn").instantiate()
		_show_scene(scene)
		await _wait(0.05)
		scene.call("_start_game")
		_wipe_reveal()
		# Countdown im Zeitraffer, dann fliegt Fill per Autopilot.
		Engine.time_scale = 3.0
		var hint_hidden := false
		var end := BAR * 16.0 - 0.45
		var said := false
		var pipes_moved := false
		while _frame < roundi(end * FPS):
			await get_tree().process_frame
			_frame += 1
			var state := int(scene.get("_state"))
			if Engine.time_scale != 1.0 and state == 2:
				Engine.time_scale = 1.0
			# Im Video soll Fill gleich durch Röhren fliegen: die ersten
			# Röhren rücken nach dem Countdown näher heran (Abstände bleiben).
			if state == 2 and not pipes_moved:
				pipes_moved = _pull_pipes_closer(scene)
			if get_tree().paused:
				scene.call("_resume_game")
			if not said and _frame > roundi((BAR * 13.0 + 0.3) * FPS):
				said = true
				_say("Mini-Spiele als Belohnung", true)
			if not hint_hidden:
				var hint := scene.find_child("TouchHint", true, false)
				if hint != null:
					(hint as CanvasItem).visible = false
					hint_hidden = true
			_autopilot(scene)
		Engine.time_scale = 1.0
		await _unsay()
		await _until(BAR * 16.0 - 0.27)
		await _wipe_cover()

	func _pull_pipes_closer(scene: Node) -> bool:
		var player: Node2D = scene.get("player")
		var spawner: Node = scene.get("spawner")
		var first_x := INF
		var pipes: Array[Node2D] = []
		for child in spawner.get_children():
			if child is Node2D and child.get("gap_center") != null:
				pipes.append(child as Node2D)
				first_x = minf(first_x, (child as Node2D).position.x)
		if pipes.is_empty():
			return false
		var shift := first_x - (player.position.x + 380.0)
		if shift > 0.0:
			for pipe in pipes:
				pipe.position.x -= shift
		return true

	func _autopilot(scene: Node) -> void:
		var player: Node2D = scene.get("player")
		var spawner: Node = scene.get("spawner")
		if player == null or spawner == null:
			return
		var target_y := 380.0
		var best_x := INF
		for child in spawner.get_children():
			if not (child is Node2D) or child.get("gap_center") == null:
				continue
			var pipe := child as Node2D
			var right := pipe.global_position.x + 120.0
			if right < player.global_position.x - 10.0:
				continue
			if pipe.global_position.x < best_x:
				best_x = pipe.global_position.x
				target_y = pipe.global_position.y + float(pipe.get("gap_center")) + 28.0
		if player.global_position.y > target_y and float(player.get("velocity_y")) > -60.0:
			player.call("flap")

	func _stickers() -> void:
		var scene: Node = load("res://main.tscn").instantiate()
		_show_scene(scene)
		await _wait(0.05)
		var home := scene.get_node_or_null("HomeView")
		if home != null:
			if home.has_method("_pause_attention"):
				home.call("_pause_attention")
			home.call("_on_sticker_pressed")
		await _wait(0.05)
		_wipe_reveal()
		_drift(BAR * 2.0, 0.03)
		await _wait(0.25)
		_say("Sticker sammeln")
		await _until(BAR * 18.0 - 0.6)
		await _unsay()
		await _until(BAR * 18.0 - 0.27)
		await _wipe_cover()

	func _parents() -> void:
		var start := BAR * 18.0
		var scene: Node = load("res://src/parent_zone/ParentDashboard.tscn").instantiate()
		_show_scene(scene)
		await _wait(0.1)
		_wipe_reveal()
		_drift(BAR * 2.0, 0.025)
		await _wait(0.25)
		_say("Lernbericht für Eltern")
		await _until(start + 1.5)
		var report: Node = scene.get_node_or_null("RootMargin/VBox/Pages/Report")
		if report != null:
			report.call("set_details_expanded", true)
			await _wait(0.05)
			var scroll := report.get_node_or_null("ReportScroll") as ScrollContainer
			var content := report.get("_content") as Control
			if scroll != null and content != null:
				for node in content.find_children("*", "Label", true, false):
					var label := node as Label
					if label.is_visible_in_tree() and label.text.contains("Alle Klassen im Überblick"):
						var target := maxi(0, int(label.global_position.y - content.global_position.y) - 60)
						var tween := create_tween()
						tween.tween_property(scroll, "scroll_vertical", target, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
						break
		await _until(BAR * 20.0 - 0.6)
		await _unsay()
		await _until(BAR * 20.0 - 0.27)
		await _wipe_cover()

	func _outro() -> void:
		var start := BAR * 20.0
		for child in stage.get_children():
			child.queue_free()
		var card := GridPaper.new()
		card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cards.add_child(card)
		var logo := _card_logo(card, 60, 140)
		var line1 := _label("Lernen · Suchen · Spielen", display_font, 46, INK)
		line1.size = Vector2(1280, 64)
		line1.position = Vector2(0, 250)
		card.add_child(line1)
		var line2 := _label("werbefrei · offline · ohne Tracking", bold_font, 30, PRINT)
		line2.size = Vector2(1280, 44)
		line2.position = Vector2(0, 322)
		card.add_child(line2)
		var stamp := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1, 0)
		style.border_color = STAMP_RED
		style.set_border_width_all(5)
		style.set_corner_radius_all(10)
		style.content_margin_left = 24
		style.content_margin_right = 24
		style.content_margin_top = 6
		style.content_margin_bottom = 10
		stamp.add_theme_stylebox_override("panel", style)
		stamp.add_child(_label("Open Source", display_font, 44, STAMP_RED))
		card.add_child(stamp)
		var fill := _mascot(FILL_WAVE, 280)
		fill.position = Vector2(930, 430)
		card.add_child(fill)
		var fill2 := _mascot(FILL_CHEER, 250)
		fill2.position = Vector2(110, 460)
		card.add_child(fill2)
		for node in [logo, line1, line2, stamp, fill, fill2]:
			(node as CanvasItem).modulate.a = 0.0
		await _wait(0.03)
		var stamp_size := stamp.get_combined_minimum_size()
		stamp.position = Vector2(640 - stamp_size.x * 0.5, 410)
		stamp.pivot_offset = stamp_size * 0.5
		_wipe_reveal()
		await _wait(0.2)
		_pop_in(logo, 0.5)
		_pop_in(fill, 0.55, 0.3)
		_pop_in(fill2, 0.55, 0.3)
		await _until(start + 0.75)
		var t1 := create_tween()
		t1.tween_property(line1, "modulate:a", 1.0, 0.3)
		await _until(start + 1.2)
		var t2 := create_tween()
		t2.tween_property(line2, "modulate:a", 1.0, 0.3)
		await _until(start + BAR)
		# Stempel knallt auf die Seite.
		stamp.rotation = deg_to_rad(-6.0)
		stamp.scale = Vector2.ONE * 1.8
		var slam := create_tween().set_parallel(true)
		slam.tween_property(stamp, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		slam.tween_property(stamp, "modulate:a", 1.0, 0.08)
		var sfx := get_node_or_null("/root/SFXManager")
		if sfx != null:
			sfx.call("play_success")
		var wave := create_tween().set_loops(2)
		wave.tween_property(fill, "rotation", deg_to_rad(-6.0), BAR / 4.0).set_trans(Tween.TRANS_SINE)
		wave.tween_property(fill, "rotation", deg_to_rad(4.0), BAR / 4.0).set_trans(Tween.TRANS_SINE)
		await _until(BAR * 23.0)
		await _wait(0.5)


func _initialize() -> void:
	root.add_child(Director.new())
