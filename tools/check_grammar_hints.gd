extends SceneTree

## Prüft die fachlichen Tipps für Grammatikbegriffe (Adjektiv, Nomen, Verb …)
## und dass lange Tipps in der Sprechblase scrollen statt sie zu sprengen.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-grammar-hints godot --headless --path . \
##     --script res://tools/check_grammar_hints.gd

const CASES := [
	["Welches Wort ist ein Adjektiv?", "Adjektive"],
	["Welches Wort ist ein Nomen?", "Nomen"],
	["Welches Wort ist ein Verb?", "Verben"],
	["Welcher Artikel passt?", "Artikel"],
	["Was ist das Subjekt?", "Subjekt"],
	["Was ist das Prädikat?", "Prädikat"],
	["Was ist das Objekt?", "Objekt"],
	["Welche Zeitform ist das?", "Zeitformen"],
	["Ist das Einzahl oder Mehrzahl?", "Einzahl"],
	["Wie viele Silben hat das Wort?", "Silben"],
	["Ist das ein Vokal?", "Vokale"],
	["Welcher Anlaut ist zu hören?", "Anlaut"],
	["Welche Wörter reimen sich?", "reimen"],
	["Welche Konjunktion verbindet die Sätze?", "Konjunktionen"],
	["Welches Satzglied ist „der Hund“?", "Satzglieder"],
	["Welche Wortart ist „schnell“?", "Wortarten"],
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	shell.call("setup", {"id": "fill_deutsch", "display_name": "Deutsch"})
	var failures: Array[String] = []
	for entry in CASES:
		var prompt := str(entry[0])
		var expected := str(entry[1])
		var task := {
			"id": "grammar_test",
			"type": "choice",
			"prompt": prompt,
			"spoken": prompt,
			"choices": ["laufen", "Haus", "fröhlich"],
			"answer": "fröhlich",
		}
		shell.call("set_task", task, 0, 10)
		var hint := str(shell.call("_hint_text"))
		if not hint.contains(expected):
			failures.append("%s: erwartet '%s', bekam '%s'" % [prompt, expected, hint])
		if hint.contains("Lies alle Antworten genau durch"):
			failures.append("%s: generischer Tipp" % prompt)

	var bubble_task := {
		"id": "grammar_bubble",
		"type": "choice",
		"prompt": "Welches Wort ist ein Adjektiv?",
		"spoken": "Welches Wort ist ein Adjektiv?",
		"choices": ["laufen", "Haus", "fröhlich"],
		"answer": "fröhlich",
	}
	shell.call("set_task", bubble_task, 0, 10)
	shell.call("_on_hint_pressed")
	for frame in 4:
		await process_frame
	var label := shell.get("speech_label") as Label
	var scroll := shell.get("speech_scroll") as ScrollContainer
	var bubble := shell.get("_speech_bubble_panel") as Control
	if label == null or scroll == null or bubble == null:
		failures.append("Sprechblase fehlt")
	else:
		if not label.text.contains("Adjektive"):
			failures.append("Adjektiv-Tipp nicht in der Sprechblase")
		if bubble.size.y > 210.0:
			failures.append("Sprechblase zu groß: %.1f" % bubble.size.y)
		if scroll.custom_minimum_size.y > 144.0:
			failures.append("Scrollhöhe nicht begrenzt: %.1f" % scroll.custom_minimum_size.y)
		if label.size.y > scroll.size.y and not scroll.get_v_scroll_bar().visible:
			failures.append("Langer Tipp ohne Scrollbalken")

	var short_task := {
		"id": "short_bubble",
		"type": "choice",
		"prompt": "Was ist richtig?",
		"choices": ["A", "B"],
		"answer": "A",
	}
	shell.call("set_task", short_task, 0, 10)
	for frame in 4:
		await process_frame
	if bubble != null:
		if bubble.size.y > 80.0:
			failures.append("Kurzer Text macht die Sprechblase zu groß: %.1f" % bubble.size.y)
		if scroll != null and scroll.get_v_scroll_bar().visible:
			failures.append("Kurzer Text zeigt unnötig einen Scrollbalken")

	if failures.is_empty():
		print("check_grammar_hints: OK (%d Tipps, Sprechblase scrollt nur bei langem Text)" % CASES.size())
		quit(0)
		return
	for failure in failures:
		printerr("check_grammar_hints: " + failure)
	quit(1)
