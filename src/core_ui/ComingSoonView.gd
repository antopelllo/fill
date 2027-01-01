class_name ComingSoonView
extends Control

signal back_requested

var _subject_name := "Fill"
var _message := "Dieses Fach wird gerade vorbereitet!"
var _bob_tween: Tween

@onready var heading: Label = $RootMargin/VBox/Heading
@onready var fill_texture: TextureRect = $RootMargin/VBox/CenterArea/FillPose
@onready var subject_pill: PanelContainer = $RootMargin/VBox/CenterArea/SubjectPill
@onready var subject_label: Label = $RootMargin/VBox/CenterArea/SubjectPill/SubjectLabel
@onready var message_label: Label = $RootMargin/VBox/CenterArea/Message
@onready var back_button: Button = $RootMargin/VBox/CenterArea/BackButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.style_title(heading, 34, FillTheme.WHITE)
	FillTheme.style_label(message_label, 25, FillTheme.WHITE, false)
	FillTheme.style_label(subject_label, 17, FillTheme.TEAL_DEEP, true)
	subject_pill.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.YELLOW, 16, 16, 4))
	FillTheme.apply_button_skin(back_button, FillTheme.YELLOW, FillTheme.TEAL_DEEP, 38)
	back_button.pressed.connect(_on_back_pressed)
	_apply_content()
	_start_bob()


func setup(subject_name: String, message: String) -> void:
	_subject_name = subject_name
	_message = message
	if is_node_ready():
		_apply_content()


func _apply_content() -> void:
	subject_label.text = _subject_name
	message_label.text = _message


func _start_bob() -> void:
	if SaveManager.is_reduced_motion():
		return
	await get_tree().process_frame
	fill_texture.pivot_offset = fill_texture.size * 0.5
	_bob_tween = create_tween().set_loops()
	_bob_tween.tween_property(fill_texture, "scale", Vector2(1.02, 1.02), 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_bob_tween.tween_property(fill_texture, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _on_back_pressed() -> void:
	SFXManager.play_click()
	back_requested.emit()
