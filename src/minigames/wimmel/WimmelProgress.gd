class_name WimmelProgress
extends RefCounted

## Fortschritt und Fundbuch für Wimmelbilder. Liegt im child-scoped
## SaveManager-Bereich "wimmel", damit jedes Kind einen eigenen Stand hat.

const SECTION := "wimmel"


static func _autoload(autoload_name: String) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return null
	return tree.root.get_node_or_null(autoload_name)


static func _save_section() -> Dictionary:
	var manager := _autoload("SaveManager")
	if manager == null:
		return {}
	var value: Variant = manager.call("get_section", SECTION)
	return value as Dictionary if value is Dictionary else {}


static func _write_section(key: String, value: Variant) -> void:
	var manager := _autoload("SaveManager")
	if manager == null:
		return
	manager.call("set_section_value", SECTION, key, value, false)
	manager.call("request_save")


static func mission_key(scene_id: String, mission_id: String) -> String:
	return WimmelSchema.mission_signature(scene_id, mission_id)


static func get_mission(scene_id: String, mission_id: String) -> Dictionary:
	var section := _save_section()
	var missions_value: Variant = section.get("missions", {})
	if not (missions_value is Dictionary):
		return {}
	var raw: Variant = (missions_value as Dictionary).get(mission_key(scene_id, mission_id), {})
	if raw is Dictionary:
		return (raw as Dictionary).duplicate(true)
	return {}


static func get_found(scene_id: String, mission_id: String) -> Array:
	var entry := get_mission(scene_id, mission_id)
	var found_value: Variant = entry.get("found", [])
	var result: Array = []
	if found_value is Array:
		for raw_id in (found_value as Array):
			result.append(str(raw_id))
	return result


static func is_completed(scene_id: String, mission_id: String) -> bool:
	return bool(get_mission(scene_id, mission_id).get("completed", false))


static func get_stars(scene_id: String, mission_id: String) -> int:
	return clampi(int(get_mission(scene_id, mission_id).get("stars", 0)), 0, 3)


static func scene_stars(scene_id: String) -> int:
	var section := _save_section()
	var missions_value: Variant = section.get("missions", {})
	if not (missions_value is Dictionary):
		return 0
	var total := 0
	for key in (missions_value as Dictionary).keys():
		var key_text := str(key)
		if not key_text.begins_with(scene_id + "::"):
			continue
		var entry: Variant = (missions_value as Dictionary)[key]
		if entry is Dictionary:
			total += clampi(int((entry as Dictionary).get("stars", 0)), 0, 3)
	return total


static func total_stars() -> int:
	var section := _save_section()
	var missions_value: Variant = section.get("missions", {})
	if not (missions_value is Dictionary):
		return 0
	var total := 0
	for key in (missions_value as Dictionary).keys():
		var entry: Variant = (missions_value as Dictionary)[key]
		if entry is Dictionary:
			total += clampi(int((entry as Dictionary).get("stars", 0)), 0, 3)
	return total


static func stars_for_hints(hints: int) -> int:
	if hints <= 0:
		return 3
	if hints <= 2:
		return 2
	return 1


static func save_found(scene_id: String, mission_id: String, found: Array, hints: int) -> void:
	var entry := get_mission(scene_id, mission_id)
	entry["found"] = found.duplicate()
	entry["hints"] = maxi(0, hints)
	entry["last_played"] = int(Time.get_unix_time_from_system())
	# Ein abgeschlossener Auftrag bleibt abgeschlossen; beim erneuten Spielen
	# wird der gefundene Stand nicht als "noch nicht fertig" gespeichert.
	if not bool(entry.get("completed", false)):
		entry["completed"] = false
		entry["stars"] = 0
	_save_entry(scene_id, mission_id, entry)


static func complete_mission(scene_id: String, mission_id: String, found: Array, hints: int, stars: int) -> void:
	var entry := get_mission(scene_id, mission_id)
	entry["found"] = found.duplicate()
	entry["hints"] = maxi(0, hints)
	entry["completed"] = true
	entry["stars"] = clampi(stars, 1, 3)
	entry["last_played"] = int(Time.get_unix_time_from_system())
	_save_entry(scene_id, mission_id, entry)


static func reset_mission(scene_id: String, mission_id: String) -> void:
	var entry := get_mission(scene_id, mission_id)
	entry["found"] = []
	entry["hints"] = 0
	entry["completed"] = false
	entry["stars"] = 0
	entry["last_played"] = int(Time.get_unix_time_from_system())
	# coins_awarded bleibt erhalten: Wiederholung darf keine Münzen farmen.
	_save_entry(scene_id, mission_id, entry)


static func award_coins_once(scene_id: String, mission_id: String, amount: int) -> bool:
	if amount <= 0:
		return false
	var entry := get_mission(scene_id, mission_id)
	if bool(entry.get("coins_awarded", false)):
		return false
	var coins := _autoload("CoinManager")
	if coins != null:
		coins.call("add_coins", amount)
	entry["coins_awarded"] = true
	_save_entry(scene_id, mission_id, entry)
	return true


static func record_album(scene_id: String, item: Dictionary) -> void:
	var item_id := str(item.get("id", "")).strip_edges()
	if item_id.is_empty():
		return
	var section := _save_section()
	var album_value: Variant = section.get("album", {})
	var album: Dictionary = album_value as Dictionary if album_value is Dictionary else {}
	var key := mission_key(scene_id, item_id)
	if album.has(key):
		return
	album[key] = {
		"scene_id": scene_id,
		"item_id": item_id,
		"label": str(item.get("label", "")),
		"fact": str(item.get("fact", "")),
		"found_at": int(Time.get_unix_time_from_system())
	}
	_write_section("album", album)


static func get_album() -> Array[Dictionary]:
	var section := _save_section()
	var album_value: Variant = section.get("album", {})
	var result: Array[Dictionary] = []
	if album_value is Dictionary:
		for key in (album_value as Dictionary).keys():
			var entry: Variant = (album_value as Dictionary)[key]
			if entry is Dictionary:
				result.append((entry as Dictionary).duplicate(true))
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("found_at", 0)) > int(b.get("found_at", 0))
	)
	return result


## IDs aller Objekte einer Szene, die schon einmal gefunden wurden (über
## alle Aufträge hinweg, aus dem Fundbuch). Grundlage fürs Einfärben.
static func get_album_item_ids(scene_id: String) -> Array:
	var result: Array = []
	for entry in get_album():
		if str(entry.get("scene_id", "")) == scene_id:
			var item_id := str(entry.get("item_id", ""))
			if not item_id.is_empty() and not result.has(item_id):
				result.append(item_id)
	return result


static func _save_entry(scene_id: String, mission_id: String, entry: Dictionary) -> void:
	var section := _save_section()
	var missions_value: Variant = section.get("missions", {})
	var missions: Dictionary = missions_value as Dictionary if missions_value is Dictionary else {}
	entry["scene_id"] = scene_id
	entry["mission_id"] = mission_id
	missions[mission_key(scene_id, mission_id)] = entry.duplicate(true)
	_write_section("missions", missions)
