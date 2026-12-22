class_name CertificateView
extends Control

signal closed

const CERT_BG := preload("res://assets/ui/fuehrerschein/certificate_bg_recraft.png")
const CERT_SEAL := preload("res://assets/ui/fuehrerschein/certificate_seal.png")
const ICON_CHECK := preload("res://assets/ui/icon_check.png")

var _scheme_id := "medien"
var _grade := 0
var _scheme: Dictionary = {}
var _level: Dictionary = {}
var _certificate: Dictionary = {}
var _theme: Dictionary = {}
var _background: TextureRect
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
	_dim.color = Color(0.04, 0.10, 0.12, 0.66)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 10)
	center.add_child(column)
	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(920, 598)
	var card_style := FillTheme.rounded_style(FillTheme.CREAM, 18, 0, 0)
	card_style.shadow_color = Color(0.03, 0.10, 0.12, 0.35)
	card_style.shadow_size = 18
	card_style.shadow_offset = Vector2(0, 8)
	_card.add_theme_stylebox_override("panel", card_style)
	column.add_child(_card)
	_content = Control.new()
	_content.custom_minimum_size = Vector2(920, 598)
	_card.add_child(_content)
	_background = TextureRect.new()
	_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_SCALE
	_background.texture = CERT_BG
	_background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shine_material = PaperEffects.make_certificate_material()
	_background.material = _shine_material
	_content.add_child(_background)
	_buttons = HBoxContainer.new()
	_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_buttons.add_theme_constant_override("separation", 12)
	column.add_child(_buttons)
	_save_button = Button.new()
	_save_button.text = "Als Bild speichern"
	_save_button.custom_minimum_size = Vector2(230, 50)
	_save_button.focus_mode = Control.FOCUS_ALL
	_save_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_save_button, FillTheme.LEMON, FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(_save_button, 16, FillTheme.TEAL_DEEP)
	_save_button.pressed.connect(_on_save_pressed)
	_buttons.add_child(_save_button)
	var close_button := Button.new()
	close_button.text = "Schließen"
	close_button.custom_minimum_size = Vector2(160, 50)
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(close_button, Color("#E8E1CF"), FillTheme.INK, 16)
	FillTheme.style_button_text(close_button, 16, FillTheme.INK)
	close_button.pressed.connect(func() -> void: closed.emit())
	_buttons.add_child(close_button)


func _apply() -> void:
	var cert_bg_path := str(_theme.get("certificate_bg", ""))
	if not cert_bg_path.is_empty() and ResourceLoader.exists(cert_bg_path):
		_background.texture = load(cert_bg_path) as Texture2D
	else:
		_background.texture = CERT_BG
	for child in _content.get_children():
		if child is TextureRect:
			continue
		child.queue_free()
	var accent := Color.from_string(str(_scheme.get("color", "#6C5CE7")), FillTheme.MEDIA_PURPLE)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 168)
	margin.add_theme_constant_override("margin_right", 168)
	margin.add_theme_constant_override("margin_top", 142)
	margin.add_theme_constant_override("margin_bottom", 64)
	_content.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	margin.add_child(box)
	var top := HBoxContainer.new()
	box.add_child(top)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 0)
	top.add_child(title_box)
	var eyebrow := Label.new()
	eyebrow.text = "FILL · LERNEN & ENTDECKEN"
	FillTheme.style_title(eyebrow, 12, FillTheme.MUTED)
	title_box.add_child(eyebrow)
	var title := Label.new()
	title.text = str(_scheme.get("title", "Führerschein"))
	FillTheme.style_title(title, 32, accent)
	title_box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Stufe: %s" % str(_level.get("title", "Stufe"))
	FillTheme.style_title(subtitle, 18, FillTheme.TEAL_DEEP)
	title_box.add_child(subtitle)
	var awarded := Label.new()
	awarded.text = "verliehen an"
	FillTheme.style_label(awarded, 15, FillTheme.MUTED, false)
	box.add_child(awarded)
	var name := Label.new()
	name.text = str(_certificate.get("name", SaveManager.get_profile_name()))
	FillTheme.style_title(name, 36, FillTheme.TEAL_DEEP)
	box.add_child(name)
	var sentence := Label.new()
	sentence.text = "hat alle Module und die Prüfung der Stufe „%s“ bestanden." % str(_level.get("title", "Stufe"))
	sentence.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(sentence, 16, FillTheme.INK, false)
	box.add_child(sentence)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	box.add_child(spacer)
	var modules := _modules_of_level()
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 2)
	box.add_child(grid)
	for module in modules:
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(280, 0)
		row.add_theme_constant_override("separation", 6)
		grid.add_child(row)
		var check := TextureRect.new()
		check.custom_minimum_size = Vector2(16, 16)
		check.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		check.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		check.texture = ICON_CHECK
		FillTheme.apply_icon_filter(check, ICON_CHECK)
		check.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(check)
		var label := Label.new()
		label.text = str((module as Dictionary).get("title", "Modul"))
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		FillTheme.style_label(label, 13, FillTheme.INK, false)
		row.add_child(label)
	var bottom_spacer := Control.new()
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(bottom_spacer)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 14)
	box.add_child(footer)
	var footer_indent := Control.new()
	footer_indent.custom_minimum_size = Vector2(188, 0)
	footer.add_child(footer_indent)
	var footer_text := VBoxContainer.new()
	footer_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer_text.size_flags_vertical = Control.SIZE_SHRINK_END
	footer_text.add_theme_constant_override("separation", 0)
	footer.add_child(footer_text)
	var date_label := Label.new()
	date_label.text = "Ausgestellt am %s" % _format_date(int(_certificate.get("issued", Time.get_unix_time_from_system())))
	FillTheme.style_label(date_label, 13, FillTheme.MUTED, false)
	footer_text.add_child(date_label)
	var note := Label.new()
	note.text = str(_scheme.get("certificate_note", "Fill-Spaß-Zertifikat – kein offizieller Abschluss."))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(note, 11, FillTheme.MUTED, false)
	footer_text.add_child(note)
	var seal := TextureRect.new()
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	seal.texture = CERT_SEAL
	seal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	seal.position = Vector2(648, 392)
	seal.size = Vector2(94, 94)
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	seal.material = _shine_material
	_content.add_child(seal)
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
