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

var _lock_until: int = 0
var _last_lock_second: int = -1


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
	_refresh_lock_state()


func _process(_delta: float) -> void:
	if _lock_until <= 0:
		return
	var remaining := SaveManager.get_pin_lock_remaining()
	if remaining <= 0:
		_release_lock()
		return
	if remaining != _last_lock_second:
		_last_lock_second = remaining
		error_label.add_theme_color_override("font_color", FillTheme.ERROR)
		error_label.text = "Zu viele Versuche. Bitte warte noch %d Sekunden." % remaining


func _refresh_lock_state() -> void:
	var remaining := SaveManager.get_pin_lock_remaining()
	if remaining > 0:
		_begin_lock(remaining)


func _on_pin_submitted(pin: String) -> void:
	if SaveManager.get_pin_lock_remaining() > 0:
		_begin_lock(SaveManager.get_pin_lock_remaining())
		pin_pad.clear()
		return
	if SaveManager.verify_pin(pin):
		SaveManager.reset_pin_failures()
		SFXManager.play_success()
		error_label.add_theme_color_override("font_color", FillTheme.SUCCESS)
		error_label.text = "PIN richtig."
		pin_pad.set_pad_enabled(false)
		await get_tree().create_timer(0.25).timeout
		unlocked.emit()
		return
	SFXManager.play_error()
	pin_pad.clear()
	var locked_for := SaveManager.register_pin_failure()
	if locked_for > 0:
		_begin_lock(SaveManager.get_pin_lock_remaining())
		return
	var left := SaveManager.get_pin_attempts_left()
	error_label.add_theme_color_override("font_color", FillTheme.ERROR)
	if left == 1:
		error_label.text = "Das war leider nicht richtig. Noch ein Versuch."
	else:
		error_label.text = "Das war leider nicht richtig. Noch %d Versuche." % left
	_shake_card()


func _begin_lock(seconds: int) -> void:
	_lock_until = int(Time.get_unix_time_from_system()) + maxi(1, seconds)
	_last_lock_second = -1
	pin_pad.clear()
	pin_pad.set_pad_enabled(false)
	SFXManager.play_error()
	_shake_card()


func _release_lock() -> void:
	_lock_until = 0
	_last_lock_second = -1
	pin_pad.set_pad_enabled(true)
	error_label.add_theme_color_override("font_color", FillTheme.MUTED)
	error_label.text = "Du kannst es jetzt erneut versuchen."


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
	if SaveManager.is_reduced_motion():
		return
	card.pivot_offset = card.size * 0.5
	var tween := create_tween()
	tween.tween_property(card, "rotation_degrees", 1.6, 0.05)
	tween.tween_property(card, "rotation_degrees", -1.6, 0.08)
	tween.tween_property(card, "rotation_degrees", 1.0, 0.06)
	tween.tween_property(card, "rotation_degrees", 0.0, 0.06)
