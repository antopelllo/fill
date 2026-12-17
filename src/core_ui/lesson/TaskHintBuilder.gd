class_name TaskHintBuilder
extends RefCounted

const GRAMMAR_HINTS := [
	{
		"words": ["adjektiv", "adjektive", "wiewort", "wiewörter"],
		"hint": "Adjektive sind Wiewörter. Sie beschreiben, wie jemand oder etwas ist. Frage: Wie ist das Haus? – Das Haus ist groß."
	},
	{
		"words": ["nomen", "nomens", "namenwort", "substantiv"],
		"hint": "Nomen sind Namenwörter für Menschen, Tiere, Dinge und Gedanken. Man schreibt sie groß. Prüfe, ob „der“, „die“ oder „das“ davor passt."
	},
	{
		"words": ["verb", "verben", "tunwort", "zeitwort"],
		"hint": "Verben sind Tunwörter. Sie sagen, was jemand tut. Prüfe, ob du „ich ...“, „du ...“ oder „er ...“ davor setzen kannst."
	},
	{
		"words": ["artikel", "artikels", "begleiter"],
		"hint": "Artikel begleiten Nomen: der, die, das, ein, eine. Sie zeigen das Geschlecht des Nomens."
	},
	{
		"words": ["pronomen", "fürwort"],
		"hint": "Pronomen ersetzen ein Nomen: ich, du, er, sie, es, wir, ihr, sie. Statt „Mia liest“ kann man „Sie liest“ sagen."
	},
	{
		"words": ["präposition", "präpositionen", "verhältniswort"],
		"hint": "Präpositionen sind Verhältniswörter: in, auf, unter, neben, vor, hinter, über. Sie sagen, wo oder wann etwas ist."
	},
	{
		"words": ["konjunktion", "konjunktionen", "bindewort"],
		"hint": "Konjunktionen verbinden Wörter oder Sätze: und, oder, aber, weil, dass. Sie kleben Sätze zusammen."
	},
	{
		"words": ["adverb", "adverbien", "umstandswort"],
		"hint": "Adverbien beschreiben Umstände: heute, hier, gern. Sie sagen, wie, wann oder wo etwas passiert."
	},
	{
		"words": ["subjekt", "subjekts", "satzgegenstand"],
		"hint": "Das Subjekt ist der Handelnde im Satz. Frage: Wer oder was tut etwas?"
	},
	{
		"words": ["prädikat", "prädikats", "satzaussage"],
		"hint": "Das Prädikat ist das Verb im Satz. Frage: Was tut das Subjekt?"
	},
	{
		"words": ["objekt", "objekts", "satzergänzung"],
		"hint": "Das Objekt ergänzt den Satz. Frage: Wen oder was?"
	},
	{
		"words": ["fall", "fälle", "fällen", "nominativ", "genitiv", "dativ", "akkusativ"],
		"hint": "Die vier Fälle: Nominativ (wer?), Genitiv (wessen?), Dativ (wem?), Akkusativ (wen?)."
	},
	{
		"words": ["zeitform", "zeitformen", "gegenwart", "vergangenheit", "präteritum", "perfekt", "futur", "präsens"],
		"hint": "Zeitformen: Präsens (jetzt), Präteritum (gestern), Perfekt (habe gemacht), Futur (werde machen)."
	},
	{
		"words": ["einzahl", "mehrzahl", "singular", "plural"],
		"hint": "Einzahl = ein Ding, Mehrzahl = mehrere. Prüfe, wie viele gemeint sind."
	},
	{
		"words": ["silbe", "silben", "silbentrennung"],
		"hint": "Silben sind Sprechstücke. Klatsche das Wort langsam und zähle die Klatscher."
	},
	{
		"words": ["vokal", "vokale", "konsonant", "konsonanten"],
		"hint": "Vokale sind a, e, i, o, u (und ä, ö, ü). Konsonanten sind alle anderen Buchstaben."
	},
	{
		"words": ["anlaut", "anlaute"],
		"hint": "Der Anlaut ist der erste Laut eines Wortes. Höre genau auf den ersten Laut."
	},
	{
		"words": ["reim", "reime", "reimen", "reimt"],
		"hint": "Wörter reimen sich, wenn sie am Ende gleich klingen. Höre auf die letzten Laute."
	},
	{
		"words": ["wörtliche rede", "wörtlichen rede"],
		"hint": "Wörtliche Rede steht in Anführungszeichen. Der Begleitsatz zeigt, wer spricht."
	},
	{
		"words": ["satzzeichen", "satzzeichens"],
		"hint": "Satzzeichen zeigen, wie ein Satz endet: Punkt (.), Fragezeichen (?), Ausrufezeichen (!)."
	},
	{
		"words": ["großschreibung", "kleinschreibung", "groß- und kleinschreibung", "groß-/kleinschreibung"],
		"hint": "Nomen schreibt man groß. Am Satzanfang wird das erste Wort großgeschrieben."
	},
	{
		"words": ["das oder dass", "das/dass"],
		"hint": "„das“ ist Artikel oder Pronomen (das Haus, das ich sehe). „dass“ ist eine Konjunktion (Ich hoffe, dass ...)."
	},
	{
		"words": ["s, ss oder ß", "ss oder ß"],
		"hint": "Nach kurzem Vokal schreibt man oft ss (Fluss), nach langem Vokal ß (Fuß)."
	},
	{
		"words": ["komma", "kommas"],
		"hint": "Ein Komma trennt Aufzählungen und steht vor Bindewörtern wie „aber“ oder „weil“."
	},
	{
		"words": ["steigern", "steigere", "steigerung", "gesteigert"],
		"hint": "Adjektive kann man steigern: Grundform, Vergleichsform, Superlativ."
	},
	{
		"words": ["zusammengesetzte nomen", "zusammengesetzten nomen", "zusammengesetztes nomen"],
		"hint": "Zusammengesetzte Nomen bestehen aus zwei Wörtern. Das zweite Wort bestimmt das Geschlecht."
	},
	{
		"words": ["wortfamilie", "wortfamilien", "wortstamm", "wortstämme"],
		"hint": "Wörter einer Wortfamilie haben denselben Wortstamm. Sie gehören inhaltlich zusammen."
	},
	{
		"words": ["wortart", "wortarten"],
		"hint": "Die wichtigsten Wortarten: Nomen (Namenwörter), Verben (Tunwörter), Adjektive (Wiewörter) und Artikel (Begleiter)."
	},
	{
		"words": ["satzglied", "satzglieder"],
		"hint": "Satzglieder sind Teile eines Satzes: Subjekt, Prädikat und Objekt. Frage: Wer? Was tut? Wen oder was?"
	},
	{
		"words": ["satzbau", "satzbausteine"],
		"hint": "Ein Satz besteht aus Subjekt, Prädikat und oft einem Objekt. Frage: Wer tut was?"
	},
]


static func hint_matches(prompt: String, word: String) -> bool:
	var needle := str(word).to_lower()
	if needle.contains(" ") or needle.contains("-") or needle.contains("/") or needle.contains(","):
		return prompt.contains(needle)
	var padded := " " + prompt + " "
	for separator in [".", ",", "?", "!", ":", ";", "(", ")", "\"", "„", "“", "’", "'", "/", "-"]:
		padded = padded.replace(separator, " ")
	return padded.contains(" " + needle + " ")


static func specific_grammar_hint(subject_id: String, task: Dictionary) -> String:
	if subject_id != "fill_deutsch":
		return ""
	var prompt := str(task.get("prompt", "")).to_lower()
	for entry in GRAMMAR_HINTS:
		for word in entry.get("words", []):
			if hint_matches(prompt, str(word)):
				return str(entry.get("hint", ""))
	return ""


static func hint_text(subject_id: String, task: Dictionary) -> String:
	var grammar := specific_grammar_hint(subject_id, task)
	if not grammar.is_empty():
		return grammar
	var existing := str(task.get("hint", "")).strip_edges()
	if not existing.is_empty() and not hint_reveals_answer(existing, task):
		return existing
	return generated_hint(subject_id, task)


static func hint_reveals_answer(hint: String, task: Dictionary) -> bool:
	var answer := str(task.get("answer", "")).strip_edges()
	if answer.is_empty():
		return false
	var normalized_hint := hint.to_lower()
	for raw_part in answer.split("|", false):
		var part := str(raw_part).strip_edges().to_lower()
		if part.contains(":"):
			part = part.split(":")[-1].strip_edges()
		if part.is_empty():
			continue
		if part.length() >= 2 and normalized_hint.contains(part):
			return true
	return false


static func generated_hint(subject_id: String, task: Dictionary) -> String:
	var task_type := str(task.get("type", "choice")).to_lower()
	if subject_id == "fill_math":
		var math_hint := math_hint(str(task.get("prompt", "")).to_lower(), task_shows_count_marks(task))
		if not math_hint.is_empty():
			return math_hint
	match task_type:
		"dictation", "keyboard":
			return "Hör das Wort noch einmal und sprich es langsam in Silben. Schreibe dann Laut für Laut mit."
		"audio":
			if str(task.get("prompt", "")).to_lower().contains("wort"):
				return "Hör dir das Wort über den Lautsprecher an. Überlege, welches der Wörter du gehört hast."
			return "Hör dir die Aufnahme noch einmal an. Überlege, was du gehört hast, und vergleiche mit den Antworten."
		"scene_tap":
			return "Hör den Satz noch einmal. Suche zuerst das wichtigste Ding im Bild und tippe dann darauf."
		"teach_fill":
			return "Erkläre in deinen Worten, warum deine Antwort stimmt. Ein Beispiel hilft dir dabei."
		"color_choice":
			return "Schau dir die Farbfelder genau an und tippe die gesuchte Farbe an."
		"choice", "visual_choice":
			if not TaskSpeech.spoken_target(task).is_empty():
				return "Hör dir das Wort über den Lautsprecher an. Tippe dann die passende Antwort an."
			if str(task.get("language", "de")).to_lower().begins_with("en"):
				return "Lies die englische Frage. Überlege, welches Wort du schon kennst, und schließe Antworten aus, die nicht passen."
			return "Lies alle Antworten genau durch. Schließe zuerst die aus, die eindeutig nicht passen."
		"order":
			return "Überlege zuerst, welches Teil an den Anfang gehört. Sortiere dann Schritt für Schritt weiter."
		"drag":
			if not TaskSpeech.spoken_target(task).is_empty():
				return "Hör dir das Wort über den Lautsprecher an. Lies dann die Auswahl und ziehe das passende Wort in das Feld."
			return "Lies die Aufgabe genau. Vergleiche die Auswahl und ziehe die passende Antwort in das Feld."
		"place_parts":
			return "Lege zuerst die großen Teile, dann die kleinen. Antippen geht auch."
		"drag_count":
			return "Zähle die Bilder einzeln ab. Lege genau so viele in den Behälter."
		"puzzle":
			var puzzle_kind := str(task.get("puzzle_kind", "")).to_lower()
			match puzzle_kind:
				"number_house":
					return "Das Dach ist die Summe der beiden Fenster. Rechne die bekannte Zahl plus die gesuchte."
				"missing_number":
					return "Du kannst rückwärts rechnen: Ziehe die bekannte Zahl vom Ergebnis ab."
				"clock_read":
					return "Der kleine Zeiger zeigt die Stunde, der große die Minuten. Zähle in Fünf-Minuten-Schritten."
				"number_trace":
					return "Fahre langsam und ohne Eile auf der grauen Linie. Du kannst auch neu ansetzen."
				"sound_picture":
					return "Hör dir das Geräusch noch einmal an. Überlege, wozu es gehört, und ziehe das passende Bild in den Rahmen."
			return "Schau dir das Puzzle genau an und probiere Schritt für Schritt."
		"match_pairs", "memory":
			return "Merke dir die Positionen der Karten. Drehe zuerst zwei Karten um, die zusammengehören könnten."
		"sort_bins":
			var labels: Array[String] = []
			for bin_data in task.get("bins", []):
				if bin_data is Dictionary:
					labels.append(str(bin_data.get("label", "")))
			if labels.is_empty():
				return "Tippe ein Wort an. Überlege, was es bedeutet, und wähle dann den passenden Korb."
			return "Tippe ein Wort an und überlege, ob es eher zu „%s“ gehört." % "“ oder „".join(labels)
		"size_tap":
			match str(task.get("target", "")).to_lower():
				"smallest":
					return "Vergleiche die Formen. Die kleinste Form hat den kleinsten Umriss."
				"largest":
					return "Vergleiche die Formen. Die größte Form nimmt am meisten Platz ein."
				"thinnest":
					return "Achte nur auf die Dicke, nicht auf die Länge. Die dünnste Form ist am schmalsten."
				"thickest":
					return "Achte nur auf die Dicke, nicht auf die Länge. Die dickste Form ist am breitesten."
			return "Vergleiche die Formen ganz genau."
		"story":
			return "Überlege, welches Bild zuerst passiert. Achte auf kleine Hinweise in den Bildern."
		"spot_error":
			return "Lies langsam. Achte auf Großschreibung, Endungen und die Zeitform."
		"learn_quiz":
			return "Tippe auf „Wissen“ und lies die Merksätze. Suche dann die Antwort, die dazu passt."
		"scenario":
			return "Überlege, was als Nächstes passiert und welche Folgen deine Wahl hat."
		"source_check":
			return "Frage dich: Wer hat das geschrieben? Gibt es Belege? Ist die Quelle aktuell?"
		"experiment":
			return "Überlege zuerst, was du vermutest. Beobachte dann genau und vergleiche mit deiner Vermutung."
		"trace":
			return "Fahre langsam und ohne Eile auf der Linie. Du kannst auch neu ansetzen."
		"tap_rhythm":
			return "Sprich das Wort langsam und klatsche bei jeder Silbe einmal."
		"balance":
			return "Auf beiden Seiten der Waage muss am Ende gleich viel liegen."
		"clock_set":
			return "Der kleine Zeiger zeigt die Stunde, der große die Minuten."
		"money_pay":
			return "Zähle die Münzen und Scheine zusammen. Ein Euro sind 100 Cent."
		"bar_model":
			return "Der ganze Streifen ist die Gesamtzahl. Überlege, welcher Teil gesucht ist."
		"number_line":
			return "Schau, zwischen welchen beiden Markierungen die gesuchte Zahl liegt."
		_:
			return "Lies die Aufgabe noch einmal langsam. Markiere, was du schon weißt, und gehe Schritt für Schritt vor."


static func math_hint(prompt: String, show_count_marks: bool = false) -> String:
	if prompt.contains("einer") or prompt.contains("zehner") or prompt.contains("hunderter") or prompt.contains("tausender"):
		return "Schau genau auf die Stelle der Zahl: Einer stehen ganz rechts, davor kommen Zehner, Hunderter und Tausender."
	if prompt.contains("uhr") or prompt.contains("minuten") or prompt.contains("stunde"):
		return "Der kleine Zeiger zeigt die Stunde, der große die Minuten. Zähle in Fünf-Minuten-Schritten."
	if prompt.contains("waage") or prompt.contains("gleichgewicht"):
		return "Auf beiden Seiten der Waage muss am Ende gleich viel liegen."
	if prompt.contains("zahlenstrahl") or prompt.contains("strahl"):
		return "Schau, zwischen welchen beiden Markierungen die gesuchte Zahl liegt."
	if prompt.contains("streifen") or prompt.contains("bar"):
		return "Der ganze Streifen ist die Gesamtzahl. Überlege, welcher Teil gesucht ist."
	if prompt.contains("€") or prompt.contains("cent") or prompt.contains("geld") or prompt.contains("bezahl"):
		return "Rechne Euro und Cent getrennt. Achte auf die Umrechnung zwischen Euro und Cent."
	if prompt.contains("runde") or prompt.contains("gerundet"):
		return "Schau auf die Ziffer direkt hinter der Stelle, auf die du rundest."
	if prompt.contains("schriftlich"):
		return "Rechne von rechts nach links, Stelle für Stelle. Denke an den Übertrag."
	if prompt.contains("rest"):
		return "Teile so oft wie möglich. Was übrig bleibt, ist der Rest."
	if prompt.contains("meter") or prompt.contains("zentimeter") or prompt.contains("kilometer") or prompt.contains("gramm") or prompt.contains("kilogramm"):
		return "Achte auf die Einheit und wandle in die kleinere Einheit um."
	if prompt.contains("bruch") or prompt.contains("zähler") or prompt.contains("nenner"):
		return "Der Nenner sagt, in wie viele Teile geteilt wird. Der Zähler zählt die Teile."
	if prompt.contains("durchschnitt"):
		return "Zähle alle Werte zusammen und teile durch die Anzahl der Werte."
	if prompt.contains("umfang"):
		return "Addiere alle Seitenlängen der Form."
	if prompt.contains("fläche") or prompt.contains("flächeninhalt"):
		return "Rechne Länge mal Breite."
	if prompt.contains("gerade") or prompt.contains("ungerade"):
		return "Gerade Zahlen lassen sich in zwei gleiche Teile teilen, ungerade nicht."
	if prompt.contains("nachfolger") or prompt.contains("vorgänger") or prompt.contains("kommt nach") or prompt.contains("kommt vor"):
		return "Zähle in Gedanken einen Schritt weiter oder zurück."
	if prompt.contains("größer") or prompt.contains("kleiner") or prompt.contains("vergleiche"):
		return "Vergleiche zuerst die größere Stelle, dann die nächste."
	if prompt.contains("ordne") or prompt.contains("reihenfolge") or prompt.contains("sortiere"):
		return "Vergleiche die Zahlen und ordne sie von klein nach groß."
	if prompt.contains("verdopp") or prompt.contains("halbier"):
		return "Verdoppeln heißt zweimal die Zahl, halbieren heißt in zwei gleiche Teile teilen."
	if prompt.contains("muster") or prompt.contains("setze die reihe fort") or prompt.contains("reihe fort"):
		return "Schau, wie sich die Zahlen von Schritt zu Schritt verändern."
	if prompt.contains("fehlt") or prompt.contains("fehlen"):
		return "Zähle von der bekannten Zahl bis zur Zielzahl."
	if prompt.contains("ecke") or prompt.contains("seite") or prompt.contains("form") or prompt.contains("dreieck") or prompt.contains("quadrat") or prompt.contains("kreis"):
		return "Zähle Ecken und Seiten genau ab. Schau dir die Form Schritt für Schritt an."
	if prompt.contains("geteilt") or prompt.contains(":") or prompt.contains("÷"):
		return "Überlege, wie oft die zweite Zahl in die erste passt. Teilen ist das Gegenteil von Malnehmen."
	if prompt.contains("mal") or prompt.contains("×") or prompt.contains("·"):
		return "Nutze eine Reihe, die du schon sicher kannst, und zähle die Schritte."
	if prompt.contains("minus") or prompt.contains("-"):
		return "Zerlege die Zahl in leichte Teile oder zähle rückwärts. Du kannst auch erst bis zur Zehnerzahl rechnen."
	if prompt.contains("plus") or prompt.contains("+"):
		return "Zerlege die Zahlen in leichte Teile. Rechne zuerst bis zur nächsten Zehnerzahl und dann weiter."
	if prompt.contains("zähle") or prompt.contains("wie viele"):
		if show_count_marks:
			return "Zähle langsam und in kleinen Gruppen. Tippe die Dinge an und streiche sie ab."
		return "Zähle langsam und in kleinen Gruppen."
	return "Rechne Schritt für Schritt. Zerlege die Aufgabe in kleine Teile, wenn es hilft."


static func task_shows_count_marks(task: Dictionary) -> bool:
	var task_type := str(task.get("type", "")).to_lower()
	return (task_type == "visual_numpad" or task_type == "visual_choice") and int(task.get("left", 0)) > 0
