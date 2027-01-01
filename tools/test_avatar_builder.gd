extends Node

var _errors: Array[String] = []


func _check(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("test_avatar_builder: " + message)


func _ready() -> void:
	await get_tree().process_frame
	var packed := load("res://src/core_ui/ProfileSetup.tscn") as PackedScene
	_check(packed != null, "ProfileSetup.tscn lädt nicht")
	if packed == null:
		_finish()
		return
	var setup := packed.instantiate() as ProfileSetup
	_check(setup != null, "ProfileSetup instanziiert nicht")
	if setup == null:
		_finish()
		return
	add_child(setup)
	await get_tree().process_frame
	await get_tree().process_frame

	var config: Dictionary = setup.get("_config")
	_check(not config.is_empty(), "Startkonfiguration fehlt")
	_check(AvatarComposer.texture_for_config(config) != null, "Startkonfiguration rendert nicht")
	var preview := setup.get("_preview") as TextureRect
	_check(preview.texture != null, "Live-Vorschau fehlt")

	var options: Dictionary = setup.get("_option_buttons")
	var swatches: Dictionary = setup.get("_swatch_buttons")
	print("options: styles=%d outfits=%d accessories=%d faces=%d skins=%d hair=%d eyes=%d" % [
		(options["style"] as Dictionary).size(), (options["outfit"] as Dictionary).size(),
		(options["accessory"] as Dictionary).size(), (options["face"] as Dictionary).size(),
		(swatches["skin"] as Dictionary).size(), (swatches["hair"] as Dictionary).size(),
		(swatches["eye"] as Dictionary).size()])
	_check((options["style"] as Dictionary).size() == 12, "12 Frisuren erwartet")
	_check((options["outfit"] as Dictionary).size() == 8, "8 Outfits erwartet")
	_check((options["accessory"] as Dictionary).size() == 10, "10 Accessoires erwartet")
	_check((swatches["skin"] as Dictionary).size() == 8, "8 Hauttöne erwartet")
	_check((swatches["hair"] as Dictionary).size() == 10, "10 Haarfarben erwartet")
	_check((swatches["eye"] as Dictionary).size() == 5, "5 Augenfarben erwartet")

	# Kategorie-Tabs
	setup.call("_on_category_pressed", "hair")
	var panels: Dictionary = setup.get("_category_panels")
	_check((panels["hair"] as Control).visible and not (panels["body"] as Control).visible, "Kategorie-Tab schaltet nicht um")

	# Hut auf Dutt muss automatisch ausgeschaltet werden
	setup.call("_on_option_pressed", "style", "bun")
	setup.call("_on_option_pressed", "accessory", "beanie")
	config = setup.get("_config")
	_check(str(config["accessory"]) == "none", "Beanie auf Dutt muss deaktiviert werden")
	var accessory_buttons: Dictionary = options["accessory"]
	_check((accessory_buttons["beanie"] as Button).disabled, "Beanie-Button muss deaktiviert sein")
	setup.call("_on_option_pressed", "accessory", "bow")
	_check(str((setup.get("_config") as Dictionary)["accessory"]) == "bow", "Schleife muss auf Dutt erlaubt sein")

	# Freie Kombination
	setup.call("_on_option_pressed", "skin", "rich")
	setup.call("_on_option_pressed", "hair", "pink")
	setup.call("_on_option_pressed", "eye", "blue")
	setup.call("_on_option_pressed", "face", "open")
	setup.call("_on_option_pressed", "outfit", "teal")
	setup.call("_on_option_pressed", "bg", "peach")
	setup.call("_on_option_pressed", "gender", "m")
	config = setup.get("_config")
	_check(str(config["skin"]) == "rich" and str(config["hair"]) == "pink" and str(config["gender"]) == "m", "Optionen werden nicht übernommen")
	_check(AvatarComposer.texture_for_config(config) != null, "Freie Kombination rendert nicht")
	_check(preview.texture != null, "Vorschau nach Änderung fehlt")
	for path in AvatarComposer.layer_paths(config):
		_check(ResourceLoader.exists(path), "Teil fehlt: " + path)
	print("config: ", AvatarComposer.config_key(config))

	# Zufall + Reset
	setup.call("_on_random_pressed")
	config = setup.get("_config")
	_check(AvatarComposer.texture_for_config(config) != null, "Zufallsavatar rendert nicht")
	setup.call("_on_reset_pressed")
	_check(preview.texture != null, "Reset-Vorschau fehlt")

	# Speichern als freie Konfiguration
	var name_edit: LineEdit = setup.get("_name_edit")
	name_edit.text = "Testkind"
	setup.call("_on_primary_pressed")
	_check(SaveManager.get_profile_avatar() == "custom", "Custom-Avatar muss gespeichert werden")
	var saved: Dictionary = SaveManager.get_profile_avatar_config()
	_check(not saved.is_empty(), "Avatar-Konfiguration fehlt im Spielstand")
	_check(AvatarComposer.texture_for_profile(SaveManager.get_profile()) != null, "Gespeicherter Avatar rendert nicht")

	# Neu öffnen: gespeicherte Konfiguration muss wieder da sein
	setup.queue_free()
	await get_tree().process_frame
	var reopened := packed.instantiate() as ProfileSetup
	add_child(reopened)
	await get_tree().process_frame
	await get_tree().process_frame
	var reopened_config: Dictionary = reopened.get("_config")
	_check(AvatarComposer.config_key(reopened_config) == AvatarComposer.config_key(saved), "Gespeicherte Konfiguration wird nicht geladen")
	_check((reopened.get("_preview") as TextureRect).texture != null, "Vorschau nach erneutem Öffnen fehlt")
	reopened.queue_free()
	await get_tree().process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("OK: avatar builder")
		get_tree().quit(0)
	else:
		for error in _errors:
			printerr("test_avatar_builder: " + error)
		get_tree().quit(1)
