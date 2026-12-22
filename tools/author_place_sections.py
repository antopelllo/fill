#!/usr/bin/env python3
"""Append the authored "place_parts" sections to the Sachunterricht lessons.

This is a small authoring helper: it keeps the slot/piece data, the computed
answer string and the JSON file in sync. It is idempotent and only touches the
new section IDs (su_k0_s05, su_k1_s07 ...).

Run:
    python3 tools/author_place_sections.py
"""

from __future__ import annotations

import copy
import json
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
LESSONS = ROOT / "data" / "lessons"

ASSET = "res://assets/ui/place"


def piece(piece_id: str, label: str, image: str, value: str = "") -> dict[str, Any]:
    data: dict[str, Any] = {"id": piece_id, "label": label, "image": f"{ASSET}/{image}"}
    if value and value != piece_id:
        data["value"] = value
    return data


def slot(slot_id: str, label: str, rect: list[float], piece_id: str) -> dict[str, Any]:
    return {"id": slot_id, "label": label, "rect": rect, "piece": piece_id}


def place_task(
    task_id: str,
    prompt: str,
    spoken: str,
    board_image: str,
    pieces: list[dict[str, Any]],
    slots: list[dict[str, Any]],
    prefilled: list[str],
    explanation: str,
) -> dict[str, Any]:
    expected = "|".join(
        f"{slot_data['id']}:{slot_data['piece']}" for slot_data in sorted(slots, key=lambda item: item["id"])
    )
    return {
        "id": task_id,
        "type": "place_parts",
        "prompt": prompt,
        "spoken": spoken,
        "answer": expected,
        "board_image": f"{ASSET}/{board_image}",
        "board_aspect": 1.6,
        "show_ghosts": True,
        "pieces": copy.deepcopy(pieces),
        "slots": copy.deepcopy(slots),
        "prefilled": copy.deepcopy(prefilled),
        "explanation": explanation,
    }


# ---------------------------------------------------------------------------
# Boards
# ---------------------------------------------------------------------------

SNOWMAN_PIECES = [
    piece("kugel_unten", "Untere Kugel", "snowman/ball_bottom.png"),
    piece("kugel_mitte", "Mittlere Kugel", "snowman/ball_middle.png"),
    piece("kopf", "Kopf", "snowman/head.png"),
    piece("nase", "Nase", "snowman/nose.png"),
    piece("hut", "Hut", "snowman/hat.png"),
    piece("arme", "Arme", "snowman/arms.png"),
]
SNOWMAN_SLOTS = [
    slot("arme", "Arme", [0.28, 0.36, 0.44, 0.18], "arme"),
    slot("unten", "Untere Kugel", [0.36, 0.58, 0.25, 0.375], "kugel_unten"),
    slot("mitte", "Mittlere Kugel", [0.405, 0.40, 0.18125, 0.2875], "kugel_mitte"),
    slot("kopf", "Kopf", [0.44, 0.22, 0.13125, 0.21], "kopf"),
    slot("nase", "Nase", [0.499, 0.3137, 0.0164, 0.0628], "nase"),
    slot("hut", "Hut", [0.43, 0.14, 0.15, 0.13], "hut"),
]

BODY_PIECES = [
    piece("kopf", "Kopf", "body/head.png"),
    piece("koerper", "Körper", "body/torso.png"),
    piece("arm_links", "Arm", "body/arm_left.png", "arm"),
    piece("arm_rechts", "Arm", "body/arm_right.png", "arm"),
    piece("bein_links", "Bein", "body/leg_left.png", "bein"),
    piece("bein_rechts", "Bein", "body/leg_right.png", "bein"),
]
BODY_SLOTS = [
    slot("bein_links", "Bein", [0.44375, 0.60, 0.05625, 0.30], "bein"),
    slot("bein_rechts", "Bein", [0.50, 0.60, 0.05625, 0.30], "bein"),
    slot("arm_links", "Arm", [0.3625, 0.35, 0.075, 0.25], "arm"),
    slot("arm_rechts", "Arm", [0.5625, 0.35, 0.075, 0.25], "arm"),
    slot("koerper", "Körper", [0.43125, 0.33, 0.1375, 0.275], "koerper"),
    slot("kopf", "Kopf", [0.434375, 0.12, 0.13125, 0.21], "kopf"),
]

ORGAN_PIECES = [
    piece("gehirn", "Gehirn", "organs/brain.png"),
    piece("lunge", "Lunge", "organs/lungs.png"),
    piece("herz", "Herz", "organs/heart.png"),
    piece("magen", "Magen", "organs/stomach.png"),
    piece("darm", "Darm", "organs/intestines.png"),
]
ORGAN_SLOTS = [
    slot("lunge", "Lunge", [0.453125, 0.285, 0.09375, 0.1925], "lunge"),
    slot("darm", "Darm", [0.45546875, 0.70375, 0.0890625, 0.1225], "darm"),
    slot("magen", "Magen", [0.49375, 0.61375, 0.08125, 0.07875], "magen"),
    slot("herz", "Herz", [0.4765625, 0.48875, 0.05625, 0.11375], "herz"),
    slot("gehirn", "Gehirn", [0.459375, 0.1125, 0.08125, 0.125], "gehirn"),
]

CAR_PIECES = [
    piece("karosserie", "Karosserie", "car/body.png"),
    piece("rad_hinten", "Hinterrad", "car/wheel.png"),
    piece("rad_vorne", "Vorderrad", "car/wheel.png"),
    piece("motor", "Motor", "car/motor.png"),
    piece("scheinwerfer", "Scheinwerfer", "car/headlight.png"),
]
CAR_SLOTS = [
    slot("karosserie", "Karosserie", [0.21875, 0.275, 0.5625, 0.40], "karosserie"),
    slot("rad_hinten", "Hinterrad", [0.2734375, 0.6125, 0.140625, 0.225], "rad_hinten"),
    slot("rad_vorne", "Vorderrad", [0.578125, 0.6125, 0.140625, 0.225], "rad_vorne"),
    slot("motor", "Motor", [0.625, 0.45, 0.11, 0.145], "motor"),
    slot("scheinwerfer", "Scheinwerfer", [0.734375, 0.55, 0.046875, 0.06], "scheinwerfer"),
]

COMPUTER_PIECES = [
    piece("mainboard", "Mainboard", "computer/mainboard.png"),
    piece("cpu", "Prozessor (CPU)", "computer/cpu.png"),
    piece("ram", "RAM", "computer/ram.png"),
    piece("gpu", "Grafikkarte", "computer/gpu.png"),
    piece("festplatte", "Festplatte", "computer/storage.png"),
    piece("netzteil", "Netzteil", "computer/power_supply.png"),
]
COMPUTER_SLOTS = [
    slot("mainboard", "Mainboard", [0.28125, 0.25, 0.3125, 0.575], "mainboard"),
    slot("cpu", "Prozessor (CPU)", [0.371875, 0.35, 0.075, 0.12], "cpu"),
    slot("ram", "Arbeitsspeicher", [0.478125, 0.325, 0.0375, 0.25], "ram"),
    slot("gpu", "Grafikkarte", [0.328125, 0.575, 0.21875, 0.10], "gpu"),
    slot("festplatte", "Festplatte", [0.59375, 0.30, 0.15625, 0.15], "festplatte"),
    slot("netzteil", "Netzteil", [0.59375, 0.625, 0.15625, 0.175], "netzteil"),
]


def choice(task_id: str, prompt: str, spoken: str, answer: str, options: list[str]) -> dict[str, Any]:
    return {
        "id": task_id,
        "type": "choice",
        "prompt": prompt,
        "spoken": spoken,
        "answer": answer,
        "choices": options,
    }


def order(task_id: str, prompt: str, spoken: str, tiles: list[str], joiner: str = " → ") -> dict[str, Any]:
    return {
        "id": task_id,
        "type": "order",
        "prompt": prompt,
        "spoken": spoken,
        "answer": joiner.join(tiles),
        "tiles": tiles,
        "joiner": joiner,
    }


def numpad(task_id: str, prompt: str, spoken: str, answer: str) -> dict[str, Any]:
    return {
        "id": task_id,
        "type": "numpad",
        "prompt": prompt,
        "spoken": spoken,
        "answer": answer,
    }


def learn_quiz(
    task_id: str,
    prompt: str,
    spoken: str,
    answer: str,
    options: list[str],
    info: str,
) -> dict[str, Any]:
    return {
        "id": task_id,
        "type": "learn_quiz",
        "prompt": prompt,
        "spoken": spoken,
        "answer": answer,
        "choices": options,
        "info_title": "Forscherwissen",
        "info": info,
    }


# ---------------------------------------------------------------------------
# Sections
# ---------------------------------------------------------------------------

SNOWMAN_EXPLANATION = (
    "Der Schneemann wird von unten nach oben gebaut: Die große Kugel liegt unten, "
    "die mittlere Kugel kommt darauf, und der Kopf sitzt oben. Die Arme stecken seitlich "
    "in der mittleren Kugel. Die Nase und der Hut kommen an den Kopf."
)

BODY_EXPLANATION = (
    "Der Kopf sitzt oben auf dem Körper. Die Arme sitzen an den beiden Seiten des "
    "Körpers, die Beine unten. So kann sich dein Körper bewegen."
)

ORGAN_EXPLANATION = (
    "Das Gehirn sitzt im Kopf und steuert den Körper. Die Lunge liegt in der Brust und "
    "holt Luft. Das Herz pumpt Blut durch den Körper. Magen und Darm verdauen das Essen."
)

CAR_EXPLANATION = (
    "Der Motor sitzt vorne und treibt die Räder an. Die Räder rollen auf der Straße. "
    "Die Scheinwerfer leuchten nach vorne. Die Karosserie schützt alle Teile."
)

COMPUTER_EXPLANATION = (
    "Die CPU ist das Gehirn des Computers: Sie rechnet die Befehle. Der Arbeitsspeicher "
    "merkt sich, was gerade gebraucht wird. Die Grafikkarte erzeugt die Bilder. Die "
    "Festplatte speichert alles. Das Netzteil gibt Strom."
)


def snowman_section() -> dict[str, Any]:
    tasks: list[dict[str, Any]] = [
        place_task(
            "su_k0_s05_t01",
            "Baue den Schneemann fertig.",
            "Ziehe die Teile an die richtige Stelle. Baue den Schneemann.",
            "snowman/board_snowman.png",
            SNOWMAN_PIECES,
            SNOWMAN_SLOTS,
            [],
            SNOWMAN_EXPLANATION,
        ),
        place_task(
            "su_k0_s05_t02",
            "Zwei Kugeln stehen schon. Setze den Rest ein.",
            "Die untere und die mittlere Kugel sind schon da. Setze Kopf, Nase, Arme und Hut ein.",
            "snowman/board_snowman.png",
            SNOWMAN_PIECES,
            SNOWMAN_SLOTS,
            ["unten", "mitte"],
            SNOWMAN_EXPLANATION,
        ),
        place_task(
            "su_k0_s05_t03",
            "Kopf und Hut sind schon da. Baue den Bauch.",
            "Kopf, Nase und Hut sind schon da. Setze die beiden Kugeln und die Arme ein.",
            "snowman/board_snowman.png",
            SNOWMAN_PIECES,
            SNOWMAN_SLOTS,
            ["kopf", "nase", "hut"],
            SNOWMAN_EXPLANATION,
        ),
        place_task(
            "su_k0_s05_t04",
            "Arme und Kugeln sind schon da. Setze Kopf, Nase und Hut ein.",
            "Arme und Kugeln sind schon da. Setze Kopf, Nase und Hut ein.",
            "snowman/board_snowman.png",
            SNOWMAN_PIECES,
            SNOWMAN_SLOTS,
            ["arme", "unten", "mitte"],
            SNOWMAN_EXPLANATION,
        ),
        choice("su_k0_s05_t05", "Was ziehst du im Winter an?", "Was ziehst du im Winter an?", "Mütze", ["Badehose", "Mütze", "Sonnenhut"]),
        choice("su_k0_s05_t06", "Woraus ist ein Schneemann?", "Woraus ist ein Schneemann?", "Schnee", ["Sand", "Blätter", "Schnee"]),
        order("su_k0_s05_t07", "Wie baust du einen Schneemann?", "Rolle zuerst den Schnee. Staple dann die Kugeln. Setze zum Schluss das Gesicht ein.", ["Rollen", "Stapeln", "Gesicht"]),
        choice("su_k0_s05_t08", "Was setzt du auf den Kopf?", "Was setzt du auf den Kopf?", "Mütze", ["Hose", "Mütze", "Schuh"]),
        choice("su_k0_s05_t09", "Was passiert mit Schnee in der warmen Sonne?", "Was passiert mit Schnee in der warmen Sonne?", "Er schmilzt.", ["Er wird Stein.", "Er fliegt weg.", "Er schmilzt."]),
        learn_quiz(
            "su_k0_s05_t10",
            "Was stimmt über Schnee?",
            "Was stimmt über Schnee?",
            "Schnee besteht aus kleinen Eiskristallen.",
            ["Schnee ist immer warm.", "Schnee ist flüssiges Wasser.", "Schnee besteht aus kleinen Eiskristallen."],
            "Schnee besteht aus vielen kleinen Eiskristallen. In der Sonne schmilzt er zu Wasser.",
        ),
    ]
    return {"id": "su_k0_s05", "title": "Schneemann bauen", "type": "mixed", "tasks": tasks}


def body_section() -> dict[str, Any]:
    tasks: list[dict[str, Any]] = [
        place_task(
            "su_k1_s07_t01",
            "Setze die Körperteile richtig zusammen.",
            "Ziehe Kopf, Arme und Beine an die richtige Stelle.",
            "body/board_body.png",
            BODY_PIECES,
            BODY_SLOTS,
            [],
            BODY_EXPLANATION,
        ),
        place_task(
            "su_k1_s07_t02",
            "Körper und Beine stehen. Setze Kopf und Arme ein.",
            "Körper und Beine sind schon da. Setze den Kopf und die beiden Arme ein.",
            "body/board_body.png",
            BODY_PIECES,
            BODY_SLOTS,
            ["koerper", "bein_links", "bein_rechts"],
            BODY_EXPLANATION,
        ),
        place_task(
            "su_k1_s07_t03",
            "Kopf und Körper stehen. Setze Arme und Beine ein.",
            "Kopf und Körper sind schon da. Setze die Arme und die Beine ein.",
            "body/board_body.png",
            BODY_PIECES,
            BODY_SLOTS,
            ["kopf", "koerper"],
            BODY_EXPLANATION,
        ),
        place_task(
            "su_k1_s07_t04",
            "Arme und Beine sind schon da. Setze Kopf und Körper ein.",
            "Arme und Beine sind schon da. Setze den Kopf und den Körper ein.",
            "body/board_body.png",
            BODY_PIECES,
            BODY_SLOTS,
            ["arm_links", "arm_rechts", "bein_links", "bein_rechts"],
            BODY_EXPLANATION,
        ),
        choice("su_k1_s07_t05", "Womit siehst du?", "Womit siehst du?", "Auge", ["Ohr", "Auge", "Nase"]),
        choice("su_k1_s07_t06", "Womit hörst du?", "Womit hörst du?", "Ohr", ["Auge", "Mund", "Ohr"]),
        choice("su_k1_s07_t07", "Womit riechst du?", "Womit riechst du?", "Nase", ["Hand", "Nase", "Fuß"]),
        choice("su_k1_s07_t08", "Womit schmeckst du?", "Womit schmeckst du?", "Mund", ["Ohr", "Mund", "Auge"]),
        order("su_k1_s07_t09", "Ordne von oben nach unten.", "Ordne von oben nach unten.", ["Kopf", "Bauch", "Beine"]),
        numpad("su_k1_s07_t10", "Wie viele Beine hat ein Kind?", "Wie viele Beine hat ein Kind?", "2"),
    ]
    return {"id": "su_k1_s07", "title": "Körperteile an die richtige Stelle", "type": "mixed", "tasks": tasks}


def organ_section() -> dict[str, Any]:
    tasks: list[dict[str, Any]] = [
        place_task(
            "su_k2_s07_t01",
            "Wo sitzen die Organe? Setze sie ein.",
            "Ziehe die Organe an die richtige Stelle im Körper.",
            "organs/board_organs.png",
            ORGAN_PIECES,
            ORGAN_SLOTS,
            [],
            ORGAN_EXPLANATION,
        ),
        place_task(
            "su_k2_s07_t02",
            "Lunge und Darm sind schon da. Setze den Rest ein.",
            "Lunge und Darm sind schon da. Setze Gehirn, Herz und Magen ein.",
            "organs/board_organs.png",
            ORGAN_PIECES,
            ORGAN_SLOTS,
            ["lunge", "darm"],
            ORGAN_EXPLANATION,
        ),
        place_task(
            "su_k2_s07_t03",
            "Gehirn und Herz sind schon da. Setze den Rest ein.",
            "Gehirn und Herz sind schon da. Setze Lunge, Magen und Darm ein.",
            "organs/board_organs.png",
            ORGAN_PIECES,
            ORGAN_SLOTS,
            ["gehirn", "herz"],
            ORGAN_EXPLANATION,
        ),
        place_task(
            "su_k2_s07_t04",
            "Herz und Magen sind schon da. Setze den Rest ein.",
            "Herz und Magen sind schon da. Setze Gehirn, Lunge und Darm ein.",
            "organs/board_organs.png",
            ORGAN_PIECES,
            ORGAN_SLOTS,
            ["herz", "magen"],
            ORGAN_EXPLANATION,
        ),
        choice("su_k2_s07_t05", "Welches Organ pumpt das Blut?", "Welches Organ pumpt das Blut?", "Herz", ["Magen", "Herz", "Lunge"]),
        choice("su_k2_s07_t06", "Womit atmest du?", "Womit atmest du?", "Lunge", ["Darm", "Gehirn", "Lunge"]),
        choice("su_k2_s07_t07", "Was steuert deinen Körper?", "Was steuert deinen Körper?", "Gehirn", ["Magen", "Gehirn", "Herz"]),
        choice("su_k2_s07_t08", "Wo landet das Essen zuerst?", "Wo landet das Essen zuerst?", "Magen", ["Lunge", "Gehirn", "Magen"]),
        choice("su_k2_s07_t09", "Was nimmt die Nährstoffe aus dem Essen auf?", "Was nimmt die Nährstoffe aus dem Essen auf?", "Darm", ["Herz", "Darm", "Lunge"]),
        learn_quiz(
            "su_k2_s07_t10",
            "Warum ist das Herz wichtig?",
            "Warum ist das Herz wichtig?",
            "Es pumpt Blut durch den Körper.",
            ["Es holt Luft.", "Es verdaut Essen.", "Es pumpt Blut durch den Körper."],
            "Das Herz pumpt Blut durch den ganzen Körper. Das Blut bringt Sauerstoff und Nährstoffe zu den Organen.",
        ),
    ]
    return {"id": "su_k2_s07", "title": "Organe an die richtige Stelle", "type": "mixed", "tasks": tasks}


def car_section() -> dict[str, Any]:
    tasks: list[dict[str, Any]] = [
        place_task(
            "su_k3_s07_t01",
            "Baue das Auto zusammen.",
            "Ziehe die Teile an die richtige Stelle am Auto.",
            "car/board_car.png",
            CAR_PIECES,
            CAR_SLOTS,
            [],
            CAR_EXPLANATION,
        ),
        place_task(
            "su_k3_s07_t02",
            "Die Karosserie steht. Setze Räder, Motor und Licht ein.",
            "Die Karosserie ist schon da. Setze die beiden Räder, den Motor und den Scheinwerfer ein.",
            "car/board_car.png",
            CAR_PIECES,
            CAR_SLOTS,
            ["karosserie"],
            CAR_EXPLANATION,
        ),
        place_task(
            "su_k3_s07_t03",
            "Die Räder sind schon da. Setze den Rest ein.",
            "Die Räder sind schon da. Setze Karosserie, Motor und Scheinwerfer ein.",
            "car/board_car.png",
            CAR_PIECES,
            CAR_SLOTS,
            ["rad_hinten", "rad_vorne"],
            CAR_EXPLANATION,
        ),
        place_task(
            "su_k3_s07_t04",
            "Motor und Licht sind schon da. Setze den Rest ein.",
            "Motor und Scheinwerfer sind schon da. Setze die Karosserie und die beiden Räder ein.",
            "car/board_car.png",
            CAR_PIECES,
            CAR_SLOTS,
            ["motor", "scheinwerfer"],
            CAR_EXPLANATION,
        ),
        choice("su_k3_s07_t05", "Was macht der Motor?", "Was macht der Motor?", "Er treibt die Räder an.", ["Er lenkt das Auto.", "Er leuchtet nachts.", "Er treibt die Räder an."]),
        choice("su_k3_s07_t06", "Womit lenkt man ein Auto?", "Womit lenkt man ein Auto?", "Lenkrad", ["Scheinwerfer", "Kofferraum", "Lenkrad"]),
        choice("su_k3_s07_t07", "Was leuchtet nachts vor dem Auto?", "Was leuchtet nachts vor dem Auto?", "Scheinwerfer", ["Räder", "Motor", "Scheinwerfer"]),
        numpad("su_k3_s07_t08", "Wie viele Räder hat ein Auto?", "Wie viele Räder hat ein Auto?", "4"),
        order("su_k3_s07_t09", "Wie fährst du sicher los?", "Steige ein. Schnalle dich an. Dann geht es los.", ["Einsteigen", "Anschnallen", "Los"]),
        choice("su_k3_s07_t10", "Was braucht ein Auto zum Fahren?", "Was braucht ein Auto zum Fahren?", "Kraftstoff oder Strom", ["Nur Wasser", "Kraftstoff oder Strom", "Nur Luft"]),
    ]
    return {"id": "su_k3_s07", "title": "Auto-Teile an die richtige Stelle", "type": "mixed", "tasks": tasks}


def computer_section() -> dict[str, Any]:
    tasks: list[dict[str, Any]] = [
        place_task(
            "su_k4_s07_t01",
            "Baue den Computer zusammen.",
            "Ziehe die Teile an die richtige Stelle im Computer.",
            "computer/board_computer.png",
            COMPUTER_PIECES,
            COMPUTER_SLOTS,
            [],
            COMPUTER_EXPLANATION,
        ),
        place_task(
            "su_k4_s07_t02",
            "Das Mainboard ist schon da. Setze die Teile ein.",
            "Das Mainboard ist schon da. Setze CPU, Arbeitsspeicher, Grafikkarte, Festplatte und Netzteil ein.",
            "computer/board_computer.png",
            COMPUTER_PIECES,
            COMPUTER_SLOTS,
            ["mainboard"],
            COMPUTER_EXPLANATION,
        ),
        place_task(
            "su_k4_s07_t03",
            "Mainboard, CPU und Arbeitsspeicher sind da. Setze den Rest ein.",
            "Mainboard, CPU und Arbeitsspeicher sind schon da. Setze Grafikkarte, Festplatte und Netzteil ein.",
            "computer/board_computer.png",
            COMPUTER_PIECES,
            COMPUTER_SLOTS,
            ["mainboard", "cpu", "ram"],
            COMPUTER_EXPLANATION,
        ),
        place_task(
            "su_k4_s07_t04",
            "Mainboard und Grafikkarte sind da. Setze den Rest ein.",
            "Mainboard und Grafikkarte sind schon da. Setze CPU, Arbeitsspeicher, Festplatte und Netzteil ein.",
            "computer/board_computer.png",
            COMPUTER_PIECES,
            COMPUTER_SLOTS,
            ["mainboard", "gpu"],
            COMPUTER_EXPLANATION,
        ),
        choice("su_k4_s07_t05", "Was ist die CPU?", "Was ist die CPU?", "Das Gehirn des Computers.", ["Der Bildschirm.", "Das Gehirn des Computers.", "Die Maus."]),
        choice("su_k4_s07_t06", "Wo werden Programme und Bilder dauerhaft gespeichert?", "Wo werden Programme und Bilder dauerhaft gespeichert?", "Auf der Festplatte.", ["Im Netzteil.", "In der Tastatur.", "Auf der Festplatte."]),
        choice("su_k4_s07_t07", "Was macht die Grafikkarte?", "Was macht die Grafikkarte?", "Sie erzeugt Bilder für den Bildschirm.", ["Sie speichert Texte.", "Sie erzeugt Bilder für den Bildschirm.", "Sie gibt Strom."]),
        choice("su_k4_s07_t08", "Was gibt dem Computer Strom?", "Was gibt dem Computer Strom?", "Das Netzteil.", ["Die Grafikkarte.", "Das Netzteil.", "Der Arbeitsspeicher."]),
        order("su_k4_s07_t09", "Wie führt ein Computer ein Programm aus?", "Ein Befehl steht im Programm. Die CPU rechnet ihn aus. Dann erscheint das Ergebnis.", ["Befehl", "Rechnen", "Ergebnis"]),
        learn_quiz(
            "su_k4_s07_t10",
            "Warum braucht ein Computer ein Programm?",
            "Warum braucht ein Computer ein Programm?",
            "Das Programm sagt ihm, was es tun soll.",
            ["Damit er schneller kalt wird.", "Das Programm sagt ihm, was es tun soll.", "Damit der Bildschirm größer wird."],
            "Ein Programm ist eine Reihe von Befehlen. Die CPU führt die Befehle Schritt für Schritt aus.",
        ),
    ]
    return {"id": "su_k4_s07", "title": "Computer-Teile & Programmieren", "type": "mixed", "tasks": tasks}


SECTIONS = {
    "sachunterricht_k0.json": snowman_section(),
    "sachunterricht_k1.json": body_section(),
    "sachunterricht_k2.json": organ_section(),
    "sachunterricht_k3.json": car_section(),
    "sachunterricht_k4.json": computer_section(),
}


def main() -> int:
    for filename, section in SECTIONS.items():
        path = LESSONS / filename
        data = json.loads(path.read_text(encoding="utf-8"))
        sections = data.setdefault("sections", [])
        replaced = False
        for index, existing in enumerate(sections):
            if isinstance(existing, dict) and existing.get("id") == section["id"]:
                sections[index] = section
                replaced = True
                break
        if not replaced:
            sections.append(section)
        path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"{filename}: {section['id']} ({len(section['tasks'])} tasks)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
