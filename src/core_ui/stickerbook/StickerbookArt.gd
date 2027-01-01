class_name StickerbookArt
extends RefCounted

## Austauschbare Grafiken für das Stickerbuch.
##
## Alles im Stickerbuch wird zunächst im Code „gezeichnet“ (Filzstift-Linien,
## Klebeband, Stempel …). Liegt unter `assets/ui/stickerbook/` eine
## gleichnamige PNG-Datei (z. B. eine eingescannte Zeichnung), wird sie
## stattdessen verwendet. Die Dateinamen stehen in
## `assets/ui/stickerbook/README.md`.
##
## Gezeichnete Sticker: `assets/ui/stickers/drawn/<sticker_id>.png` ersetzt
## das komponierte Sticker-Bild, ohne dass Katalog oder Generator geändert
## werden müssen.

const DIR := "res://assets/ui/stickerbook/"
const DRAWN_STICKER_DIR := "res://assets/ui/stickers/drawn/"

## Alle vorgesehenen Dateien mit kurzer Beschreibung (für README, Tests und die
## Handzeichnungs-Checkliste).
const SLOTS := {
	"cover": "Pappeinband des ganzen Buchs (wird gestreckt)",
	"page_left": "Papier der linken Seite",
	"page_right": "Papier der rechten Seite",
	"tape_1": "Klebeband-Streifen 1 (Überschriften, Foto)",
	"tape_2": "Klebeband-Streifen 2",
	"tape_3": "Klebeband-Streifen 3",
	"slot_empty": "leerer Klebeplatz (Rahmen zum Einkleben)",
	"slot_filled": "Klebeplatz mit eingeklebtem Sticker (zarter Rahmen)",
	"tab": "Register-Reiter aus Tonpapier (wird eingefärbt)",
	"stamp_complete": "Stempel „Seite voll!“",
	"note": "Notizzettel für Sticker-Infos",
	"doodle_star": "Kritzel-Stern",
	"doodle_heart": "Kritzel-Herz",
	"doodle_spiral": "Kritzel-Spirale",
	"doodle_sun": "Kritzel-Sonne",
	"doodle_flower": "Kritzel-Blume",
	"doodle_arrow": "Kritzel-Pfeil",
	"title_banner": "Schriftzug „Mein Stickerbuch“",
	"empty_new_slot": "Platz für die nächste Wochen-Trophäe",
}

static var _cache: Dictionary = {}


## Gezeichnete Grafik für `slot_name` oder null (dann zeichnet der Code).
static func custom(slot_name: String) -> Texture2D:
	return _load(DIR + slot_name + ".png")


static func has_custom(slot_name: String) -> bool:
	return custom(slot_name) != null


## Bild eines Stickers: gezeichnete Fassung, sonst das komponierte Katalogbild.
static func sticker_texture(entry: Dictionary, fallback: Texture2D) -> Texture2D:
	var sticker_id := str(entry.get("id", ""))
	if not sticker_id.is_empty():
		var drawn := _load(DRAWN_STICKER_DIR + sticker_id + ".png")
		if drawn != null:
			return drawn
	var art := str(entry.get("art", ""))
	if not art.is_empty():
		var composed := _load(art)
		if composed != null:
			return composed
	return fallback


## Lädt eine optionale Zeichnung (auch für andere Bereiche wie die Mini-Games).
static func load_optional(path: String) -> Texture2D:
	return _load(path)


static func _load(path: String) -> Texture2D:
	if _cache.has(path):
		return _cache[path] as Texture2D
	var texture: Texture2D = null
	if ResourceLoader.exists(path):
		texture = load(path) as Texture2D
	elif OS.has_feature("editor") and FileAccess.file_exists(path):
		# Frisch eingelegte Zeichnung, noch nicht importiert: direkt laden, damit
		# man sie beim Entwickeln sofort sieht. Für Exporte muss sie importiert sein.
		var image := Image.load_from_file(ProjectSettings.globalize_path(path))
		if image != null and not image.is_empty():
			image.generate_mipmaps()
			texture = ImageTexture.create_from_image(image)
	_cache[path] = texture
	return texture
