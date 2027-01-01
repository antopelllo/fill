class_name GameFx
extends RefCounted

## Gemeinsame Effekte für alle Mini-Games: Partikel, Screenshake, Pause,
## Countdown, Medaillen und schwebende Texte.


static var _cached_dot: Texture2D


static func reduced_motion() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return false
	var manager := tree.root.get_node_or_null("SaveManager")
	return manager != null and bool(manager.is_reduced_motion())


static func dot_texture() -> Texture2D:
	if _cached_dot != null:
		return _cached_dot
	var image := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for y in 6:
		for x in 6:
			var distance := Vector2(float(x) - 2.5, float(y) - 2.5).length()
			if distance <= 2.6:
				image.set_pixel(x, y, Color.WHITE)
	_cached_dot = ImageTexture.create_from_image(image)
	return _cached_dot


static func burst(parent: Node, at: Vector2, color: Color, amount: int = 12, speed: float = 240.0, size: float = 4.0) -> void:
	if not is_instance_valid(parent) or reduced_motion():
		return
	var particles := CPUParticles2D.new()
	particles.texture = dot_texture()
	particles.amount = clampi(amount, 4, 48)
	particles.lifetime = 0.6
	particles.one_shot = true
	particles.explosiveness = 0.95
	particles.randomness = 0.45
	particles.direction = Vector2(0.0, -1.0)
	particles.spread = 180.0
	particles.gravity = Vector2(0.0, 520.0)
	particles.initial_velocity_min = speed * 0.3
	particles.initial_velocity_max = speed
	particles.scale_amount_min = size * 0.5
	particles.scale_amount_max = size
	particles.color = color
	particles.local_coords = false
	particles.z_index = 40
	parent.add_child(particles)
	particles.position = at
	particles.emitting = true
	_free_later(particles, 1.0)


static func _free_later(node: Node, delay: float) -> void:
	if node == null:
		return
	var tree := node.get_tree()
	if tree == null:
		return
	await tree.create_timer(delay).timeout
	if is_instance_valid(node):
		node.queue_free()


static func floating_text(parent: Node, at: Vector2, text: String, color: Color, font_size: int = 26) -> void:
	if not is_instance_valid(parent):
		return
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 60
	FillTheme.style_title(label, font_size, color)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", FillTheme.TEAL_DEEP)
	label.position = at - Vector2(30.0, 40.0)
	parent.add_child(label)
	var tween := label.create_tween()
	tween.set_parallel(true)
	if not reduced_motion():
		tween.tween_property(label, "position:y", label.position.y - 60.0, 0.65)
	tween.tween_property(label, "modulate:a", 0.0, 0.65)
	tween.chain().tween_callback(label.queue_free)


static func flash(parent: Control, color: Color, duration: float = 0.3) -> void:
	if not is_instance_valid(parent) or reduced_motion():
		return
	var rect := ColorRect.new()
	rect.color = Color(color.r, color.g, color.b, 0.0)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.z_index = 90
	parent.add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tween := rect.create_tween()
	tween.tween_property(rect, "color:a", color.a, 0.05)
	tween.tween_property(rect, "color:a", 0.0, duration)
	tween.tween_callback(rect.queue_free)


static func pulse(node: Control, scale_to: Vector2 = Vector2(1.1, 1.1), duration: float = 0.12) -> void:
	if not is_instance_valid(node) or reduced_motion():
		return
	node.pivot_offset = node.size * 0.5
	var tween := node.create_tween()
	tween.tween_property(node, "scale", scale_to, duration).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", Vector2.ONE, duration * 1.3)


static func shake(node: CanvasItem, strength: float = 8.0, duration: float = 0.25) -> void:
	if not is_instance_valid(node) or reduced_motion():
		return
	var previous: Tween = null
	if node.has_meta("fx_shake_tween"):
		previous = node.get_meta("fx_shake_tween") as Tween
	if previous != null and previous.is_valid():
		previous.kill()
		if node.has_meta("fx_shake_origin"):
			node.position = node.get_meta("fx_shake_origin") as Vector2
	var origin: Vector2 = node.position
	node.set_meta("fx_shake_origin", origin)
	var tween := node.create_tween()
	node.set_meta("fx_shake_tween", tween)
	var steps := 6
	for index in steps:
		var offset := Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		tween.tween_property(node, "position", origin + offset, duration / float(steps))
	tween.tween_property(node, "position", origin, 0.06)


static func shake_camera(camera: Camera2D, strength: float = 8.0, duration: float = 0.25) -> void:
	if not is_instance_valid(camera) or reduced_motion():
		return
	var origin := camera.offset
	var tween := camera.create_tween()
	var steps := 6
	for index in steps:
		var offset := Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		tween.tween_property(camera, "offset", origin + offset, duration / float(steps))
	tween.tween_property(camera, "offset", origin, 0.06)


static func medal_for(score: int, bronze: int, silver: int, gold: int) -> String:
	if score >= gold:
		return "Gold"
	if score >= silver:
		return "Silber"
	if score >= bronze:
		return "Bronze"
	return ""


static func build_pause_button(parent: Control, on_pressed: Callable) -> Button:
	var button := Button.new()
	button.text = "Pause"
	button.custom_minimum_size = Vector2(88, 54)
	button.size = Vector2(88, 54)
	button.position = Vector2(96.0, 22.0)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.z_index = 30
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(button, 17, FillTheme.TEAL_DEEP)
	button.pressed.connect(on_pressed)
	parent.add_child(button)
	return button


static func build_pause_overlay(parent: Control, on_resume: Callable, on_menu: Callable) -> Control:
	var layer := Control.new()
	layer.name = "PauseLayer"
	layer.visible = false
	layer.z_index = 200
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	parent.add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var dim := ColorRect.new()
	dim.color = GameCard.DIM_COLOR
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	layer.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(420, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	GameCard.dress_card(card, Color("#F6C945"), 9)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	card.add_child(box)

	var title := Label.new()
	title.text = "Pause"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(title, 34, GameCard.INK)
	box.add_child(title)
	GameCard.put_on_tape(title, Color("#F6C945"), 9)

	var hint := Label.new()
	hint.text = "Das Spiel ist angehalten."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(hint, 16, GameCard.PRINT, false)
	box.add_child(hint)

	var resume := Button.new()
	resume.text = "Weiter"
	resume.custom_minimum_size = Vector2(0, 64)
	resume.focus_mode = Control.FOCUS_ALL
	resume.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	GameCard.paper_button(resume, GameCard.BUTTON_YELLOW, 22)
	resume.pressed.connect(on_resume)
	box.add_child(resume)

	var menu := Button.new()
	menu.text = "Zum Menü"
	menu.custom_minimum_size = Vector2(0, 56)
	menu.focus_mode = Control.FOCUS_ALL
	menu.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	GameCard.paper_button(menu, GameCard.BUTTON_PAPER, 19)
	menu.pressed.connect(on_menu)
	box.add_child(menu)

	return layer


static func countdown(parent: Control, on_done: Callable) -> void:
	if not is_instance_valid(parent):
		return
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.z_index = 150
	FillTheme.style_title(label, 96, FillTheme.YELLOW)
	label.add_theme_constant_override("outline_size", 14)
	label.add_theme_color_override("font_outline_color", FillTheme.TEAL_DEEP)
	parent.add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tree := parent.get_tree()
	if tree == null:
		label.queue_free()
		return
	var tween: Tween = null
	for text in ["3", "2", "1", "Los!"]:
		if not is_instance_valid(label):
			return
		# Der vorherige Tween wird erst nach der Wartezeit beendet; ohne Kill
		# könnte sein letzter Fade-Schritt die frisch gesetzte Alpha 1 der
		# nächsten Zahl überschreiben (dadurch fehlte die „2“).
		if tween != null and tween.is_valid():
			tween.kill()
		label.text = text
		label.pivot_offset = parent.size * 0.5
		label.scale = Vector2(0.55, 0.55)
		label.modulate.a = 1.0
		SFXManager.play("mg_go" if text == "Los!" else "mg_countdown")
		tween = label.create_tween()
		tween.set_parallel(true)
		tween.tween_property(label, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(label, "modulate:a", 0.0, 0.34).set_delay(0.28)
		await tree.create_timer(0.62).timeout
	if tween != null and tween.is_valid():
		tween.kill()
	if is_instance_valid(label):
		label.queue_free()
	if is_instance_valid(parent):
		on_done.call()
