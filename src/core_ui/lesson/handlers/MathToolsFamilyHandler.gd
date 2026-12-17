class_name MathToolsFamilyHandler
extends LessonTaskHandler

## Aufgaben-Handler-Familie für: balance, bar_model, clock_set, money_pay, trace, tap_rhythm, experiment, scenario, source_check

func build(task: Dictionary) -> void:
	var type_id = str(task.get("type", "choice")).to_lower()
	match type_id:
		"balance":
			shell._build_balance()
		"bar_model":
			shell._build_bar_model()
		"clock_set":
			shell._build_clock_set()
		"money_pay":
			shell._build_money_pay()
		"trace":
			shell._build_trace()
		"tap_rhythm":
			shell._build_tap_rhythm()
		"experiment":
			shell._build_experiment()
		"scenario":
			shell._build_scenario()
		"source_check":
			shell._build_source_check()


func _build_balance() -> void:
	shell._balance_sum = 0
	shell._balance_placed.clear()
	var left = int(shell._task.get("left", 10))
	var weights: Array = shell._task.get("weights", [])
	if weights.is_empty():
		return
	var box = shell._new_box(620.0)
	var scale_row = HBoxContainer.new()
	scale_row.alignment = BoxContainer.ALIGNMENT_CENTER
	scale_row.add_theme_constant_override("separation", 18)
	box.add_child(scale_row)
	var left_panel = PanelContainer.new()
	left_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E6F8F8"), 20, 20, 12))
	var left_box = VBoxContainer.new()
	var left_title = Label.new()
	left_title.text = "Waage links"
	FillTheme.style_label(left_title, 15, FillTheme.MUTED, true)
	var left_value = Label.new()
	left_value.text = str(left)
	FillTheme.style_title(left_value, 42, FillTheme.TEAL_DEEP)
	left_box.add_child(left_title)
	left_box.add_child(left_value)
	left_panel.add_child(left_box)
	scale_row.add_child(left_panel)
	var equals = Label.new()
	equals.text = "="
	FillTheme.style_title(equals, 44, FillTheme.MUTED)
	scale_row.add_child(equals)
	var right_panel = PanelContainer.new()
	right_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFF7D6"), 20, 20, 12))
	var right_box = VBoxContainer.new()
	var right_title = Label.new()
	right_title.text = "Waage rechts"
	FillTheme.style_label(right_title, 15, FillTheme.MUTED, true)
	shell._balance_sum_label = Label.new()
	shell._balance_sum_label.text = "0"
	FillTheme.style_title(shell._balance_sum_label, 42, FillTheme.TEAL_DEEP)
	right_box.add_child(right_title)
	right_box.add_child(shell._balance_sum_label)
	shell._balance_flow = HFlowContainer.new()
	shell._balance_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	right_box.add_child(shell._balance_flow)
	right_panel.add_child(right_box)
	scale_row.add_child(right_panel)
	var tray = HFlowContainer.new()
	tray.alignment = FlowContainer.ALIGNMENT_CENTER
	tray.add_theme_constant_override("h_separation", 8)
	tray.add_theme_constant_override("v_separation", 8)
	box.add_child(tray)
	for weight in weights:
		var value = int(weight)
		if value <= 0:
			continue
		var button = shell._make_tile_button(str(value), str(value), null, Vector2(86, 50))
		button.pressed.connect(shell._on_balance_weight_pressed.bind(value))
		shell._action_buttons.append(button)
		tray.add_child(button)
	shell._confirm_button = shell._make_confirm_button()
	var wrap = CenterContainer.new()
	wrap.add_child(shell._confirm_button)
	box.add_child(wrap)
	shell._action_buttons.append(shell._confirm_button)
	shell._add_centered(box)


func _on_balance_weight_pressed(value: int) -> void:
	if shell._input_locked:
		return
	shell._balance_sum += value
	var chip = Button.new()
	chip.text = str(value)
	chip.custom_minimum_size = Vector2(54, 38)
	chip.focus_mode = Control.FOCUS_ALL
	chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(chip, FillTheme.WHITE, FillTheme.INK, 10)
	FillTheme.style_button_text(chip, 15, FillTheme.INK)
	chip.pressed.connect(shell._on_balance_chip_pressed.bind(chip))
	shell._action_buttons.append(chip)
	shell._balance_flow.add_child(chip)
	shell._balance_placed.append({"value": value, "button": chip})
	shell._balance_sum_label.text = str(shell._balance_sum)
	shell._selected_value = str(shell._balance_sum)
	shell._update_balance_confirm()
	SFXManager.play_click()


func _on_balance_chip_pressed(chip: Button) -> void:
	if shell._input_locked:
		return
	var index = -1
	for i in shell._balance_placed.size():
		if shell._balance_placed[i].get("button") == chip:
			index = i
			break
	if index < 0:
		return
	var entry: Dictionary = shell._balance_placed[index]
	var button = entry.get("button") as Button
	if is_instance_valid(button):
		button.queue_free()
	shell._balance_sum -= int(entry.get("value", 0))
	shell._balance_placed.remove_at(index)
	shell._balance_sum_label.text = str(shell._balance_sum)
	shell._selected_value = str(shell._balance_sum) if shell._balance_sum > 0 else ""
	shell._update_balance_confirm()
	SFXManager.play_click()


func _update_balance_confirm() -> void:
	if shell._confirm_button != null:
		shell._confirm_button.disabled = shell._balance_sum <= 0


func _on_balance_submit() -> void:
	if shell._balance_sum <= 0:
		return
	shell._submit_answer(str(shell._balance_sum))


func _build_bar_model() -> void:
	shell._bar_selected = ""
	var parts: Array = shell._task.get("parts", [])
	var total = int(shell._task.get("total", 0))
	var unknown = int(shell._task.get("unknown", -1))
	if parts.is_empty() or total <= 0:
		return
	var box = shell._new_box(620.0)
	var total_label = Label.new()
	total_label.text = "Ganzes: %d" % total
	FillTheme.style_label(total_label, 18, FillTheme.MUTED, true)
	box.add_child(total_label)
	var bar = HBoxContainer.new()
	bar.custom_minimum_size = Vector2(620, 74)
	bar.add_theme_constant_override("separation", 4)
	box.add_child(bar)
	for index in parts.size():
		var part = int(parts[index])
		var segment = PanelContainer.new()
		segment.custom_minimum_size = Vector2(maxf(44.0, 620.0 * float(part) / float(total)), 74)
		var color = Color("#E6F8F8") if index != unknown else Color("#FFF7D6")
		segment.add_theme_stylebox_override("panel", FillTheme.rounded_style(color, 12, 8, 8))
		var label = Label.new()
		label.text = "?" if index == unknown else str(part)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		FillTheme.style_title(label, 24, FillTheme.TEAL_DEEP)
		segment.add_child(label)
		bar.add_child(segment)
	var choices: Array = shell._task.get("choices", [])
	if choices.is_empty():
		return
	var flow = HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 10)
	box.add_child(flow)
	for choice in choices:
		var value = shell._choice_value(choice)
		var label = shell._choice_label(choice)
		var button = shell._make_tile_button(value, label, null, Vector2(110, 48))
		button.pressed.connect(shell._on_bar_choice_pressed.bind(value))
		shell._action_buttons.append(button)
		flow.add_child(button)
	shell._confirm_button = shell._make_confirm_button()
	var wrap = CenterContainer.new()
	wrap.add_child(shell._confirm_button)
	box.add_child(wrap)
	shell._action_buttons.append(shell._confirm_button)
	shell._add_centered(box)


func _on_bar_choice_pressed(value: String) -> void:
	if shell._input_locked:
		return
	shell._bar_selected = value
	shell._selected_value = value
	SFXManager.play_click()
	for button in shell._action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			shell._highlight_tile(button as Button, str(button.get_meta("tile_value", "")) == value)
	if shell._confirm_button != null:
		shell._confirm_button.disabled = false


func _build_clock_set() -> void:
	var box = shell._new_box(700.0)
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28)
	box.add_child(row)
	shell._clock_face = ClockFace.new()
	shell._clock_face.custom_minimum_size = Vector2(280, 280)
	shell._clock_face.set_show_24h(true)
	shell._clock_face.set_time(12, 0)
	row.add_child(shell._clock_face)
	var controls = VBoxContainer.new()
	controls.add_theme_constant_override("separation", 10)
	controls.custom_minimum_size = Vector2(320, 0)
	row.add_child(controls)
	shell._clock_hour_label = Label.new()
	shell._clock_hour_label.text = "Stunde: 12"
	FillTheme.style_label(shell._clock_hour_label, 16, FillTheme.MUTED, true)
	controls.add_child(shell._clock_hour_label)
	shell._clock_hour_slider = HSlider.new()
	shell._clock_hour_slider.min_value = 0
	shell._clock_hour_slider.max_value = 23
	shell._clock_hour_slider.step = 1
	shell._clock_hour_slider.value = 12
	shell._clock_hour_slider.custom_minimum_size = Vector2(300, 40)
	shell._clock_hour_slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	shell._clock_hour_slider.accessibility_name = "Stunde (0 bis 23)"
	FillTheme.style_slider(shell._clock_hour_slider)
	shell._extra_sliders.append(shell._clock_hour_slider)
	controls.add_child(shell._clock_hour_slider)
	shell._clock_minute_label = Label.new()
	shell._clock_minute_label.text = "Minute: 00"
	FillTheme.style_label(shell._clock_minute_label, 16, FillTheme.MUTED, true)
	controls.add_child(shell._clock_minute_label)
	shell._clock_minute_slider = HSlider.new()
	shell._clock_minute_slider.min_value = 0
	shell._clock_minute_slider.max_value = 55
	shell._clock_minute_slider.step = 5
	shell._clock_minute_slider.value = 0
	shell._clock_minute_slider.custom_minimum_size = Vector2(300, 40)
	shell._clock_minute_slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	shell._clock_minute_slider.accessibility_name = "Minute (5er-Schritte)"
	FillTheme.style_slider(shell._clock_minute_slider)
	shell._extra_sliders.append(shell._clock_minute_slider)
	controls.add_child(shell._clock_minute_slider)
	shell._clock_hour_slider.value_changed.connect(shell._update_clock_face)
	shell._clock_minute_slider.value_changed.connect(shell._update_clock_face)
	shell._confirm_button = shell._make_confirm_button()
	var wrap = CenterContainer.new()
	wrap.add_child(shell._confirm_button)
	box.add_child(wrap)
	shell._action_buttons.append(shell._confirm_button)
	shell._update_clock_face(0.0)
	shell._add_centered(box)


func _update_clock_face(_value: float) -> void:
	if shell._clock_face == null:
		return
	var hour = int(round(shell._clock_hour_slider.value))
	var minute = int(round(shell._clock_minute_slider.value))
	shell._clock_face.set_time(hour, minute)
	if shell._clock_hour_label != null:
		shell._clock_hour_label.text = "Stunde: %02d" % hour
	if shell._clock_minute_label != null:
		shell._clock_minute_label.text = "Minute: %02d" % minute
	shell._selected_value = "%02d:%02d" % [hour, minute]
	if shell._confirm_button != null:
		shell._confirm_button.disabled = false


func _build_money_pay() -> void:
	shell._money_paid = 0
	shell._money_placed.clear()
	shell._show_money_total = bool(shell._task.get("show_paid_total", true))
	var price = int(shell._task.get("price_cents", 0))
	var coins: Array = shell._task.get("coins", [])
	if price <= 0 or coins.is_empty():
		return
	var box = shell._new_box(700.0)
	var price_label = Label.new()
	price_label.text = "Preis: %s" % shell._format_cents(price)
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(price_label, 26, FillTheme.TEAL_DEEP)
	box.add_child(price_label)
	var paid_panel = PanelContainer.new()
	paid_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.PANEL_SOFT, 16, 14, 10))
	var paid_box = VBoxContainer.new()
	shell._money_label = Label.new()
	shell._money_label.text = "Bezahlt: 0 €" if shell._show_money_total else "Gelegte Münzen"
	shell._money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(shell._money_label, 18, FillTheme.INK, true)
	paid_box.add_child(shell._money_label)
	shell._money_flow = HFlowContainer.new()
	shell._money_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	paid_box.add_child(shell._money_flow)
	paid_panel.add_child(paid_box)
	box.add_child(paid_panel)
	var coin_flow = HFlowContainer.new()
	coin_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	coin_flow.add_theme_constant_override("h_separation", 8)
	box.add_child(coin_flow)
	for coin in coins:
		var value = int(coin)
		if value <= 0:
			continue
		var button = shell._make_tile_button(str(value), shell._format_cents(value), null, Vector2(100, 52))
		button.add_theme_font_size_override("font_size", 16)
		button.pressed.connect(shell._on_money_coin_pressed.bind(value))
		shell._action_buttons.append(button)
		coin_flow.add_child(button)
	var actions = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)
	var reset_button = Button.new()
	reset_button.text = "Zurücksetzen"
	reset_button.custom_minimum_size = Vector2(180, 50)
	reset_button.focus_mode = Control.FOCUS_ALL
	reset_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(reset_button, FillTheme.NEUTRAL_BG, FillTheme.INK, 16)
	FillTheme.style_button_text(reset_button, 16, FillTheme.INK)
	reset_button.pressed.connect(shell._reset_money_paid)
	shell._confirm_button = shell._make_confirm_button()
	actions.add_child(reset_button)
	actions.add_child(shell._confirm_button)
	shell._action_buttons.append(reset_button)
	shell._action_buttons.append(shell._confirm_button)
	box.add_child(actions)
	shell._add_centered(box)


func _on_money_coin_pressed(value: int) -> void:
	if shell._input_locked:
		return
	shell._money_paid += value
	var chip = Button.new()
	chip.text = shell._format_cents(value)
	chip.custom_minimum_size = Vector2(76, 38)
	chip.focus_mode = Control.FOCUS_ALL
	chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(chip, FillTheme.WHITE, FillTheme.INK, 10)
	FillTheme.style_button_text(chip, 13, FillTheme.INK)
	chip.pressed.connect(shell._on_money_chip_pressed.bind(chip))
	shell._action_buttons.append(chip)
	shell._money_flow.add_child(chip)
	shell._money_placed.append({"value": value, "button": chip})
	shell._update_money_label()
	shell._selected_value = str(shell._money_paid)
	shell._update_money_confirm()
	SFXManager.play_coin()


func _on_money_chip_pressed(chip: Button) -> void:
	if shell._input_locked:
		return
	var index = -1
	for i in shell._money_placed.size():
		if shell._money_placed[i].get("button") == chip:
			index = i
			break
	if index < 0:
		return
	var entry: Dictionary = shell._money_placed[index]
	var button = entry.get("button") as Button
	if is_instance_valid(button):
		button.queue_free()
	shell._money_paid -= int(entry.get("value", 0))
	shell._money_placed.remove_at(index)
	shell._update_money_label()
	shell._selected_value = str(shell._money_paid) if shell._money_paid > 0 else ""
	shell._update_money_confirm()
	SFXManager.play_click()


func _reset_money_paid() -> void:
	if shell._input_locked:
		return
	for entry in shell._money_placed:
		var button = entry.get("button") as Button
		if is_instance_valid(button):
			button.queue_free()
	shell._money_placed.clear()
	shell._money_paid = 0
	shell._update_money_label()
	shell._selected_value = ""
	shell._update_money_confirm()
	SFXManager.play_click()


func _update_money_confirm() -> void:
	if shell._confirm_button != null:
		shell._confirm_button.disabled = shell._money_paid <= 0


func _update_money_label() -> void:
	if shell._money_label == null:
		return
	if shell._show_money_total:
		shell._money_label.text = "Bezahlt: %s" % shell._format_cents(shell._money_paid)
	else:
		shell._money_label.text = "Gelegte Münzen"


func _format_cents(cents: int) -> String:
	if cents % 100 == 0:
		return "%d €" % (cents / 100)
	return "%d,%02d €" % [cents / 100, cents % 100]


func _build_trace() -> void:
	shell._trace_canvas = null
	var glyph = str(shell._task.get("glyph", "")).strip_edges()
	var waypoints: Array = shell._task.get("waypoints", [])
	if glyph.is_empty():
		return
	var box = shell._new_box(520.0)
	var frame = Control.new()
	frame.custom_minimum_size = Vector2(320, 320)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var guide = Label.new()
	guide.text = glyph
	guide.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	guide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(guide, 210, FillTheme.PALE_TEAL)
	frame.add_child(guide)
	var canvas = TraceCanvas.new()
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.setup(waypoints, float(shell._task.get("trace_tolerance", 0.22)))
	frame.add_child(canvas)
	shell._trace_canvas = canvas
	var trace_panel = PanelContainer.new()
	var trace_style = FillTheme.rounded_style(Color("#FFFFFF"), 22, 12, 12)
	trace_style.border_color = FillTheme.BORDER_MUTED
	trace_style.border_width_left = 2
	trace_style.border_width_right = 2
	trace_style.border_width_top = 2
	trace_style.border_width_bottom = 2
	trace_panel.add_theme_stylebox_override("panel", trace_style)
	trace_panel.add_child(frame)
	box.add_child(trace_panel)
	shell._trace_status = Label.new()
	shell._trace_status.text = "Zeichne über die graue Linie – du musst nicht perfekt sein."
	shell._trace_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	shell._trace_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shell._trace_status.custom_minimum_size = Vector2(500, 0)
	FillTheme.style_label(shell._trace_status, 15, FillTheme.MUTED, false)
	box.add_child(shell._trace_status)
	var actions = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)
	var clear_button = Button.new()
	clear_button.text = "Löschen"
	clear_button.custom_minimum_size = Vector2(160, 50)
	clear_button.focus_mode = Control.FOCUS_ALL
	clear_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(clear_button, FillTheme.NEUTRAL_BG, FillTheme.INK, 16)
	FillTheme.style_button_text(clear_button, 16, FillTheme.INK)
	clear_button.pressed.connect(shell._on_trace_clear)
	var done_button = Button.new()
	done_button.text = "Fertig"
	done_button.custom_minimum_size = Vector2(160, 50)
	done_button.focus_mode = Control.FOCUS_ALL
	done_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(done_button, FillTheme.SUCCESS, FillTheme.WHITE, 16)
	FillTheme.style_button_text(done_button, 16, FillTheme.WHITE)
	done_button.pressed.connect(shell._on_trace_done)
	actions.add_child(clear_button)
	actions.add_child(done_button)
	shell._action_buttons.append(clear_button)
	shell._action_buttons.append(done_button)
	box.add_child(actions)
	shell._add_centered(box)


func _on_trace_clear() -> void:
	if shell._input_locked or shell._trace_canvas == null:
		return
	shell._trace_canvas.clear_strokes()
	if shell._trace_status != null:
		shell._trace_status.text = "Zeichne über die graue Linie – du musst nicht perfekt sein."
	SFXManager.play_click()


func _on_trace_done() -> void:
	if shell._input_locked or shell._trace_canvas == null:
		return
	var glyph = str(shell._task.get("glyph", ""))
	var coverage = shell._trace_canvas.coverage()
	var threshold = clampf(float(shell._task.get("min_coverage", 0.45)), 0.35, 0.6)
	if shell._trace_canvas.has_ink() and coverage >= threshold:
		shell._submit_answer(glyph)
		return
	SFXManager.play_error()
	if shell._trace_status != null:
		shell._trace_status.text = "Fast! Spure die graue Linie noch etwas weiter nach."
		shell._trace_status.add_theme_color_override("font_color", FillTheme.ORANGE)


func _build_tap_rhythm() -> void:
	shell._rhythm_count = 0
	shell._rhythm_target = int(shell._task.get("taps", 1))
	var box = shell._new_box(560.0)
	var dots = HBoxContainer.new()
	dots.alignment = BoxContainer.ALIGNMENT_CENTER
	dots.add_theme_constant_override("separation", 10)
	dots.custom_minimum_size = Vector2(0, 46)
	box.add_child(dots)
	var tap_button = Button.new()
	tap_button.text = "Klopfen"
	tap_button.custom_minimum_size = Vector2(280, 120)
	tap_button.focus_mode = Control.FOCUS_ALL
	tap_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(tap_button, FillTheme.TEAL, FillTheme.WHITE, 28)
	FillTheme.style_button_text(tap_button, 30, FillTheme.WHITE)
	tap_button.pressed.connect(shell._on_rhythm_tap.bind(dots))
	shell._action_buttons.append(tap_button)
	var wrap = CenterContainer.new()
	wrap.add_child(tap_button)
	box.add_child(wrap)
	shell._rhythm_timer = Timer.new()
	shell._rhythm_timer.one_shot = true
	shell._rhythm_timer.wait_time = 1.2
	shell._rhythm_timer.timeout.connect(shell._finish_rhythm)
	box.add_child(shell._rhythm_timer)
	shell._add_centered(box)


func _on_rhythm_tap(dots: HBoxContainer) -> void:
	if shell._input_locked:
		return
	shell._rhythm_count += 1
	SFXManager.play_click()
	var dot = PanelContainer.new()
	dot.custom_minimum_size = Vector2(34, 34)
	dot.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.TEAL, 17, 0, 0))
	dots.add_child(dot)
	if shell._rhythm_timer != null:
		shell._rhythm_timer.start()


func _finish_rhythm() -> void:
	if shell._input_locked:
		return
	if shell._rhythm_count == shell._rhythm_target and shell._rhythm_target > 0:
		shell._submit_answer(str(shell._rhythm_target))
	else:
		SFXManager.play_error()
		shell._submit_answer("__wrong__")


func _build_experiment() -> void:
	shell._experiment_predict = ""
	shell._experiment_explain = ""
	var box = shell._new_box(700.0)
	shell._experiment_box = box
	var predict_label = Label.new()
	predict_label.text = "Was vermutest du?"
	FillTheme.style_label(predict_label, 17, FillTheme.MUTED, true)
	box.add_child(predict_label)
	var predict_flow = HFlowContainer.new()
	predict_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	predict_flow.add_theme_constant_override("h_separation", 10)
	box.add_child(predict_flow)
	for choice in shell._task.get("predict_choices", []):
		var value = shell._choice_value(choice)
		var label = shell._choice_label(choice)
		var button = shell._make_tile_button(value, label, null, Vector2(180, 48))
		button.add_theme_font_size_override("font_size", 16)
		button.pressed.connect(shell._on_experiment_predict.bind(value))
		shell._action_buttons.append(button)
		predict_flow.add_child(button)
	var observation = str(shell._task.get("observation", "")).strip_edges()
	if not observation.is_empty():
		shell._experiment_observation_label = Label.new()
		shell._experiment_observation_label.text = "Beobachtung: " + observation
		shell._experiment_observation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		shell._experiment_observation_label.visible = false
		FillTheme.style_label(shell._experiment_observation_label, 17, FillTheme.TEAL_DEEP, true)
		box.add_child(shell._experiment_observation_label)
	shell._experiment_explain_host = VBoxContainer.new()
	shell._experiment_explain_host.add_theme_constant_override("separation", 6)
	shell._experiment_explain_host.visible = false
	box.add_child(shell._experiment_explain_host)
	var explain_label = Label.new()
	explain_label.text = "Warum ist das so?"
	FillTheme.style_label(explain_label, 17, FillTheme.MUTED, true)
	shell._experiment_explain_host.add_child(explain_label)
	var explain_flow = HFlowContainer.new()
	explain_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	explain_flow.add_theme_constant_override("h_separation", 10)
	shell._experiment_explain_host.add_child(explain_flow)
	for choice in shell._task.get("explain_choices", []):
		var value = shell._choice_value(choice)
		var label = shell._choice_label(choice)
		var button = shell._make_tile_button(value, label, null, Vector2(210, 48))
		button.add_theme_font_size_override("font_size", 15)
		button.pressed.connect(shell._on_experiment_explain.bind(value))
		shell._action_buttons.append(button)
		explain_flow.add_child(button)
	shell._experiment_confirm = shell._make_confirm_button()
	shell._experiment_confirm.pressed.disconnect(shell._on_confirm_pressed)
	shell._experiment_confirm.pressed.connect(shell._on_experiment_submit)
	var wrap = CenterContainer.new()
	wrap.add_child(shell._experiment_confirm)
	box.add_child(wrap)
	shell._action_buttons.append(shell._experiment_confirm)
	shell._add_centered(box)


func _on_experiment_predict(value: String) -> void:
	if shell._input_locked:
		return
	shell._experiment_predict = value
	if shell._experiment_observation_label != null:
		shell._experiment_observation_label.visible = true
	if shell._experiment_explain_host != null:
		shell._experiment_explain_host.visible = true
	SFXManager.play_click()
	for button in shell._action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			shell._highlight_tile(button as Button, str(button.get_meta("tile_value", "")) == value)
	shell._update_experiment_ready()


func _on_experiment_explain(value: String) -> void:
	if shell._input_locked:
		return
	shell._experiment_explain = value
	SFXManager.play_click()
	for button in shell._action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			shell._highlight_tile(button as Button, str(button.get_meta("tile_value", "")) == value)
	shell._update_experiment_ready()


func _update_experiment_ready() -> void:
	if shell._experiment_confirm != null:
		shell._experiment_confirm.disabled = shell._experiment_predict.is_empty() or shell._experiment_explain.is_empty()


func _on_experiment_submit() -> void:
	if shell._experiment_predict.is_empty() or shell._experiment_explain.is_empty():
		return
	shell._submit_answer("%s|%s" % [shell._experiment_predict, shell._experiment_explain])


func _build_scenario() -> void:
	shell._scenario_steps = shell._task.get("steps", [])
	shell._scenario_index = 0
	shell._scenario_answers.clear()
	shell._scenario_selected = ""
	shell._scenario_selected_label = ""
	shell._scenario_choice_buttons.clear()
	if shell._scenario_steps.is_empty():
		return
	var box = shell._new_box(620.0)
	shell._scenario_box = box
	shell._add_centered(box)
	shell._show_scenario_step()


func _show_scenario_step() -> void:
	shell._clear_box(shell._scenario_box)
	shell._scenario_selected = ""
	shell._scenario_selected_label = ""
	shell._scenario_choice_buttons.clear()
	shell._scenario_continue = null
	if shell._scenario_index >= shell._scenario_steps.size():
		return
	var step: Dictionary = shell._scenario_steps[shell._scenario_index]
	var prompt = Label.new()
	prompt.text = str(step.get("prompt", ""))
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(prompt, 19, FillTheme.INK)
	shell._scenario_box.add_child(prompt)
	var choices: Array = step.get("choices", [])
	var flow = VBoxContainer.new()
	flow.add_theme_constant_override("separation", 8)
	shell._scenario_box.add_child(flow)
	for choice in choices:
		var value = shell._choice_value(choice)
		var label = shell._choice_label(choice)
		var button = shell._make_wide_button(label, FillTheme.WHITE, FillTheme.INK)
		button.custom_minimum_size = Vector2(700, 50)
		button.pressed.connect(shell._on_scenario_choice.bind(value, label, button))
		shell._action_buttons.append(button)
		shell._scenario_choice_buttons.append(button)
		flow.add_child(button)
	var continue_wrap = CenterContainer.new()
	shell._scenario_continue = shell._make_wide_button(
		"Prüfen" if shell._scenario_index + 1 >= shell._scenario_steps.size() else "Weiter",
		FillTheme.TEAL_STRONG,
		FillTheme.WHITE
	)
	shell._scenario_continue.custom_minimum_size = Vector2(700, 54)
	shell._scenario_continue.disabled = true
	shell._scenario_continue.pressed.connect(shell._on_scenario_continue)
	shell._action_buttons.append(shell._scenario_continue)
	continue_wrap.add_child(shell._scenario_continue)
	shell._scenario_box.add_child(continue_wrap)
	var counter = Label.new()
	counter.text = "Schritt %d von %d" % [shell._scenario_index + 1, shell._scenario_steps.size()]
	FillTheme.style_label(counter, 13, FillTheme.MUTED, false)
	shell._scenario_box.add_child(counter)


func _on_scenario_choice(value: String, label: String, button: Button) -> void:
	if shell._input_locked:
		return
	shell._scenario_selected = value
	shell._scenario_selected_label = label
	SFXManager.play_click()
	TTSManager.speak(label, shell._choice_language())
	for choice_button in shell._scenario_choice_buttons:
		if is_instance_valid(choice_button):
			shell._highlight_tile(choice_button, choice_button == button)
	if shell._scenario_continue != null:
		shell._scenario_continue.disabled = false


func _on_scenario_continue() -> void:
	if shell._input_locked or shell._scenario_selected.is_empty():
		return
	SFXManager.play_click()
	shell._scenario_answers.append(shell._scenario_selected)
	shell._scenario_index += 1
	if shell._scenario_index >= shell._scenario_steps.size():
		shell._submit_answer("|".join(shell._scenario_answers))
		return
	shell._show_scenario_step()


func _build_source_check() -> void:
	shell._source_selected.clear()
	var box = shell._new_box(620.0)
	var claim = Label.new()
	claim.text = "Behauptung: " + str(shell._task.get("claim", ""))
	claim.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(claim, 19, FillTheme.INK)
	box.add_child(claim)
	var source = Label.new()
	source.text = "Quelle: " + str(shell._task.get("source", ""))
	source.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(source, 16, FillTheme.MUTED, false)
	box.add_child(source)
	var hint = Label.new()
	hint.text = "Was muss man prüfen? Wähle alle passenden Punkte."
	FillTheme.style_label(hint, 16, FillTheme.MUTED, true)
	box.add_child(hint)
	var flow = VBoxContainer.new()
	flow.add_theme_constant_override("separation", 8)
	box.add_child(flow)
	for criterion in shell._task.get("criteria", []):
		var value = str((criterion as Dictionary).get("id", ""))
		var label = str((criterion as Dictionary).get("label", value))
		var button = shell._make_tile_button(value, label, null, Vector2(600, 46))
		button.toggle_mode = true
		button.pressed.connect(shell._on_source_toggle.bind(value))
		shell._action_buttons.append(button)
		flow.add_child(button)
	shell._confirm_button = shell._make_confirm_button()
	var wrap = CenterContainer.new()
	wrap.add_child(shell._confirm_button)
	box.add_child(wrap)
	shell._action_buttons.append(shell._confirm_button)
	shell._add_centered(box)


func _on_source_toggle(value: String) -> void:
	if shell._input_locked:
		return
	if shell._source_selected.has(value):
		shell._source_selected.erase(value)
	else:
		shell._source_selected.append(value)
	SFXManager.play_click()
	for button in shell._action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			var selected = shell._source_selected.has(str(button.get_meta("tile_value", "")))
			shell._highlight_tile(button as Button, selected)
	if shell._confirm_button != null:
		shell._confirm_button.disabled = shell._source_selected.is_empty()
	var sorted_selection = shell._source_selected.duplicate()
	sorted_selection.sort()
	shell._selected_value = "|".join(sorted_selection)
