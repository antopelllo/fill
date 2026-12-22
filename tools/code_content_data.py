"""Gemeinsame Texte und Hilfen für die FillCode-Inhalte.

Genutzt von `generate_code_content.py` und `generate_code_specials.py`, damit
beide Generatoren dieselben Abschnitts-Geschichten und Bewertungswerte
schreiben (sonst würden sich ihre `--check`-Läufe widersprechen).
"""
from __future__ import annotations

import json
from typing import Any

import code_model as model

# Abschnitt → (Geschichte am Anfang, Abschlusssatz). Fill spricht den ersten Satz
# zu Beginn und der Ergebnisbildschirm hängt den zweiten bei Erfolg an.
STORIES: dict[str, tuple[str, str]] = {
    "code_k0_s01": ("Fill möchte zu seinem Limonadenglas. Tippe die Felder, über die er laufen soll.", "Fill hat sein Limonadenglas erreicht!"),
    "code_k0_s02": ("Ein kleiner Fluss versperrt den Weg. Mit einem Stein kommt Fill hinüber.", "Fill ist trocken über den Fluss gekommen!"),
    "code_k0_s03": ("Dieser Fluss ist breit. Lege mehrere Steine hintereinander.", "Kein Tropfen Wasser an Fills Schuhen!"),
    "code_k0_s04": ("Fill kann springen! Lege einen Sprungstein und hüpfe über den Fluss.", "Was für ein Sprung!"),
    "code_k1_s01": ("Heute läuft Fill nach Pfeilen. Tippe den Pfeil in die Richtung, in die er gehen soll.", "Fill ist Schritt für Schritt am Ziel!"),
    "code_k1_s02": ("Fill kann sich auf der Stelle drehen. Links und Rechts zeigen ihm die Richtung.", "Fill hat sich richtig gedreht und ist angekommen!"),
    "code_k1_s03": ("Der Weg hat Ecken. Überlege erst, wo Fill abbiegen muss.", "Alle Ecken gemeistert!"),
    "code_k1_s04": ("Fill ist gern bequem. Ein Wiederhole-Block macht dasselbe gleich mehrmals.", "Mit dem Wiederhole-Block spart Fill viele Befehle!"),
    "code_k1_s05": ("Oje, in diesem Programm steckt ein Fehler. Finde ihn und tausche den Befehl.", "Fehler gefunden und repariert!"),
    "code_k1_s06": ("Die Befehle sind durcheinandergeraten. Setze die Teile in die richtige Reihenfolge.", "Das Puzzle ist gelöst!"),
    "code_k1_s07": ("Ein Fluss! Lege einen Eisstein ins Wasser, damit Fill darüber rutschen kann.", "Fill ist über das Eis gerutscht!"),
    "code_k1_s08": ("Jetzt gibt es Pfeile für jede Richtung. Plane den Weg um die Ecken.", "Fill kennt alle Wege im Garten!"),
    "code_k2_s01": ("Büsche und Steine stehen im Weg. Suche den freien Weg zum Limonadenglas.", "Fill hat den Weg durch den Garten gefunden!"),
    "code_k2_s02": ("Im Garten liegen Zitronen. Sammle sie alle, bevor du zum Glas gehst.", "Alle Zitronen sind im Korb!"),
    "code_k2_s03": ("Wiederhole-Blöcke sind Fills Abkürzung. Packe gleiche Befehle zusammen.", "Kurz und schlau programmiert!"),
    "code_k2_s04": ("Im Programm steckt ein Fehler. Prüfe jeden Befehl der Reihe nach.", "Fehler gefunden und repariert!"),
    "code_k2_s05": ("Weniger Befehle sind besser! Spare mit Wiederhole-Blöcken.", "Was für ein kurzes Programm!"),
    "code_k2_s06": ("Die Teile liegen bereit. Baue daraus den richtigen Weg.", "Das Puzzle ist gelöst!"),
    "code_k2_s07": ("Fill will Zitronen auf einer Treppe sammeln. Das Muster wiederholt sich – packe es in einen Block.", "Das Muster sitzt!"),
    "code_k3_s01": ("Heute sind die Wege lang. Zerlege sie in kleine Stücke.", "Auch die langen Wege sind geschafft!"),
    "code_k3_s02": ("Zitronen liegen an den Ecken. Dreh dich geschickt und sammle sie alle.", "Der Korb ist voll!"),
    "code_k3_s03": ("Sammle Zitronen auf langen Strecken und nutze Wiederhole-Blöcke.", "Kurz, schnell und alles eingesammelt!"),
    "code_k3_s04": ("Gleich zwei Fehler haben sich versteckt. Finde beide.", "Beide Fehler sind repariert!"),
    "code_k3_s05": ("Erkennst du das Muster? Schreibe es nur einmal auf und wiederhole es.", "Muster erkannt!"),
    "code_k3_s06": ("Was macht dieses Programm? Sag es voraus und baue neue Wege.", "Du denkst wie ein Profi!"),
    "code_k3_s07": ("Zitronen, Büsche und ein Muster. Ein Wiederhole-Block mit mehreren Befehlen hilft dir.", "Muster-Meister am Werk!"),
    "code_k4_s01": ("Im Labyrinth gibt es viele Sackgassen. Plane deinen Weg gut.", "Fill hat aus dem Labyrinth herausgefunden!"),
    "code_k4_s02": ("Auf dem langen Pfad liegen viele Zitronen. Überlege die beste Reihenfolge.", "Alle Zitronen gesammelt!"),
    "code_k4_s03": ("Jetzt wird es knifflig: Prüfe das Programm Befehl für Befehl.", "Fehlerjäger-Urkunde verdient!"),
    "code_k4_s04": ("Kurz und knapp: Mit sehr wenigen Befehlen zum Ziel.", "Kürzer geht es kaum!"),
    "code_k4_s05": ("Der Meisterpfad: Zitronen sammeln und dabei Wiederhole-Blöcke nutzen.", "Meisterpfad geschafft!"),
    "code_k4_s06": ("Zum Schluss ein Puzzle für Meister.", "Das Meister-Puzzle ist gelöst!"),
    "code_k4_s07": ("Lange Muster mit Zitronen und Hindernissen. Wähle die Befehle im Block klug.", "Muster-Profi!"),
    "code_k4_s09": ("Fill probiert mehrere Gärten aus. Der Block „Bis Ziel“ wiederholt, bis er am Limonadenglas ist.", "Egal wo Fill startet: Er kommt immer ans Ziel!"),
    "code_k4_s10": ("Fill schaut vor sich und entscheidet selbst: Wenn da ein Busch ist, dann dreht er sich, sonst geht er weiter.", "Fill trifft kluge Entscheidungen wie ein echter Programmierer!"),
    "code_k2_s08": ("Es hat geschneit! Fill braucht einen Schlüssel für die Tür und einen Schalter für die Brücke.", "Fill hat den Winter-Garten gemeistert!"),
    "code_k3_s08": ("Im Schnee wohnt ein Eisfuchs. Er zieht nach jedem Schritt weiter. Mit „Warten“ lässt Fill ihn vorbei.", "Fill und der Eisfuchs sind Freunde geworden!"),
    "code_k4_s11": ("Jetzt kommt alles zusammen: Schlüssel, Schalter und der Eisfuchs. Plane jeden Schritt und warte im richtigen Moment.", "Meisterweg im Schnee geschafft!"),
    "code_k4_s08": ("Fill lernt Zaubersprüche! Was oft vorkommt, bekommt einen eigenen Spruch, den du immer wieder aufrufen kannst.", "Du kannst zaubern wie ein echter Programmierer!"),
}

TEXT_REPLACEMENTS = [("Sternfeld", "Zitronenfeld"), ("Sterne", "Zitronen"), ("Stern", "Zitrone")]
EXACT_REPLACEMENTS = {
    "Stelle die Schleife auf 4 und wiederhole den Rest.": "Packe Vorwärts in einen Wiederhole-Block und stelle die Zahl ein.",
    "Jede gerade Strecke ist eine Schleife.": "Jede gerade Strecke ist ein Wiederhole-Block.",
}


def rewrite_text(value: str) -> str:
    if value in EXACT_REPLACEMENTS:
        return EXACT_REPLACEMENTS[value]
    for old, new in TEXT_REPLACEMENTS:
        value = value.replace(old, new)
    return value


def rewrite_strings(node: Any, skip_keys: tuple[str, ...] = ("id", "section_id", "icon", "kind", "mode", "type", "facing", "dir", "answer")) -> Any:
    """Ersetzt „Stern(e)“ durch „Zitrone(n)“ in allen Anzeige-Texten."""
    if isinstance(node, dict):
        return {key: (value if key in skip_keys else rewrite_strings(value, skip_keys)) for key, value in node.items()}
    if isinstance(node, list):
        return [rewrite_strings(value, skip_keys) for value in node]
    if isinstance(node, str):
        return rewrite_text(node)
    return node


def set_key(target: dict[str, Any], key: str, value: Any) -> None:
    """Setzt einen Schlüssel; bestehende Schlüssel behalten ihre Position."""
    target[key] = value


# Bei Abschnitten mit mehr als 10 Aufgaben bleiben diese (0-basiert) als Ersatz übrig;
# sie werden nur in Führerschein-Prüfungen verwendet.
RESERVE_POSITIONS = (2, 8)
MAP_LEVELS = 10


def assign_map(section: dict[str, Any]) -> None:
    """Nummeriert die 10 festen Level eines Abschnitts (`map` 1–10, Dateireihenfolge)."""
    tasks = section.get("tasks", [])
    if not isinstance(tasks, list) or len(tasks) < MAP_LEVELS:
        return
    reserve = set(RESERVE_POSITIONS) if len(tasks) == MAP_LEVELS + len(RESERVE_POSITIONS) else set()
    if len(tasks) not in (MAP_LEVELS, MAP_LEVELS + len(RESERVE_POSITIONS)):
        return
    number = 0
    for index, task in enumerate(tasks):
        task.pop("map", None)
        if index in reserve:
            continue
        number += 1
        task["map"] = number


def decorate_section(section: dict[str, Any]) -> dict[str, Any]:
    """Ergänzt Geschichte, Abschlusssatz und Level-Nummern eines Abschnitts."""
    assign_map(section)
    entry = STORIES.get(str(section.get("id", "")))
    if entry is None:
        return section
    items = [(key, value) for key, value in section.items() if key not in ("story", "story_done")]
    section.clear()
    placed = False
    for key, value in items:
        if key == "tasks" and not placed:
            section["story"] = entry[0]
            section["story_done"] = entry[1]
            placed = True
        section[key] = value
    if not placed:
        section["story"] = entry[0]
        section["story_done"] = entry[1]
    return section


def decorate_special_task(task: dict[str, Any]) -> dict[str, Any]:
    """Spezialstein-Aufgaben mit eigener Lösung bekommen `par` = Befehlsanzahl."""
    solution = task.get("solution")
    if str(task.get("mode", "move")) == "move" and isinstance(solution, list) and solution and "kind" in solution[0]:
        set_key(task, "par", model.count_commands(model.normalize_program(solution)))
    return task


def canonical_json(data: Any) -> str:
    return json.dumps(data, ensure_ascii=False, indent=2) + "\n"
