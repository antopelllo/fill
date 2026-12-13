## Internes Dev-Werkzeug: nimmt einen Screenshot von „Meine Lektionen“ auf.
##
## Aufruf:
##   FILL_LESSONS_DIR=/tmp/fill-lessons FILL_PACK_DIR=/tmp/fill-packs \
##     FILL_SAVE_DIR=/tmp/fill-save FILL_SHOT_PATH=/tmp/lessons.png \
##     DISPLAY=:0 godot --path . --script res://tools/_shot_lessons.gd
extends SceneTree


class Shooter extends Node:
	func _ready() -> void:
		await get_tree().process_frame
		var library := get_node_or_null("/root/TaskLibrary")
		var packs := get_node_or_null("/root/ContentPacks")
		var save_manager := get_node_or_null("/root/SaveManager")
		if library == null or packs == null or save_manager == null:
			get_tree().quit(1)
			return
		save_manager.complete_profile_setup("Lena", "girl", 2)
		save_manager.set_selected_grade(2)
		library.set_enabled(true)
		library.save_collection("fill_deutsch", 2, {
			"id": "shot_de_old",
			"title": "Wörter mit ie",
			"type": "mixed",
			"tasks": [
				{"id": "shot_de_old_t01", "type": "choice", "prompt": "Welches Wort schreibt man mit ie?", "choices": ["Biene", "Bine"], "answer": "Biene"}
			],
			"_created_at": "2026-12-08T10:00:00"
		})
		library.save_collection("fill_sachunterricht", 0, {
			"id": "shot_su_new",
			"title": "Groß, klein, dick, dünn",
			"type": "mixed",
			"tasks": [
				{"id": "shot_su_new_t01", "type": "size_tap", "prompt": "Tippe die größte Form an.", "shape": "dot", "target": "largest", "color": "teal", "answer": "form_6", "items": []},
				{"id": "shot_su_new_t02", "type": "size_tap", "prompt": "Tippe die kleinste Form an.", "shape": "dot", "target": "smallest", "color": "orange", "answer": "form_6", "items": []}
			],
			"_created_at": "2026-12-10T09:00:00"
		})
		packs.install_from_text(JSON.stringify({
			"format": "fill.contentpack",
			"format_version": 1,
			"pack_id": "shot_creator_pack",
			"title": "Creator Mathe",
			"version": "1.0.0",
			"author": "Fill-Team",
			"language": "de",
			"created_at": "2026-12-09T12:00:00",
			"min_app_version": "1.0.0",
			"sections": [{
				"subject": "fill_math",
				"grade": 2,
				"section": {
					"id": "shot_creator_math",
					"title": "Zahlenhäuser bis 100",
					"type": "mixed",
					"tasks": [{"id": "shot_creator_math_t01", "type": "numpad", "prompt": "Wie viel ist 40 + 6?", "answer": "46"}]
				}
			}]
		}))

		var vp := SubViewport.new()
		vp.size = Vector2i(1280, 720)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.disable_3d = true
		get_tree().root.add_child(vp)
		if OS.get_environment("FILL_SHOT_FROM_HOME") == "1":
			var main: Node = load("res://main.tscn").instantiate()
			vp.add_child(main)
			for i in 20:
				await get_tree().process_frame
			var home := main.get_node_or_null("HomeView")
			if home != null:
				home.call("_on_my_lessons_pressed")
		else:
			var view: Node = load("res://src/core_ui/MyLessonsView.tscn").instantiate()
			vp.add_child(view)
			view.call("setup", {"include_disabled_parent": true})
		for i in 50:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image := vp.get_texture().get_image()
		var path := OS.get_environment("FILL_SHOT_PATH")
		if path.is_empty():
			path = "/tmp/opencode/my_lessons.png"
		var err := image.save_png(path)
		print("screenshot ", path, " err=", err, " size=", image.get_size())
		get_tree().quit()


func _initialize() -> void:
	root.add_child(Shooter.new())
