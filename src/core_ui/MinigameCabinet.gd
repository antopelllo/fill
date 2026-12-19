class_name MinigameCabinet
extends Control

## Wraps a mini-game in a 1280x720 SubViewport and presents it as a retro TV
## on desktop/large screens. Mobile/narrow layouts get the full screen.

static var pending_game_path := ""

const GAME_SIZE := Vector2i(1280, 720)
const HUB_SCENE := "res://src/core_ui/MinigameHubScreen.tscn"

var _screen: SubViewport
var _container: SubViewportContainer
var _overlay: MinigameCabinetOverlay
var _fallback: Control
var _screen_rect := Rect2()
var _tv_mode := false
var _game: Node
var _outer_style: StyleBoxFlat
var _inner_style: StyleBoxFlat


func _ready() -> void:
	# Die Spiele pausieren den gesamten SceneTree. Das Cabinet muss trotzdem
	# weiterlaufen, damit der SubViewportContainer Klicks an das Pause-Overlay
	# (PROCESS_MODE_ALWAYS) weiterleitet – sonst sind „Weiter“ und „Zum Menü“
	# im pausierten Spiel nicht mehr bedienbar.
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_outer_style = FillTheme.rounded_style(Color("#5B3A28"), 30, 0, 0)
	_outer_style.border_color = Color("#2B1B14")
	_outer_style.border_width_left = 4
	_outer_style.border_width_right = 4
	_outer_style.border_width_top = 4
	_outer_style.border_width_bottom = 4
	_inner_style = FillTheme.rounded_style(Color("#251B21"), 20, 0, 0)
	_inner_style.border_color = Color("#0E0A0D")
	_inner_style.border_width_left = 3
	_inner_style.border_width_right = 3
	_inner_style.border_width_top = 3
	_inner_style.border_width_bottom = 3
	_build()
	_open_game()
	resized.connect(_layout)
	_layout()


func _build() -> void:
	_screen = SubViewport.new()
	_screen.name = "GameViewport"
	_screen.size = GAME_SIZE
	_screen.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_screen.transparent_bg = false
	_screen.disable_3d = true
	_screen.handle_input_locally = true
	_screen.gui_disable_input = false
	_container = SubViewportContainer.new()
	_container.name = "Screen"
	_container.stretch = false
	_container.mouse_filter = Control.MOUSE_FILTER_STOP
	_container.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_container.add_child(_screen)
	_container.size = Vector2(GAME_SIZE)
	add_child(_container)
	_overlay = MinigameCabinetOverlay.new()
	_overlay.name = "Glass"
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_overlay)
	_fallback = _build_fallback()
	_fallback.visible = false
	add_child(_fallback)


func _build_fallback() -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var label := Label.new()
	label.text = "Kein Mini-Game ausgewählt."
	FillTheme.style_title(label, 24, FillTheme.TEAL_DEEP)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	var button := Button.new()
	button.text = "Zurück zur Auswahl"
	button.custom_minimum_size = Vector2(260, 54)
	FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
	FillTheme.style_button_text(button, 18, FillTheme.WHITE)
	button.pressed.connect(func() -> void: SceneTransition.change_scene(HUB_SCENE))
	box.add_child(button)
	return root


func _open_game() -> void:
	var path := pending_game_path
	pending_game_path = ""
	if path.is_empty() or not ResourceLoader.exists(path):
		_show_fallback()
		return
	var packed := load(path) as PackedScene
	if packed == null:
		_show_fallback()
		return
	_game = packed.instantiate()
	if _game == null:
		_show_fallback()
		return
	# Das Cabinet selbst läuft mit PROCESS_MODE_ALWAYS, damit Klicks im
	# pausierten Zustand weitergeleitet werden. Das Spiel darin muss aber
	# ausdrücklich PAUSABLE bleiben, sonst läuft es trotz Pause weiter
	# (nur das Pause-Overlay im Spiel ist ALWAYS).
	_game.process_mode = Node.PROCESS_MODE_PAUSABLE
	_screen.add_child(_game)
	_container.visible = true


func _show_fallback() -> void:
	_container.visible = false
	_fallback.visible = true
	_tv_mode = false
	_screen_rect = Rect2()
	_overlay.visible = false
	queue_redraw()


func _layout() -> void:
	if _screen == null or _container == null:
		return
	var viewport_size := get_viewport_rect().size
	if viewport_size.x < 64.0 or viewport_size.y < 64.0:
		return
	_tv_mode = _use_tv_mode(viewport_size) and not _fallback.visible
	var screen_size: Vector2
	if _tv_mode:
		var max_width := viewport_size.x * 0.72
		var max_height := viewport_size.y * 0.68
		var width := minf(max_width, max_height * 16.0 / 9.0)
		screen_size = Vector2(width, width * 9.0 / 16.0)
		var origin := (viewport_size - screen_size) * 0.5
		origin.y -= viewport_size.y * 0.015
		_screen_rect = Rect2(origin, screen_size)
	else:
		var width := viewport_size.x
		var height := width * 9.0 / 16.0
		if height > viewport_size.y:
			height = viewport_size.y
			width = height * 16.0 / 9.0
		_screen_rect = Rect2((viewport_size - Vector2(width, height)) * 0.5, Vector2(width, height))
	var scale_value := _screen_rect.size.x / float(GAME_SIZE.x)
	_container.position = _screen_rect.position
	_container.size = Vector2(GAME_SIZE)
	_container.pivot_offset = Vector2.ZERO
	_container.scale = Vector2(scale_value, scale_value)
	_overlay.screen_rect = _screen_rect
	_overlay.visible = _tv_mode and _fallback.visible == false
	_overlay.queue_redraw()
	queue_redraw()


func _use_tv_mode(viewport_size: Vector2) -> bool:
	if OS.has_feature("mobile"):
		return false
	return viewport_size.x >= 1000.0 and viewport_size.x / viewport_size.y >= 1.45


func _draw() -> void:
	var viewport_size := size
	if viewport_size.x < 32.0:
		return
	# Letterbox / room wall
	draw_rect(Rect2(Vector2.ZERO, viewport_size), Color("#173C3E"))
	if not _tv_mode:
		return
	# Warm living-room wall
	var wall_bottom := viewport_size.y * 0.78
	draw_rect(Rect2(0, 0, viewport_size.x, wall_bottom), Color("#E7D2B3"))
	draw_rect(Rect2(0, wall_bottom, viewport_size.x, viewport_size.y - wall_bottom), Color("#B58158"))
	draw_rect(Rect2(0, wall_bottom - 10, viewport_size.x, 10), Color("#8E5D3F"))
	# wallpaper stripes and soft framed pictures
	for x in range(0, int(viewport_size.x), 84):
		draw_rect(Rect2(float(x), 0, 30, wall_bottom - 10), Color(1, 1, 1, 0.045))
	_draw_picture(Rect2(viewport_size.x * 0.08, viewport_size.y * 0.18, 92, 116), Color("#F8E5B8"))
	_draw_picture(Rect2(viewport_size.x * 0.83, viewport_size.y * 0.16, 104, 82), Color("#CFE8DD"))
	# a small plant
	_draw_plant(Vector2(viewport_size.x * 0.10, wall_bottom - 6))
	_draw_plant(Vector2(viewport_size.x * 0.91, wall_bottom - 6))
	# TV body
	var outer := _screen_rect.grow(48.0)
	draw_style_box(_outer_style, outer)
	var bezel := _screen_rect.grow(12.0)
	draw_style_box(_inner_style, bezel)
	# warm rim light on the wooden body
	draw_line(Vector2(outer.position.x + 18, outer.position.y + 8), Vector2(outer.end.x - 18, outer.position.y + 8), Color(1, 0.9, 0.68, 0.22), 2.0, true)
	# stand
	var stand_top := outer.end.y - 4.0
	var stand_bottom := minf(stand_top + 34.0, viewport_size.y - 10.0)
	var stand_half := minf(outer.size.x * 0.18, 120.0)
	var stand := PackedVector2Array([
		Vector2(_screen_rect.get_center().x - stand_half, stand_top),
		Vector2(_screen_rect.get_center().x + stand_half, stand_top),
		Vector2(_screen_rect.get_center().x + stand_half * 0.72, stand_bottom),
		Vector2(_screen_rect.get_center().x - stand_half * 0.72, stand_bottom),
	])
	draw_colored_polygon(stand, Color("#2B1B14"))
	draw_rect(Rect2(Vector2(_screen_rect.get_center().x - stand_half * 0.82, stand_bottom), Vector2(stand_half * 1.64, 5)), Color("#1B110D"))
	# speaker grille and knobs in the lower body margin
	var grille_x := outer.position.x + 28.0
	var grille_y := outer.end.y - 32.0
	for index in 4:
		draw_line(Vector2(grille_x, grille_y - float(index) * 4.0), Vector2(grille_x + 54, grille_y - float(index) * 4.0), Color(0.08, 0.05, 0.04, 0.55), 2.0, true)
	for index in 2:
		draw_circle(Vector2(outer.end.x - 30.0, outer.end.y - 28.0 - float(index) * 22.0), 7.0, Color("#D6A84A"))
		draw_circle(Vector2(outer.end.x - 30.0, outer.end.y - 28.0 - float(index) * 22.0), 4.0, Color("#6E4A20"))
	# little leaf badge
	draw_circle(Vector2(outer.position.x + 34, outer.position.y + 30), 8.0, Color("#7BAE55"))
	draw_line(Vector2(outer.position.x + 34, outer.position.y + 22), Vector2(outer.position.x + 40, outer.position.y + 38), Color("#3E6B37"), 2.0, true)


func _draw_picture(rect: Rect2, inner_color: Color) -> void:
	draw_rect(rect.grow(5), Color("#7D4F35"))
	draw_rect(rect, Color("#F7EAD4"))
	draw_rect(rect.grow(-7), inner_color)
	draw_circle(rect.get_center() + Vector2(-12, 10), 12.0, Color("#E8B84C"))
	draw_circle(rect.get_center() + Vector2(15, 2), 9.0, Color("#8DBB6A"))
	draw_line(rect.position + Vector2(10, rect.size.y - 12), rect.position + Vector2(rect.size.x - 10, rect.size.y - 12), Color("#5B8C4A"), 2.0, true)


func _draw_plant(origin: Vector2) -> void:
	var pot := Rect2(origin.x - 22, origin.y - 44, 44, 44)
	draw_rect(pot, Color("#B46B45"))
	draw_rect(Rect2(pot.position, Vector2(44, 7)), Color("#D58B5C"))
	for index in 6:
		var angle := -PI * 0.5 + (float(index) - 2.5) * 0.42
		var tip := origin + Vector2(cos(angle) * 48.0, sin(angle) * 66.0 - 42.0)
		draw_line(origin + Vector2(0, -42), tip, Color("#4E8A4A"), 3.0, true)
		draw_circle(tip, 8.0, Color("#6FAE5D"))
		draw_circle(tip + Vector2(-3, -3), 3.0, Color("#9DD17F"))
