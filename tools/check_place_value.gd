extends SceneTree

## Prüft die Stellenwert-Aufgaben (Zahlen bis 100 / 1000 / 1 Million):
## Die gefragte Stelle muss in der Zahl vorkommen, ihre Ziffer ist ungleich 0
## und die Lösung passt zur Zahl. Zusätzlich werden die Aufgaben direkt aus
## dem Generator (ohne Sprachlokalisierung) deterministisch geprüft.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-place-value godot --headless --path . \
##     --script res://tools/check_place_value.gd

const RUNS := 80
const DIRECT_RUNS := 500
const PLACES := {
	"Einer": 1,
	"Zehner": 10,
	"Hunderter": 100,
	"Tausender": 1000,
	"Zehntausender": 10000,
	"Hunderttausender": 100000,
}
const WORD_NUMBERS := {
	"null": 0, "ein": 1, "eins": 1, "eine": 1, "einen": 1,
	"zwei": 2, "drei": 3, "vier": 4, "fünf": 5, "sechs": 6,
	"sieben": 7, "acht": 8, "neun": 9, "zehn": 10, "elf": 11,
	"zwölf": 12, "dreizehn": 13, "vierzehn": 14, "fünfzehn": 15,
	"sechzehn": 16, "siebzehn": 17, "achtzehn": 18, "neunzehn": 19,
	"zwanzig": 20,
}

var _direct_re: RegEx
var _parts_re: RegEx


func _init() -> void:
	_run.call_deferred()


func _parse_count(token: String) -> int:
	var clean := token.strip_edges()
	if clean.is_valid_int():
		return int(clean)
	return int(WORD_NUMBERS.get(clean.to_lower(), -1))


func _check_prompt(prompt: String, answer: String, context: String, errors: Array[String]) -> bool:
	if not answer.is_valid_int():
		errors.append("%s: Antwort keine Zahl: %s" % [context, prompt])
		return false
	var match_direct := _direct_re.search(prompt)
	if match_direct != null:
		var place_name := match_direct.get_string(1)
		var number := _parse_count(match_direct.get_string(2))
		var place := int(PLACES.get(place_name, 0))
		if place <= 0 or number < 0:
			errors.append("%s: Zahl oder Stelle nicht lesbar: %s" % [context, prompt])
			return true
		if number < place:
			errors.append("%s: Zahl %d hat keine %s-Stelle: %s" % [context, number, place_name, prompt])
			return true
		var digit := int(number / place) % 10
		if digit == 0:
			errors.append("%s: %s-Stelle von %d ist 0: %s" % [context, place_name, number, prompt])
			return true
		if int(answer) != digit:
			errors.append("%s: falsche Lösung %s für %s (erwartet %d)" % [context, answer, prompt, digit])
		return true
	if prompt.begins_with("Welche Zahl hat "):
		var expected := 0
		var count_parts := 0
		for raw in _parts_re.search_all(prompt):
			count_parts += 1
			var count := _parse_count(raw.get_string(1))
			var name := raw.get_string(2)
			var place := int(PLACES.get(name, 0))
			if count <= 0 or place <= 0:
				errors.append("%s: ungültiger Anteil in „Welche Zahl hat …“: %s" % [context, prompt])
				continue
			expected += count * place
		if count_parts == 0:
			errors.append("%s: Anteile in „Welche Zahl hat …“ nicht lesbar: %s" % [context, prompt])
			return true
		if expected <= 0 or int(answer) != expected:
			errors.append("%s: „Welche Zahl hat …“ falsch gelöst: %s (%s statt %d)" % [context, prompt, answer, expected])
		return true
	errors.append("%s: unerwarteter Stellenwert-Prompt: %s" % [context, prompt])
	return false


func _check_direct(errors: Array[String]) -> int:
	var checked := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 24450
	for scale in [100, 1000, 1000000]:
		for index in DIRECT_RUNS:
			var task := MathGenerator._place_value_task(scale, rng)
			var prompt := str(task.get("prompt", ""))
			var answer := str(task.get("answer", ""))
			if _check_prompt(prompt, answer, "direkt scale=%d" % scale, errors):
				checked += 1
	return checked


func _run() -> void:
	_direct_re = RegEx.create_from_string(
		"^Wie viele (Einer|Zehner|Hunderter|Tausender|Zehntausender|Hunderttausender) hat ([A-Za-zÄÖÜäöüß]+|\\d+)\\?$"
	)
	_parts_re = RegEx.create_from_string(
		"([A-Za-zÄÖÜäöüß]+|\\d+) (Einer|Zehner|Hunderter|Tausender|Zehntausender|Hunderttausender)"
	)
	var errors: Array[String] = []
	var checked := 0
	var targets := [
		{"grade": 2, "section": "k2_s01"},
		{"grade": 3, "section": "k3_s01"},
		{"grade": 4, "section": "k4_s01"},
	]
	for target in targets:
		var grade := int(target["grade"])
		var wanted := str(target["section"])
		var sections := MathGenerator.get_sections(grade)
		var index := -1
		for i in sections.size():
			if str((sections[i] as Dictionary).get("id", "")) == wanted:
				index = i
				break
		if index < 0:
			errors.append("K%d: Abschnitt %s fehlt." % [grade, wanted])
			continue
		for round_index in RUNS:
			var tasks := MathGenerator.generate_section(grade, 10, index)
			for task in tasks:
				var prompt := str(task.get("prompt", ""))
				var answer := str(task.get("answer", ""))
				if _check_prompt(prompt, answer, "K%d %s" % [grade, wanted], errors):
					checked += 1
	checked += _check_direct(errors)
	if checked == 0:
		errors.append("Keine Stellenwert-Aufgaben geprüft.")
	if errors.is_empty():
		print("check_place_value: OK (%d Aufgaben geprüft)" % checked)
		quit(0)
		return
	for message in errors.slice(0, 20):
		printerr("check_place_value: " + message)
	quit(1)
