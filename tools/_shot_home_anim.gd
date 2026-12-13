## Internes Dev-Werkzeug: nimmt Screenshots der sechs Home-Icon-Animationen
## auf, jeweils in der Mitte der Bewegung.
##
## Aufruf:
##   FILL_SHOT_DIR=/tmp/opencode/shots DISPLAY=:0 \
##     godot --path . --script res://tools/_shot_home_anim.gd
extends SceneTree

const ORDER := [
	"fill_deutsch",
	"fill_code",
	"fill_english",
	"fill_medienkompetenz",
	"fill_sachunterricht",
	"fill_math",
]


class Shooter extends Node:
	func _ready() -> void:
		await get_tree().process_frame
		var save_manager := get_node_or_null("/root/SaveManager")
		if save_manager != null:
			save_manager.complete_profile_setup("Lena", "girl", 2)
			save_manager.set_root("coins", 67)
			save_manager.set_selected_grade(2)

		var vp := SubViewport.new()
		vp.size = Vector2i(1280, 720)
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.disable_3d = true
		get_tree().root.add_child(vp)
		var scene: Node = load("res://main.tscn").instantiate()
		vp.add_child(scene)
		for _i in 30:
			await get_tree().process_frame
		var home: Node = scene.get_node("HomeView")
		home.call("_pause_attention")
		var timer: Variant = home.get("_attention_timer")
		if timer is Timer:
			(timer as Timer).stop()

		var out_dir := OS.get_environment("FILL_SHOT_DIR")
		if out_dir.is_empty():
			out_dir = "/tmp/opencode/shots"
		DirAccess.make_dir_recursive_absolute(out_dir)
		await RenderingServer.frame_post_draw
		_save(vp, out_dir.path_join("home-anim-static.png"))

		var buttons: Dictionary = home.get("_world_buttons")
		for subject_id in ORDER:
			var button = buttons.get(subject_id)
			if button == null:
				print("missing ", subject_id)
				continue
			button.call("play_showcase")
			var elapsed := 0.0
			for step in [0.10, 0.22, 0.34, 0.46, 0.58, 0.70, 0.85, 1.00]:
				var wait_time := float(step) - elapsed
				if wait_time > 0.0:
					await get_tree().create_timer(wait_time).timeout
				elapsed = float(step)
				await RenderingServer.frame_post_draw
				_save(vp, out_dir.path_join("home-anim-%s-%02d.png" % [subject_id, int(round(step * 100))]))
			button.call("cancel_showcase")
			await get_tree().create_timer(0.12).timeout
		print("home-anim: Frames aufgenommen")
		get_tree().quit()

	func _save(vp: SubViewport, path: String) -> void:
		var image := vp.get_texture().get_image()
		var err := image.save_png(path)
		print("screenshot ", path, " err=", err, " size=", image.get_size())


func _initialize() -> void:
	root.add_child(Shooter.new())
