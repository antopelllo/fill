extends SceneTree

## Prüft das Hauptmenü „Mein Heft“: Namensschilder auf allen Karteikarten,
## Wimmelwelt-Haftnotiz, Weiter-Zettel mit Icon/Thema/Start-Knopf, lila Hof
## für das nächste Fach, Fills Sprechblase und die antippbare Deko im Foto.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-home-world godot --headless --path . \
##     --script res://tools/check_home_world.gd

var _failures: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var save_manager := root.get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.call("complete_profile_setup", "Lena", "girl", 2)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var home: Node = load("res://src/core_ui/HomeView.tscn").instantiate()
	viewport.add_child(home)
	for _frame in 10:
		await process_frame

	var stage := home.get("_stage") as Control
	var tags: Dictionary = home.get("_name_tags")
	var expected := ["fill_deutsch", "fill_english", "fill_math", "fill_code", "fill_sachunterricht", "fill_medienkompetenz"]
	var rects: Array[Rect2] = []
	for subject_id in expected:
		var tag := tags.get(subject_id) as Button
		if tag == null:
			_failures.append("Namensschild fehlt: " + subject_id)
			continue
		var label := tag.get_child(0) as Label
		if label == null or label.text.strip_edges().is_empty():
			_failures.append("Namensschild ohne Text: " + subject_id)
		elif label.get_theme_font_size("font_size") < 16:
			_failures.append("Namensschild-Schrift zu klein: " + subject_id)
		var rect := Rect2(tag.global_position, tag.size)
		if stage != null and not Rect2(stage.global_position, Vector2(1280, 720)).encloses(rect):
			_failures.append("Namensschild außerhalb der Bühne: " + subject_id)
		for other in rects:
			if other.intersects(rect):
				_failures.append("Namensschilder überlappen: " + subject_id)
		rects.append(rect)
		if tag.get_node_or_null("ProgressFill") == null or tag.get_node_or_null("ProgressTrack") == null:
			_failures.append("Namensschild ohne Fortschritt: " + subject_id)

	var medien_tag := tags.get("fill_medienkompetenz") as Button
	if medien_tag == null or (medien_tag.get_child(0) as Label).text != "Medien":
		_failures.append("Medien-Karte zeigt nicht 'Medien'")
	var highlighted := 0
	for card_name in ["Deutsch", "Mathe", "Englisch", "Sachunterricht", "Medien", "Code"]:
		var card := stage.get_node_or_null("CardArt_" + card_name) if stage != null else null
		if card == null:
			_failures.append("Karteikarte fehlt: " + card_name)
		elif bool(card.get("highlighted")):
			highlighted += 1
	if highlighted != 1:
		_failures.append("Genau eine Karte soll als nächstes Fach leuchten (%d)" % highlighted)

	var door: Variant = home.get("_wimmel_button")
	if door == null:
		_failures.append("Wimmel-Tür fehlt")
	elif not str(door.tooltip_text).contains("Wimmelwelt"):
		_failures.append("Wimmel-Tür ohne Tooltip")

	var lessons := home.get("_lessons_button") as Button
	if lessons == null or not lessons.is_visible_in_tree():
		_failures.append("Lektionen-Button in der Leiste fehlt")

	var cta_icon := home.get("_cta_icon") as TextureRect
	var cta_topic := home.get("_cta_topic") as Label
	var cta_play := home.get("_cta_play") as Control
	if cta_icon == null or cta_icon.texture == null:
		_failures.append("Weiter-Schild ohne Fach-Icon")
	if cta_topic == null or cta_topic.text.strip_edges().is_empty():
		_failures.append("Weiter-Schild ohne Thema")
	if cta_play == null:
		_failures.append("Weiter-Schild ohne Start-Knopf")

	home.call("_show_fill_bubble", 0.0, 2.0)
	await process_frame
	var bubble := home.get("_fill_bubble") as Control
	var bubble_label := home.get("_fill_bubble_label") as Label
	if bubble == null or not bubble.visible or bubble_label == null or not bubble_label.text.begins_with("Weiter mit"):
		_failures.append("Fills Sprechblase erscheint nicht")

	var before := stage.get_child_count() if stage != null else 0
	for kind in ["boat", "lighthouse", "stand", "house", "lemons"]:
		var spot := stage.get_node_or_null("Decor_" + kind) as Button if stage != null else null
		if spot == null:
			_failures.append("Deko-Fläche fehlt: " + kind)
			continue
		spot.emit_signal("pressed")
	await process_frame
	if stage != null and stage.get_child_count() <= before:
		_failures.append("Deko reagiert nicht auf Antippen")

	if _failures.is_empty():
		print("check_home_world: OK (6 Karteikarten, nächstes Fach, Wimmelwelt, Weiter-Zettel, Sprechblase, Deko)")
		quit(0)
		return
	for failure in _failures:
		printerr("check_home_world: " + failure)
	quit(1)
