class_name SaveStore
extends RefCounted

## Datei-Ebene des SaveManagers: Laden mit Backup-Fallback und atomares
## Speichern mit Verifikation, Backup und Wiederherstellung.


static func load_with_fallback(save_path: String, bak_path: String, tmp_path: String) -> Dictionary:
	var loaded: Variant = JsonFileStore.read_variant(save_path)
	var source := ""
	if loaded is Dictionary:
		source = save_path
	if not (loaded is Dictionary):
		loaded = JsonFileStore.read_variant(bak_path)
		if loaded is Dictionary:
			source = bak_path
	if not (loaded is Dictionary):
		loaded = JsonFileStore.read_variant(tmp_path)
		if loaded is Dictionary:
			source = tmp_path
	return {"loaded": loaded, "source": source}


static func save_data(data: Dictionary, save_path: String, tmp_path: String, bak_path: String) -> bool:
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: Kann %s nicht schreiben." % tmp_path)
		return false
	file.store_string(JSON.stringify(data, "\t", false))
	file.flush()
	file.close()
	var verify: Variant = JsonFileStore.read_variant(tmp_path)
	if not (verify is Dictionary):
		push_error("SaveManager: Temporäre Speicherdatei ist ungültig.")
		return false
	if FileAccess.file_exists(save_path):
		if FileAccess.file_exists(bak_path):
			DirAccess.remove_absolute(bak_path)
		var backup_error := DirAccess.copy_absolute(save_path, bak_path)
		if backup_error != OK:
			push_warning("SaveManager: Backup fehlgeschlagen (%s)." % error_string(backup_error))
		if FileAccess.file_exists(save_path):
			DirAccess.remove_absolute(save_path)
	var rename_error := DirAccess.rename_absolute(tmp_path, save_path)
	if rename_error != OK:
		push_error("SaveManager: Atomares Umbenennen fehlgeschlagen (%s)." % error_string(rename_error))
		# Nie direkt über den alten Spielstand schreiben: Backup zurückholen und
		# die geprüfte .tmp-Datei für den nächsten Start liegen lassen.
		if FileAccess.file_exists(bak_path) and not FileAccess.file_exists(save_path):
			var restore_error := DirAccess.copy_absolute(bak_path, save_path)
			if restore_error != OK:
				push_error("SaveManager: Backup-Wiederherstellung fehlgeschlagen (%s)." % error_string(restore_error))
		return false
	return true
