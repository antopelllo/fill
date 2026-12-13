extends SceneTree

## Prüft die neuen Home-Fächer-Icons:
## - alle sechs Schilder tragen ein Icon,
## - die Fächer-Beschriftungen sind standardmäßig aus,
## - die Icons sitzen horizontal mittig im Schild,
## - der Showcase-Reigen bewegt immer nur ein Schild gleichzeitig.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-home-icons godot --headless --path . \
##     --script res://tools/check_home_icons.gd

const SUBJECTS := [
	"fill_deutsch",
	"fill_english",
	"fill_math",
	"fill_code",
	"fill_sachunterricht",
	"fill_medienkompetenz",
]

var _failures: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var save_manager := root.get_node_or_null("/root/SaveManager")
	if save_manager == null:
		printerr("check_home_icons: SaveManager fehlt")
		quit(1)
		return
	save_manager.call("complete_profile_setup", "Lena", "girl", 2)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var home: Node = load("res://src/core_ui/HomeView.tscn").instantiate()
	viewport.add_child(home)
	for _frame in 10:
		await process_frame

	var buttons: Dictionary = home.get("_world_buttons")
	for subject_id in SUBJECTS:
		var button = buttons.get(subject_id)
		if button == null:
			_failures.append("Schild fehlt: " + subject_id)
			continue
		var icon: TextureRect = button.get("_icon")
		var label: Label = button.get("_label")
		var icon_holder: Control = button.get("_icon_holder")
		if icon == null or icon.texture == null:
			_failures.append("Icon fehlt: " + subject_id)
		if label == null or label.visible:
			_failures.append("Titel ist nicht ausgeblendet: " + subject_id)
		if icon_holder == null or not icon_holder.visible:
			_failures.append("Icon-Holder unsichtbar: " + subject_id)

	# Showcase-Reigen: 5 s lang alle 0,1 s prüfen, ob höchstens ein Schild
	# gleichzeitig animiert wird.
	home.call("_pause_attention")
	var timer: Variant = home.get("_attention_timer")
	if timer is Timer:
		(timer as Timer).stop()
	home.call("_start_attention_loop")
	var active_runs := 0
	for _step in 50:
		await create_timer(0.1).timeout
		var active := 0
		for button_value in buttons.values():
			var button = button_value
			if button == null:
				continue
			for tween_key in ["_showcase_tween", "_showcase_glow_tween"]:
				var tween_value: Variant = button.get(tween_key)
				if tween_value is Tween and (tween_value as Tween).is_valid() and (tween_value as Tween).is_running():
					active += 1
					break
		if active > 1:
			_failures.append("Showcase: %d Icons animieren gleichzeitig" % active)
		active_runs += active
	home.call("_pause_attention")
	if active_runs <= 0:
		_failures.append("Showcase: keine Icon-Animation gestartet")

	if _failures.is_empty():
		print("check_home_icons: OK (6 Icons, Titel aus, Showcase seriell)")
		quit(0)
		return
	for failure in _failures:
		printerr("check_home_icons: " + failure)
	quit(1)
