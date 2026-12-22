class_name ChoiceFamilyHandler
extends LessonTaskHandler

## Aufgaben-Handler-Familie für: choice, audio, teach_fill, visual_choice, color_choice, learn_quiz

func build(task: Dictionary) -> void:
	var type_id = str(task.get("type", "choice")).to_lower()
	match type_id:
		"visual_choice":
			shell._build_visual_choice()
		"color_choice":
			shell._build_color_choice()
		"learn_quiz":
			shell._build_learn_quiz()
		"audio":
			shell._build_choice(shell._get_choices(), true)
		_:
			shell._build_choice(shell._get_choices(), false)


func _build_choice(options: Array, with_audio: bool) -> void:
	shell._add_centered(shell._make_choice_box(options, with_audio))


func _make_choice_box(options: Array, with_audio: bool) -> VBoxContainer:
	var box = VBoxContainer.new()
	box.custom_minimum_size = Vector2(560, 0)
	box.add_theme_constant_override("separation", 10)
	var audio_label = ""
	if with_audio:
		var animal_id = str(shell._task.get("animal", "")).strip_edges()
		var audio_path = str(shell._task.get("audio_path", shell._task.get("audio", ""))).strip_edges()
		var spoken_text = str(shell._task.get("spoken", "")).strip_edges()
		audio_label = str(shell._task.get("audio_label", "")).strip_edges()
		if audio_label.is_empty():
			if not animal_id.is_empty():
				audio_label = AnimalSounds.audio_label(animal_id)
			elif not audio_path.is_empty():
				audio_label = "Geräusch anhören"
			elif not spoken_text.is_empty():
				audio_label = shell._spoken_button_label(spoken_text)
			else:
				audio_label = "Anhören"
	else:
		var spoken_target = shell._spoken_target()
		if not spoken_target.is_empty():
			audio_label = shell._spoken_button_label(spoken_target)
	if not audio_label.is_empty():
		var audio_button = shell._make_wide_button(audio_label, FillTheme.TEAL_DEEP, FillTheme.WHITE)
		audio_button.icon = shell.SPEAKER_ICON
		FillTheme.apply_icon_filter(audio_button, shell.SPEAKER_ICON)
		audio_button.accessibility_name = audio_label
		audio_button.add_theme_color_override("icon_normal_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_hover_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_pressed_color", FillTheme.WHITE)
		audio_button.pressed.connect(shell._play_task_audio)
		shell._action_buttons.append(audio_button)
		box.add_child(audio_button)
	if shell._has_image_choices(options):
		var image_grid = GridContainer.new()
		image_grid.columns = clampi(options.size(), 1, 4)
		image_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		image_grid.add_theme_constant_override("h_separation", 12)
		image_grid.add_theme_constant_override("v_separation", 12)
		for option in options:
			var texture = shell._choice_image(option)
			var value_text = shell._choice_value(option)
			var label_text = shell._choice_label(option)
			var button = shell._make_image_button(texture, label_text)
			button.set_meta("value", value_text)
			button.pressed.connect(shell._on_choice_selected.bind(value_text, label_text))
			shell._choice_buttons.append(button)
			shell._action_buttons.append(button)
			image_grid.add_child(button)
		box.add_child(image_grid)
	elif shell._has_color_choices(options):
		var color_grid = GridContainer.new()
		color_grid.columns = clampi(options.size(), 1, 4)
		color_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		color_grid.add_theme_constant_override("h_separation", 12)
		color_grid.add_theme_constant_override("v_separation", 12)
		for option in options:
			var value_text = shell._choice_value(option)
			var label_text = shell._choice_label(option)
			var button = shell._make_swatch_button(option)
			button.set_meta("value", value_text)
			button.pressed.connect(shell._on_choice_selected.bind(value_text, label_text))
			shell._choice_buttons.append(button)
			shell._action_buttons.append(button)
			color_grid.add_child(button)
		box.add_child(color_grid)
	else:
		for option in options:
			var value_text = shell._choice_value(option)
			var label_text = shell._choice_label(option)
			var button = shell._make_wide_button(label_text, FillTheme.WHITE, FillTheme.INK)
			button.set_meta("value", value_text)
			button.pressed.connect(shell._on_choice_selected.bind(value_text, label_text))
			shell._choice_buttons.append(button)
			shell._action_buttons.append(button)
			box.add_child(button)
	shell._confirm_button = shell._make_confirm_button()
	var confirm_wrap = CenterContainer.new()
	confirm_wrap.add_child(shell._confirm_button)
	shell._action_buttons.append(shell._confirm_button)
	box.add_child(confirm_wrap)
	shell._refresh_choice_styles()
	return box


func _make_image_button(texture: Texture2D, label_text: String) -> Button:
	var button = Button.new()
	button.custom_minimum_size = Vector2(128, 130)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = label_text
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 20)
	if texture != null:
		var image = TextureRect.new()
		image.texture = texture
		FillTheme.apply_icon_filter(image, texture)
		image.anchor_left = 0.5
		image.anchor_top = 0.5
		image.anchor_right = 0.5
		image.anchor_bottom = 0.5
		image.offset_left = -48.0
		image.offset_top = -48.0
		image.offset_right = 48.0
		image.offset_bottom = 48.0
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(image)
	return button


func _has_image_choices(options: Array) -> bool:
	for option in options:
		if shell._choice_image(option) != null:
			return true
	return false


func _has_color_choices(options: Array) -> bool:
	for option in options:
		if not shell._choice_color(option).is_empty():
			return true
	return false


func _choice_color(choice: Variant) -> String:
	if choice is Dictionary:
		return str((choice as Dictionary).get("color", ""))
	return ""


func _make_swatch_button(choice: Variant) -> Button:
	var color_text = shell._choice_color(choice)
	var color = FillTheme.WHITE
	if not color_text.is_empty():
		color = Color.from_string(color_text, FillTheme.WHITE)
	var label_text = shell._choice_label(choice)
	var hide_label = false
	if choice is Dictionary:
		hide_label = bool((choice as Dictionary).get("hide_label", false))
	var button = Button.new()
	button.text = "" if hide_label else label_text
	button.custom_minimum_size = Vector2(140, 100)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = label_text
	button.set_meta("choice_color", color)
	var text_color = shell._contrast_text_color(color)
	FillTheme.apply_button_skin(button, color, text_color, 20)
	FillTheme.style_button_text(button, 20, text_color)
	return button


func _contrast_text_color(color: Color) -> Color:
	var luminance = color.r * 0.299 + color.g * 0.587 + color.b * 0.114
	return FillTheme.INK if luminance > 0.6 else FillTheme.WHITE


func _choice_value(choice: Variant) -> String:
	if choice is Dictionary:
		var data = choice as Dictionary
		return str(data.get("value", data.get("label", data.get("answer", ""))))
	return str(choice)


func _choice_label(choice: Variant) -> String:
	if choice is Dictionary:
		var data = choice as Dictionary
		return str(data.get("label", data.get("value", data.get("answer", ""))))
	return str(choice)


func _choice_image(choice: Variant) -> Texture2D:
	if choice is Dictionary:
		var data = choice as Dictionary
		var path = str(data.get("image", ""))
		if not path.is_empty() and ResourceLoader.exists(path):
			return load(path) as Texture2D
	return null


func _build_color_choice() -> void:
	var raw_options = shell._get_choices()
	if raw_options.is_empty():
		shell._build_choice(raw_options, false)
		return
	var box = shell._new_box(700.0)
	var spoken_target = shell._spoken_target()
	if not spoken_target.is_empty():
		var audio_label = shell._spoken_button_label(spoken_target)
		var audio_button = shell._make_wide_button(audio_label, FillTheme.TEAL_DEEP, FillTheme.WHITE)
		audio_button.icon = shell.SPEAKER_ICON
		FillTheme.apply_icon_filter(audio_button, shell.SPEAKER_ICON)
		audio_button.accessibility_name = audio_label
		audio_button.add_theme_color_override("icon_normal_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_hover_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_pressed_color", FillTheme.WHITE)
		audio_button.pressed.connect(shell._play_task_audio)
		shell._action_buttons.append(audio_button)
		box.add_child(audio_button)
	var grid = GridContainer.new()
	grid.columns = clampi(raw_options.size(), 2, 4)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	box.add_child(grid)
	var swatch_size = Vector2(170, 120) if raw_options.size() <= 4 else Vector2(140, 100)
	for raw in raw_options:
		var value_text = shell._choice_value(raw).strip_edges()
		var label_text = shell._choice_label(raw).strip_edges()
		if label_text.is_empty():
			label_text = value_text
		if value_text.is_empty():
			value_text = label_text.to_lower()
		var color = shell._color_choice_color(raw, label_text)
		var hide_label = false
		if raw is Dictionary:
			hide_label = bool((raw as Dictionary).get("hide_label", true))
		var button = Button.new()
		button.text = "" if hide_label else label_text
		button.custom_minimum_size = swatch_size
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.tooltip_text = label_text
		button.accessibility_name = label_text
		button.set_meta("value", value_text)
		var text_color = shell._contrast_text_color(color)
		FillTheme.apply_button_skin(button, color, text_color, 22)
		FillTheme.style_button_text(button, 22, text_color)
		var luminance = color.r * 0.299 + color.g * 0.587 + color.b * 0.114
		if luminance > 0.82:
			for state in ["normal", "hover", "pressed"]:
				var style = button.get_theme_stylebox(state) as StyleBoxFlat
				if style != null:
					style.border_color = Color("#C7D4D8")
					style.border_width_left = 2
					style.border_width_right = 2
					style.border_width_top = 2
					style.border_width_bottom = 2
		button.pressed.connect(shell._on_color_choice_pressed.bind(value_text))
		shell._action_buttons.append(button)
		grid.add_child(button)
	shell._add_centered(box)


func _color_choice_color(raw: Variant, label_text: String) -> Color:
	var color_text = shell._choice_color(raw).strip_edges()
	if not color_text.is_empty() and Color.html_is_valid(color_text):
		return Color.from_string(color_text, FillTheme.PALE_TEAL)
	var key = label_text.to_lower()
	var fallback = {
		"rot": "#E53935", "gelb": "#FDD835", "blau": "#1E88E5",
		"grün": "#43A047", "gruen": "#43A047", "orange": "#F28C00",
		"lila": "#8E44AD", "rosa": "#EC407A", "braun": "#8D6E63",
		"schwarz": "#263238", "weiß": "#FFFFFF", "weiss": "#FFFFFF",
		"türkis": "#1FB6C9", "tuerkis": "#1FB6C9", "grau": "#9E9E9E",
		"red": "#E53935", "yellow": "#FDD835", "blue": "#1E88E5",
		"green": "#43A047", "purple": "#8E44AD", "pink": "#EC407A",
		"brown": "#8D6E63", "black": "#263238", "white": "#FFFFFF",
		"grey": "#9E9E9E", "gray": "#9E9E9E",
	}
	if fallback.has(key):
		return Color.from_string(str(fallback[key]), FillTheme.PALE_TEAL)
	if Color.html_is_valid(label_text):
		return Color.from_string(label_text, FillTheme.PALE_TEAL)
	return FillTheme.PALE_TEAL


func _on_color_choice_pressed(value: String) -> void:
	if shell._input_locked:
		return
	SFXManager.play_click()
	shell._submit_answer(value)


func _build_visual_choice() -> void:
	var raw_options = shell._get_choices()
	if raw_options.is_empty():
		shell._build_choice(raw_options, false)
		return
	# Bei „Bilder + Auswahl“ sind die Icon-Gruppen das Bild; die Antworten
	# selbst sind Zahlen (bei Vergleichsaufgaben Wörter wie links/rechts).
	# Bilder oder Farbfelder als Antwortoptionen ergeben hier keinen Sinn und
	# werden deshalb auch bei alten/eigenen Aufgaben nur als Text angeboten.
	var options: Array = []
	for raw in raw_options:
		var value_text = shell._choice_value(raw).strip_edges()
		var label_text = shell._choice_label(raw).strip_edges()
		if label_text.is_empty():
			label_text = value_text
		if label_text.is_empty():
			continue
		options.append({"value": value_text, "label": label_text})
	if options.is_empty():
		shell._build_choice(options, false)
		return
	var box = shell._make_choice_box(options, false)
	box.custom_minimum_size = Vector2(maxf(box.custom_minimum_size.x, 700.0), 0)
	var visual = shell._make_visual_equation(false)
	var visual_card = visual.get("card", null) as Control
	if visual_card != null:
		box.add_child(visual_card)
		box.move_child(visual_card, 0)
	shell._add_centered(box)


func _make_visual_equation(show_question: bool) -> Dictionary:
	var icon_path = str(shell._task.get("icon", "res://assets/ui/icon_lemon.png"))
	var texture: Texture2D = null
	if ResourceLoader.exists(icon_path):
		texture = load(icon_path) as Texture2D
	if texture == null:
		texture = load("res://assets/ui/icon_lemon.png") as Texture2D
	var left_count = maxi(1, int(shell._task.get("left", 1)))
	var right_count = maxi(0, int(shell._task.get("right", 0)))
	var operation = str(shell._task.get("operator", "+")).strip_edges()
	var single_group = right_count <= 0 or operation.is_empty()
	var visual_card = PanelContainer.new()
	visual_card.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E6F8F8"), 20, 18, 12))
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	visual_card.add_child(row)
	row.add_child(shell._make_icon_group(texture, left_count, false))
	if not single_group:
		var operator_label = Label.new()
		operator_label.text = operation if operation == "+" or operation == "-" or operation == "?" else "?"
		operator_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(operator_label, 36, FillTheme.TEAL_DEEP)
		row.add_child(operator_label)
		row.add_child(shell._make_icon_group(texture, right_count, operation == "-"))
	var question_label: Label = null
	if show_question:
		var equals_label = Label.new()
		equals_label.text = "="
		equals_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(equals_label, 36, FillTheme.TEAL_DEEP)
		row.add_child(equals_label)
		question_label = Label.new()
		question_label.text = "?"
		question_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(question_label, 40, FillTheme.TEAL_DEEP)
		row.add_child(question_label)
	return {"card": visual_card, "question": question_label}


func _make_icon_group(texture: Texture2D, count: int, dimmed: bool) -> HBoxContainer:
	var group = HBoxContainer.new()
	group.alignment = BoxContainer.ALIGNMENT_CENTER
	group.add_theme_constant_override("separation", 6)
	var base_alpha = 0.4 if dimmed else 1.0
	for _index in count:
		var mark = Button.new()
		mark.flat = true
		mark.focus_mode = Control.FOCUS_NONE
		mark.toggle_mode = true
		mark.custom_minimum_size = Vector2(56, 56)
		mark.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mark.tooltip_text = "Antippen, um das Bild abzustreichen"
		mark.accessibility_name = "Bild abstreichen"
		var icon = TextureRect.new()
		icon.texture = texture
		FillTheme.apply_icon_filter(icon, texture)
		icon.anchor_right = 1.0
		icon.anchor_bottom = 1.0
		icon.offset_left = 4.0
		icon.offset_top = 4.0
		icon.offset_right = -4.0
		icon.offset_bottom = -4.0
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.modulate = Color(1, 1, 1, base_alpha)
		mark.add_child(icon)
		var strike = Line2D.new()
		strike.points = PackedVector2Array([Vector2(7, 49), Vector2(49, 7)])
		strike.width = 5.0
		strike.default_color = FillTheme.CORAL
		strike.antialiased = true
		strike.begin_cap_mode = Line2D.LINE_CAP_ROUND
		strike.end_cap_mode = Line2D.LINE_CAP_ROUND
		strike.visible = false
		mark.add_child(strike)
		mark.toggled.connect(func(pressed: bool) -> void:
			strike.visible = pressed
			icon.modulate = Color(1, 1, 1, 0.3 if pressed else base_alpha)
			SFXManager.play_click()
		)
		group.add_child(mark)
		shell._action_buttons.append(mark)
	return group


func _build_learn_quiz() -> void:
	shell._add_knowledge_button()
	shell._add_centered(shell._make_choice_box(shell._get_choices(), false))
