class_name MinigameArt
extends RefCounted

## Austauschbare Zeichnungen für die Mini-Games (Fill Flight, Lemon Jump,
## Fill Catcher). Himmel und Boden zeichnet zunächst der Code. Liegt unter
## `assets/ui/minigames/sprites/` eine gleichnamige PNG, wird stattdessen die
## Zeichnung verwendet. Größen und Hinweise: `assets/ui/minigames/sprites/README.md`.

const DIR := "res://assets/ui/minigames/sprites/"

const SLOTS := {
	"flight_ground": "Boden von Fill Flight, endlos wiederholbarer Streifen",
	"sky_sun": "Sonne am Karo-Himmel",
	"sky_moon": "Mond am Karo-Himmel",
	"sky_star": "Stern am Nachthimmel",
	"catcher_counter": "Theke von Fill Catcher, wiederholbarer Streifen",
}


static func custom(slot_name: String) -> Texture2D:
	return StickerbookArt.load_optional(DIR + slot_name + ".png")
