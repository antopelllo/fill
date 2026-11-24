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
	"mixed", "numpad", "visual_numpad", "drag_count", "choice", "drag", "audio",
	"dictation", "keyboard", "order", "match_pairs", "memory", "sort_bins",
	"scene_tap", "story", "spot_error", "number_line", "balance",
	"bar_model", "clock_set", "money_pay", "trace", "tap_rhythm",
	"teach_fill", "experiment", "scenario", "source_check", "learn_quiz",
	"code", "parsons", "predict", "trace_path"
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
		if (subject_id == "fill_english" or subject_id == "fill_code") and grade < 1:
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
			if str(task.get("prompt", "")).strip_edges().is_empty() and str(task.get("spoken", "")).strip_edges().is_empty() and str(task.get("command", "")).strip_edges().is_empty():
				return {"ok": false, "message": "Aufgabe %s hat keinen Text." % task_id}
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
	return value.validate_filename() == value


func _fail(message: String) -> Dictionary:
	return {"ok": false, "message": message}
