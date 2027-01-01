class_name MinigameHub
extends Control

signal back_requested
signal game_selected(game_id: String, scene_path: String)

const GAMES := [
	{
		"id": "fill_flight",
		"title": "Fill Flight",
		"tagline": "Fliege durch die grünen Röhren.",
		"icon_mode": "flight",
		"thumbnail": "res://assets/ui/minigames/covers/fill_flight.png",
		"tape": Color("#6FC3DF"),
		"scene": "res://src/minigames/fill_flight/FillFlight.tscn"
	},
	{
		"id": "lemon_jump",
		"title": "Lemon Jump",
		"tagline": "Hüpfe immer höher von Plattform zu Plattform.",
		"icon_mode": "jump",
		"thumbnail": "res://assets/ui/minigames/covers/lemon_jump.png",
		"tape": Color("#7CC08A"),
		"scene": "res://src/minigames/lemon_jump/LemonJump.tscn"
	},
	{
		"id": "fill_catcher",
		"title": "Fill Catcher",
		"tagline": "Fange Sterne, Zitronen und die Zeituhr. Weiche den Bomben aus.",
		"icon_mode": "catch",
		"thumbnail": "res://assets/ui/minigames/covers/fill_catcher.png",
		"tape": Color("#F28B6B"),
		"scene": "res://src/minigames/fill_catcher/FillCatcher.tscn"
	},
	{
		"id": "wimmelwelt",
		"title": "Fills Wimmelwelt",
		"tagline": "Suche Dinge, höre Fakten und sammle Sterne.",
		"icon_mode": "search",
		"thumbnail": "res://assets/wimmel/thumbs/zitronengarten.webp",
		"tape": Color("#B39DDB"),
		"scene": "res://src/minigames/wimmel/WimmelWorld.tscn",
		"free": true,
		"stat_text": "Suchen & entdecken"
	}
]
## Hub im Heft-Look: Karopapier (`HubDecor`), Spielkarten als Zettel mit
## Klebeband (`GameCard`), das Spiel-Foto als eingeklebtes Polaroid.
const TITLE_TAPE := Color("#F6C945")
const SPEAK_TEXT := ("Wähle ein Spiel. Die drei Mini-Spiele kosten eine Münze. " +
	"Fills Wimmelwelt ist kostenlos. " +
	"Fill Flight: Fliege durch die Röhren. " +
	"Lemon Jump: Hüpfe immer höher. " +
	"Fill Catcher: Fange Sterne und Zitronen, die Zeituhr gibt Extrazeit. Weiche den Bomben aus. " +
	"Wimmelwelt: Suche Dinge und höre Fakten.")

var _play_buttons: Dictionary = {}
var _highscore_labels: Dictionary = {}

@onready var back_button: Button = $RootMargin/VBox/Header/BackButton
@onready var header: HBoxContainer = $RootMargin/VBox/Header
@onready var title_label: Label = $RootMargin/VBox/Header/TitleBox/TitleLabel
@onready var subtitle_label: Label = $RootMargin/VBox/Header/TitleBox/SubtitleLabel
@onready var coin_pill: PanelContainer = $RootMargin/VBox/Header/CoinPill
@onready var coin_label: Label = $RootMargin/VBox/Header/CoinPill/CoinRow/CoinLabel
@onready var lock_banner: PanelContainer = $RootMargin/VBox/LockBanner
@onready var lock_label: Label = $RootMargin/VBox/LockBanner/LockLabel
@onready var games_row: HBoxContainer = $RootMargin/VBox/GamesCenter/GamesRow
@onready var footer_label: Label = $RootMargin/VBox/FooterLabel


func _ready() -> void:
	theme = FillTheme.get_theme()
	_build_backdrop()
	FillTheme.style_title(title_label, 32, GameCard.INK)
	GameCard.put_on_tape(title_label, TITLE_TAPE, 4)
	# Titel links über dem Untertitel statt mittig.
	var title_holder := title_label.get_parent().get_parent() as Control
	if title_holder != null:
		title_holder.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	FillTheme.style_label(subtitle_label, 16, GameCard.PRINT, false)
	FillTheme.style_label(lock_label, 19, GameCard.INK, true)
	FillTheme.style_label(footer_label, 16, GameCard.INK, true)
	GameCard.paper_button(back_button, GameCard.BUTTON_PAPER, 20)
	GameKit.add_home_icon(back_button)
	lock_banner.add_theme_stylebox_override("panel", GameCard.note_style())
	var pill := FillTheme.rounded_style(GameCard.BUTTON_PAPER, 18, 12, 4)
	pill.border_color = Color(GameCard.PRINT, 0.6)
	pill.set_border_width_all(2)
	pill.shadow_color = Color(0.2, 0.13, 0.05, 0.2)
	pill.shadow_size = 3
	pill.shadow_offset = Vector2(1, 3)
	coin_pill.add_theme_stylebox_override("panel", pill)
	FillTheme.style_label(coin_label, 20, GameCard.INK, true)
	back_button.pressed.connect(_on_back_pressed)
	_add_speaker()
	CoinManager.coins_changed.connect(_on_coins_changed)
	_build_cards()
	_refresh()


func _build_backdrop() -> void:
	var decor := HubDecor.new()
	decor.name = "HubDecor"
	add_child(decor)
	decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	move_child(decor, 2)


func _add_speaker() -> void:
	var speaker := GameKit.make_speaker(SPEAK_TEXT)
	speaker.name = "SpeakButton"
	speaker.custom_minimum_size = Vector2(146, 44)
	header.add_child(speaker)
	var spacer := header.get_node_or_null("Spacer")
	if spacer != null:
		header.move_child(speaker, spacer.get_index())


func _build_cards() -> void:
	for child in games_row.get_children():
		games_row.remove_child(child)
		child.queue_free()
	_play_buttons.clear()
	_highscore_labels.clear()
	var index := 0
	for game in GAMES:
		index += 1
		var card := PanelContainer.new()
		card.name = "Card_%s" % str(game.get("id", ""))
		card.custom_minimum_size = Vector2(278, 430)
		# Ohne Eck-Klebeband: Das Foto auf der Karte ist schon festgeklebt.
		GameCard.dress_card(card, game.get("tape", TITLE_TAPE) as Color, index * 3, false)
		games_row.add_child(card)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 8)
		card.add_child(box)
		box.add_child(_build_banner(game, index))
		var title := Label.new()
		title.text = str(game.get("title", "Mini-Game"))
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_title(title, 22, GameCard.INK)
		box.add_child(title)
		var tagline := Label.new()
		tagline.text = str(game.get("tagline", ""))
		tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(tagline, 14, GameCard.PRINT, false)
		box.add_child(tagline)
		var highscore := Label.new()
		highscore.text = str(game.get("stat_text", "Bestwert: 0"))
		highscore.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_title(highscore, 17, GameCard.INK)
		box.add_child(highscore)
		var cost := Label.new()
		var is_free := bool(game.get("free", false))
		cost.text = "kostenlos" if is_free else "eine Münze pro Versuch"
		cost.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(cost, 13, GameCard.PRINT, false)
		box.add_child(cost)
		var spacer := Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		box.add_child(spacer)
		var play_button := Button.new()
		play_button.text = "Öffnen"
		play_button.custom_minimum_size = Vector2(0, 58)
		play_button.focus_mode = Control.FOCUS_ALL
		play_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		play_button.pressed.connect(_on_play_pressed.bind(game))
		box.add_child(play_button)
		var game_id := str(game.get("id", ""))
		_play_buttons[game_id] = play_button
		_highscore_labels[game_id] = highscore


## Spiel-Foto als Polaroid; ohne Bild das gezeichnete Spiel-Symbol.
func _build_banner(game: Dictionary, seed_value: int) -> Control:
	var thumbnail := str(game.get("thumbnail", ""))
	if not thumbnail.is_empty() and ResourceLoader.exists(thumbnail):
		var photo := HubDecor.Photo.new()
		photo.name = "Photo"
		photo.texture = load(thumbnail) as Texture2D
		photo.tape_color = game.get("tape", TITLE_TAPE) as Color
		photo.seed_value = seed_value
		photo.custom_minimum_size = Vector2(218, 140)
		photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		return photo
	var icon := GameIcon.new()
	icon.mode = str(game.get("icon_mode", "flight"))
	icon.custom_minimum_size = Vector2(110, 110)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return icon


func _refresh() -> void:
	var enabled := SaveManager.is_minigames_enabled()
	var coins := CoinManager.get_coins()
	coin_label.text = str(coins)
	coin_pill.visible = enabled
	subtitle_label.visible = enabled
	lock_banner.visible = not enabled
	footer_label.visible = enabled and coins < 1
	if not enabled:
		footer_label.text = ""
	elif coins < 1:
		footer_label.text = "Mini-Spiele brauchen eine Münze. Fills Wimmelwelt ist kostenlos."
	else:
		footer_label.text = ""
	for game in GAMES:
		var game_id := str(game.get("id", ""))
		var is_free := bool(game.get("free", false))
		var highscore := _highscore_labels.get(game_id) as Label
		if highscore != null:
			highscore.text = str(game.get("stat_text", "Bestwert: %d" % SaveManager.get_highscore(game_id)))
		var button := _play_buttons.get(game_id) as Button
		if button == null:
			continue
		button.disabled = not enabled or (not is_free and coins < 1)
		if not enabled:
			button.text = "Von Eltern gesperrt"
		elif not is_free and coins < 1:
			button.text = "Keine Münze"
		else:
			button.text = "Öffnen"
		GameCard.paper_button(button, GameCard.BUTTON_OFF if button.disabled else GameCard.BUTTON_YELLOW, 21)


func _on_play_pressed(game: Dictionary) -> void:
	if not SaveManager.is_minigames_enabled():
		SFXManager.play_error()
		_refresh()
		return
	if not bool(game.get("free", false)) and not CoinManager.can_afford(1):
		SFXManager.play_error()
		_refresh()
		return
	var scene_path := str(game.get("scene", ""))
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		SFXManager.play_error()
		return
	SFXManager.play_pop()
	game_selected.emit(str(game.get("id", "")), scene_path)


func _on_back_pressed() -> void:
	SFXManager.play_click()
	back_requested.emit()


func _on_coins_changed(_coins: int) -> void:
	_refresh()
