extends Control

const CERT_SCENE := preload("res://src/core_ui/CertificateView.tscn")
const HOME_SCENE := "res://main.tscn"

const ICON_HOME := preload("res://assets/ui/icon_home.png")
const ICON_SPEAKER := preload("res://assets/ui/icon_speaker.png")
const Decor := preload("res://src/core_ui/stickerbook/StickerbookDecor.gd")
const ICON_DIR := "res://assets/ui/fuehrerschein/icons/"
## Klebeband je Reise: Medien lila/rosa, Code blau/grün.
const TAPES := {"medien": Color("#C9A8F0"), "code": Color("#8CCBE0")}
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
var _paper: HubDecor
var _decor: JourneyDecor
var _safe: MarginContainer
var _safe_content: Control
var _home_button: Button
var _class_ribbon: PanelContainer
var _class_prev: Button
var _class_next: Button
var _class_label: Label
var _class_dots: HBoxContainer
var _fill: TextureRect
var _emblem: CertificateEmblem
var _emblem_caption: Label
var _path: FuehrerscheinPath
var _note: PanelContainer
var _note_title: Label
var _note_text: Label
var _note_progress: Label
var _note_icon: TextureRect
var _note_back: NoteBack
var _scheme_tape: Control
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
	# Heftpapier füllt immer den ganzen Bildschirm (auch 4:3 oder 20:9);
	# Code bekommt feineres Rechenpapier.
	_paper = HubDecor.new()
	_paper.name = "PaperDesk"
	_paper.show_doodles = false
	_paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_paper)
	# Die Reise lebt von der festen 1280×720-Bühne: Nur so sitzen Weg,
	# Stationen und Kritzeleien bei jeder Fenstergröße richtig zueinander.
	_stage = Control.new()
	_stage.name = "Stage"
	_stage.custom_minimum_size = Vector2(1280, 720)
	_stage.size = Vector2(1280, 720)
	_stage.clip_contents = false
	add_child(_stage)
	_decor = JourneyDecor.new()
	_decor.name = "JourneyDecor"
	_decor.position = Vector2.ZERO
	_decor.size = Vector2(1280, 720)
	_stage.add_child(_decor)


func _build_top() -> void:
	_home_button = Button.new()
	_home_button.custom_minimum_size = Vector2(68, 68)
	_home_button.focus_mode = Control.FOCUS_ALL
	_home_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_home_button.tooltip_text = "Zurück in den Garten"
	_home_button.accessibility_name = "Zurück in den Garten"
	GameCard.paper_button(_home_button, GameCard.BUTTON_PAPER, 20)
	_home_button.pressed.connect(_go_home)
	_add_button_icon(_home_button, ICON_HOME, 11.0)
	_safe_content.add_child(_home_button)

	# Klassenwahl als Papierstreifen mit zwei Pfeil-Knöpfen.
	_class_ribbon = PanelContainer.new()
	_class_ribbon.custom_minimum_size = Vector2(300, 68)
	var ribbon_style := FillTheme.rounded_style(GameCard.BUTTON_PAPER, 14, 4, 2)
	ribbon_style.border_color = Color(GameCard.PRINT, 0.75)
	ribbon_style.set_border_width_all(2)
	ribbon_style.shadow_color = Color(0.2, 0.13, 0.05, 0.28)
	ribbon_style.shadow_size = 3
	ribbon_style.shadow_offset = Vector2(2, 4)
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
	class_box.add_theme_constant_override("separation", 2)
	class_row.add_child(class_box)
	_class_label = Label.new()
	_class_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(_class_label, 20, GameCard.INK)
	class_box.add_child(_class_label)
	_class_dots = HBoxContainer.new()
	_class_dots.alignment = BoxContainer.ALIGNMENT_CENTER
	_class_dots.add_theme_constant_override("separation", 5)
	class_box.add_child(_class_dots)
	_class_next = _make_class_arrow("›", "Klasse vor")
	_class_next.pressed.connect(_change_grade.bind(1))
	class_row.add_child(_class_next)

	# Fach-Schild auf Klebeband: Icon, „Medien“/„Code“ und „Führerschein“.
	_scheme_badge = PanelContainer.new()
	_scheme_badge.name = "SchemeBadge"
	_scheme_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scheme_badge.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_safe_content.add_child(_scheme_badge)
	var tape := Decor.TapeTitle.new()
	tape.name = "SchemeTape"
	tape.seed_value = 19
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tape.add_theme_constant_override("margin_left", 22)
	tape.add_theme_constant_override("margin_right", 22)
	tape.add_theme_constant_override("margin_top", 6)
	tape.add_theme_constant_override("margin_bottom", 6)
	_scheme_badge.add_child(tape)
	_scheme_tape = tape
	var badge_row := HBoxContainer.new()
	badge_row.add_theme_constant_override("separation", 10)
	badge_row.alignment = BoxContainer.ALIGNMENT_CENTER
	badge_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tape.add_child(badge_row)
	_scheme_badge_icon = TextureRect.new()
	_scheme_badge_icon.custom_minimum_size = Vector2(40, 40)
	_scheme_badge_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_scheme_badge_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_scheme_badge_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_scheme_badge_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_scheme_badge_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_row.add_child(_scheme_badge_icon)
	var badge_text := VBoxContainer.new()
	badge_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge_text.add_theme_constant_override("separation", -2)
	badge_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_row.add_child(badge_text)
	_scheme_badge_label = Label.new()
	FillTheme.style_title(_scheme_badge_label, 22, GameCard.INK)
	_scheme_badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_text.add_child(_scheme_badge_label)
	var badge_caption := Label.new()
	badge_caption.text = "Führerschein"
	FillTheme.style_label(badge_caption, 16, GameCard.INK, false)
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
	button.custom_minimum_size = Vector2(64, 64)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = tooltip
	button.accessibility_name = tooltip
	button.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color(1, 1, 1, 0), 12, 0, 0))
	button.add_theme_stylebox_override("hover", FillTheme.rounded_style(Color(GameCard.BUTTON_YELLOW, 0.45), 12, 0, 0))
	button.add_theme_stylebox_override("pressed", FillTheme.rounded_style(GameCard.BUTTON_YELLOW, 12, 0, 0))
	button.add_theme_stylebox_override("disabled", FillTheme.rounded_style(Color(1, 1, 1, 0), 12, 0, 0))
	button.add_theme_stylebox_override("focus", FillTheme.focus_style(12))
	button.add_theme_color_override("font_disabled_color", Color(GameCard.PRINT, 0.3))
	FillTheme.style_button_text(button, 30, GameCard.INK)
	return button


func _build_hero() -> void:
	_fill = TextureRect.new()
	_fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_content.add_child(_fill)
	_emblem = CertificateEmblem.new()
	_emblem.show_labels = false
	_emblem.pressed.connect(_on_emblem_pressed)
	_safe_content.add_child(_emblem)
	_emblem_caption = Label.new()
	_emblem_caption.text = "Zertifikat"
	_emblem_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_emblem_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_emblem_caption, 16, GameCard.PRINT)
	_safe_content.add_child(_emblem_caption)
	_path = FuehrerscheinPath.new()
	_path.node_pressed.connect(_on_path_node_pressed)
	_safe_content.add_child(_path)


func _build_note() -> void:
	# Medien: Sprechblase; Code: Karteikarte (Stil kommt in `_apply_theme`).
	_note = PanelContainer.new()
	_note.custom_minimum_size = Vector2(500, 112)
	var note_style := StyleBoxEmpty.new()
	note_style.content_margin_left = 22
	note_style.content_margin_right = 16
	note_style.content_margin_top = 14
	note_style.content_margin_bottom = 12
	_note.add_theme_stylebox_override("panel", note_style)
	_safe_content.add_child(_note)
	_note_back = NoteBack.new()
	_note_back.name = "NoteBack"
	_note_back.show_behind_parent = true
	_note_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note.add_child(_note_back)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_note.add_child(row)
	_note_icon = TextureRect.new()
	_note_icon.name = "NoteIcon"
	_note_icon.custom_minimum_size = Vector2(64, 64)
	_note_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_note_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_note_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_note_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_note_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_note_icon)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_constant_override("separation", 0)
	row.add_child(box)
	_note_title = Label.new()
	FillTheme.style_title(_note_title, 18, GameCard.INK)
	box.add_child(_note_title)
	_note_text = Label.new()
	_note_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note_text.max_lines_visible = 2
	FillTheme.style_label(_note_text, 17, GameCard.INK, false)
	box.add_child(_note_text)
	_note_progress = Label.new()
	FillTheme.style_label(_note_progress, 16, GameCard.PRINT, false)
	box.add_child(_note_progress)
	_speaker_button = Button.new()
	_speaker_button.name = "SpeakButton"
	_speaker_button.custom_minimum_size = Vector2(64, 64)
	_speaker_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_speaker_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_speaker_button.focus_mode = Control.FOCUS_ALL
	_speaker_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_speaker_button.tooltip_text = "Seite vorlesen"
	_speaker_button.accessibility_name = "Seite vorlesen"
	GameCard.paper_button(_speaker_button, GameCard.BUTTON_PAPER, 18)
	_speaker_button.pressed.connect(_speak)
	_add_button_icon(_speaker_button, ICON_SPEAKER, 12.0)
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
	var is_code := _scheme_id == "code"
	_paper.grid_size = 16.0 if is_code else HubDecor.GRID
	_paper.grid_color = Color(0.30, 0.58, 0.62, 0.2) if is_code else HubDecor.GRID_COLOR
	_paper.queue_redraw()
	_decor.scheme_id = _scheme_id
	_decor.accent = _accent
	_path.accent = _accent
	_note_back.style = "index" if is_code else "bubble"
	_note_back.accent = _accent
	_note_back.queue_redraw()
	_fill.texture = _load_texture(str(_theme.get("fill", "res://assets/mascot/fill_point.png")))
	if _scheme_badge != null:
		var badge_icon: Texture2D = SCHEME_ICONS.get(_scheme_id, null) as Texture2D
		_scheme_badge_icon.texture = badge_icon
		_scheme_badge_icon.visible = badge_icon != null
		_scheme_badge_label.text = str(_scheme.get("short_title", _scheme_id.capitalize()))
		_scheme_badge.tooltip_text = str(_scheme.get("title", "Führerschein"))
		_scheme_tape.set("color", TAPES.get(_scheme_id, Color("#F6C945")))
		_scheme_tape.queue_redraw()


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
		var color := _accent if index == _grade else Color(GameCard.PRINT, 0.3)
		dot.add_theme_stylebox_override("panel", FillTheme.rounded_style(color, 5, 0, 0))
		_class_dots.add_child(dot)


func _refresh_emblem(progress: Dictionary) -> void:
	var cert_issued := bool(progress.get("certificate_issued", false))
	var total := int(progress.get("total", 0))
	var done := int(progress.get("completed", 0))
	var exam_passed := bool(progress.get("exam_passed", false))
	var icons: Array[Texture2D] = []
	for module in _level_modules():
		icons.append(_load_texture(ICON_DIR + str((module as Dictionary).get("icon", "")) + ".png"))
	_emblem.setup_card("punch" if _scheme_id == "code" else "press", _accent, FuehrerscheinManager.get_grade_label(_grade), icons, done, total)
	var state_text := ""
	var tooltip := ""
	if cert_issued:
		state_text = "Geschafft – ansehen"
		tooltip = "Zertifikat ansehen"
		_emblem_caption.text = "Zertifikat ansehen"
		_emblem_caption.add_theme_color_override("font_color", _accent.darkened(0.15))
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
		_emblem_caption.add_theme_color_override("font_color", GameCard.PRINT)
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
	_note_title.add_theme_color_override("font_color", _accent.darkened(0.2))
	_note_icon.texture = null
	if cert_issued:
		_note_icon.texture = FuehrerscheinFlag.FLAG_TEXTURE
		_note_text.text = "Geschafft – dein Zertifikat ist bereit."
		_note_progress.text = "Alle Module und die Prüfung bestanden."
	elif next_index >= 0:
		var modules := _level_modules()
		var module: Dictionary = modules[next_index] as Dictionary
		_note_text.text = ("▶ Jetzt: %s" if _scheme_id == "code" else "Jetzt: %s") % str(module.get("title", "Modul"))
		_note_icon.texture = _load_texture(ICON_DIR + str(module.get("icon", "")) + ".png")
		_note_progress.text = "%d/%d Module geschafft" % [done, total]
	elif not exam_passed:
		_note_text.text = "Jetzt: Prüfung mit 10 gemischten Aufgaben"
		_note_icon.texture = FuehrerscheinFlag.FLAG_TEXTURE
		_note_progress.text = "Alle Module geschafft."
	else:
		_note_icon.texture = FuehrerscheinFlag.FLAG_TEXTURE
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
	_home_button.position = Vector2(40, 14)
	_home_button.size = Vector2(68, 68)
	_class_ribbon.position = Vector2(122, 14)
	_class_ribbon.size = Vector2(300, 68)
	var badge_size := _scheme_badge.get_combined_minimum_size()
	_scheme_badge.size = badge_size
	_scheme_badge.position = Vector2(view_size.x - badge_size.x - 24.0, 18)
	_emblem.position = Vector2((view_size.x - 220.0) * 0.5, 40)
	_emblem.size = Vector2(220, 170)
	_emblem_caption.position = Vector2((view_size.x - 220.0) * 0.5, 214)
	_emblem_caption.size = Vector2(220, 24)
	_fill.position = Vector2(40, maxf(120.0, view_size.y - 550.0))
	_fill.size = Vector2(175, 220)
	_path.position = Vector2(210, maxf(190.0, view_size.y - 440.0))
	_path.size = Vector2(maxf(320.0, view_size.x - 240.0), 210)
	_note.position = Vector2(60, view_size.y - 156)
	_note.size = Vector2(500, 112)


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


## Hintergrund der Notiz „Was du jetzt kannst“: Medien = Sprechblase,
## Code = Karteikarte mit rotem Kopfstrich und blauen Linien.
class NoteBack:
	extends Control

	var style := "bubble"
	var accent := Color("#6C5CE7")

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		var pad := Vector4(22, 14, 16, 12)
		var rect := Rect2(Vector2(-pad.x, -pad.y), size + Vector2(pad.x + pad.z, pad.y + pad.w))
		if rect.size.x < 40.0:
			return
		var outline := PaperDraw.torn_rect(rect, 13, 1.0)
		var shadow := PackedVector2Array()
		for point in outline:
			shadow.append(point + Vector2(3, 6))
		if style == "index":
			draw_colored_polygon(shadow, Color(0.12, 0.08, 0.03, 0.22))
			draw_colored_polygon(outline, Color("#FFFFFF"))
			draw_line(Vector2(rect.position.x + 4, rect.position.y + 44), Vector2(rect.end.x - 4, rect.position.y + 44), Color(0.86, 0.36, 0.36, 0.55), 2.0)
			var y := rect.position.y + 66.0
			while y < rect.end.y - 6.0:
				draw_line(Vector2(rect.position.x + 4, y), Vector2(rect.end.x - 4, y), Color(0.47, 0.62, 0.80, 0.35), 1.0)
				y += 22.0
			PaperDraw.marker(self, PaperDraw.wobble_rect(rect, 14, 0.8, 4.0), Color(GameCard.PRINT, 0.55), 2.0)
			return
		# Sprechblase mit Zipfel nach oben links (Fill spricht).
		var tail := PackedVector2Array([
			Vector2(rect.position.x + 38, rect.position.y + 2),
			Vector2(rect.position.x + 24, rect.position.y - 26),
			Vector2(rect.position.x + 70, rect.position.y + 2)
		])
		var bubble := PaperDraw.wobble_rect(rect, 15, 0.9, 26.0)
		var base := PaperDraw.wobble_rect(rect, 15, 0.0, 26.0).slice(0, -1)
		var bubble_shadow := PackedVector2Array()
		for point in base:
			bubble_shadow.append(point + Vector2(3, 6))
		draw_colored_polygon(bubble_shadow, Color(0.12, 0.08, 0.03, 0.18))
		draw_colored_polygon(base, Color("#FFFDF6"))
		draw_colored_polygon(tail, Color("#FFFDF6"))
		PaperDraw.marker(self, bubble, Color(accent, 0.75), 2.4)
		PaperDraw.marker(self, PackedVector2Array([tail[0], tail[1], tail[2]]), Color(accent, 0.75), 2.4)
