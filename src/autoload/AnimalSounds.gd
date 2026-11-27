extends Node

## Zentrale Liste der Tierstimmen aus data/animal_sounds.json.
## Liefert Labels, Bildpfade und spielt die Aufnahmen über den SFXManager.
## Fehlt das Manifest (z. B. in einem alten Build), sind die Listen leer und
## alle Aufrufe verhalten sich neutral.

const MANIFEST_PATH := "res://data/animal_sounds.json"
const AUDIO_DIR := "res://assets/audio/animals/"
const IMAGE_DIR := "res://assets/ui/animals/"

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
		var animal_id := str(entry.get("id", "")).strip_edges()
		if animal_id.is_empty():
			continue
		entry["audio"] = AUDIO_DIR + animal_id + ".ogg"
		entry["image"] = IMAGE_DIR + animal_id + ".png"
		if not ResourceLoader.exists(str(entry["image"])):
			entry["image"] = ""
		_sounds.append(entry)
		_by_id[animal_id] = entry
	_sounds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("de", "")).to_lower() < str(b.get("de", "")).to_lower()
	)


## Alle Tiere mit Ton, alphabetisch nach deutschem Namen.
func all() -> Array[Dictionary]:
	return _sounds


func has_sound(animal_id: String) -> bool:
	return _by_id.has(animal_id.strip_edges())


func entry(animal_id: String) -> Dictionary:
	return _by_id.get(animal_id.strip_edges(), {}) as Dictionary


## Anzeigename in der gewünschten Sprache ("de" oder "en").
func label(animal_id: String, language: String = "de") -> String:
	var data := entry(animal_id)
	if data.is_empty():
		return ""
	var key := "en" if language.to_lower().begins_with("en") else "de"
	var value := str(data.get(key, "")).strip_edges()
	return value if not value.is_empty() else str(data.get("de", ""))


func image_path(animal_id: String) -> String:
	return str(entry(animal_id).get("image", ""))


func audio_path(animal_id: String) -> String:
	return str(entry(animal_id).get("audio", ""))


## Auswahl-Objekt für Choice-/Audio-Aufgaben (value/label/image).
func choice(animal_id: String, language: String = "de") -> Dictionary:
	var text := label(animal_id, language)
	var result := {"value": text, "label": text}
	var image := image_path(animal_id)
	if not image.is_empty():
		result["image"] = image
	return result


func play(animal_id: String, extra_volume_db: float = 0.0) -> bool:
	if not has_sound(animal_id):
		return false
	SFXManager.play_animal(animal_id, extra_volume_db)
	return true
