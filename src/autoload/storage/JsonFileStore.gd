class_name JsonFileStore
extends RefCounted

## Gemeinsamer Helfer für JSON-Dateien mit atomarem Schreiben.


static func read_variant(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var text := file.get_as_text()
	file.close()
	return JSON.parse_string(text)


static func read_dict(path: String, warning_context: String = "", warn_invalid: bool = false) -> Dictionary:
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
	if warn_invalid:
		push_warning(warning_context + ": Ungültiges JSON in " + path)
	return {}


static func write_json_atomic(path: String, data: Dictionary, context: String = "JsonFileStore", backup_existing: bool = false, direct_write_fallback: bool = false, invalid_verify_message: String = "Geschriebene JSON-Datei ist ungültig.") -> bool:
	var dir_path := path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir_path):
		var dir_error := DirAccess.make_dir_recursive_absolute(dir_path)
		if dir_error != OK:
			push_error(context + ": Ordner kann nicht erstellt werden: " + dir_path)
			return false
	var tmp_path := path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error(context + ": Datei kann nicht geschrieben werden: " + tmp_path)
		return false
	file.store_string(JSON.stringify(data, "\t", false))
	file.flush()
	file.close()
	var verify: Variant = JSON.parse_string(FileAccess.get_file_as_string(tmp_path))
	if not (verify is Dictionary):
		push_error(context + ": " + invalid_verify_message)
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)
		return false
	if FileAccess.file_exists(path):
		if backup_existing:
			var bak_path := path + ".bak"
			if FileAccess.file_exists(bak_path):
				DirAccess.remove_absolute(bak_path)
			DirAccess.copy_absolute(path, bak_path)
			DirAccess.remove_absolute(path)
		else:
			DirAccess.remove_absolute(path)
	var rename_error := DirAccess.rename_absolute(tmp_path, path)
	if rename_error != OK:
		if direct_write_fallback:
			var fallback := FileAccess.open(path, FileAccess.WRITE)
			if fallback == null:
				push_error(context + ": Speichern fehlgeschlagen (%s)." % error_string(rename_error))
				return false
			fallback.store_string(JSON.stringify(data, "\t", false))
			fallback.flush()
			fallback.close()
			if FileAccess.file_exists(tmp_path):
				DirAccess.remove_absolute(tmp_path)
			return true
		push_error(context + ": Speichern fehlgeschlagen (%s)." % error_string(rename_error))
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)
		return false
	return true
