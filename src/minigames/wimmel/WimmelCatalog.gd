class_name WimmelCatalog
extends RefCounted

const CATALOG_PATH := "res://data/wimmel/catalog.json"


static func get_scenes() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_warning("WimmelCatalog: Katalog fehlt: " + CATALOG_PATH)
		return result
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("WimmelCatalog: Katalog ist kein JSON-Objekt.")
		return result
	var raw_scenes: Variant = (parsed as Dictionary).get("scenes", [])
	if not (raw_scenes is Array):
		return result
	for raw_entry in (raw_scenes as Array):
		if not (raw_entry is Dictionary):
			continue
		var entry := raw_entry as Dictionary
		if bool(entry.get("coming_soon", false)):
			continue
		var path := str(entry.get("path", "")).strip_edges()
		if path.is_empty():
			continue
		var scene := load_scene_from_path(path)
		if scene.is_empty():
			continue
		scene["_catalog_thumbnail"] = str(entry.get("thumbnail", ""))
		scene["_catalog_test"] = bool(entry.get("test", false))
		scene["_catalog_attribution"] = str(entry.get("attribution", ""))
		scene["_catalog_path"] = path
		result.append(scene)
	return result


## Angekündigte Szenen („Coming soon“): nur ID, Titel und Klassenstufe,
## noch ohne Bild und Daten. Sie stehen in der Auswahl hinter den
## spielbaren Szenen.
static func get_coming_soon() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		return result
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		return result
	var raw_scenes: Variant = (parsed as Dictionary).get("scenes", [])
	if not (raw_scenes is Array):
		return result
	for raw_entry in (raw_scenes as Array):
		if raw_entry is Dictionary and bool((raw_entry as Dictionary).get("coming_soon", false)):
			var entry := raw_entry as Dictionary
			result.append({
				"id": str(entry.get("id", "")),
				"title": str(entry.get("title", "Wimmelbild")),
				"grade": int(entry.get("grade", 0)),
			})
	return result


static func load_scene_from_path(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("WimmelCatalog: Szene fehlt: " + path)
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("WimmelCatalog: Szene ist kein JSON-Objekt: " + path)
		return {}
	var task := WimmelSchema.normalize(parsed as Dictionary)
	var validation := WimmelSchema.validate(task, true)
	if not bool(validation.get("ok", false)):
		push_warning("WimmelCatalog: Szene ungültig: %s – %s" % [path, str(validation.get("errors", []))])
		return {}
	return task


static func get_scene(scene_id: String) -> Dictionary:
	for scene in get_scenes():
		if str(scene.get("id", "")) == scene_id:
			return scene
	return {}


static func mission_count(scene: Dictionary) -> int:
	return WimmelSchema.get_missions(scene).size()


static func target_count(scene: Dictionary) -> int:
	var missions := WimmelSchema.get_missions(scene)
	var total := 0
	for mission in missions:
		var targets: Variant = mission.get("targets", [])
		if targets is Array:
			total += (targets as Array).size()
	return total


static func scene_stars(scene: Dictionary) -> int:
	return WimmelProgress.scene_stars(str(scene.get("id", "")))
