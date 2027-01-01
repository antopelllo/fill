class_name CertificateView
extends Control

signal closed

## Zertifikat im Heft-Look: ein großer Heftzettel mit Klebestreifen, bei
## Medien mit Filmstreifen, bei Code mit Schaltkreis-Rand und Zahnrädern.
## Statt eines Siegels gibt es einen roten Stempel, dazu jubelt Fill.

const Decor := preload("res://src/core_ui/stickerbook/StickerbookDecor.gd")
const SHINE_SHADER := preload("res://assets/shaders/card_shine.gdshader")
const ICON_CHECK := preload("res://assets/ui/icon_check.png")
const FILL_CHEER := preload("res://assets/mascot/hd/fill_cheer.png")
const TAPES := {"medien": Color("#C9A8F0"), "code": Color("#8CCBE0")}

var _scheme_id := "medien"
var _grade := 0
var _scheme: Dictionary = {}
var _level: Dictionary = {}
var _certificate: Dictionary = {}
var _theme: Dictionary = {}
var _paper: CertificatePaper
var _shine: ColorRect
var _card: PanelContainer
var _dim: ColorRect
var _buttons: Control
var _save_button: Button
var _toast: PanelContainer
var _saving := false
var _setup_ready := false
var _content: Control
var _shine_material: ShaderMaterial
var _shine_tween: Tween


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		closed.emit()


func _ready() -> void:
	theme = FillTheme.get_theme()
	_build()
	if _setup_ready:
		_apply()


func setup(scheme_id: String, grade: int) -> void:
	_scheme_id = scheme_id
	_grade = clampi(grade, 0, 4)
	_scheme = FuehrerscheinManager.get_scheme(_scheme_id)
	_level = FuehrerscheinManager.get_level(_scheme_id, _grade)
	_theme = _scheme.get("theme", {}) if _scheme.get("theme", {}) is Dictionary else {}
	_certificate = FuehrerscheinManager.get_certificate(_scheme_id, _grade)
	_setup_ready = true
	if is_node_ready():
		_apply()


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = GameCard.DIM_COLOR
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 12)
	center.add_child(column)
	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(920, 620)
	_card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	column.add_child(_card)
	_content = Control.new()
	_content.custom_minimum_size = Vector2(920, 620)
	_card.add_child(_content)
	_paper = CertificatePaper.new()
	_paper.name = "Paper"
	_paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_paper)
	# Goldener Glanzstreifen, der einmal über das Zertifikat läuft.
	_shine = ColorRect.new()
	_shine.name = "Shine"
	_shine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shine.offset_left = 18.0
	_shine.offset_top = 18.0
	_shine.offset_right = -18.0
	_shine.offset_bottom = -18.0
	_shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shine_material = ShaderMaterial.new()
	_shine_material.shader = SHINE_SHADER
	_shine_material.set_shader_parameter("shine_position", -0.4)
	_shine.material = _shine_material
	_content.add_child(_shine)
	_buttons = HBoxContainer.new()
	_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_buttons.add_theme_constant_override("separation", 14)
	column.add_child(_buttons)
	_save_button = Button.new()
	_save_button.text = "Als Bild speichern"
	_save_button.custom_minimum_size = Vector2(250, 64)
	_save_button.focus_mode = Control.FOCUS_ALL
	_save_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	GameCard.paper_button(_save_button, GameCard.BUTTON_YELLOW, 20)
	_save_button.pressed.connect(_on_save_pressed)
	_buttons.add_child(_save_button)
	var close_button := Button.new()
	close_button.text = "Schließen"
	close_button.custom_minimum_size = Vector2(180, 64)
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	GameCard.paper_button(close_button, GameCard.BUTTON_PAPER, 20)
	close_button.pressed.connect(func() -> void: closed.emit())
	_buttons.add_child(close_button)


func _apply() -> void:
	for child in _content.get_children():
		if child == _paper or child == _shine:
			continue
		child.queue_free()
	var accent := Color.from_string(str(_scheme.get("color", "#6C5CE7")), FillTheme.MEDIA_PURPLE)
	_paper.style = "code" if _scheme_id == "code" else "medien"
	_paper.accent = accent
	_paper.tape_color = TAPES.get(_scheme_id, Color("#F6C945"))
	_paper.queue_redraw()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 86)
	margin.add_theme_constant_override("margin_right", 86)
	margin.add_theme_constant_override("margin_top", 70)
	margin.add_theme_constant_override("margin_bottom", 62 if _scheme_id == "code" else 74)
	_content.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	margin.add_child(box)
	var eyebrow := Label.new()
	eyebrow.text = "FILL · LERNEN & ENTDECKEN"
	FillTheme.style_title(eyebrow, 16, GameCard.PRINT)
	box.add_child(eyebrow)
	var tape := Decor.TapeTitle.new()
	tape.color = TAPES.get(_scheme_id, Color("#F6C945"))
	tape.seed_value = 27
	tape.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tape.add_theme_constant_override("margin_left", 22)
	tape.add_theme_constant_override("margin_right", 22)
	box.add_child(tape)
	var title := Label.new()
	title.text = str(_scheme.get("title", "Führerschein"))
	FillTheme.style_title(title, 34, GameCard.INK)
	tape.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Stufe: %s" % str(_level.get("title", "Stufe"))
	FillTheme.style_title(subtitle, 20, accent.darkened(0.15))
	box.add_child(subtitle)
	var awarded := Label.new()
	awarded.text = "verliehen an"
	FillTheme.style_label(awarded, 16, GameCard.PRINT, false)
	box.add_child(awarded)
	var name := Label.new()
	name.text = str(_certificate.get("name", SaveManager.get_profile_name()))
	FillTheme.style_title(name, 38, GameCard.INK)
	box.add_child(name)
	var sentence := Label.new()
	sentence.text = "hat alle Module und die Prüfung der Stufe „%s“ bestanden." % str(_level.get("title", "Stufe"))
	sentence.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sentence.custom_minimum_size = Vector2(740, 0)
	sentence.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	FillTheme.style_label(sentence, 18, GameCard.INK, false)
	box.add_child(sentence)
	var modules := _modules_of_level()
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 0)
	box.add_child(grid)
	for module in modules:
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(290, 0)
		row.add_theme_constant_override("separation", 6)
		grid.add_child(row)
		var check := TextureRect.new()
		check.custom_minimum_size = Vector2(20, 20)
		check.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		check.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		check.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		check.texture = ICON_CHECK
		FillTheme.apply_icon_filter(check, ICON_CHECK)
		check.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(check)
		var label := Label.new()
		label.text = str((module as Dictionary).get("title", "Modul"))
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		FillTheme.style_label(label, 16, GameCard.INK, false)
		row.add_child(label)
	var bottom_spacer := Control.new()
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(bottom_spacer)
	var note := Label.new()
	note.text = "Ausgestellt am %s · %s" % [
		_format_date(int(_certificate.get("issued", Time.get_unix_time_from_system()))),
		str(_scheme.get("certificate_note", "Fill-Spaß-Zertifikat – kein offizieller Abschluss."))
	]
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(600, 0)
	note.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	FillTheme.style_label(note, 16, GameCard.PRINT, false)
	box.add_child(note)
	# Fill jubelt oben rechts, darunter der rote Stempel.
	var fill := TextureRect.new()
	fill.name = "FillCheer"
	fill.texture = FILL_CHEER
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fill.position = Vector2(690, 64)
	fill.size = Vector2(170, 200)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(fill)
	var stamp := Decor.Stamp.new()
	stamp.name = "Stamp"
	stamp.lines = ["GEPRÜFT", "Fill"]
	stamp.color = GameCard.STAMP_RED
	stamp.seed_value = 17 + _grade
	stamp.position = Vector2(700, 372)
	stamp.size = Vector2(140, 140)
	stamp.rotation = deg_to_rad(-12.0)
	stamp.pivot_offset = Vector2(70, 70)
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(stamp)
	_content.move_child(_shine, _content.get_child_count() - 1)
	_play_certificate_shine()


func _play_certificate_shine() -> void:
	if _shine_material == null:
		return
	if _shine_tween != null and _shine_tween.is_valid():
		_shine_tween.kill()
	_shine_tween = null

	if SaveManager.is_reduced_motion():
		_shine_material.set_shader_parameter("shine_position", 0.5)
		_shine_material.set_shader_parameter("shine_strength", 0.08)
		return

	_shine_material.set_shader_parameter("shine_strength", 0.32)
	_set_shine_position(-0.4)
	_shine_tween = create_tween()
	_shine_tween.tween_interval(0.18)
	_shine_tween.tween_method(_set_shine_position, -0.4, 1.4, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_shine_position(value: float) -> void:
	if _shine_material != null:
		_shine_material.set_shader_parameter("shine_position", value)


func _modules_of_level() -> Array:
	var modules_value: Variant = _level.get("modules", [])
	if modules_value is Array:
		return modules_value as Array
	return []


func _format_date(unix_time: int) -> String:
	var date := Time.get_datetime_dict_from_unix_time(unix_time)
	return "%02d.%02d.%04d" % [int(date.get("day", 1)), int(date.get("month", 1)), int(date.get("year", 2026))]


func _on_save_pressed() -> void:
	if _saving:
		return
	_saving = true
	SFXManager.play_click()
	_save_button.disabled = true
	var previous_text := _save_button.text
	_save_button.text = "Wird gespeichert …"
	_dim.visible = false
	_buttons.visible = false
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	_dim.visible = true
	_buttons.visible = true
	_save_button.disabled = false
	_save_button.text = previous_text
	if image == null:
		_show_toast("Das Bild konnte nicht erstellt werden.")
		_saving = false
		return
	var viewport_size := get_viewport().get_visible_rect().size
	var rect := _card.get_global_rect()
	if viewport_size.x > 0.0 and viewport_size.y > 0.0:
		var scale_x := float(image.get_width()) / viewport_size.x
		var scale_y := float(image.get_height()) / viewport_size.y
		var crop := Rect2i(
			int(rect.position.x * scale_x),
			int(rect.position.y * scale_y),
			int(rect.size.x * scale_x),
			int(rect.size.y * scale_y)
		)
		crop = crop.intersection(Rect2i(Vector2i.ZERO, image.get_size()))
		if crop.size.x > 0 and crop.size.y > 0:
			image = image.get_region(crop)
	var file_name := "fill_%s_klasse_%d_%d.png" % [_scheme_id, _grade, int(Time.get_unix_time_from_system())]
	var directory := "user://zertifikate"
	DirAccess.make_dir_recursive_absolute(directory)
	if OS.has_feature("web") and Engine.has_singleton("JavaScriptBridge"):
		var bridge := Engine.get_singleton("JavaScriptBridge")
		var bytes := image.save_png_to_buffer()
		bridge.call("download_buffer", bytes, file_name)
		_show_toast("Zertifikat wird heruntergeladen.")
	else:
		var path := directory.path_join(file_name)
		var error := image.save_png(path)
		if error == OK:
			_show_toast("Gespeichert: %s" % ProjectSettings.globalize_path(path))
		else:
			_show_toast("Speichern fehlgeschlagen (%s)." % error_string(error))
	_saving = false


func _show_toast(message: String) -> void:
	if is_instance_valid(_toast):
		_toast.queue_free()
	_toast = PanelContainer.new()
	_toast.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.TEAL_DEEP, 16, 18, 8))
	_toast.z_index = 220
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = message
	FillTheme.style_label(label, 15, FillTheme.WHITE, false)
	_toast.add_child(label)
	add_child(_toast)
	await get_tree().process_frame
	_toast.position = Vector2((size.x - _toast.size.x) * 0.5, size.y - _toast.size.y - 18.0)
	_toast.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_toast, "modulate:a", 1.0, 0.12)
	tween.tween_interval(2.4)
	tween.tween_property(_toast, "modulate:a", 0.0, 0.3)
	tween.tween_callback(_toast.queue_free)


## Das Zertifikatspapier: Heftzettel mit Klebestreifen und Rand je Führerschein.
class CertificatePaper:
	extends Control

	var style := "medien"
	var accent := Color("#6C5CE7")
	var tape_color := Color("#F6C945")

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		var rect := Rect2(Vector2(12, 12), size - Vector2(24, 24))
		if rect.size.x < 100.0:
			return
		var outline := PaperDraw.torn_rect(rect, 31, 1.6)
		var shadow := PackedVector2Array()
		for point in outline:
			shadow.append(point + Vector2(6, 10))
		draw_colored_polygon(shadow, Color(0.08, 0.05, 0.02, 0.3))
		draw_colored_polygon(outline, GameCard.PAPER)
		var grid := 12.0 if style == "code" else 24.0
		var grid_color := Color(0.30, 0.58, 0.62, 0.16) if style == "code" else Color(0.47, 0.62, 0.80, 0.18)
		var x := rect.position.x + grid * 0.5
		while x < rect.end.x - 4.0:
			draw_line(Vector2(x, rect.position.y + 4), Vector2(x, rect.end.y - 4), grid_color, 1.0)
			x += grid
		var y := rect.position.y + grid * 0.5
		while y < rect.end.y - 4.0:
			draw_line(Vector2(rect.position.x + 4, y), Vector2(rect.end.x - 4, y), grid_color, 1.0)
			y += grid
		draw_line(Vector2(rect.position.x + 44, rect.position.y + 3), Vector2(rect.position.x + 44, rect.end.y - 3), Color(0.86, 0.36, 0.36, 0.4), 2.0)
		if style == "code":
			_draw_circuit(rect)
		else:
			_draw_film(rect)
		PaperDraw.marker(self, PaperDraw.wobble_rect(rect, 32, 1.4, 12.0), Color(GameCard.PRINT, 0.6), 2.4)
		_tape(rect.position + Vector2(26, 8), -0.6, 0)
		_tape(Vector2(rect.end.x - 26, rect.position.y + 8), 0.6, 1)

	## Medien: Filmstreifen oben und unten.
	func _draw_film(rect: Rect2) -> void:
		for top in [true, false]:
			var strip := Rect2(Vector2(rect.position.x + 60, (rect.position.y + 16) if top else (rect.end.y - 44)), Vector2(rect.size.x - 120, 28))
			draw_rect(strip, Color(0.25, 0.22, 0.2, 0.78))
			var hx := strip.position.x + 6.0
			while hx < strip.end.x - 8.0:
				draw_rect(Rect2(hx, strip.position.y + 3, 6, 5), Color(1, 1, 1, 0.85))
				draw_rect(Rect2(hx, strip.end.y - 8, 6, 5), Color(1, 1, 1, 0.85))
				hx += 14.0
			var frames := 8
			var frame_w := (strip.size.x - 12.0 - (frames - 1) * 4.0) / float(frames)
			var colors := [Color("#D6ECFA"), Color("#F6C9D2"), Color("#FFE7A8"), accent.lightened(0.55)]
			for index in frames:
				var frame := Rect2(strip.position.x + 6.0 + index * (frame_w + 4.0), strip.position.y + 10, frame_w, strip.size.y - 20)
				draw_rect(frame, Color(colors[index % colors.size()], 0.9))

	## Code: Schaltkreis-Bahn rund um den Inhalt, Zahnräder in zwei Ecken.
	func _draw_circuit(rect: Rect2) -> void:
		var inner := rect.grow(-26.0)
		var color := Color(accent, 0.5)
		var points := PackedVector2Array([
			inner.position + Vector2(40, 0), Vector2(inner.end.x - 120, inner.position.y),
			Vector2(inner.end.x - 100, inner.position.y + 20), Vector2(inner.end.x, inner.position.y + 20),
			Vector2(inner.end.x, inner.end.y - 60), Vector2(inner.end.x - 30, inner.end.y),
			Vector2(inner.position.x + 160, inner.end.y), Vector2(inner.position.x + 140, inner.end.y - 18),
			Vector2(inner.position.x, inner.end.y - 18), Vector2(inner.position.x, inner.position.y + 40),
			inner.position + Vector2(40, 0)
		])
		PaperDraw.marker(self, points, color, 2.2)
		for index in range(0, points.size() - 1, 2):
			draw_circle(points[index], 5.0, Color(accent, 0.75))
			draw_circle(points[index], 2.0, Color(1, 1, 1, 0.9))
		_gear(inner.position + Vector2(8, 8), 22.0, Color(accent, 0.55))
		_gear(inner.end - Vector2(8, 8), 26.0, Color("#4FA37A", 0.6))

	func _gear(center: Vector2, radius: float, color: Color) -> void:
		var points := PackedVector2Array()
		for index in 41:
			var angle := TAU * float(index) / 40.0
			points.append(center + Vector2(cos(angle), sin(angle)) * (radius if (index % 4) < 2 else radius * 0.78))
		draw_colored_polygon(points, Color(GameCard.PAPER, 1.0))
		draw_colored_polygon(points, Color(color, 0.2))
		PaperDraw.marker(self, points, color, 2.0)
		draw_circle(center, radius * 0.3, Color(GameCard.PAPER, 1.0))
		draw_arc(center, radius * 0.3, 0.0, TAU, 16, color, 2.0, true)

	func _tape(at: Vector2, angle: float, index: int) -> void:
		var tape_size := Vector2(120, 30)
		draw_set_transform(at, angle, Vector2.ONE)
		var shifted := PackedVector2Array()
		for point in PaperDraw.tape_polygon(tape_size, 41 + index):
			shifted.append(point - tape_size * 0.5)
		draw_colored_polygon(shifted, Color(tape_color, 0.62))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
