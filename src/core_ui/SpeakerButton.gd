class_name SpeakerButton
extends Button

signal speak_requested


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.apply_button_skin(self, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(self, 17, FillTheme.TEAL_DEEP)
	FillTheme.apply_icon_filter(self, icon)
	pressed.connect(_on_pressed)


func _on_pressed() -> void:
	SFXManager.play_click()
	speak_requested.emit()
