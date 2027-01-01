class_name PinSetup
extends Control

signal completed
signal cancelled

var _is_reset := false
var _confirm_step := false
var _first_pin := ""

@onready var subtitle_label: Label = $Center/Card/VBox/Header/HeaderBox/SubtitleLabel
@onready var instruction_label: Label = $Center/Card/VBox/Instruction
@onready var pin_pad: PinPad = $Center/Card/VBox/PinPad
@onready var error_label: Label = $Center/Card/VBox/ErrorLabel
@onready var cancel_button: Button = $Center/Card/VBox/Footer/CancelButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.style_label(subtitle_label, 16, FillTheme.MUTED, false)
	FillTheme.style_label(instruction_label, 19, FillTheme.INK, false)
	FillTheme.style_label(error_label, 16, FillTheme.ERROR, false)
	FillTheme.apply_button_skin(cancel_button, Color("#E4E9EC"), FillTheme.INK, 22)
	pin_pad.pin_submitted.connect(_on_pin_submitted)
	pin_pad.incomplete.connect(_on_pin_incomplete)
	cancel_button.pressed.connect(_on_cancel_pressed)
	_update_texts()


func configure(is_reset: bool) -> void:
	_is_reset = is_reset
	if is_node_ready():
		_update_texts()


func _update_texts() -> void:
	subtitle_label.text = "Neue PIN festlegen" if _is_reset else "PIN einrichten"
	instruction_label.text = "Wiederhole die PIN." if _confirm_step else "Wähle eine 4-stellige PIN für den Elternbereich."
	error_label.text = ""


func _on_pin_submitted(pin: String) -> void:
	if not _confirm_step:
		_first_pin = pin
		_confirm_step = true
		pin_pad.clear()
		SFXManager.play_click()
		_update_texts()
		return
	if pin != _first_pin:
		SFXManager.play_error()
		_confirm_step = false
		_first_pin = ""
		pin_pad.clear()
		_update_texts()
		error_label.text = "Die PINs passen nicht. Bitte beginne von vorne."
		return
	if not SaveManager.set_pin(pin):
		SFXManager.play_error()
		error_label.text = "Die PIN konnte nicht gespeichert werden."
		return
	SFXManager.play_success()
	pin_pad.set_pad_enabled(false)
	completed.emit()


func _on_pin_incomplete() -> void:
	error_label.text = "Bitte gib alle 4 Ziffern ein."


func _on_cancel_pressed() -> void:
	SFXManager.play_click()
	cancelled.emit()
