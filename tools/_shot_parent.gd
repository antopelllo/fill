## Internes Dev-Werkzeug: Screenshot des Elternbereichs inkl. Lernreport.
##
## Aufruf:
##   FILL_SHOT_PATH=/tmp/opencode/parent.png DISPLAY=:0 \
##   [FILL_PARENT_PAGE=0|1|2] [FILL_PARENT_DETAILS=1] [FILL_PARENT_SCROLL=600] \
##     godot --path . --script res://tools/_shot_parent.gd
extends SceneTree

class Shooter extends Node:
	func _ready() -> void:
		await get_tree().process_frame
		var save := get_node_or_null("/root/SaveManager")
		var analytics := get_node_or_null("/root/AnalyticsManager")
		save.complete_profile_setup("Lena", "girl", 2)
		save.set_pin("1234")
		save.set_root("coins", 67)
		save.set_root("completed_sections", 16, true)
		save.set_root("section_progress", {
			"fill_math": {"2": 4},
			"fill_deutsch": {"2": 2},
			"fill_english": {"2": 1},
			"fill_sachunterricht": {"2": 3},
			"fill_code": {"2": 2},
			"fill_medienkompetenz": {"2": 1},
		}, true)
		# Ein paar Wochenwerte für den Report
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
		save.set_root("grade_analytics", {
			"fill_math": {"2": {"total_questions": 30, "correct_answers": 25, "total_time_seconds": 1500, "sections_completed": 4, "sections_attempted": 5}},
			"fill_deutsch": {"2": {"total_questions": 18, "correct_answers": 11, "total_time_seconds": 900, "sections_completed": 2, "sections_attempted": 3}},
			"fill_english": {"2": {"total_questions": 10, "correct_answers": 5, "total_time_seconds": 420, "sections_completed": 1, "sections_attempted": 2}},
			"fill_sachunterricht": {"2": {"total_questions": 22, "correct_answers": 18, "total_time_seconds": 1100, "sections_completed": 3, "sections_attempted": 4}},
			"fill_code": {"2": {"total_questions": 14, "correct_answers": 8, "total_time_seconds": 700, "sections_completed": 2, "sections_attempted": 3}},
			"fill_medienkompetenz": {"2": {"total_questions": 9, "correct_answers": 6, "total_time_seconds": 500, "sections_completed": 1, "sections_attempted": 2}},
		}, true)
		save.set_root("subject_analytics", {
			"fill_math": {"total_questions": 30, "correct_answers": 25, "total_time_seconds": 1500, "sections_completed": 4, "sections_attempted": 5},
			"fill_deutsch": {"total_questions": 18, "correct_answers": 11, "total_time_seconds": 900, "sections_completed": 2, "sections_attempted": 3},
			"fill_english": {"total_questions": 10, "correct_answers": 5, "total_time_seconds": 420, "sections_completed": 1, "sections_attempted": 2},
			"fill_sachunterricht": {"total_questions": 22, "correct_answers": 18, "total_time_seconds": 1100, "sections_completed": 3, "sections_attempted": 4},
			"fill_code": {"total_questions": 14, "correct_answers": 8, "total_time_seconds": 700, "sections_completed": 2, "sections_attempted": 3},
			"fill_medienkompetenz": {"total_questions": 9, "correct_answers": 6, "total_time_seconds": 500, "sections_completed": 1, "sections_attempted": 2},
		}, true)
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

		var size_text := OS.get_environment("FILL_SHOT_SIZE")
		if size_text.is_empty():
			size_text = "1280x720"
		var parts := size_text.split("x")
		var vp := SubViewport.new()
		vp.size = Vector2i(int(parts[0]), int(parts[1]))
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.disable_3d = true
		get_tree().root.add_child(vp)
		var scene: Node = load("res://src/parent_zone/ParentDashboard.tscn").instantiate()
		vp.add_child(scene)
		for _i in 40:
			await get_tree().process_frame
		if OS.get_environment("FILL_PARENT_DELETE_CONFIRM") == "1":
			scene.call("_on_delete_child_pressed")
			for _i in 4:
				await get_tree().process_frame
		var page := int(OS.get_environment("FILL_PARENT_PAGE"))
		if page > 0:
			scene.call("show_page", page)
		var report: Node = scene.get_node_or_null("RootMargin/VBox/Pages/Report")
		if OS.get_environment("FILL_PARENT_DETAILS") == "1" and report != null:
			report.call("set_details_expanded", true)
		for _i in 4:
			await get_tree().process_frame
		var scroll_value := int(OS.get_environment("FILL_PARENT_SCROLL"))
		if scroll_value > 0:
			var scroll_name: String = ["ReportScroll", "SettingsScroll", "ToolsScroll"][clampi(page, 0, 2)]
			var scroll := scene.find_child(scroll_name, true, false) as ScrollContainer
			if scroll != null:
				scroll.scroll_vertical = scroll_value
			for _i in 4:
				await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var path := OS.get_environment("FILL_SHOT_PATH")
		if path.is_empty():
			path = "/tmp/opencode/parent.png"
		vp.get_texture().get_image().save_png(path)
		print("parent screenshot ", path)
		get_tree().quit()

func _initialize() -> void:
	root.add_child(Shooter.new())
