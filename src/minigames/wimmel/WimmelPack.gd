class_name WimmelPack
extends RefCounted

## Backup- und Teilformat für eigene Wimmelbilder (.fillwimmel, ZIP).
## Es werden nur ein Manifest und ein Bild akzeptiert. Nichts aus dem
## Paket wird ausgeführt; Bilder werden neu validiert und neu kodiert.

const FORMAT := "fill.wimmel"
const VERSION := 1
const MAX_MANIFEST_BYTES := 512 * 1024
const MAX_IMAGE_BYTES := 20 * 1024 * 1024
const IMAGE_ENTRY := "scene.png"
const MANIFEST_ENTRY := "manifest.json"


static func export_task(task_value: Dictionary, image_path: String, pack_path: String) -> Dictionary:
	var task := WimmelSchema.normalize(task_value)
	var validation := WimmelSchema.validate(task, true)
	if not bool(validation.get("ok", false)):
		return {"ok": false, "message": "Das Wimmelbild ist noch nicht vollständig: %s" % str(validation.get("errors", []))}
	var clean_image := image_path.strip_edges()
	if not FileAccess.file_exists(clean_image):
		return {"ok": false, "message": "Das Bild fehlt und kann nicht exportiert werden."}
	var source_image: Image = null
	if clean_image.begins_with("res://"):
		var texture := load(clean_image) as Texture2D
		if texture != null:
			source_image = texture.get_image()
	else:
		source_image = Image.load_from_file(clean_image)
	if source_image == null or source_image.is_empty():
		return {"ok": false, "message": "Das Bild konnte nicht gelesen werden."}
	var image_bytes := source_image.save_png_to_buffer()
	if image_bytes.is_empty() or image_bytes.size() > MAX_IMAGE_BYTES:
		return {"ok": false, "message": "Das Bild konnte nicht exportiert werden."}
	var manifest := {
		"format": FORMAT,
		"version": VERSION,
		"min_app_version": str(ProjectSettings.get_setting("application/config/version", "1.3.0")),
		"task": task.duplicate(true),
		"image_file": IMAGE_ENTRY,
		"created_at": Time.get_datetime_string_from_system(true)
	}
	var packer := ZIPPacker.new()
	var open_error := packer.open(pack_path)
	if open_error != OK:
		return {"ok": false, "message": "Die Paketdatei konnte nicht angelegt werden."}
	var manifest_error := packer.start_file(MANIFEST_ENTRY)
	if manifest_error != OK or packer.write_file(JSON.stringify(manifest, "\t", false).to_utf8_buffer()) != OK:
		packer.close()
		return {"ok": false, "message": "Das Manifest konnte nicht geschrieben werden."}
	var image_error := packer.start_file(IMAGE_ENTRY)
	if image_error != OK or packer.write_file(image_bytes) != OK:
		packer.close()
		return {"ok": false, "message": "Das Bild konnte nicht ins Paket geschrieben werden."}
	var close_error := packer.close()
	if close_error != OK:
		return {"ok": false, "message": "Das Paket konnte nicht abgeschlossen werden."}
	return {"ok": true, "message": "Wimmelbild exportiert.", "path": pack_path}


static func import_pack(pack_path: String, store: Node) -> Dictionary:
	if store == null:
		return {"ok": false, "message": "Der lokale Bildspeicher ist nicht verfügbar."}
	var reader := ZIPReader.new()
	var open_error := reader.open(pack_path)
	if open_error != OK:
		return {"ok": false, "message": "Das Paket konnte nicht geöffnet werden."}
	var files := reader.get_files()
	if files.is_empty():
		reader.close()
		return {"ok": false, "message": "Das Paket ist leer."}
	for raw_name in files:
		var name := str(raw_name)
		if name != MANIFEST_ENTRY and name != IMAGE_ENTRY:
			reader.close()
			return {"ok": false, "message": "Das Paket enthält eine unerwartete Datei: %s" % name}
	if not files.has(MANIFEST_ENTRY) or not files.has(IMAGE_ENTRY):
		reader.close()
		return {"ok": false, "message": "Im Paket fehlen Manifest oder Bild."}
	var manifest_bytes := reader.read_file(MANIFEST_ENTRY)
	if manifest_bytes.is_empty() or manifest_bytes.size() > MAX_MANIFEST_BYTES:
		reader.close()
		return {"ok": false, "message": "Das Manifest ist ungültig."}
	var image_bytes := reader.read_file(IMAGE_ENTRY)
	reader.close()
	if image_bytes.is_empty() or image_bytes.size() > MAX_IMAGE_BYTES:
		return {"ok": false, "message": "Das Bild im Paket ist ungültig oder zu groß."}
	var parsed: Variant = JSON.parse_string(manifest_bytes.get_string_from_utf8())
	if not (parsed is Dictionary):
		return {"ok": false, "message": "Das Manifest ist kein gültiges JSON."}
	var manifest := parsed as Dictionary
	if str(manifest.get("format", "")) != FORMAT:
		return {"ok": false, "message": "Das ist kein Fill-Wimmelbild-Paket."}
	if int(manifest.get("version", 0)) > VERSION:
		return {"ok": false, "message": "Das Paket braucht eine neuere Fill-Version."}
	var task_value: Variant = manifest.get("task", {})
	if not (task_value is Dictionary):
		return {"ok": false, "message": "Im Paket fehlt die Wimmelbild-Aufgabe."}
	var task := WimmelSchema.normalize(task_value as Dictionary)
	var temp_image := Image.new()
	var load_error: int = temp_image.load_png_from_buffer(image_bytes)
	if load_error != OK:
		load_error = temp_image.load_webp_from_buffer(image_bytes)
	if load_error != OK:
		load_error = temp_image.load_jpg_from_buffer(image_bytes)
	if load_error != OK or temp_image.is_empty():
		return {"ok": false, "message": "Das Bild im Paket konnte nicht gelesen werden."}
	var temp_path := "user://wimmel_import_%d.png" % int(Time.get_unix_time_from_system())
	var temp_file := FileAccess.open(temp_path, FileAccess.WRITE)
	if temp_file == null:
		return {"ok": false, "message": "Das Bild konnte nicht zwischengespeichert werden."}
	temp_file.store_buffer(image_bytes)
	temp_file.close()
	var imported_result: Dictionary = store.call("import_image_from_path", temp_path)
	DirAccess.remove_absolute(temp_path)
	if not bool(imported_result.get("ok", false)):
		return {"ok": false, "message": str(imported_result.get("message", "Das Bild konnte nicht importiert werden."))}
	task["scene_image"] = str(imported_result.get("image_path", ""))
	task["image_size"] = imported_result.get("image_size", [0.0, 0.0])
	task["id"] = "wimmel_imported_%d" % int(Time.get_unix_time_from_system())
	task["meta"] = task.get("meta", {}) if task.get("meta", {}) is Dictionary else {}
	(task["meta"] as Dictionary)["source"] = "imported"
	(task["meta"] as Dictionary)["imported_at"] = Time.get_datetime_string_from_system(true)
	var validation := WimmelSchema.validate(task, true)
	if not bool(validation.get("ok", false)):
		store.call("delete_asset", str(task.get("scene_image", "")))
		return {"ok": false, "message": "Das importierte Wimmelbild ist ungültig: %s" % str(validation.get("errors", []))}
	return {
		"ok": true,
		"message": "Wimmelbild importiert.",
		"task": task,
		"thumbnail_path": str(imported_result.get("thumbnail_path", ""))
	}
