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
	var music: Variant = root.get_node_or_null("/root/MusicManager")
	var animals: Variant = root.get_node_or_null("/root/AnimalSounds")
	if sm == null or sfx == null or music == null or animals == null:
		printerr("check_audio: Autoloads fehlen.")
		quit(1)
		return
	sm.call("set_sfx_volume", 0.2)
	sm.call("set_media_volume", 0.8)
	sm.call("set_music_volume", 0.35)
	sfx.call("set_volume", 0.2)
	sfx.call("set_media_volume", 0.8)
	music.call("set_volume", 0.35)

	if absf(float(sm.call("get_sfx_volume")) - 0.2) > 0.001:
		errors.append("SFX-Lautstärke wurde nicht gespeichert.")
	if absf(float(sm.call("get_media_volume")) - 0.8) > 0.001:
		errors.append("Medien-Lautstärke wurde nicht gespeichert.")
	if absf(float(sfx.call("get_media_volume")) - 0.8) > 0.001:
		errors.append("SFXManager übernimmt die Medien-Lautstärke nicht.")
	if absf(float(sm.call("get_music_volume")) - 0.35) > 0.001:
		errors.append("Musik-Lautstärke wurde nicht gespeichert.")
	if absf(float(music.call("get_volume")) - 0.35) > 0.001:
		errors.append("MusicManager übernimmt die Musik-Lautstärke nicht.")
	var music_stream := load("res://assets/audio/music/fill_study_loop.ogg")
	if not music_stream is AudioStreamOggVorbis:
		errors.append("Lern-Loop fehlt oder ist kein OGG-Stream.")
	else:
		var ogg := music_stream as AudioStreamOggVorbis
		if not ogg.loop:
			errors.append("Lern-Loop hat kein Loop-Flag.")
		if ogg.get_length() < 70.0 or ogg.get_length() > 75.0:
			errors.append("Lern-Loop hat eine unerwartete Länge: %0.2f s" % ogg.get_length())
	var music_player := music.get("_player") as AudioStreamPlayer
	if music_player == null or music_player.stream == null:
		errors.append("MusicManager hat keinen Player mit Stream.")

	var players: Array = sfx.get("_players")
	if players.is_empty():
		errors.append("SFXManager hat keinen Player-Pool.")
	else:
		var expected_media_db := linear_to_db(0.8)
		var animal_before := int(sfx.get("_next_player"))
		if not bool(animals.call("play", "hund")):
			errors.append("Tierstimme 'hund' konnte nicht abgespielt werden.")
		else:
			var animal_player := players[animal_before % players.size()] as AudioStreamPlayer
			if absf(animal_player.volume_db - expected_media_db) > 0.1:
				errors.append("Tierstimme nutzt nicht die Medien-Lautstärke (%0.2f dB)." % animal_player.volume_db)
		var click_before := int(sfx.get("_next_player"))
		sfx.call("play", "click")
		var click_player := players[click_before % players.size()] as AudioStreamPlayer
		var expected_sfx_db := linear_to_db(0.2)
		if absf(click_player.volume_db - expected_sfx_db) > 0.1:
			errors.append("Systemton nutzt nicht die SFX-Lautstärke (%0.2f dB)." % click_player.volume_db)
		for sound in (animals.call("all") as Array):
			var sound_id := str((sound as Dictionary).get("id", ""))
			var sound_file := str(animals.call("audio_path", sound_id))
			if sound_file.is_empty() or not ResourceLoader.exists(sound_file):
				errors.append("Audio fehlt für '%s': %s" % [sound_id, sound_file])
			elif not (load(sound_file) is AudioStream):
				errors.append("Audio lädt nicht als Stream: %s" % sound_file)
			if String(animals.call("image_path", sound_id)).is_empty():
				errors.append("Bildpfad fehlt für '%s'." % sound_id)
		if not bool(animals.call("has_sound", "auto")):
			errors.append("Geräusch 'auto' fehlt im Manifest.")
		elif String(animals.call("image_path", "auto")).is_empty():
			errors.append("Geräusch 'auto' hat keinen Bildpfad.")
		else:
			var sound_before := int(sfx.get("_next_player"))
			if not bool(animals.call("play", "auto")):
				errors.append("Geräusch 'auto' konnte nicht abgespielt werden.")
			else:
				var sound_player := players[sound_before % players.size()] as AudioStreamPlayer
				if absf(sound_player.volume_db - expected_media_db) > 0.1:
					errors.append("Geräusch nutzt nicht die Medien-Lautstärke (%0.2f dB)." % sound_player.volume_db)
	for player in players:
		(player as AudioStreamPlayer).stop()

	if errors.is_empty():
		print("check_audio: OK (Systemtöne und Medien getrennt)")
		quit(0)
		return
	for message in errors:
		printerr("check_audio: " + message)
	quit(1)
