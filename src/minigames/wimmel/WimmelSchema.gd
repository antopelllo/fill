class_name WimmelSchema
extends RefCounted

## Datenmodell und Validierung für Wimmelbild-Aufgaben.
##
## Ein Wimmelbild ist eine normale Aufgabe mit type = "wimmel". Die
## Koordinaten der Hotspots sind auf 0..1 normiert. Ein Bild kann mehrere
## Aufträge (missions) haben; jeder Auftrag verweist auf Ziel-IDs.

const SCHEMA_VERSION := 1
const FACT_MAX_LENGTH := 180
const FACT_RECOMMENDED_LENGTH := 140
const MIN_TARGETS := 2
const MAX_TARGETS := 12
const MAX_ITEMS := 30
const MAX_MISSIONS := 6


static func normalize(task_value: Dictionary) -> Dictionary:
	var task := task_value.duplicate(true)
	task["type"] = "wimmel"
	task["wimmel_version"] = int(task.get("wimmel_version", SCHEMA_VERSION))
	if str(task.get("answer", "")).strip_edges().is_empty():
		# LessonLoader überspringt Aufgaben ohne answer. Wimmelbilder brauchen
		# keine klassische Antwort, der Marker hält sie kompatibel.
		task["answer"] = "wimmel"
	if not (task.get("items", []) is Array):
		task["items"] = []
	if not (task.get("quiz", []) is Array):
		task["quiz"] = []
	if not (task.get("rewards", {}) is Dictionary):
		task["rewards"] = {"coins": 2}
	if not (task.get("meta", {}) is Dictionary):
		task["meta"] = {"source": "builtin"}
	if not (task.get("image_size", []) is Array) or (task.get("image_size", []) as Array).size() < 2:
		task["image_size"] = [0.0, 0.0]
	var raw_missions: Variant = task.get("missions", [])
	if not (raw_missions is Array) or (raw_missions as Array).is_empty():
		var targets: Array = []
		var raw_targets: Variant = task.get("targets", [])
		if raw_targets is Array:
			for raw_target in (raw_targets as Array):
				targets.append(str(raw_target))
		var prompt := str(task.get("prompt", "")).strip_edges()
		var spoken := str(task.get("spoken", "")).strip_edges()
		if spoken.is_empty():
			spoken = prompt
		task["missions"] = [{
			"id": "mission_1",
			"label": "Auftrag",
			"prompt": prompt,
			"spoken": spoken,
			"targets": targets,
			"hint": str(task.get("hint", "")).strip_edges()
		}]
	return task


static func get_missions(task_value: Dictionary) -> Array[Dictionary]:
	var task := normalize(task_value)
	var result: Array[Dictionary] = []
	var raw_missions: Variant = task.get("missions", [])
	if raw_missions is Array:
		for raw_mission in (raw_missions as Array):
			if raw_mission is Dictionary:
				result.append((raw_mission as Dictionary).duplicate(true))
	return result


static func get_items(task_value: Dictionary) -> Array[Dictionary]:
	var task := normalize(task_value)
	var result: Array[Dictionary] = []
	var raw_items: Variant = task.get("items", [])
	if raw_items is Array:
		for raw_item in (raw_items as Array):
			if raw_item is Dictionary:
				result.append((raw_item as Dictionary).duplicate(true))
	return result


static func find_item(task_value: Dictionary, item_id: String) -> Dictionary:
	for item in get_items(task_value):
		if str(item.get("id", "")) == item_id:
			return item
	return {}


static func mission_target_items(task_value: Dictionary, mission: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var targets: Variant = mission.get("targets", [])
	if not (targets is Array):
		return result
	for raw_target in (targets as Array):
		var item := find_item(task_value, str(raw_target))
		if not item.is_empty():
			result.append(item)
	return result


static func mission_mode(mission: Dictionary) -> String:
	var mode := str(mission.get("mode", "find")).strip_edges().to_lower()
	return mode if not mode.is_empty() else "find"


static func is_listen_mission(mission: Dictionary) -> bool:
	return mission_mode(mission) == "listen"


static func validate(task_value: Dictionary, allow_user_path: bool = true) -> Dictionary:
	var task := normalize(task_value)
	var errors: Array[String] = []
	var warnings: Array[String] = []
	var scene_id := str(task.get("id", "")).strip_edges()
	if scene_id.is_empty():
		errors.append("Die Szene braucht eine ID.")
	if str(task.get("prompt", "")).strip_edges().is_empty():
		errors.append("Die Szene braucht einen Aufgabentext.")
	elif str(task.get("prompt", "")).strip_edges().length() > 240:
		errors.append("Der Aufgabentext ist zu lang (maximal 240 Zeichen).")
	if str(task.get("title", "")).strip_edges().length() > 80:
		errors.append("Der Titel ist zu lang (maximal 80 Zeichen).")
	var image_path := str(task.get("scene_image", "")).strip_edges()
	if image_path.is_empty():
		errors.append("Es ist kein Szenenbild hinterlegt.")
	elif not _is_allowed_image_path(image_path, allow_user_path):
		errors.append("Der Bildpfad ist nicht erlaubt: %s" % image_path)
	var color_path := str(task.get("scene_image_color", "")).strip_edges()
	if not color_path.is_empty() and not _is_allowed_image_path(color_path, allow_user_path):
		errors.append("Der Pfad des ausgemalten Bilds ist nicht erlaubt: %s" % color_path)
	var image_size: Variant = task.get("image_size", [])
	if image_size is Array and (image_size as Array).size() >= 2:
		var image_width := float((image_size as Array)[0])
		var image_height := float((image_size as Array)[1])
		if image_width < 0.0 or image_height < 0.0:
			errors.append("Die Bildgröße ist ungültig.")
	var items := get_items(task)
	if items.is_empty():
		errors.append("Es sind keine Objekte markiert.")
	if items.size() > MAX_ITEMS:
		errors.append("Es sind zu viele Objekte markiert (maximal %d)." % MAX_ITEMS)
	var seen_ids := {}
	for index in items.size():
		var item := items[index]
		var item_id := str(item.get("id", "")).strip_edges()
		if item_id.is_empty():
			errors.append("Objekt %d hat keine ID." % (index + 1))
		elif seen_ids.has(item_id):
			errors.append("Doppelte Objekt-ID: %s." % item_id)
		seen_ids[item_id] = true
		if str(item.get("label", "")).strip_edges().is_empty():
			errors.append("Objekt %d hat keinen Namen." % (index + 1))
		elif str(item.get("label", "")).strip_edges().length() > 60:
			errors.append("Der Name von Objekt %d ist zu lang (maximal 60 Zeichen)." % (index + 1))
		var fact := str(item.get("fact", "")).strip_edges()
		if fact.length() > FACT_MAX_LENGTH:
			errors.append("Der Fakt von „%s“ ist zu lang (%d Zeichen, maximal %d)." % [
				str(item.get("label", item_id)), fact.length(), FACT_MAX_LENGTH
			])
		elif fact.length() > FACT_RECOMMENDED_LENGTH:
			warnings.append("Der Fakt von „%s“ ist etwas lang (%d Zeichen)." % [
				str(item.get("label", item_id)), fact.length()
			])
		var fact_more := str(item.get("fact_more", "")).strip_edges()
		if fact_more.length() > 300:
			errors.append("„Mehr erfahren“ von „%s“ ist zu lang (maximal 300 Zeichen)." % str(item.get("label", item_id)))
		var sound_path := str(item.get("sound", "")).strip_edges()
		if not sound_path.is_empty() and not sound_path.begins_with("res://assets/audio/"):
			errors.append("Objekt „%s“ hat einen ungültigen Tonpfad." % str(item.get("label", item_id)))
		_validate_hitbox(item.get("hitbox", {}), errors, item_id)
	var missions := get_missions(task)
	if missions.is_empty():
		errors.append("Es gibt keinen Auftrag.")
	if missions.size() > MAX_MISSIONS:
		errors.append("Es gibt zu viele Aufträge (maximal %d)." % MAX_MISSIONS)
	var seen_missions := {}
	for mission_index in missions.size():
		var mission := missions[mission_index]
		var mission_id := str(mission.get("id", "")).strip_edges()
		if mission_id.is_empty():
			errors.append("Auftrag %d hat keine ID." % (mission_index + 1))
		elif seen_missions.has(mission_id):
			errors.append("Doppelte Auftrags-ID: %s." % mission_id)
		seen_missions[mission_id] = true
		var prompt := str(mission.get("prompt", "")).strip_edges()
		var spoken := str(mission.get("spoken", "")).strip_edges()
		if prompt.is_empty() and spoken.is_empty():
			errors.append("Auftrag %d hat keinen Text." % (mission_index + 1))
		elif prompt.length() > 240:
			errors.append("Auftrag %d hat einen zu langen Text (maximal 240 Zeichen)." % (mission_index + 1))
		var mode := mission_mode(mission)
		if mode != "find" and mode != "listen":
			errors.append("Auftrag %d hat einen unbekannten Modus: %s." % [mission_index + 1, mode])
		var targets_value: Variant = mission.get("targets", [])
		if not (targets_value is Array):
			errors.append("Auftrag %d hat keine Ziel-Liste." % (mission_index + 1))
			continue
		var targets := targets_value as Array
		if targets.size() < MIN_TARGETS:
			errors.append("Auftrag %d braucht mindestens %d Ziele." % [mission_index + 1, MIN_TARGETS])
		if targets.size() > MAX_TARGETS:
			errors.append("Auftrag %d hat zu viele Ziele (maximal %d)." % [mission_index + 1, MAX_TARGETS])
		var seen_targets := {}
		for raw_target in targets:
			var target_id := str(raw_target)
			if target_id.is_empty() or not seen_ids.has(target_id):
				errors.append("Auftrag %d verweist auf ein unbekanntes Ziel: %s." % [mission_index + 1, target_id])
				continue
			if seen_targets.has(target_id):
				errors.append("Auftrag %d enthält das Ziel doppelt: %s." % [mission_index + 1, target_id])
			seen_targets[target_id] = true
			var item := find_item(task, target_id)
			if str(item.get("fact", "")).strip_edges().is_empty():
				errors.append("Das Ziel „%s“ braucht einen Fakt." % str(item.get("label", target_id)))
			if mode == "listen" and str(item.get("sound", "")).strip_edges().is_empty():
				errors.append("Das Ziel „%s“ braucht für den Hör-Auftrag einen Ton." % str(item.get("label", target_id)))
	return {
		"ok": errors.is_empty(),
		"errors": errors,
		"warnings": warnings,
		"task": task
	}


static func _is_allowed_image_path(path: String, allow_user_path: bool) -> bool:
	if path.begins_with("res://"):
		return true
	if allow_user_path and path.begins_with("user://"):
		return true
	if allow_user_path and (path.begins_with("/") or path.begins_with("C:/") or path.begins_with("C:\\")):
		return true
	return false


static func _validate_hitbox(raw_hitbox: Variant, errors: Array[String], item_id: String) -> bool:
	if not (raw_hitbox is Dictionary):
		errors.append("Objekt „%s“ hat keine Hotspot-Daten." % item_id)
		return false
	var hitbox := raw_hitbox as Dictionary
	var shape := str(hitbox.get("shape", "rect")).to_lower()
	if shape == "polygon":
		var points: Variant = hitbox.get("points", [])
		if not (points is Array) or (points as Array).size() < 3:
			errors.append("Objekt „%s“ hat kein gültiges Polygon." % item_id)
			return false
		for raw_point in (points as Array):
			if not (raw_point is Array) or (raw_point as Array).size() < 2:
				errors.append("Objekt „%s“ hat einen ungültigen Polygonpunkt." % item_id)
				return false
			var x := float((raw_point as Array)[0])
			var y := float((raw_point as Array)[1])
			if x < -0.001 or x > 1.001 or y < -0.001 or y > 1.001:
				errors.append("Objekt „%s“ liegt außerhalb des Bildes." % item_id)
				return false
		return true
	var rect_value: Variant = hitbox.get("rect", [])
	if not (rect_value is Array) or (rect_value as Array).size() < 4:
		errors.append("Objekt „%s“ hat kein gültiges Rechteck." % item_id)
		return false
	var x := float((rect_value as Array)[0])
	var y := float((rect_value as Array)[1])
	var width := float((rect_value as Array)[2])
	var height := float((rect_value as Array)[3])
	if x < -0.001 or y < -0.001 or width <= 0.001 or height <= 0.001:
		errors.append("Objekt „%s“ hat eine ungültige Größe." % item_id)
		return false
	if x + width > 1.001 or y + height > 1.001:
		errors.append("Objekt „%s“ liegt außerhalb des Bildes." % item_id)
		return false
	return true


static func crop_rect_for_item(item: Dictionary, image_size: Vector2) -> Rect2:
	if image_size.x <= 0.0 or image_size.y <= 0.0:
		return Rect2()
	var hitbox: Variant = item.get("hitbox", {})
	if not (hitbox is Dictionary):
		return Rect2()
	var box := hitbox as Dictionary
	var pixel_rect := Rect2()
	if str(box.get("shape", "rect")).to_lower() == "polygon":
		var points: Variant = box.get("points", [])
		if points is Array and not (points as Array).is_empty():
			var min_point := Vector2(1.0, 1.0)
			var max_point := Vector2.ZERO
			for raw_point in (points as Array):
				if raw_point is Array and (raw_point as Array).size() >= 2:
					var point := Vector2(float(raw_point[0]), float(raw_point[1]))
					min_point.x = minf(min_point.x, point.x)
					min_point.y = minf(min_point.y, point.y)
					max_point.x = maxf(max_point.x, point.x)
					max_point.y = maxf(max_point.y, point.y)
			pixel_rect = Rect2(min_point * image_size, (max_point - min_point) * image_size)
	else:
		var rect_value: Variant = box.get("rect", [])
		if rect_value is Array and (rect_value as Array).size() >= 4:
			pixel_rect = WimmelViewMath.normalized_rect_to_pixels(rect_value as Array, image_size)
	if pixel_rect.size.x <= 0.0 or pixel_rect.size.y <= 0.0:
		return Rect2()
	var padding := maxf(8.0, minf(pixel_rect.size.x, pixel_rect.size.y) * 0.22)
	var padded := pixel_rect.grow(padding)
	padded.position.x = clampf(padded.position.x, 0.0, image_size.x)
	padded.position.y = clampf(padded.position.y, 0.0, image_size.y)
	padded.size.x = minf(padded.size.x, image_size.x - padded.position.x)
	padded.size.y = minf(padded.size.y, image_size.y - padded.position.y)
	if padded.size.x <= 0.0 or padded.size.y <= 0.0:
		# Fallback: quadratischer Ausschnitt um die Objektmitte.
		var side := maxf(24.0, minf(image_size.x, image_size.y) * 0.18)
		var center := pixel_rect.get_center()
		var fallback := Rect2(center - Vector2(side * 0.5, side * 0.5), Vector2(side, side))
		fallback.position.x = clampf(fallback.position.x, 0.0, maxf(0.0, image_size.x - side))
		fallback.position.y = clampf(fallback.position.y, 0.0, maxf(0.0, image_size.y - side))
		return fallback
	return padded


static func level_label(grade: int) -> String:
	return ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"][clampi(grade, 0, 4)]


static func mission_signature(scene_id: String, mission_id: String) -> String:
	return "%s::%s" % [scene_id, mission_id]
