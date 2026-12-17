class_name ProfileStore
extends RefCounted

## Mehrmand-Spielstände: Kinderprofile anlegen, wechseln, entfernen und Snapshot-Verwaltung.
## Alle Zugriffe auf den SaveManager laufen über die Host-Referenz.

var host: Variant = null


func get_child_profiles() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var raw: Variant = host._data.get("children", [])
	if not (raw is Array):
		return result
	var active_id = host.get_active_child_id()
	var profile = host.get_profile()
	var profile_name = str(profile.get("name", "")).strip_edges()
	for entry in raw as Array:
		if not (entry is Dictionary):
			continue
		var child = (entry as Dictionary).duplicate(true)
		if str(child.get("id", "")) == active_id:
			if not profile_name.is_empty():
				child["name"] = profile_name
			child["avatar"] = host.get_profile_avatar()
			child["grade"] = host.get_selected_grade()
			child["active"] = true
		else:
			child["active"] = false
		result.append(child)
	return result


func get_active_child_id() -> String:
	return str(host._data.get("active_child_id", ""))


func get_child_limit() -> int:
	return host.CHILD_LIMIT


func get_active_child() -> Dictionary:
	var active_id = host.get_active_child_id()
	for child in host.get_child_profiles():
		if str(child.get("id", "")) == active_id:
			return child
	return {}


func add_child_profile(display_name: String, avatar: String = "avatar_001", grade: int = 0) -> String:
	var children = host.get_child_profiles()
	if children.size() >= host.CHILD_LIMIT:
		return ""
	host._store_active_child()
	var id = host._new_child_id()
	var safe_name = display_name.strip_edges().substr(0, 18)
	if safe_name.is_empty():
		safe_name = "Kind %d" % (children.size() + 1)
	var snapshot = host._default_child_snapshot(safe_name, avatar, grade)
	var snapshots: Dictionary = host._data.get("child_snapshots", {})
	snapshots[id] = snapshot
	host._data["child_snapshots"] = snapshots
	var raw: Array = host._data.get("children", [])
	raw.append({
		"id": id,
		"name": safe_name,
		"avatar": avatar if host.is_valid_avatar(avatar) and avatar != "custom" else "avatar_001",
		"grade": clampi(grade, 0, 4),
		"created": int(Time.get_unix_time_from_system())
	})
	host._data["children"] = raw
	host._data["active_child_id"] = id
	host._apply_child_snapshot(snapshot)
	host.save_data()
	host.children_changed.emit()
	host.child_switched.emit(id)
	host.data_loaded.emit()
	return id


func switch_child(child_id: String) -> bool:
	if child_id.is_empty() or child_id == host.get_active_child_id():
		return false
	var snapshots: Dictionary = host._data.get("child_snapshots", {})
	if not snapshots.has(child_id):
		return false
	host._store_active_child()
	snapshots = host._data.get("child_snapshots", {})
	var snapshot: Variant = snapshots.get(child_id, {})
	if not (snapshot is Dictionary):
		return false
	host._apply_child_snapshot(snapshot as Dictionary)
	host._data["active_child_id"] = child_id
	host._sync_active_child_meta()
	host.save_data()
	host.children_changed.emit()
	host.child_switched.emit(child_id)
	host.data_loaded.emit()
	return true


func remove_child_profile(child_id: String) -> bool:
	if child_id.is_empty():
		return false
	var raw: Variant = host._data.get("children", [])
	if not (raw is Array):
		return false
	var children = raw as Array
	if children.size() <= 1:
		return false
	var remove_index = -1
	for index in children.size():
		if children[index] is Dictionary and str((children[index] as Dictionary).get("id", "")) == child_id:
			remove_index = index
			break
	if remove_index < 0:
		return false
	var was_active = child_id == host.get_active_child_id()
	if not was_active:
		host._store_active_child()
	var snapshots: Dictionary = host._data.get("child_snapshots", {})
	snapshots.erase(child_id)
	children.remove_at(remove_index)
	host._data["children"] = children
	host._data["child_snapshots"] = snapshots
	if was_active:
		var next_id = ""
		for entry in children:
			if entry is Dictionary:
				next_id = str((entry as Dictionary).get("id", ""))
				if not next_id.is_empty():
					break
		if next_id.is_empty():
			return false
		host._data["active_child_id"] = next_id
		var next_snapshot_value: Variant = snapshots.get(next_id, {})
		var next_snapshot: Dictionary = next_snapshot_value if next_snapshot_value is Dictionary else {}
		host._apply_child_snapshot(next_snapshot)
		host._sync_active_child_meta()
		host.save_data()
		host.children_changed.emit()
		host.child_switched.emit(next_id)
		host.data_loaded.emit()
	else:
		host._sync_active_child_meta()
		host.save_data()
		host.children_changed.emit()
	return true


func _store_active_child() -> void:
	var active_id = host.get_active_child_id()
	if active_id.is_empty():
		return
	var snapshot: Dictionary = {}
	for key in host.CHILD_SCOPED_KEYS:
		var value: Variant = host._data.get(key, null)
		snapshot[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	var snapshots: Dictionary = host._data.get("child_snapshots", {})
	snapshots[active_id] = snapshot
	host._data["child_snapshots"] = snapshots
	host._sync_active_child_meta()


func _apply_child_snapshot(snapshot: Dictionary) -> void:
	var defaults = host._build_defaults()
	for key in host.CHILD_SCOPED_KEYS:
		var value: Variant = snapshot.get(key, defaults.get(key, null))
		host._data[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	host._data["profile"] = host._merge_dicts(
		host._data.get("profile", {}) as Dictionary if host._data.get("profile", {}) is Dictionary else {},
		defaults.get("profile", {}) as Dictionary
	)


func _default_child_snapshot(display_name: String, avatar: String, grade: int) -> Dictionary:
	var defaults = host._build_defaults()
	var snapshot: Dictionary = {}
	for key in host.CHILD_SCOPED_KEYS:
		var value: Variant = defaults.get(key, null)
		snapshot[key] = value.duplicate(true) if value is Dictionary or value is Array else value
	var safe_avatar = avatar if host.is_valid_avatar(avatar) and avatar != "custom" else "avatar_001"
	snapshot["profile"] = {
		"name": display_name.strip_edges().substr(0, 18),
		"avatar": safe_avatar,
		"onboarded": true
	}
	snapshot["selected_grade"] = clampi(grade, 0, 4)
	return snapshot


func _sync_active_child_meta() -> void:
	var active_id = host.get_active_child_id()
	if active_id.is_empty():
		return
	var raw: Variant = host._data.get("children", [])
	if not (raw is Array):
		return
	var children = raw as Array
	var profile = host.get_profile()
	var profile_name = str(profile.get("name", "")).strip_edges()
	for index in children.size():
		if not (children[index] is Dictionary):
			continue
		var entry = children[index] as Dictionary
		if str(entry.get("id", "")) != active_id:
			continue
		if not profile_name.is_empty():
			entry["name"] = profile_name
		entry["avatar"] = host.get_profile_avatar()
		entry["grade"] = host.get_selected_grade()
		children[index] = entry
		break
	host._data["children"] = children


func _new_child_id() -> String:
	var raw: Variant = host._data.get("children", [])
	var highest = 0
	if raw is Array:
		for entry in raw as Array:
			if not (entry is Dictionary):
				continue
			var id = str((entry as Dictionary).get("id", ""))
			if id.begins_with("child_") and id.substr(6).is_valid_int():
				highest = maxi(highest, int(id.substr(6)))
	return "child_%d" % (highest + 1)
