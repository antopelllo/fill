class_name ParentDashboard
extends Control

## Elternbereich: Hülle mit Header, Kind-Wechsel und drei Seiten.
##   0 = Bericht (LearningReport) · 1 = Einstellungen · 2 = Werkzeuge

signal back_requested

const PAGE_REPORT := 0
const PAGE_SETTINGS := 1
const PAGE_TOOLS := 2
const PAGE_TITLES := ["Bericht", "Einstellungen", "Werkzeuge"]
const ICON_HOME := preload("res://assets/ui/icon_home.png")

## Freiwilliger Spendenhinweis im Elternbereich. Solange DONATION_URL leer ist,
## zeigt der Knopf nur einen Hinweis und öffnet nichts. Gefüllt wird ausschließlich
## der Browser geöffnet – Fill selbst baut keine Verbindung auf und bleibt offline.
const DONATION_URL := ""
const DONATION_TEXT := "Fill ist ein Hobbyprojekt. Wenn du etwas Gutes tun möchtest, spende doch an den Förderverein der Theodor-Heuss-Schule Hanau-Steinheim e. V."

const PROFILE_SCENE := preload("res://src/core_ui/ProfileSetup.tscn")
const TASK_GENERATOR_SCENE := preload("res://src/parent_zone/TaskGenerator.tscn")
const CREDITS_SCENE := preload("res://src/core_ui/CreditsView.tscn")
const CONTENT_PACKS_SCENE := preload("res://src/parent_zone/ContentPacksView.tscn")
const MY_LESSONS_SCENE := preload("res://src/core_ui/MyLessonsView.tscn")
const WIMMEL_EDITOR_SCENE := preload("res://src/parent_zone/WimmelEditorView.tscn")

const TOOL_ICONS := {
	"generator": preload("res://assets/mascot/fill_sign.png"),
	"wimmel": preload("res://assets/mascot/fill_point.png"),
	"packs": preload("res://assets/mascot/fill_thinking.png"),
	"lessons": preload("res://assets/mascot/fill_cheer.png"),
}

var _current_page := PAGE_REPORT
var _tab_buttons: Array[Button] = []
var _settings_page: Control
var _tools_page: Control

var _profile_overlay: Control
var _generator_overlay: Control
var _credits_overlay: Control
var _content_packs_overlay: Control
var _lessons_overlay: Control
var _wimmel_overlay: Control
var _remove_child_overlay: Control
var _pending_remove_child_id := ""

# Header
var _children_option: OptionButton
var _children_signature := ""

# Einstellungen
var _children_title: Label
var _children_hint: Label
var _profile_button: Button
var _children_add_button: Button
var _children_delete_button: Button
var _pin_pill_box: HBoxContainer
var toggle_button: ParentSwitch
var _autoplay_button: ParentSwitch
var _reduced_button: ParentSwitch
var neural_button: ParentSwitch
var neural_row: HBoxContainer
var neural_hint: Label
var _break_select: OptionButton
var music_slider: HSlider
var sfx_slider: HSlider
var media_slider: HSlider
var speech_slider: HSlider
var music_value: Label
var sfx_value: Label
var media_value: Label
var speech_value: Label
var _fs_card: PanelContainer
var _fs_hint: Label
var _fs_status_labels: Dictionary = {}
var _fs_bars: Dictionary = {}
var _about_button: Button
var reset_button: Button
var _donate_button: Button
var _donate_hint: Label

# Werkzeuge
var generator_toggle: ParentSwitch
var generator_open_button: Button
var _wimmel_button: Button
var _tools_generator_hint: Label
var _wimmel_hint: Label

@onready var back_button: Button = $RootMargin/VBox/Header/BackButton
@onready var header: HBoxContainer = $RootMargin/VBox/Header
@onready var title_label: Label = $RootMargin/VBox/Header/TitleBox/TitleLabel
@onready var subtitle_label: Label = $RootMargin/VBox/Header/TitleBox/SubtitleLabel
@onready var pages: Control = $RootMargin/VBox/Pages
@onready var report: LearningReport = $RootMargin/VBox/Pages/Report
@onready var reset_overlay: Control = $ResetOverlay
@onready var reset_cancel: Button = $ResetOverlay/Center/Card/VBox/Buttons/CancelButton
@onready var reset_confirm: Button = $ResetOverlay/Center/Card/VBox/Buttons/ConfirmButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.style_title(title_label, ParentUI.SIZE_PAGE, FillTheme.TEAL_DEEP)
	FillTheme.style_label(subtitle_label, ParentUI.SIZE_HINT, FillTheme.MUTED, false)
	back_button.tooltip_text = "Zurück zur App"
	back_button.accessibility_name = "Zurück zur App"
	FillTheme.apply_button_skin(back_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 27)
	_add_button_icon(back_button, ICON_HOME, 7.0)
	FillTheme.style_title($ResetOverlay/Center/Card/VBox/Title, 26, FillTheme.TEAL_DEEP)
	FillTheme.style_label($ResetOverlay/Center/Card/VBox/Message, 17, FillTheme.INK, false)
	FillTheme.apply_button_skin(reset_cancel, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(reset_cancel, 17, FillTheme.INK)
	FillTheme.apply_button_skin(reset_confirm, FillTheme.ERROR, FillTheme.WHITE, 20)
	FillTheme.style_button_text(reset_confirm, 17, FillTheme.WHITE)
	back_button.pressed.connect(_on_back_pressed)
	reset_cancel.pressed.connect(_hide_reset_overlay)
	reset_confirm.pressed.connect(_on_reset_confirmed)
	reset_overlay.visible = false

	_build_header_controls()
	_settings_page = _build_settings_page()
	pages.add_child(_settings_page)
	_tools_page = _build_tools_page()
	pages.add_child(_tools_page)

	SaveManager.data_saved.connect(_refresh)
	SaveManager.data_reset.connect(_refresh)
	SaveManager.children_changed.connect(_refresh_children)
	CoinManager.coins_changed.connect(_on_coins_changed)
	ReviewManager.review_changed.connect(_refresh)
	RewardManager.rewards_changed.connect(_refresh)
	AnalyticsManager.analytics_updated.connect(_on_analytics_updated)
	TaskLibrary.changed.connect(_refresh)
	FuehrerscheinManager.changed.connect(_refresh)
	show_page(PAGE_REPORT)
	_refresh()


# --- Header & Seiten ----------------------------------------------------------

func _build_header_controls() -> void:
	var tabs_panel := PanelContainer.new()
	tabs_panel.name = "PageTabs"
	tabs_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tabs_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E1EAED"), 24, 5, 5))
	header.add_child(tabs_panel)
	var tabs_row := HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 4)
	tabs_panel.add_child(tabs_row)
	for index in PAGE_TITLES.size():
		var tab := Button.new()
		tab.name = "Tab%d" % index
		tab.text = PAGE_TITLES[index]
		tab.custom_minimum_size = Vector2(162 if index == PAGE_SETTINGS else 140, 46)
		tab.focus_mode = Control.FOCUS_ALL
		tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tab.pressed.connect(_on_tab_pressed.bind(index))
		tabs_row.add_child(tab)
		_tab_buttons.append(tab)

	var child_box := VBoxContainer.new()
	child_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	child_box.add_theme_constant_override("separation", 0)
	header.add_child(child_box)
	_children_option = OptionButton.new()
	_children_option.name = "ChildSelect"
	_children_option.tooltip_text = "Kind wechseln – Bericht und Einstellungen gelten für das gewählte Kind"
	ParentUI.style_select(_children_option, 210, ParentUI.SIZE_BODY)
	_children_option.custom_minimum_size.y = 46
	for state in ["normal", "hover", "pressed"]:
		var style := FillTheme.rounded_style(FillTheme.WHITE if state != "pressed" else Color("#EEF6F7"), 18, 14, 6)
		style.border_color = FillTheme.BORDER_MUTED if state == "normal" else FillTheme.TEAL_STRONG
		style.set_border_width_all(2)
		_children_option.add_theme_stylebox_override(state, style)
	_children_option.item_selected.connect(_on_child_selected)
	child_box.add_child(_children_option)


func _on_tab_pressed(index: int) -> void:
	if index == _current_page:
		return
	SFXManager.play_click()
	show_page(index)


func show_page(index: int) -> void:
	_current_page = clampi(index, 0, PAGE_TITLES.size() - 1)
	report.visible = _current_page == PAGE_REPORT
	if _settings_page != null:
		_settings_page.visible = _current_page == PAGE_SETTINGS
	if _tools_page != null:
		_tools_page.visible = _current_page == PAGE_TOOLS
	for i in _tab_buttons.size():
		_style_tab(_tab_buttons[i], i == _current_page)


func get_current_page() -> int:
	return _current_page


func _style_tab(tab: Button, active: bool) -> void:
	var fg := FillTheme.TEAL_DEEP if active else FillTheme.MUTED
	if active:
		var normal := FillTheme.rounded_style(FillTheme.WHITE, 20, 16, 8)
		normal.shadow_color = Color(0.04, 0.15, 0.18, 0.14)
		normal.shadow_size = 4
		normal.shadow_offset = Vector2(0, 2)
		for state in ["normal", "hover", "pressed"]:
			tab.add_theme_stylebox_override(state, normal)
	else:
		tab.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color(1, 1, 1, 0), 20, 16, 8))
		tab.add_theme_stylebox_override("hover", FillTheme.rounded_style(Color(1, 1, 1, 0.55), 20, 16, 8))
		tab.add_theme_stylebox_override("pressed", FillTheme.rounded_style(Color(1, 1, 1, 0.8), 20, 16, 8))
	tab.add_theme_stylebox_override("focus", FillTheme.focus_style(20))
	FillTheme.style_button_text(tab, 17, fg)


func _make_page_scroll(scroll_name: String) -> Array:
	var scroll := TouchScrollContainer.new()
	scroll.name = scroll_name
	scroll.deadzone = 12
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 4)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 20)
	scroll.add_child(margin)
	return [scroll, margin]


# --- Einstellungen ------------------------------------------------------------

func _build_settings_page() -> Control:
	var parts := _make_page_scroll("SettingsScroll")
	var scroll: TouchScrollContainer = parts[0]
	var columns := HBoxContainer.new()
	columns.name = "Columns"
	columns.add_theme_constant_override("separation", 16)
	(parts[1] as MarginContainer).add_child(columns)
	var left := VBoxContainer.new()
	left.name = "Left"
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 16)
	columns.add_child(left)
	var right := VBoxContainer.new()
	right.name = "Right"
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 16)
	columns.add_child(right)

	left.add_child(_build_children_card())
	left.add_child(_build_learning_card())
	left.add_child(_build_accessibility_card())
	right.add_child(_build_sound_card())
	var fs := _build_fuehrerschein_card()
	if fs != null:
		right.add_child(fs)
	right.add_child(_build_data_card())
	right.add_child(_build_donation_card())
	return scroll


func _build_children_card() -> PanelContainer:
	var card := ParentUI.make_card("Kinder & Profil", "Jedes Kind hat einen eigenen Spielstand. Oben rechts wechselst du das Kind.")
	card.name = "ChildrenCard"
	var body := ParentUI.card_body(card)
	var active_row := HBoxContainer.new()
	active_row.add_theme_constant_override("separation", 12)
	body.add_child(active_row)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 0)
	active_row.add_child(text_box)
	_children_title = ParentUI.title_label("", 18, FillTheme.INK)
	text_box.add_child(_children_title)
	_children_hint = ParentUI.hint_label("")
	text_box.add_child(_children_hint)
	_profile_button = ParentUI.button("Profil bearbeiten", "soft")
	_profile_button.custom_minimum_size.x = 170
	_profile_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_profile_button.tooltip_text = "Name, Avatar und Klasse ändern"
	_profile_button.pressed.connect(_show_profile_editor)
	active_row.add_child(_profile_button)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 10)
	body.add_child(actions)
	_children_add_button = ParentUI.button("Kind hinzufügen", "soft")
	_children_add_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_children_add_button.pressed.connect(_on_add_child_pressed)
	actions.add_child(_children_add_button)
	_children_delete_button = ParentUI.button("Kind löschen", "danger")
	_children_delete_button.custom_minimum_size.x = 150
	_children_delete_button.pressed.connect(_on_delete_child_pressed)
	actions.add_child(_children_delete_button)

	body.add_child(ParentUI.divider())
	_pin_pill_box = HBoxContainer.new()
	ParentUI.setting_row(body, "Eltern-PIN", "Schützt diesen Bereich vor Kinderhänden.", _pin_pill_box)
	return card


func _build_learning_card() -> PanelContainer:
	var card := ParentUI.make_card("Lernen & Spielen")
	card.name = "LearningCard"
	var body := ParentUI.card_body(card)
	toggle_button = ParentUI.switch(SaveManager.is_minigames_enabled())
	toggle_button.pressed.connect(_on_toggle_pressed)
	ParentUI.setting_row(body, "Mini-Games", "Kleine Spiele als Belohnung nach dem Lernen.", toggle_button)
	body.add_child(ParentUI.divider())
	_break_select = OptionButton.new()
	ParentUI.style_select(_break_select, 150)
	for label_text in ["Aus", "10 Minuten", "15 Minuten", "20 Minuten", "30 Minuten"]:
		_break_select.add_item(label_text)
	_break_select.item_selected.connect(_on_break_selected)
	ParentUI.setting_row(body, "Pausen-Erinnerung", "Fill erinnert nach dieser Zeit an eine Pause.", _break_select)
	body.add_child(ParentUI.divider())
	_autoplay_button = ParentUI.switch(SaveManager.is_tts_autoplay())
	_autoplay_button.pressed.connect(_on_autoplay_pressed)
	ParentUI.setting_row(body, "Aufgaben vorlesen", "Fill liest jede Aufgabe automatisch vor.", _autoplay_button)
	neural_button = ParentUI.switch(SaveManager.is_neural_voice_enabled())
	neural_button.pressed.connect(_on_neural_pressed)
	var divider := ParentUI.divider()
	body.add_child(divider)
	neural_row = ParentUI.setting_row(body, "Klare Stimme", "Systemstimme wird genutzt", neural_button)
	neural_hint = neural_row.find_child("Hint", true, false) as Label
	var show_neural := OS.get_name() == "Linux" or OS.has_feature("web")
	neural_row.visible = show_neural
	divider.visible = show_neural
	return card


func _build_accessibility_card() -> PanelContainer:
	var card := ParentUI.make_card("Barrierefreiheit")
	card.name = "AccessibilityCard"
	var body := ParentUI.card_body(card)
	_reduced_button = ParentUI.switch(SaveManager.is_reduced_motion())
	_reduced_button.pressed.connect(_on_reduced_motion_pressed)
	ParentUI.setting_row(body, "Bewegung reduzieren", "Weniger Partikel, Wackeln und Blitze. Gilt sofort.", _reduced_button)
	return card


func _build_sound_card() -> PanelContainer:
	var card := ParentUI.make_card("Ton", "Gilt für die ganze App.")
	card.name = "SoundCard"
	var body := ParentUI.card_body(card)
	var music := _add_volume_row(body, "Musik", "Hintergrundmusik")
	music_slider = music[0]
	music_value = music[1]
	var sfx := _add_volume_row(body, "Klicks & Töne", "Tipp- und Erfolgstöne")
	sfx_slider = sfx[0]
	sfx_value = sfx[1]
	var media := _add_volume_row(body, "Geräusche", "Tiergeräusche und Audio-Aufgaben")
	media_slider = media[0]
	media_value = media[1]
	var speech := _add_volume_row(body, "Vorlesestimme", "Lautstärke von Fills Stimme")
	speech_slider = speech[0]
	speech_value = speech[1]
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	sfx_slider.drag_ended.connect(_on_sfx_drag_ended)
	media_slider.value_changed.connect(_on_media_volume_changed)
	media_slider.drag_ended.connect(_on_media_drag_ended)
	speech_slider.value_changed.connect(_on_speech_volume_changed)
	speech_slider.drag_ended.connect(_on_speech_drag_ended)
	return card


func _add_volume_row(parent: VBoxContainer, title: String, tooltip: String) -> Array:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.custom_minimum_size = Vector2(0, 40)
	row.tooltip_text = tooltip
	parent.add_child(row)
	var label := ParentUI.title_label(title, ParentUI.SIZE_BODY, FillTheme.INK)
	label.custom_minimum_size = Vector2(130, 0)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	var slider := HSlider.new()
	slider.custom_minimum_size = Vector2(0, 32)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slider.max_value = 1.0
	slider.step = 0.01
	slider.tooltip_text = tooltip
	FillTheme.style_slider(slider)
	row.add_child(slider)
	var value := Label.new()
	value.custom_minimum_size = Vector2(56, 0)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	FillTheme.style_label(value, ParentUI.SIZE_BODY, FillTheme.TEAL_DEEP, true)
	row.add_child(value)
	return [slider, value]


func _build_fuehrerschein_card() -> PanelContainer:
	var schemes := FuehrerscheinManager.get_scheme_ids()
	if schemes.is_empty():
		return null
	_fs_card = ParentUI.make_card("Führerscheine", "")
	_fs_card.name = "FuehrerscheinCard"
	var body := ParentUI.card_body(_fs_card)
	_fs_hint = ParentUI.hint_label("")
	body.add_child(_fs_hint)
	for scheme_id in schemes:
		var scheme := FuehrerscheinManager.get_scheme(scheme_id)
		var accent := Color.from_string(str(scheme.get("color", "#6C5CE7")), FillTheme.MEDIA_PURPLE)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		body.add_child(row)
		var text_box := VBoxContainer.new()
		text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_box.add_theme_constant_override("separation", 3)
		row.add_child(text_box)
		text_box.add_child(ParentUI.title_label(str(scheme.get("short_title", scheme_id)), ParentUI.SIZE_ROW_TITLE, accent.darkened(0.1)))
		var progress := ParentUI.bar(0.0, accent, 10)
		text_box.add_child(progress)
		_fs_bars[scheme_id] = progress
		var status := ParentUI.hint_label("", ParentUI.SIZE_SMALL)
		text_box.add_child(status)
		_fs_status_labels[scheme_id] = status
		var open := ParentUI.button("Ansehen", "outline", 40)
		open.custom_minimum_size.x = 104
		open.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		open.pressed.connect(_open_fuehrerschein.bind(scheme_id))
		row.add_child(open)
	return _fs_card


func _build_data_card() -> PanelContainer:
	var card := ParentUI.make_card("Info & Daten", "Alle Daten bleiben auf diesem Gerät.")
	card.name = "DataCard"
	var body := ParentUI.card_body(card)
	_about_button = ParentUI.button("Über Fill & Lizenzen", "outline")
	_about_button.name = "AboutButton"
	_about_button.tooltip_text = "Version, Herkunft und vollständige Lizenztexte"
	_about_button.pressed.connect(_show_credits)
	ParentUI.setting_row(body, "Über Fill", "Version, Herkunft und Lizenzen.", _about_button)
	body.add_child(ParentUI.divider())
	reset_button = ParentUI.button("Löschen …", "danger")
	reset_button.custom_minimum_size.x = 130
	reset_button.pressed.connect(_on_reset_pressed)
	ParentUI.setting_row(body, "Fortschritt löschen", "Münzen, Fortschritt und Analysen des aktiven Kindes. Die PIN bleibt.", reset_button)
	return card


func _build_donation_card() -> PanelContainer:
	var card := ParentUI.make_card("Fill unterstützen", "Freiwillig. Fill bleibt werbefrei und offline.")
	card.name = "DonationCard"
	var body := ParentUI.card_body(card)
	var text := ParentUI.body_label(DONATION_TEXT, ParentUI.SIZE_BODY)
	text.name = "DonationText"
	body.add_child(text)
	_donate_button = ParentUI.button("Spendenlink öffnen", "primary")
	_donate_button.name = "DonateButton"
	_donate_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_donate_button.pressed.connect(_on_donate_pressed)
	body.add_child(_donate_button)
	_donate_hint = ParentUI.hint_label("", ParentUI.SIZE_SMALL)
	_donate_hint.name = "DonateHint"
	_donate_hint.visible = false
	body.add_child(_donate_hint)
	_refresh_donation_hint()
	return card


func _refresh_donation_hint() -> void:
	if _donate_hint == null:
		return
	if DONATION_URL.is_empty():
		_donate_hint.text = "Der Spendenlink wird noch ergänzt."
	else:
		_donate_hint.text = "Öffnet die Spendenseite im Browser. Fill selbst baut keine Verbindung auf."
	_donate_hint.visible = true


func _on_donate_pressed() -> void:
	if DONATION_URL.is_empty():
		_refresh_donation_hint()
		return
	SFXManager.play_click()
	OS.shell_open(DONATION_URL)


# --- Werkzeuge ----------------------------------------------------------------

func _build_tools_page() -> Control:
	var parts := _make_page_scroll("ToolsScroll")
	var scroll: TouchScrollContainer = parts[0]
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	(parts[1] as MarginContainer).add_child(box)
	box.add_child(ParentUI.hint_label("Eigene Inhalte für dein Kind erstellen und verwalten.", ParentUI.SIZE_BODY))
	var grid := GridContainer.new()
	grid.name = "ToolGrid"
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	box.add_child(grid)

	var generator := _tool_tile("generator", "Aufgaben-Generator", "Eigene Aufgaben für jedes Fach erstellen – zum Beispiel Wörter aus der Schule.")
	var generator_body := generator.get_meta("body") as VBoxContainer
	generator_toggle = ParentUI.switch(TaskLibrary.is_enabled())
	generator_toggle.pressed.connect(_on_generator_toggle_pressed)
	var toggle_row := ParentUI.setting_row(generator_body, "Generator aktiv", "", generator_toggle)
	toggle_row.custom_minimum_size.y = 40
	generator_open_button = ParentUI.button("Generator öffnen", "primary")
	generator_open_button.pressed.connect(_on_generator_open_pressed)
	generator_body.add_child(generator_open_button)
	_tools_generator_hint = ParentUI.hint_label("", ParentUI.SIZE_SMALL)
	generator_body.add_child(_tools_generator_hint)
	grid.add_child(generator)

	var wimmel := _tool_tile("wimmel", "Wimmel-Werkstatt", "Eigene Fotos hochladen und daraus Such-Bilder bauen.")
	var wimmel_body := wimmel.get_meta("body") as VBoxContainer
	_wimmel_button = ParentUI.button("Werkstatt öffnen", "primary")
	_wimmel_button.pressed.connect(_show_wimmel_editor)
	wimmel_body.add_child(_wimmel_button)
	_wimmel_hint = ParentUI.hint_label("", ParentUI.SIZE_SMALL)
	wimmel_body.add_child(_wimmel_hint)
	grid.add_child(wimmel)

	var packs := _tool_tile("packs", "Zusatzinhalte", "Neue Aufgabenpakete importieren oder wieder entfernen.")
	var packs_button := ParentUI.button("Inhalte verwalten", "soft")
	packs_button.name = "InhalteButton"
	packs_button.pressed.connect(_show_content_packs)
	(packs.get_meta("body") as VBoxContainer).add_child(packs_button)
	grid.add_child(packs)

	var lessons := _tool_tile("lessons", "Meine Lektionen", "Selbst erstellte Lektionen ansehen und direkt starten.")
	var lessons_button := ParentUI.button("Lektionen ansehen", "soft")
	lessons_button.pressed.connect(_show_my_lessons)
	(lessons.get_meta("body") as VBoxContainer).add_child(lessons_button)
	grid.add_child(lessons)
	return scroll


func _tool_tile(icon_key: String, title: String, description: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = "%sTile" % icon_key.capitalize()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", ParentUI.card_style())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var icon_rect := ParentUI.icon(TOOL_ICONS.get(icon_key) as Texture2D, 76)
	icon_rect.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(icon_rect)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 8)
	row.add_child(body)
	body.add_child(ParentUI.title_label(title, ParentUI.SIZE_CARD_TITLE, FillTheme.TEAL_DEEP))
	body.add_child(ParentUI.hint_label(description))
	card.set_meta("body", body)
	return card


# --- Aktualisieren ------------------------------------------------------------

func _refresh() -> void:
	_refresh_audio()
	_refresh_children()
	subtitle_label.text = "Nur für Erwachsene · %s" % ("PIN-geschützt" if SaveManager.is_pin_set() else "ohne PIN")
	if _pin_pill_box != null:
		for child in _pin_pill_box.get_children():
			child.queue_free()
		var level: Dictionary = ParentUI.LEVELS["super"] if SaveManager.is_pin_set() else ParentUI.LEVELS["practice"]
		var pin_text := "Aktiv" if SaveManager.is_pin_set() else "Nicht gesetzt"
		_pin_pill_box.add_child(ParentUI.pill(pin_text, level["soft"] as Color, level["text"] as Color, ParentUI.SIZE_BODY))
	if toggle_button != null:
		toggle_button.set_on(SaveManager.is_minigames_enabled())
	if _autoplay_button != null:
		_autoplay_button.set_on(SaveManager.is_tts_autoplay())
	if _reduced_button != null:
		_reduced_button.set_on(SaveManager.is_reduced_motion())
	_refresh_break_select()
	var generator_enabled := TaskLibrary.is_enabled()
	if generator_toggle != null:
		generator_toggle.set_on(generator_enabled)
		generator_open_button.disabled = not generator_enabled
		_wimmel_button.disabled = not generator_enabled
		_tools_generator_hint.text = "Eigene Aufgaben bleiben gespeichert, auch wenn der Generator aus ist." if generator_enabled else "Zuerst einschalten, dann öffnen."
		_wimmel_hint.text = "" if generator_enabled else "Braucht den eingeschalteten Aufgaben-Generator."
		_wimmel_hint.visible = not generator_enabled
	if not generator_enabled:
		_close_generator()
	_refresh_neural_row()
	_refresh_fuehrerschein_card()


func _refresh_children() -> void:
	if _children_option == null:
		return
	var children := SaveManager.get_child_profiles()
	var active_id := SaveManager.get_active_child_id()
	var limit := SaveManager.get_child_limit()
	if _children_title != null:
		_children_title.text = "%s · %s" % [
			SaveManager.get_profile_name(),
			FuehrerscheinManager.get_grade_label(SaveManager.get_selected_grade())
		]
		_children_hint.text = "%d von %d Kindern angelegt" % [children.size(), limit]
		var limit_reached := children.size() >= limit
		_children_add_button.disabled = limit_reached
		_children_add_button.text = "Max. %d Kinder" % limit if limit_reached else "Kind hinzufügen"
		_children_delete_button.disabled = children.size() <= 1
		_children_delete_button.tooltip_text = "Mindestens ein Kind muss bleiben." if children.size() <= 1 else "Aktives Kind mit Rückfrage löschen"
		_profile_button.tooltip_text = "Profil von %s bearbeiten" % SaveManager.get_profile_name()
	var signature_parts: Array[String] = [active_id]
	for child in children:
		signature_parts.append("%s:%s:%s" % [
			str(child.get("id", "")), str(child.get("name", "")), str(child.get("grade", 0))
		])
	var signature := "|".join(signature_parts)
	if signature == _children_signature:
		return
	_children_signature = signature
	var selected := 0
	_children_option.clear()
	var index := 0
	for child in children:
		var child_id := str(child.get("id", ""))
		_children_option.add_item("%s · %s" % [
			str(child.get("name", "Kind")),
			FuehrerscheinManager.get_grade_label(int(child.get("grade", 0)))
		])
		_children_option.set_item_metadata(index, child_id)
		if child_id == active_id:
			selected = index
		index += 1
	_children_option.set_block_signals(true)
	_children_option.select(selected)
	_children_option.set_block_signals(false)


func _refresh_break_select() -> void:
	if _break_select == null:
		return
	var selected := 0
	match SaveManager.get_break_reminder_minutes():
		10: selected = 1
		15: selected = 2
		20: selected = 3
		30: selected = 4
	_break_select.set_block_signals(true)
	_break_select.select(selected)
	_break_select.set_block_signals(false)


func _refresh_audio() -> void:
	if music_slider == null:
		return
	music_slider.set_value_no_signal(SaveManager.get_music_volume())
	sfx_slider.set_value_no_signal(SaveManager.get_sfx_volume())
	media_slider.set_value_no_signal(SaveManager.get_media_volume())
	speech_slider.set_value_no_signal(SaveManager.get_tts_volume())
	music_value.text = _volume_text(music_slider.value)
	sfx_value.text = _volume_text(sfx_slider.value)
	media_value.text = _volume_text(media_slider.value)
	speech_value.text = _volume_text(speech_slider.value)


func _refresh_neural_row() -> void:
	if neural_button == null:
		return
	neural_button.set_on(SaveManager.is_neural_voice_enabled())
	if neural_hint == null:
		return
	if OS.has_feature("web"):
		neural_hint.text = "Browser-Stimme wird genutzt."
	elif TTSManager.is_piper_available():
		neural_hint.text = "Zusätzliche, deutlichere Stimme ist bereit."
	else:
		neural_hint.text = "Nicht installiert – die Systemstimme wird genutzt."


func _refresh_fuehrerschein_card() -> void:
	if _fs_card == null or _fs_hint == null:
		return
	var grade := SaveManager.get_selected_grade()
	_fs_hint.text = "Fortschritt für %s." % FuehrerscheinManager.get_grade_label(grade)
	for scheme_id in _fs_status_labels.keys():
		var scheme := FuehrerscheinManager.get_scheme(str(scheme_id))
		if scheme.is_empty():
			continue
		var level_grade := FuehrerscheinManager.get_level_grade(str(scheme_id), grade)
		var progress := FuehrerscheinManager.get_level_progress(str(scheme_id), level_grade)
		var completed := int(progress.get("completed", 0))
		var total := int(progress.get("total", 0))
		var parts: Array[String] = ["%d von %d Modulen" % [completed, total]]
		if bool(progress.get("certificate_issued", false)):
			parts.append("Zertifikat bereit")
		elif bool(progress.get("exam_passed", false)):
			parts.append("Prüfung bestanden")
		var label := _fs_status_labels[scheme_id] as Label
		if label != null:
			label.text = " · ".join(parts)
		var bar := _fs_bars.get(scheme_id) as ProgressBar
		if bar != null:
			bar.value = 0.0 if total <= 0 else 100.0 * float(completed) / float(total)


func _volume_text(value: float) -> String:
	return "%d %%" % int(round(value * 100.0))


# --- Kinder -------------------------------------------------------------------

func _on_child_selected(index: int) -> void:
	var child_id := str(_children_option.get_item_metadata(index))
	if child_id.is_empty() or child_id == SaveManager.get_active_child_id():
		return
	SFXManager.play_click()
	if not SaveManager.switch_child(child_id):
		_show_toast("Kind konnte nicht gewechselt werden.")
		return
	_refresh()
	_show_toast("Aktiv: %s" % SaveManager.get_profile_name())


func _on_add_child_pressed() -> void:
	var children := SaveManager.get_child_profiles()
	if children.size() >= SaveManager.get_child_limit():
		_show_toast("Maximal %d Kinder." % SaveManager.get_child_limit())
		return
	SFXManager.play_click()
	var new_id := SaveManager.add_child_profile(
		"Kind %d" % (children.size() + 1),
		"avatar_001",
		SaveManager.get_selected_grade()
	)
	if new_id.is_empty():
		_show_toast("Kind konnte nicht angelegt werden.")
		return
	_refresh()
	_show_profile_editor()


func _on_delete_child_pressed() -> void:
	var children := SaveManager.get_child_profiles()
	if children.size() <= 1:
		_show_toast("Mindestens ein Kind muss bleiben.")
		return
	SFXManager.play_click()
	_show_remove_child_confirm(SaveManager.get_active_child_id(), SaveManager.get_profile_name())


func _show_remove_child_confirm(child_id: String, child_name: String) -> void:
	if is_instance_valid(_remove_child_overlay):
		return
	_pending_remove_child_id = child_id
	_remove_child_overlay = Control.new()
	_remove_child_overlay.name = "RemoveChildOverlay"
	_remove_child_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_remove_child_overlay.z_index = 200
	add_child(_remove_child_overlay)
	var dimmer := ColorRect.new()
	dimmer.color = Color(0.03, 0.12, 0.15, 0.62)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_remove_child_overlay.add_child(dimmer)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_remove_child_overlay.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	var title := Label.new()
	title.text = "Kind löschen?"
	FillTheme.style_title(title, 25, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var message := Label.new()
	message.text = "Der komplette Spielstand von %s wird gelöscht – Fortschritt, Münzen, Sticker, Zertifikate, Analysen und Wiederholungen. Das kann nicht rückgängig gemacht werden." % child_name
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(message, 16, FillTheme.INK, false)
	box.add_child(message)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)
	var cancel := Button.new()
	cancel.text = "Abbrechen"
	cancel.custom_minimum_size = Vector2(150, 46)
	cancel.focus_mode = Control.FOCUS_ALL
	cancel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(cancel, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(cancel, 16, FillTheme.INK)
	cancel.pressed.connect(_close_remove_child_confirm)
	buttons.add_child(cancel)
	var confirm := Button.new()
	confirm.text = "Endgültig löschen"
	confirm.custom_minimum_size = Vector2(200, 46)
	confirm.focus_mode = Control.FOCUS_ALL
	confirm.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(confirm, FillTheme.ERROR, FillTheme.WHITE, 20)
	FillTheme.style_button_text(confirm, 16, FillTheme.WHITE)
	confirm.pressed.connect(_confirm_remove_child)
	buttons.add_child(confirm)


func _close_remove_child_confirm() -> void:
	if is_instance_valid(_remove_child_overlay):
		_remove_child_overlay.queue_free()
	_remove_child_overlay = null
	_pending_remove_child_id = ""


func _confirm_remove_child() -> void:
	var child_id := _pending_remove_child_id
	_close_remove_child_confirm()
	if child_id.is_empty():
		return
	var removed_name := ""
	for child in SaveManager.get_child_profiles():
		if str(child.get("id", "")) == child_id:
			removed_name = str(child.get("name", "Kind"))
			break
	if SaveManager.remove_child_profile(child_id):
		_refresh()
		_show_toast("%s wurde gelöscht." % (removed_name if not removed_name.is_empty() else "Kind"))
	else:
		_show_toast("Mindestens ein Kind muss bleiben.")


func _show_profile_editor() -> void:
	SFXManager.play_click()
	if is_instance_valid(_profile_overlay):
		return
	var overlay := PROFILE_SCENE.instantiate() as ProfileSetup
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	overlay.configure(true)
	overlay.completed.connect(_on_profile_saved)
	overlay.cancelled.connect(_close_profile_editor)
	_profile_overlay = overlay


func _on_profile_saved() -> void:
	_close_profile_editor()
	_children_signature = ""
	_refresh()
	if report != null:
		report.call("_request_rebuild")
	_show_toast("Profil gespeichert.")


func _close_profile_editor() -> void:
	if is_instance_valid(_profile_overlay):
		_profile_overlay.queue_free()
	_profile_overlay = null


# --- Einstellungen: Aktionen --------------------------------------------------

func _on_toggle_pressed() -> void:
	SFXManager.play_click()
	SaveManager.set_minigames_enabled(not SaveManager.is_minigames_enabled())
	_refresh()


func _on_reduced_motion_pressed() -> void:
	var enabled := not SaveManager.is_reduced_motion()
	SaveManager.set_reduced_motion(enabled)
	_reduced_button.set_on(enabled)
	SFXManager.play_click()
	_show_toast("Bewegung reduziert." if enabled else "Bewegung wieder eingeschaltet.")


func _on_autoplay_pressed() -> void:
	var enabled := not SaveManager.is_tts_autoplay()
	SaveManager.set_tts_autoplay(enabled)
	_autoplay_button.set_on(enabled)
	SFXManager.play_click()
	_show_toast("Aufgaben werden automatisch vorgelesen." if enabled else "Automatisches Vorlesen aus.")


func _on_break_selected(index: int) -> void:
	var values := [0, 10, 15, 20, 30]
	var minutes: int = values[clampi(index, 0, values.size() - 1)]
	SaveManager.set_break_reminder_minutes(minutes)
	BreakReminder.reset_timer()
	SFXManager.play_click()
	if minutes <= 0:
		_show_toast("Pausen-Erinnerung aus.")
	else:
		_show_toast("Pausen-Erinnerung nach %d Minuten." % minutes)


func _on_neural_pressed() -> void:
	SFXManager.play_click()
	var enabling := not SaveManager.is_neural_voice_enabled()
	if enabling and OS.get_name() == "Linux" and not TTSManager.is_piper_available():
		_show_toast("Die Zusatzstimme ist auf diesem Gerät nicht installiert. Die Systemstimme bleibt aktiv.")
		return
	SaveManager.set_neural_voice_enabled(enabling)
	TTSManager.refresh_neural_voice()
	_refresh()


func _on_music_volume_changed(value: float) -> void:
	MusicManager.set_volume(value)
	music_value.text = _volume_text(value)


func _on_sfx_volume_changed(value: float) -> void:
	SFXManager.set_volume(value)
	sfx_value.text = _volume_text(value)


func _on_sfx_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SFXManager.play_click()


func _on_media_volume_changed(value: float) -> void:
	SFXManager.set_media_volume(value)
	media_value.text = _volume_text(value)


func _on_media_drag_ended(value_changed: bool) -> void:
	if value_changed:
		AnimalSounds.play("hund")


func _on_speech_volume_changed(value: float) -> void:
	TTSManager.set_volume(value)
	speech_value.text = _volume_text(value)


func _on_speech_drag_ended(value_changed: bool) -> void:
	if value_changed:
		TTSManager.speak("Hallo! Ich bin Fill.", "de")


func _open_fuehrerschein(scheme_id: String) -> void:
	SFXManager.play_click()
	FuehrerscheinManager.active_scheme_id = scheme_id
	SceneTransition.change_scene(FuehrerscheinManager.get_view_scene_path())


func _on_reset_pressed() -> void:
	SFXManager.play_click()
	reset_overlay.visible = true
	reset_overlay.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(reset_overlay, "modulate:a", 1.0, 0.15)


func _hide_reset_overlay() -> void:
	SFXManager.play_click()
	reset_overlay.visible = false


func _on_reset_confirmed() -> void:
	SFXManager.play_success()
	SaveManager.reset_progress()
	reset_overlay.visible = false
	_refresh()
	_show_toast("Fortschritt wurde gelöscht.")


# --- Werkzeuge: Overlays ------------------------------------------------------

func _on_generator_toggle_pressed() -> void:
	SFXManager.play_click()
	var enabling := not TaskLibrary.is_enabled()
	TaskLibrary.set_enabled(enabling)
	if enabling:
		_show_toast("Aufgaben-Generator eingeschaltet.")
	else:
		_show_toast("Aufgaben-Generator aus. Eigene Aufgaben bleiben gespeichert.")
	_refresh()


func _on_generator_open_pressed() -> void:
	SFXManager.play_click()
	if not TaskLibrary.is_enabled():
		_show_toast("Bitte den Aufgaben-Generator zuerst einschalten.")
		return
	if is_instance_valid(_generator_overlay):
		return
	var overlay := TASK_GENERATOR_SCENE.instantiate() as Control
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	if overlay.has_signal("back_requested"):
		overlay.connect("back_requested", _close_generator)
	_generator_overlay = overlay


func _close_generator() -> void:
	if is_instance_valid(_generator_overlay):
		_generator_overlay.queue_free()
	_generator_overlay = null


func _show_wimmel_editor() -> void:
	SFXManager.play_click()
	if not TaskLibrary.is_enabled():
		_show_toast("Bitte den Aufgaben-Generator zuerst einschalten.")
		return
	if is_instance_valid(_wimmel_overlay):
		return
	var overlay := WIMMEL_EDITOR_SCENE.instantiate() as WimmelEditorView
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	overlay.closed.connect(_close_wimmel_editor)
	_wimmel_overlay = overlay


func _close_wimmel_editor() -> void:
	if is_instance_valid(_wimmel_overlay):
		_wimmel_overlay.queue_free()
	_wimmel_overlay = null


func _show_content_packs() -> void:
	SFXManager.play_click()
	if is_instance_valid(_content_packs_overlay):
		return
	var overlay: Variant = CONTENT_PACKS_SCENE.instantiate()
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	overlay.closed.connect(_close_content_packs)
	_content_packs_overlay = overlay


func _close_content_packs() -> void:
	if is_instance_valid(_content_packs_overlay):
		_content_packs_overlay.queue_free()
	_content_packs_overlay = null


func _show_my_lessons() -> void:
	SFXManager.play_click()
	if is_instance_valid(_lessons_overlay):
		return
	SceneTransition.run_wipe(_open_my_lessons_overlay)


func _open_my_lessons_overlay() -> void:
	if is_instance_valid(_lessons_overlay):
		return
	var view := MY_LESSONS_SCENE.instantiate() as MyLessonsView
	if view == null:
		return
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.z_index = 150
	view.setup({"include_disabled_parent": true, "parent_mode": true})
	view.back_requested.connect(_close_my_lessons)
	view.lesson_selected.connect(_on_my_lesson_selected)
	_lessons_overlay = view


func _close_my_lessons() -> void:
	if is_instance_valid(_lessons_overlay):
		_lessons_overlay.queue_free()
	_lessons_overlay = null


func _on_my_lesson_selected(entry: Dictionary) -> void:
	if not LessonLaunchManager.start_lesson(entry):
		_show_toast("Diese Lektion konnte nicht gestartet werden.")


func _show_credits() -> void:
	SFXManager.play_click()
	if is_instance_valid(_credits_overlay):
		return
	var overlay := CREDITS_SCENE.instantiate() as CreditsView
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	overlay.closed.connect(_close_credits)
	_credits_overlay = overlay


func _close_credits() -> void:
	if is_instance_valid(_credits_overlay):
		_credits_overlay.queue_free()
	_credits_overlay = null


# --- Allgemein ----------------------------------------------------------------

func _on_coins_changed(_coins: int) -> void:
	_refresh()


func _on_analytics_updated(_subject_id: String) -> void:
	_refresh()


func _on_back_pressed() -> void:
	SFXManager.play_click()
	back_requested.emit()


func _add_button_icon(button: Button, texture: Texture2D, inset: float) -> void:
	var icon := TextureRect.new()
	icon.name = "HomeIcon"
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = inset
	icon.offset_top = inset
	icon.offset_right = -inset
	icon.offset_bottom = -inset
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture = texture
	FillTheme.apply_icon_filter(icon, texture)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon)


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
	toast.position = Vector2((size.x - toast.size.x) * 0.5, size.y - toast.size.y - 28.0)
	toast.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(toast, "modulate:a", 1.0, 0.15)
	tween.tween_interval(2.0)
	tween.tween_property(toast, "modulate:a", 0.0, 0.35)
	tween.tween_callback(toast.queue_free)
