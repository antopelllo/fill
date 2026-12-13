extends SceneTree

## Prüft die Touch-Größen und Abstände in der oberen HUD-Leiste des Hauptmenüs.
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-home-hud godot --headless --path . \
##     --script res://tools/check_home_hud.gd

const MIN_ICON := 64.0
const MIN_GAP := 8.0
const MIN_BAR := 76.0


func _init() -> void:
	_run.call_deferred()


func _find_button_by_tooltip(node: Node, tooltip: String) -> Button:
	if node is Button and str((node as Button).tooltip_text) == tooltip:
		return node as Button
	for child in node.get_children():
		var found := _find_button_by_tooltip(child, tooltip)
		if found != null:
			return found
	return null


func _find_button_by_text(node: Node, text: String) -> Button:
	if node is Button and str((node as Button).text).strip_edges() == text:
		return node as Button
	for child in node.get_children():
		var found := _find_button_by_text(child, text)
		if found != null:
			return found
	return null


func _find_panel_by_tooltip(node: Node, tooltip: String) -> Control:
	if node is Control and str((node as Control).tooltip_text) == tooltip:
		return node as Control
	for child in node.get_children():
		var found := _find_panel_by_tooltip(child, tooltip)
		if found != null:
			return found
	return null


func _run() -> void:
	var save_manager := root.get_node_or_null("/root/SaveManager")
	if save_manager != null:
		save_manager.call("complete_profile_setup", "Lena", "girl", 0)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var home: Node = load("res://src/core_ui/HomeView.tscn").instantiate()
	viewport.add_child(home)
	for frame in 10:
		await process_frame
	var failures: Array[String] = []
	var bar := home.get_node_or_null("Stage/HudBar") as Control
	if bar == null:
		printerr("check_home_hud: HudBar fehlt")
		quit(1)
		return
	if bar.size.y < MIN_BAR:
		failures.append("HUD-Leiste zu niedrig: %.1f" % bar.size.y)
	var icon_buttons: Array[Button] = []
	for tooltip in ["Sticker", "Spielplatz"]:
		var button := _find_button_by_tooltip(bar, tooltip)
		if button == null:
			failures.append("Button fehlt: " + tooltip)
			continue
		icon_buttons.append(button)
		if button.custom_minimum_size.x < MIN_ICON or button.custom_minimum_size.y < MIN_ICON:
			failures.append("%s ist zu klein: %s" % [tooltip, str(button.custom_minimum_size)])
	var review := _find_button_by_text(bar, "↻")
	if review != null and (review.custom_minimum_size.x < MIN_ICON or review.custom_minimum_size.y < MIN_ICON):
		failures.append("Wiederholen-Button ist zu klein: %s" % str(review.custom_minimum_size))
	var parent_button := _find_button_by_text(bar, "Eltern")
	if parent_button == null:
		failures.append("Eltern-Button fehlt")
	else:
		if parent_button.custom_minimum_size.y < MIN_ICON:
			failures.append("Eltern-Button ist zu niedrig: %s" % str(parent_button.custom_minimum_size))
		icon_buttons.append(parent_button)
	var coin_pill := _find_panel_by_tooltip(bar, "Münzen")
	if coin_pill == null:
		failures.append("Münzen-Pille fehlt")
	elif coin_pill.size.y < MIN_ICON or coin_pill.size.x < 84.0:
		failures.append("Münzen-Pille ist zu klein: %s" % str(coin_pill.size))
	icon_buttons.sort_custom(func(a: Button, b: Button) -> bool:
		return a.global_position.x < b.global_position.x
	)
	for index in range(1, icon_buttons.size()):
		var previous := icon_buttons[index - 1]
		var current := icon_buttons[index]
		var gap := current.global_position.x - (previous.global_position.x + previous.size.x)
		if gap < MIN_GAP:
			failures.append("Abstand zwischen %s und %s zu klein: %.1f" % [
				previous.tooltip_text, current.tooltip_text, gap
			])
	var coins := root.get_node_or_null("/root/CoinManager")
	if coins == null:
		failures.append("CoinManager fehlt")
	elif coin_pill != null:
		var width_before := coin_pill.size.x
		coins.call("add_coins", 9999)
		home.call("_refresh_coins")
		for frame in 4:
			await process_frame
		if int(coins.call("get_coins")) != 9999:
			failures.append("Münzen werden nicht bei 9999 begrenzt: %d" % int(coins.call("get_coins")))
		if coin_pill.size.x <= width_before + 4.0:
			failures.append("Münzen-Pille wächst nicht mit: %.1f -> %.1f" % [width_before, coin_pill.size.x])
		coins.call("add_coins", 100)
		if int(coins.call("get_coins")) != 9999:
			failures.append("Münzen wachsen über 9999: %d" % int(coins.call("get_coins")))

	if failures.is_empty():
		print("check_home_hud: OK (64-px-Ziele, %.1f px Abstand, Münzen dynamisch bis 9999)" % MIN_GAP)
		quit(0)
		return
	for failure in failures:
		printerr("check_home_hud: " + failure)
	quit(1)
