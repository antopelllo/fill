class_name WimmelViewMath
extends RefCounted

## Gemeinsame Mathematik für Wimmel-Canvas und Editor-Canvas.
## Alle Hotspots sind auf 0..1 normiert; diese Helfer rechnen zwischen
## Bildpixeln, normierten Koordinaten und Bildschirmkoordinaten um.


static func fit_scale(canvas_size: Vector2, image_size: Vector2, padding: float = 10.0) -> float:
	if image_size.x <= 0.0 or image_size.y <= 0.0:
		return 0.01
	var available := canvas_size - Vector2(padding * 2.0, padding * 2.0)
	if available.x <= 1.0 or available.y <= 1.0:
		return 0.01
	return maxf(0.01, minf(available.x / image_size.x, available.y / image_size.y))


static func centered_offset(canvas_size: Vector2, image_size: Vector2, scale_value: float) -> Vector2:
	return (canvas_size - image_size * scale_value) * 0.5


static func clamp_offset(offset: Vector2, canvas_size: Vector2, image_size: Vector2, scale_value: float) -> Vector2:
	var scaled := image_size * scale_value
	var result := offset
	if scaled.x <= canvas_size.x:
		result.x = (canvas_size.x - scaled.x) * 0.5
	else:
		result.x = clampf(result.x, canvas_size.x - scaled.x, 0.0)
	if scaled.y <= canvas_size.y:
		result.y = (canvas_size.y - scaled.y) * 0.5
	else:
		result.y = clampf(result.y, canvas_size.y - scaled.y, 0.0)
	return result


static func image_rect(offset: Vector2, image_size: Vector2, scale_value: float) -> Rect2:
	return Rect2(offset, image_size * scale_value)


static func screen_to_image(screen_pos: Vector2, offset: Vector2, scale_value: float) -> Vector2:
	if scale_value <= 0.0:
		return Vector2.ZERO
	return (screen_pos - offset) / scale_value


static func normalized_rect_to_pixels(rect_value: Array, image_size: Vector2) -> Rect2:
	if rect_value.size() < 4:
		return Rect2()
	return Rect2(
		Vector2(float(rect_value[0]) * image_size.x, float(rect_value[1]) * image_size.y),
		Vector2(float(rect_value[2]) * image_size.x, float(rect_value[3]) * image_size.y)
	)


static func pixels_to_normalized_rect(rect_value: Rect2, image_size: Vector2) -> Array:
	if image_size.x <= 0.0 or image_size.y <= 0.0:
		return [0.0, 0.0, 0.0, 0.0]
	return [
		rect_value.position.x / image_size.x,
		rect_value.position.y / image_size.y,
		rect_value.size.x / image_size.x,
		rect_value.size.y / image_size.y
	]


static func screen_rect_for_item(item: Dictionary, offset: Vector2, image_size: Vector2, scale_value: float) -> Rect2:
	var hitbox: Variant = item.get("hitbox", {})
	if not (hitbox is Dictionary):
		return Rect2()
	var box := hitbox as Dictionary
	var shape := str(box.get("shape", "rect")).to_lower()
	if shape == "polygon":
		var points: Variant = box.get("points", [])
		if not (points is Array) or (points as Array).is_empty():
			return Rect2()
		var min_point := Vector2(1.0, 1.0)
		var max_point := Vector2.ZERO
		for raw_point in (points as Array):
			if not (raw_point is Array) or (raw_point as Array).size() < 2:
				continue
			var point := Vector2(float(raw_point[0]), float(raw_point[1]))
			min_point.x = minf(min_point.x, point.x)
			min_point.y = minf(min_point.y, point.y)
			max_point.x = maxf(max_point.x, point.x)
			max_point.y = maxf(max_point.y, point.y)
		var pixel_rect := Rect2(min_point * image_size, (max_point - min_point) * image_size)
		return Rect2(offset + pixel_rect.position * scale_value, pixel_rect.size * scale_value)
	var rect_value: Variant = box.get("rect", [0.0, 0.0, 0.1, 0.1])
	if not (rect_value is Array) or (rect_value as Array).size() < 4:
		return Rect2()
	var pixel_rect := normalized_rect_to_pixels(rect_value as Array, image_size)
	return Rect2(offset + pixel_rect.position * scale_value, pixel_rect.size * scale_value)


static func zoom_offset(
	focus_screen: Vector2,
	old_offset: Vector2,
	old_scale: float,
	new_scale: float,
	image_size: Vector2
) -> Vector2:
	if old_scale <= 0.0:
		return old_offset
	var image_point := screen_to_image(focus_screen, old_offset, old_scale)
	return focus_screen - image_point * new_scale


static func rect_contains_point(item_rect: Rect2, point: Vector2, padding: float = 0.0) -> bool:
	return item_rect.grow(padding).has_point(point)


static func polygon_contains_point(points: Array, point: Vector2) -> bool:
	if points.size() < 3:
		return false
	var polygon := PackedVector2Array()
	for raw_point in points:
		if raw_point is Array and (raw_point as Array).size() >= 2:
			polygon.append(Vector2(float(raw_point[0]), float(raw_point[1])))
	if polygon.size() < 3:
		return false
	return Geometry2D.is_point_in_polygon(point, polygon)
