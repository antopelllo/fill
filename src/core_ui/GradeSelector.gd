class_name GradeSelector
extends Control

signal back_requested
signal start_requested(subject_id: String, grade: int)

const ICON_HOME := preload("res://assets/ui/icon_home.png")
const GRADE_LABELS := ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]
const TAPE_DEFAULT := Color("#F6C945")
## Innenabstand des Auswahl-Zettels (links, oben, rechts, unten).
const CARD_PADDING := Vector4(56, 34, 44, 32)


var _subject: Dictionary = {}
var _selected_grade := 0
var _grade_buttons: Array[Button] = []

@onready var back_button: Button = $RootMargin/VBox/Header/BackButton
@onready var subject_icon: TextureRect = $RootMargin/VBox/Header/SubjectIconFrame/SubjectIcon
@onready var title_label: Label = $RootMargin/VBox/Header/TitleBox/TitleLabel
@onready var subtitle_label: Label = $RootMargin/VBox/Header/TitleBox/SubtitleLabel
@onready var prompt_label: Label = $RootMargin/VBox/Center/Card/VBox/TopRow/PromptBox/Prompt
@onready var prompt_hint: Label = $RootMargin/VBox/Center/Card/VBox/TopRow/PromptBox/PromptHint
@onready var grade_row: HBoxContainer = $RootMargin/VBox/Center/Card/VBox/GradeRow
@onready var start_button: Button = $RootMargin/VBox/Center/Card/VBox/StartRow/StartButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	_build_paper_look()
	FillTheme.style_title(title_label, 32, GameCard.INK)
	FillTheme.style_label(subtitle_label, 16, GameCard.PRINT, false)
	FillTheme.style_title(prompt_label, 26, GameCard.INK)
	FillTheme.style_label(prompt_hint, 14, GameCard.PRINT, false)
	back_button.tooltip_text = "Zurück zum Start"
	back_button.accessibility_name = "Zurück zum Start"
	GameCard.paper_button(back_button, GameCard.BUTTON_PAPER, 20)
	_add_button_icon(back_button, ICON_HOME, 7.0)
	back_button.pressed.connect(_on_back_pressed)
	start_button.pressed.connect(_on_start_pressed)
	FillTheme.style_button_text(start_button, 24, FillTheme.WHITE)
	start_button.disabled = true
	_add_speaker_button()
	if not _subject.is_empty():
		_apply_subject()


## Heft-Look wie Mini-Spiele-Auswahl und Stickerbuch: Karopapier als
## Hintergrund, die Auswahl als Zettel mit Klebeband, das Fach-Symbol als
## kleines Foto.
func _build_paper_look() -> void:
	for node_name in ["Background", "Blob"]:
		var old := get_node_or_null(node_name) as CanvasItem
		if old != null:
			old.visible = false
	var paper := HubDecor.new()
	paper.name = "PaperDesk"
	add_child(paper)
	move_child(paper, 0)
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := get_node_or_null("RootMargin/VBox/Header/SubjectIconFrame") as PanelContainer
	if frame != null:
		var photo := FillTheme.rounded_style(Color.WHITE, 6, 8, 8)
		photo.border_color = Color(GameCard.PRINT, 0.5)
		photo.set_border_width_all(2)
		photo.shadow_color = Color(0.2, 0.13, 0.05, 0.22)
		photo.shadow_size = 3
		photo.shadow_offset = Vector2(2, 4)
		frame.add_theme_stylebox_override("panel", photo)
	GameCard.dress_card(get_node_or_null("RootMargin/VBox/Center/Card") as PanelContainer, TAPE_DEFAULT, 5, true, CARD_PADDING)


func _add_speaker_button() -> void:
	var top_row := get_node_or_null("RootMargin/VBox/Center/Card/VBox/TopRow") as HBoxContainer
	if top_row == null:
		return
	var speak := Button.new()
	speak.text = "Vorlesen"
	speak.icon = load("res://assets/ui/icon_speaker.png") as Texture2D
	FillTheme.apply_icon_filter(speak, speak.icon)
	speak.custom_minimum_size = Vector2(120, 44)
	speak.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	speak.focus_mode = Control.FOCUS_ALL
	speak.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	GameCard.paper_button(speak, GameCard.BUTTON_PAPER, 14)
	speak.pressed.connect(func() -> void: TTSManager.speak("Welche Klasse passt zu dir?", "de"))
	top_row.add_child(speak)


func setup(subject: Dictionary) -> void:
	_subject = subject.duplicate(true)
	if is_node_ready():
		_apply_subject()


func _apply_subject() -> void:
	if _subject.is_empty():
		return
	var subject_id := str(_subject.get("id", ""))
	var base := FillTheme.subject_color(_subject)
	var display_name := str(_subject.get("display_name", "Fach"))
	title_label.text = FillTheme.subject_display_name(subject_id, display_name)
	title_label.add_theme_color_override("font_color", GameCard.INK)
	# Fachname auf Klebeband in der Fachfarbe, links über dem Untertitel.
	GameCard.put_on_tape(title_label, base.lightened(0.25), 6)
	var tape := title_label.get_parent() as CanvasItem
	if tape != null and tape.name == "TitleTape":
		tape.set("color", base.lightened(0.25))
		tape.queue_redraw()
		var holder := tape.get_parent() as Control
		if holder != null:
			holder.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var back := get_node_or_null("RootMargin/VBox/Center/Card/PaperBack")
	if back != null:
		back.set("tape_color", base)
		back.call("queue_redraw")
	subtitle_label.text = str(FillTheme.subject_style(subject_id).get("subtitle", _subject.get("tagline", "")))
	subject_icon.texture = FillTheme.subject_icon(subject_id)
	FillTheme.apply_icon_filter(subject_icon, subject_icon.texture)
	GameCard.paper_button(start_button, GameCard.BUTTON_YELLOW, 24)
	start_button.disabled = false
	var saved_grade := SaveManager.get_selected_grade()
	if SubjectRegistry.is_grade_supported(subject_id, saved_grade):
		_selected_grade = saved_grade
	else:
		_selected_grade = _first_supported_grade(subject_id)
	_build_grade_buttons()



func _build_grade_buttons() -> void:
	for button in _grade_buttons:
		if is_instance_valid(button):
			button.queue_free()
	_grade_buttons.clear()
	var subject_id := str(_subject.get("id", ""))
	for grade in range(GRADE_LABELS.size()):
		var button := Button.new()
		button.text = GRADE_LABELS[grade]
		button.custom_minimum_size = Vector2(152, 78)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_override("font", FillTheme.bold_font())
		button.add_theme_font_size_override("font_size", 18)
		button.pressed.connect(_on_grade_pressed.bind(grade))
		grade_row.add_child(button)
		_grade_buttons.append(button)
		if not SubjectRegistry.is_grade_supported(subject_id, grade):
			button.disabled = true
	_update_grade_styles()


func _update_grade_styles() -> void:
	var base := FillTheme.subject_color(_subject)
	for grade in _grade_buttons.size():
		var button := _grade_buttons[grade]
		# Papier-Kärtchen; das gewählte ist in der Fachfarbe eingefärbt und
		# hat einen kräftigen Filzstift-Rand.
		if button.disabled:
			GameCard.paper_button(button, GameCard.BUTTON_OFF, 18)
		elif grade == _selected_grade:
			GameCard.paper_button(button, base.lightened(0.55), 18)
			_add_border(button, base.darkened(0.25), 4)
		else:
			GameCard.paper_button(button, GameCard.BUTTON_PAPER, 18)


func _add_border(button: Button, color: Color, width: int) -> void:
	for state in ["normal", "hover", "pressed"]:
		var style := button.get_theme_stylebox(state) as StyleBoxFlat
		if style != null:
			style.border_color = color
			style.border_width_left = width
			style.border_width_right = width
			style.border_width_top = width
			style.border_width_bottom = width


func _first_supported_grade(subject_id: String) -> int:
	for grade in range(GRADE_LABELS.size()):
		if SubjectRegistry.is_grade_supported(subject_id, grade):
			return grade
	return 0


func _on_grade_pressed(grade: int) -> void:
	if not SubjectRegistry.is_grade_supported(str(_subject.get("id", "")), grade):
		return
	SFXManager.play_click()
	_selected_grade = grade
	_update_grade_styles()


func _on_start_pressed() -> void:
	SFXManager.play_pop()
	start_requested.emit(str(_subject.get("id", "")), _selected_grade)


func _on_back_pressed() -> void:
	SFXManager.play_click()
	back_requested.emit()


func _add_button_icon(button: Button, texture: Texture2D, inset: float) -> void:
	var icon := TextureRect.new()
	icon.name = "HomeIcon"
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
