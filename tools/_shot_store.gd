## Internes Dev-Werkzeug: nimmt 1280×720-Store-Screenshots aus der laufenden
## App auf (Hauptmenü, Mathe-Aufgabe, Tierstimme, Mini-Spiele).
##
## Aufruf:
##   FILL_SHOT_MODE=home FILL_SHOT_PATH=/tmp/home.png \
##     DISPLAY=:0 godot --path . --script res://tools/_shot_store.gd
##
## Modi: home, math, audio, minigames, certificate
## (Führerschein-Reise: tools/_shot_fuehrerschein.gd)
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

class Shooter extends Node:
	func _ready() -> void:
		await get_tree().process_frame
		var save_manager := get_node_or_null("/root/SaveManager")
		var mode := OS.get_environment("FILL_SHOT_MODE")
		if mode.is_empty():
			mode = "home"
		var grade := 2
		if mode == "audio":
			grade = 0
		if save_manager != null:
			save_manager.complete_profile_setup("Lena", "girl", grade)
			save_manager.set_root("coins", 67)
			save_manager.set_selected_grade(grade)
			save_manager.set_minigames_enabled(true)
			save_manager.submit_highscore("fill_flight", 18)
			save_manager.submit_highscore("lemon_jump", 632)
			save_manager.submit_highscore("fill_catcher", 234)

		var size_text := OS.get_environment("FILL_SHOT_SIZE")
		if size_text.is_empty():
			size_text = "1280x720"
		var size_parts := size_text.split("x")
		var vp := SubViewport.new()
		vp.size = Vector2i(int(size_parts[0]), int(size_parts[1]))
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		vp.disable_3d = true
		get_tree().root.add_child(vp)

		match mode:
			"math", "audio":
				var shell: Node = load("res://src/core_ui/LessonShell.tscn").instantiate()
				vp.add_child(shell)
				var subject_id := "fill_math" if mode == "math" else "fill_sachunterricht"
				var registry := get_node_or_null("/root/SubjectRegistry")
				shell.call("setup", registry.get_subject(subject_id))
				var task: Dictionary = TASK_MATH if mode == "math" else TASK_AUDIO
				shell.call("set_task", task, 0, 10)
			"minigames":
				var hub: Node = load("res://src/core_ui/MinigameHubScreen.tscn").instantiate()
				vp.add_child(hub)
			"certificate":
				var scene: Node = load("res://main.tscn").instantiate()
				vp.add_child(scene)
				for i in 10:
					await get_tree().process_frame
				var manager := get_node_or_null("/root/FuehrerscheinManager")
				var scheme := "medien"
				var done: int = manager.get_level_module_ids(scheme, grade).size()
				save_manager.set_root("section_progress", {"fill_medienkompetenz": {str(grade): done}}, true)
				save_manager.set_root("fuehrerscheine", {scheme: {str(grade): {"passed": true, "score": 10, "total": 10}}}, true)
				manager.try_issue_certificate(scheme, grade)
				var certificate: Node = load("res://src/core_ui/CertificateView.tscn").instantiate()
				vp.add_child(certificate)
				certificate.call("setup", scheme, grade)
			_:
				var scene: Node = load("res://main.tscn").instantiate()
				vp.add_child(scene)

		for i in 40:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image := vp.get_texture().get_image()
		var path := OS.get_environment("FILL_SHOT_PATH")
		if path.is_empty():
			path = "/tmp/opencode/fill-shot.png"
		var err := image.save_png(path)
		print("screenshot ", path, " err=", err, " size=", image.get_size(), " mode=", mode)
		get_tree().quit()

func _initialize() -> void:
	root.add_child(Shooter.new())
