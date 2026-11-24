extends SceneTree

# Testet SaveManager: PIN-Hashing/Migration, Fehlversuch-Sperre, atomares
# Speichern und das Laden aus dem Backup.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/opencode/fill-save-test \
#     godot --headless --path . --script res://tools/check_save.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	# Autoloads sind beim Start eines --script-Laufs noch nicht als globale
	# Namen auflösbar; deshalb dynamisch über den Szenenbaum zugreifen.
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	if sm == null:
		printerr("check_save: SaveManager-Autoload fehlt.")
		quit(1)
		return
	var save_path := str(sm.get("_save_path"))
	var bak_path := str(sm.get("_bak_path"))
	var tmp_path := str(sm.get("_tmp_path"))

	if not FileAccess.file_exists(save_path):
		errors.append("Start-Spielstand fehlt: %s" % save_path)

	# PIN-Validierung
	if sm.set_pin("12"):
		errors.append("Zu kurze PIN wurde akzeptiert.")
	if not sm.set_pin("1234"):
		errors.append("Gültige PIN wurde abgelehnt.")
	var parent: Dictionary = sm.get_section("parent_settings")
	if parent.has("pin"):
		errors.append("PIN steht noch im Klartext im Save.")
	if str(parent.get("pin_hash", "")).is_empty() or str(parent.get("pin_salt", "")).is_empty():
		errors.append("PIN-Hash/Salt fehlt.")
	if not sm.verify_pin("1234"):
		errors.append("Richtige PIN wurde abgelehnt.")
	var started := Time.get_ticks_msec()
	if sm.verify_pin("4321"):
		errors.append("Falsche PIN wurde akzeptiert.")
	var verify_ms := Time.get_ticks_msec() - started
	if verify_ms > 600:
		errors.append("PIN-Prüfung zu langsam: %d ms" % verify_ms)

	# Fehlversuch-Sperre: 4 Fehler ohne Sperre, der 5. sperrt.
	for i in 4:
		if sm.register_pin_failure() != 0:
			errors.append("Sperre zu früh nach %d Fehlern." % (i + 1))
			break
	var lock_seconds: int = sm.register_pin_failure()
	if lock_seconds <= 0:
		errors.append("5. Fehlversuch hat nicht gesperrt.")
	if sm.get_pin_lock_remaining() <= 0:
		errors.append("Sperrzeit wird nicht gemeldet.")
	if sm.verify_pin("1234"):
		errors.append("Richtige PIN während der Sperre akzeptiert.")

	# Sperre künstlich ablaufen lassen.
	sm.set_section_value("parent_settings", "pin_lock_until", int(Time.get_unix_time_from_system()) - 1, true)
	if sm.get_pin_lock_remaining() != 0:
		errors.append("Abgelaufene Sperre bleibt aktiv.")
	if not sm.verify_pin("1234"):
		errors.append("Richtige PIN nach Sperrablauf abgelehnt.")
	sm.reset_pin_failures()

	# Pausen-Erinnerung
	sm.set_break_reminder_minutes(15)
	if sm.get_break_reminder_minutes() != 15:
		errors.append("Pausen-Erinnerung speichert 15 Minuten nicht.")
	sm.set_break_reminder_minutes(0)

	# Migration eines alten Klartext-Spielstands.
	sm.set_section_value("parent_settings", "pin", "9999", true)
	sm.set_section_value("parent_settings", "pin_hash", "", true)
	sm.set_section_value("parent_settings", "pin_salt", "", true)
	if not sm._migrate_data():
		errors.append("Migration meldet keine Änderung.")
	parent = sm.get_section("parent_settings")
	if parent.has("pin"):
		errors.append("Migration ließ die Klartext-PIN stehen.")
	if not sm.verify_pin("9999"):
		errors.append("Migrierte PIN funktioniert nicht.")

	# Atomares Speichern: erst .tmp prüfen, dann .bak anlegen.
	if not sm.save_data():
		errors.append("save_data() ist fehlgeschlagen.")
	if not FileAccess.file_exists(save_path):
		errors.append("Spielstand fehlt nach dem Speichern.")
	if FileAccess.file_exists(tmp_path):
		errors.append(".tmp blieb nach erfolgreichem Speichern liegen.")
	sm.save_data()
	if not FileAccess.file_exists(bak_path):
		errors.append("Backup .bak wurde nicht angelegt.")

	# Defektes Save: Laden muss auf .bak zurückfallen.
	# Die folgende JSON-Fehlermeldung ist Teil des Tests und erwartet.
	print("check_save: erwartete JSON-Fehlermeldung folgt (Backup-Fallback-Test)")
	var broken := FileAccess.open(save_path, FileAccess.WRITE)
	if broken != null:
		broken.store_string("{kaputt")
		broken.close()
	sm.load_data()
	if not sm.is_pin_set():
		errors.append("Backup-Fallback hat die PIN nicht geladen.")

	if errors.is_empty():
		print("check_save: OK (PIN-Prüfung %d ms)" % verify_ms)
		quit(0)
	else:
		for error in errors:
			printerr("check_save: " + error)
		quit(1)
