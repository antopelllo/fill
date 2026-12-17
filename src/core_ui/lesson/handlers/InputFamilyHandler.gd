class_name InputFamilyHandler
extends LessonTaskHandler

## Aufgaben-Handler-Familie für: numpad, visual_numpad, dictation, keyboard

func build(task: Dictionary) -> void:
	var type_id = str(task.get("type", "choice")).to_lower()
	match type_id:
		"numpad":
			shell._build_numpad()
		"visual_numpad":
			shell._build_visual_numpad()
		_:
			shell._build_keyboard()


func _build_numpad() -> void:
	var pad = shell.NUM_PAD_SCENE.instantiate() as NumpadUI
	pad.text_changed.connect(shell._on_text_changed)
	pad.submitted.connect(shell._on_input_submitted)
	shell._text_input = pad
	shell._numpad = pad
	shell._numpad_visual = null
	shell.input_host.add_child(shell._make_numpad_block(pad))


func _build_keyboard() -> void:
	var key_size = 60
	if shell.size.y < 520.0:
		key_size = 32
	elif shell.size.y < 600.0:
		key_size = 34
	elif shell.size.y < 660.0:
		key_size = 36
	elif shell.size.y < 700.0:
		key_size = 40
	if shell.size.x < 900.0:
		key_size = mini(key_size, 34)
	elif shell.size.x < 1100.0:
		key_size = mini(key_size, 36)
	var compact = key_size <= 44
	var row_sep = 3 if key_size <= 44 else 4
	var keyboard_height = 4 * key_size + 3 * row_sep + 8
	var keyboard = shell.KEYBOARD_SCENE.instantiate() as FullKeyboardUI
	keyboard.configure(str(shell._task.get("keyboard_layout", "de")), int(shell._task.get("max_length", 24)), key_size)
	keyboard.custom_minimum_size = Vector2(keyboard.preferred_width(), keyboard_height)
	keyboard.text_changed.connect(shell._on_text_changed)
	keyboard.submitted.connect(shell._on_input_submitted)
	shell._text_input = keyboard
	var holder = HBoxContainer.new()
	holder.name = "KeyboardHolder"
	holder.custom_minimum_size = Vector2(0, keyboard_height)
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_theme_constant_override("separation", 12 if compact else 16)
	keyboard.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	keyboard.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.add_child(keyboard)
	var check = shell._make_check_button(keyboard.submit)
	check.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	check.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if key_size >= 56:
		check.custom_minimum_size = Vector2(180, 200)
	elif key_size >= 52:
		check.custom_minimum_size = Vector2(160, 160)
	elif key_size <= 32:
		check.custom_minimum_size = Vector2(130, 100)
	elif key_size <= 38:
		check.custom_minimum_size = Vector2(140, 110)
	else:
		check.custom_minimum_size = Vector2(150, 120)
	holder.add_child(check)
	shell.input_host.add_child(holder)


func _build_visual_numpad() -> void:
	var visual = shell._make_visual_equation(true)
	var box = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	var visual_card = visual.get("card", null) as Control
	if visual_card != null:
		box.add_child(visual_card)
	shell._visual_answer_label = visual.get("question", null) as Label
	var pad = shell.NUM_PAD_SCENE.instantiate() as NumpadUI
	pad.text_changed.connect(shell._on_text_changed)
	pad.submitted.connect(shell._on_input_submitted)
	shell._text_input = pad
	shell._numpad = pad
	box.add_child(shell._make_numpad_block(pad))
	shell.input_host.add_child(box)
	shell._numpad_visual = visual_card
