extends SceneTree

# Prüft, dass Systemtöne und Tierstimmen/Audio-Aufgaben getrennte Regler haben.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-audio godot --headless --path . \
#     --script res://tools/check_audio.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	# Autoloads sind beim Start eines --script-Laufs noch nicht als globale
	# Namen auflösbar; deshalb dynamisch über den Szenenbaum zugreifen.
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	var sfx: Variant = root.get_node_or_null("/root/SFXManager")
	var animals: Variant = root.get_node_or_null("/root/AnimalSounds")
	if sm == null or sfx == null or animals == null:
		printerr("check_audio: Autoloads fehlen.")
		quit(1)
		return
	sm.call("set_sfx_volume", 0.2)
	sm.call("set_media_volume", 0.8)
	sfx.call("set_volume", 0.2)
	sfx.call("set_media_volume", 0.8)

	if absf(float(sm.call("get_sfx_volume")) - 0.2) > 0.001:
		errors.append("SFX-Lautstärke wurde nicht gespeichert.")
	if absf(float(sm.call("get_media_volume")) - 0.8) > 0.001:
		errors.append("Medien-Lautstärke wurde nicht gespeichert.")
	if absf(float(sfx.call("get_media_volume")) - 0.8) > 0.001:
		errors.append("SFXManager übernimmt die Medien-Lautstärke nicht.")

	var players: Array = sfx.get("_players")
	if players.is_empty():
		errors.append("SFXManager hat keinen Player-Pool.")
	else:
		var animal_before := int(sfx.get("_next_player"))
		if not bool(animals.call("play", "hund")):
			errors.append("Tierstimme 'hund' konnte nicht abgespielt werden.")
		else:
			var animal_player := players[animal_before % players.size()] as AudioStreamPlayer
			var expected_media_db := linear_to_db(0.8)
			if absf(animal_player.volume_db - expected_media_db) > 0.1:
				errors.append("Tierstimme nutzt nicht die Medien-Lautstärke (%0.2f dB)." % animal_player.volume_db)
		var click_before := int(sfx.get("_next_player"))
		sfx.call("play", "click")
		var click_player := players[click_before % players.size()] as AudioStreamPlayer
		var expected_sfx_db := linear_to_db(0.2)
		if absf(click_player.volume_db - expected_sfx_db) > 0.1:
			errors.append("Systemton nutzt nicht die SFX-Lautstärke (%0.2f dB)." % click_player.volume_db)
	for player in players:
		(player as AudioStreamPlayer).stop()

	if errors.is_empty():
		print("check_audio: OK (Systemtöne und Medien getrennt)")
		quit(0)
		return
	for message in errors:
		printerr("check_audio: " + message)
	quit(1)
