class_name StickerAlbum
extends Control

## Sticker-Album als selbst gebasteltes Stickerheft: Pappeinband mit
## Filzstift-Verzierung, Spiralbindung, Karopapier-Seiten, Überschriften auf
## Klebeband, Tonpapier-Reiter, Stempel und Kritzeleien.
##
## Blättern: Wischen, Eselsohren, Pfeile, Reiter oder Pfeiltasten. Neue
## Sticker liegen lose auf ihrem Platz und werden per Tippen eingeklebt
## (Konfetti, bei voller Seite Stempel und jubelnder Fill). Antippen eines
## Platzes öffnet einen Notizzettel: wie man den Sticker bekommt und wie weit
## man schon ist.
##
## Jede Grafik kann durch eine gezeichnete Datei ersetzt werden, siehe
## `StickerbookArt` und `assets/ui/stickerbook/README.md`.

signal back_requested

const Decor := preload("res://src/core_ui/stickerbook/StickerbookDecor.gd")
const CUT_SHADER := preload("res://assets/shaders/sticker_cut.gdshader")
const PAGE_SHADER := preload("res://assets/shaders/sticker_page.gdshader")
const COVER_SHADER := preload("res://assets/shaders/stickerbook_cover.gdshader")
const LOCK_ICON := preload("res://assets/ui/icon_lock.png")
const TROPHY_ART := preload("res://assets/ui/stickers/weekly_trophy.png")
const FILL_CHEER := preload("res://assets/mascot/fill_cheer.png")
const GRADE_LABELS := ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]
const GRADE_COLORS := [Color("#F6C945"), Color("#F28B6B"), Color("#6FC3DF"), Color("#7CC08A"), Color("#A595EC")]
const MASTERY_COLOR := Color("#F0A043")
const CODE_COLOR := Color("#8C8CE6")
const QUEST_COLOR := Color("#E07D96")
const HELP_COLOR := Color("#8ED8E8")
const PAPER_COLOR := Color("#FFFCF2")
const COVER_COLOR := Color("#C0935F")
const PRINT_COLOR := Color("#7A6446")
const STAMP_RED := Color("#C24E4E")
const STAMP_BLUE := Color("#3F6FB0")
const DOODLE_KINDS := ["star", "heart", "spiral", "sun", "flower", "arrow"]
const QUEST_SLOTS := 5
const FLIP_TIME := 0.17
const SWIPE_DISTANCE := 60.0

@onready var book: Control = $Book
@onready var footer: HBoxContainer = $Footer
@onready var prev_button: Button = $Footer/PrevButton
@onready var next_button: Button = $Footer/NextButton
@onready var page_label: Label = $Footer/PageLabel
@onready var back_button: Button = $Footer/BackButton

var _catalog: Array[Dictionary] = []
var _numbers: Dictionary = {}
var _pages: Array[Dictionary] = []
var _spread := 0
var _left_page: Control
var _right_page: Control
var _page_layer: Control
var _note: Control
var _flipping := false
var _glue_running := 0
var _refresh_pending := false
var _celebrate_page := -1
var _touch_active := false
var _touch_start := Vector2.ZERO
var _swiped := false
var _left_rect := Rect2()
var _right_rect := Rect2()
var _book_rect := Rect2()
var _materials: Dictionary = {}
var _layout_queued := false


func _ready() -> void:
	theme = FillTheme.get_theme()
	for button in [prev_button, next_button]:
		_paper_button(button, FillTheme.LEMON)
		FillTheme.style_button_text(button, 30, FillTheme.TEAL_DEEP)
	prev_button.accessibility_name = "Vorherige Seite"
	next_button.accessibility_name = "Nächste Seite"
	prev_button.tooltip_text = "Zurückblättern"
	next_button.tooltip_text = "Weiterblättern"
	FillTheme.style_label(page_label, 16, Color("#FFF4D6"), true)
	_paper_button(back_button, Color("#FFFCF2"))
	FillTheme.style_button_text(back_button, 18, FillTheme.INK)
	prev_button.pressed.connect(func() -> void: _flip_by(-1))
	next_button.pressed.connect(func() -> void: _flip_by(1))
	back_button.pressed.connect(func() -> void: back_requested.emit())
	RewardManager.rewards_changed.connect(_on_rewards_changed)
	resized.connect(_queue_layout)
	_load_catalog()
	_spread = _first_new_spread()
	_render()


func _paper_button(button: Button, color: Color) -> void:
	var normal := FillTheme.rounded_style(color, 18, 14, 6)
	normal.border_color = Color(PRINT_COLOR, 0.7)
	normal.set_border_width_all(2)
	normal.shadow_color = Color(0, 0, 0, 0.25)
	normal.shadow_size = 4
	normal.shadow_offset = Vector2(1, 3)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = color.lightened(0.12)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = color.darkened(0.08)
	pressed.shadow_offset = Vector2(0, 1)
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#D8CFBF")
	disabled.border_color = Color(PRINT_COLOR, 0.3)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", FillTheme.focus_style(18))


# --- Öffentliche Helfer (auch für Tests) -------------------------------------

func current_spread() -> int:
	return _spread


func spread_count() -> int:
	return int(ceil(_pages.size() / 2.0))


func is_flipping() -> bool:
	return _flipping


func is_note_open() -> bool:
	return is_instance_valid(_note)


func go_to_spread(index: int) -> void:
	_flip_to(clampi(index, 0, spread_count() - 1))


func spread_of_chapter(kind: String, grade: int = -1) -> int:
	for index in _pages.size():
		var page := _pages[index]
		if str(page.get("kind", "")) == kind and (grade < 0 or int(page.get("grade", -1)) == grade):
			return int(index / 2)
	return -1


# --- Daten -------------------------------------------------------------------

func _load_catalog() -> void:
	_catalog = RewardManager.get_catalog()
	_pages.clear()
	_pages.append({"kind": "title"})
	for grade in range(5):
		if not _entries("subject_grade", grade).is_empty():
			_pages.append({"kind": "grade", "grade": grade, "title": GRADE_LABELS[grade], "color": GRADE_COLORS[grade], "tab": str(grade) if grade > 0 else "V"})
	if not _entries("mastery").is_empty():
		_pages.append({"kind": "mastery", "title": "Meister-Sticker", "color": MASTERY_COLOR, "tab_art": "res://assets/ui/stickers/mastery_math.png"})
	if not _entries("code_stars").is_empty():
		_pages.append({"kind": "code_stars", "title": "Code-Sterne", "color": CODE_COLOR, "tab_art": "res://assets/ui/stickers/code_stars_k1.png"})
	_pages.append({"kind": "quest", "title": "Wochen-Trophäen", "color": QUEST_COLOR, "tab_art": "res://assets/ui/stickers/weekly_trophy.png"})
	_pages.append({"kind": "help", "title": "So sammelst du Sticker"})
	if _pages.size() % 2 == 1:
		_pages.append({"kind": "notes"})
	# Klebeplätze in Seitenreihenfolge durchnummerieren, wie in einem Album.
	_numbers.clear()
	for page in _pages:
		if str(page.get("kind", "")) == "quest":
			continue
		for entry in _page_entries(page):
			_numbers[str(entry.get("id", ""))] = _numbers.size() + 1


func _entries(kind: String, grade: int = -1) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in _catalog:
		if str(entry.get("kind", "")) != kind:
			continue
		if grade >= 0 and int(entry.get("grade", -1)) != grade:
			continue
		result.append(entry)
	return result


func _catalog_entry(kind: String, grade: int) -> Dictionary:
	for entry in _catalog:
		if str(entry.get("kind", "")) == kind and int(entry.get("grade", -1)) == grade:
			return entry
	return {}


func _catalog_by_id(sticker_id: String) -> Dictionary:
	for entry in _catalog:
		if str(entry.get("id", "")) == sticker_id:
			return entry
	return {}


func _page_entries(page: Dictionary) -> Array[Dictionary]:
	match str(page.get("kind", "")):
		"grade":
			var result := _entries("subject_grade", int(page.get("grade", 0)))
			var medal := _catalog_entry("grade", int(page.get("grade", 0)))
			if not medal.is_empty():
				result.append(medal)
			return result
		"mastery":
			return _entries("mastery")
		"code_stars":
			return _entries("code_stars")
		"quest":
			return RewardManager.get_quest_stickers()
	return []


func _is_new(sticker_id: String) -> bool:
	if not RewardManager.has_sticker(sticker_id):
		return false
	return not bool(_saved_sticker(sticker_id).get("seen", true))


func _page_has_new(page: Dictionary) -> bool:
	for entry in _page_entries(page):
		if _is_new(str(entry.get("id", ""))):
			return true
	return false


## Seite voll = alle Plätze gesammelt und eingeklebt (Wochen-Trophäen zählen nicht).
func _page_complete(page: Dictionary, ignore_new_id: String = "") -> bool:
	if str(page.get("kind", "")) == "quest":
		return false
	var entries := _page_entries(page)
	if entries.is_empty():
		return false
	for entry in entries:
		var sticker_id := str(entry.get("id", ""))
		if not RewardManager.has_sticker(sticker_id):
			return false
		if sticker_id != ignore_new_id and _is_new(sticker_id):
			return false
	return true


func _first_new_spread() -> int:
	for index in _pages.size():
		if _page_has_new(_pages[index]):
			return int(index / 2)
	return 0


func _saved_sticker(sticker_id: String) -> Dictionary:
	var stickers: Dictionary = SaveManager.get_root("stickers", {})
	var entry: Variant = stickers.get(sticker_id, null)
	return (entry as Dictionary).duplicate(true) if entry is Dictionary else {}


## Fach-Sticker der aktuellen Klasse, dem am wenigsten fehlt.
func _closest_sticker() -> Dictionary:
	var grade := clampi(SaveManager.get_selected_grade(), 0, 4)
	var best: Dictionary = {}
	var best_left := 1 << 30
	for entry in _entries("subject_grade", grade):
		var sticker_id := str(entry.get("id", ""))
		if RewardManager.has_sticker(sticker_id):
			continue
		var progress := RewardManager.get_sticker_progress(sticker_id)
		var total := int(progress.get("total", 0))
		var left := total - int(progress.get("done", 0))
		if total <= 0 or left <= 0:
			continue
		if left < best_left:
			best_left = left
			best = entry.duplicate()
			best["left"] = left
	return best


# --- Aufbau ------------------------------------------------------------------

func _queue_layout() -> void:
	if _layout_queued:
		return
	_layout_queued = true
	call_deferred("_deferred_layout")


func _deferred_layout() -> void:
	_layout_queued = false
	if not _flipping:
		_render()


func _on_rewards_changed() -> void:
	if _glue_running > 0 or _flipping:
		_refresh_pending = true
		return
	call_deferred("_render")


func _render() -> void:
	if book == null or size.x < 10.0:
		return
	for child in book.get_children():
		book.remove_child(child)
		child.queue_free()
	_compute_rects()
	_build_cover()
	_page_layer = Control.new()
	_page_layer.name = "Pages"
	_page_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	book.add_child(_page_layer)
	_left_page = _make_page(_spread * 2, true)
	_right_page = _make_page(_spread * 2 + 1, false)
	_page_layer.add_child(_left_page)
	_page_layer.add_child(_right_page)
	_build_spine()
	_update_footer()


func _compute_rects() -> void:
	var footer_h := 76.0
	var book_h := clampf(size.y - footer_h - 26.0, 420.0, 640.0)
	var book_w := clampf(minf(size.x - 120.0, book_h * 1.86), 760.0, 1200.0)
	var top := maxf(10.0, (size.y - footer_h - book_h) * 0.5)
	var left := (size.x - book_w) * 0.5 - 16.0
	_book_rect = Rect2(left, top, book_w, book_h)
	book.position = Vector2.ZERO
	book.size = size
	var margin := 16.0
	var gap := 10.0
	var page_w := book_w * 0.5 - margin - gap
	var page_h := book_h - margin * 2.0
	_left_rect = Rect2(left + margin, top + margin, page_w, page_h)
	_right_rect = Rect2(left + book_w * 0.5 + gap, top + margin, page_w, page_h)
	footer.position = Vector2(_book_rect.position.x, _book_rect.end.y + 10.0)
	footer.size = Vector2(_book_rect.size.x, 54.0)


func _build_cover() -> void:
	var custom := StickerbookArt.custom("cover")
	var cover: Control
	if custom != null:
		var image := TextureRect.new()
		image.texture = custom
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_SCALE
		cover = image
	else:
		var board := ColorRect.new()
		board.color = COVER_COLOR
		var material := ShaderMaterial.new()
		material.shader = COVER_SHADER
		material.set_shader_parameter("cover_size", _book_rect.size)
		board.material = material
		cover = board
	cover.name = "Cover"
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Schatten unter dem Buch.
	var shadow := Panel.new()
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shadow_style := FillTheme.rounded_style(Color(0, 0, 0, 0.0), 24, 0, 0)
	shadow_style.shadow_color = Color(0, 0, 0, 0.4)
	shadow_style.shadow_size = 20
	shadow_style.shadow_offset = Vector2(0, 10)
	shadow.add_theme_stylebox_override("panel", shadow_style)
	_place(shadow, _book_rect.grow(-4.0))
	book.add_child(shadow)
	_place(cover, _book_rect)
	book.add_child(cover)
	if custom == null:
		var doodle := Decor.CoverDoodle.new()
		doodle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_place(doodle, _book_rect)
		book.add_child(doodle)
	_build_tabs()
	# Seitenstapel: leicht versetzte Papierkanten geben dem Heft Dicke.
	for step in [2, 1]:
		var offset := float(step) * 3.0
		for left_side in [true, false]:
			var rect := _left_rect if left_side else _right_rect
			var edge := ColorRect.new()
			edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
			edge.color = PAPER_COLOR.darkened(0.07 * step)
			var grown := Rect2(rect.position + Vector2(-offset if left_side else 0.0, 0.0), rect.size + Vector2(offset, offset))
			_place(edge, grown)
			book.add_child(edge)


func _build_tabs() -> void:
	var chapters: Array[int] = []
	for index in _pages.size():
		if _pages[index].has("color") and str(_pages[index].get("kind", "")) != "help":
			chapters.append(index)
	if chapters.is_empty():
		return
	var gap := 6.0
	var tab_h := minf(58.0, (_book_rect.size.y - 40.0) / chapters.size() - gap)
	var y := _book_rect.position.y + 20.0
	for page_index in chapters:
		var page := _pages[page_index]
		var active := int(page_index / 2) == _spread
		var out := 40.0 if active else 31.0
		var tab := Button.new()
		tab.name = "Tab_%d" % page_index
		tab.focus_mode = Control.FOCUS_ALL
		tab.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tab.tooltip_text = str(page.get("title", ""))
		tab.accessibility_name = "Zu %s blättern" % str(page.get("title", ""))
		for state in ["normal", "hover", "pressed", "disabled"]:
			tab.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		tab.add_theme_stylebox_override("focus", FillTheme.focus_style(12))
		_place(tab, Rect2(_book_rect.end.x - 22.0, y, 22.0 + out, tab_h))
		tab.pressed.connect(_on_tab_pressed.bind(page_index))
		var paper := Decor.PaperTab.new()
		paper.color = page.get("color", FillTheme.LEMON)
		paper.active = active
		paper.seed_value = page_index * 17
		paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tab.add_child(paper)
		if page.has("tab_art"):
			var icon := TextureRect.new()
			icon.texture = load(str(page["tab_art"])) as Texture2D
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon.position = Vector2(22.0, (tab_h - 30.0) * 0.5)
			icon.size = Vector2(out - 6.0, 30.0)
			tab.add_child(icon)
		else:
			var text := Label.new()
			text.text = str(page.get("tab", ""))
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			text.mouse_filter = Control.MOUSE_FILTER_IGNORE
			text.add_theme_font_override("font", FillTheme.display_font())
			text.add_theme_font_size_override("font_size", 21)
			text.add_theme_color_override("font_color", PaperDraw.INK)
			text.position = Vector2(22.0, 0.0)
			text.size = Vector2(out - 4.0, tab_h)
			tab.add_child(text)
		if _page_has_new(page):
			var dot := Decor.Doodle.new()
			dot.kind = "star"
			dot.color = Color("#E9A400")
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.position = Vector2(22.0 + out - 16.0, -6.0)
			dot.size = Vector2(20, 20)
			tab.add_child(dot)
		elif _page_complete(page):
			var heart := Decor.Doodle.new()
			heart.kind = "heart"
			heart.color = STAMP_RED
			heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
			heart.position = Vector2(22.0 + out - 15.0, -5.0)
			heart.size = Vector2(18, 18)
			tab.add_child(heart)
		book.add_child(tab)
		y += tab_h + gap


func _build_spine() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	gradient.colors = PackedColorArray([Color(0.2, 0.14, 0.05, 0.0), Color(0.2, 0.14, 0.05, 0.22), Color(0.2, 0.14, 0.05, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 64
	texture.height = 4
	var shade := TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mid := (_left_rect.end.x + _right_rect.position.x) * 0.5
	_place(shade, Rect2(mid - 30.0, _right_rect.position.y, 60.0, _right_rect.size.y))
	book.add_child(shade)
	var spiral := Decor.Spiral.new()
	spiral.name = "Spiral"
	spiral.rings = clampi(int(_right_rect.size.y / 42.0), 8, 16)
	spiral.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(spiral, Rect2(mid - 30.0, _right_rect.position.y + 8.0, 60.0, _right_rect.size.y - 16.0))
	book.add_child(spiral)


func _place(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size


func _page_material(left_side: bool, page_size: Vector2) -> ShaderMaterial:
	var key := "left" if left_side else "right"
	var material: ShaderMaterial = _materials.get(key, null)
	if material == null:
		material = ShaderMaterial.new()
		material.shader = PAGE_SHADER
		material.set_shader_parameter("spine_side", 1.0 if left_side else -1.0)
		_materials[key] = material
	material.set_shader_parameter("page_size", page_size)
	return material


func _cut_material(loose: bool, shine: bool, holo: bool = false) -> ShaderMaterial:
	var key := "cut_%s_%s_%s" % [loose, shine, holo]
	var material: ShaderMaterial = _materials.get(key, null)
	if material == null:
		material = ShaderMaterial.new()
		material.shader = CUT_SHADER
		material.set_shader_parameter("shine", 1.0 if shine else 0.0)
		material.set_shader_parameter("holo", 1.0 if holo else 0.0)
		if loose:
			material.set_shader_parameter("shadow_offset", Vector2(0.03, 0.05))
			material.set_shader_parameter("shadow_color", Color(0.25, 0.18, 0.08, 0.38))
		_materials[key] = material
	return material


# --- Seiten ------------------------------------------------------------------

func _make_page(index: int, left_side: bool) -> Control:
	var rect := _left_rect if left_side else _right_rect
	var custom := StickerbookArt.custom("page_left" if left_side else "page_right")
	var page: Control
	if custom != null:
		var image := TextureRect.new()
		image.texture = custom
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_SCALE
		page = image
	else:
		var paper := ColorRect.new()
		paper.color = PAPER_COLOR
		paper.material = _page_material(left_side, rect.size)
		page = paper
	page.name = "Page_%d" % index
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(page, rect)
	page.set_meta("page_index", index)
	var data: Dictionary = _pages[index] if index < _pages.size() else {"kind": "notes"}
	_add_doodles(page, index, data, rect.size, left_side)
	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28 if left_side else 34)
	margin.add_theme_constant_override("margin_right", 34 if left_side else 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 30)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(box)
	var inner := rect.size - Vector2(62.0, 50.0)
	match str(data.get("kind", "")):
		"title":
			_fill_title_page(box, inner)
		"grade":
			_fill_grade_page(box, data, inner)
		"mastery":
			_fill_collection_page(box, data, inner, 3, "Sammle alle Fach-Sticker eines Fachs von der Vorschule bis Klasse 4.")
		"code_stars":
			_fill_collection_page(box, data, inner, 2, "Hole in jedem Code-Abschnitt einer Klasse mindestens 25 von 30 Sternen.")
		"quest":
			_fill_quest_page(box, data, inner)
		"help":
			_fill_help_page(box, inner)
	if _page_complete(data):
		page.add_child(_complete_stamp(rect.size, index))
	if index > 0 and str(data.get("kind", "")) != "notes":
		var number := Label.new()
		number.text = "– %d –" % index
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_label(number, 12, PRINT_COLOR, false)
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.position = Vector2(0, rect.size.y - 26.0)
		number.size = Vector2(rect.size.x, 18.0)
		page.add_child(number)
	var spread := int(index / 2)
	if left_side and spread > 0:
		page.add_child(_dog_ear(true, rect.size))
	elif not left_side and spread < spread_count() - 1:
		page.add_child(_dog_ear(false, rect.size))
	return page


## Zwei Kritzeleien pro Seite an festen, freien Stellen (unten außen, oben).
func _add_doodles(page: Control, index: int, data: Dictionary, page_size: Vector2, left_side: bool) -> void:
	var color: Color = data.get("color", GRADE_COLORS[index % GRADE_COLORS.size()])
	var spots: Array[Rect2] = []
	var outer_x := 8.0 if left_side else page_size.x - 52.0
	match str(data.get("kind", "")):
		"title":
			spots = [Rect2(34, 36, 40, 40), Rect2(page_size.x - 84, page_size.y * 0.42, 46, 46), Rect2(40, page_size.y - 90, 44, 44)]
		"help", "notes":
			spots = [Rect2(outer_x, page_size.y - 100, 44, 44)]
		_:
			spots = [Rect2(outer_x, page_size.y - 96, 40, 40)]
	for spot_index in spots.size():
		var doodle := Decor.Doodle.new()
		doodle.kind = DOODLE_KINDS[(index * 2 + spot_index) % DOODLE_KINDS.size()]
		doodle.color = color.darkened(0.15) if spot_index % 2 == 0 else GRADE_COLORS[(index + spot_index + 2) % GRADE_COLORS.size()].darkened(0.2)
		doodle.seed_value = index * 13 + spot_index
		doodle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_place(doodle, spots[spot_index])
		doodle.pivot_offset = spots[spot_index].size * 0.5
		doodle.rotation_degrees = float((index * 37 + spot_index * 53) % 30) - 15.0
		page.add_child(doodle)


func _complete_stamp(page_size: Vector2, index: int) -> Control:
	var stamp := Decor.Stamp.new()
	stamp.name = "CompleteStamp"
	stamp.lines = ["Seite", "voll!"]
	stamp.color = STAMP_RED
	stamp.seed_value = index * 5 + 2
	stamp.use_custom = true
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := clampf(page_size.x * 0.19, 74.0, 104.0)
	stamp.size = Vector2(s, s)
	stamp.position = Vector2(page_size.x - s - 18.0, 8.0)
	stamp.pivot_offset = stamp.size * 0.5
	stamp.rotation_degrees = 14.0
	return stamp


func _dog_ear(left_side: bool, page_size: Vector2) -> Button:
	var corner := Button.new()
	corner.name = "PrevCorner" if left_side else "NextCorner"
	corner.flat = true
	corner.focus_mode = Control.FOCUS_NONE
	corner.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	corner.tooltip_text = "Zurückblättern" if left_side else "Weiterblättern"
	for state in ["normal", "hover", "pressed", "focus"]:
		corner.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var s := 46.0
	corner.size = Vector2(s, s)
	corner.position = Vector2(0.0 if left_side else page_size.x - s, page_size.y - s)
	var fold := Decor.Fold.new()
	fold.left_side = left_side
	fold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fold.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	corner.add_child(fold)
	corner.pressed.connect(func() -> void: _flip_by(-1 if left_side else 1))
	return corner


func _header(box: VBoxContainer, title: String, progress: String, color: Color, seed_value: int) -> void:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.custom_minimum_size = Vector2(0, 50)
	box.add_child(row)
	var tape := Decor.TapeTitle.new()
	tape.color = color
	tape.seed_value = seed_value
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tape.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tape.rotation_degrees = -1.8 if seed_value % 2 == 0 else 1.2
	row.add_child(tape)
	var label := Label.new()
	label.text = title
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(label, 24, PaperDraw.INK)
	tape.add_child(label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(spacer)
	if not progress.is_empty():
		var stamp := Decor.Stamp.new()
		stamp.lines = [progress]
		stamp.color = STAMP_BLUE
		stamp.seed_value = seed_value + 9
		stamp.custom_minimum_size = Vector2(60, 60)
		stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stamp.pivot_offset = Vector2(30, 30)
		stamp.rotation_degrees = -8.0
		row.add_child(stamp)


func _slot_size(inner: Vector2, columns: int, rows: int, extra_h: float) -> float:
	var by_width := (inner.x - (columns - 1) * 14.0) / columns
	var by_height := (inner.y - 56.0 - extra_h - rows * 14.0) / (rows * 1.16)
	return clampf(minf(minf(by_width, by_height), 146.0), 64.0, 146.0)


func _grid(box: VBoxContainer, columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 12)
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(grid)
	return grid


func _earned_count(entries: Array[Dictionary]) -> int:
	var earned := 0
	for entry in entries:
		if RewardManager.has_sticker(str(entry.get("id", ""))):
			earned += 1
	return earned


func _hint_label(text: String) -> Label:
	var hint := Label.new()
	hint.text = text
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(hint, 13, PRINT_COLOR, false)
	return hint


func _fill_grade_page(box: VBoxContainer, page: Dictionary, inner: Vector2) -> void:
	var grade := int(page.get("grade", 0))
	var entries := _entries("subject_grade", grade)
	var medal := _catalog_entry("grade", grade)
	var all_entries: Array[Dictionary] = entries.duplicate()
	if not medal.is_empty():
		all_entries.append(medal)
	var progress := "" if _page_complete(page) else "%d/%d" % [_earned_count(all_entries), all_entries.size()]
	_header(box, str(page.get("title", "")), progress, page.get("color", FillTheme.LEMON), grade * 3 + 1)
	var columns := 3
	var rows := int(ceil(entries.size() / float(columns)))
	var s := _slot_size(inner, columns, rows, 112.0)
	var grid := _grid(box, columns)
	for entry in entries:
		grid.add_child(_slot(entry, s, true, page.get("color", FillTheme.LEMON)))
	if medal.is_empty():
		return
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(row)
	var medal_size := clampf(minf(s * 0.82, inner.y - 56.0 - rows * (s * 1.16 + 12.0) - 4.0), 64.0, 116.0)
	var medal_slot := _slot(medal, medal_size, false, page.get("color", FillTheme.LEMON))
	medal_slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(medal_slot)
	var text := VBoxContainer.new()
	text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text.custom_minimum_size = Vector2(minf(240.0, inner.x - medal_size - 20.0), 0)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(text)
	var earned := RewardManager.has_sticker(str(medal.get("id", "")))
	var title := Label.new()
	title.text = "Klassen-Sticker"
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(title, 18, PaperDraw.INK if earned else PRINT_COLOR)
	text.add_child(title)
	text.add_child(_hint_label(("Geschafft am %s" % _date_label(_saved_sticker(str(medal.get("id", ""))))) if earned else "Sammle alle Fach-Sticker dieser Seite."))


func _fill_collection_page(box: VBoxContainer, page: Dictionary, inner: Vector2, columns: int, hint_text: String) -> void:
	var entries := _page_entries(page)
	var progress := "" if _page_complete(page) else "%d/%d" % [_earned_count(entries), entries.size()]
	_header(box, str(page.get("title", "")), progress, page.get("color", FillTheme.LEMON), columns * 7)
	box.add_child(_hint_label(hint_text))
	var rows := int(ceil(entries.size() / float(columns)))
	var s := _slot_size(inner, columns, rows, 44.0)
	var grid := _grid(box, columns)
	for entry in entries:
		grid.add_child(_slot(entry, s, true, page.get("color", FillTheme.LEMON)))


func _fill_quest_page(box: VBoxContainer, page: Dictionary, inner: Vector2) -> void:
	var quests := RewardManager.get_quest_stickers()
	var quest := RewardManager.get_weekly_quest()
	var sections := mini(int(quest.get("sections", 0)), RewardManager.QUEST_TARGET)
	_header(box, str(page.get("title", "")), "%d" % quests.size(), page.get("color", FillTheme.LEMON), 23)
	if bool(quest.get("rewarded", false)):
		box.add_child(_hint_label("Diese Woche geschafft! Nächste Woche gibt es eine neue Trophäe."))
	else:
		box.add_child(_hint_label("Diese Woche: %d von %d Abschnitten. Schaffe %d Abschnitte in einer Woche für eine Trophäe." % [sections, RewardManager.QUEST_TARGET, RewardManager.QUEST_TARGET]))
	var s := _slot_size(inner, 3, 2, 70.0)
	var grid := _grid(box, 3)
	var shown := mini(quests.size(), QUEST_SLOTS)
	for index in shown:
		var sticker := quests[index]
		var entry := {"id": str(sticker.get("id", "")), "title": "Wochen-Trophäe", "short_title": _date_label(sticker), "kind": "quest", "rarity": "legendary", "art": str(sticker.get("art", ""))}
		grid.add_child(_slot(entry, s, true, QUEST_COLOR))
	if not bool(quest.get("rewarded", false)):
		var next_entry := {"id": "", "title": "Wochen-Trophäe", "short_title": "%d/%d" % [sections, RewardManager.QUEST_TARGET], "kind": "quest", "art": RewardManager.weekly_trophy_art(int(quest.get("week", 0)))}
		grid.add_child(_slot(next_entry, s, true, QUEST_COLOR))
	if quests.size() > shown:
		var more := _hint_label("… und %d ältere Wochen-Trophäen" % (quests.size() - shown))
		more.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(more)


func _fill_title_page(box: VBoxContainer, inner: Vector2) -> void:
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	var banner := StickerbookArt.custom("title_banner")
	if banner != null:
		var image := TextureRect.new()
		image.texture = banner
		image.custom_minimum_size = Vector2(0, 74)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(image)
	else:
		var holder := CenterContainer.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(holder)
		var tape := Decor.TapeTitle.new()
		tape.color = GRADE_COLORS[0]
		tape.seed_value = 77
		tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tape.rotation_degrees = -2.0
		holder.add_child(tape)
		var title := Label.new()
		title.text = "Mein Stickerbuch"
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(title, 32 if inner.x > 380.0 else 26, PaperDraw.INK)
		tape.add_child(title)
	var name := SaveManager.get_profile_name().strip_edges()
	if not name.is_empty():
		var owner := Label.new()
		owner.text = "von %s" % name
		owner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		owner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_label(owner, 20, PRINT_COLOR, true)
		box.add_child(owner)
	# Foto des Kindes, mit zwei Klebestreifen eingeklebt.
	var photo_size := clampf(inner.y * 0.3, 100.0, 160.0)
	var photo_holder := CenterContainer.new()
	photo_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo_holder.custom_minimum_size = Vector2(0, photo_size + 22.0)
	box.add_child(photo_holder)
	# Fester Rahmen (kein Container), damit die Klebestreifen frei liegen.
	var photo_frame := Control.new()
	photo_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo_frame.custom_minimum_size = Vector2(photo_size, photo_size + 17.0)
	photo_holder.add_child(photo_frame)
	var photo := PanelContainer.new()
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var photo_style := FillTheme.rounded_style(FillTheme.WHITE, 3, 9, 9)
	photo_style.content_margin_bottom = 26
	photo_style.shadow_color = Color(0.3, 0.2, 0.1, 0.25)
	photo_style.shadow_size = 6
	photo_style.shadow_offset = Vector2(2, 4)
	photo.add_theme_stylebox_override("panel", photo_style)
	photo.custom_minimum_size = Vector2(photo_size, photo_size + 17.0)
	photo.pivot_offset = Vector2(photo_size, photo_size + 17.0) * 0.5
	photo.size = Vector2(photo_size, photo_size + 17.0)
	photo.rotation_degrees = -3.0
	photo_frame.add_child(photo)
	var avatar_bg := ColorRect.new()
	avatar_bg.color = FillTheme.SOFT_TEAL
	avatar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo.add_child(avatar_bg)
	var avatar := TextureRect.new()
	avatar.texture = AvatarComposer.texture_for_profile(SaveManager.get_profile())
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	avatar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	avatar_bg.add_child(avatar)
	for corner in [Vector2(-14.0, -6.0), Vector2(photo_size - 40.0, -6.0)]:
		var tape_piece := Decor.TapeStrip.new()
		tape_piece.color = GRADE_COLORS[2] if corner.x < 0.0 else GRADE_COLORS[1]
		tape_piece.seed_value = int(corner.x) + 50
		tape_piece.variant = 2 if corner.x < 0.0 else 1
		tape_piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tape_piece.size = Vector2(54, 18)
		tape_piece.position = corner
		tape_piece.pivot_offset = tape_piece.size * 0.5
		tape_piece.rotation_degrees = -32.0 if corner.x < 0.0 else 30.0
		photo_frame.add_child(tape_piece)
	var count := RewardManager.get_sticker_count()
	var total := RewardManager.get_total_sticker_count()
	var progress_text := Label.new()
	progress_text.text = "%d von %d Stickern gesammelt" % [count, total]
	progress_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(progress_text, 17, PaperDraw.INK, true)
	box.add_child(progress_text)
	var bar := Decor.CrayonBar.new()
	bar.name = "Progress"
	bar.fraction = float(count) / float(maxi(total, 1))
	bar.color = GRADE_COLORS[3].darkened(0.1)
	bar.custom_minimum_size = Vector2(minf(320.0, inner.x - 40.0), 22)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(bar)
	var new_count := RewardManager.get_new_sticker_count()
	var hint := Label.new()
	hint.name = "NewHint"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if new_count > 0:
		hint.text = ("1 neuer Sticker wartet! Tippe ihn an, dann klebst du ihn ein." if new_count == 1 else "%d neue Sticker warten! Tippe sie an, dann klebst du sie ein." % new_count)
		FillTheme.style_label(hint, 15, Color("#B26A00"), true)
		box.add_child(hint)
	else:
		var closest := _closest_sticker()
		if not closest.is_empty():
			var left := int(closest.get("left", 0))
			var unit := "Abschnitt" if left == 1 else "Abschnitte"
			if left <= 2:
				hint.text = "Fast geschafft: Noch %d %s bis zum Sticker „%s“!" % [left, unit, str(closest.get("short_title", ""))]
			else:
				hint.text = "Nächster Sticker: Noch %d %s bis „%s“." % [left, unit, str(closest.get("short_title", ""))]
			FillTheme.style_label(hint, 14, STAMP_BLUE, true)
		else:
			hint.text = "Blättere um und sieh dir deine Sticker an."
			FillTheme.style_label(hint, 14, PRINT_COLOR, false)
		box.add_child(hint)


func _fill_help_page(box: VBoxContainer, inner: Vector2) -> void:
	_header(box, "So sammelst du Sticker", "", HELP_COLOR, 41)
	var rows := [
		["res://assets/ui/stickers/set_math_k1.png", "Fach-Sticker", "Schaffe alle Abschnitte eines Fachs in einer Klasse."],
		["res://assets/ui/stickers/grade_k1.png", "Klassen-Sticker", "Sammle alle Fach-Sticker einer Klasse."],
		["res://assets/ui/stickers/mastery_math.png", "Meister-Sticker", "Sammle die Fach-Sticker eines Fachs in allen Klassen."],
		["res://assets/ui/stickers/code_stars_k1.png", "Code-Sterne", "Hole viele Sterne in den Code-Abschnitten einer Klasse."],
		["res://assets/ui/stickers/weekly_trophy.png", "Wochen-Trophäe", "Schaffe %d Abschnitte in einer Woche." % RewardManager.QUEST_TARGET],
	]
	var icon_size := clampf((inner.y - 80.0) / rows.size() - 10.0, 40.0, 66.0)
	for row_data in rows:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(row)
		var icon := TextureRect.new()
		icon.texture = StickerbookArt.sticker_texture({"id": str(row_data[0]).get_file().get_basename(), "art": str(row_data[0])}, LOCK_ICON)
		icon.custom_minimum_size = Vector2(icon_size, icon_size)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		icon.material = _cut_material(false, false)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		text.add_theme_constant_override("separation", 0)
		text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(text)
		var title := Label.new()
		title.text = str(row_data[1])
		title.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_label(title, 15, PaperDraw.INK, true)
		text.add_child(title)
		text.add_child(_hint_label(str(row_data[2])))
	box.add_child(_hint_label("Tipp: Tippe auf einen leeren Platz – dann siehst du, wie weit du schon bist."))


# --- Klebeplatz --------------------------------------------------------------

func _slot(entry: Dictionary, s: float, with_label: bool, color: Color) -> Button:
	var sticker_id := str(entry.get("id", ""))
	var is_quest := str(entry.get("kind", "")) == "quest"
	var earned := not sticker_id.is_empty() and RewardManager.has_sticker(sticker_id)
	var saved := _saved_sticker(sticker_id) if earned else {}
	var fresh := earned and not bool(saved.get("seen", true))
	var label_h := 30.0 if with_label else 0.0
	var slot := Button.new()
	slot.name = "Slot_%s" % (sticker_id if not sticker_id.is_empty() else "next")
	slot.custom_minimum_size = Vector2(s, s + label_h)
	slot.focus_mode = Control.FOCUS_ALL
	slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slot.set_meta("sticker_id", sticker_id)
	slot.set_meta("earned", earned)
	slot.set_meta("entry", entry)
	slot.tooltip_text = _sticker_tooltip(entry, saved, earned)
	slot.accessibility_name = slot.tooltip_text
	for state in ["normal", "hover", "pressed", "disabled"]:
		slot.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	slot.add_theme_stylebox_override("focus", FillTheme.focus_style(14))
	var frame := Decor.MarkerFrame.new()
	frame.name = "Frame"
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.position = Vector2(2, 2)
	frame.size = Vector2(s - 4.0, s - 4.0)
	frame.color = color.darkened(0.35)
	frame.filled = earned and not fresh
	frame.seed_value = sticker_id.hash() if not sticker_id.is_empty() else 5
	slot.add_child(frame)
	var art := TextureRect.new()
	art.name = "Sticker"
	if is_quest:
		if sticker_id.is_empty() and StickerbookArt.has_custom("empty_new_slot"):
			art.texture = StickerbookArt.custom("empty_new_slot")
		else:
			art.texture = StickerbookArt.sticker_texture(entry, TROPHY_ART)
	else:
		art.texture = StickerbookArt.sticker_texture(entry, _fallback_icon(entry))
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art_size := s * 0.96
	art.size = Vector2(art_size, art_size)
	art.pivot_offset = art.size * 0.5
	var home := Vector2((s - art_size) * 0.5, (s - art_size) * 0.5)
	art.set_meta("home", home)
	art.set_meta("glued_rotation", _glued_angle(sticker_id))
	var holo := str(entry.get("rarity", "")) == "legendary"
	art.set_meta("holo", holo)
	var number := int(_numbers.get(sticker_id, 0))
	if not earned:
		# Bleistift-Abbild: zeigt, welcher Sticker hierher gehört.
		art.self_modulate = Color(0.42, 0.33, 0.2, 0.15)
		art.position = home
		art.scale = Vector2(0.78, 0.78)
	elif fresh:
		art.material = _cut_material(true, true, holo)
		art.position = home + Vector2(-s * 0.05, -s * 0.07)
		art.rotation_degrees = -11.0 if number % 2 == 0 else 9.0
		art.scale = Vector2(1.06, 1.06)
	else:
		art.material = _cut_material(false, false, holo)
		art.position = home
		art.rotation_degrees = _glued_angle(sticker_id)
	slot.add_child(art)
	if number > 0 and s >= 80.0:
		var badge := Decor.NumberBadge.new()
		badge.number = number
		badge.color = color.darkened(0.4)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.position = Vector2(-4, -4)
		badge.size = Vector2(24, 24)
		slot.add_child(badge)
	if not earned and not is_quest:
		var lock := TextureRect.new()
		lock.texture = LOCK_ICON
		FillTheme.apply_icon_filter(lock, LOCK_ICON)
		lock.modulate = Color(1, 1, 1, 0.3)
		lock.size = Vector2(16, 16)
		lock.position = Vector2(s - 24.0, 8.0)
		lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(lock)
	if with_label:
		var label := Label.new()
		label.text = str(entry.get("short_title", entry.get("title", "Sticker")))
		var long_name := FillTheme.bold_font().get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x > s + 10.0
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if long_name else TextServer.AUTOWRAP_OFF
		label.max_lines_visible = 2
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.position = Vector2(-6.0, s - 2.0)
		label.size = Vector2(s + 12.0, label_h)
		label.add_theme_constant_override("line_spacing", -3)
		FillTheme.style_label(label, (11 if long_name else 13) if s >= 110.0 else 10, PaperDraw.INK if earned else PRINT_COLOR, earned)
		slot.add_child(label)
	if fresh:
		var badge := _new_badge()
		badge.position = Vector2(s - 46.0, -6.0)
		slot.add_child(badge)
	slot.pressed.connect(_on_slot_pressed.bind(slot))
	return slot


func _glued_angle(sticker_id: String) -> float:
	return float(absi(sticker_id.hash()) % 9) - 4.0


func _fallback_icon(entry: Dictionary) -> Texture2D:
	var icon := FillTheme.subject_icon(str(entry.get("subject_id", "")))
	return icon if icon != null else LOCK_ICON


func _sticker_tooltip(entry: Dictionary, sticker: Dictionary, earned: bool) -> String:
	var title := str(entry.get("title", "Sticker"))
	if not earned:
		return "Noch nicht gesammelt: %s" % title
	var parts: Array[String] = [title]
	if sticker.has("date"):
		parts.append("Gesammelt am %s" % _date_label(sticker))
	var coins := int(entry.get("coins", 0))
	if coins > 0 and SaveManager.is_minigames_enabled():
		parts.append("+%d Münzen" % coins)
	if not bool(sticker.get("seen", true)):
		parts.append("Tippen zum Einkleben")
	return " · ".join(parts)


func _date_label(sticker: Dictionary) -> String:
	var raw := int(sticker.get("date", 0))
	if raw <= 0:
		return "–"
	var date := Time.get_datetime_dict_from_unix_time(raw)
	return "%02d.%02d.%04d" % [int(date.get("day", 1)), int(date.get("month", 1)), int(date.get("year", 2026))]


func _new_badge() -> Label:
	var badge := Label.new()
	badge.text = "NEU"
	badge.size = Vector2(44, 22)
	badge.pivot_offset = badge.size * 0.5
	badge.rotation_degrees = 8.0
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_font_override("font", FillTheme.bold_font())
	badge.add_theme_font_size_override("font_size", 11)
	badge.add_theme_color_override("font_color", PaperDraw.INK)
	var style := FillTheme.rounded_style(FillTheme.LEMON, 4, 4, 2)
	style.border_color = Color(PRINT_COLOR, 0.6)
	style.set_border_width_all(2)
	badge.add_theme_stylebox_override("normal", style)
	return badge


func _on_slot_pressed(slot: Button) -> void:
	if _swiped or _flipping or is_note_open() or not is_instance_valid(slot):
		return
	var sticker_id := str(slot.get_meta("sticker_id", ""))
	var entry: Dictionary = slot.get_meta("entry", {})
	if sticker_id.is_empty() or not RewardManager.has_sticker(sticker_id):
		SFXManager.play_click()
		_show_note(entry, false)
		return
	if not _is_new(sticker_id):
		_wiggle(slot)
		_show_note(entry, true)
		return
	var page_index := _page_index_of(slot)
	if page_index >= 0 and _page_complete(_pages[page_index], sticker_id):
		_celebrate_page = page_index
	_glue(slot)
	RewardManager.mark_sticker_seen(sticker_id)


func _page_index_of(node: Node) -> int:
	var current := node
	while current != null:
		if current.has_meta("page_index"):
			return int(current.get_meta("page_index"))
		current = current.get_parent()
	return -1


## Einkleben: Der lose Sticker dreht sich gerade, wird angedrückt, und
## Papier-Konfetti springt auf.
func _glue(slot: Button) -> void:
	var art := slot.get_node_or_null("Sticker") as TextureRect
	if art == null:
		return
	SFXManager.play_pop()
	_glue_running += 1
	for child in slot.get_children():
		if child is Label and str((child as Label).text) == "NEU":
			child.queue_free()
	var confetti := Decor.Confetti.new()
	confetti.origin = slot.get_global_rect().get_center() - get_global_rect().position
	confetti.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(confetti)
	var holo := bool(art.get_meta("holo", false))
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(art, "scale", Vector2(1.14, 1.14), 0.12)
	tween.parallel().tween_property(art, "rotation_degrees", float(art.get_meta("glued_rotation", 0.0)), 0.24)
	tween.parallel().tween_property(art, "position", art.get_meta("home", art.position), 0.24)
	tween.tween_callback(func() -> void:
		art.material = _cut_material(false, false, holo)
		var frame := slot.get_node_or_null("Frame")
		if frame != null:
			frame.set("filled", true)
			frame.queue_redraw()
	)
	tween.tween_property(art, "scale", Vector2(0.94, 0.94), 0.08)
	tween.tween_property(art, "scale", Vector2.ONE, 0.1)
	tween.finished.connect(_on_glue_finished)


func _on_glue_finished() -> void:
	_glue_running = maxi(0, _glue_running - 1)
	if _glue_running > 0:
		return
	_refresh_pending = false
	_render()
	if _celebrate_page >= 0:
		var page_index := _celebrate_page
		_celebrate_page = -1
		_celebrate(page_index)


## Seite voll: Stempel knallt auf die Seite, Fill jubelt am Seitenrand.
func _celebrate(page_index: int) -> void:
	var page := _left_page if page_index % 2 == 0 else _right_page
	if not is_instance_valid(page):
		return
	SFXManager.play_success()
	var stamp := page.get_node_or_null("CompleteStamp") as Control
	if stamp != null:
		stamp.scale = Vector2(2.2, 2.2)
		stamp.modulate = Color(1, 1, 1, 0)
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(stamp, "scale", Vector2.ONE, 0.32)
		tween.parallel().tween_property(stamp, "modulate", Color.WHITE, 0.18)
	var fill := TextureRect.new()
	fill.name = "CheerFill"
	fill.texture = FILL_CHEER
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill_size := Vector2(120, 120)
	var rect := page.get_global_rect()
	var local := rect.position - get_global_rect().position
	fill.size = fill_size
	fill.position = local + Vector2(24.0, rect.size.y)
	add_child(fill)
	var bubble := Label.new()
	bubble.text = "Seite voll – super!"
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(bubble, 16, PaperDraw.INK, true)
	var bubble_style := FillTheme.rounded_style(Color("#FFF6B8"), 12, 12, 6)
	bubble_style.border_color = Color(PRINT_COLOR, 0.6)
	bubble_style.set_border_width_all(2)
	bubble.add_theme_stylebox_override("normal", bubble_style)
	bubble.position = Vector2(110, 4)
	fill.add_child(bubble)
	var target := fill.position - Vector2(0, 112)
	var pop := create_tween()
	pop.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(fill, "position", target, 0.35)
	pop.tween_interval(1.6)
	pop.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	pop.tween_property(fill, "position", target + Vector2(0, 140), 0.3)
	pop.tween_callback(fill.queue_free)


func _wiggle(slot: Button) -> void:
	var art := slot.get_node_or_null("Sticker") as TextureRect
	if art == null:
		return
	SFXManager.play_click()
	var base := float(art.get_meta("glued_rotation", 0.0))
	var tween := create_tween()
	tween.tween_property(art, "rotation_degrees", base + 4.0, 0.07)
	tween.tween_property(art, "rotation_degrees", base - 3.0, 0.09)
	tween.tween_property(art, "rotation_degrees", base, 0.08)


# --- Notizzettel -------------------------------------------------------------

## Zettel mit Sticker-Infos: wie man ihn bekommt und wie weit man ist.
func _show_note(entry: Dictionary, earned: bool) -> void:
	_close_note()
	var sticker_id := str(entry.get("id", ""))
	var catalog_entry := _catalog_by_id(sticker_id)
	if not catalog_entry.is_empty():
		entry = catalog_entry
	var layer := Control.new()
	layer.name = "Note"
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.gui_input.connect(func(event: InputEvent) -> void:
		if (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed):
			_close_note()
	)
	add_child(layer)
	_note = layer
	var shade := ColorRect.new()
	shade.color = Color(0.1, 0.07, 0.03, 0.25)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(shade)
	var note_w := 360.0
	var note := PanelContainer.new()
	note.name = "Paper"
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var custom := StickerbookArt.custom("note")
	if custom != null:
		var texture_style := StyleBoxTexture.new()
		texture_style.texture = custom
		texture_style.content_margin_left = 26
		texture_style.content_margin_right = 26
		texture_style.content_margin_top = 30
		texture_style.content_margin_bottom = 22
		note.add_theme_stylebox_override("panel", texture_style)
	else:
		var style := FillTheme.rounded_style(Color("#FFF3A8"), 3, 24, 22)
		style.content_margin_top = 28
		style.shadow_color = Color(0.2, 0.15, 0.05, 0.35)
		style.shadow_size = 10
		style.shadow_offset = Vector2(3, 6)
		note.add_theme_stylebox_override("panel", style)
	note.custom_minimum_size = Vector2(note_w, 0)
	layer.add_child(note)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.add_child(box)
	var picture := TextureRect.new()
	picture.texture = StickerbookArt.sticker_texture(entry, TROPHY_ART if str(entry.get("kind", "")) == "quest" else _fallback_icon(entry))
	picture.custom_minimum_size = Vector2(0, 120)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if earned:
		picture.material = _cut_material(false, false, str(entry.get("rarity", "")) == "legendary")
	else:
		picture.self_modulate = Color(0.42, 0.33, 0.2, 0.22)
	box.add_child(picture)
	var title := Label.new()
	title.text = str(entry.get("title", "Sticker"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(title, 20, PaperDraw.INK)
	box.add_child(title)
	var body := Label.new()
	body.name = "Body"
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(body, 15, PaperDraw.INK, false)
	box.add_child(body)
	if earned:
		var saved := _saved_sticker(sticker_id)
		body.text = "Eingeklebt am %s." % _date_label(saved)
		var coins := int(entry.get("coins", 0))
		if coins > 0 and SaveManager.is_minigames_enabled():
			body.text += "\nDafür gab es %d Münzen." % coins
	else:
		body.text = _how_to_earn(entry)
		var progress := _progress_for(entry)
		var total := int(progress.get("total", 0))
		if total > 0:
			var done := mini(int(progress.get("done", 0)), total)
			var bar := Decor.CrayonBar.new()
			bar.name = "NoteProgress"
			bar.fraction = float(done) / float(total)
			bar.color = STAMP_BLUE.lightened(0.25)
			bar.custom_minimum_size = Vector2(note_w - 90.0, 22)
			bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(bar)
			var count := Label.new()
			count.name = "NoteCount"
			count.text = "%d von %d %s geschafft" % [done, total, str(progress.get("unit", ""))]
			count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			count.mouse_filter = Control.MOUSE_FILTER_IGNORE
			FillTheme.style_label(count, 14, STAMP_BLUE, true)
			box.add_child(count)
	var close_hint := Label.new()
	close_hint.text = "Tippe irgendwo, um den Zettel wegzulegen."
	close_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	close_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(close_hint, 12, PRINT_COLOR, false)
	box.add_child(close_hint)
	var tape := Decor.TapeStrip.new()
	tape.color = GRADE_COLORS[2]
	tape.seed_value = 101
	tape.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tape.size = Vector2(96, 24)
	tape.pivot_offset = tape.size * 0.5
	tape.rotation_degrees = -3.0
	await get_tree().process_frame
	if not is_instance_valid(note):
		return
	note.size = note.get_combined_minimum_size()
	note.position = (size - note.size) * 0.5 - Vector2(0, 20)
	note.pivot_offset = note.size * 0.5
	note.rotation_degrees = 2.0
	note.scale = Vector2(0.6, 0.6)
	# Klebestreifen oben auf dem Zettel (eigene Ebene, nicht im Container).
	tape.position = note.position + Vector2(note.size.x * 0.5 - 48.0, -12.0)
	layer.add_child(tape)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(note, "scale", Vector2.ONE, 0.22)
	tween.parallel().tween_property(note, "rotation_degrees", -1.5, 0.22)


func _close_note() -> void:
	if is_instance_valid(_note):
		_note.queue_free()
	_note = null


func _progress_for(entry: Dictionary) -> Dictionary:
	var sticker_id := str(entry.get("id", ""))
	if str(entry.get("kind", "")) == "quest":
		var quest := RewardManager.get_weekly_quest()
		return {"done": mini(int(quest.get("sections", 0)), RewardManager.QUEST_TARGET), "total": RewardManager.QUEST_TARGET, "unit": "Abschnitten"}
	var progress := RewardManager.get_sticker_progress(sticker_id)
	# Für den Satz „3 von 8 Abschnitten geschafft“ den Dativ verwenden.
	var unit := str(progress.get("unit", ""))
	if unit == "Abschnitte":
		progress["unit"] = "Abschnitten"
	elif unit == "Fach-Sticker":
		progress["unit"] = "Fach-Stickern"
	elif unit == "Code-Abschnitte":
		progress["unit"] = "Code-Abschnitten"
	return progress


func _how_to_earn(entry: Dictionary) -> String:
	var grade := int(entry.get("grade", -1))
	var grade_text: String = GRADE_LABELS[grade] if grade >= 0 and grade < GRADE_LABELS.size() else ""
	var subject := FillTheme.subject_display_name(str(entry.get("subject_id", "")), str(entry.get("subject_key", "")))
	match str(entry.get("kind", "")):
		"subject_grade":
			return "Schaffe alle Abschnitte in %s (%s)." % [subject, grade_text]
		"grade":
			return "Sammle alle Fach-Sticker der %s." % grade_text if grade == 0 else "Sammle alle Fach-Sticker von %s." % grade_text
		"mastery":
			return "Sammle alle %s-Sticker von der Vorschule bis Klasse 4." % subject
		"code_stars":
			return "Hole in jedem Code-Abschnitt von %s mindestens %d von 30 Sternen." % [grade_text, int(entry.get("min_stars", 25))]
		"quest":
			return "Schaffe %d Abschnitte in dieser Woche." % RewardManager.QUEST_TARGET
	return "Sammle weiter – dann bekommst du diesen Sticker."


# --- Blättern ----------------------------------------------------------------

func _on_tab_pressed(page_index: int) -> void:
	if _swiped or is_note_open():
		return
	SFXManager.play_click()
	_flip_to(int(page_index / 2))


func _flip_by(step: int) -> void:
	if is_note_open():
		return
	_flip_to(clampi(_spread + step, 0, spread_count() - 1))


func _flip_to(target: int) -> void:
	if _flipping or target == _spread or target < 0 or target >= spread_count():
		return
	_flipping = true
	SFXManager.play_click()
	var forward := target > _spread
	var old_left := _left_page
	var old_right := _right_page
	_spread = target
	var new_left := _make_page(_spread * 2, true)
	var new_right := _make_page(_spread * 2 + 1, false)
	# Die umgeklappte Seite faltet sich zum Falz hin zusammen; danach klappt
	# ihre Rückseite (die neue Seite) auf der anderen Seite auf.
	var folding := old_right if forward else old_left
	var under := new_right if forward else new_left
	var unfolding := new_left if forward else new_right
	_page_layer.add_child(under)
	_page_layer.move_child(under, folding.get_index())
	folding.pivot_offset = Vector2(0.0 if forward else folding.size.x, 0.0)
	unfolding.pivot_offset = Vector2(unfolding.size.x if forward else 0.0, 0.0)
	unfolding.scale = Vector2(0.0, 1.0)
	unfolding.modulate = Color(0.82, 0.82, 0.82)
	_page_layer.add_child(unfolding)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(folding, "scale:x", 0.0, FLIP_TIME).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(folding, "modulate", Color(0.8, 0.8, 0.8), FLIP_TIME)
	tween.tween_property(unfolding, "scale:x", 1.0, FLIP_TIME).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(unfolding, "modulate", Color.WHITE, FLIP_TIME)
	tween.finished.connect(func() -> void:
		old_left.queue_free()
		old_right.queue_free()
		_left_page = new_left
		_right_page = new_right
		_flipping = false
		_refresh_pending = false
		_render()
	)
	_update_footer()


func _update_footer() -> void:
	var total_pages := _pages.size()
	page_label.text = "Seite %d–%d von %d" % [_spread * 2 + 1, mini(_spread * 2 + 2, total_pages), total_pages]
	prev_button.disabled = _spread <= 0
	next_button.disabled = _spread >= spread_count() - 1


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or is_note_open():
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.index != 0:
			return
		if touch.pressed:
			_touch_start = _to_local(touch.position)
			_touch_active = _book_rect.grow(24.0).has_point(_touch_start)
			_swiped = false
		else:
			_touch_active = false
	elif event is InputEventScreenDrag and _touch_active and not _swiped:
		var drag := event as InputEventScreenDrag
		var delta := _to_local(drag.position) - _touch_start
		if absf(delta.x) >= SWIPE_DISTANCE and absf(delta.x) > absf(delta.y) * 1.4:
			_swiped = true
			_flip_by(1 if delta.x < 0.0 else -1)


func _to_local(screen_position: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * screen_position


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("ui_cancel"):
		if is_note_open():
			_close_note()
		else:
			back_requested.emit()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var key := (event as InputEventKey).keycode
		if key == KEY_LEFT or key == KEY_PAGEUP:
			_flip_by(-1)
			get_viewport().set_input_as_handled()
		elif key == KEY_RIGHT or key == KEY_PAGEDOWN:
			_flip_by(1)
			get_viewport().set_input_as_handled()
