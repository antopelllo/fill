class_name MinigameCabinet
extends Control

## Rahmen für die Mini-Games (Fill Flight, Lemon Jump, Fill Catcher).
##
## Jedes Spiel läuft in einem eigenen SubViewport. Dessen Größe passt sich
## dem Bildschirmformat an: Die Kern-Spielfläche ist immer mindestens
## 1280 × 720 (16:9). Breitere Bildschirme (bis 21:9) bekommen mehr Breite,
## höhere (bis 4:3) mehr Höhe. Die Spiele füllen den Zusatzplatz mit ihrem
## Karopapier-Himmel; die Spielmechanik bleibt in der Kernfläche gleich.
## Nur extremere Formate bekommen schmale Ränder in Tischfarbe.

static var pending_game_path := ""

const GAME_SIZE := Vector2i(1280, 720)
const MIN_ASPECT := 4.0 / 3.0
const MAX_ASPECT := 21.0 / 9.0
const HUB_SCENE := "res://src/core_ui/MinigameHubScreen.tscn"
const DESK_COLOR := Color("#3A2E27")

var _screen: SubViewport
var _container: SubViewportContainer
var _fallback: Control
var _screen_rect := Rect2()
var _game: Node


func _ready() -> void:
	# Die Spiele pausieren den gesamten SceneTree. Das Cabinet muss trotzdem
	# weiterlaufen, damit der SubViewportContainer Klicks an das Pause-Overlay
	# (PROCESS_MODE_ALWAYS) weiterleitet – sonst sind „Weiter“ und „Zum Menü“
	# im pausierten Spiel nicht mehr bedienbar.
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	# Erst die Größe festlegen, dann das Spiel laden: Die Spiele lesen ihre
	# Bildschirmgröße in _ready().
	_layout()
	_open_game()
	resized.connect(_layout)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and not is_instance_valid(_game):
		SceneTransition.change_scene(HUB_SCENE)


## Größe des Spiel-Viewports für ein Bildschirmformat (in Spieleinheiten).
static func game_size_for(viewport_size: Vector2) -> Vector2i:
	if viewport_size.x < 1.0 or viewport_size.y < 1.0:
		return GAME_SIZE
	var aspect := clampf(viewport_size.x / viewport_size.y, MIN_ASPECT, MAX_ASPECT)
	var base_aspect := float(GAME_SIZE.x) / float(GAME_SIZE.y)
	if aspect >= base_aspect:
		return Vector2i(int(round(float(GAME_SIZE.y) * aspect)), GAME_SIZE.y)
	return Vector2i(GAME_SIZE.x, int(round(float(GAME_SIZE.x) / aspect)))


func game_size() -> Vector2i:
	return _screen.size if _screen != null else GAME_SIZE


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
	_screen_rect = Rect2()
	queue_redraw()


func _layout() -> void:
	if _screen == null or _container == null:
		return
	var viewport_size := get_viewport_rect().size
	if viewport_size.x < 64.0 or viewport_size.y < 64.0:
		return
	var wanted := game_size_for(viewport_size)
	if _screen.size != wanted:
		_screen.size = wanted
	var game := Vector2(wanted)
	var scale_value := minf(viewport_size.x / game.x, viewport_size.y / game.y)
	var shown := game * scale_value
	_screen_rect = Rect2((viewport_size - shown) * 0.5, shown)
	_container.position = _screen_rect.position
	_container.size = game
	_container.pivot_offset = Vector2.ZERO
	_container.scale = Vector2(scale_value, scale_value)
	queue_redraw()


func _draw() -> void:
	if size.x < 32.0:
		return
	# Nur bei sehr breiten oder hohen Bildschirmen sichtbar.
	draw_rect(Rect2(Vector2.ZERO, size), DESK_COLOR)
