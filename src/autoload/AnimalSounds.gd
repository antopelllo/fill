extends Node

## Zentrale Liste der Tierstimmen und Geräusche aus data/animal_sounds.json.
## Liefert Labels, Bildpfade und spielt die Aufnahmen über den SFXManager.
## Fehlt das Manifest (z. B. in einem alten Build), sind die Listen leer und
## alle Aufrufe verhalten sich neutral.

const MANIFEST_PATH := "res://data/animal_sounds.json"
const AUDIO_DIR := "res://assets/audio/animals/"
const SOUND_DIR := "res://assets/audio/sounds/"
const IMAGE_DIR := "res://assets/ui/animals/"

const CATEGORY_LABELS := {
	"animal": {"de": "Tier", "en": "animal"},
	"vehicle": {"de": "Fahrzeug", "en": "vehicle"},
	"profession": {"de": "Beruf", "en": "profession"},
	"nature": {"de": "Natur", "en": "nature"},
	"everyday": {"de": "Alltag", "en": "everyday"},
}
const CATEGORY_ORDER := ["animal", "vehicle", "profession", "nature", "everyday"]

var _sounds: Array[Dictionary] = []
var _by_id: Dictionary = {}


func _ready() -> void:
	reload()


func reload() -> void:
	_sounds.clear()
	_by_id.clear()
	if not FileAccess.file_exists(MANIFEST_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not (parsed is Dictionary):
		return
	var raw_sounds: Variant = (parsed as Dictionary).get("sounds", [])
	if not (raw_sounds is Array):
		return
	for raw in (raw_sounds as Array):
		if not (raw is Dictionary):
			continue
		var entry: Dictionary = (raw as Dictionary).duplicate(true)
		var sound_id := str(entry.get("id", "")).strip_edges()
		if sound_id.is_empty():
			continue
		var category := str(entry.get("category", "animal")).strip_edges()
		if category.is_empty():
			category = "animal"
		entry["category"] = category
		var audio_path := str(entry.get("file", "")).strip_edges()
		if audio_path.is_empty():
			audio_path = SOUND_DIR + sound_id + ".ogg"
			if not ResourceLoader.exists(audio_path):
				audio_path = AUDIO_DIR + sound_id + ".ogg"
		entry["audio"] = audio_path
		var image_path := str(entry.get("image", "")).strip_edges()
		if image_path.is_empty():
			image_path = IMAGE_DIR + sound_id + ".png"
		entry["image"] = image_path if ResourceLoader.exists(image_path) else ""
		_sounds.append(entry)
		_by_id[sound_id] = entry
	_sounds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var order_a := CATEGORY_ORDER.find(str(a.get("category", "animal")))
		var order_b := CATEGORY_ORDER.find(str(b.get("category", "animal")))
		if order_a != order_b:
			return order_a < order_b
		return str(a.get("de", "")).to_lower() < str(b.get("de", "")).to_lower()
	)


## Alle Geräusche mit Ton, nach Kategorie und deutschem Namen sortiert.
func all() -> Array[Dictionary]:
	return _sounds


func has_sound(sound_id: String) -> bool:
	return _by_id.has(sound_id.strip_edges())


func entry(sound_id: String) -> Dictionary:
	return _by_id.get(sound_id.strip_edges(), {}) as Dictionary


func category(sound_id: String) -> String:
	return str(entry(sound_id).get("category", "animal"))


func is_animal(sound_id: String) -> bool:
	return category(sound_id) == "animal"


## Anzeigename in der gewünschten Sprache ("de" oder "en").
func label(sound_id: String, language: String = "de") -> String:
	var data := entry(sound_id)
	if data.is_empty():
		return ""
	var key := "en" if language.to_lower().begins_with("en") else "de"
	var value := str(data.get(key, "")).strip_edges()
	return value if not value.is_empty() else str(data.get("de", ""))


## Anzeigename mit Kategorie für Auswahllisten, z. B. "Fahrzeug · Auto".
func menu_label(sound_id: String, language: String = "de") -> String:
	var text := label(sound_id, language)
	if text.is_empty():
		return ""
	var key := "en" if language.to_lower().begins_with("en") else "de"
	var labels: Dictionary = CATEGORY_LABELS.get(category(sound_id), {})
	var prefix := str(labels.get(key, labels.get("de", ""))).strip_edges()
	return text if prefix.is_empty() else "%s · %s" % [prefix, text]


## Sprechender Button-Text für die Wiedergabe.
func audio_label(sound_id: String) -> String:
	return "Tierstimme anhören" if is_animal(sound_id) else "Geräusch anhören"


func image_path(sound_id: String) -> String:
	return str(entry(sound_id).get("image", ""))


func audio_path(sound_id: String) -> String:
	return str(entry(sound_id).get("audio", ""))


## Auswahl-Objekt für Choice-/Audio-Aufgaben (value/label/image).
func choice(sound_id: String, language: String = "de") -> Dictionary:
	var text := label(sound_id, language)
	var result := {"value": text, "label": text}
	var image := image_path(sound_id)
	if not image.is_empty():
		result["image"] = image
	return result


func play(sound_id: String, extra_volume_db: float = 0.0) -> bool:
	if not has_sound(sound_id):
		return false
	SFXManager.play_animal(sound_id, extra_volume_db)
	return true
