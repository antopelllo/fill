extends Control

const CERT_SCENE := preload("res://src/core_ui/CertificateView.tscn")
const HOME_SCENE := "res://main.tscn"

const ICON_HOME := preload("res://assets/ui/icon_home.png")
const ICON_SPEAKER := preload("res://assets/ui/icon_speaker.png")
const SCHEME_ICONS := {
	"code": preload("res://assets/ui/home/icons/animated/code_small.png"),
	"medien": preload("res://assets/ui/home/icons/animated/medien.png"),
}

var _scheme_id := "medien"
var _grade := 0
var _scheme: Dictionary = {}
var _level: Dictionary = {}
var _theme: Dictionary = {}
var _accent := FillTheme.MEDIA_PURPLE
var _refreshing := false

var _stage: Control
var _background: TextureRect
var _safe: MarginContainer
var _safe_content: Control
var _home_button: Button
var _class_ribbon: PanelContainer
var _class_prev: Button
var _class_next: Button
var _class_label: Label
var _class_dots: HBoxContainer
var _fill: TextureRect
var _emblem_back: Panel
var _emblem: CertificateEmblem
var _emblem_caption: Label
var _path: FuehrerscheinPath
var _note: PanelContainer
var _note_title: Label
var _note_text: Label
var _note_progress: Label
var _speaker_button: Button
var _scheme_badge: PanelContainer
var _scheme_badge_icon: TextureRect
var _scheme_badge_label: Label
var _overlay: Control


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _overlay != null:
			_close_overlay()
		else:
			_go_home()


func _ready() -> void:
	theme = FillTheme.get_theme()
	_scheme_id = FuehrerscheinManager.active_scheme_id
	if _scheme_id.is_empty():
		_scheme_id = "medien"
	_grade = SaveManager.get_selected_grade()
	_build_background()
	_safe = MarginContainer.new()
	_safe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		_safe.add_theme_constant_override(side, 0)
	_safe.resized.connect(_layout)
	_stage.add_child(_safe)
	_safe_content = Control.new()
	_safe_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_safe_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_safe.add_child(_safe_content)
	_build_top()
	_build_hero()
	_build_note()
	SaveManager.data_saved.connect(_refresh_all)
	SaveManager.data_loaded.connect(_refresh_all)
	SaveManager.data_reset.connect(_refresh_all)
	RewardManager.rewards_changed.connect(_refresh_all)
	FuehrerscheinManager.changed.connect(_refresh_all)
	resized.connect(_layout)
	_refresh_all()
	call_deferred("_layout")


func _build_background() -> void:
	var base := ColorRect.new()
	base.color = FillTheme.CREAM
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	# Die Reise lebt von der festen 1280×720-Bühne: Nur so sitzen Knoten
	# und gemalter Weg bei jeder Fenstergröße exakt übereinander.
	_stage = Control.new()
	_stage.name = "Stage"
	_stage.custom_minimum_size = Vector2(1280, 720)
	_stage.size = Vector2(1280, 720)
	_stage.clip_contents = false
	add_child(_stage)
	# Der Hintergrund ist absichtlich größer als die Bühne (1728×972 statt
	# 1280×720). Sein zentraler Bereich entspricht exakt der Bühne; der
	# weiche Rand füllt 16:10-, 4:3- und 20:9-Bildschirme ohne Doppelung.
	_background = TextureRect.new()
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_background.stretch_mode = TextureRect.STRETCH_SCALE
	_background.position = Vector2(-224, -126)
	_background.size = Vector2(1728, 972)
	_background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background.material = PaperEffects.make_grain_material(0.022, 7.0, 0.05)
	_stage.add_child(_background)


func _build_top() -> void:
	_home_button = Button.new()
	_home_button.custom_minimum_size = Vector2(60, 60)
	_home_button.focus_mode = Control.FOCUS_ALL
	_home_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_home_button.tooltip_text = "Zurück in den Garten"
	_home_button.accessibility_name = "Zurück in den Garten"
	FillTheme.apply_button_skin(_home_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 23)
	_home_button.pressed.connect(_go_home)
	_add_button_icon(_home_button, ICON_HOME, 7.0)
	_safe_content.add_child(_home_button)

	_class_ribbon = PanelContainer.new()
	_class_ribbon.custom_minimum_size = Vector2(270, 58)
	var ribbon_style := FillTheme.rounded_style(Color(1, 1, 1, 0.94), 29, 8, 4)
	ribbon_style.shadow_color = Color(0.04, 0.15, 0.18, 0.12)
	ribbon_style.shadow_size = 5
	ribbon_style.shadow_offset = Vector2(0, 3)
	_class_ribbon.add_theme_stylebox_override("panel", ribbon_style)
	_safe_content.add_child(_class_ribbon)
	var class_row := HBoxContainer.new()
	class_row.add_theme_constant_override("separation", 2)
	_class_ribbon.add_child(class_row)
	_class_prev = _make_class_arrow("‹", "Klasse zurück")
	_class_prev.pressed.connect(_change_grade.bind(-1))
	class_row.add_child(_class_prev)
	var class_box := VBoxContainer.new()
	class_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	class_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	class_box.add_theme_constant_override("separation", 1)
	class_row.add_child(class_box)
	_class_label = Label.new()
	_class_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(_class_label, 17, FillTheme.TEAL_DEEP)
	class_box.add_child(_class_label)
	_class_dots = HBoxContainer.new()
	_class_dots.alignment = BoxContainer.ALIGNMENT_CENTER
	_class_dots.add_theme_constant_override("separation", 4)
	class_box.add_child(_class_dots)
	_class_next = _make_class_arrow("›", "Klasse vor")
	_class_next.pressed.connect(_change_grade.bind(1))
	class_row.add_child(_class_next)

	_scheme_badge = PanelContainer.new()
	_scheme_badge.name = "SchemeBadge"
	_scheme_badge.custom_minimum_size = Vector2(196, 58)
	_scheme_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge_style := FillTheme.rounded_style(Color(1, 1, 1, 0.94), 29, 12, 6)
	badge_style.shadow_color = Color(0.04, 0.15, 0.18, 0.12)
	badge_style.shadow_size = 5
	badge_style.shadow_offset = Vector2(0, 3)
	_scheme_badge.add_theme_stylebox_override("panel", badge_style)
	_safe_content.add_child(_scheme_badge)
	var badge_row := HBoxContainer.new()
	badge_row.add_theme_constant_override("separation", 8)
	badge_row.alignment = BoxContainer.ALIGNMENT_CENTER
	badge_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scheme_badge.add_child(badge_row)
	_scheme_badge_icon = TextureRect.new()
	_scheme_badge_icon.custom_minimum_size = Vector2(36, 36)
	_scheme_badge_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_scheme_badge_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_scheme_badge_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_scheme_badge_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_scheme_badge_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_row.add_child(_scheme_badge_icon)
	var badge_text := VBoxContainer.new()
	badge_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge_text.add_theme_constant_override("separation", 0)
	badge_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_row.add_child(badge_text)
	_scheme_badge_label = Label.new()
	FillTheme.style_title(_scheme_badge_label, 18, FillTheme.TEAL_DEEP)
	_scheme_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_text.add_child(_scheme_badge_label)
	var badge_caption := Label.new()
	badge_caption.text = "Führerschein"
	FillTheme.style_label(badge_caption, 10, FillTheme.MUTED, false)
	badge_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_text.add_child(badge_caption)


func _add_button_icon(button: Button, texture: Texture2D, inset: float) -> void:
	var icon := TextureRect.new()
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = inset
	icon.offset_top = inset
	icon.offset_right = -inset
	icon.offset_bottom = -inset
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = texture
	FillTheme.apply_icon_filter(icon, texture)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)


func _make_class_arrow(text: String, tooltip: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(38, 42)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = tooltip
	button.accessibility_name = tooltip
	button.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color(1, 1, 1, 0), 12, 0, 0))
	button.add_theme_stylebox_override("hover", FillTheme.rounded_style(Color(1, 1, 1, 0.7), 12, 0, 0))
	button.add_theme_stylebox_override("pressed", FillTheme.rounded_style(Color("#FFE9A3"), 12, 0, 0))
	button.add_theme_stylebox_override("disabled", FillTheme.rounded_style(Color(1, 1, 1, 0), 12, 0, 0))
	button.add_theme_stylebox_override("focus", FillTheme.focus_style(12))
	button.add_theme_color_override("font_disabled_color", Color(FillTheme.TEAL_DEEP, 0.28))
	FillTheme.style_button_text(button, 24, FillTheme.TEAL_DEEP)
	return button


func _build_hero() -> void:
	_fill = TextureRect.new()
	_fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_content.add_child(_fill)
	_emblem_back = Panel.new()
	_emblem_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back_style := FillTheme.rounded_style(Color(1.0, 0.99, 0.95, 0.58), 90, 0, 0)
	back_style.border_color = Color(0.91, 0.85, 0.71, 0.8)
	back_style.border_width_left = 2
	back_style.border_width_right = 2
	back_style.border_width_top = 2
	back_style.border_width_bottom = 2
	_emblem_back.add_theme_stylebox_override("panel", back_style)
	_safe_content.add_child(_emblem_back)
	_emblem = CertificateEmblem.new()
	_emblem.show_labels = false
	_emblem.pressed.connect(_on_emblem_pressed)
	_safe_content.add_child(_emblem)
	_emblem_caption = Label.new()
	_emblem_caption.text = "Zertifikat"
	_emblem_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emblem_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_emblem_caption, 12, FillTheme.MUTED)
	_safe_content.add_child(_emblem_caption)
	_path = FuehrerscheinPath.new()
	_path.node_pressed.connect(_on_path_node_pressed)
	_safe_content.add_child(_path)


func _build_note() -> void:
	_note = PanelContainer.new()
	_note.custom_minimum_size = Vector2(460, 104)
	var note_style := FillTheme.rounded_style(Color(1.0, 0.99, 0.95, 0.94), 24, 16, 10)
	note_style.shadow_color = Color(0.04, 0.15, 0.18, 0.1)
	note_style.shadow_size = 6
	note_style.shadow_offset = Vector2(0, 3)
	_note.add_theme_stylebox_override("panel", note_style)
	_safe_content.add_child(_note)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	_note.add_child(row)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 2)
	row.add_child(box)
	_note_title = Label.new()
	FillTheme.style_title(_note_title, 15, FillTheme.TEAL_DEEP)
	box.add_child(_note_title)
	_note_text = Label.new()
	_note_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note_text.max_lines_visible = 2
	FillTheme.style_label(_note_text, 13, FillTheme.INK, false)
	box.add_child(_note_text)
	_note_progress = Label.new()
	FillTheme.style_label(_note_progress, 11, FillTheme.MUTED, false)
	box.add_child(_note_progress)
	_speaker_button = Button.new()
	_speaker_button.name = "SpeakButton"
	_speaker_button.custom_minimum_size = Vector2(48, 48)
	_speaker_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_speaker_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_speaker_button.focus_mode = Control.FOCUS_ALL
	_speaker_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_speaker_button.tooltip_text = "Seite vorlesen"
	_speaker_button.accessibility_name = "Seite vorlesen"
	FillTheme.apply_button_skin(_speaker_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 16)
	_speaker_button.pressed.connect(_speak)
	_add_button_icon(_speaker_button, ICON_SPEAKER, 7.0)
	row.add_child(_speaker_button)


func _refresh_all() -> void:
	if _refreshing or _class_label == null:
		return
	_refreshing = true
	_scheme = FuehrerscheinManager.get_scheme(_scheme_id)
	if _scheme.is_empty():
		_scheme_id = "medien"
		_scheme = FuehrerscheinManager.get_scheme(_scheme_id)
	_grade = FuehrerscheinManager.get_level_grade(_scheme_id, _grade)
	_level = FuehrerscheinManager.get_level(_scheme_id, _grade)
	FuehrerscheinManager.try_issue_certificate(_scheme_id, _grade)
	_apply_theme()
	var progress := FuehrerscheinManager.get_level_progress(_scheme_id, _grade)
	accessibility_name = "%s, %s" % [str(_scheme.get("title", "Führerschein")), FuehrerscheinManager.get_grade_label(_grade)]
	_class_label.text = FuehrerscheinManager.get_grade_label(_grade)
	_class_label.add_theme_color_override("font_color", _accent)
	_class_prev.disabled = _grade <= 0
	_class_next.disabled = _grade >= 4
	_rebuild_class_dots()
	_refresh_emblem(progress)
	_rebuild_path(progress)
	_refresh_note(progress)
	_refreshing = false


func _apply_theme() -> void:
	_theme = _scheme.get("theme", {}) if _scheme.get("theme", {}) is Dictionary else {}
	_accent = Color.from_string(str(_scheme.get("color", "#6C5CE7")), FillTheme.MEDIA_PURPLE)
	var background_path := str(_theme.get("background_bleed", ""))
	if background_path.is_empty() or not ResourceLoader.exists(background_path):
		background_path = str(_theme.get("background", "res://assets/ui/fuehrerschein/bg_journey_%s.webp" % _scheme_id))
	_background.texture = _load_texture(background_path)
	_fill.texture = _load_texture(str(_theme.get("fill", "res://assets/mascot/fill_point.png")))
	_emblem.setup(
		_load_texture(str(_theme.get("emblem", "res://assets/ui/fuehrerschein/emblem_%s.png" % _scheme_id))),
		_load_texture(str(_theme.get("emblem_gray", "res://assets/ui/fuehrerschein/emblem_%s_gray.png" % _scheme_id)))
	)
	if _scheme_badge != null:
		var badge_icon: Texture2D = SCHEME_ICONS.get(_scheme_id, null) as Texture2D
		_scheme_badge_icon.texture = badge_icon
		_scheme_badge_icon.visible = badge_icon != null
		_scheme_badge_label.text = str(_scheme.get("short_title", _scheme_id.capitalize()))
		_scheme_badge_label.add_theme_color_override("font_color", _accent)
		_scheme_badge.tooltip_text = str(_scheme.get("title", "Führerschein"))


func _load_texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


func _rebuild_class_dots() -> void:
	for child in _class_dots.get_children():
		child.queue_free()
	for index in 5:
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(8, 8)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var color := _accent if index == _grade else Color("#E7D9B6")
		dot.add_theme_stylebox_override("panel", FillTheme.rounded_style(color, 5, 0, 0))
		_class_dots.add_child(dot)


func _refresh_emblem(progress: Dictionary) -> void:
	var cert_issued := bool(progress.get("certificate_issued", false))
	var total := int(progress.get("total", 0))
	var done := int(progress.get("completed", 0))
	var exam_passed := bool(progress.get("exam_passed", false))
	var state_text := ""
	var tooltip := ""
	if cert_issued:
		state_text = "Geschafft – ansehen"
		tooltip = "Zertifikat ansehen"
		_emblem_caption.text = "Zertifikat ansehen"
		_emblem_caption.add_theme_color_override("font_color", _accent)
	elif done < total:
		state_text = "Noch %d Module" % maxi(0, total - done)
		tooltip = "Es fehlen noch %d Module bis zum Zertifikat." % maxi(0, total - done)
	elif not exam_passed:
		state_text = "Prüfung fehlt"
		tooltip = "Alle Module sind geschafft. Jetzt fehlt noch die Prüfung."
	else:
		state_text = "Fast bereit"
		tooltip = "Das Zertifikat wird gleich freigeschaltet."
	if not cert_issued:
		_emblem_caption.text = "Zertifikat"
		_emblem_caption.add_theme_color_override("font_color", FillTheme.MUTED)
	_emblem.set_state(cert_issued, state_text, tooltip)


func _rebuild_path(progress: Dictionary) -> void:
	var modules := _level_modules()
	var next_index := int(progress.get("next_index", -1))
	var exam_passed := bool(progress.get("exam_passed", false))
	var nodes: Array[Dictionary] = []
	for index in modules.size():
		var module: Dictionary = modules[index] as Dictionary
		var completed := FuehrerscheinManager.is_module_completed(_scheme_id, _grade, index)
		var state := "done" if completed else ("current" if index == next_index else "open")
		nodes.append({
			"kind": "module",
			"index": index,
			"title": str(module.get("title", "Modul")),
			"icon": str(module.get("icon", "")),
			"state": state,
			"stars_text": _module_stars_text(module)
		})
	var exam_state := "passed" if exam_passed else ("ready" if next_index < 0 else "locked")
	nodes.append({
		"kind": "exam",
		"index": -1,
		"title": "Prüfung",
		"icon": "",
		"state": exam_state
	})
	_path.setup(nodes, _scheme_id)


## „★ 12/30“ für Code-Module mit fester Level-Karte (sonst leer).
func _module_stars_text(module: Dictionary) -> String:
	if _scheme_id != "code":
		return ""
	var tasks := CodeLessonLoader.load_tasks_by_id(_grade, str(module.get("section_id", "")))
	if tasks.size() != CodeLessonLoader.MAP_LEVELS or int(tasks[0].get("map", 0)) <= 0:
		return ""
	var total := 0
	for task in tasks:
		total += SaveManager.get_code_stars(str(task.get("id", "")))
	if total <= 0:
		return ""
	return "★ %d/%d" % [total, tasks.size() * 3]


func _refresh_note(progress: Dictionary) -> void:
	var total := int(progress.get("total", 0))
	var done := int(progress.get("completed", 0))
	var next_index := int(progress.get("next_index", -1))
	var exam_passed := bool(progress.get("exam_passed", false))
	var cert_issued := bool(progress.get("certificate_issued", false))
	_note_title.text = "Was du jetzt kannst"
	_note_title.add_theme_color_override("font_color", _accent)
	if cert_issued:
		_note_text.text = "Geschafft – dein Zertifikat ist bereit."
		_note_progress.text = "Alle Module und die Prüfung bestanden."
	elif next_index >= 0:
		var modules := _level_modules()
		var module: Dictionary = modules[next_index] as Dictionary
		_note_text.text = "Jetzt: %s" % str(module.get("title", "Modul"))
		_note_progress.text = "%d/%d Module geschafft" % [done, total]
	elif not exam_passed:
		_note_text.text = "Jetzt: Prüfung mit 10 gemischten Aufgaben"
		_note_progress.text = "Alle Module geschafft."
	else:
		_note_text.text = "Alles geschafft."
		_note_progress.text = "Diese Stufe ist abgeschlossen."


func _change_grade(delta: int) -> void:
	var next_grade := clampi(_grade + delta, 0, 4)
	if next_grade == _grade:
		return
	SFXManager.play_click()
	_grade = next_grade
	SaveManager.set_selected_grade(_grade)
	_refresh_all()


func _on_path_node_pressed(kind: String, index: int) -> void:
	if kind == "exam":
		_on_exam_pressed()
	else:
		_on_module_pressed(index)


func _on_module_pressed(index: int) -> void:
	var modules := _level_modules()
	if index < 0 or index >= modules.size():
		return
	var module: Dictionary = modules[index] as Dictionary
	FuehrerscheinManager.start_module(_scheme_id, _grade, str(module.get("section_id", "")))


func _on_exam_pressed() -> void:
	var progress := FuehrerscheinManager.get_level_progress(_scheme_id, _grade)
	if int(progress.get("completed", 0)) < int(progress.get("total", 0)):
		SFXManager.play_error()
		_show_toast("Erst alle Module abschließen.")
		return
	FuehrerscheinManager.start_exam(_scheme_id, _grade)


func _on_emblem_pressed() -> void:
	if not FuehrerscheinManager.has_certificate(_scheme_id, _grade):
		return
	SFXManager.play_click()
	_show_certificate()


func _show_certificate() -> void:
	_close_overlay()
	var certificate := CERT_SCENE.instantiate() as CertificateView
	if certificate == null:
		return
	add_child(certificate)
	certificate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	certificate.z_index = 100
	certificate.setup(_scheme_id, _grade)
	certificate.closed.connect(_close_overlay)
	_overlay = certificate


func _speak() -> void:
	var progress := FuehrerscheinManager.get_level_progress(_scheme_id, _grade)
	var total := int(progress.get("total", 0))
	var done := int(progress.get("completed", 0))
	var next_text := ""
	if bool(progress.get("certificate_issued", false)):
		next_text = "Dein Zertifikat ist bereit."
	elif int(progress.get("next_index", -1)) >= 0:
		var modules := _level_modules()
		var module: Dictionary = modules[int(progress.get("next_index", 0))] as Dictionary
		next_text = "Nächste Station: %s." % str(module.get("title", "Modul"))
	else:
		next_text = "Die Prüfung wartet."
	var text := "%s. %s. %s. %d von %d Modulen geschafft. %s" % [
		str(_scheme.get("title", "Führerschein")),
		FuehrerscheinManager.get_grade_label(_grade),
		str(_level.get("title", "Stufe")),
		done,
		total,
		next_text
	]
	TTSManager.speak(text, "de")


func _go_home() -> void:
	TTSManager.stop()
	SceneTransition.change_scene(HOME_SCENE)


func _layout() -> void:
	if _home_button == null or _path == null or _safe == null or _stage == null:
		return
	var safe := LayoutManager.safe_insets(size)
	var available := Vector2(
		maxf(1.0, size.x - safe.x - safe.z),
		maxf(1.0, size.y - safe.y - safe.w)
	)
	var stage_scale := minf(available.x / 1280.0, available.y / 720.0)
	_stage.scale = Vector2(stage_scale, stage_scale)
	_stage.position = Vector2(safe.x, safe.y) + (available - Vector2(1280, 720) * stage_scale) * 0.5
	var view_size := _safe_content.size
	_home_button.position = Vector2(18, 14)
	_class_ribbon.position = Vector2(88, 14)
	_scheme_badge.position = Vector2(view_size.x - 214, 14)
	_scheme_badge.size = Vector2(196, 58)
	_emblem_back.position = Vector2((view_size.x - 210.0) * 0.5, 34)
	_emblem_back.size = Vector2(210, 210)
	_emblem.position = Vector2((view_size.x - 220.0) * 0.5, 34)
	_emblem.size = Vector2(220, 200)
	_emblem_caption.position = Vector2((view_size.x - 220.0) * 0.5, 234)
	_emblem_caption.size = Vector2(220, 20)
	_fill.position = Vector2(40, maxf(120.0, view_size.y - 550.0))
	_fill.size = Vector2(175, 220)
	_path.position = Vector2(210, maxf(190.0, view_size.y - 440.0))
	_path.size = Vector2(maxf(320.0, view_size.x - 240.0), 210)
	_note.position = Vector2(60, view_size.y - 160)
	_note.size = Vector2(460, 104)


func _close_overlay() -> void:
	TTSManager.stop()
	if is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null


func _show_toast(message: String) -> void:
	var toast := PanelContainer.new()
	toast.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.TEAL_DEEP, 18, 20, 10))
	toast.z_index = 200
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = message
	FillTheme.style_label(label, 16, FillTheme.WHITE, false)
	toast.add_child(label)
	add_child(toast)
	await get_tree().process_frame
	toast.position = Vector2((size.x - toast.size.x) * 0.5, size.y - toast.size.y - 26.0)
	toast.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(toast, "modulate:a", 1.0, 0.15)
	tween.tween_interval(2.0)
	tween.tween_property(toast, "modulate:a", 0.0, 0.35)
	tween.tween_callback(toast.queue_free)


func _level_modules() -> Array:
	var modules_value: Variant = _level.get("modules", [])
	if modules_value is Array:
		return modules_value as Array
	return []
