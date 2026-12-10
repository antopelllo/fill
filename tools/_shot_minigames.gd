## Internes Dev-Werkzeug: nimmt einen 1280×720-Screenshot aus dem laufenden
## Mini-Spiel auf, z. B. für die Hub-Vorschaubilder.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-shot FILL_SHOT_SCENE=res://src/minigames/fill_flight/FillFlight.tscn \
##   FILL_SHOT_PATH=/tmp/fill-flight.png DISPLAY=:0 godot --path . --script res://tools/_shot_minigames.gd
extends SceneTree

class Shooter extends Node:
	func _ready() -> void:
		await get_tree().process_frame
		var save_manager := get_node_or_null("/root/SaveManager")
		if save_manager != null:
			save_manager.complete_profile_setup("Lena", "girl", 2)
			save_manager.set_root("coins", 67)
			save_manager.set_minigames_enabled(true)

		var vp := SubViewport.new()
		vp.size = Vector2i(1280, 720)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.disable_3d = true
		get_tree().root.add_child(vp)
		var scene_path := OS.get_environment("FILL_SHOT_SCENE")
		var scene: Node = load(scene_path).instantiate()
		vp.add_child(scene)

		for i in 10:
			await get_tree().process_frame
		scene.call("_start_game")
		await get_tree().create_timer(2.8).timeout
		if scene_path.contains("fill_flight"):
			for i in 4:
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
		var image := vp.get_texture().get_image()
		var path := OS.get_environment("FILL_SHOT_PATH")
		var err := image.save_png(path)
		print("minigame screenshot ", path, " err=", err, " state=", scene.get("_state"))
		get_tree().quit()

func _initialize() -> void:
	root.add_child(Shooter.new())
