extends SceneTree

# Testet Content-Pakete: Validierung, Installation, Loader-Einbindung,
# Ersetzen und Entfernen. Nutzt ein isoliertes Verzeichnis.
#
# Aufruf:
#   FILL_PACK_DIR=/tmp/fill-packs FILL_SAVE_DIR=/tmp/fill-save \
#     godot --headless --path . --script res://tools/check_content_packs.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var cp: Variant = root.get_node_or_null("/root/ContentPacks")
	if cp == null:
		printerr("check_content_packs: ContentPacks-Autoload fehlt.")
		quit(1)
		return

	var loader: Variant = load("res://src/subjects/fill_deutsch/LessonLoader.gd")
	if loader == null:
		printerr("check_content_packs: LessonLoader nicht ladbar.")
		quit(1)
		return
	var base_count: int = loader.get_section_count("fill_deutsch", 2)
	var pack := _make_pack("1.0", "Testpaket")
	if not bool(cp.validate_payload(pack).get("ok", false)):
		errors.append("Gültiges Paket wurde abgelehnt: %s" % str(cp.validate_payload(pack).get("message", "")))

	var result: Dictionary = cp.install_from_text(JSON.stringify(pack))
	if not bool(result.get("ok", false)):
		errors.append("Installation fehlgeschlagen: %s" % str(result.get("message", "")))
	if cp.get_sections("fill_deutsch", 2).size() != 1:
		errors.append("Paketabschnitt wird nicht geliefert.")
	if loader.get_section_count("fill_deutsch", 2) != base_count + 1:
		errors.append("LessonLoader zählt den Paketabschnitt nicht.")
	var tasks: Array = loader.load_tasks("fill_deutsch", 2, base_count)
	if tasks.size() != 2:
		errors.append("Paketaufgaben werden nicht geladen (%d statt 2)." % tasks.size())

	# Ersetzen statt doppeln
	var updated := _make_pack("1.1", "Testpaket neu")
	cp.install_from_text(JSON.stringify(updated))
	var installed: Array = cp.get_installed_packs()
	if installed.size() != 1:
		errors.append("Ersetzen erzeugt ein doppeltes Paket.")
	elif str(installed[0].get("version", "")) != "1.1":
		errors.append("Paketversion wurde nicht aktualisiert.")

	# Ungültige Pakete
	var bad_subject := pack.duplicate(true)
	bad_subject["pack_id"] = "bad_pack"
	bad_subject["sections"][0]["subject"] = "fill_unknown"
	if bool(cp.validate_payload(bad_subject).get("ok", false)):
		errors.append("Unbekanntes Fach wurde akzeptiert.")
	var future := pack.duplicate(true)
	future["pack_id"] = "future_pack"
	future["min_app_version"] = "99.0.0"
	if bool(cp.validate_payload(future).get("ok", false)):
		errors.append("Zu neue Mindestversion wurde akzeptiert.")
	var no_tasks := pack.duplicate(true)
	no_tasks["pack_id"] = "empty_pack"
	no_tasks["sections"][0]["section"]["tasks"] = []
	if bool(cp.validate_payload(no_tasks).get("ok", false)):
		errors.append("Leerer Abschnitt wurde akzeptiert.")
	for bad_id in ["..", "../evil", "a/b", "a\\b"]:
		var traversal := pack.duplicate(true)
		traversal["pack_id"] = bad_id
		if bool(cp.validate_payload(traversal).get("ok", false)):
			errors.append("Unsichere Paket-ID akzeptiert: %s" % bad_id)

	# Entfernen
	if not cp.remove_pack("test_pack"):
		errors.append("Entfernen ist fehlgeschlagen.")
	if cp.get_sections("fill_deutsch", 2).size() != 0:
		errors.append("Entferntes Paket wird weiter geliefert.")
	if loader.get_section_count("fill_deutsch", 2) != base_count:
		errors.append("LessonLoader zählt nach dem Entfernen falsch.")

	if errors.is_empty():
		print("check_content_packs: OK (Basisabschnitte %d)" % base_count)
		quit(0)
	else:
		for error in errors:
			printerr("check_content_packs: " + error)
		quit(1)


func _make_override_pack() -> Dictionary:
	return {
		"format": "fill.contentpack",
		"format_version": 1,
		"pack_id": "override_pack",
		"title": "Override-Test",
		"version": "1.0",
		"author": "Test",
		"language": "de",
		"min_app_version": "1.0.0",
		"sections": [
			{
				"subject": "fill_deutsch",
				"grade": 2,
				"section": {
					"id": "de_k2_s03",
					"title": "Ersetzter Abschnitt",
					"type": "choice",
					"tasks": [
						{
							"id": "override_t01",
							"type": "choice",
							"prompt": "Ersetzte Aufgabe?",
							"choices": ["Ja", "Nein"],
							"answer": "Ja"
						}
					]
				}
			}
		]
	}


func _make_pack(version: String, title: String) -> Dictionary:
	return {
		"format": "fill.contentpack",
		"format_version": 1,
		"pack_id": "test_pack",
		"title": title,
		"version": version,
		"author": "Test",
		"language": "de",
		"created_at": "2026-11-24T12:00:00",
		"min_app_version": "1.0.0",
		"sections": [
			{
				"subject": "fill_deutsch",
				"grade": 2,
				"section": {
					"id": "pack_de_k2_01",
					"title": "Testabschnitt",
					"type": "choice",
					"tasks": [
						{
							"id": "pack_de_k2_01_t01",
							"type": "choice",
							"prompt": "Welches Wort ist richtig?",
							"choices": ["Haus", "Hauss"],
							"answer": "Haus"
						},
						{
							"id": "pack_de_k2_01_t02",
							"type": "choice",
							"prompt": "Welches Wort ist richtig?",
							"choices": ["Baum", "Baumm"],
							"answer": "Baum"
						}
					]
				}
			}
		]
	}
