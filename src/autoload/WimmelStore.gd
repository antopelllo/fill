extends Node

## Lokaler Speicher für von Eltern hochgeladene Wimmelbilder.
## Es wird nichts ins Netzwerk übertragen. Bilder werden neu kodiert,
## dadurch werden EXIF-/Metadaten entfernt. Dateinamen kommen nie vom
## Nutzer, sondern aus einer zufälligen ID.

const ROOT := "user://wimmel/assets"
const MAX_FILE_BYTES := 15 * 1024 * 1024
const MIN_SIDE := 512
const MAX_SIDE := 4096
const MAX_PIXELS := 12_000_000
const MAX_LONG_EDGE := 2560
const THUMB_LONG_EDGE := 512

var _root := ROOT


func _ready() -> void:
	_apply_test_dir()
	ensure_root()


func _apply_test_dir() -> void:
	var test_dir := OS.get_environment("FILL_WIMMEL_DIR")
	if test_dir.is_empty():
		return
	_root = test_dir
	DirAccess.make_dir_recursive_absolute(_root)


func get_storage_root() -> String:
	return _root


func ensure_root() -> void:
	if not DirAccess.dir_exists_absolute(_root):
		DirAccess.make_dir_recursive_absolute(_root)


func import_image_from_path(source_path: String) -> Dictionary:
	var path := source_path.strip_edges()
	if path.is_empty():
		return _failure("Es wurde keine Bilddatei ausgewählt.")
	var extension := path.get_extension().to_lower()
	if not ["png", "jpg", "jpeg", "webp"].has(extension):
		return _failure("Bitte ein PNG-, JPG- oder WebP-Bild auswählen.")
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _failure("Die Bilddatei kann nicht gelesen werden.")
	var file_length := file.get_length()
	file.close()
	if file_length <= 0:
		return _failure("Die Bilddatei ist leer.")
	if file_length > MAX_FILE_BYTES:
		return _failure("Das Bild ist zu groß. Bitte höchstens 15 MB verwenden.")
	var image := Image.load_from_file(path)
	if image == null or image.is_empty():
		return _failure("Dieses Bildformat konnte nicht gelesen werden. Bitte PNG, JPG oder WebP verwenden.")
	var source_width := image.get_width()
	var source_height := image.get_height()
	var width := source_width
	var height := source_height
	if width < MIN_SIDE or height < MIN_SIDE:
		return _failure("Das Bild ist zu klein. Bitte mindestens %d Pixel pro Seite verwenden." % MIN_SIDE)
	if width > MAX_SIDE or height > MAX_SIDE:
		return _failure("Das Bild ist zu groß. Bitte höchstens %d Pixel pro Seite verwenden." % MAX_SIDE)
	if width * height > MAX_PIXELS:
		return _failure("Das Bild hat zu viele Pixel. Bitte ein kleineres Bild verwenden.")
	image.convert(Image.FORMAT_RGBA8)
	var resized := false
	var long_edge := maxi(width, height)
	if long_edge > MAX_LONG_EDGE:
		var factor := float(MAX_LONG_EDGE) / float(long_edge)
		width = maxi(1, int(round(float(width) * factor)))
		height = maxi(1, int(round(float(height) * factor)))
		image.resize(width, height, Image.INTERPOLATE_LANCZOS)
		resized = true
	var asset_id := _make_asset_id()
	var dir_path := _root.path_join(asset_id)
	var make_error := DirAccess.make_dir_recursive_absolute(dir_path)
	if make_error != OK:
		return _failure("Der lokale Speicherordner konnte nicht angelegt werden.")
	var final_path := dir_path.path_join("scene.png")
	var temp_path := dir_path.path_join("scene.tmp.png")
	var save_error := image.save_png(temp_path)
	if save_error != OK:
		DirAccess.remove_absolute(temp_path)
		DirAccess.remove_absolute(dir_path)
		return _failure("Das Bild konnte nicht gespeichert werden.")
	var rename_error := DirAccess.rename_absolute(temp_path, final_path)
	if rename_error != OK:
		DirAccess.remove_absolute(temp_path)
		DirAccess.remove_absolute(dir_path)
		return _failure("Das Bild konnte nicht abgelegt werden.")
	var thumb := image.duplicate()
	var thumb_factor := minf(1.0, float(THUMB_LONG_EDGE) / float(maxi(thumb.get_width(), thumb.get_height())))
	if thumb_factor < 1.0:
		thumb.resize(
			maxi(1, int(round(float(thumb.get_width()) * thumb_factor))),
			maxi(1, int(round(float(thumb.get_height()) * thumb_factor))),
			Image.INTERPOLATE_LANCZOS
		)
	var thumb_path := dir_path.path_join("thumb.png")
	var thumb_error: int = thumb.save_png(thumb_path)
	if thumb_error != OK:
		# Das Szenenbild ist wichtiger als das Thumbnail.
		thumb_path = final_path
		DirAccess.remove_absolute(temp_path)
	return {
		"ok": true,
		"asset_id": asset_id,
		"image_path": final_path,
		"thumbnail_path": thumb_path,
		"image_size": [float(image.get_width()), float(image.get_height())],
		"source_size": [float(source_width), float(source_height)],
		"resized": resized,
		"message": "Bild importiert."
	}


func load_texture(path: String) -> Texture2D:
	var clean_path := path.strip_edges()
	if clean_path.is_empty():
		return null
	if clean_path.begins_with("res://"):
		if not ResourceLoader.exists(clean_path):
			return null
		return load(clean_path) as Texture2D
	if not FileAccess.file_exists(clean_path):
		return null
	var image := Image.load_from_file(clean_path)
	if image == null or image.is_empty():
		return null
	return ImageTexture.create_from_image(image)


func get_texture_size(texture: Texture2D) -> Vector2:
	if texture == null:
		return Vector2.ZERO
	return Vector2(texture.get_width(), texture.get_height())


func delete_asset(path: String) -> bool:
	var clean_path := path.strip_edges()
	if clean_path.is_empty() or not clean_path.begins_with(_root):
		return false
	if FileAccess.file_exists(clean_path):
		DirAccess.remove_absolute(clean_path)
	var dir_path := clean_path.get_base_dir()
	if DirAccess.dir_exists_absolute(dir_path):
		for file_name in DirAccess.get_files_at(dir_path):
			DirAccess.remove_absolute(dir_path.path_join(str(file_name)))
		DirAccess.remove_absolute(dir_path)
	return true


func delete_asset_if_unused(path: String) -> bool:
	var clean_path := path.strip_edges()
	if clean_path.is_empty() or not clean_path.begins_with(_root):
		return false
	if _is_referenced(clean_path):
		return false
	return delete_asset(clean_path)


func _is_referenced(path: String) -> bool:
	for payload in TaskLibrary.get_all_collections():
		var sections_value: Variant = payload.get("sections", [])
		if not (sections_value is Array):
			continue
		for raw_section in (sections_value as Array):
			if not (raw_section is Dictionary):
				continue
			var tasks_value: Variant = (raw_section as Dictionary).get("tasks", [])
			if not (tasks_value is Array):
				continue
			for raw_task in (tasks_value as Array):
				if raw_task is Dictionary and str((raw_task as Dictionary).get("scene_image", "")) == path:
					return true
	return false


func cleanup_unused() -> void:
	if not DirAccess.dir_exists_absolute(_root):
		return
	for raw_dir in DirAccess.get_directories_at(_root):
		var dir_name := str(raw_dir)
		var dir_path := _root.path_join(dir_name)
		var image_path := dir_path.path_join("scene.png")
		if not FileAccess.file_exists(image_path):
			# Unvollständige Importe entfernen.
			var thumb_path := dir_path.path_join("thumb.png")
			if FileAccess.file_exists(thumb_path):
				DirAccess.remove_absolute(thumb_path)
			DirAccess.remove_absolute(dir_path)
			continue
		if not _is_referenced(image_path):
			delete_asset(image_path)


func get_storage_bytes() -> int:
	return _dir_size(_root)


func _dir_size(path: String) -> int:
	if not DirAccess.dir_exists_absolute(path):
		return 0
	var total := 0
	for file_name in DirAccess.get_files_at(path):
		var file_path := path.path_join(str(file_name))
		var file := FileAccess.open(file_path, FileAccess.READ)
		if file != null:
			total += file.get_length()
			file.close()
	for dir_name in DirAccess.get_directories_at(path):
		total += _dir_size(path.path_join(str(dir_name)))
	return total


func _make_asset_id() -> String:
	var crypto := Crypto.new()
	return crypto.generate_random_bytes(8).hex_encode()


func _failure(message: String) -> Dictionary:
	return {"ok": false, "message": message}
