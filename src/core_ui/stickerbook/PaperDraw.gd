class_name PaperDraw
extends RefCounted

## Zeichen-Helfer für den handgemachten Papier-Look: wackelige Filzstift-
## Linien, gerissene Klebeband-Kanten, Kritzel-Formen. Alles ist über einen
## Seed deterministisch, damit eine Seite beim Neuzeichnen gleich aussieht.

const INK := Color("#3B3226")
const PENCIL := Color(0.36, 0.30, 0.22, 0.55)


static func rng(seed_value: int) -> RandomNumberGenerator:
	var generator := RandomNumberGenerator.new()
	generator.seed = seed_value
	return generator


## Punkte entlang einer Strecke mit sanftem, handgezeichnetem Zittern.
static func wobble_line(from: Vector2, to: Vector2, seed_value: int, amplitude: float = 1.4, step: float = 9.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	var length := from.distance_to(to)
	var count := maxi(2, int(length / step) + 1)
	var normal := (to - from).orthogonal().normalized()
	var generator := rng(seed_value)
	var phase := generator.randf() * TAU
	var freq := generator.randf_range(0.7, 1.4)
	for index in count:
		var t := float(index) / float(count - 1)
		var jitter := sin(phase + t * TAU * freq) * amplitude + generator.randf_range(-0.35, 0.35) * amplitude
		if index == 0 or index == count - 1:
			jitter *= 0.4
		points.append(from.lerp(to, t) + normal * jitter)
	return points


## Geschlossener, leicht schiefer Rahmen mit runden Ecken.
static func wobble_rect(rect: Rect2, seed_value: int, amplitude: float = 1.4, radius: float = 10.0) -> PackedVector2Array:
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.3)
	var p := rect.position
	var e := rect.end
	var corners := [
		[Vector2(p.x + r, p.y), Vector2(e.x - r, p.y), Vector2(e.x, p.y), Vector2(e.x, p.y + r)],
		[Vector2(e.x, p.y + r), Vector2(e.x, e.y - r), Vector2(e.x, e.y), Vector2(e.x - r, e.y)],
		[Vector2(e.x - r, e.y), Vector2(p.x + r, e.y), Vector2(p.x, e.y), Vector2(p.x, e.y - r)],
		[Vector2(p.x, e.y - r), Vector2(p.x, p.y + r), Vector2(p.x, p.y), Vector2(p.x + r, p.y)],
	]
	var points := PackedVector2Array()
	for side in 4:
		var seg: Array = corners[side]
		var line := wobble_line(seg[0], seg[1], seed_value + side * 31, amplitude)
		points.append_array(line)
		# Ecke als kleine quadratische Kurve.
		for step in range(1, 5):
			var t := float(step) / 4.0
			var a: Vector2 = (seg[1] as Vector2).lerp(seg[2], t)
			var b: Vector2 = (seg[2] as Vector2).lerp(seg[3], t)
			points.append(a.lerp(b, t))
	points.append(points[0])
	return points


## Filzstift-Strich: zwei leicht versetzte Linien wirken wie ein echter Stift.
static func marker(canvas: CanvasItem, points: PackedVector2Array, color: Color, width: float = 2.6) -> void:
	if points.size() < 2:
		return
	canvas.draw_polyline(points, color, width, true)
	var offset := PackedVector2Array()
	for point in points:
		offset.append(point + Vector2(0.6, 0.5))
	canvas.draw_polyline(offset, Color(color, color.a * 0.35), width * 0.7, true)


## Gestrichelter Filzstift-Strich entlang eines Linienzugs.
static func dashed(canvas: CanvasItem, points: PackedVector2Array, color: Color, width: float = 2.2, dash: float = 8.0, gap: float = 6.0) -> void:
	var drawing := true
	var left := dash
	var current := PackedVector2Array()
	for index in range(points.size() - 1):
		var a := points[index]
		var b := points[index + 1]
		var seg_len := a.distance_to(b)
		var pos := 0.0
		while pos < seg_len:
			var take := minf(left, seg_len - pos)
			var start := a.lerp(b, pos / seg_len)
			var finish := a.lerp(b, (pos + take) / seg_len)
			if drawing:
				if current.is_empty():
					current.append(start)
				current.append(finish)
			pos += take
			left -= take
			if left <= 0.001:
				if drawing and current.size() >= 2:
					canvas.draw_polyline(current, color, width, true)
				current = PackedVector2Array()
				drawing = not drawing
				left = dash if drawing else gap
	if drawing and current.size() >= 2:
		canvas.draw_polyline(current, color, width, true)


## Klebeband mit gerissenen Enden (Zickzack links und rechts).
static func tape_polygon(size: Vector2, seed_value: int) -> PackedVector2Array:
	var generator := rng(seed_value)
	var points := PackedVector2Array()
	var teeth := maxi(3, int(size.y / 5.0))
	points.append(Vector2(generator.randf_range(0.0, 4.0), 0.0))
	points.append(Vector2(size.x - generator.randf_range(0.0, 4.0), 0.0))
	for index in range(1, teeth):
		var y := size.y * float(index) / float(teeth)
		points.append(Vector2(size.x - (generator.randf_range(0.0, 5.0) if index % 2 == 1 else generator.randf_range(0.0, 1.5)), y))
	points.append(Vector2(size.x - generator.randf_range(0.0, 4.0), size.y))
	points.append(Vector2(generator.randf_range(0.0, 4.0), size.y))
	for index in range(teeth - 1, 0, -1):
		var y := size.y * float(index) / float(teeth)
		points.append(Vector2(generator.randf_range(0.0, 5.0) if index % 2 == 1 else generator.randf_range(0.0, 1.5), y))
	return points


## Tonpapier-Kante: Rechteck mit leicht unregelmäßigem Rand.
static func torn_rect(rect: Rect2, seed_value: int, amplitude: float = 1.6) -> PackedVector2Array:
	var points := wobble_rect(rect, seed_value, amplitude, 8.0)
	points.remove_at(points.size() - 1)
	return points


static func star_points(center: Vector2, outer: float, inner_ratio: float = 0.45, spikes: int = 5, rotation: float = -PI / 2.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in spikes * 2 + 1:
		var angle := rotation + PI / spikes * index
		var radius := outer if index % 2 == 0 else outer * inner_ratio
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	return points


static func heart_points(center: Vector2, size: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in 41:
		var t := TAU * float(index) / 40.0
		var x := 16.0 * pow(sin(t), 3)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		points.append(center + Vector2(x, y) * (size / 34.0))
	return points


static func spiral_points(center: Vector2, size: float, turns: float = 2.4) -> PackedVector2Array:
	var points := PackedVector2Array()
	var steps := int(turns * 24.0)
	for index in steps + 1:
		var t := float(index) / float(steps)
		var angle := t * TAU * turns
		points.append(center + Vector2(cos(angle), sin(angle)) * size * 0.5 * t)
	return points


static func circle_points(center: Vector2, radius: float, seed_value: int, amplitude: float = 0.8) -> PackedVector2Array:
	var points := PackedVector2Array()
	var generator := rng(seed_value)
	var phase := generator.randf() * TAU
	for index in 49:
		var angle := TAU * float(index) / 48.0
		var r := radius + sin(phase + angle * 3.0) * amplitude
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	# Ein Filzstift-Kreis schließt nie ganz genau.
	points.append(center + Vector2(cos(0.25), sin(0.25)) * (radius + amplitude))
	return points
