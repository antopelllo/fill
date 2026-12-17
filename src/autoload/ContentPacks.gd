extends Node

## Offline-Content-Pakete: reine JSON-Dateien mit zusätzlichen Abschnitten.
## Kein Code, keine Netzwerkverbindung. Pakete werden im Elternbereich
## importiert und unter user://content_packs/<pack_id>/pack.json abgelegt.

signal changed

const ROOT := "user://content_packs"
const FORMAT := "fill.contentpack"
const FORMAT_VERSION := 1
const MAX_PACK_BYTES := 2 * 1024 * 1024
const MAX_SECTIONS := 100
const MAX_TASKS_PER_SECTION := 50
const MAX_TASKS_TOTAL := 5000

const SUPPORTED_SUBJECTS := [
	"fill_deutsch",
	"fill_english",
	"fill_sachunterricht",
	"fill_medienkompetenz",
	"fill_math",
	"fill_code"
]

const SUPPORTED_TASK_TYPES := [
	"mixed", "numpad", "visual_numpad", "visual_choice", "color_choice", "drag_count", "choice", "drag", "audio",
	"dictation", "keyboard", "order", "match_pairs", "memory", "sort_bins",
	"size_tap", "scene_tap", "story", "spot_error", "number_line", "balance",
	"bar_model", "clock_set", "money_pay", "trace", "tap_rhythm",
	"teach_fill", "experiment", "scenario", "source_check", "learn_quiz",
	"place_parts", "puzzle", "code", "parsons", "predict", "trace_path",
	"wimmel"
]

var _root := ROOT
var _packs: Array[Dictionary] = []


func _ready() -> void:
	_apply_test_dir()
	_load_packs()


func _apply_test_dir() -> void:
	# Test-Seam für tools/check_content_packs.gd.
	var test_dir := OS.get_environment("FILL_PACK_DIR")
	if test_dir.is_empty():
		return
	_root = test_dir
	DirAccess.make_dir_recursive_absolute(_root)


func get_storage_root() -> String:
	return _root


func get_pack_count() -> int:
	return _packs.size()


func get_installed_packs() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for pack in _packs:
		result.append({
			"id": str(pack.get("id", "")),
			"title": str(pack.get("title", "")),
			"version": str(pack.get("version", "")),
			"author": str(pack.get("author", "")),
			"language": str(pack.get("language", "de")),
			"section_count": (pack.get("sections", []) as Array).size(),
			"path": str(pack.get("path", ""))
		})
	return result


func get_sections(subject_id: String, grade: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var safe_grade := clampi(grade, 0, 4)
	for pack in _packs:
		var pack_id := str(pack.get("id", ""))
		var pack_version := str(pack.get("version", ""))
		var pack_title := str(pack.get("title", ""))
		var language := str(pack.get("language", "de"))
		for entry in (pack.get("sections", []) as Array):
			if str(entry.get("subject", "")) != subject_id:
				continue
			if int(entry.get("grade", -1)) != safe_grade:
				continue
			var section: Dictionary = (entry.get("section", {}) as Dictionary).duplicate(true)
			section["_pack_id"] = pack_id
			section["_pack_version"] = pack_version
			section["_pack_title"] = pack_title
			section["_pack_language"] = language
			section["_packed"] = true
			result.append(section)
	return result


func get_all_lessons() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for pack in _packs:
		var pack_id := str(pack.get("id", ""))
		var pack_title := str(pack.get("title", ""))
		var pack_version := str(pack.get("version", ""))
		var pack_author := str(pack.get("author", ""))
		var payload: Variant = pack.get("payload", {})
		var created_at := str((payload as Dictionary).get("created_at", "")) if payload is Dictionary else ""
		for entry_value in (pack.get("sections", []) as Array):
			if not (entry_value is Dictionary):
				continue
			var entry := entry_value as Dictionary
			var section_value: Variant = entry.get("section", {})
			if not (section_value is Dictionary):
				continue
			result.append({
				"source": "creator",
				"pack_id": pack_id,
				"pack_title": pack_title,
				"pack_version": pack_version,
				"pack_author": pack_author,
				"created_at": created_at,
				"language": str(pack.get("language", "de")),
				"subject_id": str(entry.get("subject", "")),
				"grade": int(entry.get("grade", 0)),
				"section": (section_value as Dictionary).duplicate(true)
			})
	return result


func get_section_by_id(subject_id: String, grade: int, section_id: String) -> Dictionary:
	for lesson in get_all_lessons():
		if str(lesson.get("subject_id", "")) != subject_id:
			continue
		if int(lesson.get("grade", -1)) != clampi(grade, 0, 4):
			continue
		var section: Dictionary = lesson.get("section", {}) as Dictionary
		if str(section.get("id", "")) == section_id:
			return section.duplicate(true)
	return {}


func merge_sections(base_sections: Array, subject_id: String, grade: int) -> Array[Dictionary]:
	# Paketabschnitte mit gleicher ID ersetzen den Basisabschnitt (Content-Patch),
	# neue IDs werden hinten angehängt. So bleiben Fortschrittsindizes stabil.
	var result: Array[Dictionary] = []
	for entry in base_sections:
		if entry is Dictionary:
			result.append((entry as Dictionary).duplicate(true))
	for section in get_sections(subject_id, grade):
		var section_id := str(section.get("id", ""))
		var replaced := false
		for index in result.size():
			if str(result[index].get("id", "")) == section_id:
				result[index] = section
				replaced = true
				break
		if not replaced:
			result.append(section)
	return result


func build_pack_from_section(subject_id: String, grade: int, section: Dictionary, title: String, author: String = "") -> Dictionary:
	if not SUPPORTED_SUBJECTS.has(subject_id):
		return {}
	var safe_grade := clampi(grade, 0, 4)
	var cleaned := section.duplicate(true)
	for key in [
		"_generated_path", "_generated_task_count", "_generated_language",
		"_generated_subject", "_generated_grade", "_created_at",
		"_pack_id", "_pack_version", "_pack_title", "_pack_language", "_packed"
	]:
		cleaned.erase(key)
	var safe_title := title.strip_edges()
	if safe_title.is_empty():
		safe_title = str(cleaned.get("title", "Eigene Aufgaben")).strip_edges()
	if safe_title.is_empty():
		safe_title = "Eigene Aufgaben"
	cleaned["title"] = safe_title
	var pack_id := build_pack_id(subject_id, safe_grade, safe_title)
	if str(cleaned.get("id", "")).strip_edges().is_empty():
		cleaned["id"] = pack_id
	var payload := {
		"format": FORMAT,
		"format_version": FORMAT_VERSION,
		"pack_id": pack_id,
		"title": safe_title,
		"version": default_pack_version(),
		"author": author.strip_edges() if not author.strip_edges().is_empty() else "Eltern",
		"language": "en" if subject_id == "fill_english" else "de",
		"created_at": Time.get_datetime_string_from_system(true),
		"min_app_version": str(ProjectSettings.get_setting("application/config/version", "1.0.0")),
		"sections": [{"subject": subject_id, "grade": safe_grade, "section": cleaned}]
	}
	var validation := validate_payload(payload)
	if not bool(validation.get("ok", false)):
		push_warning("ContentPacks: Exportpaket ungültig: " + str(validation.get("message", "")))
		return {}
	return payload


func build_pack_id(subject_id: String, grade: int, title: String) -> String:
	var prefix := subject_id.trim_prefix("fill_")
	var slug := _slugify(title)
	if slug.is_empty():
		slug = "eigene"
	var stamp := Time.get_datetime_string_from_system(true).replace("-", "").replace(":", "").replace("T", "")
	var compact := stamp.substr(0, mini(12, stamp.length()))
	var base := "parent_%s_k%d_%s" % [prefix, clampi(grade, 0, 4), slug.substr(0, 24)]
	var max_base := 64 - compact.length() - 1
	if base.length() > max_base:
		base = base.substr(0, max_base)
	return "%s_%s" % [base, compact]


func default_pack_version() -> String:
	var date := Time.get_date_string_from_system()
	var time := Time.get_time_string_from_system()
	var compact_time := (time.substr(0, 2) + time.substr(3, 2)) if time.length() >= 5 else "0000"
	return "%s-%s" % [date.replace("-", "."), compact_time]


func save_pack_to(payload: Dictionary, path: String) -> Dictionary:
	var validation := validate_payload(payload)
	if not bool(validation.get("ok", false)):
		return {"ok": false, "message": str(validation.get("message", "Paket ist ungültig."))}
	var target := path.strip_edges()
	if target.is_empty():
		return {"ok": false, "message": "Kein Zielpfad angegeben."}
	if not target.to_lower().ends_with(".json"):
		target += ".fillpack.json"
	if not _write_json_atomic(target, payload):
		return {"ok": false, "message": "Das Paket konnte nicht geschrieben werden."}
	var text := JSON.stringify(payload, "\t", false)
	var digest := text.sha256_text()
	var sidecar := FileAccess.open(target + ".sha256", FileAccess.WRITE)
	if sidecar != null:
		sidecar.store_string("%s  %s\n" % [digest, target.get_file()])
		sidecar.close()
	return {
		"ok": true,
		"path": target,
		"sha256": digest,
		"message": "Paket gespeichert: %s" % target.get_file()
	}


func get_pack(pack_id: String) -> Dictionary:
	var safe_id := pack_id.strip_edges()
	for pack in _packs:
		if str(pack.get("id", "")) == safe_id:
			var payload: Variant = pack.get("payload", {})
			if payload is Dictionary:
				return (payload as Dictionary).duplicate(true)
	return {}


func install_from_path(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return _fail("Die Datei wurde nicht gefunden.")
	var length := FileAccess.get_file_as_bytes(path).size()
	if length > MAX_PACK_BYTES:
		return _fail("Das Paket ist zu groß (maximal 2 MB).")
	var text := FileAccess.get_file_as_string(path)
	return install_from_text(text)


func install_from_text(text: String) -> Dictionary:
	if text.strip_edges().is_empty():
		return _fail("Die Datei ist leer.")
	if text.to_utf8_buffer().size() > MAX_PACK_BYTES:
		return _fail("Das Paket ist zu groß (maximal 2 MB).")
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return _fail("Die Datei ist kein gültiges JSON-Paket.")
	var validation := validate_payload(parsed as Dictionary)
	if not bool(validation.get("ok", false)):
		return _fail(str(validation.get("message", "Das Paket ist ungültig.")))
	var payload: Dictionary = parsed as Dictionary
	var pack_id := str(payload.get("pack_id", "")).strip_edges()
	var pack_dir := _root.path_join(pack_id)
	var pack_path := pack_dir.path_join("pack.json")
	var write_ok := _write_json_atomic(pack_path, payload)
	if not write_ok:
		return _fail("Das Paket konnte nicht gespeichert werden.")
	_load_packs()
	changed.emit()
	var count := (payload.get("sections", []) as Array).size()
	return {
		"ok": true,
		"message": "Paket „%s“ installiert (%d Abschnitte)." % [str(payload.get("title", pack_id)), count],
		"pack_id": pack_id,
		"version": str(payload.get("version", "")),
		"sha256": text.sha256_text()
	}


func remove_pack(pack_id: String) -> bool:
	var safe_id := pack_id.strip_edges()
	if not _is_safe_id(safe_id):
		return false
	var pack_dir := _root.path_join(safe_id)
	if not DirAccess.dir_exists_absolute(pack_dir):
		return false
	_delete_dir_recursive(pack_dir)
	_load_packs()
	changed.emit()
	return true


func validate_payload(payload: Dictionary) -> Dictionary:
	if str(payload.get("format", "")) != FORMAT:
		return {"ok": false, "message": "Unbekanntes Format. Erwartet: %s." % FORMAT}
	if int(payload.get("format_version", 0)) != FORMAT_VERSION:
		return {"ok": false, "message": "Nicht unterstützte Paketversion."}
	var pack_id := str(payload.get("pack_id", "")).strip_edges()
	if not _is_safe_id(pack_id):
		return {"ok": false, "message": "Ungültige Paket-ID."}
	if str(payload.get("title", "")).strip_edges().is_empty():
		return {"ok": false, "message": "Der Pakettitel fehlt."}
	if str(payload.get("version", "")).strip_edges().is_empty():
		return {"ok": false, "message": "Die Paketversion fehlt."}
	var min_version := str(payload.get("min_app_version", "")).strip_edges()
	if not min_version.is_empty() and not _version_at_least(min_version):
		return {"ok": false, "message": "Das Paket benötigt Fill %s oder neuer." % min_version}
	var sections_value: Variant = payload.get("sections", [])
	if not (sections_value is Array) or (sections_value as Array).is_empty():
		return {"ok": false, "message": "Das Paket enthält keine Abschnitte."}
	var sections: Array = sections_value as Array
	if sections.size() > MAX_SECTIONS:
		return {"ok": false, "message": "Zu viele Abschnitte (maximal %d)." % MAX_SECTIONS}
	var total_tasks := 0
	var seen_sections := {}
	for raw_entry in sections:
		if not (raw_entry is Dictionary):
			return {"ok": false, "message": "Ein Abschnittseintrag ist ungültig."}
		var entry: Dictionary = raw_entry as Dictionary
		var subject_id := str(entry.get("subject", "")).strip_edges()
		if not SUPPORTED_SUBJECTS.has(subject_id):
			return {"ok": false, "message": "Unbekanntes Fach: %s." % subject_id}
		var grade := int(entry.get("grade", -1))
		if grade < 0 or grade > 4:
			return {"ok": false, "message": "Ungültige Klassenstufe."}
		if subject_id == "fill_english" and grade < 1:
			return {"ok": false, "message": "%s beginnt in Klasse 1." % subject_id}
		var section_value: Variant = entry.get("section", null)
		if not (section_value is Dictionary):
			return {"ok": false, "message": "Ein Abschnitt fehlt oder ist ungültig."}
		var section: Dictionary = section_value as Dictionary
		var section_id := str(section.get("id", "")).strip_edges()
		if not _is_safe_id(section_id):
			return {"ok": false, "message": "Ungültige Abschnitts-ID."}
		if seen_sections.has(section_id):
			return {"ok": false, "message": "Doppelte Abschnitts-ID: %s." % section_id}
		seen_sections[section_id] = true
		if str(section.get("title", "")).strip_edges().is_empty():
			return {"ok": false, "message": "Abschnitt %s hat keinen Titel." % section_id}
		var tasks_value: Variant = section.get("tasks", [])
		if not (tasks_value is Array) or (tasks_value as Array).is_empty():
			return {"ok": false, "message": "Abschnitt %s hat keine Aufgaben." % section_id}
		var tasks: Array = tasks_value as Array
		if tasks.size() > MAX_TASKS_PER_SECTION:
			return {"ok": false, "message": "Abschnitt %s hat zu viele Aufgaben." % section_id}
		var section_type := str(section.get("type", "choice")).to_lower()
		if not SUPPORTED_TASK_TYPES.has(section_type):
			return {"ok": false, "message": "Unbekannter Aufgabentyp: %s." % section_type}
		var seen_tasks := {}
		for raw_task in tasks:
			if not (raw_task is Dictionary):
				return {"ok": false, "message": "Abschnitt %s enthält eine ungültige Aufgabe." % section_id}
			var task: Dictionary = raw_task as Dictionary
			var task_id := str(task.get("id", "")).strip_edges()
			if task_id.is_empty() or seen_tasks.has(task_id):
				return {"ok": false, "message": "Fehlende oder doppelte Aufgaben-ID in %s." % section_id}
			seen_tasks[task_id] = true
			var task_type := str(task.get("type", section_type)).to_lower()
			if not SUPPORTED_TASK_TYPES.has(task_type):
				return {"ok": false, "message": "Unbekannter Aufgabentyp: %s." % task_type}
			if task.has("scratchpad") and typeof(task.get("scratchpad")) != TYPE_BOOL:
				return {"ok": false, "message": "Aufgabe %s: Die Notizblatt-Option muss wahr oder falsch sein." % task_id}
			if str(task.get("prompt", "")).strip_edges().is_empty() and str(task.get("spoken", "")).strip_edges().is_empty() and str(task.get("command", "")).strip_edges().is_empty():
				return {"ok": false, "message": "Aufgabe %s hat keinen Text." % task_id}
			var prompt_text := str(task.get("prompt", "")).strip_edges()
			var prompt_lower := prompt_text.to_lower()
			var generic_prompts := [
				"wähle die richtige antwort.",
				"ziehe das richtige wort in das feld.",
				"ziehe die richtige antwort in das feld.",
				"choose the correct answer.",
				"drag the correct answer.",
				"drag the correct picture.",
				"drücke auf die richtige farbe.",
				"tap the correct color.",
			]
			if prompt_lower in generic_prompts:
				return {"ok": false, "message": "Aufgabe %s hat nur eine allgemeine Anweisung. Bitte die Frage ergänzen." % task_id}
			var spoken_text := str(task.get("spoken", "")).strip_edges()
			var animal_id := str(task.get("animal", "")).strip_edges()
			var audio_ref := str(task.get("audio_path", task.get("audio", ""))).strip_edges()
			var listening := false
			for cue in ["welches wort hörst du", "welches geräusch hörst du", "hör zu", "höre zu", "listen", "hear", "sound"]:
				if prompt_lower.contains(cue):
					listening = true
					break
			if listening and task_type in ["choice", "drag"] and animal_id.is_empty() and audio_ref.is_empty():
				if spoken_text.is_empty() or spoken_text.to_lower() == prompt_lower:
					return {"ok": false, "message": "Aufgabe %s braucht ein gesprochenes Zielwort." % task_id}
			if task_type == "audio" and animal_id.is_empty() and audio_ref.is_empty():
				if spoken_text.is_empty() or spoken_text.to_lower() == prompt_lower:
					return {"ok": false, "message": "Aufgabe %s braucht ein Geräusch oder ein gesprochenes Zielwort." % task_id}
			if task_type == "wimmel":
				var scene_image := str(task.get("scene_image", "")).strip_edges()
				if not scene_image.begins_with("res://"):
					return {"ok": false, "message": "Wimmelbild %s braucht ein eingebautes res://-Bild. Eigene Bilder gehören in die Wimmel-Werkstatt." % task_id}
				var wimmel_items: Variant = task.get("items", [])
				var wimmel_missions: Variant = task.get("missions", [])
				if not (wimmel_items is Array) or (wimmel_items as Array).is_empty():
					return {"ok": false, "message": "Wimmelbild %s hat keine Objekte." % task_id}
				if not (wimmel_missions is Array) or (wimmel_missions as Array).is_empty():
					return {"ok": false, "message": "Wimmelbild %s hat keine Aufträge." % task_id}
		total_tasks += tasks.size()
		if total_tasks > MAX_TASKS_TOTAL:
			return {"ok": false, "message": "Zu viele Aufgaben im Paket."}
	return {"ok": true, "message": "Paket ist gültig."}


func _load_packs() -> void:
	_packs.clear()
	if not DirAccess.dir_exists_absolute(_root):
		return
	for raw_dir in DirAccess.get_directories_at(_root):
		var dir_name := str(raw_dir)
		if dir_name.begins_with("."):
			continue
		var path := _root.path_join(dir_name).path_join("pack.json")
		var payload := _read_json(path)
		if payload.is_empty():
			continue
		# Beim Laden nur die Struktur prüfen; volle Validierung passiert beim Import.
		if str(payload.get("format", "")) != FORMAT:
			push_warning("ContentPacks: Ungültiges Paket in " + path)
			continue
		var sections := _normalize_sections(payload)
		if sections.is_empty():
			continue
		_packs.append({
			"id": str(payload.get("pack_id", dir_name)),
			"title": str(payload.get("title", dir_name)),
			"version": str(payload.get("version", "")),
			"author": str(payload.get("author", "")),
			"language": str(payload.get("language", "de")),
			"path": path,
			"payload": payload.duplicate(true),
			"sections": sections
		})
	_packs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("title", "")).to_lower() < str(b.get("title", "")).to_lower()
	)


func _normalize_sections(payload: Dictionary) -> Array:
	var normalized: Array = []
	var sections_value: Variant = payload.get("sections", [])
	if not (sections_value is Array):
		return normalized
	for raw_entry in (sections_value as Array):
		if not (raw_entry is Dictionary):
			continue
		var entry: Dictionary = raw_entry as Dictionary
		var section_value: Variant = entry.get("section", null)
		if not (section_value is Dictionary):
			continue
		normalized.append({
			"subject": str(entry.get("subject", "")),
			"grade": int(entry.get("grade", -1)),
			"section": (section_value as Dictionary).duplicate(true)
		})
	return normalized


func _write_json_atomic(path: String, payload: Dictionary) -> bool:
	var dir_path := path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir_path):
		var dir_error := DirAccess.make_dir_recursive_absolute(dir_path)
		if dir_error != OK:
			push_error("ContentPacks: Ordner kann nicht erstellt werden: " + dir_path)
			return false
	var tmp_path := path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("ContentPacks: Datei kann nicht geschrieben werden: " + tmp_path)
		return false
	file.store_string(JSON.stringify(payload, "\t", false))
	file.flush()
	file.close()
	var verify: Variant = JSON.parse_string(FileAccess.get_file_as_string(tmp_path))
	if not (verify is Dictionary):
		push_error("ContentPacks: Geschriebene Datei ist kein gültiges JSON.")
		DirAccess.remove_absolute(tmp_path)
		return false
	if FileAccess.file_exists(path):
		var bak_path := path + ".bak"
		if FileAccess.file_exists(bak_path):
			DirAccess.remove_absolute(bak_path)
		DirAccess.copy_absolute(path, bak_path)
		DirAccess.remove_absolute(path)
	var rename_error := DirAccess.rename_absolute(tmp_path, path)
	if rename_error != OK:
		push_error("ContentPacks: Speichern fehlgeschlagen (%s)." % error_string(rename_error))
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)
		return false
	return true


func _delete_dir_recursive(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	for file_name in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(str(file_name)))
	for dir_name in DirAccess.get_directories_at(path):
		_delete_dir_recursive(path.path_join(str(dir_name)))
	DirAccess.remove_absolute(path)


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed as Dictionary
	return {}


func _version_at_least(required: String) -> bool:
	var current := str(ProjectSettings.get_setting("application/config/version", "1.0.0"))
	return _compare_versions(current, required) >= 0


func _compare_versions(a: String, b: String) -> int:
	var parts_a := a.split(".")
	var parts_b := b.split(".")
	var count := maxi(parts_a.size(), parts_b.size())
	for index in count:
		var value_a := int(parts_a[index]) if index < parts_a.size() and parts_a[index].is_valid_int() else 0
		var value_b := int(parts_b[index]) if index < parts_b.size() and parts_b[index].is_valid_int() else 0
		if value_a < value_b:
			return -1
		if value_a > value_b:
			return 1
	return 0


func _is_safe_id(value: String) -> bool:
	if value.is_empty() or value.length() > 64:
		return false
	if value == "." or value == ".." or value.contains(".."):
		return false
	if value.contains("/") or value.contains("\\"):
		return false
	var regex := RegEx.new()
	regex.compile("^[A-Za-z0-9._-]+$")
	return regex.search(value) != null


func _slugify(text: String) -> String:
	var lowered := text.to_lower()
	var replacements := {
		"ä": "ae", "ö": "oe", "ü": "ue", "ß": "ss",
		"á": "a", "à": "a", "â": "a", "é": "e", "è": "e",
		"ê": "e", "í": "i", "ó": "o", "ú": "u", "ñ": "n"
	}
	for key in replacements.keys():
		lowered = lowered.replace(str(key), str(replacements[key]))
	var slug := ""
	for index in lowered.length():
		var ch := lowered.substr(index, 1)
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			slug += ch
		elif ch == " " or ch == "-" or ch == "_":
			slug += "_"
	slug = slug.strip_edges().replace("__", "_")
	while slug.begins_with("_"):
		slug = slug.substr(1)
	while slug.ends_with("_"):
		slug = slug.substr(0, slug.length() - 1)
	return slug


func _fail(message: String) -> Dictionary:
	return {"ok": false, "message": message}
