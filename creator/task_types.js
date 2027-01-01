// Automatisch erzeugt aus data/task_types.json.
// Nicht von Hand bearbeiten: python3 tools/generate_creator_task_types.py
window.FILL_TASK_TYPES = {
  "format": "fill.tasktypes",
  "format_version": 1,
  "order": [
    "choice",
    "color_choice",
    "dictation",
    "keyboard",
    "audio",
    "drag",
    "numpad",
    "order",
    "visual_numpad",
    "visual_choice",
    "drag_count",
    "match_pairs",
    "memory",
    "sort_bins",
    "size_tap",
    "scene_tap",
    "story",
    "spot_error",
    "teach_fill",
    "number_line",
    "balance",
    "bar_model",
    "clock_set",
    "money_pay",
    "trace",
    "tap_rhythm",
    "experiment",
    "scenario",
    "source_check",
    "learn_quiz",
    "place_parts",
    "puzzle",
    "code"
  ],
  "types": {
    "choice": {
      "label": "Auswahl (Text, Bild, Farbe)",
      "description": "Das Kind tippt die richtige von mehreren Antworten an.",
      "default_prompt": "Wähle die richtige Antwort.",
      "fields": [
        {
          "key": "choices",
          "label": "Antwortmöglichkeiten",
          "kind": "choices"
        }
      ]
    },
    "color_choice": {
      "label": "Farben wählen",
      "description": "Farbfelder werden gezeigt; das Kind tippt die gesuchte Farbe direkt an.",
      "default_prompt": "Drücke auf die richtige Farbe.",
      "fields": [
        {
          "key": "choices",
          "label": "Farben",
          "kind": "color_choices",
          "default": [
            {
              "value": "rot",
              "label": "Rot",
              "color": "#E53935",
              "hide_label": true
            },
            {
              "value": "gelb",
              "label": "Gelb",
              "color": "#FDD835",
              "hide_label": true
            },
            {
              "value": "blau",
              "label": "Blau",
              "color": "#1E88E5",
              "hide_label": true
            }
          ]
        }
      ]
    },
    "dictation": {
      "label": "Diktat (Tastatur)",
      "description": "Das Kind hört ein Wort und schreibt es auf der Kinder-Tastatur.",
      "default_prompt": "Schreibe das Wort, das Fill vorliest.",
      "fields": [
        {
          "key": "context",
          "label": "Kontextsatz (wird mit vorgelesen)",
          "kind": "text",
          "default": ""
        },
        {
          "key": "keyboard_layout",
          "label": "Tastatur",
          "kind": "text",
          "default": "de",
          "hint": "de oder en"
        },
        {
          "key": "max_length",
          "label": "Maximale Zeichen",
          "kind": "int",
          "default": 24,
          "min": 1,
          "max": 80
        }
      ]
    },
    "keyboard": {
      "label": "Freie Eingabe (Tastatur)",
      "description": "Eine freie Antwort wird über die Kinder-Tastatur eingegeben.",
      "default_prompt": "Schreibe die Antwort.",
      "fields": [
        {
          "key": "keyboard_layout",
          "label": "Tastatur",
          "kind": "text",
          "default": "de",
          "hint": "de oder en"
        },
        {
          "key": "max_length",
          "label": "Maximale Zeichen",
          "kind": "int",
          "default": 40,
          "min": 1,
          "max": 120
        }
      ]
    },
    "audio": {
      "label": "Hören + Auswahl",
      "description": "Ein Geräusch oder Wort wird abgespielt, dann wird eine Antwort gewählt.",
      "default_prompt": "Hör zu und tippe auf die richtige Antwort.",
      "fields": [
        {
          "key": "animal",
          "label": "Geräusch (optional)",
          "kind": "animal",
          "default": ""
        },
        {
          "key": "choices",
          "label": "Antwortmöglichkeiten",
          "kind": "choices"
        },
        {
          "key": "audio_path",
          "label": "Eigene Audiodatei (optional, sonst Vorlesen)",
          "kind": "asset",
          "asset_mode": "audio",
          "default": ""
        }
      ]
    },
    "drag": {
      "label": "Ziehen / Antippen",
      "description": "Ein Wort oder Bild wird in das Antwortfeld gezogen oder angetippt.",
      "default_prompt": "Ziehe die richtige Antwort in das Feld.",
      "fields": [
        {
          "key": "choices",
          "label": "Bausteine",
          "kind": "choices"
        }
      ]
    },
    "numpad": {
      "label": "Zahlenblock",
      "description": "Die Antwort wird über den großen Zahlenblock eingegeben.",
      "default_prompt": "Wie lautet die Antwort?",
      "fields": []
    },
    "order": {
      "label": "Reihenfolge",
      "description": "Kacheln werden in die richtige Reihenfolge gebracht.",
      "default_prompt": "Bringe die Kacheln in die richtige Reihenfolge.",
      "fields": [
        {
          "key": "tiles",
          "label": "Kacheln (eine pro Zeile)",
          "kind": "lines",
          "default": [
            "Erstes",
            "Zweites",
            "Drittes"
          ]
        },
        {
          "key": "joiner",
          "label": "Trennzeichen für die Lösung",
          "kind": "text",
          "default": " "
        }
      ]
    },
    "visual_numpad": {
      "label": "Bilder rechnen (Zahlenblock)",
      "description": "Icon-Gruppen zeigen eine Rechnung, die Antwort kommt über den Zahlenblock.",
      "default_prompt": "Wie viele sind es zusammen?",
      "fields": [
        {
          "key": "icon",
          "label": "Icon",
          "kind": "asset",
          "asset_mode": "image",
          "default": "res://assets/ui/icon_lemon.png"
        },
        {
          "key": "left",
          "label": "Anzahl links",
          "kind": "int",
          "default": 2,
          "min": 0,
          "max": 20
        },
        {
          "key": "right",
          "label": "Anzahl rechts",
          "kind": "int",
          "default": 3,
          "min": 0,
          "max": 20
        },
        {
          "key": "operator",
          "label": "Rechenzeichen",
          "kind": "text",
          "default": "+",
          "hint": "+, - oder leer"
        }
      ]
    },
    "visual_choice": {
      "label": "Bilder + Auswahl",
      "description": "Icon-Gruppen werden gezeigt; das Kind wählt die richtige Zahl aus.",
      "default_prompt": "Wie viele sind es zusammen?",
      "fields": [
        {
          "key": "icon",
          "label": "Icon",
          "kind": "asset",
          "asset_mode": "image",
          "default": "res://assets/ui/icon_lemon.png"
        },
        {
          "key": "left",
          "label": "Anzahl links",
          "kind": "int",
          "default": 3,
          "min": 0,
          "max": 20
        },
        {
          "key": "right",
          "label": "Anzahl rechts",
          "kind": "int",
          "default": 2,
          "min": 0,
          "max": 20
        },
        {
          "key": "operator",
          "label": "Rechenzeichen",
          "kind": "text",
          "default": "+",
          "hint": "+ oder -; leer = nur linke Gruppe; ? = Vergleichsaufgabe (links/rechts/gleich viele)"
        },
        {
          "key": "choices",
          "label": "Zahlen zur Auswahl",
          "kind": "choices",
          "default": [
            "4",
            "5",
            "6"
          ]
        }
      ]
    },
    "drag_count": {
      "label": "Mengen ziehen",
      "description": "Mehrere gleiche Icons werden in einen Behälter gezogen und gezählt.",
      "default_prompt": "Füge drei Zitronen in den Korb.",
      "fields": [
        {
          "key": "item_image",
          "label": "Icon",
          "kind": "asset",
          "asset_mode": "image",
          "default": "res://assets/ui/icon_lemon.png"
        },
        {
          "key": "item_label",
          "label": "Einzahl",
          "kind": "text",
          "default": "Zitrone"
        },
        {
          "key": "item_plural",
          "label": "Mehrzahl",
          "kind": "text",
          "default": "Zitronen"
        },
        {
          "key": "container_label",
          "label": "Behälter",
          "kind": "text",
          "default": "Korb"
        },
        {
          "key": "available",
          "label": "Verfügbare Teile",
          "kind": "int",
          "default": 5,
          "min": 1,
          "max": 8
        }
      ]
    },
    "match_pairs": {
      "label": "Paare zuordnen",
      "description": "Zwei Karten passen zusammen und werden nacheinander angetippt.",
      "default_prompt": "Finde die Paare.",
      "fields": [
        {
          "key": "pairs",
          "label": "Paare",
          "kind": "pairs"
        }
      ]
    },
    "memory": {
      "label": "Memory",
      "description": "Wie Paare zuordnen, aber die Karten sind verdeckt.",
      "default_prompt": "Memory: Finde die Paare.",
      "fields": [
        {
          "key": "pairs",
          "label": "Paare",
          "kind": "pairs"
        }
      ]
    },
    "sort_bins": {
      "label": "Sortieren",
      "description": "Lege Körbe an und ordne jede Karte dem passenden Korb zu.",
      "default_prompt": "Sortiere die Karten.",
      "structured_keys": [
        "tiles"
      ],
      "fields": [
        {
          "key": "bins",
          "label": "Körbe und Karten",
          "kind": "sort_bins",
          "default": [
            {
              "id": "b1",
              "label": "Gruppe A"
            },
            {
              "id": "b2",
              "label": "Gruppe B"
            }
          ]
        }
      ],
      "extras": {
        "tiles": [
          {
            "value": "Karte 1",
            "label": "Karte 1",
            "bin": "b1"
          },
          {
            "value": "Karte 2",
            "label": "Karte 2",
            "bin": "b2"
          }
        ]
      }
    },
    "size_tap": {
      "label": "Größen tippen (groß/klein/dick/dünn)",
      "description": "Das Kind vergleicht Formen und tippt die kleinste, größte, dünnste oder dickste an. Die Formen werden automatisch angeordnet.",
      "default_prompt": "Tippe die größte Form an.",
      "structured_keys": [
        "items"
      ],
      "fields": [
        {
          "key": "shape",
          "label": "Form",
          "kind": "dropdown",
          "default": "dot",
          "options": [
            {
              "value": "dot",
              "label": "Punkte"
            },
            {
              "value": "bar",
              "label": "Balken"
            },
            {
              "value": "ring",
              "label": "Ringe"
            },
            {
              "value": "image",
              "label": "Bilder"
            }
          ]
        },
        {
          "key": "target",
          "label": "Was soll angetippt werden?",
          "kind": "dropdown",
          "default": "largest",
          "options": [
            {
              "value": "largest",
              "label": "die größte Form"
            },
            {
              "value": "smallest",
              "label": "die kleinste Form"
            },
            {
              "value": "thickest",
              "label": "die dickste Form"
            },
            {
              "value": "thinnest",
              "label": "die dünnste Form"
            }
          ]
        },
        {
          "key": "color",
          "label": "Farbe",
          "kind": "dropdown",
          "default": "teal",
          "options": [
            {
              "value": "teal",
              "label": "Türkis"
            },
            {
              "value": "orange",
              "label": "Orange"
            },
            {
              "value": "purple",
              "label": "Violett"
            },
            {
              "value": "blue",
              "label": "Blau"
            },
            {
              "value": "red",
              "label": "Rot"
            },
            {
              "value": "green",
              "label": "Grün"
            }
          ]
        },
        {
          "key": "count",
          "label": "Anzahl Formen",
          "kind": "int",
          "default": 6,
          "min": 4,
          "max": 6
        },
        {
          "key": "image",
          "label": "Bild (nur bei Form „Bilder“)",
          "kind": "asset",
          "asset_mode": "image",
          "default": "res://assets/ui/icon_lemon.png"
        }
      ]
    },
    "scene_tap": {
      "label": "Bild antippen",
      "description": "Das Kind hört einen Befehl und tippt das richtige Bild an.",
      "default_prompt": "Hör zu und tippe auf das richtige Bild.",
      "fields": [
        {
          "key": "items",
          "label": "Bilder und richtiges Bild",
          "kind": "scene_items",
          "default": []
        },
        {
          "key": "command",
          "label": "Hörbefehl (optional)",
          "kind": "text",
          "default": ""
        },
        {
          "key": "scene_image",
          "label": "Szenenbild (nur für Profis)",
          "kind": "asset",
          "asset_mode": "image",
          "default": ""
        }
      ],
      "extras": {
        "hotspots": []
      }
    },
    "story": {
      "label": "Geschichte ordnen",
      "description": "Die Karten werden in der Reihenfolge angelegt, in der sie richtig sind.",
      "default_prompt": "Bringe die Geschichte in die richtige Reihenfolge.",
      "fields": [
        {
          "key": "cards",
          "label": "Geschichten-Karten",
          "kind": "story_cards",
          "default": [
            {
              "value": "Anfang",
              "label": "Anfang"
            },
            {
              "value": "Mitte",
              "label": "Mitte"
            },
            {
              "value": "Ende",
              "label": "Ende"
            }
          ]
        },
        {
          "key": "questions",
          "label": "Fragen zur Geschichte (optional)",
          "kind": "story_questions",
          "default": []
        }
      ]
    },
    "spot_error": {
      "label": "Fehler finden",
      "description": "Schreibe den Satz, wähle das falsche Wort und die richtige Korrektur.",
      "default_prompt": "Finde den Fehler.",
      "structured_keys": [
        "wrong_index",
        "fix_choices",
        "fix_answer"
      ],
      "fields": [
        {
          "key": "tokens",
          "label": "Satz und Korrektur",
          "kind": "spot_error",
          "default": [
            "Das",
            "ist",
            "ein",
            "Fehler",
            "."
          ]
        }
      ],
      "extras": {
        "wrong_index": 3,
        "fix_choices": [
          "richtig"
        ],
        "fix_answer": "richtig"
      }
    },
    "teach_fill": {
      "label": "Erklär es Fill",
      "description": "Das Kind wählt die beste Begründung.",
      "default_prompt": "Warum ist das so?",
      "fields": [
        {
          "key": "choices",
          "label": "Begründungen",
          "kind": "choices"
        }
      ]
    },
    "number_line": {
      "label": "Zahlenstrahl",
      "description": "Die gesuchte Zahl wird auf einem Zahlenstrahl eingestellt.",
      "default_prompt": "Wo liegt die Zahl?",
      "fields": [
        {
          "key": "min",
          "label": "Minimum",
          "kind": "int",
          "default": 0,
          "min": 0,
          "max": 1000
        },
        {
          "key": "max",
          "label": "Maximum",
          "kind": "int",
          "default": 20,
          "min": 1,
          "max": 1000
        },
        {
          "key": "target",
          "label": "Gesuchte Zahl",
          "kind": "int",
          "default": 7,
          "min": 0,
          "max": 1000
        },
        {
          "key": "tolerance",
          "label": "Toleranz",
          "kind": "float",
          "default": 0.0,
          "min": 0.0,
          "max": 10.0
        }
      ]
    },
    "balance": {
      "label": "Waage",
      "description": "Gewichte werden so gelegt, dass die Waage im Gleichgewicht ist.",
      "default_prompt": "Bringe die Waage ins Gleichgewicht.",
      "fields": [
        {
          "key": "left",
          "label": "Gewicht links",
          "kind": "int",
          "default": 8,
          "min": 1,
          "max": 100
        },
        {
          "key": "weights",
          "label": "Gewichte (Komma-getrennt)",
          "kind": "csv",
          "value_type": "int",
          "default": [
            1,
            2,
            3,
            5
          ]
        }
      ]
    },
    "bar_model": {
      "label": "Streifenmodell",
      "description": "Ein unbekannter Teil eines Balkens wird berechnet.",
      "default_prompt": "Wie groß ist der unbekannte Teil?",
      "fields": [
        {
          "key": "parts",
          "label": "Teile (Komma-getrennt)",
          "kind": "csv",
          "value_type": "int",
          "default": [
            3,
            4,
            5,
            2
          ]
        },
        {
          "key": "total",
          "label": "Gesamt",
          "kind": "int",
          "default": 14,
          "min": 1,
          "max": 1000
        },
        {
          "key": "unknown",
          "label": "Welcher Teil ist unbekannt? (1 = erster Teil)",
          "kind": "index1",
          "default": 3,
          "min": 1,
          "max": 20
        },
        {
          "key": "choices",
          "label": "Antwortmöglichkeiten (eine pro Zeile)",
          "kind": "lines",
          "default": [
            "2",
            "3",
            "4"
          ]
        }
      ]
    },
    "clock_set": {
      "label": "Uhr stellen",
      "description": "Die Zeiger werden auf die vorgegebene Uhrzeit im 12- oder 24-Stunden-Format gestellt.",
      "default_prompt": "Stelle die Uhr.",
      "fields": [
        {
          "key": "hour",
          "label": "Stunde (0–23)",
          "kind": "int",
          "default": 3,
          "min": 0,
          "max": 23,
          "hint": "0–12 für das 12-Stunden-Format, 13–23 für das 24-Stunden-Format (z. B. 14 für 14:30 Uhr)."
        },
        {
          "key": "minute",
          "label": "Minute (5er-Schritte)",
          "kind": "int",
          "default": 30,
          "min": 0,
          "max": 55,
          "hint": "Nur 5er-Schritte (0, 5, 10, …, 55)."
        }
      ]
    },
    "money_pay": {
      "label": "Geld bezahlen",
      "description": "Der Betrag wird passend mit Münzen gelegt.",
      "default_prompt": "Bezahle den Betrag passend.",
      "fields": [
        {
          "key": "price_cents",
          "label": "Preis in Euro (z. B. 3,50)",
          "kind": "euro",
          "default": 300
        },
        {
          "key": "coins",
          "label": "Münzen zum Bezahlen",
          "kind": "coins",
          "default": [
            10,
            20,
            50,
            100,
            200
          ]
        },
        {
          "key": "show_paid_total",
          "label": "Bezahlt-Summe anzeigen (für jüngere Kinder)",
          "kind": "bool",
          "default": true
        }
      ]
    },
    "trace": {
      "label": "Nachspuren",
      "description": "Eine Form oder ein Buchstabe wird mit dem Finger nachgespurt.",
      "default_prompt": "Spure die Form nach.",
      "fields": [
        {
          "key": "glyph",
          "label": "Zeichen / Form",
          "kind": "text",
          "default": "A"
        },
        {
          "key": "waypoints",
          "label": "Wegpunkte (0 = links/oben, 1 = rechts/unten)",
          "kind": "points",
          "default": [
            [
              0.3,
              0.8
            ],
            [
              0.5,
              0.2
            ],
            [
              0.7,
              0.8
            ],
            [
              0.4,
              0.6
            ],
            [
              0.6,
              0.6
            ]
          ]
        }
      ],
      "extras": {
        "min_coverage": 0.45,
        "trace_tolerance": 0.22
      }
    },
    "tap_rhythm": {
      "label": "Silben klopfen",
      "description": "Das Kind klopft die Silben eines Wortes.",
      "default_prompt": "Klopfe die Silben.",
      "fields": [
        {
          "key": "taps",
          "label": "Anzahl Silben",
          "kind": "int",
          "default": 3,
          "min": 1,
          "max": 10
        },
        {
          "key": "glyph",
          "label": "Wort (optional)",
          "kind": "text",
          "default": ""
        }
      ]
    },
    "experiment": {
      "label": "Experiment",
      "description": "Vermutung, Beobachtung und Erklärung werden verbunden.",
      "default_prompt": "Was vermutest du?",
      "fields": [
        {
          "key": "predict_choices",
          "label": "Vermutungen (eine pro Zeile)",
          "kind": "lines",
          "default": [
            "Es schwimmt.",
            "Es sinkt."
          ]
        },
        {
          "key": "predict_answer",
          "label": "Richtige Vermutung",
          "kind": "text",
          "default": "Es sinkt."
        },
        {
          "key": "observation",
          "label": "Beobachtung",
          "kind": "multiline",
          "default": "Der Stein sinkt nach unten."
        },
        {
          "key": "explain_choices",
          "label": "Erklärungen (eine pro Zeile)",
          "kind": "lines",
          "default": [
            "Der Stein ist schwerer als Wasser.",
            "Der Stein ist leichter als Wasser."
          ]
        },
        {
          "key": "explain_answer",
          "label": "Richtige Erklärung",
          "kind": "text",
          "default": "Der Stein ist schwerer als Wasser."
        }
      ]
    },
    "scenario": {
      "label": "Alltagssituation",
      "description": "Mehrere Entscheidungen werden nacheinander getroffen.",
      "default_prompt": "Was machst du?",
      "fields": [
        {
          "key": "steps",
          "label": "Schritte der Situation",
          "kind": "scenario_steps",
          "default": [
            {
              "prompt": "Du bekommst eine unbekannte Nachricht.",
              "choices": [
                "Ich frage einen Erwachsenen.",
                "Ich antworte sofort."
              ],
              "answer": "Ich frage einen Erwachsenen."
            }
          ]
        }
      ]
    },
    "source_check": {
      "label": "Quelle prüfen",
      "description": "Eine Behauptung und ihre Quelle werden mit Kriterien geprüft.",
      "default_prompt": "Was muss man prüfen?",
      "fields": [
        {
          "key": "claim",
          "label": "Behauptung",
          "kind": "text",
          "default": ""
        },
        {
          "key": "source",
          "label": "Quelle",
          "kind": "text",
          "default": ""
        },
        {
          "key": "criteria",
          "label": "Was muss geprüft werden?",
          "kind": "criteria",
          "default": [
            {
              "id": "autor",
              "label": "Autor genannt",
              "correct": true
            },
            {
              "id": "beweis",
              "label": "Beweise vorhanden",
              "correct": true
            },
            {
              "id": "rufe",
              "label": "Viele Ausrufezeichen",
              "correct": false
            }
          ]
        }
      ]
    },
    "learn_quiz": {
      "label": "Lernkarten-Quiz",
      "description": "Eine Quizfrage mit Wissen-Button und Merksätzen.",
      "default_prompt": "Was stimmt?",
      "fields": [
        {
          "key": "choices",
          "label": "Antwortmöglichkeiten",
          "kind": "choices"
        },
        {
          "key": "info_title",
          "label": "Titel des Wissen-Kastens",
          "kind": "text",
          "default": "Wissen"
        },
        {
          "key": "info",
          "label": "Merksatz",
          "kind": "multiline",
          "default": ""
        },
        {
          "key": "info_items",
          "label": "Merksätze (einer pro Zeile)",
          "kind": "lines",
          "default": []
        }
      ]
    },
    "place_parts": {
      "label": "An die richtige Stelle (Bildpuzzle)",
      "description": "Teile werden an die richtige Stelle im Bild gezogen. Teile und Felder werden als JSON eingetragen; die Antwort wird aus den Feldern berechnet.",
      "default_prompt": "Ziehe die Teile an die richtige Stelle.",
      "fields": [
        {
          "key": "board_image",
          "label": "Hintergrundbild (optional)",
          "kind": "asset",
          "asset_mode": "image",
          "default": ""
        },
        {
          "key": "board_aspect",
          "label": "Seitenverhältnis (Breite/Höhe)",
          "kind": "float",
          "default": 1.6,
          "min": 1.0,
          "max": 2.5
        },
        {
          "key": "show_ghosts",
          "label": "Schattenbilder in den Feldern zeigen",
          "kind": "bool",
          "default": true
        },
        {
          "key": "explanation",
          "label": "Erklärung (Warum-Button)",
          "kind": "multiline",
          "default": "Die Sonne steht oben am Himmel. Die Wolke schwebt darunter."
        },
        {
          "key": "pieces",
          "label": "Teile als JSON",
          "kind": "json",
          "default": [
            {
              "id": "sonne",
              "label": "Sonne",
              "image": "res://assets/ui/pictures/wetter/sonne.png"
            },
            {
              "id": "wolke",
              "label": "Wolke",
              "image": "res://assets/ui/pictures/wetter/wolke.png"
            }
          ]
        },
        {
          "key": "slots",
          "label": "Felder als JSON (rect: x, y, Breite, Höhe von 0 bis 1)",
          "kind": "json",
          "default": [
            {
              "id": "oben",
              "label": "Oben",
              "rect": [
                0.55,
                0.1,
                0.15625,
                0.25
              ],
              "piece": "sonne"
            },
            {
              "id": "unten",
              "label": "Unten",
              "rect": [
                0.2,
                0.55,
                0.15625,
                0.25
              ],
              "piece": "wolke"
            }
          ]
        },
        {
          "key": "prefilled",
          "label": "Schon eingesetzte Felder (eine ID pro Zeile)",
          "kind": "lines",
          "default": []
        }
      ]
    },
    "puzzle": {
      "label": "Zahlenhaus",
      "description": "Ein Zahlenhaus: Die Dachzahl ist die Summe der beiden Fenster. Eine der drei Zahlen fehlt und wird berechnet.",
      "default_prompt": "Löse das Zahlenhaus.",
      "fields": [
        {
          "key": "puzzle_kind",
          "label": "Puzzle-Art",
          "kind": "dropdown",
          "default": "number_house",
          "options": [
            {
              "value": "number_house",
              "label": "Zahlenhaus"
            },
            {
              "value": "missing_number",
              "label": "Fehlende Zahl (4 + ? = 10)"
            },
            {
              "value": "clock_read",
              "label": "Uhrzeit lesen"
            },
            {
              "value": "number_trace",
              "label": "Zahl nachspuren"
            },
            {
              "value": "sound_picture",
              "label": "Geräusch zu Bild ziehen"
            }
          ]
        },
        {
          "key": "roof",
          "label": "Zahlenhaus: Dachzahl",
          "kind": "int",
          "default": 10,
          "min": 2,
          "max": 1000
        },
        {
          "key": "left",
          "label": "Zahlenhaus: linkes Fenster",
          "kind": "int",
          "default": 4,
          "min": 0,
          "max": 1000
        },
        {
          "key": "right",
          "label": "Zahlenhaus: rechtes Fenster",
          "kind": "int",
          "default": 6,
          "min": 0,
          "max": 1000
        },
        {
          "key": "missing",
          "label": "Zahlenhaus: fehlende Seite",
          "kind": "dropdown",
          "default": "right",
          "options": [
            {
              "value": "left",
              "label": "links"
            },
            {
              "value": "right",
              "label": "rechts"
            }
          ]
        },
        {
          "key": "equation",
          "label": "Fehlende Zahl: Rechnung mit ?",
          "kind": "text",
          "default": "4 + ? = 10"
        },
        {
          "key": "clock_hour",
          "label": "Uhr: Stunde (1–12)",
          "kind": "int",
          "default": 3,
          "min": 1,
          "max": 12
        },
        {
          "key": "clock_minute",
          "label": "Uhr: Minute",
          "kind": "int",
          "default": 30,
          "min": 0,
          "max": 59
        },
        {
          "key": "glyph",
          "label": "Zahl nachspuren: Ziffer",
          "kind": "text",
          "default": "3"
        },
        {
          "key": "waypoints",
          "label": "Zahl nachspuren: Wegpunkte",
          "kind": "points",
          "default": [
            [
              0.32,
              0.25
            ],
            [
              0.6,
              0.2
            ],
            [
              0.62,
              0.45
            ],
            [
              0.45,
              0.5
            ],
            [
              0.65,
              0.6
            ],
            [
              0.6,
              0.8
            ],
            [
              0.32,
              0.78
            ]
          ]
        },
        {
          "key": "animal",
          "label": "Geräusch",
          "kind": "animal",
          "default": ""
        },
        {
          "key": "choices",
          "label": "Antwortmöglichkeiten (Uhr/Geräusch)",
          "kind": "choices"
        }
      ],
      "extras": {
        "min_coverage": 0.4,
        "trace_tolerance": 0.22
      }
    },
    "wimmel": {
      "label": "Wimmelbild",
      "description": "Wird in der Wimmel-Werkstatt erstellt: Bild hochladen, Objekte markieren, Fakten hinterlegen.",
      "default_prompt": "Finde die gesuchten Dinge.",
      "fields": [],
      "extras": {
        "scene_image": "",
        "image_size": [
          0,
          0
        ],
        "items": [],
        "missions": []
      }
    },
    "code": {
      "label": "Programmieraufgabe (FillCode)",
      "description": "Lege Start und Ziel im 5×5-Feld fest. Alles Weitere ist optional. Programme (initial_commands, chips, program, solution) bestehen aus Befehlen wie {\"kind\":\"forward\"}, {\"kind\":\"left\"}, {\"kind\":\"right\"}, bei Richtungspfeilen {\"kind\":\"go\",\"dir\":\"east\"}, aus Wiederhole-Blöcken {\"kind\":\"repeat\",\"times\":3,\"body\":[…]}, mit \"until_goal\" aus {\"kind\":\"until_goal\",\"body\":[…]} (wiederhole bis zum Ziel) oder aus Wenn-Blöcken {\"kind\":\"if\",\"cond\":\"bush_ahead\",\"then\":[{\"kind\":\"left\"}],\"else\":[{\"kind\":\"forward\"}]} (Bedingungen: path_ahead, bush_ahead, water_ahead, lemon_ahead). Mit \"starts\" (Liste von {x, y, facing, walls …}) probiert Fill mehrere Gärten nacheinander; das Programm muss in allen gewinnen.",
      "default_prompt": "Bringe Fill zum Ziel.",
      "fields": [
        {
          "key": "mode",
          "label": "Aufgabenart",
          "kind": "dropdown",
          "default": "move",
          "options": [
            {
              "value": "move",
              "label": "Ziel erreichen"
            },
            {
              "value": "collect",
              "label": "Zitronen sammeln und Ziel erreichen"
            },
            {
              "value": "debug",
              "label": "Fehler im Programm finden"
            },
            {
              "value": "loop",
              "label": "Mit Wiederhole-Block lösen"
            },
            {
              "value": "parsons",
              "label": "Programm aus Teilen bauen"
            },
            {
              "value": "predict",
              "label": "Vorhersagen, was passiert"
            },
            {
              "value": "trace_path",
              "label": "Weg Feld für Feld antippen"
            }
          ]
        },
        {
          "key": "level",
          "label": "Stufe",
          "kind": "int",
          "default": 1,
          "min": 1,
          "max": 5
        },
        {
          "key": "start",
          "label": "Startfeld",
          "kind": "cell",
          "default": {
            "x": 0,
            "y": 0
          }
        },
        {
          "key": "goal",
          "label": "Zielfeld",
          "kind": "cell",
          "default": {
            "x": 4,
            "y": 4
          }
        },
        {
          "key": "facing",
          "label": "Fill schaut nach",
          "kind": "dropdown",
          "default": "east",
          "options": [
            {
              "value": "east",
              "label": "Osten →"
            },
            {
              "value": "south",
              "label": "Süden ↓"
            },
            {
              "value": "west",
              "label": "Westen ←"
            },
            {
              "value": "north",
              "label": "Norden ↑"
            }
          ]
        },
        {
          "key": "controls",
          "label": "Steuerung",
          "kind": "dropdown",
          "default": "turn",
          "options": [
            {
              "value": "turn",
              "label": "Drehen (Links/Rechts)"
            },
            {
              "value": "absolute",
              "label": "Richtungspfeile"
            }
          ]
        },
        {
          "key": "loops",
          "label": "Wiederhole-Block erlauben",
          "kind": "bool",
          "default": true
        },
        {
          "key": "until_goal",
          "label": "Block „Wiederhole bis Ziel“ erlauben",
          "kind": "bool",
          "default": false
        },
        {
          "key": "max_commands",
          "label": "Maximale Befehle",
          "kind": "int",
          "default": 8,
          "min": 1,
          "max": 20
        },
        {
          "key": "function_limit",
          "label": "Zauberspruch: Befehle (0 = kein Zauberspruch)",
          "kind": "int",
          "default": 0,
          "min": 0,
          "max": 6
        }
      ],
      "extras": {
        "walls": [],
        "collectibles": [],
        "initial_commands": [],
        "chips": [],
        "program": [],
        "solution": [],
        "function": [],
        "path": [],
        "choices": [],
        "starts": [],
        "conditions": []
      }
    }
  }
};
