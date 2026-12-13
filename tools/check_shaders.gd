extends SceneTree

# Prüft die drei Wasserfarben-Shader, ihre Materialien und den zentralen
# Szenenübergang. Läuft headless und nutzt das Test-Save-Verzeichnis aus
# FILL_SAVE_DIR, damit echte Spielstände unangetastet bleiben.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-shaders godot --headless --path . \
#     --script res://tools/check_shaders.gd

const SHADER_PATHS := [
	"res://assets/shaders/paper_grain.gdshader",
	"res://assets/shaders/certificate_shine.gdshader",
	"res://assets/shaders/watercolor_reveal.gdshader",
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []

	for path in SHADER_PATHS:
		var shader := load(path) as Shader
		if shader == null:
			errors.append("Shader lädt nicht: %s" % path)

	var grain_material := PaperEffects.make_grain_material(0.02, 7.0, 0.04)
	if grain_material.shader == null:
		errors.append("Papierkorn-Material hat keinen Shader.")
	elif grain_material.get_shader_parameter("grain_texture") == null:
		errors.append("Papierkorn-Material hat keine Rauschtextur.")

	var certificate_material := PaperEffects.make_certificate_material()
	if certificate_material.shader == null:
		errors.append("Zertifikat-Material hat keinen Shader.")
	elif certificate_material.get_shader_parameter("shine_strength") == null:
		errors.append("Zertifikat-Material hat keinen Glanzparameter.")

	var reveal_material := PaperEffects.make_reveal_material()
	if reveal_material.shader == null:
		errors.append("Übergangs-Material hat keinen Shader.")
	elif reveal_material.get_shader_parameter("wash_texture") == null:
		errors.append("Übergangs-Material hat keine Wash-Textur.")

	var transition := root.get_node_or_null("SceneTransition")
	var save_manager := root.get_node_or_null("SaveManager")
	if transition == null:
		errors.append("SceneTransition-Autoload fehlt.")
	else:
		var overlay := transition.get("_overlay") as ColorRect
		if overlay == null or overlay.material == null:
			errors.append("Übergangs-Overlay oder Material fehlt.")
		else:
			var original_reduced_motion := false
			if save_manager != null:
				original_reduced_motion = bool(save_manager.call("is_reduced_motion"))
				save_manager.call("set_reduced_motion", true)
			var reduced_changed: bool = await transition.change_scene("res://src/core_ui/ComingSoonView.tscn")
			await process_frame
			if not reduced_changed:
				errors.append("Direkter Szenenwechsel bei reduzierter Bewegung ist fehlgeschlagen.")
			if overlay.visible or transition.is_transitioning():
				errors.append("Bei reduzierter Bewegung bleibt der Übergang aktiv.")
			if save_manager != null:
				save_manager.call("set_reduced_motion", original_reduced_motion)
			await process_frame

			var wipe_state := {"called": false}
			var wipe_ok: bool = await transition.run_wipe(func() -> void: wipe_state["called"] = true)
			await process_frame
			if not wipe_ok or not bool(wipe_state["called"]):
				errors.append("Overlay-Wipe über SceneTransition ist fehlgeschlagen.")
			if overlay.visible or transition.is_transitioning():
				errors.append("Overlay-Wipe bleibt nach dem Aufruf aktiv.")

			var changed: bool = await transition.change_scene("res://src/core_ui/CertificateView.tscn")
			await process_frame
			if not changed:
				errors.append("Szenenwechsel über SceneTransition ist fehlgeschlagen.")
			if transition.is_transitioning():
				errors.append("SceneTransition bleibt nach dem Wechsel aktiv.")
			if overlay.visible:
				errors.append("Übergangs-Overlay bleibt nach dem Wechsel sichtbar.")
			var scene := current_scene
			if scene == null:
				errors.append("Nach dem Übergang ist keine Szene aktiv.")
			else:
				var material = scene.get("_shine_material")
				if not (material is ShaderMaterial):
					errors.append("Zertifikat-Glanzmaterial fehlt in CertificateView.")
				else:
					scene.call("setup", "medien", 0)
					await create_timer(0.35).timeout
					var shine := float((material as ShaderMaterial).get_shader_parameter("shine_position"))
					if is_equal_approx(shine, -0.4):
						errors.append("Zertifikat-Glanz wurde nicht gestartet.")

	if errors.is_empty():
		print("check_shaders: OK")
		quit(0)
		return
	for message in errors:
		printerr("check_shaders: " + message)
	quit(1)
