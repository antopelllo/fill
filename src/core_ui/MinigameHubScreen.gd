extends Control

## Eigenständige Mini-Spiele-Auswahl. Wird von den Spielen als
## "Zurück"-Ziel verwendet, damit der Weg nicht immer über das
## Hauptmenü führt.

@onready var hub: MinigameHub = $MinigameHub


func _ready() -> void:
	hub.back_requested.connect(_on_back_requested)
	hub.game_selected.connect(_on_game_selected)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_back_requested()


func _on_back_requested() -> void:
	TTSManager.stop()
	SceneTransition.change_scene("res://main.tscn")


func _on_game_selected(game_id: String, scene_path: String) -> void:
	TTSManager.stop()
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return
	# Die Wimmelwelt hat ihre eigene Pan/Zoom-Ansicht und läuft deshalb
	# bewusst nicht im MinigameCabinet (SubViewport der anderen Spiele).
	if game_id == "wimmelwelt":
		SceneTransition.change_scene(scene_path)
		return
	MinigameCabinet.pending_game_path = scene_path
	SceneTransition.change_scene("res://src/core_ui/MinigameCabinet.tscn")
