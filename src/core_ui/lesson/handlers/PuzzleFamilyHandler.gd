class_name PuzzleFamilyHandler
extends LessonTaskHandler

## Aufgaben-Handler-Familie für: puzzle

func build(task: Dictionary) -> void:
	shell._build_puzzle()


func _build_puzzle() -> void:
	var kind = str(shell._task.get("puzzle_kind", "")).to_lower()
	match kind:
		"number_house":
			shell._build_number_house()
		"missing_number":
			shell._build_missing_number()
		"clock_read":
			shell._build_clock_read()
		"number_trace":
			shell._build_trace()
		"sound_picture":
			shell._build_sound_picture()
		_:
			shell._build_choice(shell._get_choices(), false)


func _build_number_house() -> void:
	var roof = int(shell._task.get("roof", 10))
	var left = int(shell._task.get("left", 0))
	var right = int(shell._task.get("right", 0))
	var missing = str(shell._task.get("missing", "right")).to_lower()
	var box = VBoxContainer.new()
	box.custom_minimum_size = Vector2(500, 0)
	box.add_theme_constant_override("separation", 8)
	var house = NumberHouse.new()
	house.setup(roof, left, right, missing)
	house.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(house)
	shell._puzzle_blank_label = house.blank_label
	box.add_child(shell._make_puzzle_numpad())
	shell._add_centered(box)


func _build_missing_number() -> void:
	var equation: Array = shell._task.get("equation", [])
	if equation.is_empty():
		shell._build_numpad()
		return
	var box = VBoxContainer.new()
	box.custom_minimum_size = Vector2(520, 0)
	box.add_theme_constant_override("separation", 10)
	var card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E6F8F8"), 22, 16, 14))
	box.add_child(card)
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)
	for raw_token in equation:
		var token = str(raw_token)
		if token == "?":
			row.add_child(shell._make_puzzle_blank_card())
			continue
		var label = Label.new()
		label.text = token
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(label, 40, FillTheme.TEAL_DEEP)
		row.add_child(label)
	box.add_child(shell._make_puzzle_numpad())
	shell._add_centered(box)


func _make_puzzle_blank_card() -> PanelContainer:
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(76, 76)
	var style = FillTheme.rounded_style(Color("#FFF8D6"), 16, 8, 6)
	style.border_color = FillTheme.LEMON_DARK
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	panel.add_theme_stylebox_override("panel", style)
	var answer = Label.new()
	answer.text = "?"
	answer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	answer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	answer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(answer, 38, FillTheme.MUTED)
	panel.add_child(answer)
	shell._puzzle_blank_label = answer
	return panel


func _make_puzzle_numpad() -> HBoxContainer:
	var pad = shell.NUM_PAD_SCENE.instantiate() as NumpadUI
	pad.text_changed.connect(shell._on_text_changed)
	pad.submitted.connect(shell._on_input_submitted)
	shell._text_input = pad
	shell._numpad = pad
	shell._numpad_visual = null
	return shell._make_numpad_block(pad)


func _build_clock_read() -> void:
	var options = shell._get_choices()
	if options.is_empty():
		shell._build_choice(options, false)
		return
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 26)
	var clock_card = PanelContainer.new()
	clock_card.custom_minimum_size = Vector2(306, 306)
	var clock_style = FillTheme.rounded_style(Color.WHITE, 26, 0, 0)
	clock_style.border_color = FillTheme.BORDER_MUTED
	clock_style.border_width_left = 2
	clock_style.border_width_right = 2
	clock_style.border_width_top = 2
	clock_style.border_width_bottom = 2
	clock_card.add_theme_stylebox_override("panel", clock_style)
	var clock_wrap = CenterContainer.new()
	clock_card.add_child(clock_wrap)
	var face = ClockFace.new()
	face.custom_minimum_size = Vector2(280, 280)
	face.set_time(int(shell._task.get("clock_hour", 12)), int(shell._task.get("clock_minute", 0)))
	clock_wrap.add_child(face)
	row.add_child(clock_card)

	var side = VBoxContainer.new()
	side.custom_minimum_size = Vector2(400, 0)
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	side.add_theme_constant_override("separation", 12)
	var grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for option in options:
		var value_text = shell._choice_value(option)
		var label_text = shell._choice_label(option)
		var button = shell._make_wide_button(label_text, FillTheme.WHITE, FillTheme.INK)
		button.custom_minimum_size = Vector2(190, 64)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.set_meta("value", value_text)
		button.pressed.connect(shell._on_choice_selected.bind(value_text, label_text))
		shell._choice_buttons.append(button)
		shell._action_buttons.append(button)
		grid.add_child(button)
	side.add_child(grid)
	shell._confirm_button = shell._make_confirm_button()
	shell._confirm_button.custom_minimum_size = Vector2(0, 56)
	shell._confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell._action_buttons.append(shell._confirm_button)
	side.add_child(shell._confirm_button)
	row.add_child(side)
	shell._refresh_choice_styles()
	shell._add_centered(row)


func _build_sound_picture() -> void:
	var box = shell._make_drag_box(shell._get_choices())
	var sound_id = str(shell._task.get("animal", "")).strip_edges()
	var audio_button = shell._make_wide_button(AnimalSounds.audio_label(sound_id), FillTheme.TEAL_DEEP, FillTheme.WHITE)
	audio_button.icon = shell.SPEAKER_ICON
	FillTheme.apply_icon_filter(audio_button, shell.SPEAKER_ICON)
	audio_button.add_theme_color_override("icon_normal_color", FillTheme.WHITE)
	audio_button.add_theme_color_override("icon_hover_color", FillTheme.WHITE)
	audio_button.add_theme_color_override("icon_pressed_color", FillTheme.WHITE)
	audio_button.pressed.connect(shell._play_task_audio)
	shell._action_buttons.append(audio_button)
	box.add_child(audio_button)
	box.move_child(audio_button, 0)
	shell._add_centered(box)
