class_name LessonTaskHandler
extends RefCounted

## Basisklasse aller Aufgaben-Handler der LessonShell. Handler erhalten die
## Shell als dynamische Referenz (kein zyklischer class_name) und bauen bzw.
## aktualisieren den Eingabebereich ihres Aufgabentyps.

var shell: Variant = null


func setup(host: Variant) -> void:
	shell = host
