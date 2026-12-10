extends SceneTree

class Shooter extends Node:
	func _ready() -> void:
		await get_tree().process_frame
		var scheme := OS.get_environment("FILL_SCHEME")
		if scheme.is_empty():
			scheme = "medien"
		var grade := int(OS.get_environment("FILL_GRADE"))
		if OS.get_environment("FILL_GRADE").is_empty():
			grade = 2
		var done := int(OS.get_environment("FILL_DONE"))
		var exam := int(OS.get_environment("FILL_EXAM"))
		var cert := int(OS.get_environment("FILL_CERT"))
		var save_manager := get_node_or_null("/root/SaveManager")
		var manager := get_node_or_null("/root/FuehrerscheinManager")
		if save_manager == null or manager == null:
			get_tree().quit(1)
			return
		save_manager.complete_profile_setup("Lena", "girl", grade)
		save_manager.set_root("coins", 67)
		save_manager.set_selected_grade(grade)
		var subject_id := "fill_medienkompetenz" if scheme == "medien" else "fill_code"
		if exam == 1 or cert == 1:
			done = manager.get_level_module_ids(scheme, grade).size()
		save_manager.set_root("section_progress", {subject_id: {str(grade): done}}, true)
		if exam == 1:
			save_manager.set_root("fuehrerscheine", {scheme: {str(grade): {"passed": true, "score": 6, "total": 10}}}, true)
		if cert == 1:
			save_manager.set_root("fuehrerscheine", {scheme: {str(grade): {"passed": true, "score": 10, "total": 10}}}, true)
			manager.try_issue_certificate(scheme, grade)
		manager.active_scheme_id = scheme

		var size_text := OS.get_environment("FILL_SHOT_SIZE")
		if size_text.is_empty():
			size_text = "1280x720"
		var parts := size_text.split("x")
		var vp := SubViewport.new()
		vp.size = Vector2i(int(parts[0]), int(parts[1]))
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.disable_3d = true
		get_tree().root.add_child(vp)
		var scene: Node = load("res://src/core_ui/FuehrerscheinView.tscn").instantiate()
		vp.add_child(scene)
		if int(OS.get_environment("FILL_OPEN_CERT")) == 1:
			scene.call("_on_emblem_pressed")
		for i in 40:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image := vp.get_texture().get_image()
		var path := OS.get_environment("FILL_SHOT_PATH")
		if path.is_empty():
			path = "/tmp/opencode/fuehrerschein_shot.png"
		var err := image.save_png(path)
		print("screenshot ", path, " err=", err, " size=", image.get_size(), " scheme=", scheme, " grade=", grade, " done=", done, " exam=", exam, " cert=", cert)
		get_tree().quit()

func _initialize() -> void:
	root.add_child(Shooter.new())
