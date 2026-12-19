class_name TaskPreviewPanel
extends PanelContainer

signal hide_requested

var host: VBoxContainer
var solution: Label
var _signature := ""
var _subject_id := ""


func _init() -> void:
	custom_minimum_size = Vector2(0, 320)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#EAF6F7"), 18, 10, 10))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6)
	box.add_child(head)
	var title := Label.new()
	title.text = "Vorschau"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	FillTheme.style_title(title, 18, FillTheme.TEAL_DEEP)
	head.add_child(title)
	var hide := Button.new()
	hide.text = "Ausblenden"
	hide.custom_minimum_size = Vector2(0, 34)
	hide.focus_mode = Control.FOCUS_ALL
	hide.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(hide, FillTheme.SOFT_TEAL, FillTheme.TEAL_DEEP, 12)
	FillTheme.style_button_text(hide, 13, FillTheme.TEAL_DEEP)
	hide.pressed.connect(func() -> void: hide_requested.emit())
	head.add_child(hide)
	var scroll := TouchScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	host = VBoxContainer.new()
	host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host.add_theme_constant_override("separation", 6)
	scroll.add_child(host)
	solution = Label.new()
	solution.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(solution, 13, FillTheme.TEAL_DEEP, true)
	box.add_child(solution)
	show_placeholder()


func refresh(task: Dictionary, form_error: String, subject_id: String) -> void:
	_subject_id = subject_id
	if task.is_empty():
		clear()
		var problem := Label.new()
		problem.text = "Vorschau: " + (form_error if not form_error.is_empty() else "Bitte Felder ausfüllen.")
		problem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(problem, 14, FillTheme.ORANGE, false)
		host.add_child(problem)
		if solution != null:
			solution.text = ""
		_signature = ""
		return
	var signature := JSON.stringify(task)
	if signature == _signature:
		return
	_signature = signature
	clear()
	add_prompt(task)
	var type_id := str(task.get("type", "choice"))
	match type_id:
		"color_choice":
			color_choices(task)
		"choice", "audio", "drag", "teach_fill", "visual_choice":
			add_choices(task)
		"learn_quiz":
			preview_learn_quiz(task)
		"puzzle":
			preview_puzzle(task)
		"size_tap":
			preview_size_tap(task)
		"clock_set":
			preview_clock_set(task)
		"trace":
			preview_trace(task)
		"place_parts":
			preview_place_parts(task)
		"order":
			var tiles: Variant = task.get("tiles", [])
			add_text("Reihenfolge: " + preview_join_array(tiles))
		"drag_count":
			add_text("Mengen ziehen: %d Teile" % int(task.get("available", 0)))
		"match_pairs", "memory":
			var pairs: Variant = task.get("pairs", [])
			add_text("Paare: %d" % ((pairs as Array).size() if pairs is Array else 0))
		"sort_bins":
			var bins: Variant = task.get("bins", [])
			add_text("Körbe: " + preview_join_array(bins, "label"))
		"story":
			var cards: Variant = task.get("cards", [])
			add_text("Geschichte: %d Karten" % ((cards as Array).size() if cards is Array else 0))
		"spot_error":
			add_text("Fehler finden: " + preview_join_array(task.get("tokens", []), "", " "))
		"scenario":
			var steps: Variant = task.get("steps", [])
			add_text("Alltagssituation: %d Schritte" % ((steps as Array).size() if steps is Array else 0))
		"source_check":
			add_text("Quelle prüfen: " + str(task.get("claim", "")))
		"experiment":
			add_text("Vermutung: " + str(task.get("predict_answer", "")))
		"number_line":
			add_text("Zahlenstrahl: %d bis %d" % [int(task.get("min", 0)), int(task.get("max", 0))])
		"balance":
			add_text("Waage: links %d" % int(task.get("left", 0)))
		"bar_model":
			add_text("Streifenmodell: " + preview_join_array(task.get("parts", []), "", " + "))
		"money_pay":
			add_text("Bezahlen: %d,%02d €" % [int(task.get("price_cents", 0)) / 100, int(task.get("price_cents", 0)) % 100])
		"dictation":
			add_text("Diktat: Wort hören und schreiben")
		"keyboard":
			add_text("Freie Eingabe mit der Kinder-Tastatur")
		"numpad", "visual_numpad":
			add_text("Antwort mit dem Zahlenblock")
		"code":
			add_text("FillCode: 5×5-Feld")
		_:
			add_text(TaskDefaults.type_label(type_id))
	if bool(task.get("scratchpad", false)):
		add_text("Mit Notizblatt: Kästchenpapier, Stift, Radieren, Löschen", FillTheme.TEAL_DEEP, 13)
	var answer := str(task.get("answer", "")).strip_edges()
	if answer.is_empty():
		answer = TaskAnswerCalculator.compute_answer(task, _subject_id)
	if solution != null:
		solution.text = "Lösung: " + preview_solution_text(task, answer)


func show_placeholder() -> void:
	if host == null:
		return
	clear()
	var label := Label.new()
	label.text = "Wähle eine Aufgabe zum Bearbeiten – hier erscheint die Vorschau."
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(label, 14, FillTheme.MUTED, false)
	host.add_child(label)
	if solution != null:
		solution.text = ""
	_signature = ""


func clear() -> void:
	if host == null:
		return
	for child in host.get_children():
		host.remove_child(child)
		child.queue_free()


func preview_learn_quiz(task: Dictionary) -> void:
	var facts := TaskDefaults.learn_quiz_facts(task)
	var title_text := str(task.get("info_title", "")).strip_edges()
	if title_text.is_empty():
		title_text = "Wissen"
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFF8DE"), 14, 10, 8))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var title := Label.new()
	title.text = title_text
	FillTheme.style_title(title, 14, FillTheme.TEAL_DEEP)
	box.add_child(title)
	if facts.is_empty():
		var empty := Label.new()
		empty.text = "Noch keine Merksätze eingetragen."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(empty, 13, FillTheme.ORANGE, false)
		box.add_child(empty)
	else:
		for fact in facts:
			var fact_label := Label.new()
			fact_label.text = "• " + fact
			fact_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			FillTheme.style_label(fact_label, 13, FillTheme.INK, false)
			box.add_child(fact_label)
		var listen := Button.new()
		listen.text = "🔊 Merksätze anhören"
		listen.custom_minimum_size = Vector2(0, 38)
		listen.focus_mode = Control.FOCUS_ALL
		listen.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		listen.tooltip_text = "Merksätze vorlesen"
		FillTheme.apply_button_skin(listen, FillTheme.SOFT_TEAL, FillTheme.TEAL_DEEP, 12)
		FillTheme.style_button_text(listen, 14, FillTheme.TEAL_DEEP)
		listen.pressed.connect(func() -> void:
			TTSManager.speak(" ".join(facts), "en" if _subject_id == "fill_english" else "de")
		)
		box.add_child(listen)
	host.add_child(panel)
	add_choices(task)


func preview_solution_text(task: Dictionary, answer: String) -> String:
	if answer.is_empty():
		return "noch offen"
	var type_id := str(task.get("type", ""))
	if type_id == "spot_error":
		var parts := answer.split(":", true, 1)
		if parts.size() == 2 and str(parts[0]).is_valid_int():
			return "Wort %d → %s" % [int(parts[0]) + 1, str(parts[1])]
	if type_id == "place_parts" or type_id == "sort_bins":
		return answer.replace("|", " · ").replace(":", ": ")
	return answer


func add_prompt(task: Dictionary) -> void:
	var prompt := str(task.get("prompt", "")).strip_edges()
	var label := Label.new()
	label.text = prompt if not prompt.is_empty() else "(Aufgabentext fehlt)"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(label, 17, FillTheme.INK)
	host.add_child(label)
	var image_path := str(task.get("prompt_image", "")).strip_edges()
	if image_path.is_empty() or not ResourceLoader.exists(image_path):
		return
	var texture := load(image_path)
	if texture is Texture2D:
		var image := TextureRect.new()
		image.texture = texture as Texture2D
		FillTheme.apply_icon_filter(image, texture as Texture2D)
		image.custom_minimum_size = Vector2(120, 120)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(image)


func add_text(text: String, color: Color = FillTheme.MUTED, font_size: int = 14) -> void:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(label, font_size, color, false)
	host.add_child(label)


func preview_join_array(values: Variant, key: String = "", separator: String = ", ") -> String:
	if not (values is Array):
		return ""
	var parts: Array[String] = []
	for raw in (values as Array):
		if raw is Dictionary and not key.is_empty():
			parts.append(str((raw as Dictionary).get(key, "")))
		elif raw is Dictionary:
			parts.append(str((raw as Dictionary).get("value", (raw as Dictionary).get("label", ""))))
		else:
			parts.append(str(raw))
	return separator.join(parts)


func color_choices(task: Dictionary) -> void:
	var choices_value: Variant = task.get("choices", [])
	if not (choices_value is Array) or (choices_value as Array).is_empty():
		add_text("Noch keine Farben")
		return
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 8)
	flow.add_theme_constant_override("v_separation", 8)
	for raw_choice in (choices_value as Array):
		if not (raw_choice is Dictionary):
			continue
		var choice := raw_choice as Dictionary
		var label := str(choice.get("label", choice.get("value", "")))
		var color_text := str(choice.get("color", "")).strip_edges()
		var color: Color = Color.from_string(color_text, FillTheme.PALE_TEAL) if Color.html_is_valid(color_text) else FillTheme.PALE_TEAL
		var swatch := PanelContainer.new()
		swatch.custom_minimum_size = Vector2(76, 52)
		swatch.tooltip_text = label
		swatch.add_theme_stylebox_override("panel", FillTheme.rounded_style(color, 14, 10, 8))
		if not bool(choice.get("hide_label", true)):
			var label_node := Label.new()
			label_node.text = label
			label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label_node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			var luminance := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
			FillTheme.style_label(label_node, 15, FillTheme.INK if luminance > 0.6 else FillTheme.WHITE, true)
			swatch.add_child(label_node)
		flow.add_child(swatch)
	host.add_child(flow)


func add_choices(task: Dictionary) -> void:
	var choices_value: Variant = task.get("choices", [])
	if not (choices_value is Array) or (choices_value as Array).is_empty():
		add_text("Noch keine Antworten")
		return
	var shown := 0
	for raw in (choices_value as Array):
		if shown >= 4:
			break
		var label_text := ""
		var image_path := ""
		if raw is Dictionary:
			var choice := raw as Dictionary
			label_text = str(choice.get("label", choice.get("value", "")))
			image_path = str(choice.get("image", ""))
		else:
			label_text = str(raw)
		if label_text.is_empty() and image_path.is_empty():
			continue
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color.WHITE, 12, 8, 6))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		panel.add_child(row)
		if not image_path.is_empty() and ResourceLoader.exists(image_path):
			var texture := load(image_path)
			if texture is Texture2D:
				var image := TextureRect.new()
				image.texture = texture as Texture2D
				FillTheme.apply_icon_filter(image, texture as Texture2D)
				image.custom_minimum_size = Vector2(38, 38)
				image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				image.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.add_child(image)
		var label := Label.new()
		label.text = label_text
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		FillTheme.style_label(label, 14, FillTheme.INK, false)
		row.add_child(label)
		host.add_child(panel)
		shown += 1


func preview_puzzle(task: Dictionary) -> void:
	var kind := str(task.get("puzzle_kind", ""))
	match kind:
		"number_house":
			var house := NumberHouse.new()
			house.custom_minimum_size = Vector2(220, 130)
			house.setup(
				int(task.get("roof", 10)),
				int(task.get("left", 0)),
				int(task.get("right", 0)),
				str(task.get("missing", "right"))
			)
			house.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			host.add_child(house)
		"missing_number":
			var row := HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 4)
			for token in TaskAnswerCalculator.puzzle_equation_tokens(task):
				if token == "?":
					var blank := PanelContainer.new()
					blank.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFF8D6"), 10, 6, 2))
					var blank_label := Label.new()
					blank_label.text = "?"
					blank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					FillTheme.style_title(blank_label, 22, FillTheme.MUTED)
					blank.add_child(blank_label)
					row.add_child(blank)
				else:
					var label := Label.new()
					label.text = token
					FillTheme.style_title(label, 22, FillTheme.TEAL_DEEP)
					row.add_child(label)
			host.add_child(row)
		"clock_read":
			var face := ClockFace.new()
			face.custom_minimum_size = Vector2(150, 150)
			face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			face.set_time(int(task.get("clock_hour", 12)), int(task.get("clock_minute", 0)))
			host.add_child(face)
			add_choices(task)
		"number_trace":
			var glyph := str(task.get("glyph", "3"))
			var label := Label.new()
			label.text = glyph
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			FillTheme.style_title(label, 64, FillTheme.PALE_TEAL)
			host.add_child(label)
			add_text("Mit dem Finger nachspuren")
		"sound_picture":
			var animal := str(task.get("animal", ""))
			var image_path := AnimalSounds.image_path(animal)
			if not image_path.is_empty() and ResourceLoader.exists(image_path):
				var texture := load(image_path)
				if texture is Texture2D:
					var image := TextureRect.new()
					image.texture = texture as Texture2D
					FillTheme.apply_icon_filter(image, texture as Texture2D)
					image.custom_minimum_size = Vector2(90, 90)
					image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
					image.mouse_filter = Control.MOUSE_FILTER_IGNORE
					host.add_child(image)
			add_text("🔊 %s" % AnimalSounds.audio_label(animal))
			add_choices(task)
		_:
			add_text("Bitte eine Puzzle-Art wählen")


func preview_clock_set(task: Dictionary) -> void:
	var hour := int(task.get("hour", 12))
	var minute := int(task.get("minute", 0))
	var face := ClockFace.new()
	face.custom_minimum_size = Vector2(150, 150)
	face.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	face.set_show_24h(true)
	face.set_time(hour, minute)
	host.add_child(face)
	add_text("Uhr stellen: %02d:%02d Uhr" % [hour, minute])


func preview_trace(task: Dictionary) -> void:
	var glyph := str(task.get("glyph", ""))
	var label := Label.new()
	label.text = glyph if not glyph.is_empty() else "?"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(label, 64, FillTheme.PALE_TEAL)
	host.add_child(label)
	add_text("Nachspuren")


func preview_size_tap(task: Dictionary) -> void:
	var board := SizeTapBoard.new()
	board.custom_minimum_size = Vector2(320, 186)
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	board.shape = str(task.get("shape", "dot")).to_lower()
	board.color_name = str(task.get("color", "teal")).to_lower()
	board.image_path = str(task.get("image", "")).strip_edges()
	var items_value: Variant = task.get("items", [])
	if items_value is Array:
		for raw_item in (items_value as Array):
			if not (raw_item is Dictionary):
				continue
			var item := (raw_item as Dictionary).duplicate(true)
			item["x"] = float(item.get("x", 0.0)) * 0.5
			item["y"] = float(item.get("y", 0.0)) * 0.5
			if item.has("size"):
				item["size"] = float(item.get("size", 0.0)) * 0.5
			if item.has("w"):
				item["w"] = float(item.get("w", 0.0)) * 0.5
			if item.has("h"):
				item["h"] = maxf(2.0, float(item.get("h", 0.0)) * 0.5)
			if item.has("r"):
				item["r"] = float(item.get("r", 0.0)) * 0.5
			if item.has("t"):
				item["t"] = maxf(1.0, float(item.get("t", 0.0)) * 0.5)
			board.items.append(item)
	host.add_child(board)
	add_text("Größen tippen · Ziel: %s" % str(task.get("target", "largest")))


func preview_place_parts(task: Dictionary) -> void:
	var board_image := str(task.get("board_image", "")).strip_edges()
	if not board_image.is_empty() and ResourceLoader.exists(board_image):
		var texture := load(board_image)
		if texture is Texture2D:
			var image := TextureRect.new()
			image.texture = texture as Texture2D
			FillTheme.apply_icon_filter(image, texture as Texture2D)
			image.custom_minimum_size = Vector2(200, 120)
			image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			image.mouse_filter = Control.MOUSE_FILTER_IGNORE
			host.add_child(image)
	var pieces: Variant = task.get("pieces", [])
	add_text("Teile: " + preview_join_array(pieces, "label"))
	var slots: Variant = task.get("slots", [])
	add_text("Felder: %d" % ((slots as Array).size() if slots is Array else 0))


func invalidate() -> void:
	_signature = ""
