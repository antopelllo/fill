class_name MathGenerator
extends RefCounted

const SHAPES := [
	{"name": "Dreieck", "corners": 3, "sides": 3},
	{"name": "Quadrat", "corners": 4, "sides": 4},
	{"name": "Rechteck", "corners": 4, "sides": 4},
	{"name": "Kreis", "corners": 0, "sides": 0}
]

const NAMES := ["Mia", "Ben", "Aylin", "Jonas", "Lea", "Emre", "Noah", "Sofia", "Finn", "Mila"]

const SHAPE_IMAGES := {
	"Dreieck": "res://assets/ui/pictures/formen/dreieck.png",
	"Quadrat": "res://assets/ui/pictures/formen/quadrat.png",
	"Rechteck": "res://assets/ui/pictures/formen/rechteck.png",
	"Kreis": "res://assets/ui/pictures/formen/kreis.png"
}

const CURRICULUM := {
	0: [
		{"id": "k0_s01", "title": "Zählen bis 10", "topics": ["count"]},
		{"id": "k0_s02", "title": "Mengen legen", "topics": ["drag_count"]},
		{"id": "k0_s03", "title": "Mehr oder weniger?", "topics": ["compare_groups"]},
		{"id": "k0_s04", "title": "Bilder-Plus", "topics": ["visual_add"]},
		{"id": "k0_s05", "title": "Bilder-Minus", "topics": ["visual_sub"]},
		{"id": "k0_s06", "title": "Formen erkennen", "topics": ["shapes_picture"]},
		{"id": "k0_s07", "title": "Reihen fortsetzen", "topics": ["sequence"]},
		{"id": "k0_s08", "title": "Mix", "topics": ["count", "drag_count", "compare_groups", "visual_add", "visual_sub", "shapes_picture", "sequence"]},
		{"id": "k0_s09", "title": "Zahlen schreiben", "topics": ["number_trace"]},
		{"id": "k0_s10", "title": "Zahlenhäuser", "topics": ["number_house"]},
		{"id": "k0_s11", "title": "Welche Zahl fehlt?", "topics": ["missing_number_10"]}
	],
	1: [
		{"id": "k1_s01", "title": "Zahlen bis 20", "topics": ["numbers_20"]},
		{"id": "k1_s02", "title": "Vergleichen", "topics": ["compare_numbers"]},
		{"id": "k1_s03", "title": "Zerlegen", "topics": ["decompose"]},
		{"id": "k1_s04", "title": "Plus und Minus bis 10", "topics": ["add_sub_10"]},
		{"id": "k1_s05", "title": "Verdoppeln und Halbieren", "topics": ["double_half"]},
		{"id": "k1_s06", "title": "Plus und Minus bis 20", "topics": ["cross_ten"]},
		{"id": "k1_s07", "title": "Uhr: volle und halbe Stunden", "topics": ["clock"]},
		{"id": "k1_s08", "title": "Geld: Münzen bis 20 €", "topics": ["money_coins"]},
		{"id": "k1_s09", "title": "Formen: Ecken und Seiten", "topics": ["geometry"]},
		{"id": "k1_s10", "title": "Sachaufgaben", "topics": ["word_problem_1"]},
		{"id": "k1_s11", "title": "Mix", "topics": ["numbers_20", "compare_numbers", "decompose", "add_sub_10", "double_half", "cross_ten", "clock", "money_coins", "geometry", "word_problem_1", "compare_groups", "drag_count", "number_line_estimation", "balance"]},
		{"id": "k1_s12", "title": "Am Zahlenstrahl", "topics": ["number_line_estimation"]},
		{"id": "k1_s13", "title": "Die Waage", "topics": ["balance"]},
		{"id": "k1_s14", "title": "Zahlenhäuser", "topics": ["number_house"]},
		{"id": "k1_s15", "title": "Welche Zahl fehlt?", "topics": ["missing_number_20"]},
		{"id": "k1_s16", "title": "Uhrzeit lesen", "topics": ["clock_read"]}
	],
	2: [
		{"id": "k2_s01", "title": "Zahlen bis 100", "topics": ["place_value_100"]},
		{"id": "k2_s02", "title": "Vergleichen und Ordnen", "topics": ["compare_numbers_100"]},
		{"id": "k2_s03", "title": "Plus und Minus ohne Übergang", "topics": ["add_sub_100"]},
		{"id": "k2_s04", "title": "Plus und Minus mit Übergang", "topics": ["add_sub_100_carry"]},
		{"id": "k2_s05", "title": "Einmaleins Kernaufgaben", "topics": ["times_core"]},
		{"id": "k2_s06", "title": "Einmaleins alle Reihen", "topics": ["times_all"]},
		{"id": "k2_s07", "title": "Teilen", "topics": ["division"]},
		{"id": "k2_s08", "title": "Uhr: Viertelstunden", "topics": ["clock"]},
		{"id": "k2_s09", "title": "Geld: Euro und Cent", "topics": ["money"]},
		{"id": "k2_s10", "title": "Längen: cm und m", "topics": ["length_cm_m"]},
		{"id": "k2_s11", "title": "Sachaufgaben", "topics": ["word_problem_2"]},
		{"id": "k2_s12", "title": "Mix", "topics": ["place_value_100", "compare_numbers_100", "add_sub_100", "add_sub_100_carry", "times_core", "times_all", "division", "clock", "money", "length_cm_m", "word_problem_2", "number_line_estimation", "balance", "clock_set", "money_pay"]},
		{"id": "k2_s13", "title": "Interaktiv: Strahl, Waage, Uhr, Geld", "topics": ["number_line_estimation", "balance", "clock_set", "money_pay"]},
		{"id": "k2_s14", "title": "Uhr stellen", "topics": ["clock_set"]},
		{"id": "k2_s15", "title": "Geld bezahlen", "topics": ["money_pay"]},
		{"id": "k2_s16", "title": "Zahlenhäuser bis 100", "topics": ["number_house"]},
		{"id": "k2_s17", "title": "Uhrzeit lesen", "topics": ["clock_read"]}
	],
	3: [
		{"id": "k3_s01", "title": "Zahlen bis 1000", "topics": ["place_value_1000"]},
		{"id": "k3_s02", "title": "Runden", "topics": ["rounding"]},
		{"id": "k3_s03", "title": "Plus und Minus bis 1000", "topics": ["add_sub_1000"]},
		{"id": "k3_s04", "title": "Schriftliche Addition", "topics": ["written_add"]},
		{"id": "k3_s05", "title": "Schriftliche Subtraktion", "topics": ["written_sub"]},
		{"id": "k3_s06", "title": "Einmaleins-Profi", "topics": ["times_pro"]},
		{"id": "k3_s07", "title": "Teilen mit Rest", "topics": ["division_remainder"]},
		{"id": "k3_s08", "title": "Längen", "topics": ["units_length"]},
		{"id": "k3_s09", "title": "Gewichte", "topics": ["units_weight"]},
		{"id": "k3_s10", "title": "Zeit und Zeitspannen", "topics": ["time_24h"]},
		{"id": "k3_s11", "title": "Körper", "topics": ["solids"]},
		{"id": "k3_s12", "title": "Sachaufgaben", "topics": ["word_problem_3"]},
		{"id": "k3_s13", "title": "Mix", "topics": ["place_value_1000", "rounding", "add_sub_1000", "written_add", "written_sub", "times_pro", "division_remainder", "units_length", "units_weight", "time_24h", "solids", "word_problem_3", "bar_model", "number_line_100"]},
		{"id": "k3_s14", "title": "Streifenmodell", "topics": ["bar_model"]},
		{"id": "k3_s15", "title": "Noch mehr Streifen", "topics": ["bar_model"]}
	],
	4: [
		{"id": "k4_s01", "title": "Zahlen bis 1 Million", "topics": ["place_value_million"]},
		{"id": "k4_s02", "title": "Runden und Überschlagen", "topics": ["rounding_estimate"]},
		{"id": "k4_s03", "title": "Schriftlich addieren und subtrahieren", "topics": ["written_add_sub"]},
		{"id": "k4_s04", "title": "Schriftlich multiplizieren", "topics": ["written_mul"]},
		{"id": "k4_s05", "title": "Schriftlich dividieren", "topics": ["written_div"]},
		{"id": "k4_s06", "title": "Größen umrechnen", "topics": ["units_convert"]},
		{"id": "k4_s07", "title": "Umfang und Fläche", "topics": ["perimeter_area"]},
		{"id": "k4_s08", "title": "Zeit und Kalender", "topics": ["calendar"]},
		{"id": "k4_s09", "title": "Wahrscheinlichkeit", "topics": ["probability"]},
		{"id": "k4_s10", "title": "Sachaufgaben", "topics": ["word_problem_4"]},
		{"id": "k4_s11", "title": "Mix", "topics": ["place_value_million", "rounding_estimate", "written_add_sub", "written_mul", "written_div", "units_convert", "perimeter_area", "calendar", "probability", "word_problem_4", "bar_model", "number_line_100"]},
		{"id": "k4_s12", "title": "Schätzen bis 100", "topics": ["number_line_100"]}
	]
}

static var difficulty := 1.0

const VISUAL_ITEMS := [
	{"icon": "res://assets/ui/icon_lemon.png", "singular": "Zitrone", "plural": "Zitronen", "article_nom": "eine", "article_akk": "eine", "acc": "Zitrone"},
	{"icon": "res://assets/ui/icon_coin.png", "singular": "Münze", "plural": "Münzen", "article_nom": "eine", "article_akk": "eine", "acc": "Münze"},
	{"icon": "res://assets/ui/animals/katze.png", "singular": "Katze", "plural": "Katzen", "article_nom": "eine", "article_akk": "eine", "acc": "Katze"},
	{"icon": "res://assets/ui/animals/hund.png", "singular": "Hund", "plural": "Hunde", "article_nom": "ein", "article_akk": "einen", "acc": "Hund"},
	{"icon": "res://assets/ui/animals/ente.png", "singular": "Ente", "plural": "Enten", "article_nom": "eine", "article_akk": "eine", "acc": "Ente"},
	{"icon": "res://assets/ui/animals/fisch.png", "singular": "Fisch", "plural": "Fische", "article_nom": "ein", "article_akk": "einen", "acc": "Fisch"},
	{"icon": "res://assets/ui/animals/maus.png", "singular": "Maus", "plural": "Mäuse", "article_nom": "eine", "article_akk": "eine", "acc": "Maus"},
	{"icon": "res://assets/ui/animals/elefant.png", "singular": "Elefant", "plural": "Elefanten", "article_nom": "ein", "article_akk": "einen", "acc": "Elefanten"},
	{"icon": "res://assets/ui/animals/loewe.png", "singular": "Löwe", "plural": "Löwen", "article_nom": "ein", "article_akk": "einen", "acc": "Löwen"},
	{"icon": "res://assets/ui/animals/moewe.png", "singular": "Möwe", "plural": "Möwen", "article_nom": "eine", "article_akk": "eine", "acc": "Möwe"}
]

const CLOCK_MINUTES := [0, 15, 30, 45]
const CLOCK_STEPS := [15, 30, 45, 60]
const CLOCK_MINUTES_K1 := [0, 30]
const CLOCK_STEPS_K1 := [30, 60]

const DIGIT_WAYPOINTS := {
	"0": [[0.5, 0.2], [0.7, 0.5], [0.5, 0.8], [0.3, 0.5], [0.5, 0.2]],
	"1": [[0.4, 0.3], [0.5, 0.2], [0.5, 0.8], [0.35, 0.8]],
	"2": [[0.32, 0.3], [0.5, 0.2], [0.68, 0.3], [0.35, 0.8], [0.7, 0.8]],
	"3": [[0.32, 0.25], [0.6, 0.2], [0.62, 0.45], [0.45, 0.5], [0.65, 0.6], [0.6, 0.8], [0.32, 0.78]],
	"4": [[0.6, 0.2], [0.3, 0.6], [0.7, 0.6], [0.6, 0.2], [0.6, 0.8]],
	"5": [[0.65, 0.2], [0.35, 0.2], [0.35, 0.45], [0.6, 0.45], [0.65, 0.65], [0.5, 0.8], [0.3, 0.75]],
	"6": [[0.6, 0.2], [0.4, 0.35], [0.32, 0.6], [0.4, 0.8], [0.6, 0.75], [0.65, 0.6], [0.5, 0.48], [0.35, 0.55]],
	"7": [[0.3, 0.2], [0.7, 0.2], [0.45, 0.8]],
	"8": [[0.5, 0.45], [0.35, 0.35], [0.5, 0.2], [0.65, 0.35], [0.5, 0.45], [0.35, 0.65], [0.5, 0.8], [0.65, 0.65], [0.5, 0.45]],
	"9": [[0.65, 0.45], [0.5, 0.3], [0.35, 0.45], [0.4, 0.6], [0.55, 0.6], [0.65, 0.45], [0.6, 0.75], [0.45, 0.8]]
}

const PURE_TOPICS := [
	"arithmetic", "times", "add_sub_10", "add_sub_100", "add_sub_100_carry",
	"add_sub_1000", "cross_ten", "decompose", "times_core", "times_all",
	"times_pro", "division", "division_remainder", "written_add", "written_sub",
	"written_add_sub", "written_mul", "written_div", "rounding_estimate",
	"number_house", "missing_number_10", "missing_number_20", "clock_read",
	"number_trace"
]

const ONES := ["", "ein", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun"]
const TEENS := ["zehn", "elf", "zwölf", "dreizehn", "vierzehn", "fünfzehn", "sechzehn", "siebzehn", "achtzehn", "neunzehn"]
const TENS := ["", "", "zwanzig", "dreißig", "vierzig", "fünfzig", "sechzig", "siebzig", "achtzig", "neunzig"]

const UNIT_WORDS := {
	"cm": "Zentimeter", "mm": "Millimeter", "km": "Kilometer", "m": "Meter",
	"kg": "Kilogramm", "g": "Gramm", "ml": "Milliliter", "l": "Liter",
	"t": "Tonne", "Minute": "Minute", "Minuten": "Minute", "Cent": "Cent"
}
const UNIT_PLURALS := {"t": "Tonnen", "Minute": "Minuten", "Minuten": "Minuten"}


static func get_sections(grade: int) -> Array[Dictionary]:
	var raw: Variant = CURRICULUM.get(clampi(grade, 0, 4), [])
	var sections: Array[Dictionary] = []
	if raw is Array:
		for entry in raw:
			if entry is Dictionary:
				sections.append((entry as Dictionary).duplicate(true))
	return sections


static func get_section_count(grade: int) -> int:
	return get_sections(grade).size()


static func generate_section(grade: int, count: int = 10, section_index: int = 0) -> Array[Dictionary]:
	var safe_grade := clampi(grade, 0, 4)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var tasks: Array[Dictionary] = []
	var sections := get_sections(safe_grade)
	var topics: Array[String] = []
	var section_id := ""
	var section_title := ""
	if sections.is_empty():
		return tasks
	var section: Dictionary = sections[posmod(section_index, sections.size())] as Dictionary
	section_id = str(section.get("id", ""))
	section_title = str(section.get("title", ""))
	var raw_topics: Variant = section.get("topics", [])
	if raw_topics is Array:
		for entry in raw_topics:
			var topic := str(entry)
			if not topic.is_empty() and not topics.has(topic):
				topics.append(topic)
	if topics.is_empty():
		topics = _all_topics(safe_grade)
	var used: Dictionary = {}
	var attempts := 0
	while tasks.size() < count and attempts < 4000:
		attempts += 1
		var topic := topics[rng.randi_range(0, topics.size() - 1)]
		var task := _task_for_topic(topic, safe_grade, rng)
		task = _localize_task(task, topic)
		var prompt := str(task.get("prompt", ""))
		if prompt.is_empty() or used.has(prompt):
			continue
		used[prompt] = true
		task["section_id"] = section_id
		task["section_title"] = section_title
		tasks.append(task)
	return tasks


static func _all_topics(grade: int) -> Array[String]:
	var topics: Array[String] = []
	for section in get_sections(grade):
		var raw_topics: Variant = section.get("topics", [])
		if raw_topics is Array:
			for entry in raw_topics:
				var topic := str(entry)
				if not topic.is_empty() and not topics.has(topic):
					topics.append(topic)
	return topics


static func generate_task(grade: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return _make_task(clampi(grade, 0, 4), rng)


static func generate_times_table(row: int, level: int = 1) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	return _times_table_task(clampi(row, 1, 10), clampi(level, 1, 3), rng)


static func _make_task(grade: int, rng: RandomNumberGenerator) -> Dictionary:
	var topic := _pick_topic(grade, rng)
	match topic:
		"geometry":
			return _geometry_task(grade, rng)
		"clock":
			return _clock_task(rng, grade)
		"money":
			return _money_task(rng, grade)
		"times":
			return _times_task(rng, grade)
		"visual_math":
			return _visual_math_task(rng)
		"drag_count":
			return _drag_count_task(rng)
		_:
			return _arithmetic_task(grade, rng)


static func _task_for_topic(topic: String, grade: int, rng: RandomNumberGenerator) -> Dictionary:
	match topic:
		"count":
			return _count_task(rng)
		"drag_count":
			return _drag_count_task(rng)
		"compare_groups":
			return _compare_groups_task(rng)
		"visual_add":
			return _visual_operation_task("+", rng)
		"visual_sub":
			return _visual_operation_task("-", rng)
		"shapes_picture":
			return _shapes_picture_task(rng)
		"sequence":
			return _sequence_task(rng)
		"numbers_20":
			return _numbers_20_task(rng)
		"compare_numbers":
			return _compare_numbers_task(rng, 20)
		"compare_numbers_100":
			return _compare_numbers_task(rng, 100)
		"decompose":
			return _decompose_task(rng)
		"add_sub_10":
			return _add_sub_task(rng, 10)
		"double_half":
			return _double_half_task(rng)
		"cross_ten":
			return _cross_ten_task(rng)
		"clock":
			return _clock_task(rng, grade)
		"money_coins":
			return _money_coins_task(rng)
		"geometry":
			return _geometry_task(grade, rng)
		"word_problem_1":
			return _word_problem_task(1, rng)
		"word_problem_2":
			return _word_problem_task(2, rng)
		"word_problem_3":
			return _word_problem_task(3, rng)
		"word_problem_4":
			return _word_problem_task(4, rng)
		"number_line_estimation":
			return _number_line_task(rng)
		"number_line_100":
			return _number_line_task(rng, 100)
		"balance":
			return _balance_task(rng)
		"clock_set":
			return _clock_set_task(rng)
		"money_pay":
			return _money_pay_task(rng, grade)
		"number_house":
			return _number_house_task(rng, grade)
		"missing_number_10":
			return _missing_number_task(rng, 10)
		"missing_number_20":
			return _missing_number_task(rng, 20)
		"clock_read":
			return _clock_read_task(rng, grade)
		"number_trace":
			return _number_trace_task(rng)
		"bar_model":
			return _bar_model_task(rng)
		"place_value_100":
			return _place_value_task(100, rng)
		"place_value_1000":
			return _place_value_task(1000, rng)
		"place_value_million":
			return _place_value_task(1000000, rng)
		"add_sub_100":
			return _add_sub_100_task(false, rng)
		"add_sub_100_carry":
			return _add_sub_100_task(true, rng)
		"times_core":
			return _times_choice_task([1, 2, 5, 10], rng)
		"times_all":
			return _times_choice_task([1, 2, 3, 4, 5, 6, 7, 8, 9, 10], rng)
		"division":
			return _division_task(rng)
		"money":
			return _money_task(rng, grade)
		"length_cm_m":
			return _length_cm_m_task(rng)
		"add_sub_1000":
			return _add_sub_task(rng, 1000)
		"rounding":
			return _rounding_task(rng)
		"written_add":
			return _written_add_task(rng)
		"written_sub":
			return _written_sub_task(rng)
		"times_pro":
			return _times_pro_task(rng)
		"division_remainder":
			return _division_remainder_task(rng)
		"units_length":
			return _units_length_task(rng)
		"units_weight":
			return _units_weight_task(rng)
		"time_24h":
			return _clock_task(rng, 3)
		"solids":
			return _solids_task(rng)
		"rounding_estimate":
			return _rounding_estimate_task(rng)
		"written_add_sub":
			return _written_add_sub_task(rng)
		"written_mul":
			return _written_mul_task(rng)
		"written_div":
			return _written_div_task(rng)
		"units_convert":
			return _units_convert_task(rng)
		"perimeter_area":
			return _perimeter_area_task(rng)
		"calendar":
			return _calendar_task(rng)
		"probability":
			return _probability_task(rng)
		_:
			return _make_task(grade, rng)


static func _pick_topic(grade: int, rng: RandomNumberGenerator) -> String:
	var roll := rng.randf()
	match grade:
		0:
			if roll < 0.34:
				return "drag_count"
			if roll < 0.68:
				return "visual_math"
			if roll < 0.84:
				return "geometry"
			return "arithmetic"
		1:
			if roll < 0.18:
				return "geometry"
			if roll < 0.4:
				return "clock"
			return "arithmetic"
		2:
			if roll < 0.2:
				return "clock"
			if roll < 0.4:
				return "money"
			if roll < 0.7:
				return "times"
			return "arithmetic"
		_:
			if roll < 0.18:
				return "clock"
			if roll < 0.4:
				return "money"
			if roll < 0.68:
				return "times"
			return "arithmetic"


static func _arithmetic_task(grade: int, rng: RandomNumberGenerator) -> Dictionary:
	var operation := _pick_operation(grade, rng)
	var a := 0
	var b := 0
	var answer := 0
	var prompt := ""
	var spoken := ""
	match operation:
		"+":
			var limit := _addition_limit(grade)
			a = rng.randi_range(1, limit)
			b = rng.randi_range(1, limit)
			answer = a + b
			prompt = "%d + %d = ?" % [a, b]
			spoken = "Wie viel ist %d plus %d?" % [a, b]
		"-":
			var limit := _subtraction_limit(grade)
			a = rng.randi_range(2, limit)
			b = rng.randi_range(1, a)
			answer = a - b
			prompt = "%d - %d = ?" % [a, b]
			spoken = "Wie viel ist %d minus %d?" % [a, b]
		"×":
			var max_factor := 10
			a = rng.randi_range(2, max_factor)
			b = rng.randi_range(2, max_factor)
			answer = a * b
			prompt = "%d × %d = ?" % [a, b]
			spoken = "Wie viel ist %d mal %d?" % [a, b]
		_:
			var max_divisor := 10
			b = rng.randi_range(2, max_divisor)
			answer = rng.randi_range(2, max_divisor)
			a = b * answer
			prompt = "%d ÷ %d = ?" % [a, b]
			spoken = "Wie viel ist %d geteilt durch %d?" % [a, b]
	return _numpad_task(prompt, spoken, answer)


static func _geometry_task(grade: int, rng: RandomNumberGenerator) -> Dictionary:
	if grade >= 1 and rng.randi_range(0, 1) == 0:
		var count_shapes: Array[Dictionary] = []
		for entry in SHAPES:
			var candidate: Dictionary = entry as Dictionary
			if int(candidate.get("corners", 0)) > 0:
				count_shapes.append(candidate)
		var shape: Dictionary = count_shapes[rng.randi_range(0, count_shapes.size() - 1)] as Dictionary
		var count_name := str(shape.get("name", "Dreieck"))
		var ask_corners := rng.randi_range(0, 1) == 0
		var label := "Ecken" if ask_corners else "Seiten"
		var count := int(shape.get("corners", 3)) if ask_corners else int(shape.get("sides", 3))
		var prompt := "Wie viele %s hat ein %s?" % [label, count_name]
		return _numpad_task(prompt, prompt, count)
	var shape_entry: Dictionary = SHAPES[rng.randi_range(0, SHAPES.size() - 1)] as Dictionary
	var shape_name := str(shape_entry.get("name", "Dreieck"))
	var prompt := "Welche Form hat genau 3 Ecken?"
	var answer := "Dreieck"
	var choices: Array[String] = ["Dreieck", "Quadrat", "Kreis"]
	if shape_name == "Quadrat":
		prompt = "Welche Form hat 4 gleich lange Seiten?"
		answer = "Quadrat"
		choices = ["Quadrat", "Rechteck", "Dreieck"]
	elif shape_name == "Rechteck":
		prompt = "Welche Form hat 4 Ecken, aber nicht alle Seiten sind gleich lang?"
		answer = "Rechteck"
		choices = ["Rechteck", "Quadrat", "Kreis"]
	elif shape_name == "Kreis":
		prompt = "Welche Form ist rund?"
		answer = "Kreis"
		choices = ["Kreis", "Dreieck", "Rechteck"]
	return _choice_task(prompt, prompt, answer, _shuffled(choices, rng))


static func _clock_task(rng: RandomNumberGenerator, grade: int) -> Dictionary:
	var day_hours := grade >= 3
	var primary := grade <= 1
	var minute_values: Array = CLOCK_MINUTES
	var step_values: Array = CLOCK_STEPS
	if primary:
		minute_values = CLOCK_MINUTES_K1
		step_values = CLOCK_STEPS_K1
	var hour := rng.randi_range(7, 20) if day_hours else rng.randi_range(1, 12)
	var minute := int(minute_values[rng.randi_range(0, minute_values.size() - 1)])
	var mode := rng.randi_range(0, 3)
	match mode:
		0:
			var add := int(step_values[rng.randi_range(0, step_values.size() - 1)])
			var result := _add_minutes(hour, minute, add)
			if not day_hours:
				result.x = _to_twelve_hour(result.x)
			var answer := _format_clock(result.x, result.y)
			var prompt := "Es ist %s Uhr. Wie viel Uhr ist es %d Minuten später?" % [_format_clock(hour, minute), add]
			return _choice_task(prompt, prompt, answer, _clock_choices(result.x, result.y, rng, not day_hours, primary))
		1:
			var prompt := "Es ist %s Uhr. Wie viele Minuten dauert es bis zur nächsten vollen Stunde?" % _format_clock(hour, minute)
			return _numpad_task(prompt, prompt, 60 - minute)
		2:
			var clock_number := _clock_face_number(minute)
			var prompt := "Der große Zeiger steht auf der %s. Wie viele Minuten sind seit der vollen Stunde vergangen?" % _number_noun(clock_number)
			return _numpad_task(prompt, prompt, minute)
		_:
			var back := int(step_values[rng.randi_range(0, step_values.size() - 1)])
			var total := hour * 60 + minute - back
			if total < 0:
				total += 24 * 60
			var result_hour := int(total / 60) % 24
			var result_minute := total % 60
			if not day_hours:
				result_hour = _to_twelve_hour(result_hour)
			var prompt := "Es ist %s Uhr. Wie viel Uhr war es %d Minuten vorher?" % [_format_clock(hour, minute), back]
			var answer := _format_clock(result_hour, result_minute)
			return _choice_task(prompt, prompt, answer, _clock_choices(result_hour, result_minute, rng, not day_hours, primary))


static func _money_task(rng: RandomNumberGenerator, grade: int) -> Dictionary:
	var cap := 500 if grade <= 2 else 2000
	var first := rng.randi_range(3, maxi(3, cap / 10)) * 10
	var second := rng.randi_range(1, maxi(1, cap / 20)) * 10
	var mode := rng.randi_range(0, 3)
	match mode:
		0:
			var total := first + second
			var prompt := "Ein Spielzeug kostet %s. Ein Buch kostet %s. Wie viel kosten beide zusammen?" % [_format_euro(first), _format_euro(second)]
			return _choice_task(prompt, prompt, _format_euro(total), _money_choices(total, rng))
		1:
			if first <= second:
				first = second + rng.randi_range(1, 20) * 10
			var rest := first - second
			var prompt := "Du hast %s. Du gibst %s aus. Wie viel bleibt übrig?" % [_format_euro(first), _format_euro(second)]
			return _choice_task(prompt, prompt, _format_euro(rest), _money_choices(rest, rng))
		2:
			var price := rng.randi_range(1, maxi(1, cap / 20)) * 10
			var pay_options: Array[int] = [200, 500, 1000, 2000]
			var paid := 0
			for note in pay_options:
				if note > price:
					paid = note
					break
			if paid <= price:
				paid = (int(price / 100) + 1) * 100
			var change := paid - price
			var prompt := "Du kaufst eine Limo für %s und zahlst mit %s. Wie viel Wechselgeld bekommst du?" % [_format_euro(price), _format_euro(paid)]
			return _choice_task(prompt, prompt, _format_euro(change), _money_choices(change, rng))
		_:
			var euro := rng.randi_range(2, 9 if grade <= 2 else 20)
			var cent := rng.randi_range(0, 99)
			var prompt := "Wie viel Cent sind %d € und %d Cent?" % [euro, cent]
			return _numpad_task(prompt, prompt, euro * 100 + cent)


static func _times_task(rng: RandomNumberGenerator, grade: int) -> Dictionary:
	var rows: Array[int] = [1, 2, 5, 10]
	if grade >= 3:
		rows = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
	var row := int(rows[rng.randi_range(0, rows.size() - 1)])
	var level := clampi(grade - 1, 1, 3)
	return _times_table_task(row, level, rng)


static func _times_table_task(row: int, level: int, rng: RandomNumberGenerator) -> Dictionary:
	var max_factor := 5 if level <= 1 else 10
	var factor := rng.randi_range(1, max_factor)
	var product := row * factor
	var mode := rng.randi_range(0, 2)
	match mode:
		0:
			var prompt := "%d × %d = ?" % [row, factor]
			return _numpad_task(prompt, "Wie viel ist %d mal %d?" % [row, factor], product)
		1:
			var prompt := "%d × ? = %d" % [row, product]
			var choice_values: Array[int] = [factor]
			for delta in [1, -1, 2, -2, 3, -3]:
				if choice_values.size() >= 3:
					break
				var candidate := factor + int(delta)
				if candidate >= 1 and candidate <= 10 and not choice_values.has(candidate):
					choice_values.append(candidate)
			var choices: Array[String] = []
			for value in choice_values:
				choices.append(str(value))
			return _choice_task(prompt, "Welche Zahl fehlt in der Malreihe?", str(factor), _shuffled(choices, rng))
		_:
			var prompt := "%d ÷ %d = ?" % [product, row]
			return _numpad_task(prompt, "Wie oft passt die %d in die %d?" % [row, product], factor)


static func _visual_math_task(rng: RandomNumberGenerator) -> Dictionary:
	var item: Dictionary = VISUAL_ITEMS[rng.randi_range(0, VISUAL_ITEMS.size() - 1)] as Dictionary
	var icon := str(item.get("icon", "res://assets/ui/icon_lemon.png"))
	var singular := str(item.get("singular", "Zitrone"))
	var plural := str(item.get("plural", "Zitronen"))
	var operation := "+" if rng.randi_range(0, 1) == 0 else "-"
	var left := 0
	var right := 0
	var answer := 0
	var prompt := ""
	var spoken := ""
	if operation == "+":
		left = rng.randi_range(1, 4)
		right = rng.randi_range(1, 4)
		answer = left + right
		var left_phrase := _sentence_phrase(_count_phrase(left, item))
		var right_phrase := _count_phrase(right, item)
		prompt = "%s und %s. Wie viele sind es zusammen?" % [left_phrase, right_phrase]
		spoken = "%s plus %s. Wie viele sind es zusammen?" % [left_phrase, right_phrase]
	else:
		left = rng.randi_range(2, 6)
		right = rng.randi_range(1, left - 1)
		answer = left - right
		var left_phrase := _sentence_phrase(_count_phrase(left, item))
		var right_phrase := _count_phrase(right, item, true)
		prompt = "%s. Nimm %s weg. Wie viele bleiben?" % [left_phrase, right_phrase]
		spoken = "%s minus %s. Wie viele bleiben übrig?" % [left_phrase, right_phrase]
	return {
		"type": "visual_numpad",
		"prompt": prompt,
		"spoken": spoken,
		"answer": str(answer),
		"icon": icon,
		"left": left,
		"right": right,
		"operator": operation,
		"unit_singular": singular,
		"unit_plural": plural
	}


static func _drag_count_task(rng: RandomNumberGenerator) -> Dictionary:
	var item: Dictionary = VISUAL_ITEMS[rng.randi_range(0, VISUAL_ITEMS.size() - 1)] as Dictionary
	var icon := str(item.get("icon", "res://assets/ui/icon_lemon.png"))
	var singular := str(item.get("singular", "Zitrone"))
	var plural := str(item.get("plural", "Zitronen"))
	var target := rng.randi_range(1, 5)
	var available := mini(8, target + rng.randi_range(2, 3))
	var container := "Korb" if rng.randi_range(0, 1) == 0 else "Kiste"
	var target_phrase := _count_phrase(target, item, true)
	var prompt := ""
	if container == "Korb":
		prompt = "Füge %s in den Korb." % target_phrase
	else:
		prompt = "Sortiere %s in die Kiste." % target_phrase
	return {
		"type": "drag_count",
		"prompt": prompt,
		"spoken": prompt,
		"answer": str(target),
		"item_image": icon,
		"item_label": singular,
		"item_plural": plural,
		"container_label": container,
		"available": available
	}


static func _random_visual_item(rng: RandomNumberGenerator) -> Dictionary:
	return VISUAL_ITEMS[rng.randi_range(0, VISUAL_ITEMS.size() - 1)] as Dictionary


static func _count_task(rng: RandomNumberGenerator) -> Dictionary:
	var item := _random_visual_item(rng)
	var count := rng.randi_range(1, 10)
	var plural := str(item.get("plural", "Zitronen"))
	var prompt := "Wie viele %s sind es?" % plural
	return {
		"type": "visual_numpad",
		"prompt": prompt,
		"spoken": prompt,
		"answer": str(count),
		"icon": str(item.get("icon", "res://assets/ui/icon_lemon.png")),
		"left": count,
		"right": 0,
		"operator": "",
		"unit_singular": str(item.get("singular", "Zitrone")),
		"unit_plural": plural
	}


static func _compare_groups_task(rng: RandomNumberGenerator) -> Dictionary:
	var item := _random_visual_item(rng)
	var left := rng.randi_range(1, 6)
	var right := rng.randi_range(1, 6)
	var answer := "links" if left > right else ("rechts" if right > left else "gleich viele")
	var plural := str(item.get("plural", "Zitronen"))
	var prompt := "Sind links mehr, rechts mehr oder gleich viele %s?" % plural
	return {
		"type": "visual_choice",
		"prompt": prompt,
		"spoken": prompt,
		"answer": answer,
		"choices": ["links", "rechts", "gleich viele"],
		"icon": str(item.get("icon", "res://assets/ui/icon_lemon.png")),
		"left": left,
		"right": right,
		"operator": "?",
		"unit_singular": str(item.get("singular", "Zitrone")),
		"unit_plural": plural
	}


static func _visual_operation_task(operation: String, rng: RandomNumberGenerator) -> Dictionary:
	var item := _random_visual_item(rng)
	var left := 0
	var right := 0
	var answer := 0
	var prompt := ""
	var spoken := ""
	if operation == "+":
		left = rng.randi_range(1, 4)
		right = rng.randi_range(1, 4)
		answer = left + right
		var left_phrase := _sentence_phrase(_count_phrase(left, item))
		var right_phrase := _count_phrase(right, item)
		prompt = "%s und %s. Wie viele sind es zusammen?" % [left_phrase, right_phrase]
		spoken = prompt
	else:
		left = rng.randi_range(2, 6)
		right = rng.randi_range(1, left - 1)
		answer = left - right
		var left_phrase := _sentence_phrase(_count_phrase(left, item))
		var right_phrase := _count_phrase(right, item, true)
		prompt = "%s. Nimm %s weg. Wie viele bleiben?" % [left_phrase, right_phrase]
		spoken = prompt
	return {
		"type": "visual_numpad",
		"prompt": prompt,
		"spoken": spoken,
		"answer": str(answer),
		"icon": str(item.get("icon", "res://assets/ui/icon_lemon.png")),
		"left": left,
		"right": right,
		"operator": operation,
		"unit_singular": str(item.get("singular", "Zitrone")),
		"unit_plural": str(item.get("plural", "Zitronen"))
	}

static func _shapes_picture_task(rng: RandomNumberGenerator) -> Dictionary:
	var shape_names: Array[String] = ["Dreieck", "Quadrat", "Rechteck", "Kreis"]
	var answer := shape_names[rng.randi_range(0, shape_names.size() - 1)]
	var prompt := ""
	var mode := rng.randi_range(0, 2)
	if mode == 0:
		prompt = "Drücke auf das %s." % answer
	elif mode == 1:
		prompt = "Wo ist das %s?" % answer
	else:
		var property_mode := rng.randi_range(0, 3)
		match property_mode:
			0:
				answer = "Dreieck"
				prompt = "Welche Form hat genau 3 Ecken?"
			1:
				answer = "Quadrat"
				prompt = "Welche Form hat 4 gleich lange Seiten?"
			2:
				answer = "Rechteck"
				prompt = "Welche Form hat 4 Ecken, aber nicht alle Seiten sind gleich lang?"
			_:
				answer = "Kreis"
				prompt = "Welche Form ist rund?"
	var shuffled := _shuffled(shape_names, rng)
	var choices: Array[Dictionary] = []
	for shape_name in shuffled:
		choices.append({
			"value": shape_name,
			"label": shape_name,
			"image": str(SHAPE_IMAGES.get(shape_name, ""))
		})
	return {
		"type": "choice",
		"prompt": prompt,
		"spoken": prompt,
		"answer": answer,
		"choices": choices
	}


static func _sequence_task(rng: RandomNumberGenerator) -> Dictionary:
	var step := 1
	var start := rng.randi_range(1, 7)
	if rng.randi_range(0, 1) == 1:
		step = 2
		start = rng.randi_range(1, 4)
	var first := start
	var second := start + step
	var third := start + step * 2
	var answer := start + step * 3
	var prompt := "%d, %d, %d, ?" % [first, second, third]
	return _numpad_task(prompt, "Setze die Reihe fort: %s" % prompt, answer)


static func _numbers_20_task(rng: RandomNumberGenerator) -> Dictionary:
	if rng.randi_range(0, 1) == 0:
		var value := rng.randi_range(1, 19)
		var prompt := "Welche Zahl kommt nach der %s?" % _number_noun(value)
		return _numpad_task(prompt, prompt, value + 1)
	var value := rng.randi_range(2, 20)
	var prompt := "Welche Zahl kommt vor der %s?" % _number_noun(value)
	return _numpad_task(prompt, prompt, value - 1)


static func _compare_numbers_task(rng: RandomNumberGenerator, limit: int) -> Dictionary:
	var a := rng.randi_range(1, limit)
	var b := rng.randi_range(1, limit)
	var answer := "<" if a < b else (">" if a > b else "=")
	var prompt := "Vergleiche: %d ? %d" % [a, b]
	var spoken := "Ist %d kleiner, größer oder gleich %d?" % [a, b]
	return _choice_task(prompt, spoken, answer, _shuffled(["<", ">", "="], rng))


static func _decompose_task(rng: RandomNumberGenerator) -> Dictionary:
	var part := rng.randi_range(0, 10)
	var answer := 10 - part
	var prompt := "10 = %d + ?" % part
	return _numpad_task(prompt, "Welche Zahl fehlt? 10 ist %d plus wie viel?" % part, answer)


static func _number_house_task(rng: RandomNumberGenerator, grade: int) -> Dictionary:
	var roof := rng.randi_range(6, 10)
	if grade >= 2:
		roof = rng.randi_range(21, 100)
	var left := rng.randi_range(1, roof - 1)
	var right := roof - left
	var missing_left := rng.randi_range(0, 1) == 0
	var answer := left if missing_left else right
	var prompt := ""
	if missing_left:
		prompt = "Zahlenhaus: Oben %d, rechts %d. Welche Zahl fehlt links?" % [roof, right]
	else:
		prompt = "Zahlenhaus: Oben %d, links %d. Welche Zahl fehlt rechts?" % [roof, left]
	var known := right if missing_left else left
	return {
		"type": "puzzle",
		"puzzle_kind": "number_house",
		"prompt": prompt,
		"spoken": "Im Zahlenhaus steht oben %d. Auf einer Seite steht %d. Welche Zahl fehlt auf der anderen Seite?" % [roof, known],
		"answer": str(answer),
		"roof": roof,
		"left": left,
		"right": right,
		"missing": "left" if missing_left else "right"
	}


static func _missing_number_task(rng: RandomNumberGenerator, limit: int) -> Dictionary:
	var total := rng.randi_range(2, limit)
	var part := rng.randi_range(1, total - 1)
	var other := total - part
	var equation: Array[String] = []
	var answer := 0
	match rng.randi_range(0, 3):
		0:
			equation = [str(part), "+", "?", "=", str(total)]
			answer = other
		1:
			equation = ["?", "+", str(other), "=", str(total)]
			answer = part
		2:
			equation = [str(total), "-", "?", "=", str(part)]
			answer = other
		_:
			equation = ["?", "-", str(other), "=", str(part)]
			answer = total
	var prompt := "Trage die passende Zahl ein: " + " ".join(equation)
	return {
		"type": "puzzle",
		"puzzle_kind": "missing_number",
		"prompt": prompt,
		"spoken": prompt,
		"answer": str(answer),
		"equation": equation
	}


static func _clock_read_task(rng: RandomNumberGenerator, grade: int) -> Dictionary:
	var minute_values: Array = CLOCK_MINUTES_K1 if grade <= 1 else CLOCK_MINUTES
	var hour := rng.randi_range(1, 12)
	var minute := int(minute_values[rng.randi_range(0, minute_values.size() - 1)])
	var answer := "%02d:%02d" % [hour, minute]
	var options: Array[String] = [answer]
	var guard := 0
	while options.size() < 4 and guard < 60:
		guard += 1
		var choice_hour := hour
		var choice_minute := minute
		match rng.randi_range(0, 2):
			0:
				choice_hour = posmod(hour + rng.randi_range(1, 3) - 1, 12) + 1
			1:
				choice_minute = int(minute_values[rng.randi_range(0, minute_values.size() - 1)])
			_:
				choice_hour = posmod(hour - rng.randi_range(1, 3) - 1, 12) + 1
		var candidate := "%02d:%02d" % [choice_hour, choice_minute]
		if not options.has(candidate):
			options.append(candidate)
	if options.size() < 3:
		options.append("%02d:%02d" % [posmod(hour, 12) + 1, posmod(minute + 30, 60)])
	var person := str(NAMES[rng.randi_range(0, NAMES.size() - 1)])
	var prompt := "%s schaut auf die Uhr. Wie viel Uhr ist es?" % person
	return {
		"type": "puzzle",
		"puzzle_kind": "clock_read",
		"prompt": prompt,
		"spoken": prompt,
		"answer": answer,
		"clock_hour": hour,
		"clock_minute": minute,
		"choices": options
	}


static func _number_trace_task(rng: RandomNumberGenerator) -> Dictionary:
	var digit := str(rng.randi_range(0, 9))
	var prompt := "Spure die Zahl %s mit dem Finger nach." % digit
	return {
		"type": "puzzle",
		"puzzle_kind": "number_trace",
		"prompt": prompt,
		"spoken": prompt,
		"answer": digit,
		"glyph": digit,
		"waypoints": (DIGIT_WAYPOINTS.get(digit, []) as Array).duplicate(true),
		"min_coverage": 0.4,
		"trace_tolerance": 0.22
	}


static func _add_sub_task(rng: RandomNumberGenerator, limit: int) -> Dictionary:
	var active_limit := limit
	if difficulty < 0.95:
		active_limit = maxi(5, int(round(float(limit) * 0.8)))
	if rng.randi_range(0, 1) == 0:
		var a := rng.randi_range(1, active_limit - 1)
		var b := rng.randi_range(1, active_limit - a)
		var prompt := "%d + %d = ?" % [a, b]
		return _numpad_task(prompt, "Wie viel ist %d plus %d?" % [a, b], a + b)
	var a := rng.randi_range(2, active_limit)
	var b := rng.randi_range(1, a)
	var prompt := "%d - %d = ?" % [a, b]
	return _numpad_task(prompt, "Wie viel ist %d minus %d?" % [a, b], a - b)


static func _double_half_task(rng: RandomNumberGenerator) -> Dictionary:
	if rng.randi_range(0, 1) == 0:
		var value := rng.randi_range(1, 10)
		var prompt := "Was ist das Doppelte von %d?" % value
		return _numpad_task(prompt, prompt, value * 2)
	var half := rng.randi_range(1, 10)
	var value := half * 2
	var prompt := "Was ist die Hälfte von %d?" % value
	return _numpad_task(prompt, prompt, half)


static func _cross_ten_task(rng: RandomNumberGenerator) -> Dictionary:
	if rng.randi_range(0, 1) == 0:
		var a := rng.randi_range(5, 9)
		var b := rng.randi_range(11 - a, 9)
		var prompt := "%d + %d = ?" % [a, b]
		return _numpad_task(prompt, "Wie viel ist %d plus %d?" % [a, b], a + b)
	var a := rng.randi_range(11, 20)
	var b := rng.randi_range(2, 9)
	var result := a - b
	if result < 0:
		b = a
		result = 0
	var prompt := "%d - %d = ?" % [a, b]
	return _numpad_task(prompt, "Wie viel ist %d minus %d?" % [a, b], result)


static func _money_coins_task(rng: RandomNumberGenerator) -> Dictionary:
	var coins: Array[int] = [50, 100, 200, 500, 1000]
	var first := coins[rng.randi_range(0, coins.size() - 1)]
	var second := coins[rng.randi_range(0, coins.size() - 1)]
	var total := first + second
	var prompt := "Du hast %s und %s. Wie viel Geld ist das?" % [_coin_label(first), _coin_label(second)]
	return _choice_task(prompt, prompt, _format_euro(total), _money_choices(total, rng))


static func _coin_label(cents: int) -> String:
	if cents < 100:
		return "%d ct" % cents
	return "%d €" % int(cents / 100)


static func _word_problem_task(level: int, rng: RandomNumberGenerator) -> Dictionary:
	var name: String = str(NAMES[rng.randi_range(0, NAMES.size() - 1)])
	var prompt := ""
	var answer := 0
	match level:
		1:
			var template := rng.randi_range(0, 7)
			match template:
				0:
					var a := rng.randi_range(2, 12)
					var b := rng.randi_range(2, 20 - a)
					prompt = "%s hat %d Äpfel. %s bekommt %d dazu. Wie viele Äpfel hat %s?" % [name, a, name, b, name]
					answer = a + b
				1:
					var a := rng.randi_range(2, 20)
					var b := rng.randi_range(2, a)
					prompt = "%s hat %d Stifte und gibt %d ab. Wie viele bleiben?" % [name, a, b]
					answer = a - b
				2:
					var a := rng.randi_range(2, 12)
					var b := rng.randi_range(2, 20 - a)
					prompt = "Im Korb liegen %d Bälle. %s legt %d dazu. Wie viele sind es?" % [a, name, b]
					answer = a + b
				3:
					var a := rng.randi_range(2, 20)
					var b := rng.randi_range(2, a)
					prompt = "Auf dem Tisch stehen %d Becher. %s nimmt %d weg. Wie viele bleiben?" % [a, name, b]
					answer = a - b
				4:
					var a := rng.randi_range(2, 12)
					var b := rng.randi_range(2, 20 - a)
					prompt = "%s sammelt %d Muscheln und bekommt %d dazu. Wie viele hat %s?" % [name, a, b, name]
					answer = a + b
				5:
					var a := rng.randi_range(2, 15)
					var b := rng.randi_range(2, 20 - a)
					prompt = "Es sind %d Kinder im Raum. %d kommen dazu. Wie viele sind es?" % [a, b]
					answer = a + b
				6:
					var a := rng.randi_range(2, 20)
					var b := rng.randi_range(2, a)
					prompt = "Ein Baum hat %d Äpfel. %d fallen herunter. Wie viele bleiben?" % [a, b]
					answer = a - b
				_:
					var a := rng.randi_range(2, 20)
					var b := rng.randi_range(2, a)
					prompt = "%s hat %d Murmeln und gibt %d ab. Wie viele bleiben?" % [name, a, b]
					answer = a - b
		2:
			var template := rng.randi_range(0, 9)
			match template:
				0:
					var ones_a := rng.randi_range(2, 9)
					var ones_b := rng.randi_range(10 - ones_a, 9)
					var tens_a := rng.randi_range(1, 6)
					var tens_b := rng.randi_range(1, 8 - tens_a)
					var a := tens_a * 10 + ones_a
					var b := tens_b * 10 + ones_b
					prompt = "In der Klasse sind %d Kinder. %d kommen dazu. Wie viele sind es?" % [a, b]
					answer = a + b
				1:
					var ones_a := rng.randi_range(0, 8)
					var ones_b := rng.randi_range(ones_a + 1, 9)
					var tens_a := rng.randi_range(3, 9)
					var tens_b := rng.randi_range(1, tens_a - 1)
					var a := tens_a * 10 + ones_a
					var b := tens_b * 10 + ones_b
					prompt = "Im Kasten sind %d Stifte. %s nimmt %d heraus. Wie viele bleiben?" % [a, name, b]
					answer = a - b
				2:
					var a := rng.randi_range(25, 55)
					var b := rng.randi_range(10, 30)
					var c := rng.randi_range(5, mini(20, a + b - 1))
					prompt = "In der Klasse sind %d Kinder. %d kommen dazu, %d gehen. Wie viele sind noch da?" % [a, b, c]
					answer = a + b - c
				3:
					var price := rng.randi_range(6, 12)
					var count := rng.randi_range(2, 4)
					prompt = "Ein Heft kostet %d €. %s kauft %d Hefte und zahlt mit 50 €. Wie viel Wechselgeld?" % [price, name, count]
					answer = 50 - price * count
				4:
					var per_child := rng.randi_range(2, 6)
					var children := rng.randi_range(3, 8)
					var total := per_child * children
					prompt = "%d Bonbons werden gerecht auf %d Kinder verteilt. Wie viele bekommt jedes Kind?" % [total, children]
					answer = per_child
				5:
					var a := rng.randi_range(40, 95)
					var b := rng.randi_range(15, a - 1)
					prompt = "Im Bus sitzen %d Kinder, im Zug %d. Wie viele Kinder sitzen mehr im Bus?" % [a, b]
					answer = a - b
				6:
					var a := rng.randi_range(15, 45)
					var b := rng.randi_range(10, 30)
					prompt = "Ein Buch kostet %d € und ein Spiel %d €. Wie viel kosten beide zusammen?" % [a, b]
					answer = a + b
				7:
					var a := rng.randi_range(60, 100)
					var b := rng.randi_range(15, 40)
					prompt = "Ein Band ist %d cm lang. %s schneidet %d cm ab. Wie viele Zentimeter bleiben?" % [a, name, b]
					answer = a - b
				8:
					var rows := rng.randi_range(2, 6)
					var per_row := rng.randi_range(3, 8)
					prompt = "Im Regal stehen %d Reihen mit je %d Büchern. Wie viele Bücher sind es?" % [rows, per_row]
					answer = rows * per_row
				_:
					var a := rng.randi_range(25, 85)
					prompt = "Ein Sparziel sind 100 €. %s hat schon %d €. Wie viel fehlt noch?" % [name, a]
					answer = 100 - a
		3:
			var template := rng.randi_range(0, 11)
			match template:
				0:
					var a := rng.randi_range(350, 650)
					var b := rng.randi_range(120, 250)
					var c := rng.randi_range(50, mini(150, a + b - 1))
					prompt = "Ein Lager hat %d Kisten. %d kommen dazu, %d werden abgeholt. Wie viele sind es?" % [a, b, c]
					answer = a + b - c
				1:
					var a := rng.randi_range(500, 980)
					var b := rng.randi_range(120, a - 1)
					prompt = "Ein See hat %d Fische. %d werden gefangen. Wie viele bleiben?" % [a, b]
					answer = a - b
				2:
					var first := rng.randi_range(12, 25)
					var second := rng.randi_range(8, 20)
					var third := rng.randi_range(5, 15)
					prompt = "Ein Spiel kostet %d €, ein Buch %d € und ein Stift %d €. %s zahlt mit 100 €. Wie viel Wechselgeld?" % [first, second, third, name]
					answer = 100 - first - second - third
				3:
					var a := rng.randi_range(12, 49)
					var b := rng.randi_range(3, 8)
					prompt = "Ein Karton enthält %d Packungen mit je %d Stiften. Wie viele Stifte sind es?" % [a, b]
					answer = a * b
				4:
					var total := rng.randi_range(120, 300)
					var per_box := rng.randi_range(6, 12)
					prompt = "%d Stifte werden in Kartons zu je %d Stiften gepackt. Wie viele volle Kartons sind es?" % [total, per_box]
					answer = int(total / per_box)
				5:
					var meters := rng.randi_range(2, 5)
					var centimeters := rng.randi_range(10, 90)
					var cut := rng.randi_range(50, 150)
					prompt = "Ein Seil ist %d m %d cm lang. %s schneidet %d cm ab. Wie viele Zentimeter bleiben?" % [meters, centimeters, name, cut]
					answer = meters * 100 + centimeters - cut
				6:
					var boxes := rng.randi_range(3, 6)
					var grams := rng.randi_range(200, 500)
					prompt = "Ein Paket wiegt %d g. Wie viel wiegen %d Pakete zusammen?" % [grams, boxes]
					answer = boxes * grams
				7:
					var start_hour := rng.randi_range(9, 14)
					var start_minute := rng.randi_range(0, 50)
					var duration := rng.randi_range(85, 170)
					var end_total := start_hour * 60 + start_minute + duration
					var end_hour := int(end_total / 60)
					var end_minute := end_total % 60
					prompt = "Ein Ausflug beginnt um %02d:%02d Uhr und endet um %02d:%02d Uhr. Wie viele Minuten dauert er?" % [start_hour, start_minute, end_hour, end_minute]
					answer = duration
				8:
					var tickets := rng.randi_range(3, 6)
					var price := rng.randi_range(7, 15)
					var snack := rng.randi_range(3, 8)
					prompt = "Eine Eintrittskarte kostet %d €. %s kauft %d Karten und einen Snack für %d €. Wie viel zahlt %s?" % [price, name, tickets, snack, name]
					answer = tickets * price + snack
				9:
					var a := rng.randi_range(400, 950)
					var b := rng.randi_range(120, a - 1)
					prompt = "Ein Dorf hat %d Einwohner, ein Nachbarort %d. Wie viele Einwohner hat das Dorf mehr?" % [a, b]
					answer = a - b
				10:
					var a := rng.randi_range(250, 850)
					prompt = "Ein Sparziel sind 1000 €. %s hat schon %d €. Wie viel fehlt noch?" % [name, a]
					answer = 1000 - a
				_:
					var children := rng.randi_range(4, 8)
					var per_child := rng.randi_range(12, 25)
					var total := children * per_child
					prompt = "%d Karten werden gerecht auf %d Kinder verteilt. Wie viele Karten bekommt jedes Kind?" % [total, children]
					answer = per_child
		4:
			var template := rng.randi_range(0, 11)
			match template:
				0:
					var price := rng.randi_range(8, 18)
					var count := rng.randi_range(3, 5)
					var discount := rng.randi_range(5, 15)
					prompt = "Ein Spiel kostet %d €. %s kauft %d Stück und bekommt %d € Rabatt. %s zahlt mit 100 €. Wie viel Wechselgeld?" % [price, name, count, discount, name]
					answer = 100 - price * count + discount
				1:
					var total := rng.randi_range(120, 360)
					var per_bus := rng.randi_range(6, 12)
					prompt = "%d Kinder fahren mit Bussen. In einen Bus passen %d Kinder. Wie viele Busse werden mindestens gebraucht?" % [total, per_bus]
					answer = int((total + per_bus - 1) / per_bus)
				2:
					var a := rng.randi_range(15, 35)
					var b := rng.randi_range(15, 35)
					var c := rng.randi_range(15, 35)
					var d := rng.randi_range(15, 35)
					var rest := (a + b + c + d) % 4
					if rest != 0:
						d += 4 - rest
					prompt = "An vier Tagen liest %s %d, %d, %d und %d Seiten. Wie viele Seiten sind es durchschnittlich pro Tag?" % [name, a, b, c, d]
					answer = int((a + b + c + d) / 4)
				3:
					var length := rng.randi_range(6, 15)
					var width := rng.randi_range(3, 10)
					var price := rng.randi_range(2, 5)
					prompt = "Ein Garten ist %d m lang und %d m breit. Ein Zaun kostet %d € pro Meter. Wie viel kostet der ganze Zaun?" % [length, width, price]
					answer = 2 * (length + width) * price
				4:
					var kilometers := rng.randi_range(2, 8)
					var meters := rng.randi_range(150, 850)
					var extra := rng.randi_range(250, 900)
					prompt = "Ein Lauf ist %d km %d m lang. %s läuft noch %d m. Wie viele Meter sind es insgesamt?" % [kilometers, meters, name, extra]
					answer = kilometers * 1000 + meters + extra
				5:
					var rows := rng.randi_range(12, 35)
					var per_row := rng.randi_range(12, 24)
					prompt = "Ein Saal hat %d Reihen mit je %d Stühlen. Wie viele Stühle sind es?" % [rows, per_row]
					answer = rows * per_row
				6:
					var total := rng.randi_range(250, 850)
					var per_box := rng.randi_range(6, 12)
					prompt = "%d Stifte werden in Kartons zu je %d Stiften gepackt. Wie viele volle Kartons werden gepackt?" % [total, per_box]
					answer = int(total / per_box)
				7:
					var start_hour := rng.randi_range(9, 14)
					var start_minute := rng.randi_range(0, 50)
					var duration := rng.randi_range(95, 175)
					var end_total := start_hour * 60 + start_minute + duration
					var end_hour := int(end_total / 60)
					var end_minute := end_total % 60
					prompt = "Ein Ausflug beginnt um %02d:%02d Uhr und endet um %02d:%02d Uhr. Wie viele Minuten dauert er?" % [start_hour, start_minute, end_hour, end_minute]
					answer = duration
				8:
					var total := rng.randi_range(15, 30) * 4
					prompt = "Ein Kuchen hat %d Stücke. %s isst drei Viertel davon. Wie viele Stücke sind es?" % [total, name]
					answer = int(total * 3 / 4)
				9:
					var a := rng.randi_range(1250, 4800)
					var b := rng.randi_range(150, 900)
					var c := rng.randi_range(120, 750)
					prompt = "Ein Verein hat %d Mitglieder. %d kommen, %d gehen. Wie viele sind es jetzt?" % [a, b, c]
					answer = a + b - c
				10:
					var budget := rng.randi_range(150, 250)
					var first := rng.randi_range(25, 60)
					var second := rng.randi_range(15, 50)
					prompt = "Ein Verein hat %d €. Er kauft ein Buch für %d € und ein Spiel für %d €. Wie viel Geld bleibt?" % [budget, first, second]
					answer = budget - first - second
				_:
					var base := rng.randi_range(50, 125) * 4
					var persons := rng.randi_range(8, 16)
					prompt = "Für 4 Personen braucht man %d g Mehl. Wie viel Gramm braucht man für %d Personen?" % [base, persons]
					answer = int(base * persons / 4)
	return _numpad_task(prompt, prompt, answer)


static func _place_value_task(scale: int, rng: RandomNumberGenerator) -> Dictionary:
	# Die gefragte Stelle muss in der Zahl tatsächlich vorkommen und soll
	# ungleich 0 sein, damit keine sinnlosen/tückischen „0“-Fragen entstehen.
	if scale == 100:
		var mode := rng.randi_range(0, 2)
		var tens := rng.randi_range(1, 9)
		var ones := rng.randi_range(1 if mode > 0 else 0, 9)
		var value := tens * 10 + ones
		if mode == 0:
			var prompt := "Wie viele Zehner hat %d?" % value
			return _numpad_task(prompt, prompt, tens)
		if mode == 1:
			var prompt := "Wie viele Einer hat %d?" % value
			return _numpad_task(prompt, prompt, ones)
		var prompt := "Welche Zahl hat %s und %s?" % [_place_count(tens, "Zehner"), _place_count(ones, "Einer")]
		return _numpad_task(prompt, prompt, value)
	if scale == 1000:
		var mode := rng.randi_range(0, 3)
		var hundreds := rng.randi_range(1, 9)
		var tens := rng.randi_range(1 if mode == 1 or mode == 3 else 0, 9)
		var ones := rng.randi_range(1 if mode == 2 or mode == 3 else 0, 9)
		var value := hundreds * 100 + tens * 10 + ones
		if mode == 0:
			var prompt := "Wie viele Hunderter hat %d?" % value
			return _numpad_task(prompt, prompt, hundreds)
		if mode == 1:
			var prompt := "Wie viele Zehner hat %d?" % value
			return _numpad_task(prompt, prompt, tens)
		if mode == 2:
			var prompt := "Wie viele Einer hat %d?" % value
			return _numpad_task(prompt, prompt, ones)
		var prompt := "Welche Zahl hat %s, %s und %s?" % [_place_count(hundreds, "Hunderter"), _place_count(tens, "Zehner"), _place_count(ones, "Einer")]
		return _numpad_task(prompt, prompt, value)
	var mode := rng.randi_range(0, 3)
	var hundred_thousands := 0
	var ten_thousands := 0
	var thousands := 0
	match mode:
		0:
			# Hunderttausender-Frage: mindestens sechsstellig.
			hundred_thousands = rng.randi_range(1, 9)
			ten_thousands = rng.randi_range(0, 9)
			thousands = rng.randi_range(0, 9)
		1:
			# Zehntausender-Frage: mindestens fünfstellig, Zehntausender-Ziffer > 0.
			hundred_thousands = rng.randi_range(0, 9)
			ten_thousands = rng.randi_range(1, 9)
			thousands = rng.randi_range(0, 9)
		2:
			# Tausender-Frage: mindestens vierstellig, Tausender-Ziffer > 0.
			hundred_thousands = rng.randi_range(0, 9)
			ten_thousands = rng.randi_range(0, 9)
			thousands = rng.randi_range(1, 9)
		_:
			# „Welche Zahl hat …“ mit sechsstelligen, gut lesbaren Anteilen.
			hundred_thousands = rng.randi_range(1, 9)
			ten_thousands = rng.randi_range(1, 9)
			thousands = rng.randi_range(1, 9)
	var value := hundred_thousands * 100000 + ten_thousands * 10000 + thousands * 1000 + rng.randi_range(0, 999)
	if mode == 0:
		var prompt := "Wie viele Hunderttausender hat %d?" % value
		return _numpad_task(prompt, prompt, hundred_thousands)
	if mode == 1:
		var prompt := "Wie viele Zehntausender hat %d?" % value
		return _numpad_task(prompt, prompt, ten_thousands)
	if mode == 2:
		var prompt := "Wie viele Tausender hat %d?" % value
		return _numpad_task(prompt, prompt, thousands)
	var prompt := "Welche Zahl hat %s, %s und %s?" % [_place_count(hundred_thousands, "Hunderttausender"), _place_count(ten_thousands, "Zehntausender"), _place_count(thousands, "Tausender")]
	return _numpad_task(prompt, prompt, hundred_thousands * 100000 + ten_thousands * 10000 + thousands * 1000)


static func _add_sub_100_task(carry: bool, rng: RandomNumberGenerator) -> Dictionary:
	var use_add := rng.randi_range(0, 1) == 0
	if use_add:
		var tens_a := rng.randi_range(1, 8)
		var tens_b := rng.randi_range(1, 8)
		var ones_a := rng.randi_range(0, 9)
		var ones_b := rng.randi_range(0, 9)
		if carry:
			ones_b = rng.randi_range(10 - ones_a, 9)
			tens_a = rng.randi_range(1, 5)
			tens_b = rng.randi_range(1, 8 - tens_a)
		else:
			ones_b = rng.randi_range(0, 9 - ones_a)
			if tens_a + tens_b > 9:
				tens_b = 9 - tens_a
		var a := tens_a * 10 + ones_a
		var b := tens_b * 10 + ones_b
		var prompt := "%d + %d = ?" % [a, b]
		return _numpad_task(prompt, "Wie viel ist %d plus %d?" % [a, b], a + b)
	var tens_a := rng.randi_range(2, 9)
	var ones_a := rng.randi_range(0, 9)
	var tens_b := rng.randi_range(1, tens_a - 1)
	var ones_b := rng.randi_range(0, 9)
	if carry:
		ones_b = rng.randi_range(ones_a + 1, 9)
	else:
		ones_b = rng.randi_range(0, ones_a)
	var a := tens_a * 10 + ones_a
	var b := tens_b * 10 + ones_b
	var prompt := "%d - %d = ?" % [a, b]
	return _numpad_task(prompt, "Wie viel ist %d minus %d?" % [a, b], a - b)


static func _times_choice_task(rows: Array[int], rng: RandomNumberGenerator) -> Dictionary:
	var row := rows[rng.randi_range(0, rows.size() - 1)]
	var factor_max := 8 if difficulty < 0.95 else 10
	var factor := rng.randi_range(1, factor_max)
	var product := row * factor
	if rng.randi_range(0, 1) == 0:
		var prompt := "%d × %d = ?" % [row, factor]
		return _numpad_task(prompt, "Wie viel ist %d mal %d?" % [row, factor], product)
	var prompt := "%d × ? = %d" % [row, product]
	return _numpad_task(prompt, "Welche Zahl fehlt in der Malreihe?", factor)


static func _division_task(rng: RandomNumberGenerator) -> Dictionary:
	var max_value := 8 if difficulty < 0.95 else 10
	var divisor := rng.randi_range(2, max_value)
	var quotient := rng.randi_range(1, max_value)
	var dividend := divisor * quotient
	var prompt := "%d ÷ %d = ?" % [dividend, divisor]
	return _numpad_task(prompt, "Wie viel ist %d geteilt durch %d?" % [dividend, divisor], quotient)


static func _length_cm_m_task(rng: RandomNumberGenerator) -> Dictionary:
	if rng.randi_range(0, 1) == 0:
		var meters := rng.randi_range(1, 10)
		var prompt := "%d m = ? cm" % meters
		return _numpad_task(prompt, "Wie viele Zentimeter sind %d Meter?" % meters, meters * 100)
	var centimeters := rng.randi_range(1, 10) * 100
	var prompt := "%d cm = ? m" % centimeters
	return _numpad_task(prompt, "Wie viele Meter sind %d Zentimeter?" % centimeters, int(centimeters / 100))


static func _rounding_task(rng: RandomNumberGenerator) -> Dictionary:
	if rng.randi_range(0, 1) == 0:
		var value := rng.randi_range(10, 99)
		var rounded := int((value + 5) / 10) * 10
		var prompt := "Runde %d auf Zehner." % value
		return _numpad_task(prompt, prompt, rounded)
	var value := rng.randi_range(100, 999)
	var rounded := int((value + 50) / 100) * 100
	var prompt := "Runde %d auf Hunderter." % value
	return _numpad_task(prompt, prompt, rounded)


static func _written_add_task(rng: RandomNumberGenerator) -> Dictionary:
	var a := rng.randi_range(100, 899)
	var b := rng.randi_range(100, 899)
	var prompt := "Rechne schriftlich: %d + %d = ?" % [a, b]
	return _numpad_task(prompt, "Rechne schriftlich: %d plus %d." % [a, b], a + b, true)


static func _written_sub_task(rng: RandomNumberGenerator) -> Dictionary:
	var a := rng.randi_range(200, 999)
	var b := rng.randi_range(100, a - 1)
	var prompt := "Rechne schriftlich: %d - %d = ?" % [a, b]
	return _numpad_task(prompt, "Rechne schriftlich: %d minus %d." % [a, b], a - b, true)


static func _times_pro_task(rng: RandomNumberGenerator) -> Dictionary:
	var row := rng.randi_range(2, 10)
	var factor := rng.randi_range(2, 10)
	var product := row * factor
	var mode := rng.randi_range(0, 2)
	if mode == 0:
		var prompt := "%d × %d = ?" % [row, factor]
		return _numpad_task(prompt, "Wie viel ist %d mal %d?" % [row, factor], product)
	if mode == 1:
		var prompt := "%d × ? = %d" % [row, product]
		return _numpad_task(prompt, "Welche Zahl fehlt in der Malreihe?", factor)
	var prompt := "? × %d = %d" % [row, product]
	return _numpad_task(prompt, "Welche Zahl fehlt in der Malreihe?", factor)


static func _division_remainder_task(rng: RandomNumberGenerator) -> Dictionary:
	var divisor := rng.randi_range(2, 9)
	var quotient := rng.randi_range(2, 9)
	var remainder := rng.randi_range(1, divisor - 1)
	var dividend := divisor * quotient + remainder
	var prompt := "%d ÷ %d = ?" % [dividend, divisor]
	var answer := "%d R %d" % [quotient, remainder]
	var choices: Array[String] = [answer]
	var candidate_one := "%d R %d" % [quotient + 1, remainder]
	if not choices.has(candidate_one):
		choices.append(candidate_one)
	var candidate_two := "%d R %d" % [quotient, remainder + 1 if remainder < divisor - 1 else remainder - 1]
	if not choices.has(candidate_two):
		choices.append(candidate_two)
	if choices.size() < 3:
		choices.append("%d R %d" % [quotient + 2, remainder])
	return _choice_task(prompt, "Wie viel ist %d geteilt durch %d mit Rest?" % [dividend, divisor], answer, _shuffled(choices, rng))


static func _units_length_task(rng: RandomNumberGenerator) -> Dictionary:
	var mode := rng.randi_range(0, 5)
	if mode == 0:
		var value := rng.randi_range(1, 10)
		var prompt := "%d cm = ? mm" % value
		return _numpad_task(prompt, "Wie viele Millimeter sind %d Zentimeter?" % value, value * 10)
	if mode == 1:
		var value := rng.randi_range(1, 10)
		var prompt := "%d m = ? cm" % value
		return _numpad_task(prompt, "Wie viele Zentimeter sind %d Meter?" % value, value * 100)
	if mode == 2:
		var value := rng.randi_range(1, 5)
		var prompt := "%d km = ? m" % value
		return _numpad_task(prompt, "Wie viele Meter sind %d Kilometer?" % value, value * 1000)
	if mode == 3:
		var value := rng.randi_range(1, 10) * 10
		var prompt := "%d mm = ? cm" % value
		return _numpad_task(prompt, "Wie viele Zentimeter sind %d Millimeter?" % value, int(value / 10))
	if mode == 4:
		var value := rng.randi_range(1, 10) * 100
		var prompt := "%d cm = ? m" % value
		return _numpad_task(prompt, "Wie viele Meter sind %d Zentimeter?" % value, int(value / 100))
	var value := rng.randi_range(1, 5) * 1000
	var prompt := "%d m = ? km" % value
	return _numpad_task(prompt, "Wie viele Kilometer sind %d Meter?" % value, int(value / 1000))


static func _units_weight_task(rng: RandomNumberGenerator) -> Dictionary:
	if rng.randi_range(0, 1) == 0:
		var value := rng.randi_range(1, 10)
		var prompt := "%d kg = ? g" % value
		return _numpad_task(prompt, "Wie viele Gramm sind %d Kilogramm?" % value, value * 1000)
	var value := rng.randi_range(1, 5) * 1000
	var prompt := "%d g = ? kg" % value
	return _numpad_task(prompt, "Wie viele Kilogramm sind %d Gramm?" % value, int(value / 1000))


static func _solids_task(rng: RandomNumberGenerator) -> Dictionary:
	var mode := rng.randi_range(0, 11)
	if mode < 6:
		var solid: String = "Würfel" if mode < 3 else "Quader"
		var property: String = str(["Ecken", "Kanten", "Flächen"][mode % 3])
		var answer := 8 if property == "Ecken" else (12 if property == "Kanten" else 6)
		var prompt := "Wie viele %s hat ein %s?" % [property, solid]
		return _numpad_task(prompt, prompt, answer)
	if mode == 6:
		return _choice_task("Welche Form hat keine Ecken?", "Welche Form hat keine Ecken?", "Kugel", _shuffled(["Kugel", "Würfel", "Quader"], rng))
	if mode == 7:
		return _choice_task("Welche Form kann rollen?", "Welche Form kann rollen?", "Kugel", _shuffled(["Kugel", "Würfel", "Quader"], rng))
	if mode == 8:
		return _choice_task("Welche Form hat 6 gleich große Flächen?", "Welche Form hat 6 gleich große Flächen?", "Würfel", _shuffled(["Würfel", "Quader", "Kugel"], rng))
	if mode == 9:
		return _choice_task("Welche Form hat 6 Flächen, aber nicht alle sind gleich groß?", "Welche Form hat 6 Flächen, aber nicht alle sind gleich groß?", "Quader", _shuffled(["Quader", "Würfel", "Kugel"], rng))
	if mode == 10:
		return _choice_task("Welche Form hat zwei runde Flächen?", "Welche Form hat zwei runde Flächen?", "Zylinder", _shuffled(["Zylinder", "Würfel", "Kugel"], rng))
	return _choice_task("Welche Form hat keine Kanten?", "Welche Form hat keine Kanten?", "Kugel", _shuffled(["Kugel", "Würfel", "Zylinder"], rng))


static func _rounding_estimate_task(rng: RandomNumberGenerator) -> Dictionary:
	var mode := rng.randi_range(0, 2)
	if mode == 0:
		var value := rng.randi_range(1000, 99999)
		var rounded := int((value + 500) / 1000) * 1000
		var prompt := "Runde %d auf Tausender." % value
		return _numpad_task(prompt, prompt, rounded)
	var a := rng.randi_range(1000, 9000)
	var b := rng.randi_range(1000, 9000)
	if mode == 1:
		var prompt := "Überschlage: %d + %d" % [a, b]
		var rounded_a := int((a + 500) / 1000) * 1000
		var rounded_b := int((b + 500) / 1000) * 1000
		return _numpad_task(prompt, prompt, rounded_a + rounded_b)
	if a < b:
		var swap := a
		a = b
		b = swap
	var prompt := "Überschlage: %d - %d" % [a, b]
	var rounded_a := int((a + 500) / 1000) * 1000
	var rounded_b := int((b + 500) / 1000) * 1000
	return _numpad_task(prompt, prompt, rounded_a - rounded_b)


static func _written_add_sub_task(rng: RandomNumberGenerator) -> Dictionary:
	if rng.randi_range(0, 1) == 0:
		var a := rng.randi_range(1000, 99999)
		var b := rng.randi_range(1000, 99999)
		var prompt := "Rechne schriftlich: %d + %d = ?" % [a, b]
		return _numpad_task(prompt, "Rechne schriftlich: %d plus %d." % [a, b], a + b, true)
	var a := rng.randi_range(2000, 99999)
	var b := rng.randi_range(1000, a - 1)
	var prompt := "Rechne schriftlich: %d - %d = ?" % [a, b]
	return _numpad_task(prompt, "Rechne schriftlich: %d minus %d." % [a, b], a - b, true)


static func _written_mul_task(rng: RandomNumberGenerator) -> Dictionary:
	var a := rng.randi_range(12, 99)
	var b := rng.randi_range(2, 9)
	var prompt := "Rechne schriftlich: %d × %d = ?" % [a, b]
	return _numpad_task(prompt, "Rechne schriftlich: %d mal %d." % [a, b], a * b, true)


static func _written_div_task(rng: RandomNumberGenerator) -> Dictionary:
	var divisor := rng.randi_range(2, 9)
	var quotient := rng.randi_range(12, 99)
	var dividend := divisor * quotient
	var prompt := "Rechne schriftlich: %d ÷ %d = ?" % [dividend, divisor]
	return _numpad_task(prompt, "Rechne schriftlich: %d geteilt durch %d." % [dividend, divisor], quotient, true)


static func _units_convert_task(rng: RandomNumberGenerator) -> Dictionary:
	var mode := rng.randi_range(0, 5)
	if mode == 0:
		var value := rng.randi_range(1, 5)
		var prompt := "%d l = ? ml" % value
		return _numpad_task(prompt, "Wie viele Milliliter sind %d Liter?" % value, value * 1000)
	if mode == 1:
		var value := rng.randi_range(1, 5) * 1000
		var prompt := "%d ml = ? l" % value
		return _numpad_task(prompt, "Wie viele Liter sind %d Milliliter?" % value, int(value / 1000))
	if mode == 2:
		var value := rng.randi_range(1, 5)
		var prompt := "%d kg = ? g" % value
		return _numpad_task(prompt, "Wie viele Gramm sind %d Kilogramm?" % value, value * 1000)
	if mode == 3:
		var value := rng.randi_range(1, 5)
		var prompt := "%d t = ? kg" % value
		return _numpad_task(prompt, "Wie viele Kilogramm sind %d Tonnen?" % value, value * 1000)
	if mode == 4:
		var value := rng.randi_range(1, 5)
		var prompt := "%d km = ? m" % value
		return _numpad_task(prompt, "Wie viele Meter sind %d Kilometer?" % value, value * 1000)
	var value := rng.randi_range(1, 5) * 1000
	var prompt := "%d m = ? km" % value
	return _numpad_task(prompt, "Wie viele Kilometer sind %d Meter?" % value, int(value / 1000))


static func _perimeter_area_task(rng: RandomNumberGenerator) -> Dictionary:
	var width := rng.randi_range(2, 20)
	var height := rng.randi_range(2, 20)
	if rng.randi_range(0, 1) == 0:
		var prompt := "Ein Rechteck ist %d cm lang und %d cm breit. Wie groß ist der Umfang?" % [width, height]
		return _numpad_task(prompt, prompt, 2 * (width + height))
	var prompt := "Ein Rechteck ist %d cm lang und %d cm breit. Wie groß ist die Fläche?" % [width, height]
	return _numpad_task(prompt, prompt, width * height)


static func _calendar_task(rng: RandomNumberGenerator) -> Dictionary:
	var months: Array[String] = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"]
	var days: Array[int] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	var mode := rng.randi_range(0, 2)
	if mode == 0:
		var index := rng.randi_range(0, months.size() - 1)
		var prompt := "Wie viele Tage hat der %s?" % months[index]
		var answer := days[index]
		var choices: Array[String] = [str(answer)]
		for candidate in [28, 29, 30, 31]:
			if not choices.has(str(candidate)) and choices.size() < 3:
				choices.append(str(candidate))
		return _choice_task(prompt, prompt, str(answer), _shuffled(choices, rng))
	if mode == 1:
		var index := rng.randi_range(0, months.size() - 1)
		var next := months[(index + 1) % months.size()]
		var prompt := "Welcher Monat kommt nach %s?" % months[index]
		var choices: Array[String] = [next]
		for offset in [2, 3, 4]:
			var candidate := months[(index + offset) % months.size()]
			if not choices.has(candidate) and choices.size() < 3:
				choices.append(candidate)
		return _choice_task(prompt, prompt, next, _shuffled(choices, rng))
	return _choice_task("Wie viele Monate hat ein Jahr?", "Wie viele Monate hat ein Jahr?", "12", _shuffled(["10", "12", "14"], rng))


static func _probability_task(rng: RandomNumberGenerator) -> Dictionary:
	var situations := [
		{"text": "Die Sonne geht morgen auf.", "answer": "sicher"},
		{"text": "Ein Würfel zeigt eine 7.", "answer": "unmöglich"},
		{"text": "Du wirfst eine Münze und bekommst Kopf.", "answer": "möglich"},
		{"text": "Ein Tag hat 24 Stunden.", "answer": "sicher"},
		{"text": "Ein Dreieck hat vier Ecken.", "answer": "unmöglich"},
		{"text": "Morgen scheint die Sonne.", "answer": "möglich"},
		{"text": "Die Sonne geht heute unter.", "answer": "sicher"},
		{"text": "Aus einer Kiste mit nur roten Kugeln ziehst du eine blaue.", "answer": "unmöglich"},
		{"text": "Ein Hund kann fliegen.", "answer": "unmöglich"},
		{"text": "Du ziehst aus einer Kiste mit roten und blauen Kugeln eine rote.", "answer": "möglich"},
		{"text": "Ein Jahr hat 13 Monate.", "answer": "unmöglich"},
		{"text": "Morgen ist Montag, wenn heute Sonntag ist.", "answer": "sicher"}
	]
	var entry: Dictionary = situations[rng.randi_range(0, situations.size() - 1)] as Dictionary
	var text := str(entry.get("text", ""))
	var answer := str(entry.get("answer", "möglich"))
	var prompt := "Wie wahrscheinlich ist: %s" % text
	return _choice_task(prompt, prompt, answer, _shuffled(["sicher", "möglich", "unmöglich"], rng))


static func _sentence_phrase(phrase: String) -> String:
	if phrase.is_empty():
		return phrase
	return phrase.substr(0, 1).to_upper() + phrase.substr(1)


static func _place_count(count: int, name: String) -> String:
	if count == 1:
		return "einen " + name
	return "%d %s" % [count, name]



static func _number_word(n: int) -> String:
	if n < 0:
		return "minus " + _number_word(-n)
	if n == 0:
		return "null"
	if n == 1:
		return "eins"
	var parts: Array[String] = []
	if n >= 1000000:
		var millions := int(n / 1000000)
		if millions == 1:
			parts.append("eine Million")
		else:
			parts.append(_number_word(millions) + " Millionen")
		n = n % 1000000
		if n > 0:
			parts.append(" ")
	if n >= 1000:
		var thousands := int(n / 1000)
		parts.append(("ein" if thousands == 1 else _number_word(thousands)) + "tausend")
		n = n % 1000
	if n >= 100:
		var hundreds := int(n / 100)
		parts.append(("ein" if hundreds == 1 else _number_word(hundreds)) + "hundert")
		n = n % 100
	if n >= 20:
		var tens := int(n / 10)
		var ones := n % 10
		if ones == 0:
			parts.append(TENS[tens])
		else:
			parts.append(ONES[ones] + "und" + TENS[tens])
	elif n >= 10:
		parts.append(TEENS[n - 10])
	elif n > 0:
		parts.append(ONES[n])
	return "".join(parts)


static func _clock_words(hour: int, minute: int) -> String:
	if hour > 20 or minute > 20:
		return "%d:%02d Uhr" % [hour, minute]
	var hour_word := _number_word(hour)
	if hour == 1:
		hour_word = "ein"
	if minute == 0:
		return hour_word + " Uhr"
	return hour_word + " Uhr " + _number_word(minute)


static func _euro_words(euro: int, cent: int) -> String:
	if euro == 0 and cent > 20:
		return "%d Cent" % cent
	if euro > 20 or cent > 20:
		if cent == 0:
			return "%d Euro" % euro
		return "%d,%02d Euro" % [euro, cent]
	if euro == 0 and cent > 0:
		var cent_only := _number_word(cent)
		if cent == 1:
			cent_only = "ein"
		return cent_only + " Cent"
	var euro_word := _number_word(euro)
	if euro == 1:
		euro_word = "einen"
	if cent == 0:
		return euro_word + " Euro"
	var cent_word := _number_word(cent)
	if cent == 1:
		cent_word = "ein"
	return euro_word + " Euro " + cent_word + " Cent"


static func _unit_words(count: int, unit: String) -> String:
	if count == 1:
		var singular_unit := "Minute" if unit == "Minuten" else unit
		var article := "eine" if singular_unit in ["t", "Minute"] else "ein"
		return article + " " + str(UNIT_WORDS.get(singular_unit, singular_unit))
	var word := str(UNIT_WORDS.get(unit, unit))
	var plural := str(UNIT_PLURALS.get(unit, word))
	if count > 20:
		return str(count) + " " + plural
	return _number_word(count) + " " + plural


static func _replace_matches(pattern: String, text: String, callback: Callable) -> String:
	var re := RegEx.new()
	re.compile(pattern)
	var matches := re.search_all(text)
	if matches.is_empty():
		return text
	var out := ""
	var last := 0
	for match in matches:
		out += text.substr(last, match.get_start() - last)
		out += str(callback.call(match))
		last = match.get_end()
	out += text.substr(last)
	return out


static func _digits_to_words(text: String) -> String:
	return _replace_matches("(?<![\\d,.:])\\d+(?![\\d,.:])", text, func(m: RegExMatch) -> String:
		var value := int(m.get_string())
		if value > 20:
			return str(value)
		return _number_word(value)
	)


static func _number_text(text: String) -> String:
	var t := _replace_matches("(\\d{1,2}):(\\d{2})\\s*Uhr", text, func(m: RegExMatch) -> String:
		var hour := int(m.get_string(1))
		var minute := int(m.get_string(2))
		if hour > 20 or minute > 20:
			return "%d:%02d Uhr" % [hour, minute]
		return _clock_words(hour, minute)
	)
	t = _replace_matches("(\\d{1,2}):(\\d{2})", t, func(m: RegExMatch) -> String:
		var hour := int(m.get_string(1))
		var minute := int(m.get_string(2))
		if hour > 20 or minute > 20:
			return "%d:%02d" % [hour, minute]
		return _clock_words(hour, minute)
	)
	t = _replace_matches("(\\d+),(\\d{2})\\s*€", t, func(m: RegExMatch) -> String:
		return _euro_words(int(m.get_string(1)), int(m.get_string(2)))
	)
	t = _replace_matches("(\\d+)\\s*€", t, func(m: RegExMatch) -> String:
		return _euro_words(int(m.get_string(1)), 0)
	)
	t = _replace_matches("(\\d+)\\s+Cent\\b", t, func(m: RegExMatch) -> String:
		return _unit_words(int(m.get_string(1)), "Cent")
	)
	t = _replace_matches("(\\d+)\\s*(cm|mm|km|kg|ml|Minuten|Minute|m|l|t|g)(?![A-Za-zÄÖÜäöüß])", t, func(m: RegExMatch) -> String:
		return _unit_words(int(m.get_string(1)), m.get_string(2))
	)
	t = t.replace("€", "Euro")
	t = _replace_matches("(?<![A-Za-zÄÖÜäöüß])(cm|mm|km|kg|ml|l|t|g|m)(?![A-Za-zÄÖÜäöüß])", t, func(m: RegExMatch) -> String:
		return str(UNIT_WORDS.get(m.get_string(), m.get_string()))
	)
	t = _digits_to_words(t)
	return t


static func _number_noun(value: int) -> String:
	if value > 20:
		return str(value)
	var word := _number_word(value)
	return word.substr(0, 1).to_upper() + word.substr(1)


static func _capitalize_sentences(text: String) -> String:
	var result := ""
	var first_space := text.find(" ")
	var first_token := text.substr(0, first_space if first_space >= 0 else text.length())
	var capitalize := not first_token.ends_with(",")
	for index in text.length():
		var character := text.substr(index, 1)
		if capitalize and character != " " and character != "\t" and character != "\n":
			result += character.to_upper()
			capitalize = false
		else:
			result += character
		if character == "." or character == "!" or character == "?":
			capitalize = true
	return result


static func _localize_task(task: Dictionary, topic: String) -> Dictionary:
	if PURE_TOPICS.has(topic):
		return task
	if task.has("prompt"):
		task["prompt"] = _capitalize_sentences(_number_text(str(task["prompt"])))
	if task.has("spoken"):
		task["spoken"] = _number_text(str(task["spoken"]))
	return task

static func _count_phrase(count: int, item: Dictionary, accusative: bool = false) -> String:
	if count != 1:
		return "%d %s" % [count, str(item.get("plural", "Zitronen"))]
	var article_key := "article_akk" if accusative else "article_nom"
	var noun_key := "acc" if accusative else "singular"
	var article := str(item.get(article_key, "ein"))
	var noun := str(item.get(noun_key, "Zitrone"))
	return article + " " + noun


static func _number_line_task(rng: RandomNumberGenerator, max_limit: int = 20) -> Dictionary:
	var maximum := 10 if difficulty < 0.95 or rng.randi_range(0, 1) == 0 else 20
	if max_limit > 20:
		maximum = max_limit
	var target := rng.randi_range(1, maximum - 1)
	return {
		"type": "number_line",
		"prompt": "Wo liegt %d?" % target,
		"spoken": "Wo liegt %d?" % target,
		"answer": str(target),
		"min": 0,
		"max": maximum,
		"target": target,
		"tolerance": 0
	}


static func _balance_task(rng: RandomNumberGenerator) -> Dictionary:
	var left := rng.randi_range(3, 15)
	var values: Array[int] = [1, 2, 3, 5]
	return {
		"type": "balance",
		"prompt": "Waage: Links liegen %d. Bringe sie ins Gleichgewicht." % left,
		"spoken": "Bringe die Waage ins Gleichgewicht. Links liegen %d." % left,
		"answer": str(left),
		"left": left,
		"weights": values
	}


static func _clock_set_task(rng: RandomNumberGenerator) -> Dictionary:
	var hour := rng.randi_range(1, 12)
	var minute: int = [0, 15, 30, 45][rng.randi_range(0, 3)]
	return {
		"type": "clock_set",
		"prompt": "Stelle %d:%02d ein." % [hour, minute],
		"spoken": "Stelle %d:%02d ein." % [hour, minute],
		"answer": "%02d:%02d" % [hour, minute],
		"hour": hour,
		"minute": minute
	}


static func _money_pay_task(rng: RandomNumberGenerator, grade: int = 2) -> Dictionary:
	var price := rng.randi_range(1, 12 if difficulty >= 0.95 else 6) * 50
	var coins: Array[int] = [10, 20, 50, 100, 200]
	return {
		"type": "money_pay",
		"prompt": "Bezahle %d,%02d € passend." % [price / 100, price % 100],
		"spoken": "Bezahle %d Euro %d Cent passend." % [price / 100, price % 100],
		"answer": str(price),
		"price_cents": price,
		"coins": coins,
		# Ab Klasse 2 müssen Kinder die Summe selbst im Kopf behalten.
		"show_paid_total": grade < 2
	}


static func _bar_model_task(rng: RandomNumberGenerator) -> Dictionary:
	var part_max := 9 if difficulty >= 0.95 else 6
	var parts: Array[int] = [rng.randi_range(1, part_max), rng.randi_range(1, part_max), rng.randi_range(1, part_max), rng.randi_range(1, part_max)]
	var total := parts[0] + parts[1] + parts[2] + parts[3]
	var unknown := rng.randi_range(0, 3)
	var known: Array[int] = []
	for index in parts.size():
		if index != unknown:
			known.append(parts[index])
	known.shuffle()
	var answer := str(parts[unknown])
	var choices: Array[String] = [answer]
	for candidate in [parts[0], parts[1], parts[2], parts[3], total]:
		var text := str(candidate)
		if not choices.has(text) and choices.size() < 3:
			choices.append(text)
	while choices.size() < 3:
		var filler := str(rng.randi_range(1, total))
		if not choices.has(filler):
			choices.append(filler)
	choices.shuffle()
	var contexts: Array[String] = ["Balken", "Brett", "Streifen", "Band", "Regal", "Weg"]
	var context := contexts[rng.randi_range(0, contexts.size() - 1)]
	return {
		"type": "bar_model",
		"prompt": "Ein %s ist %d cm lang. Drei Teile sind %d cm, %d cm und %d cm. Wie groß ist der unbekannte Teil?" % [context, total, known[0], known[1], known[2]],
		"spoken": "Ein %s ist %d Zentimeter lang. Wie groß ist der unbekannte Teil?" % [context, total],
		"answer": answer,
		"parts": parts,
		"total": total,
		"unknown": unknown,
		"choices": choices
	}


static func _pick_operation(grade: int, rng: RandomNumberGenerator) -> String:
	match grade:
		0, 1:
			return "+" if rng.randi_range(0, 1) == 0 else "-"
		_:
			var roll := rng.randi_range(0, 3)
			return ["+", "-", "×", "÷"][roll]


static func _addition_limit(grade: int) -> int:
	match grade:
		0:
			return 5
		1:
			return 10
		2:
			return 50
		3:
			return 500
		_:
			return 5000


static func _subtraction_limit(grade: int) -> int:
	match grade:
		0:
			return 10
		1:
			return 20
		2:
			return 100
		3:
			return 1000
		_:
			return 10000


static func _numpad_task(prompt: String, spoken: String, answer: int, scratchpad: bool = false) -> Dictionary:
	var task := {
		"type": "numpad",
		"prompt": prompt,
		"spoken": spoken,
		"answer": str(answer)
	}
	if scratchpad:
		task["scratchpad"] = true
	return task


static func _choice_task(prompt: String, spoken: String, answer: String, choices: Array[String]) -> Dictionary:
	return {
		"type": "choice",
		"prompt": prompt,
		"spoken": spoken,
		"answer": answer,
		"choices": choices
	}


static func _shuffled(values: Array[String], rng: RandomNumberGenerator) -> Array[String]:
	var result: Array[String] = values.duplicate()
	for index in range(result.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var temp := result[index]
		result[index] = result[swap_index]
		result[swap_index] = temp
	return result


static func _add_minutes(hour: int, minute: int, add: int) -> Vector2i:
	var total := hour * 60 + minute + add
	return Vector2i(int(total / 60) % 24, total % 60)


static func _format_clock(hour: int, minute: int) -> String:
	return "%02d:%02d" % [hour % 24, minute]


static func _to_twelve_hour(hour: int) -> int:
	var wrapped := posmod(hour, 12)
	return 12 if wrapped == 0 else wrapped


static func _clock_face_number(minute: int) -> int:
	match minute:
		15:
			return 3
		30:
			return 6
		45:
			return 9
		_:
			return 12


static func _clock_choices(hour: int, minute: int, rng: RandomNumberGenerator, twelve_hour: bool = false, primary: bool = false) -> Array[String]:
	var options: Array[String] = [_format_clock(hour, minute)]
	var offsets: Array[int] = [60, -15, 15, 30, -30]
	if primary:
		offsets = [30, 60, -30]
	for offset in offsets:
		if options.size() >= 3:
			break
		var total := hour * 60 + minute + int(offset)
		if total < 0:
			total += 24 * 60
		var choice_hour := int(total / 60) % 24
		if twelve_hour:
			choice_hour = _to_twelve_hour(choice_hour)
		var candidate := _format_clock(choice_hour, total % 60)
		if not options.has(candidate):
			options.append(candidate)
	return _shuffled(options, rng)


static func _money_choices(cents: int, rng: RandomNumberGenerator) -> Array[String]:
	var options: Array[String] = [_format_euro(cents)]
	for offset in [100, -10, 10, 50, -100]:
		if options.size() >= 3:
			break
		var candidate := _format_euro(maxi(0, cents + int(offset)))
		if not options.has(candidate):
			options.append(candidate)
	return _shuffled(options, rng)


static func _format_euro(cents: int) -> String:
	var safe := maxi(0, cents)
	var euro := int(safe / 100)
	var cent := safe % 100
	return "%d,%02d €" % [euro, cent]
