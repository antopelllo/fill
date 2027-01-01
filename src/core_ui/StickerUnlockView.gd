class_name StickerUnlockView
extends Control

signal continue_requested
signal menu_requested

const NEW_SHADER := preload("res://assets/shaders/sticker_new.gdshader")
const STAR := preload("res://assets/ui/pictures/dinge/stern.png")
const GLOW := preload("res://assets/ui/home/world/glow_soft.png")
const TROPHY_ART := preload("res://assets/ui/stickers/weekly_trophy.png")
const RARITY_LABELS := {
	"common": "Gewöhnlich",
	"rare": "Selten",
	"legendary": "Legendär"
}
const RARITY_COLORS := {
	"common": {"bg": Color("#FAF4E4"), "border": Color("#E0CE9F"), "text": Color("#8B6B2E")},
	"rare": {"bg": Color("#EEF3FF"), "border": Color("#A9C0E8"), "text": Color("#3D5F9E")},
	"legendary": {"bg": Color("#F7EDFF"), "border": Color("#C7A6E8"), "text": Color("#6C4D9E")}
}

var _stickers: Array[Dictionary] = []
var _coins_total := 0
var _new_material: ShaderMaterial
var _rays_tween: Tween
var _built := false

@onready var card: PanelContainer = $Center/Card
@onready var vbox: VBoxContainer = $Center/Card/VBox
@onready var title: Label = $Center/Card/VBox/Title
@onready var subtitle: Label = $Center/Card/VBox/Subtitle
@onready var area: GridContainer = $Center/Card/VBox/StickerArea
@onready var coins_label: Label = $Center/Card/VBox/Coins
@onready var continue_button: Button = $Center/Card/VBox/Buttons/ContinueButton
@onready var menu_button: Button = $Center/Card/VBox/Buttons/MenuButton
@onready var rays: TextureRect = $Rays


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.style_title(title, 34, FillTheme.TEAL_DEEP)
	FillTheme.style_label(subtitle, 17, FillTheme.MUTED, false)
	FillTheme.style_title(coins_label, 19, FillTheme.LEMON_DARK)
	FillTheme.apply_button_skin(continue_button, FillTheme.LEMON, FillTheme.TEAL_DEEP, 24)
	FillTheme.style_button_text(continue_button, 20, FillTheme.TEAL_DEEP)
	FillTheme.apply_button_skin(menu_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 24)
	FillTheme.style_button_text(menu_button, 19, FillTheme.TEAL_DEEP)
	continue_button.pressed.connect(_on_continue_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	_new_material = ShaderMaterial.new()
	_new_material.shader = NEW_SHADER
	resized.connect(_update_pivots)
	if not _stickers.is_empty():
		_build()
	_start_rays()


func setup(stickers: Array[Dictionary], coins_total: int) -> void:
	_stickers.clear()
	for sticker in stickers:
		_stickers.append(sticker.duplicate(true))
	_coins_total = coins_total
	if is_node_ready():
		_build()


func _build() -> void:
	if _built:
		for child in area.get_children():
			area.remove_child(child)
			child.queue_free()
	_built = true
	var count := _stickers.size()
	if count <= 0:
		return
	var small := get_viewport_rect().size.y < 620.0
	FillTheme.style_title(title, 28 if small else 34, FillTheme.TEAL_DEEP)
	FillTheme.style_label(subtitle, 14 if small else 17, FillTheme.MUTED, false)
	FillTheme.style_title(coins_label, 16 if small else 19, FillTheme.LEMON_DARK)
	FillTheme.style_button_text(continue_button, 18 if small else 20, FillTheme.TEAL_DEEP)
	FillTheme.style_button_text(menu_button, 17 if small else 19, FillTheme.TEAL_DEEP)
	continue_button.custom_minimum_size = Vector2(200, 48) if small else Vector2(230, 56)
	menu_button.custom_minimum_size = Vector2(200, 48) if small else Vector2(230, 56)
	vbox.add_theme_constant_override("separation", 6 if small else 10)
	title.text = "Sticker freigeschaltet!" if count == 1 else "%d Sticker freigeschaltet!" % count
	subtitle.text = "Klebe ihn gleich in dein Stickerbuch!" if count == 1 else "Du hast %d neue Sticker gesammelt. Klebe sie in dein Stickerbuch!" % count
	area.columns = mini(4, count)
	var large := count == 1
	var compact := count >= 4
	var art_size := (170 if small else 240) if large else (115 if compact else 145)
	var card_width := (250 if small else 310) if large else (160 if compact else 185)
	var card_height := (260 if small else 340) if large else ((195 if small else 205) if compact else (205 if small else 235))
	for sticker in _stickers:
		area.add_child(_sticker_card(sticker, art_size, card_width, card_height, large))
	var show_coins := SaveManager.is_minigames_enabled()
	coins_label.text = "Sticker-Belohnung: +%d Münzen" % _coins_total if _coins_total > 0 else ""
	coins_label.visible = _coins_total > 0 and show_coins
	_update_pivots()
	_animate_reveal.call_deferred()
	SFXManager.play_success()
	if _coins_total > 0 and show_coins:
		SFXManager.play_coin()


func _sticker_card(sticker: Dictionary, art_size: int, card_width: int, card_height: int, large: bool) -> PanelContainer:
	var rarity := str(sticker.get("rarity", "common"))
	var colors: Dictionary = RARITY_COLORS.get(rarity, RARITY_COLORS["common"])
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(card_width, card_height)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := FillTheme.rounded_style(colors["bg"] as Color, 24, 10, 10)
	style.border_color = colors["border"] as Color
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	panel.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)
	var art_host := Control.new()
	art_host.custom_minimum_size = Vector2(art_size + 18, art_size + 18)
	art_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(art_host)
	var glow := TextureRect.new()
	glow.texture = GLOW
	glow.position = Vector2(0, 0)
	glow.size = Vector2(art_size + 18, art_size + 18)
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	glow.modulate = Color(1, 0.93, 0.58, 0.42)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_host.add_child(glow)
	var art := TextureRect.new()
	art.position = Vector2(9, 9)
	art.size = Vector2(art_size, art_size)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.texture = _art_texture(sticker)
	art.material = _new_material
	art_host.add_child(art)
	var label := Label.new()
	label.text = str(sticker.get("title", "Sticker"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.max_lines_visible = 2
	label.custom_minimum_size = Vector2(card_width - 16, 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(label, 22 if large else 15, FillTheme.TEAL_DEEP)
	box.add_child(label)
	var rarity_label := Label.new()
	rarity_label.text = str(RARITY_LABELS.get(rarity, "Gewöhnlich"))
	rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rarity_label.add_theme_font_override("font", FillTheme.bold_font())
	rarity_label.add_theme_font_size_override("font_size", 12)
	rarity_label.add_theme_color_override("font_color", colors["text"] as Color)
	box.add_child(rarity_label)
	var coin_label := Label.new()
	var coins := int(sticker.get("coins", 0))
	coin_label.text = "+%d Münzen" % coins if coins > 0 else ""
	coin_label.visible = coins > 0 and SaveManager.is_minigames_enabled()
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin_label.add_theme_font_override("font", FillTheme.bold_font())
	coin_label.add_theme_font_size_override("font_size", 12)
	coin_label.add_theme_color_override("font_color", FillTheme.LEMON_DARK)
	box.add_child(coin_label)
	return panel


func _art_texture(sticker: Dictionary) -> Texture2D:
	var art := str(sticker.get("art", ""))
	if not art.is_empty() and ResourceLoader.exists(art):
		return load(art) as Texture2D
	if str(sticker.get("kind", "")) == "quest":
		var sticker_id := str(sticker.get("id", ""))
		if sticker_id.begins_with("quest_"):
			var path := RewardManager.weekly_trophy_art(sticker_id.trim_prefix("quest_").to_int())
			if ResourceLoader.exists(path):
				return load(path) as Texture2D
		return TROPHY_ART
	var subject_id := str(sticker.get("subject", ""))
	var icon := FillTheme.subject_icon(subject_id)
	return icon if icon != null else TROPHY_ART


func _start_rays() -> void:
	rays.pivot_offset = rays.size * 0.5
	if SaveManager.is_reduced_motion():
		return
	_rays_tween = create_tween().set_loops()
	_rays_tween.tween_property(rays, "rotation", TAU, 36.0).from(0.0)
	rays.modulate.a = 0.9


func _animate_reveal() -> void:
	card.pivot_offset = card.size * 0.5
	card.modulate.a = 0.0
	card.scale = Vector2(0.88, 0.88)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(card, "modulate:a", 1.0, 0.32)
	tween.tween_property(card, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if SaveManager.is_reduced_motion():
		card.modulate.a = 1.0
		card.scale = Vector2.ONE
	else:
		_spawn_confetti()


func _spawn_confetti() -> void:
	var confetti := CPUParticles2D.new()
	confetti.texture = STAR
	confetti.amount = 26
	confetti.lifetime = 2.1
	confetti.one_shot = true
	confetti.explosiveness = 0.9
	confetti.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	confetti.emission_rect_extents = Vector2(240, 26)
	confetti.position = Vector2(size.x * 0.5, 90.0)
	confetti.direction = Vector2(0, 1)
	confetti.spread = 75.0
	confetti.initial_velocity_min = 80.0
	confetti.initial_velocity_max = 360.0
	confetti.gravity = Vector2(0, 220)
	confetti.scale_amount_min = 0.1
	confetti.scale_amount_max = 0.26
	confetti.angular_velocity_min = -180.0
	confetti.angular_velocity_max = 180.0
	confetti.color = Color(1.0, 0.82, 0.25, 1.0)
	confetti.z_index = 3
	add_child(confetti)
	confetti.emitting = true
	confetti.finished.connect(confetti.queue_free)


func _update_pivots() -> void:
	if card != null:
		card.pivot_offset = card.size * 0.5
	if rays != null:
		rays.pivot_offset = rays.size * 0.5


func _on_continue_pressed() -> void:
	SFXManager.play_click()
	continue_requested.emit()


func _on_menu_pressed() -> void:
	SFXManager.play_click()
	menu_requested.emit()
