## Internes Dev-Werkzeug: zeigt eine place_parts-Aufgabe mit ausgewähltem Teil.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-shot FILL_PLACE_ID=kopf FILL_SHOT_PATH=/tmp/place.png \
##     DISPLAY=:0 godot --path . --script res://tools/_shot_place.gd
extends SceneTree


class Shooter extends Node:
	func _ready() -> void:
		await get_tree().process_frame
		var save_manager := get_node_or_null("/root/SaveManager")
		if save_manager != null:
			save_manager.complete_profile_setup("Lena", "girl", 0)
			save_manager.set_selected_grade(0)
		var lesson: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/sachunterricht_k0.json"))
		var task: Dictionary = {}
		for section in lesson.get("sections", []):
			for entry in section.get("tasks", []):
				if str(entry.get("id", "")) == "su_k0_s05_t01":
					task = entry
					break
			if not task.is_empty():
				break
		if task.is_empty():
			get_tree().quit(1)
			return
		var vp := SubViewport.new()
		vp.size = Vector2i(1280, 720)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.disable_3d = true
		get_tree().root.add_child(vp)
		var shell: Node = load("res://src/core_ui/LessonShell.tscn").instantiate()
		vp.add_child(shell)
		shell.call("setup", {"id": "fill_sachunterricht", "display_name": "Sachunterricht"})
		shell.call("set_task", task, 0, 10)
		for i in 20:
			await get_tree().process_frame
		var board: PlacementBoard = shell.get("_placement_board") as PlacementBoard
		if board != null:
			var piece_id := OS.get_environment("FILL_PLACE_ID")
			if piece_id.is_empty():
				piece_id = "kopf"
			board.begin_drag(piece_id)
		for i in 20:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image := vp.get_texture().get_image()
		var path := OS.get_environment("FILL_SHOT_PATH")
		if path.is_empty():
			path = "/tmp/opencode/place.png"
		var err := image.save_png(path)
		print("screenshot ", path, " err=", err, " size=", image.get_size())
		get_tree().quit()


func _initialize() -> void:
	root.add_child(Shooter.new())
