extends Control

const PROFILE_SCENE := preload("res://src/core_ui/ProfileSetup.tscn")
const GRADE_SELECTOR_SCENE := preload("res://src/core_ui/GradeSelector.tscn")
const COMING_SOON_SCENE := preload("res://src/core_ui/ComingSoonView.tscn")
const PIN_DIALOG_SCENE := preload("res://src/parent_zone/PinDialog.tscn")
const PIN_SETUP_SCENE := preload("res://src/parent_zone/PinSetup.tscn")
const ADULT_MATH_SCENE := preload("res://src/parent_zone/AdultMathReset.tscn")
const PARENT_DASHBOARD_SCENE := preload("res://src/parent_zone/ParentDashboard.tscn")
const MINIGAME_HUB_SCENE := preload("res://src/core_ui/MinigameHub.tscn")
const REVIEW_SCENE := preload("res://src/core_ui/ReviewRunner.tscn")
const STICKER_SCENE := preload("res://src/core_ui/StickerAlbum.tscn")
const MY_LESSONS_SCENE := preload("res://src/core_ui/MyLessonsView.tscn")

const GLOW_TEXTURE := preload("res://assets/ui/home/world/glow_soft.png")
const ICON_LEMON := preload("res://assets/ui/icon_lemon.png")
const ICON_DAILY_LEMON := preload("res://assets/ui/icon_zitrone_gezeichnet.png")
const DAILY_LEMON_SIZE := 40.0
const DAILY_LEMON_GAP := 4.0

const ATTENTION_ORDER := [
	"fill_deutsch",
	"fill_code",
	"fill_english",
	"fill_medienkompetenz",
	"fill_sachunterricht",
	"fill_math",
]

const ICON_DEUTSCH := preload("res://assets/ui/home/icons/animated/deutsch.png")
const ICON_ENGLISCH := preload("res://assets/ui/home/icons/animated/englisch.png")
const ICON_MATHE := preload("res://assets/ui/home/icons/animated/mathe.png")
const ICON_CODE := preload("res://assets/ui/home/icons/animated/code_small.png")
const ICON_SACH := preload("res://assets/ui/home/icons/animated/sach.png")
const ICON_MEDIEN := preload("res://assets/ui/home/icons/animated/medien.png")

const SUBJECT_ICONS := {
	"fill_deutsch": ICON_DEUTSCH,
	"fill_english": ICON_ENGLISCH,
	"fill_math": ICON_MATHE,
	"fill_code": ICON_CODE,
	"fill_sachunterricht": ICON_SACH,
	"fill_medienkompetenz": ICON_MEDIEN,
}

const WIMMEL_SCENE := "res://src/minigames/wimmel/WimmelWorld.tscn"
const HUD_MAX_WIDTH := 1500.0
const DECOR_KINDS := ["boat", "lighthouse", "stand", "house", "lemons"]
## Karteikarten (HomeCard) hinter den Fach-Knöpfen.
const CARD_NAMES := {
	"fill_deutsch": "CardArt_Deutsch",
	"fill_math": "CardArt_Mathe",
	"fill_english": "CardArt_Englisch",
	"fill_sachunterricht": "CardArt_Sachunterricht",
	"fill_medienkompetenz": "CardArt_Medien",
	"fill_code": "CardArt_Code",
}

# Das Hauptmenü ist eine Heft-Doppelseite („Mein Heft“): links die
# Gartenzeichnung als eingeklebtes Foto mit Fill und der Wimmelwelt-Haftnotiz,
# rechts „Weiter lernen“ und die Fächer als Karteikarten.
# Alle sichtbaren Elemente stehen in HomeView.tscn und lassen sich im
# Godot-Editor frei verschieben. Der Code hier verdrahtet sie nur noch und
# füllt die dynamischen Inhalte (Name, Münzen, Fortschritt …).

@onready var _stage: Control = $Stage
@onready var _fill: Button = $Stage/Fill
@onready var _fill_bubble: PanelContainer = $Stage/FillBubble
@onready var _fill_bubble_label: Label = $Stage/FillBubble/Label
@onready var _fill_bubble_tail: Polygon2D = $Stage/FillBubble/Tail
@onready var _continue_button: HomeSignOverlay = $Stage/ContinueSign
@onready var _cta_content: HBoxContainer = $Stage/ContinueSign/CtaContent
@onready var _cta_icon: TextureRect = $Stage/ContinueSign/CtaContent/Icon
@onready var _cta_title: Label = $Stage/ContinueSign/CtaContent/TextBox/Title
@onready var _cta_topic: Label = $Stage/ContinueSign/CtaContent/TextBox/Topic
@onready var _cta_play: Panel = $Stage/ContinueSign/CtaContent/Play
@onready var _wimmel_button: HomeSignOverlay = $Stage/WimmelDoor
@onready var _hud_root: Control = $HudLayer
@onready var _hud_bar: PanelContainer = $HudLayer/HudBar
@onready var _profile_button: Button = $HudLayer/HudBar/Margin/Row/ProfileButton
@onready var _profile_avatar: TextureRect = $HudLayer/HudBar/Margin/Row/ProfileButton/Row/AvatarPanel/Avatar
@onready var _profile_name: Label = $HudLayer/HudBar/Margin/Row/ProfileButton/Row/TextBox/Name
@onready var _profile_grade: Label = $HudLayer/HudBar/Margin/Row/ProfileButton/Row/TextBox/Grade
@onready var _daily_section: Control = $HudLayer/HudBar/Margin/Row/DailySection
@onready var _daily_label: Label = $HudLayer/HudBar/Margin/Row/DailySection/Header/CountLabel
@onready var _daily_lemons_box: HBoxContainer = $HudLayer/HudBar/Margin/Row/DailySection/Lemons
@onready var _coin_pill: PanelContainer = $HudLayer/HudBar/Margin/Row/Right/CoinPill
@onready var _coin_label: Label = $HudLayer/HudBar/Margin/Row/Right/CoinPill/CoinRow/CoinLabel
@onready var _review_button: Button = $HudLayer/HudBar/Margin/Row/Right/ReviewButton
@onready var _review_badge: Label = $HudLayer/HudBar/Margin/Row/Right/ReviewButton/Badge
@onready var _lessons_button: Button = $HudLayer/HudBar/Margin/Row/Right/LessonsButton
@onready var _sticker_quick: Button = $HudLayer/HudBar/Margin/Row/Right/StickerButton
@onready var _sticker_new_badge: Label = $HudLayer/HudBar/Margin/Row/Right/StickerButton/Badge
@onready var _play_quick: Button = $HudLayer/HudBar/Margin/Row/Right/PlayButton
@onready var _parent_button: Button = $HudLayer/HudBar/Margin/Row/Right/ParentButton
@onready var _attention_timer: Timer = $AttentionTimer

var _fill_speech_text := "Weiter mit Mathe?"
var _fill_bubble_text := "Weiter mit Mathe?"
var _daily_lemons: Array[TextureRect] = []
var _daily_celebrated := false
var _daily_was_open := false
var _world_buttons: Dictionary = {}
var _name_tags: Dictionary = {}
var _cta_tween: Tween
var _bubble_tween: Tween
var _attention_tween: Tween
var _overlay: Control
var _next_subject_id := "fill_math"
var _next_grade := -1
var _profile_edit_mode := false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _overlay != null:
			_close_overlay()
		else:
			get_tree().quit()
	elif what == NOTIFICATION_VISIBILITY_CHANGED:
		if is_visible_in_tree():
			call_deferred("_refresh_all")
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		call_deferred("_refresh_all")


func _ready() -> void:
	theme = FillTheme.get_theme()
	_bind_scene()
	_build_cta_breath()
	_attention_timer.start(1.5)
	_layout()
	resized.connect(_layout)
	CoinManager.coins_changed.connect(_on_coins_changed)
	SaveManager.data_saved.connect(_refresh_all)
	SaveManager.data_loaded.connect(_refresh_all)
	SaveManager.data_reset.connect(_refresh_all)
	ReviewManager.review_changed.connect(_refresh_all)
	RewardManager.rewards_changed.connect(_refresh_all)
	FuehrerscheinManager.changed.connect(_refresh_all)
	TaskLibrary.changed.connect(_refresh_lessons_sign)
	ContentPacks.changed.connect(_refresh_lessons_sign)
	TTSManager.speak_unavailable.connect(_on_tts_unavailable)
	_refresh_all()
	if LessonLaunchManager.should_reopen_catalog():
		call_deferred("_open_my_lessons_overlay")
	if not SaveManager.is_profile_onboarded():
		_show_profile_setup(false)
	else:
		_show_fill_bubble(1.2)


func _open_my_lessons_overlay() -> void:
	var view := _open_overlay(MY_LESSONS_SCENE) as MyLessonsView
	if view == null:
		return
	view.back_requested.connect(_close_overlay)
	view.lesson_selected.connect(_on_my_lesson_selected)


func _bind_scene() -> void:
	_fill.pressed.connect(_on_fill_pressed)
	_profile_button.pressed.connect(_on_profile_pressed)
	_review_button.pressed.connect(_on_review_pressed)
	_lessons_button.pressed.connect(_on_my_lessons_pressed)
	_sticker_quick.pressed.connect(_on_sticker_pressed)
	_play_quick.pressed.connect(_on_play_pressed)
	_parent_button.pressed.connect(_on_parent_pressed)
	_hud_buttons_meta()
	_continue_button.pressed.connect(_on_continue_pressed)
	_continue_button.mouse_entered.connect(_on_world_button_interacted)
	_continue_button.focus_entered.connect(_on_world_button_interacted)
	_attention_timer.timeout.connect(_start_attention_loop)

	var active_subjects := {}
	for subject in SubjectRegistry.get_active_subjects():
		active_subjects[str(subject.get("id", ""))] = true
	for child in _stage.get_children():
		if child is HomeSignOverlay:
			var sign_node := child as HomeSignOverlay
			var subject_id := sign_node.sign_id
			if not subject_id.begins_with("fill_"):
				continue
			_world_buttons[subject_id] = sign_node
			sign_node.pressed.connect(_on_location_pressed.bind(subject_id))
			sign_node.pressed.connect(_on_world_button_interacted)
			sign_node.mouse_entered.connect(_on_world_button_interacted)
			sign_node.focus_entered.connect(_on_world_button_interacted)
	for subject_id in _world_buttons.keys():
		var shown := active_subjects.has(subject_id)
		(_world_buttons[subject_id] as Control).visible = shown
		var card := _card_for(subject_id)
		if card != null:
			card.visible = shown
	_wimmel_button.pressed.connect(_on_wimmel_pressed)
	_wimmel_button.pressed.connect(_on_world_button_interacted)
	for child in _stage.get_children():
		if not (child is HomeNameTag):
			continue
		var tag := child as HomeNameTag
		if tag.subject_id == "__wimmel":
			tag.pressed.connect(_on_wimmel_pressed)
			continue
		if tag.subject_id.is_empty():
			continue
		_name_tags[tag.subject_id] = tag
		tag.pressed.connect(_on_location_pressed.bind(tag.subject_id))
		tag.pressed.connect(_on_world_button_interacted)
		tag.visible = active_subjects.has(tag.subject_id)
	for kind in DECOR_KINDS:
		var decor := _stage.get_node_or_null("Decor_%s" % kind) as Button
		if decor != null:
			decor.pressed.connect(_on_decor_pressed.bind(kind, decor))
	_setup_daily_lemons()
	_hide_fill_bubble()


func _hud_buttons_meta() -> void:
	for button in [_review_button, _lessons_button, _sticker_quick, _play_quick, _parent_button]:
		var caption := button.get_node_or_null("Box/Caption") as Label
		if caption != null:
			button.set_meta("caption", caption)


func _card_for(subject_id: String) -> Control:
	return _stage.get_node_or_null(str(CARD_NAMES.get(subject_id, ""))) as Control


func _setup_daily_lemons() -> void:
	for child in _daily_lemons_box.get_children():
		_daily_lemons_box.remove_child(child)
		child.queue_free()
	_daily_lemons.clear()
	var goal := maxi(1, SaveManager.get_daily_goal())
	var needed := DAILY_LEMON_SIZE * float(goal) + DAILY_LEMON_GAP * float(goal - 1)
	var width := maxf(needed, _daily_section.custom_minimum_size.x)
	var edge := clampf(floor((width - DAILY_LEMON_GAP * float(goal - 1)) / float(goal)), 12.0, DAILY_LEMON_SIZE)
	for index in goal:
		var lemon := TextureRect.new()
		lemon.custom_minimum_size = Vector2(edge, edge)
		lemon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lemon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lemon.texture = ICON_DAILY_LEMON
		FillTheme.apply_icon_filter(lemon, ICON_DAILY_LEMON)
		lemon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_daily_lemons_box.add_child(lemon)
		_daily_lemons.append(lemon)


func _set_tag_progress(tag: Button, ratio: float) -> void:
	if tag is HomeNameTag:
		(tag as HomeNameTag).set_progress(ratio)


# --- Deko, die auf Antippen reagiert -----------------------------------------

func _on_decor_pressed(kind: String, button: Button) -> void:
	var at := button.position + button.size * 0.5
	var anchor := button.get_node_or_null("FxAnchor") as Node2D
	if anchor != null:
		at = button.position + anchor.position
	var sound := str({"boat": "schiff", "lighthouse": "moewe", "stand": "kanne", "house": "vogel", "lemons": ""}.get(kind, ""))
	if not sound.is_empty() and SFXManager.has_animal(sound):
		SFXManager.play_animal(sound, -6.0)
	else:
		SFXManager.play_pop()
	match kind:
		"boat":
			for index in 3:
				_spawn_ripple(at + Vector2(0, 2), 0.18 * index)
		"lighthouse", "house":
			_spawn_glow(at, 90.0 if kind == "lighthouse" else 70.0)
		_:
			for index in 5:
				_spawn_lemon_pop(at, index)


func _spawn_ripple(at: Vector2, delay: float) -> void:
	var ring := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0)
	style.border_color = Color(1, 1, 1, 0.85)
	style.set_border_width_all(2)
	style.set_corner_radius_all(40)
	ring.add_theme_stylebox_override("panel", style)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.size = Vector2(80, 18)
	ring.position = at - ring.size * 0.5
	ring.pivot_offset = ring.size * 0.5
	ring.scale = Vector2(0.3, 0.3)
	ring.modulate.a = 0.0
	_stage.add_child(ring)
	var tween := create_tween()
	tween.tween_interval(delay)
	tween.tween_property(ring, "modulate:a", 1.0, 0.05)
	tween.parallel().tween_property(ring, "scale", Vector2(1.4, 1.4), 0.9 if not SaveManager.is_reduced_motion() else 0.01)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.9).set_delay(0.1)
	tween.tween_callback(ring.queue_free)


func _spawn_glow(at: Vector2, radius: float) -> void:
	var glow := TextureRect.new()
	glow.texture = GLOW_TEXTURE
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glow.size = Vector2(radius, radius) * 2.0
	glow.position = at - glow.size * 0.5
	glow.modulate = Color(1.0, 0.92, 0.55, 0.0)
	_stage.add_child(glow)
	var tween := create_tween()
	var pulses := 1 if SaveManager.is_reduced_motion() else 2
	for index in pulses:
		tween.tween_property(glow, "modulate:a", 0.95, 0.16)
		tween.tween_property(glow, "modulate:a", 0.15, 0.28)
	tween.tween_property(glow, "modulate:a", 0.0, 0.25)
	tween.tween_callback(glow.queue_free)


func _spawn_lemon_pop(at: Vector2, index: int) -> void:
	if SaveManager.is_reduced_motion() and index > 0:
		return
	var lemon := TextureRect.new()
	lemon.texture = ICON_LEMON
	lemon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lemon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lemon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lemon.size = Vector2(26, 26)
	lemon.pivot_offset = lemon.size * 0.5
	lemon.position = at - lemon.size * 0.5
	_stage.add_child(lemon)
	var drift := Vector2(randf_range(-70.0, 70.0), randf_range(-95.0, -55.0))
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(lemon, "position", lemon.position + drift, 0.45)
	tween.parallel().tween_property(lemon, "rotation", randf_range(-1.2, 1.2), 0.45)
	tween.tween_property(lemon, "position", lemon.position + drift + Vector2(drift.x * 0.2, 60.0), 0.35).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(lemon, "modulate:a", 0.0, 0.35)
	tween.tween_callback(lemon.queue_free)


## Sanftes "Atmen" des Start-Knopfs, damit das Weiter-Schild als
## Hauptaktion erkennbar ist (aus bei "Bewegung reduzieren").
func _build_cta_breath() -> void:
	if _cta_play == null or SaveManager.is_reduced_motion():
		return
	if _cta_tween != null and _cta_tween.is_valid():
		_cta_tween.kill()
	_cta_play.pivot_offset = _cta_play.custom_minimum_size * 0.5
	_cta_tween = create_tween().set_loops()
	_cta_tween.tween_interval(2.4)
	_cta_tween.tween_property(_cta_play, "scale", Vector2(1.14, 1.14), 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_cta_tween.tween_property(_cta_play, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_cta_tween.tween_property(_cta_play, "scale", Vector2(1.08, 1.08), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_cta_tween.tween_property(_cta_play, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# --- Fills Sprechblase ---------------------------------------------------------

func _show_fill_bubble(delay: float = 0.0, duration: float = 6.0) -> void:
	if _fill_bubble == null or _overlay != null:
		return
	_fill_bubble_label.text = _fill_bubble_text
	# Position kommt aus der Szene (im Editor verschiebbar); nur die Breite
	# folgt dem Text und der Sprechblasen-Zipfel bleibt unten mittig.
	var bubble_size := _fill_bubble.get_combined_minimum_size()
	_fill_bubble.size = bubble_size
	_fill_bubble_tail.position = Vector2(bubble_size.x * 0.5 - 18.0, bubble_size.y)
	if _bubble_tween != null and _bubble_tween.is_valid():
		_bubble_tween.kill()
	_fill_bubble.visible = true
	_bubble_tween = create_tween()
	_bubble_tween.tween_interval(delay)
	_bubble_tween.tween_property(_fill_bubble, "modulate:a", 1.0, 0.22)
	_bubble_tween.tween_interval(duration)
	_bubble_tween.tween_property(_fill_bubble, "modulate:a", 0.0, 0.4)
	_bubble_tween.tween_callback(func() -> void: _fill_bubble.visible = false)


func _hide_fill_bubble() -> void:
	if _bubble_tween != null and _bubble_tween.is_valid():
		_bubble_tween.kill()
	if _fill_bubble != null:
		_fill_bubble.visible = false
		_fill_bubble.modulate.a = 0.0


func _on_world_button_interacted() -> void:
	_pause_attention()
	if _attention_timer != null:
		_attention_timer.start(5.0)


func _pause_attention() -> void:
	if _attention_tween != null and _attention_tween.is_valid():
		_attention_tween.kill()
	_attention_tween = null
	for value in _world_buttons.values():
		var button := value as HomeSignOverlay
		if button != null:
			button.cancel_showcase()
			button.reset_label_scale()


func _start_attention_loop() -> void:
	if SaveManager.is_reduced_motion() or _overlay != null:
		return
	_pause_attention()
	_attention_tween = create_tween().set_loops()
	_attention_tween.tween_interval(0.8)
	for subject_id in ATTENTION_ORDER:
		_attention_tween.tween_callback(_play_world_showcase.bind(subject_id))
		_attention_tween.tween_interval(1.35)
	_attention_tween.tween_interval(4.2)


func _play_world_showcase(subject_id: String) -> void:
	var button := _world_buttons.get(subject_id) as HomeSignOverlay
	if button != null:
		button.play_showcase()


func _layout() -> void:
	if _stage == null:
		return
	var safe := LayoutManager.safe_insets(size)
	var available := Vector2(
		maxf(1.0, size.x - safe.x - safe.z),
		maxf(1.0, size.y - safe.y - safe.w)
	)
	var scale_factor := minf(available.x / 1280.0, available.y / 720.0)
	_stage.scale = Vector2(scale_factor, scale_factor)
	_stage.position = Vector2(safe.x, safe.y) + (available - Vector2(1280, 720) * scale_factor) * 0.5
	if _hud_root != null:
		# Gleiche Skalierung wie die Bühne, aber am oberen Bildschirmrand und
		# über die verfügbare Breite (gedeckelt, damit sie nicht zerfließt).
		# Die Leiste selbst ist in der Szene verankert und bleibt dort
		# verschiebbar/größenveränderbar.
		var hud_width := clampf(available.x / scale_factor, 1280.0, HUD_MAX_WIDTH)
		_hud_root.scale = Vector2(scale_factor, scale_factor)
		_hud_root.position = Vector2(safe.x + (available.x - hud_width * scale_factor) * 0.5, safe.y)
		_hud_root.size = Vector2(hud_width, _hud_root.size.y)


func _refresh_all() -> void:
	if _profile_name == null:
		return
	_refresh_profile()
	_refresh_coins()
	_refresh_next()
	_refresh_world_buttons()
	_refresh_daily()
	_refresh_lessons_sign()
	_refresh_sticker_badge()


func _refresh_sticker_badge() -> void:
	if _sticker_new_badge == null or _sticker_quick == null:
		return
	var new_count := RewardManager.get_new_sticker_count()
	_sticker_new_badge.visible = new_count > 0
	_sticker_new_badge.text = str(mini(new_count, 9))
	_sticker_quick.tooltip_text = "Sticker" if new_count <= 0 else "Sticker – %d neu" % new_count
	_sticker_quick.accessibility_name = _sticker_quick.tooltip_text


func _refresh_profile() -> void:
	var profile := SaveManager.get_profile()
	_profile_name.text = SaveManager.get_profile_name()
	_profile_grade.text = FuehrerscheinManager.get_grade_label(SaveManager.get_selected_grade())
	_profile_avatar.texture = AvatarComposer.texture_for_profile(profile)


func _refresh_coins() -> void:
	_coin_label.text = str(CoinManager.get_coins())
	_coin_pill.visible = SaveManager.is_minigames_enabled()


func _refresh_next() -> void:
	var last_lesson := SaveManager.get_last_lesson()
	var last_subject := str(last_lesson.get("subject_id", "")).strip_edges()
	if not last_subject.is_empty() and SubjectRegistry.has_subject(last_subject) and SubjectRegistry.is_active(last_subject):
		_next_subject_id = last_subject
	else:
		_next_subject_id = AnalyticsManager.get_last_subject_id()
		if _next_subject_id.is_empty() or not SubjectRegistry.has_subject(_next_subject_id) or not SubjectRegistry.is_active(_next_subject_id):
			var subjects := SubjectRegistry.get_active_subjects()
			_next_subject_id = str(subjects[0].get("id", "fill_math")) if not subjects.is_empty() else "fill_math"
	var fallback_grade := SaveManager.get_selected_grade()
	var stored_grade := int(last_lesson.get("grade", fallback_grade)) if str(last_lesson.get("subject_id", "")) == _next_subject_id else fallback_grade
	_next_grade = _supported_grade(_next_subject_id, stored_grade)
	var section_index := SaveManager.get_section_index(_next_subject_id, _next_grade)
	var section_title := SubjectRegistry.get_section_title(_next_subject_id, _next_grade, section_index).strip_edges()
	var display_name := FillTheme.subject_display_name(_next_subject_id, _subject_name(_next_subject_id))
	var shown_title := section_title
	if shown_title.length() > 22:
		shown_title = shown_title.substr(0, 20).strip_edges() + "…"
	if shown_title.is_empty():
		shown_title = display_name
	_fill_speech_text = "Weiter mit %s – %s?" % [display_name, section_title] if not section_title.is_empty() else "Weiter mit %s?" % display_name
	_fill_bubble_text = "Weiter mit %s?" % display_name
	var continue_tooltip := "%s · %s" % [display_name, section_title] if not section_title.is_empty() else display_name
	_continue_button.set_label_text("Weiter: %s" % shown_title, continue_tooltip)
	if _cta_topic != null:
		_cta_topic.text = shown_title if shown_title != display_name else display_name
		_cta_icon.texture = SUBJECT_ICONS.get(_next_subject_id, null) as Texture2D
		_cta_icon.visible = _cta_icon.texture != null
	_fill.tooltip_text = "Fill vorlesen: %s" % _fill_speech_text
	_fill.accessibility_name = _fill.tooltip_text


func _refresh_world_buttons() -> void:
	for subject in SubjectRegistry.get_active_subjects():
		var subject_id := str(subject.get("id", ""))
		var button := _world_buttons.get(subject_id) as HomeSignOverlay
		if button == null:
			continue
		var grade := _supported_grade(subject_id, SaveManager.get_selected_grade())
		var scheme := FuehrerscheinManager.get_scheme_for_subject(subject_id)
		var done := 0
		var total := 0
		if not scheme.is_empty():
			var progress := FuehrerscheinManager.get_level_progress(str(scheme.get("id", "")), grade)
			done = int(progress.get("completed", 0))
			total = int(progress.get("total", 0))
		else:
			done = SaveManager.get_section_index(subject_id, grade)
			total = SubjectRegistry.get_section_count(subject_id, grade)
		if total <= 0:
			total = 10
		var shown := mini(done, total)
		button.set_progress(shown, total, subject_id == _next_subject_id)
		var ratio := float(shown) / float(maxi(1, total))
		var tag := _name_tags.get(subject_id) as Button
		if tag != null:
			_set_tag_progress(tag, ratio)
			tag.tooltip_text = button.tooltip_text
		var card := _card_for(subject_id)
		if card != null and "highlighted" in card:
			card.set("highlighted", subject_id == _next_subject_id)


func _refresh_lessons_sign() -> void:
	if _lessons_button == null:
		return
	var count: int = int(LessonLaunchManager.get_counts(false).get("all", 0))
	_lessons_button.tooltip_text = "Meine Lektionen (%d)" % int(count)
	_lessons_button.accessibility_name = "Meine Lektionen öffnen, %d gespeichert" % int(count)


func _refresh_daily() -> void:
	var stats := SaveManager.get_daily_stats()
	var goal := SaveManager.get_daily_goal()
	var done := mini(int(stats.get("questions", 0)), goal)
	var reached := goal > 0 and done >= goal
	_daily_label.text = "Geschafft!" if reached else "%d von %d" % [done, goal]
	_daily_label.add_theme_color_override("font_color", FillTheme.LEAF_DARK if reached else FillTheme.TEAL_DEEP)
	for index in _daily_lemons.size():
		var lemon := _daily_lemons[index]
		lemon.modulate = Color.WHITE if index < done else Color(0.62, 0.58, 0.45, 0.32)
	_daily_section.tooltip_text = "Tagesziel: %d von %d Aufgaben geschafft." % [done, goal]
	if reached and not _daily_celebrated and _daily_was_open:
		_daily_celebrated = true
		_celebrate_daily()
	_daily_was_open = not reached
	var due := ReviewManager.get_due_count()
	_review_button.visible = due > 0
	_review_badge.visible = due > 0
	_review_badge.text = str(mini(due, 99)) if due < 100 else "99"
	_review_button.tooltip_text = "Falsche Aufgaben wiederholen (%d)" % due
	_review_button.accessibility_name = _review_button.tooltip_text


func _celebrate_daily() -> void:
	SFXManager.play_success()
	if SaveManager.is_reduced_motion():
		return
	for index in _daily_lemons.size():
		var lemon := _daily_lemons[index]
		lemon.pivot_offset = lemon.size * 0.5
		var tween := create_tween()
		tween.tween_interval(0.05 * index)
		tween.tween_property(lemon, "scale", Vector2(1.35, 1.35), 0.12)
		tween.tween_property(lemon, "scale", Vector2.ONE, 0.18)


func _supported_grade(subject_id: String, grade: int) -> int:
	if SubjectRegistry.is_grade_supported(subject_id, grade):
		return clampi(grade, 0, 4)
	return SubjectRegistry.nearest_supported_grade(subject_id, grade)


func _subject_name(subject_id: String) -> String:
	var subject := SubjectRegistry.get_subject(subject_id)
	return str(subject.get("display_name", subject_id))


func _on_location_pressed(subject_id: String) -> void:
	SFXManager.play_pop()
	var subject := SubjectRegistry.get_subject(subject_id)
	if subject.is_empty():
		return
	if not SubjectRegistry.is_active(subject_id):
		_show_coming_soon(_subject_name(subject_id))
		return
	var scheme := FuehrerscheinManager.get_scheme_for_subject(subject_id)
	if not scheme.is_empty():
		FuehrerscheinManager.active_scheme_id = str(scheme.get("id", "medien"))
		SceneTransition.change_scene(FuehrerscheinManager.get_view_scene_path())
		return
	SceneTransition.run_wipe(_open_grade_selector.bind(subject))


func _open_grade_selector(subject: Dictionary) -> void:
	var selector := _open_overlay(GRADE_SELECTOR_SCENE) as GradeSelector
	if selector == null:
		return
	selector.setup(subject)
	selector.back_requested.connect(_close_overlay)
	selector.start_requested.connect(_on_lesson_started)


func _on_continue_pressed() -> void:
	SFXManager.play_pop()
	var grade := _next_grade if _next_grade >= 0 else _supported_grade(_next_subject_id, SaveManager.get_selected_grade())
	_start_subject(_next_subject_id, grade)


func _on_lesson_started(subject_id: String, grade: int) -> void:
	_close_overlay()
	_start_subject(subject_id, grade)


func _start_subject(subject_id: String, grade: int) -> void:
	SaveManager.set_selected_grade(grade)
	var scene_path := SubjectRegistry.get_scene_path(subject_id)
	if not scene_path.is_empty() and ResourceLoader.exists(scene_path):
		SceneTransition.change_scene(scene_path)
		return
	_show_coming_soon(_subject_name(subject_id), "Die Aufgaben für dieses Fach werden gerade vorbereitet.")


func _on_profile_pressed() -> void:
	SFXManager.play_click()
	_show_profile_setup(true)


func _show_profile_setup(is_edit: bool) -> void:
	_profile_edit_mode = is_edit
	var profile := _open_overlay(PROFILE_SCENE) as ProfileSetup
	if profile == null:
		return
	profile.configure(is_edit)
	profile.completed.connect(_on_profile_completed)
	profile.cancelled.connect(_close_overlay)


func _on_profile_completed() -> void:
	_close_overlay()
	_refresh_all()
	if _profile_edit_mode:
		_show_toast("Profil gespeichert.")
	else:
		_show_toast("Willkommen, %s!" % SaveManager.get_profile_name())


func _on_fill_pressed() -> void:
	SFXManager.play_click()
	TTSManager.speak(_fill_speech_text, "de")
	_show_fill_bubble(0.0, 4.0)
	var tween := create_tween()
	tween.tween_property(_fill, "scale", Vector2(1.06, 1.06), 0.1)
	tween.tween_property(_fill, "scale", Vector2.ONE, 0.18)


func _on_wimmel_pressed() -> void:
	SFXManager.play_pop()
	if not SaveManager.is_minigames_enabled():
		_show_toast("Die Wimmelwelt ist gerade im Elternbereich ausgeschaltet.")
		return
	if not ResourceLoader.exists(WIMMEL_SCENE):
		_show_toast("Die Wimmelwelt wird gerade vorbereitet.")
		return
	SceneTransition.change_scene(WIMMEL_SCENE)


func _on_my_lessons_pressed() -> void:
	SFXManager.play_pop()
	SceneTransition.run_wipe(_open_my_lessons_overlay)


func _on_my_lesson_selected(entry: Dictionary) -> void:
	if not LessonLaunchManager.start_lesson(entry):
		_show_toast("Diese Lektion konnte nicht gestartet werden.")


func _on_sticker_pressed() -> void:
	SFXManager.play_click()
	var album := _open_overlay(STICKER_SCENE) as StickerAlbum
	if album == null:
		return
	album.back_requested.connect(_close_overlay)


func _on_play_pressed() -> void:
	SFXManager.play_click()
	var hub := _open_overlay(MINIGAME_HUB_SCENE) as MinigameHub
	if hub == null:
		return
	hub.back_requested.connect(_close_overlay)
	hub.game_selected.connect(_on_minigame_selected)


func _on_minigame_selected(game_id: String, scene_path: String) -> void:
	_close_overlay()
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		_show_toast("Dieses Mini-Spiel wird gerade vorbereitet.")
		return
	# Die Wimmelwelt nutzt den ganzen Bildschirm statt des TV-Gehäuses.
	if game_id == "wimmelwelt":
		SceneTransition.change_scene(scene_path)
		return
	MinigameCabinet.pending_game_path = scene_path
	SceneTransition.change_scene("res://src/core_ui/MinigameCabinet.tscn")


func _on_review_pressed() -> void:
	SFXManager.play_click()
	var runner := _open_overlay(REVIEW_SCENE) as ReviewRunner
	if runner == null:
		return
	runner.back_requested.connect(_close_overlay)


func _on_parent_pressed() -> void:
	SFXManager.play_click()
	if SaveManager.is_pin_set():
		_show_pin_dialog()
	else:
		_show_pin_setup(false)


func _show_pin_dialog() -> void:
	var dialog := _open_overlay(PIN_DIALOG_SCENE) as PinDialog
	if dialog == null:
		return
	dialog.unlocked.connect(_on_parent_unlocked)
	dialog.cancelled.connect(_close_overlay)
	dialog.reset_requested.connect(_show_adult_math)


func _show_pin_setup(is_reset: bool) -> void:
	var setup := _open_overlay(PIN_SETUP_SCENE) as PinSetup
	if setup == null:
		return
	setup.configure(is_reset)
	setup.completed.connect(_on_parent_unlocked)
	setup.cancelled.connect(_close_overlay)


func _show_adult_math() -> void:
	var math_reset := _open_overlay(ADULT_MATH_SCENE) as AdultMathReset
	if math_reset == null:
		return
	math_reset.verified.connect(_on_adult_math_verified)
	math_reset.cancelled.connect(_on_adult_math_cancelled)


func _on_adult_math_verified() -> void:
	_show_pin_setup(true)


func _on_adult_math_cancelled() -> void:
	if SaveManager.is_pin_set():
		_show_pin_dialog()
	else:
		_close_overlay()


func _on_parent_unlocked() -> void:
	_close_overlay()
	var dashboard := _open_overlay(PARENT_DASHBOARD_SCENE) as ParentDashboard
	if dashboard != null:
		dashboard.back_requested.connect(_close_overlay)


func _show_coming_soon(subject_name: String, message: String = "Dieses Fach wird gerade vorbereitet!") -> void:
	var view := _open_overlay(COMING_SOON_SCENE) as ComingSoonView
	if view == null:
		return
	view.setup(subject_name, message)
	view.back_requested.connect(_close_overlay)


func _on_coins_changed(coins: int) -> void:
	if _coin_label == null:
		return
	_coin_label.text = str(coins)
	var pill := _coin_label.get_parent().get_parent() as Control
	if pill == null:
		return
	pill.visible = SaveManager.is_minigames_enabled()
	if not pill.visible:
		return
	pill.pivot_offset = pill.size * 0.5
	var tween := create_tween()
	tween.tween_property(pill, "scale", Vector2(1.07, 1.07), 0.09)
	tween.tween_property(pill, "scale", Vector2.ONE, 0.16)


func _on_tts_unavailable(reason: String) -> void:
	if reason == "tts_disabled":
		return
	_show_toast("Vorlesen nicht verfügbar – lies den Text.")


func _open_overlay(scene: PackedScene) -> Control:
	_pause_attention()
	_hide_fill_bubble()
	if _attention_timer != null:
		_attention_timer.stop()
	_close_overlay()
	var instance := scene.instantiate() as Control
	if instance == null:
		return null
	add_child(instance)
	instance.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	instance.z_index = 100
	_overlay = instance
	return instance


func _close_overlay() -> void:
	TTSManager.stop()
	if is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null
	if _attention_timer != null and is_inside_tree():
		_attention_timer.start(1.5)
	if _profile_name != null:
		_refresh_all()


func _show_toast(message: String) -> void:
	var toast := PanelContainer.new()
	toast.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.TEAL_DEEP, 18, 20, 10))
	toast.z_index = 200
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = message
	FillTheme.style_label(label, 18, FillTheme.WHITE, false)
	toast.add_child(label)
	add_child(toast)
	await get_tree().process_frame
	toast.position = Vector2((size.x - toast.size.x) * 0.5, size.y - toast.size.y - 30.0)
	toast.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(toast, "modulate:a", 1.0, 0.15)
	tween.tween_interval(2.2)
	tween.tween_property(toast, "modulate:a", 0.0, 0.35)
	tween.tween_callback(toast.queue_free)
