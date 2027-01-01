## Internes Dev-Werkzeug: nimmt alle Produkt-/Store-Screenshots der App auf.
##
## Immer mit leerem Spielstand-Verzeichnis aufrufen, damit echte Spielstände
## unangetastet bleiben:
##
##   FILL_SAVE_DIR=/tmp/fill-shot FILL_SHOT_MODE=home \
##     FILL_SHOT_PATH=/tmp/01-hauptmenue.png DISPLAY=:0 \
##     godot --path . --script res://tools/_shot_product.gd
##
## Modi:
##   home, math, deutsch, english, audio, sach, puzzle_snowman,
##   puzzle_organs, code, wimmel_world, wimmel_game, minigames,
##   minigame_flight, minigame_lemon, minigame_catcher, fuehrerschein,
##   certificate, avatar, stickers, parent_report, parent_plan,
##   parent_heatmap, parent_weak
extends SceneTree

const TASK_MATH := {
	"type": "numpad",
	"prompt": "Wie viel ist 7 + 5?",
	"answer": "12",
	"section_id": "shot_math",
	"section_title": "Plus und Minus",
}

const TASK_AUDIO := {
	"type": "audio",
	"prompt": "Hör zu: Welches Tier macht dieses Geräusch?",
	"animal": "kuh",
	"choice_language": "de",
	"answer": "Kuh",
	"choices": [
		{"value": "Kuh", "label": "Kuh", "image": "res://assets/ui/animals/kuh.png"},
		{"value": "Schaf", "label": "Schaf", "image": "res://assets/ui/animals/schaf.png"},
		{"value": "Schwein", "label": "Schwein", "image": "res://assets/ui/animals/schwein.png"},
		{"value": "Pferd", "label": "Pferd", "image": "res://assets/ui/animals/pferd.png"},
	],
	"section_id": "shot_audio",
	"section_title": "Tiere & Pflanzen",
}

const STICKER_IDS := [
	"set_math_k0",
	"set_deutsch_k0",
	"set_sach_k0",
	"set_code_k0",
	"set_medien_k0",
	"grade_k0",
	"set_math_k1",
	"set_deutsch_k1",
	"set_english_k1",
	"set_sach_k1",
	"set_code_k1",
	"set_medien_k1",
	"grade_k1",
]


class Shooter extends Node:
	func _ready() -> void:
		await get_tree().process_frame
		var mode := OS.get_environment("FILL_SHOT_MODE")
		if mode.is_empty():
			mode = "home"
		var size_text := OS.get_environment("FILL_SHOT_SIZE")
		if size_text.is_empty():
			size_text = "1280x720"
		var size_parts := size_text.split("x")
		var vp := SubViewport.new()
		vp.size = Vector2i(int(size_parts[0]), int(size_parts[1]))
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.disable_3d = true
		get_tree().root.add_child(vp)

		var save := get_node_or_null("/root/SaveManager")
		if save == null:
			printerr("_shot_product: SaveManager fehlt")
			get_tree().quit(1)
			return

		match mode:
			"home":
				_prepare_save(save, 2, true)
				await _shot_home(vp, 50)
			"math":
				_prepare_save(save, 2, false)
				await _shot_lesson(vp, "fill_math", TASK_MATH, true)
			"deutsch":
				_prepare_save(save, 1, false)
				var task := _lesson_task("res://data/lessons/deutsch_k1.json", "Bild und Wort", "choice")
				await _shot_lesson(vp, "fill_deutsch", task, false)
			"english":
				_prepare_save(save, 2, false)
				var task := _lesson_task("res://data/lessons/english_k2.json", "Clothes", "drag")
				await _shot_lesson(vp, "fill_english", task, false)
			"audio":
				_prepare_save(save, 0, false)
				await _shot_lesson(vp, "fill_sachunterricht", TASK_AUDIO, false)
			"sach":
				_prepare_save(save, 1, false)
				var task := _lesson_task("res://data/lessons/sachunterricht_k1.json", "Wetter", "choice")
				await _shot_lesson(vp, "fill_sachunterricht", task, false)
			"puzzle_snowman":
				_prepare_save(save, 0, false)
				var task := _lesson_task("res://data/lessons/sachunterricht_k0.json", "Schneemann bauen", "place_parts")
				await _shot_lesson(vp, "fill_sachunterricht", task, false)
			"puzzle_organs":
				_prepare_save(save, 2, false)
				var task := _lesson_task("res://data/lessons/sachunterricht_k2.json", "Organe an die richtige Stelle", "place_parts")
				await _shot_lesson(vp, "fill_sachunterricht", task, false)
			"code":
				_prepare_save(save, 2, false)
				await _shot_code(vp)
			"wimmel_world":
				_prepare_save(save, 2, false)
				await _shot_wimmel_world(vp)
			"wimmel_game":
				_prepare_save(save, 2, false)
				await _shot_wimmel_game(vp)
			"minigames":
				_prepare_save(save, 2, false)
				_seed_highscores(save)
				await _shot_scene(vp, "res://src/core_ui/MinigameHubScreen.tscn")
			"minigame_flight":
				_prepare_save(save, 2, false)
				await _shot_minigame(vp, "res://src/minigames/fill_flight/FillFlight.tscn")
			"minigame_lemon":
				_prepare_save(save, 2, false)
				await _shot_minigame(vp, "res://src/minigames/lemon_jump/LemonJump.tscn")
			"minigame_catcher":
				_prepare_save(save, 2, false)
				await _shot_minigame(vp, "res://src/minigames/fill_catcher/FillCatcher.tscn")
			"fuehrerschein":
				_prepare_save(save, 2, false)
				await _shot_fuehrerschein(vp, save, mode)
			"certificate":
				_prepare_save(save, 2, false)
				await _shot_fuehrerschein(vp, save, mode)
			"avatar":
				_prepare_save(save, 2, false)
				await _shot_home_overlay(vp, "avatar")
			"stickers":
				_prepare_save(save, 2, true)
				await _shot_home_overlay(vp, "stickers")
			"parent_report", "parent_plan", "parent_heatmap", "parent_weak":
				_prepare_save(save, 2, false)
				await _shot_parent(vp, save, mode)
			_:
				_prepare_save(save, 2, false)
				await _shot_home(vp, 40)

		await RenderingServer.frame_post_draw
		var image := vp.get_texture().get_image()
		var path := OS.get_environment("FILL_SHOT_PATH")
		if path.is_empty():
			path = "/tmp/opencode/fill-product-%s.png" % mode
		var err := image.save_png(path)
		print("screenshot ", path, " err=", err, " size=", image.get_size(), " mode=", mode)
		get_tree().quit()


	func _prepare_save(save: Node, grade: int, with_stickers: bool) -> void:
		save.reset_data()
		save.complete_profile_setup("Lena", "girl", grade)
		save.set_code_tutorials_enabled(false)
		save.set_selected_grade(grade)
		save.set_root("coins", 67, true)
		save.set_minigames_enabled(true)
		save.set_tts_autoplay(false)
		for _i in 5:
			save.record_daily_answer(true)
		save.record_daily_answer(false)
		if with_stickers:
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
		save.save_data()


	func _seed_highscores(save: Node) -> void:
		save.submit_highscore("fill_flight", 18)
		save.submit_highscore("lemon_jump", 632)
		save.submit_highscore("fill_catcher", 234)


	func _lesson_task(path: String, section_title: String, type_id: String) -> Dictionary:
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not (parsed is Dictionary):
			return {}
		for raw_section in ((parsed as Dictionary).get("sections", []) as Array):
			if not (raw_section is Dictionary):
				continue
			var section := raw_section as Dictionary
			if str(section.get("title", "")) != section_title:
				continue
			for raw_task in (section.get("tasks", []) as Array):
				if not (raw_task is Dictionary):
					continue
				var task := raw_task as Dictionary
				if str(task.get("type", "")) != type_id:
					continue
				var full := task.duplicate(true)
				full["section_id"] = str(section.get("id", ""))
				full["section_title"] = str(section.get("title", ""))
				return full
		return {}


	func _shot_home(vp: SubViewport, frames: int) -> void:
		var scene: Node = load("res://main.tscn").instantiate()
		vp.add_child(scene)
		for _i in 30:
			await get_tree().process_frame
		var home := scene.get_node_or_null("HomeView")
		if home != null and home.has_method("_pause_attention"):
			home.call("_pause_attention")
		var timer: Variant = home.get("_attention_timer") if home != null else null
		if timer is Timer:
			(timer as Timer).stop()
		for _i in frames:
			await get_tree().process_frame


	func _shot_lesson(vp: SubViewport, subject_id: String, task: Dictionary, fill_answer: bool) -> void:
		var shell: Node = load("res://src/core_ui/LessonShell.tscn").instantiate()
		vp.add_child(shell)
		var registry := get_node_or_null("/root/SubjectRegistry")
		shell.call("setup", registry.get_subject(subject_id))
		shell.call("set_task", task, 0, 10)
		for _i in 6:
			await get_tree().process_frame
		if fill_answer:
			var pad: Variant = shell.get("_numpad")
			if pad != null:
				pad.call("_append_digit", "1")
				pad.call("_append_digit", "2")
		for _i in 30:
			await get_tree().process_frame


	func _shot_code(vp: SubViewport) -> void:
		var runner: Node = load("res://src/subjects/fill_code/CodeRunner.tscn").instantiate()
		vp.add_child(runner)
		for _i in 20:
			await get_tree().process_frame
		# Treppen-Muster (Klasse 2): Wiederhole-Block mitten im Ablauf.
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
		for _i in 8:
			await get_tree().process_frame
		var bar: Node = runner.get("program_bar")
		bar.call("set_program", tasks[chosen].get("solution", []))
		for _i in 6:
			await get_tree().process_frame
		runner.call("_on_run_pressed")
		for _i in 84:
			await get_tree().process_frame


	func _shot_wimmel_world(vp: SubViewport) -> void:
		var world: Node = load("res://src/minigames/wimmel/WimmelWorld.tscn").instantiate()
		vp.add_child(world)
		for _i in 40:
			await get_tree().process_frame


	func _shot_wimmel_game(vp: SubViewport) -> void:
		var game: Node = load("res://src/minigames/wimmel/WimmelGame.tscn").instantiate()
		vp.add_child(game)
		await get_tree().process_frame
		var scene := WimmelCatalog.get_scene("zitronengarten")
		if scene.is_empty():
			var scenes := WimmelCatalog.get_scenes()
			if scenes.is_empty():
				return
			scene = scenes[0]
		game.call("setup", scene, true, 0, false, false)
		for _i in 8:
			await get_tree().process_frame
		game.call("_on_intro_start")
		for _i in 10:
			await get_tree().process_frame
		# Zwei Funde, damit man sieht, wie sich das Bild beim Finden einfärbt.
		for item_id in ["lemon_tree", "sunflower"]:
			game.call("_on_item_tapped", item_id)
			game.call("_on_fact_continue")
			await get_tree().process_frame
		await get_tree().create_timer(1.4).timeout
		for _i in 6:
			await get_tree().process_frame


	func _shot_scene(vp: SubViewport, scene_path: String) -> void:
		var scene: Node = load(scene_path).instantiate()
		vp.add_child(scene)
		for _i in 40:
			await get_tree().process_frame


	func _shot_minigame(vp: SubViewport, scene_path: String) -> void:
		var scene: Node = load(scene_path).instantiate()
		vp.add_child(scene)
		for _i in 10:
			await get_tree().process_frame
		scene.call("_start_game")
		await get_tree().create_timer(2.8).timeout
		if scene_path.contains("fill_flight"):
			for _i in 4:
				scene.get_node("Player").call("flap")
				await get_tree().create_timer(0.28).timeout
		else:
			await get_tree().create_timer(3.0).timeout
		var hint := scene.find_child("TouchHint", true, false)
		if hint != null:
			(hint as CanvasItem).visible = false
		for node in scene.find_children("*", "Label", true, false):
			var label := node as Label
			if label.text.begins_with("Perfekt") or label.text.begins_with("Super") or label.text.begins_with("Boing"):
				label.visible = false
		await RenderingServer.frame_post_draw


	func _shot_fuehrerschein(vp: SubViewport, save: Node, mode: String) -> void:
		var manager := get_node_or_null("/root/FuehrerscheinManager")
		var grade := 2
		var scheme := "medien"
		var subject_id := "fill_medienkompetenz"
		manager.active_scheme_id = scheme
		var module_count: int = manager.get_level_module_ids(scheme, grade).size()
		var done := module_count if mode == "certificate" else maxi(1, module_count - 1)
		save.set_root("section_progress", {subject_id: {str(grade): done}}, true)
		if mode == "certificate":
			save.set_root("fuehrerscheine", {scheme: {str(grade): {"passed": true, "score": 10, "total": 10}}}, true)
			manager.try_issue_certificate(scheme, grade)
		var view: Node = load("res://src/core_ui/FuehrerscheinView.tscn").instantiate()
		vp.add_child(view)
		for _i in 12:
			await get_tree().process_frame
		if mode == "certificate":
			view.call("_on_emblem_pressed")
			for _i in 20:
				await get_tree().process_frame
		for _i in 24:
			await get_tree().process_frame


	func _shot_home_overlay(vp: SubViewport, overlay_mode: String) -> void:
		var scene: Node = load("res://main.tscn").instantiate()
		vp.add_child(scene)
		for _i in 25:
			await get_tree().process_frame
		var home := scene.get_node_or_null("HomeView")
		if home == null:
			return
		if overlay_mode == "avatar":
			home.call("_on_profile_pressed")
		elif overlay_mode == "stickers":
			home.call("_on_sticker_pressed")
		for _i in 30:
			await get_tree().process_frame
		var overlay: Variant = home.get("_overlay")
		if overlay_mode == "avatar" and overlay != null:
			(overlay as Node).call("_show_category", "clothing")
			for _i in 8:
				await get_tree().process_frame


	func _prepare_parent_data(save: Node) -> void:
		save.set_pin("1234")
		save.set_root("completed_sections", 16, true)
		save.set_root("section_progress", {
			"fill_math": {"2": 4},
			"fill_deutsch": {"2": 2},
			"fill_english": {"2": 1},
			"fill_sachunterricht": {"2": 3},
			"fill_code": {"2": 2},
			"fill_medienkompetenz": {"2": 1},
		}, true)
		var history := {}
		var samples := [
			[8, 6, 2, 540], [12, 9, 3, 720], [4, 2, 1, 210], [15, 13, 3, 840],
			[6, 4, 2, 360], [10, 8, 2, 600], [12, 9, 3, 720]
		]
		var now := int(Time.get_unix_time_from_system())
		for offset in range(7):
			var date_key := Time.get_date_string_from_unix_time(now - (6 - offset) * 86400)
			var sample: Array = samples[offset]
			history[date_key] = {
				"date": date_key,
				"questions": int(sample[0]),
				"correct": int(sample[1]),
				"sections": int(sample[2]),
				"time_seconds": int(sample[3])
			}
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
		var review_now := int(Time.get_unix_time_from_system())
		save.set_root("review_queue", {
			"demo_math_1": {"subject": "fill_math", "grade": 2, "due": review_now - 3600, "interval": 1, "lapses": 3, "prompt": "Wie viel ist 7 + 5?", "section_title": "Plus und Minus"},
			"demo_math_2": {"subject": "fill_math", "grade": 2, "due": review_now + 86400, "interval": 3, "lapses": 2, "prompt": "Wie viel ist 14 - 6?", "section_title": "Plus und Minus"},
			"demo_deutsch_1": {"subject": "fill_deutsch", "grade": 2, "due": review_now - 1200, "interval": 1, "lapses": 2, "prompt": "Welches Wort hörst du?", "section_title": "Wortarten und Rechtschreibung"},
			"demo_deutsch_2": {"subject": "fill_deutsch", "grade": 2, "due": review_now + 2 * 86400, "interval": 3, "lapses": 1, "prompt": "Bringe den Satz in die richtige Reihenfolge.", "section_title": "Wortarten und Rechtschreibung"},
			"demo_english_1": {"subject": "fill_english", "grade": 2, "due": review_now + 3600, "interval": 1, "lapses": 1, "prompt": "What colour is the apple?", "section_title": "Colours and animals"},
		}, true)
		var first_id := str(save.get_active_child_id())
		save.add_child_profile("Max", "avatar_002", 0)
		if not first_id.is_empty():
			save.switch_child(first_id)
		save.set_root("completed_sections", 16, true)
		save.save_data()


	func _scroll_report_to(report: Node, scroll: ScrollContainer, title_text: String) -> void:
		var content := report.get("_content") as VBoxContainer
		if content == null:
			return
		for node in content.find_children("*", "Label", true, false):
			var label := node as Label
			if label != null and label.visible and label.is_visible_in_tree() and label.text.contains(title_text):
				var card: Node = label
				while card != null and not (card is PanelContainer):
					card = card.get_parent()
				var anchor := card as Control if card is Control else label
				scroll.scroll_vertical = maxi(0, int(anchor.global_position.y - content.global_position.y) - 8)
				return


	func _shot_parent(vp: SubViewport, save: Node, mode: String) -> void:
		_prepare_parent_data(save)
		var scene: Node = load("res://src/parent_zone/ParentDashboard.tscn").instantiate()
		vp.add_child(scene)
		for _i in 40:
			await get_tree().process_frame
		var report: Node = scene.get_node_or_null("RootMargin/VBox/Pages/Report")
		if report != null and mode != "parent_report":
			report.call("set_details_expanded", true)
			for _i in 4:
				await get_tree().process_frame
			var scroll := report.get_node_or_null("ReportScroll") as ScrollContainer
			if scroll != null:
				var target := "Wochenplan"
				if mode == "parent_heatmap":
					target = "Alle Klassen im Überblick"
				elif mode == "parent_weak":
					target = "Diese Aufgaben klappen noch nicht"
				_scroll_report_to(report, scroll, target)
		for _i in 6:
			await get_tree().process_frame


func _initialize() -> void:
	root.add_child(Shooter.new())
