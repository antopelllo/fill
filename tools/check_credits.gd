extends SceneTree

const CREDITS_SCRIPT := preload("res://src/core_ui/CreditsView.gd")

# Rauchtest für den Lizenz-/Credits-Bildschirm: baut die Szene auf, prüft die
# Liste der Lizenzdateien und liest jeden Text einmal ein.
# Aufruf: godot --headless --path . --script res://tools/check_credits.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var packed := load("res://src/core_ui/CreditsView.tscn") as PackedScene
	if packed == null:
		_fail(["CreditsView.tscn konnte nicht geladen werden."])
		return
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	var view := packed.instantiate()
	if view == null:
		_fail(["CreditsView konnte nicht instanziiert werden."])
		return
	root.add_child(view)

	var paths: Array = view.get("_license_paths")
	if paths.size() != CREDITS_SCRIPT.LICENSE_ENTRIES.size():
		errors.append("Lizenzliste unvollständig: %d von %d" % [paths.size(), CREDITS_SCRIPT.LICENSE_ENTRIES.size()])
	for path in paths:
		var text := FileAccess.get_file_as_string(str(path))
		if text.strip_edges().is_empty():
			errors.append("Lizenztext leer oder fehlend: %s" % path)

	var select := view.get("_license_select") as OptionButton
	if select == null or select.item_count != paths.size():
		errors.append("Lizenz-Auswahl passt nicht zur Dateiliste.")
	else:
		for index in range(select.item_count):
			view.call("_on_license_selected", index)
			var field := view.get("_license_text") as TextEdit
			if field == null or field.text.strip_edges().is_empty():
				errors.append("Lizenztext wird nicht angezeigt: Index %d" % index)

	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	if version.is_empty():
		errors.append("application/config/version fehlt in project.godot.")

	# Elternbereich: Button vorhanden und Overlay öffnet sich.
	var dashboard_scene := load("res://src/parent_zone/ParentDashboard.tscn") as PackedScene
	if dashboard_scene == null:
		errors.append("ParentDashboard.tscn konnte nicht geladen werden.")
	else:
		var dashboard := dashboard_scene.instantiate()
		root.add_child(dashboard)
		var settings := dashboard.get_node_or_null("RootMargin/VBox/Pages/SettingsScroll")
		var about_button: Button = null
		if settings != null:
			for child in settings.find_children("*", "Button", true, false):
				if str(child.get("text")) == "Über Fill & Lizenzen":
					about_button = child
		if about_button == null:
			errors.append("Button „Über Fill & Lizenzen“ fehlt im Elternbereich.")
		else:
			about_button.emit_signal("pressed")
			var overlay: Control = dashboard.get("_credits_overlay")
			if overlay == null or not is_instance_valid(overlay):
				errors.append("Credits-Overlay öffnet sich nicht.")
			elif overlay.get_script() != CREDITS_SCRIPT:
				errors.append("Overlay nutzt nicht das CreditsView-Skript.")
			dashboard.call("_close_credits")
			overlay = dashboard.get("_credits_overlay")
			if overlay != null and is_instance_valid(overlay):
				errors.append("Credits-Overlay schließt nicht.")
		# Spendenhinweis im Elternbereich: Text, Knopf und Hinweis ohne eingetragenen Link.
		var donate_button: Button = dashboard.get("_donate_button")
		var donate_text: Label = null
		for label in dashboard.find_children("*", "Label", true, false):
			if str(label.name) == "DonationText":
				donate_text = label
		if donate_text == null or not "Hobbyprojekt" in donate_text.text:
			errors.append("Spendenhinweis fehlt im Elternbereich.")
		if donate_button == null:
			errors.append("Spenden-Knopf fehlt im Elternbereich.")
		else:
			donate_button.emit_signal("pressed")
			var donate_hint := dashboard.get("_donate_hint") as Label
			var donate_url := str(dashboard.get_script().DONATION_URL)
			if donate_url.is_empty():
				if donate_hint == null or not donate_hint.visible or not "noch ergänzt" in donate_hint.text:
					errors.append("Spenden-Knopf ohne Link zeigt keinen Hinweis.")
			else:
				errors.append("Spendenlink ist gesetzt – bitte Spendenhinweis im Test prüfen: %s" % donate_url)
		# Pausen-Banner baut sich auf und schließt wieder.
		var reminder: Variant = root.get_node_or_null("/root/BreakReminder")
		if reminder == null:
			errors.append("BreakReminder-Autoload fehlt.")
		else:
			reminder.call("_show_reminder")
			await process_frame
			if reminder.get("_banner") == null:
				errors.append("Pausen-Banner wird nicht angezeigt.")
			reminder.call("_hide_reminder")

		# Barrierefreiheit: beide Schalter vorhanden und speicherbar.
		var reduced: Button = dashboard.get("_reduced_button")
		var autoplay: Button = dashboard.get("_autoplay_button")
		if reduced == null or autoplay == null:
			errors.append("Barrierefreiheits-Schalter fehlen im Elternbereich.")
		else:
			dashboard.call("_on_reduced_motion_pressed")
			if not sm.is_reduced_motion() or not bool(reduced.get("is_on")):
				errors.append("Bewegung-reduzieren-Schalter speichert nicht.")
			dashboard.call("_on_reduced_motion_pressed")
			if sm.is_reduced_motion():
				errors.append("Bewegung-reduzieren lässt sich nicht zurücksetzen.")
			dashboard.call("_on_autoplay_pressed")
			if not sm.is_tts_autoplay() or not bool(autoplay.get("is_on")):
				errors.append("Vorlese-Schalter speichert nicht.")
			dashboard.call("_on_autoplay_pressed")
			var break_select: OptionButton = dashboard.get("_break_select")
			if break_select == null:
				errors.append("Pausen-Auswahl fehlt im Elternbereich.")
			else:
				dashboard.call("_on_break_selected", 2)
				if sm.get_break_reminder_minutes() != 15:
					errors.append("Pausen-Erinnerung speichert 15 Minuten nicht.")
				dashboard.call("_on_break_selected", 0)
		dashboard.queue_free()

	view.queue_free()
	await create_timer(0.5).timeout
	if errors.is_empty():
		print("check_credits: OK (%d Lizenztexte, Version %s)" % [paths.size(), version])
		quit(0)
	else:
		_fail(errors)


func _fail(errors: Array[String]) -> void:
	for error in errors:
		printerr("check_credits: " + error)
	quit(1)
