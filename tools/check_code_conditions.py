#!/usr/bin/env python3
"""Prüft die Regeln für Bedingungs-Aufgaben (until_goal, if, mehrere Gärten).

- Python-Modell: Ausführung, Zählregel, Endlos-Schutz, `solve_all`.
- Validator: gültige Aufgabe besteht; jede Regelverletzung wird gemeldet
  (Negativtests), damit kaputte Inhalte nicht unbemerkt durchrutschen.

Aufruf:
    python3 tools/check_code_conditions.py
"""
from __future__ import annotations

import copy
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import code_model as cm  # noqa: E402
import validate_lessons as vl  # noqa: E402

F = {"kind": "forward"}
R = {"kind": "right"}
L = {"kind": "left"}

SECTION = {"id": "t", "level": 5, "mode": "loop", "loops": False, "until_goal": True, "conditions": ["path_ahead", "bush_ahead"]}
LOOP_IF = [{"kind": "until_goal", "body": [{"kind": "if", "cond": "path_ahead", "then": [F], "else": [R]}]}]  # nur für das Modell


def base_task() -> dict:
    """Eine echte, gültige Aufgabe aus dem Inhalt (Wenn-Dann, Level 1)."""
    import json
    data = json.loads((Path(__file__).resolve().parent.parent / "data" / "lessons" / "code_k4.json").read_text(encoding="utf-8"))
    section = next(entry for entry in data["sections"] if entry["id"] == "code_k4_s10")
    return copy.deepcopy(section["tasks"][0])


def check(label: str, task: dict, expect_error: str | None) -> list[str]:
    vl.errors.clear()
    vl.warnings.clear()
    vl.validate_code(task, SECTION, "test")
    problems: list[str] = []
    if expect_error is None:
        if vl.errors:
            problems.append(f"{label}: unerwartete Fehler {vl.errors}")
    elif not any(expect_error in message for message in vl.errors):
        problems.append(f"{label}: erwartet „{expect_error}“, bekam {vl.errors or 'keine Fehler'}")
    return problems


def winter_section(section_id: str) -> dict:
    import json
    grade = section_id[6]
    data = json.loads((Path(__file__).resolve().parent.parent / "data" / "lessons" / f"code_k{grade}.json").read_text(encoding="utf-8"))
    section = next(entry for entry in data["sections"] if entry["id"] == section_id)
    return copy.deepcopy(section)


def check_winter() -> list[str]:
    """Winter-Welt: Regeln im Modell und Validator-Negativtests."""
    problems: list[str] = []
    corridor = {"start": {"x": 0, "y": 2}, "goal": {"x": 4, "y": 2}, "facing": "east"}

    def run(extra: dict, program: list[dict]) -> dict:
        task = cm.task_from_json({**corridor, **extra})
        return cm.run_program(task, cm.normalize_program(program))

    four = [F, F, F, F]
    if run({}, four)["outcome"] != "Ziel":
        problems.append("Gang ohne Hindernisse führt nicht zum Ziel.")
    door = {"doors": [{"x": 2, "y": 2}], "keys": [{"x": 1, "y": 1}]}
    if run(door, four)["reason"] != "tuer":
        problems.append("Tür ohne Schlüssel blockiert nicht (Grund 'tuer').")
    # Schlüssel auf (1,1): vor, links (hoch), vor (Schlüssel), rechts, vor, vor – die Tür ist danach offen.
    after_key = run(door, [F, L, F, R, F, F])
    if after_key["crashed"]:
        problems.append(f"Tür bleibt nach dem Schlüssel zu ({after_key['reason']}).")
    bridge = {"water": [{"x": 2, "y": y} for y in (0, 1, 3, 4)], "bridges": [{"x": 2, "y": 2}], "switches": [{"x": 0, "y": 1}]}
    if run(bridge, four)["reason"] != "bruecke":
        problems.append("Brücke ohne Schalter blockiert nicht.")
    switched = run(bridge, [L, F, R, F, R, F, F, F])
    if switched["reason"] == "bruecke":
        problems.append("Brücke bleibt nach dem Schalter zu.")
    fox = {"fox_path": [{"x": 2, "y": 2}, {"x": 2, "y": 3}]}
    # Fuchs steht auf (2,2) → nach Schritt 1 auf (2,3), nach Schritt 2 wieder (2,2): Fill auf (2,2) → Zusammenstoß.
    if run(fox, four)["reason"] != "fuchs":
        problems.append("Zusammenstoß mit dem Eisfuchs wird nicht erkannt.")
    if run(fox, [F, {"kind": "wait"}, F, F, F])["outcome"] != "Ziel":
        problems.append("Mit Warten kommt Fill am Eisfuchs vorbei nicht ans Ziel.")
    if run(corridor, [{"kind": "wait"}])["reason"] != "kein_fuchs":
        problems.append("Warten ohne Fuchs wird nicht abgelehnt.")
    # Drehen bewegt den Fuchs nicht: nach zwei Drehungen noch immer auf dem Startfeld.
    turned = cm.task_from_json({**corridor, **fox})
    runtime = cm._Runtime(turned)
    runtime.execute(cm.normalize_program([L, R]), "main")
    if runtime.fox_index != 0:
        problems.append("Drehen bewegt den Eisfuchs.")
    # Tausch der Felder ist ein Zusammenstoß.
    swap = {"start": {"x": 1, "y": 2}, "fox_path": [{"x": 2, "y": 2}, {"x": 1, "y": 2}]}
    if cm.run_program(cm.task_from_json({**corridor, **swap}), cm.normalize_program([F]))["reason"] != "fuchs":
        problems.append("Feldertausch mit dem Fuchs wird nicht erkannt.")
    # Löser
    solution = cm.solve_winter(cm.task_from_json({**corridor, **door}), 12)
    if solution is None or not cm.run_program(cm.task_from_json({**corridor, **door}), solution)["success"]:
        problems.append("solve_winter findet keine Lösung mit Schlüssel und Tür.")

    # Validator
    section = winter_section("code_k3_s08")
    base_key = copy.deepcopy(section["tasks"][0])
    base_fox = copy.deepcopy(section["tasks"][4])

    def check_task(label: str, task: dict, expected: str | None, sec: dict | None = None) -> None:
        vl.errors.clear()
        vl.warnings.clear()
        vl.validate_code(task, sec or section, "test")
        if expected is None:
            if vl.errors:
                problems.append(f"{label}: unerwartete Fehler {vl.errors}")
        elif not any(expected in message for message in vl.errors):
            problems.append(f"{label}: erwartet „{expected}“, bekam {vl.errors or 'keine Fehler'}")

    check_task("Winter gültig (Schlüssel)", copy.deepcopy(base_key), None)
    check_task("Winter gültig (Fuchs)", copy.deepcopy(base_fox), None)
    t = copy.deepcopy(base_key); t["keys"] = []
    check_task("Tür ohne Schlüssel", t, "doors need at least one key")
    t = copy.deepcopy(base_key); t["par"] = t["par"] + 1
    check_task("falsches par", t, "par must equal")
    t = copy.deepcopy(base_key); t["max_commands"] = 2
    check_task("Limit zu klein", t, "limit is")
    t = copy.deepcopy(base_key); t["solution"] = [F, F]
    check_task("Lösung scheitert", t, "does not reach the goal")
    t = copy.deepcopy(base_key); t["solution"] = t["solution"] + [{"kind": "wait"}]
    check_task("Warten ohne Fuchs", t, "wait needs a fox_path")
    t = copy.deepcopy(base_fox); t["fox_path"][1]["x"] = (t["fox_path"][1]["x"] + 2) % 5
    check_task("Fuchs-Weg nicht benachbart", t, "not adjacent")
    t = copy.deepcopy(base_fox)
    no_wait = copy.deepcopy(section); no_wait.pop("wait", None)
    check_task("wait nicht freigeschaltet", t, "not enabled", no_wait)
    t = copy.deepcopy(base_key); t["mode"] = "debug"
    check_task("falscher Modus", t, "winter tasks must use")
    t = copy.deepcopy(base_key)
    wrong_world = copy.deepcopy(section); wrong_world["world"] = "garden"
    check_task("falsche Welt", t, "need world: winter", wrong_world)
    t = copy.deepcopy(base_key); t["walls"] = t["walls"] + [t["keys"][0]]
    check_task("Schlüssel in der Wand", t, "already used")
    return problems


def main() -> int:
    problems: list[str] = []

    # Modell: Regeln
    program = cm.normalize_program(LOOP_IF)
    if cm.count_commands(program) != 2 or cm.canonical(program) != "until[if:path_ahead[forward|right]]":
        problems.append("Zählregel/Textform des Wenn-Blocks stimmt nicht.")
    corridor = {"start": {"x": 0, "y": 0}, "goal": {"x": 4, "y": 0}, "facing": "east"}
    if not cm.run_program(cm.task_from_json(corridor), cm.normalize_program([{"kind": "until_goal", "body": [F]}]))["success"]:
        problems.append("until_goal [Vorwärts] erreicht das Ziel im Gang nicht.")
    circle = cm.run_program(cm.task_from_json(corridor), cm.normalize_program([{"kind": "until_goal", "body": [R]}]))
    if circle["reason"] != "im_kreis":
        problems.append(f"Endlos-Schutz meldet '{circle['reason']}' statt 'im_kreis'.")
    if cm.normalize_command({"kind": "if", "cond": "quatsch"}) is not None:
        problems.append("Ungültige Bedingung wird akzeptiert.")
    if len(cm.variant_jsons(base_task())) != 2:
        problems.append("variant_jsons liefert nicht zwei Gärten.")

    # Validator: gültig
    problems += check("gültige Aufgabe", base_task(), None)

    def broken(mutator, label: str, expected: str) -> None:
        task = copy.deepcopy(base_task())
        mutator(task)
        problems.extend(check(label, task, expected))

    broken(lambda t: t.update(solution=[F, F]), "Lösung ohne Bedingung", "neither until_goal nor if")
    broken(lambda t: t.update(solution=[{"kind": "until_goal", "body": [{"kind": "if", "cond": "path_ahead", "then": [R], "else": [F]}]}]), "Lösung scheitert in einem Garten", "does not reach the goal in garden")
    broken(lambda t: t.update(par=5), "falsches par", "par must equal")
    broken(lambda t: t.update(max_commands=1), "Limit zu klein", "limit is")
    broken(lambda t: t["solution"][0]["body"][0].update(cond="quatsch"), "unbekannte Bedingung", "is not allowed here")
    broken(lambda t: t["solution"][0]["body"][0].update(cond="water_ahead"), "nicht erlaubte Bedingung", "is not allowed here")
    broken(lambda t: t["solution"][0]["body"][0].update({"then": [F, F]}), "zwei Befehle im Zweig", "at most one command")
    broken(lambda t: t["solution"][0]["body"][0].update({"then": [], "else": []}), "leerer Wenn-Block", "needs a command in then or else")
    broken(lambda t: t.update(solution=[{"kind": "until_goal", "body": []}]), "leere Schleife", "needs a non-empty body")
    broken(lambda t: t.update(solution=[{"kind": "until_goal", "body": [{"kind": "until_goal", "body": [F]}]}]), "verschachtelte until_goal", "cannot be nested")
    broken(lambda t: t.update(starts=[t["starts"][0]]), "nur ein Garten", "2-4 gardens")
    broken(lambda t: t["starts"][1].update(x=9), "Garten außerhalb", "inside the 5x5 grid")
    broken(lambda t: t["starts"][1].update(facing="oben"), "falsche Blickrichtung", "invalid facing")
    broken(lambda t: t.update(start={"x": 1, "y": 0}), "Start passt nicht zum ersten Garten", "start must equal the first garden")
    broken(lambda t: t.update(water=[{"x": 1, "y": 4}]), "Spezialsteine", "cannot use water")
    broken(lambda t: t.update(mode="debug"), "falscher Modus", "condition tasks must use")
    # Bedingungen überflüssig: Gärten, in denen ein einfaches Programm reicht.
    def trivial(task: dict) -> None:
        task["starts"] = [{"x": 0, "y": 0, "facing": "east", "walls": []}, {"x": 0, "y": 0, "facing": "east", "walls": [{"x": 1, "y": 3}]}]
        task["walls"] = []
        task["goal"] = {"x": 4, "y": 0}
        task["solution"] = [{"kind": "until_goal", "body": [F]}]
        task["par"] = 1
        task["max_commands"] = 6
    broken(trivial, "Bedingungen überflüssig", "solvable without conditions")

    problems += check_winter()

    if problems:
        for message in problems:
            print("FEHLER:", message)
        return 1
    print("check_code_conditions.py: OK (Bedingungen, Winter-Regeln, Validator-Negativtests)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
