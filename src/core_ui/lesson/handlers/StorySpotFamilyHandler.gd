class_name StorySpotFamilyHandler
extends LessonTaskHandler

## Aufgaben-Handler-Familie für: story, spot_error

func build(task: Dictionary) -> void:
	var type_id = str(task.get("type", "choice")).to_lower()
	match type_id:
		"story":
			shell._build_story()
		"spot_error":
			shell._build_spot_error()


func _build_story() -> void:
	shell._story_cards.clear()
	shell._story_order.clear()
	shell._story_answers.clear()
	shell._story_choice_rows.clear()
	shell._story_questions = shell._task.get("questions", [])
	if not (shell._story_questions is Array):
		shell._story_questions = []
	var cards: Array = shell._task.get("cards", [])
	if cards.size() < 2:
		return
	var box = shell._new_box(620.0)
	shell._story_box = box
	var intro = Label.new()
	intro.text = "Tippe die Bilder in der richtigen Reihenfolge an."
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(intro, 18, FillTheme.MUTED, true)
	box.add_child(intro)
	var grid = GridContainer.new()
	grid.columns = clampi(cards.size(), 2, 3)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	box.add_child(grid)
	var order = range(cards.size())
	order.shuffle()
	for card_index in order:
		var card: Dictionary = cards[card_index]
		var value = str(card.get("value", card.get("label", "")))
		var label = str(card.get("label", value))
		var texture = shell._choice_image(card)
		var button = shell._make_tile_button(value, label, texture, Vector2(180, 130))
		button.add_theme_font_size_override("font_size", 18)
		var badge = Label.new()
		badge.position = Vector2(8, 4)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(badge, 20, FillTheme.TEAL_DEEP)
		button.add_child(badge)
		# shell._story_cards is filled in shuffled display order. Press handlers and
		# the order list must use that same index, not the original card index.
		var story_index = shell._story_cards.size()
		button.pressed.connect(shell._on_story_card_pressed.bind(story_index))
		shell._action_buttons.append(button)
		grid.add_child(button)
		shell._story_cards.append({"value": value, "label": label, "button": button, "badge": badge})
	var next_button = Button.new()
	next_button.text = "Weiter"
	next_button.custom_minimum_size = Vector2(210, 52)
	next_button.focus_mode = Control.FOCUS_ALL
	next_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(next_button, FillTheme.SUCCESS, FillTheme.WHITE, 20)
	FillTheme.style_button_text(next_button, 20, FillTheme.WHITE)
	next_button.disabled = true
	next_button.add_theme_color_override("font_disabled_color", FillTheme.MUTED)
	next_button.pressed.connect(shell._story_show_questions)
	shell._action_buttons.append(next_button)
	var next_wrap = CenterContainer.new()
	next_wrap.add_child(next_button)
	box.add_child(next_wrap)
	shell._story_phase = 0
	shell._add_centered(box)


func _on_story_card_pressed(card_index: int) -> void:
	if shell._input_locked or shell._story_phase != 0:
		return
	if shell._story_order.has(card_index):
		shell._story_order.erase(card_index)
	else:
		shell._story_order.append(card_index)
	SFXManager.play_click()
	shell._update_story_cards()


func _update_story_cards() -> void:
	var next_enabled = shell._story_order.size() == shell._story_cards.size()
	for index in shell._story_cards.size():
		var card: Dictionary = shell._story_cards[index]
		var position = shell._story_order.find(index)
		var badge = card.get("badge") as Label
		badge.text = str(position + 1) if position >= 0 else ""
		shell._highlight_tile(card.get("button") as Button, position >= 0)
	for button in shell._action_buttons:
		if is_instance_valid(button) and button.text == "Weiter":
			button.disabled = not next_enabled


func _story_show_questions() -> void:
	if shell._input_locked or shell._story_phase != 0 or shell._story_order.size() != shell._story_cards.size():
		return
	shell._story_phase = 1
	shell._clear_box(shell._story_box)
	var order_values: Array[String] = []
	for index in shell._story_order:
		order_values.append(str(shell._story_cards[index].get("value", "")))
	shell._story_answers.clear()
	for _index in shell._story_questions.size():
		shell._story_answers.append("")
	if shell._story_questions.is_empty():
		shell._submit_answer(">".join(order_values) + "|")
		return
	var scroller = VBoxContainer.new()
	scroller.add_theme_constant_override("separation", 10)
	for q_index in shell._story_questions.size():
		var question: Dictionary = shell._story_questions[q_index]
		var panel = PanelContainer.new()
		panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.PANEL_SOFT, 16, 12, 8))
		var content = VBoxContainer.new()
		content.add_theme_constant_override("separation", 6)
		panel.add_child(content)
		var prompt = Label.new()
		prompt.text = str(question.get("prompt", ""))
		prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(prompt, 17, FillTheme.INK, true)
		content.add_child(prompt)
		var buttons_row = HFlowContainer.new()
		buttons_row.add_theme_constant_override("h_separation", 8)
		buttons_row.add_theme_constant_override("v_separation", 6)
		content.add_child(buttons_row)
		var row_buttons: Array[Button] = []
		for choice in question.get("choices", []):
			var value = shell._choice_value(choice)
			var label = shell._choice_label(choice)
			var choice_button = shell._make_tile_button(value, label, shell._choice_image(choice), Vector2(150, 44))
			choice_button.add_theme_font_size_override("font_size", 15)
			choice_button.pressed.connect(shell._on_story_choice.bind(q_index, value, label))
			shell._action_buttons.append(choice_button)
			buttons_row.add_child(choice_button)
			row_buttons.append(choice_button)
		shell._story_choice_rows.append({"index": q_index, "answer": str(question.get("answer", "")), "buttons": row_buttons})
		scroller.add_child(panel)
	shell._story_box.add_child(scroller)
	shell._confirm_button = shell._make_confirm_button()
	shell._confirm_button.pressed.disconnect(shell._on_confirm_pressed)
	shell._confirm_button.pressed.connect(shell._on_story_submit)
	var wrap = CenterContainer.new()
	wrap.add_child(shell._confirm_button)
	shell._story_box.add_child(wrap)
	shell._action_buttons.append(shell._confirm_button)
	shell._story_answers.resize(shell._story_questions.size())
	shell._refresh_story_choices()


func _on_story_choice(question_index: int, value: String, label: String) -> void:
	if shell._input_locked or question_index < 0 or question_index >= shell._story_answers.size():
		return
	shell._story_answers[question_index] = value
	TTSManager.speak(label, shell._choice_language())
	SFXManager.play_click()
	shell._refresh_story_choices()


func _refresh_story_choices() -> void:
	var complete = shell._story_answers.size() > 0
	for row in shell._story_choice_rows:
		var index = int(row.get("index", -1))
		var selected = "" if index < 0 or index >= shell._story_answers.size() else shell._story_answers[index]
		for button in row.get("buttons", []):
			var value = str(button.get_meta("tile_value", ""))
			shell._highlight_tile(button as Button, value == selected)
		if selected.is_empty():
			complete = false
	if shell._confirm_button != null:
		shell._confirm_button.disabled = not complete


func _on_story_submit() -> void:
	if shell._input_locked:
		return
	var order_values: Array[String] = []
	for index in shell._story_order:
		order_values.append(str(shell._story_cards[index].get("value", "")))
	var answer = ">".join(order_values) + "|" + ">".join(shell._story_answers)
	shell._submit_answer(answer)


func _build_spot_error() -> void:
	shell._spot_selected = -1
	shell._spot_fix = ""
	var tokens: Array = shell._task.get("tokens", [])
	var fixes: Array = shell._task.get("fix_choices", [])
	if tokens.is_empty() or fixes.is_empty():
		return
	var box = shell._new_box(840.0)
	var token_flow = HFlowContainer.new()
	token_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	token_flow.add_theme_constant_override("h_separation", 6)
	token_flow.add_theme_constant_override("v_separation", 6)
	box.add_child(token_flow)
	for index in tokens.size():
		var token = str(tokens[index])
		var button = Button.new()
		button.text = token
		button.custom_minimum_size = Vector2(maxf(54.0, minf(210.0, token.length() * 14.0 + 26.0)), 46)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 14)
		FillTheme.style_button_text(button, 18, FillTheme.INK)
		button.set_meta("spot_token_index", index)
		button.pressed.connect(shell._on_spot_token_pressed.bind(index))
		shell._action_buttons.append(button)
		token_flow.add_child(button)
	var fix_label = Label.new()
	fix_label.text = "Was muss dort stehen?"
	FillTheme.style_label(fix_label, 16, FillTheme.MUTED, true)
	box.add_child(fix_label)
	var fix_flow = HFlowContainer.new()
	fix_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	fix_flow.add_theme_constant_override("h_separation", 8)
	for choice in fixes:
		var value = shell._choice_value(choice)
		var label = shell._choice_label(choice)
		var fix_button = shell._make_tile_button(value, label, shell._choice_image(choice), Vector2(150, 46))
		fix_button.add_theme_font_size_override("font_size", 16)
		fix_button.pressed.connect(shell._on_spot_fix_pressed.bind(value))
		shell._action_buttons.append(fix_button)
		fix_flow.add_child(fix_button)
	box.add_child(fix_flow)
	shell._confirm_button = shell._make_confirm_button()
	shell._confirm_button.disabled = true
	var wrap = CenterContainer.new()
	wrap.add_child(shell._confirm_button)
	box.add_child(wrap)
	shell._action_buttons.append(shell._confirm_button)
	shell._add_centered(box)


func _on_spot_token_pressed(index: int) -> void:
	if shell._input_locked:
		return
	shell._spot_selected = index
	SFXManager.play_click()
	for button in shell._action_buttons:
		if not is_instance_valid(button) or not button.has_meta("spot_token_index"):
			continue
		var token_index = int(button.get_meta("spot_token_index", -1))
		if token_index >= 0:
			shell._highlight_tile(button as Button, token_index == index)
	shell._update_spot_ready()


func _on_spot_fix_pressed(value: String) -> void:
	if shell._input_locked:
		return
	shell._spot_fix = value
	SFXManager.play_click()
	for button in shell._action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			shell._highlight_tile(button as Button, str(button.get_meta("tile_value", "")) == value)
	shell._update_spot_ready()


func _update_spot_ready() -> void:
	var ready = shell._spot_selected >= 0 and not shell._spot_fix.is_empty()
	shell._selected_value = "%d:%s" % [shell._spot_selected, shell._spot_fix] if ready else ""
	if shell._confirm_button != null:
		shell._confirm_button.disabled = not ready
