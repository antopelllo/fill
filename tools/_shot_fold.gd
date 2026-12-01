extends SceneTree

class Shooter extends Node:
	func _ready() -> void:
		await get_tree().process_frame
		var save_manager := get_node_or_null("/root/SaveManager")
		if save_manager != null:
			save_manager.complete_profile_setup("Lena", "girl", 2)
			save_manager.set_root("coins", 67)
			save_manager.set_root("section_progress", {
				"fill_math": {"2": 3},
				"fill_deutsch": {"2": 4},
				"fill_english": {"2": 2},
				"fill_code": {"2": 1},
				"fill_sachunterricht": {"2": 1},
				"fill_medienkompetenz": {"2": 1},
			})
			var stamp := int(Time.get_unix_time_from_system())
			var stickers := {}
			for entry in [
				["fill_math", "Zahlen bis 100"],
				["fill_deutsch", "Wortarten"],
				["fill_english", "Animals"],
			]:
				stickers["shot_" + str(entry[0])] = {
					"subject": entry[0],
					"title": entry[1],
					"kind": "section",
					"date": stamp,
				}
			save_manager.set_root("stickers", stickers)

		var size_text := OS.get_environment("FILL_SHOT_SIZE")
		var parts := size_text.split("x")
		var vp := SubViewport.new()
		vp.size = Vector2i(int(parts[0]), int(parts[1]))
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.disable_3d = true
		get_tree().root.add_child(vp)
		var scene_path := OS.get_environment("FILL_SHOT_SCENE")
		if scene_path.is_empty():
			scene_path = "res://main.tscn"
		var scene: Node = load(scene_path).instantiate()
		vp.add_child(scene)

		for i in 40:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image := vp.get_texture().get_image()
		var path := OS.get_environment("FILL_SHOT_PATH")
		if path.is_empty():
			path = "/tmp/opencode/fill-shot.png"
		var err := image.save_png(path)
		print("screenshot ", path, " err=", err, " size=", image.get_size())
		get_tree().quit()

func _initialize() -> void:
	root.add_child(Shooter.new())
