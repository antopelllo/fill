class_name PinDialog
extends Control

signal unlocked
signal cancelled
signal reset_requested

@onready var card: PanelContainer = $Center/Card
@onready var title_label: Label = $Center/Card/VBox/Header/HeaderBox/TitleLabel
@onready var subtitle_label: Label = $Center/Card/VBox/Header/HeaderBox/SubtitleLabel
@onready var instruction_label: Label = $Center/Card/VBox/Instruction
@onready var pin_pad: PinPad = $Center/Card/VBox/PinPad
@onready var error_label: Label = $Center/Card/VBox/ErrorLabel
@onready var forgot_button: Button = $Center/Card/VBox/Footer/ForgotButton
@onready var cancel_button: Button = $Center/Card/VBox/Footer/CancelButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.style_title(title_label, 30, FillTheme.TEAL_DEEP)
	FillTheme.style_label(subtitle_label, 16, FillTheme.MUTED, false)
	FillTheme.style_label(instruction_label, 19, FillTheme.INK, false)
	FillTheme.style_label(error_label, 16, FillTheme.ERROR, false)
	FillTheme.apply_button_skin(cancel_button, Color("#E4E9EC"), FillTheme.INK, 22)
	forgot_button.flat = true
	forgot_button.add_theme_font_override("font", FillTheme.bold_font())
	forgot_button.add_theme_font_size_override("font_size", 16)
	forgot_button.add_theme_color_override("font_color", FillTheme.TEAL_DEEP)
	forgot_button.add_theme_color_override("font_hover_color", FillTheme.TEAL)
	forgot_button.add_theme_color_override("font_pressed_color", FillTheme.TEAL_DEEP)
	pin_pad.pin_submitted.connect(_on_pin_submitted)
	pin_pad.incomplete.connect(_on_pin_incomplete)
	forgot_button.pressed.connect(_on_forgot_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)


func _on_pin_submitted(pin: String) -> void:
	if SaveManager.verify_pin(pin):
		SFXManager.play_success()
		error_label.add_theme_color_override("font_color", FillTheme.SUCCESS)
		error_label.text = "PIN richtig."
		pin_pad.set_pad_enabled(false)
		await get_tree().create_timer(0.25).timeout
		unlocked.emit()
		return
	SFXManager.play_error()
	error_label.add_theme_color_override("font_color", FillTheme.ERROR)
	error_label.text = "Das war leider nicht richtig. Versuch es noch einmal."
	pin_pad.clear()
	_shake_card()


func _on_pin_incomplete() -> void:
	error_label.add_theme_color_override("font_color", FillTheme.ERROR)
	error_label.text = "Bitte gib alle 4 Ziffern ein."


func _on_forgot_pressed() -> void:
	SFXManager.play_click()
	reset_requested.emit()


func _on_cancel_pressed() -> void:
	SFXManager.play_click()
	cancelled.emit()


func _shake_card() -> void:
	card.pivot_offset = card.size * 0.5
	var tween := create_tween()
	tween.tween_property(card, "rotation_degrees", 1.6, 0.05)
	tween.tween_property(card, "rotation_degrees", -1.6, 0.08)
	tween.tween_property(card, "rotation_degrees", 1.0, 0.06)
	tween.tween_property(card, "rotation_degrees", 0.0, 0.06)
