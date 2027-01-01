#!/usr/bin/env python3
"""Validate all Fill lesson JSON files without external dependencies.

Checks structure, IDs, paths, typing rules and the exact CodeRunner execution
semantics (including collectibles, debug programs and loop command limits).
"""

from __future__ import annotations

import json
import re
import sys
from collections import Counter, defaultdict, deque
from itertools import permutations
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import code_model as cm
from generate_code_specials import simulate_tap as special_tap_solution
LESSONS_DIR = ROOT / "data" / "lessons"
PICTURE_INDEX = ROOT / "data" / "picture_index.json"
SOUND_MANIFEST = ROOT / "data" / "animal_sounds.json"


def load_sound_files() -> dict[str, Path]:
    """ID -> Audiodatei aus dem gemeinsamen Tierstimmen-/Geräusche-Manifest."""
    result: dict[str, Path] = {}
    try:
        manifest = json.loads(SOUND_MANIFEST.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return result
    for entry in manifest.get("sounds", []):
        if not isinstance(entry, dict):
            continue
        sound_id = str(entry.get("id", "")).strip()
        if not sound_id:
            continue
        rel = str(entry.get("file", "")).removeprefix("res://")
        result[sound_id] = ROOT / rel
    return result


SOUND_FILES = load_sound_files()

FILE_META = {
    "deutsch": {"subject": "fill_deutsch", "prefix": "de_", "language": "de"},
    "english": {"subject": "fill_english", "prefix": "en_", "language": "en"},
    "code": {"subject": "fill_code", "prefix": "code_", "language": "de"},
    "math": {"subject": "fill_math", "prefix": "m_", "language": "de"},
    "mathe": {"subject": "fill_math", "prefix": "m_", "language": "de"},
    "sachunterricht": {"subject": "fill_sachunterricht", "prefix": "su_", "language": "de"},
    "medien": {"subject": "fill_medienkompetenz", "prefix": "me_", "language": "de"},
}
KNOWN_TASK_TYPES = {
    "dictation",
    "choice",
    "color_choice",
    "drag",
    "audio",
    "order",
    "visual_choice",
    "visual_numpad",
    "numpad",
    "code",
    "keyboard",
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
    "wimmel",
}
KNOWN_SECTION_TYPES = KNOWN_TASK_TYPES | {"mixed"}
DICTATION_ALLOWED = set("abcdefghijklmnopqrstuvwxyzäöüß .,?-")
GRID_SIZE = 5
DIRECTIONS = [(1, 0), (0, 1), (-1, 0), (0, -1)]
FACINGS = {"east": 0, "south": 1, "west": 2, "north": 3}
CODE_MODES = {"move", "collect", "debug", "loop", "parsons", "predict", "trace_path", "tap_path", "modify"}
COLOR_RE = re.compile(r"^#[0-9a-fA-F]{6}$")
NUMERIC_RE = re.compile(r"^[0-9]{1,6}$")

errors: list[str] = []
warnings: list[str] = []
id_locations: dict[str, str] = {}
duplicate_keys: dict[tuple[str, str], str] = {}
choice_position_warnings: list[str] = []
stats = {"files": 0, "sections": 0, "tasks": 0, "code": 0, "choice": 0, "dictation": 0, "order": 0, "numpad": 0, "size_tap": 0, "duplicate_signatures": 0}
type_counts: Counter[str] = Counter()
type_by_subject: defaultdict[str, Counter[str]] = defaultdict(Counter)
type_by_grade: defaultdict[int, Counter[str]] = defaultdict(Counter)
section_diversity: list[tuple[str, str, int, Counter[str]]] = []


def fail(location: str, message: str) -> None:
    errors.append(f"{location}: {message}")


def warn(location: str, message: str) -> None:
    warnings.append(f"{location}: {message}")


def display_path(path: Path) -> str:
    try:
        return str(path.relative_to(ROOT))
    except ValueError:
        return str(path)


def resolve_res_path(value: Any, location: str, label: str) -> bool:
    if not isinstance(value, str) or not value.strip():
        fail(location, f"{label} must be a non-empty res:// path")
        return False
    if not value.startswith("res://"):
        fail(location, f"{label} must start with res://: {value}")
        return False
    target = ROOT / value[6:]
    if not target.is_file():
        fail(location, f"{label} file does not exist: {value}")
        return False
    return True


def as_int(value: Any) -> int | None:
    if isinstance(value, bool) or not isinstance(value, int):
        return None
    return value


def task_location(filename: str, section_id: str, task_id: str, index: int) -> str:
    if task_id:
        return f"{filename}:{section_id}:{task_id}"
    return f"{filename}:{section_id}:#{index + 1}"


def register_id(identifier: str, location: str, kind: str) -> None:
    if not identifier:
        return
    if identifier in id_locations:
        fail(location, f"duplicate {kind} id '{identifier}' (also {id_locations[identifier]})")
        return
    id_locations[identifier] = location


PICTURE_GENDERS: dict[str, str] = {}
WEAK_NOUNS: dict[str, str] = {}


def load_picture_grammar() -> None:
    if not PICTURE_INDEX.is_file():
        return
    try:
        data = json.loads(PICTURE_INDEX.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return

    def walk(value: Any) -> None:
        if isinstance(value, dict):
            name = value.get("de")
            article = value.get("article")
            plural = value.get("plural")
            if isinstance(name, str) and article in ("der", "die", "das"):
                PICTURE_GENDERS[name] = article
                if article == "der" and isinstance(plural, str) and plural in (name + "n", name + "en"):
                    WEAK_NOUNS[name] = plural
            for child in value.values():
                walk(child)
        elif isinstance(value, list):
            for child in value:
                walk(child)

    walk(data)


load_picture_grammar()
ARTICLE_NOUN_RE = re.compile(
    r"\b(der|die|das|den|dem|des|ein|eine|einen|einem|einer|eines)\s+([A-ZÄÖÜ][A-Za-zÄÖÜäöüß-]*)"
)


GENERIC_PROMPTS = {
    "ziehe das richtige wort in das feld.",
    "ziehe die richtige antwort in das feld.",
    "drag the correct answer.",
    "drag the correct picture.",
    "choose the correct answer.",
    "wähle die richtige antwort.",
}
GENERIC_TEACH_PROMPTS = {"welches wort passt?", "was passt?", "welches bild passt?"}
LISTENING_PROMPT_RE = re.compile(
    r"(welches wort hörst du|welches geräusch hörst du|hör zu|höre zu|\blisten\b|\bhear\b|\bsound\b)"
)
SPOKEN_INSTRUCTION_RE = re.compile(
    r"^(hör|hoer|listen|choose|drag|wähle|waehle|tippe|drücke|druecke|which|welche)"
)


def validate_question_quality(
    task: dict[str, Any], location: str, task_type: str
) -> None:
    """Catch tasks that do not tell the child what to do (or what to hear)."""
    prompt = str(task.get("prompt", "")).strip()
    prompt_lower = prompt.lower()
    spoken = str(task.get("spoken", "")).strip()
    choices_value = task.get("choices", [])
    choices = choices_value if isinstance(choices_value, list) else []
    has_audio = bool(task.get("animal") or task.get("audio_path") or task.get("audio"))
    has_context = any(
        str(task.get(key, "")).strip()
        for key in ("passage", "context", "info", "explanation", "command")
    )

    if prompt_lower in GENERIC_PROMPTS:
        fail(location, f"prompt is only a generic instruction, no question: {prompt!r}")
    if prompt_lower in GENERIC_TEACH_PROMPTS and not has_context:
        fail(location, f"prompt has no question and no context: {prompt!r}")

    if "ziehe" in prompt_lower and task_type not in {
        "drag", "place_parts", "drag_count", "puzzle", "code"
    }:
        fail(location, f"prompt says 'Ziehe', but task type is {task_type!r}")
    if prompt_lower.startswith("schreibe") and task_type not in {
        "keyboard", "dictation", "code", "trace", "numpad"
    }:
        fail(location, f"prompt says 'Schreibe', but task type is {task_type!r}")
    if (
        task_type == "keyboard"
        and choices
        and re.match(r"^(drücke|druecke|tippe|wähle|waehle)\b", prompt_lower)
    ):
        fail(location, "keyboard task shows choices and asks to tap; use choice or drag")

    answers: list[str] = []
    answer = str(task.get("answer", "")).strip()
    if answer:
        answers.append(answer)
    extra = task.get("answers", [])
    if isinstance(extra, list):
        answers.extend(str(item).strip() for item in extra)
    spoken_is_answer = any(
        part.strip().lower() == spoken.lower()
        for candidate in answers
        for part in candidate.split("|")
    )

    listening = bool(LISTENING_PROMPT_RE.search(prompt_lower))
    instruction_spoken = bool(SPOKEN_INSTRUCTION_RE.match(spoken.lower()))
    if listening and task_type in {"choice", "drag", "visual_choice", "color_choice"}:
        if not spoken and not has_audio:
            fail(location, "listening task has no spoken/audio target")
        elif spoken and not has_audio:
            if spoken.lower() == prompt_lower or (instruction_spoken and not spoken_is_answer):
                fail(location, "listening task speaks its instruction, not the target")
            elif answers and not spoken_is_answer:
                warn(location, "spoken target is not one of the answers")

    if task_type == "audio" and not has_audio:
        if not spoken:
            fail(location, "audio task has no audio, animal or spoken target")
        elif spoken.lower() == prompt_lower or instruction_spoken:
            fail(location, "audio task speaks its instruction, not the target")


COPY_CHECK_TYPES = {"choice", "drag", "teach_fill", "audio", "visual_choice", "color_choice"}


def validate_section_copies(section_location: str, tasks: list[Any]) -> None:
    """Two selection tasks in one section must not ask the same thing with the same options."""
    seen: dict[tuple[str, str, str, str], str] = {}
    for task in tasks:
        if not isinstance(task, dict) or str(task.get("type", "")) not in COPY_CHECK_TYPES:
            continue
        choices = task.get("choices")
        if not isinstance(choices, list):
            continue
        values = sorted(choice_value(option) for option in choices)
        prompt = re.sub(r"\s*\(\d+\)\s*$", "", str(task.get("prompt", ""))).strip().lower()
        key = (
            prompt + "|" + str(task.get("prompt_image", "")) + "|" + str(task.get("passage", "")),
            str(task.get("spoken", "")).strip().lower() if task.get("type") == "audio" else "",
            str(task.get("answer", "")),
            json.dumps(values, ensure_ascii=False),
        )
        task_id = str(task.get("id", "?"))
        if key in seen:
            fail(f"{section_location}:{task_id}", f"same question, answer and options as {seen[key]}")
        else:
            seen[key] = task_id


def validate_authored_task_rules(task: dict[str, Any], location: str, task_type: str) -> None:
    """Stricter checks for authored lessons (found in the 1.5 content audit)."""
    prompt = str(task.get("prompt", "")).strip()
    prompt_lower = prompt.lower()
    has_context = any(str(task.get(key, "")).strip() for key in ("passage", "context"))
    if re.search(r"\(\d+\)\s*$", prompt):
        fail(location, f"prompt ends with a visible counter like '(2)': {prompt!r}")
    if task_type == "keyboard" and task.get("tokens"):
        fail(location, "keyboard does not show tokens; use spot_error for find-the-error tasks")
    if re.match(r"(welches wort ist falsch|which word is wrong)", prompt_lower) and task_type != "spot_error" and not has_context:
        fail(location, "'Welches Wort ist falsch?' needs the sentence (use spot_error with tokens)")
    if task_type == "order":
        tiles = task.get("tiles")
        if isinstance(tiles, list) and task.get("joiner") == " " and any(
            isinstance(tile, str) and re.fullmatch(r"[,.:;!?„“»«\"'–-]+", tile) for tile in tiles
        ):
            fail(location, "order tile is only punctuation; attach it to a word (e.g. 'sagt:')")
    if task_type == "spot_error":
        tokens = task.get("tokens")
        index = as_int(task.get("wrong_index"))
        answer = task.get("answer")
        if isinstance(tokens, list) and index is not None and 0 <= index < len(tokens) and isinstance(answer, str) and ":" in answer:
            fix = answer.split(":", 1)[1]
            if fix == tokens[index]:
                fail(location, f"spot_error token {index} is already the correction {fix!r}; the sentence has no error")
            corrected = [str(token) for token in tokens]
            corrected[index] = fix
            if corrected and corrected[-1] in {".", "!", "?"}:
                corrected = corrected[:-1]
            corrected_text = " ".join(corrected)
            if corrected_text and corrected_text in prompt:
                fail(location, "spot_error prompt shows the corrected sentence")


def validate_german_grammar(task: dict[str, Any], location: str) -> None:
    """Catch clear article/case and quote mistakes in authored German text."""
    fields: list[tuple[str, str]] = []
    for key in ("prompt", "spoken", "context", "passage"):
        value = task.get(key)
        if isinstance(value, str) and value.strip():
            fields.append((key, value))
    for key, text in fields:
        if text.count("„") != text.count("“"):
            fail(location, f"{key}: unbalanced German quotes")
        for match in ARTICLE_NOUN_RE.finditer(text):
            article, noun = match.group(1), match.group(2)
            gender = PICTURE_GENDERS.get(noun)
            if gender is None:
                continue
            invalid = False
            if article == "das" and gender != "das":
                invalid = True
            elif article == "der" and gender == "das":
                invalid = True
            elif article in ("den", "dem", "des") and gender == "die":
                invalid = True
            elif article == "den" and gender == "das":
                invalid = True
            elif article == "dem" and gender == "die":
                invalid = True
            elif article == "ein" and gender == "die":
                invalid = True
            elif article in ("eine", "einer") and gender != "die":
                invalid = True
            elif article == "einen" and gender != "der":
                invalid = True
            elif article == "einem" and gender == "die":
                invalid = True
            elif article == "eines" and gender == "die":
                invalid = True
            if invalid:
                fail(location, f"{key}: article mismatch: {article} {noun}")
        for noun in WEAK_NOUNS:
            if re.search(r"\b(den|dem|des)\s+" + re.escape(noun) + r"\b", text):
                fail(location, f"{key}: weak noun needs -n/-en after den/dem/des: {noun}")
        if re.search(r"\b(Drücke auf|Ziehe|Füge|Lege|Sortiere|Klicke auf|Tippe auf)\s+der\s+", text):
            fail(location, f"{key}: accusative context with nominative 'der'")


def validate_file(path: Path) -> None:
    filename = path.name
    match = re.fullmatch(r"([a-z]+)_k([0-4])\.json", filename)
    if not match:
        fail(display_path(path), "file name does not match <prefix>_k<grade>.json")
        return
    prefix, grade_text = match.group(1), match.group(2)
    meta = FILE_META.get(prefix)
    if meta is None:
        fail(display_path(path), f"unknown lesson prefix '{prefix}'")
        return
    grade = int(grade_text)
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        fail(display_path(path), f"invalid JSON: {exc}")
        return
    if not isinstance(data, dict):
        fail(display_path(path), "top-level JSON value is not an object")
        return
    if data.get("subject") != meta["subject"]:
        fail(display_path(path), f"subject must be '{meta['subject']}', got {data.get('subject')!r}")
    if data.get("language") != meta["language"]:
        fail(display_path(path), f"language must be '{meta['language']}', got {data.get('language')!r}")
    if as_int(data.get("grade")) != grade:
        fail(display_path(path), f"grade must be {grade}, got {data.get('grade')!r}")
    sections = data.get("sections")
    if not isinstance(sections, list) or not sections:
        fail(display_path(path), "sections must be a non-empty array")
        return

    section_re = re.compile(rf"^{re.escape(meta['prefix'])}k{grade}_s([0-9]{{2}})$")
    stats["sections"] += len(sections)
    for section_index, section in enumerate(sections):
        section_location = f"{display_path(path)}:#{section_index + 1}"
        if not isinstance(section, dict):
            fail(section_location, "section is not an object")
            continue
        section_id = section.get("id")
        if not isinstance(section_id, str) or not section_id:
            fail(section_location, "section without id")
            section_id = f"<section-{section_index + 1}>"
        else:
            section_location = f"{display_path(path)}:{section_id}"
            register_id(section_id, section_location, "section")
            if not section_re.fullmatch(section_id):
                fail(section_location, f"section id does not match {meta['prefix']}k{grade}_sNN")
        section_type = str(section.get("type", "")).lower()
        if section_type and section_type not in KNOWN_SECTION_TYPES:
            warn(section_location, f"unknown section type '{section_type}'")
        title = section.get("title")
        if not isinstance(title, str) or not title.strip():
            fail(section_location, "section without title")
        tasks = section.get("tasks")
        if not isinstance(tasks, list):
            fail(section_location, "tasks must be an array")
            continue
        if len(tasks) < 10:
            fail(section_location, f"section has {len(tasks)} tasks, minimum is 10")
        task_re = re.compile(rf"^{re.escape(section_id)}_t([0-9]{{2}})$")
        choice_total = 0
        choice_first = 0
        section_counter: Counter[str] = Counter()
        stats["tasks"] += len(tasks)
        for task_index, task in enumerate(tasks):
            if not isinstance(task, dict):
                fail(f"{section_location}:#{task_index + 1}", "task is not an object")
                continue
            task_id = task.get("id")
            if not isinstance(task_id, str) or not task_id:
                fail(task_location(display_path(path), section_id, "", task_index), "task without id")
                task_id = ""
            else:
                location = task_location(display_path(path), section_id, task_id, task_index)
                register_id(task_id, location, "task")
                if not task_re.fullmatch(task_id):
                    fail(location, f"task id does not match {section_id}_tNN")
            location = task_location(display_path(path), section_id, task_id, task_index)
            task_type_raw = task.get("type")
            if task_type_raw is None:
                task_type_raw = section.get("type", "")
            task_type = str(task_type_raw).strip().lower()
            if task_type not in KNOWN_TASK_TYPES:
                fail(location, f"unknown or missing task type '{task_type_raw}'")
                continue
            type_counts[task_type] += 1
            type_by_subject[str(meta["subject"])][task_type] += 1
            type_by_grade[grade][task_type] += 1
            section_counter[task_type] += 1
            if task_type == "code":
                stats["code"] += 1
            elif task_type == "dictation":
                stats["dictation"] += 1
            elif task_type == "order":
                stats["order"] += 1
            elif task_type in {"numpad", "visual_numpad"}:
                stats["numpad"] += 1
            elif task_type in {"choice", "color_choice", "drag", "audio", "visual_choice"}:
                stats["choice"] += 1
            elif task_type == "size_tap":
                stats["size_tap"] += 1
            prompt = task.get("prompt")
            if not isinstance(prompt, str) or not prompt.strip():
                fail(location, "task without prompt")
                prompt = ""
            elif len(prompt) > 100:
                warn(location, f"prompt is {len(prompt)} characters (limit 100)")
            if prompt.lower().startswith("welches wort hörst du") and task_type not in {"audio", "drag"}:
                fail(location, "Hör-Aufgabe 'Welches Wort hörst du?' muss type audio oder drag sein")
            spoken = task.get("spoken")
            if spoken is not None and not isinstance(spoken, str):
                fail(location, "spoken must be a string")
            passage = task.get("passage")
            if passage is not None:
                if not isinstance(passage, str):
                    fail(location, "passage must be a string")
                elif len(passage) > 400:
                    warn(location, f"passage is {len(passage)} characters (limit 400)")
            prompt_image = task.get("prompt_image")
            if prompt_image is not None:
                resolve_res_path(prompt_image, location, "prompt_image")
            if "scratchpad" in task and not isinstance(task.get("scratchpad"), bool):
                fail(location, "scratchpad must be a boolean")
            picture_prompt = (
                re.search(
                    r"(zum Bild|Welches Bild|Finde das Bild|auf das (?:passende |richtige )?Bild|Bild zu|Bild und Wort)",
                    prompt,
                    re.IGNORECASE,
                )
                if isinstance(prompt, str)
                else None
            )
            if picture_prompt is not None:
                picture_types = {"choice", "drag", "audio", "visual_choice", "dictation", "keyboard", "puzzle"}
                if task_type in picture_types:
                    choices_value = task.get("choices")
                    has_image_choice = (
                        isinstance(choices_value, list)
                        and any(
                            isinstance(option, dict) and str(option.get("image", "")).strip()
                            for option in choices_value
                        )
                    )
                    has_prompt_image = isinstance(prompt_image, str) and bool(prompt_image.strip())
                    if not has_image_choice and not has_prompt_image:
                        fail(location, "Bild-Aufgabe ohne prompt_image oder Bild-Antworten")
            validate_question_quality(task, location, task_type)
            if task_type == "dictation":
                validate_dictation(task, location)
            elif task_type in {"choice", "drag", "audio", "visual_choice"}:
                validated = validate_choices(task, location, task_type)
                if validated:
                    choice_total += 1
                    answer = str(task.get("answer", ""))
                    choices = task.get("choices", [])
                    values = [choice_value(option) for option in choices]
                    if answer in values and values.index(answer) == 0:
                        choice_first += 1
            elif task_type == "color_choice":
                validated = validate_color_choices(task, location)
                if validated:
                    choice_total += 1
                    answer = str(task.get("answer", ""))
                    choices = task.get("choices", [])
                    values = [choice_value(option) for option in choices]
                    if answer in values and values.index(answer) == 0:
                        choice_first += 1
            elif task_type == "order":
                validate_order(task, location)
            elif task_type in {"numpad", "visual_numpad"}:
                validate_numpad(task, location, task_type)
            elif task_type == "code":
                validate_code(task, section, location)
            elif task_type in {"match_pairs", "memory"}:
                validate_match_pairs(task, location, task_type)
            elif task_type == "sort_bins":
                validate_sort_bins(task, location)
            elif task_type == "size_tap":
                validate_size_tap(task, location)
            elif task_type == "scene_tap":
                validate_scene_tap(task, location)
            elif task_type == "wimmel":
                validate_wimmel(task, location)
            elif task_type == "story":
                validate_story(task, location)
            elif task_type == "spot_error":
                validate_spot_error(task, location)
            elif task_type == "number_line":
                validate_number_line(task, location)
            elif task_type == "balance":
                validate_balance(task, location)
            elif task_type == "bar_model":
                validate_bar_model(task, location)
            elif task_type == "clock_set":
                validate_clock_set(task, location)
            elif task_type == "money_pay":
                validate_money_pay(task, location)
            elif task_type == "trace":
                validate_trace(task, location)
            elif task_type == "tap_rhythm":
                validate_tap_rhythm(task, location)
            elif task_type == "experiment":
                validate_experiment(task, location)
            elif task_type == "scenario":
                validate_scenario(task, location)
            elif task_type == "source_check":
                validate_source_check(task, location)
            elif task_type == "learn_quiz":
                validate_learn_quiz(task, location)
            elif task_type == "place_parts":
                validate_place_parts(task, location)
            elif task_type == "puzzle":
                validate_puzzle(task, location)
            elif task_type == "drag_count":
                validate_drag_count(task, location)
            elif task_type == "teach_fill":
                validate_choices(task, location, "choice")
            elif task_type == "keyboard":
                if not isinstance(task.get("answer"), str) or not str(task.get("answer")).strip():
                    fail(location, "keyboard task needs an answer")
            if prefix in {"deutsch", "sachunterricht", "medien"}:
                validate_german_grammar(task, location)
            if prefix in {"deutsch", "medien", "english", "sachunterricht"}:
                validate_authored_task_rules(task, location, task_type)
        if prefix in {"deutsch", "medien", "english", "sachunterricht"}:
            validate_section_copies(section_location, tasks)
        if prefix == "code":
            validate_code_map(section_location, tasks)
        section_diversity.append((str(meta["subject"]), str(section_id), len(tasks), section_counter))
        if choice_total >= 3 and choice_first / choice_total > 0.6:
            message = f"{choice_first}/{choice_total} choice answers at position 1"
            choice_position_warnings.append(f"{section_location}: {message}")

def validate_dictation(task: dict[str, Any], location: str) -> None:
    answer = task.get("answer")
    spoken = task.get("spoken")
    if not isinstance(answer, str) or not answer.strip():
        fail(location, "dictation without answer")
        return
    if not isinstance(spoken, str) or not spoken.strip():
        fail(location, "dictation without spoken")
    normalized_answer = answer.strip().lower()
    normalized_spoken = ""
    if len(normalized_answer) > 24:
        fail(location, f"dictation answer is {len(normalized_answer)} characters (limit 24)")
    invalid_answer = sorted(set(normalized_answer) - DICTATION_ALLOWED)
    if invalid_answer:
        fail(location, f"dictation answer has invalid characters: {invalid_answer}")
    if isinstance(spoken, str) and spoken.strip():
        normalized_spoken = spoken.strip().lower()
        if len(normalized_spoken) > 24:
            fail(location, f"dictation spoken is {len(normalized_spoken)} characters (limit 24)")
        invalid_spoken = sorted(set(normalized_spoken) - DICTATION_ALLOWED)
        if invalid_spoken:
            fail(location, f"dictation spoken has invalid characters: {invalid_spoken}")
    prompt_image = task.get("prompt_image")
    is_picture_dictation = isinstance(prompt_image, str) and bool(prompt_image.strip())
    if not is_picture_dictation and normalized_spoken and normalized_spoken != "was siehst du?":
        context = task.get("context")
        if not isinstance(context, str) or not context.strip():
            warn(location, "dictation without context sentence")
        else:
            word = normalized_spoken.replace("ß", "ss")
            context_norm = context.strip().lower().replace("ß", "ss")
            if word not in context_norm:
                warn(location, "context does not contain the spoken word")


def choice_value(option: Any) -> str:
    if isinstance(option, dict):
        return str(option.get("value", ""))
    return str(option)


def validate_choices(task: dict[str, Any], location: str, task_type: str) -> bool:
    choices = task.get("choices")
    if not isinstance(choices, list):
        fail(location, "choices must be an array")
        return False
    if not 2 <= len(choices) <= 4:
        fail(location, f"choices must have 2-4 options, got {len(choices)}")
    values: list[str] = []
    has_image = False
    for index, option in enumerate(choices):
        option_location = f"{location}:choice{index + 1}"
        if isinstance(option, str):
            value = option
            if not value.strip():
                fail(option_location, "empty choice")
        elif isinstance(option, dict):
            if "value" not in option:
                fail(option_location, "choice object without value")
                value = ""
            else:
                value = str(option.get("value", ""))
                if not value.strip():
                    fail(option_location, "empty choice value")
            label = option.get("label")
            if label is not None and not isinstance(label, str):
                fail(option_location, "choice label must be a string")
            image = option.get("image")
            if image is not None:
                has_image = True
                resolve_res_path(image, option_location, "choice image")
            color = option.get("color")
            if color is not None:
                if not isinstance(color, str) or not COLOR_RE.fullmatch(color):
                    fail(option_location, f"invalid choice color '{color}'")
            hide_label = option.get("hide_label")
            if hide_label is not None and not isinstance(hide_label, bool):
                fail(option_location, "hide_label must be a boolean")
        else:
            fail(option_location, "choice must be a string or an object")
            continue
        if value in values:
            fail(option_location, f"duplicate choice value '{value}'")
        values.append(value)
    if has_image and len(choices) > 4:
        fail(location, "image choices exceed 4 options")
    answer = task.get("answer")
    if not isinstance(answer, (str, int, float)) or str(answer).strip() == "":
        fail(location, "missing answer")
    elif str(answer) not in values:
        fail(location, f"answer '{answer}' is not one of the choices")
    if task_type == "audio":
        audio_path = task.get("audio_path", task.get("audio"))
        if audio_path is not None:
            resolve_res_path(audio_path, location, "audio path")
        animal = task.get("animal")
        has_animal = False
        if animal is not None:
            if not isinstance(animal, str) or not re.fullmatch(r"[a-z0-9_]+", animal):
                fail(location, f"invalid sound id {animal!r}")
            elif not SOUND_FILES.get(animal, Path("/nonexistent")).exists():
                fail(location, f"unknown animal or sound id '{animal}'")
            else:
                has_animal = True
        if (not isinstance(task.get("spoken"), str) or not str(task.get("spoken")).strip()) and audio_path is None and not has_animal:
            fail(location, "audio task needs spoken, an audio file or a catalog sound")
    if task_type == "visual_choice":
        left = as_int(task.get("left"))
        right = as_int(task.get("right"))
        operator = task.get("operator", "?")
        if left is None or left < 0 or right is None or right < 0:
            warn(location, "visual_choice without valid left/right groups")
        if not isinstance(operator, str) or operator not in {"+", "-", "?", ""}:
            fail(location, f"visual_choice has invalid operator {operator!r}")
        icon = task.get("icon")
        if icon is not None:
            resolve_res_path(icon, location, "visual_choice icon")
    return True


def validate_color_choices(task: dict[str, Any], location: str) -> bool:
    choices = task.get("choices")
    if not isinstance(choices, list):
        fail(location, "choices must be an array")
        return False
    if not 2 <= len(choices) <= 12:
        fail(location, f"color_choice needs 2-12 colors, got {len(choices)}")
    values: list[str] = []
    colors: set[str] = set()
    for index, option in enumerate(choices):
        option_location = f"{location}:choice{index + 1}"
        if not isinstance(option, dict):
            fail(option_location, "color choice must be an object with value, label and color")
            continue
        value = option.get("value")
        label = option.get("label", value)
        if not isinstance(value, str) or not value.strip():
            fail(option_location, "color choice needs a non-empty value")
            continue
        if not isinstance(label, str) or not label.strip():
            fail(option_location, "color choice needs a non-empty label")
        color = option.get("color")
        if not isinstance(color, str) or not COLOR_RE.fullmatch(color):
            fail(option_location, f"invalid color hex '{color}'")
        elif color.upper() in colors:
            fail(option_location, f"duplicate color '{color}'")
        else:
            colors.add(color.upper())
        hide_label = option.get("hide_label")
        if hide_label is not None and not isinstance(hide_label, bool):
            fail(option_location, "hide_label must be a boolean")
        if value.strip().lower() in [item.lower() for item in values]:
            fail(option_location, f"duplicate color choice value '{value}'")
        values.append(value.strip())
    answer = task.get("answer")
    if not isinstance(answer, str) or not answer.strip():
        fail(location, "missing answer")
    elif answer.strip().lower() not in [item.lower() for item in values]:
        fail(location, f"answer '{answer}' is not one of the colors")
    return True


def _pair_items(value: Any) -> list[dict[str, Any]]:
    return [item for item in value if isinstance(item, dict)] if isinstance(value, list) else []


def _pair_side(item: Any) -> dict[str, Any] | None:
    return item if isinstance(item, dict) else None


def validate_match_pairs(task: dict[str, Any], location: str, task_type: str) -> None:
    pairs = task.get("pairs")
    if not isinstance(pairs, list) or not 2 <= len(pairs) <= 6:
        fail(location, "pairs must be an array with 2-6 pairs")
        return
    values: set[str] = set()
    expected: list[str] = []
    for index, pair in enumerate(pairs):
        if not isinstance(pair, dict):
            fail(location, f"pair {index + 1} must be an object")
            continue
        left = _pair_side(pair.get("left"))
        right = _pair_side(pair.get("right"))
        if left is None or right is None:
            fail(location, f"pair {index + 1} needs left and right objects")
            continue
        for side_name, side in (("left", left), ("right", right)):
            value = side.get("value")
            if not isinstance(value, str) or not value.strip():
                fail(location, f"pair {index + 1} {side_name} needs a value")
                continue
            if value in values:
                fail(location, f"duplicate pair value '{value}'")
            values.add(value)
            image = side.get("image")
            if image is not None:
                resolve_res_path(image, location, f"pair {index + 1} {side_name} image")
        lv = str(left.get("value", ""))
        rv = str(right.get("value", ""))
        if lv and rv:
            expected.append(f"{lv}:{rv}")
    answer = task.get("answer")
    if not isinstance(answer, str) or not answer:
        fail(location, "match task without answer")
    elif answer != "|".join(sorted(expected)):
        fail(location, f"match answer must be '{ '|'.join(sorted(expected)) }'")
    if task_type == "memory" and bool(task.get("show_cards", False)):
        warn(location, "memory with show_cards=true is effectively match_pairs")


def validate_sort_bins(task: dict[str, Any], location: str) -> None:
    bins = task.get("bins")
    tiles = task.get("tiles")
    if not isinstance(bins, list) or not 2 <= len(bins) <= 3:
        fail(location, "sort_bins needs 2-3 bins")
        return
    bin_ids: list[str] = []
    for b in bins:
        if not isinstance(b, dict) or not isinstance(b.get("id"), str) or not isinstance(b.get("label"), str):
            fail(location, "sort_bins bin needs id and label")
            continue
        if b["id"] in bin_ids:
            fail(location, f"duplicate bin id '{b['id']}'")
        bin_ids.append(str(b["id"]))
    if not isinstance(tiles, list) or not 3 <= len(tiles) <= 10:
        fail(location, "sort_bins tiles must be an array with 3-10 entries")
        return
    by_bin: dict[str, list[str]] = {bid: [] for bid in bin_ids}
    for index, tile in enumerate(tiles):
        if not isinstance(tile, dict):
            fail(location, f"sort tile {index + 1} must be an object")
            continue
        value = tile.get("value")
        bin_id = tile.get("bin")
        if not isinstance(value, str) or not value:
            fail(location, f"sort tile {index + 1} needs a value")
            continue
        if bin_id not in by_bin:
            fail(location, f"sort tile {index + 1} has unknown bin '{bin_id}'")
            continue
        by_bin[str(bin_id)].append(value)
        image = tile.get("image")
        if image is not None:
            resolve_res_path(image, location, f"sort tile {index + 1} image")
    expected = "|".join(f"{bid}:{','.join(by_bin[bid])}" for bid in bin_ids)
    answer = task.get("answer")
    if not isinstance(answer, str) or answer != expected:
        fail(location, f"sort_bins answer must be '{expected}'")


def _norm_rect(value: Any, label: str, location: str) -> bool:
    if not isinstance(value, list) or len(value) != 4:
        fail(location, f"{label} must be [x,y,w,h]")
        return False
    try:
        nums = [float(v) for v in value]
    except (TypeError, ValueError):
        fail(location, f"{label} must contain numbers")
        return False
    if any(n < 0.0 or n > 1.0 for n in nums):
        fail(location, f"{label} values must be normalized 0..1")
        return False
    return True


def validate_size_tap(task: dict[str, Any], location: str) -> None:
    """Prüft das Vorschul-Spiel „Groß, klein, dick, dünn“.

    Die Aufgaben zeichnen Formen in einem 620×360-Feld. Damit die Aufgabe
    eindeutig bleibt, muss die Zielform die einzige mit der Extremgröße sein
    und die Trefferflächen dürfen sich nicht überlappen.
    """
    shape = str(task.get("shape", "dot")).strip().lower()
    if shape not in {"dot", "bar", "ring", "image"}:
        fail(location, f"size_tap shape '{shape}' is not dot/bar/ring/image")
        return
    target = str(task.get("target", "")).strip().lower()
    if target not in {"smallest", "largest", "thinnest", "thickest"}:
        fail(location, "size_tap target must be smallest/largest/thinnest/thickest")
        return
    if shape in {"dot", "image"} and target not in {"smallest", "largest"}:
        fail(location, f"size_tap {shape} only supports smallest/largest")
    if shape in {"bar", "ring"} and target not in {"thinnest", "thickest"}:
        fail(location, f"size_tap {shape} only supports thinnest/thickest")
    color = str(task.get("color", "teal")).strip().lower()
    if color not in {"teal", "orange", "purple", "blue", "red", "green"}:
        fail(location, f"size_tap color '{color}' is unknown")

    items = task.get("items")
    if not isinstance(items, list) or not 4 <= len(items) <= 12:
        fail(location, "size_tap needs 4-12 items")
        return
    ids: set[str] = set()
    values: list[float] = []
    rects: list[tuple[float, float, float, float]] = []

    def number(value: Any) -> float | None:
        if isinstance(value, bool) or not isinstance(value, (int, float)):
            return None
        return float(value)

    for index, item in enumerate(items):
        label = f"size_tap item {index + 1}"
        if not isinstance(item, dict):
            fail(location, f"{label} must be an object")
            continue
        item_id = str(item.get("id", "")).strip()
        if not item_id:
            fail(location, f"{label} needs an id")
            continue
        if item_id in ids:
            fail(location, f"duplicate size_tap item id '{item_id}'")
        ids.add(item_id)
        x = number(item.get("x"))
        y = number(item.get("y"))
        if x is None or y is None:
            fail(location, f"{label} needs numeric x/y")
            continue
        if shape == "dot":
            size = number(item.get("size"))
            if size is None or not 6 <= size <= 48:
                fail(location, f"{label} size must be 6-48")
                continue
            if x - size < 8 or x + size > 612 or y - size < 8 or y + size > 352:
                fail(location, f"{label} dot leaves the canvas")
            values.append(size)
        elif shape == "bar":
            width = number(item.get("w"))
            height = number(item.get("h"))
            if width is None or not 40 <= width <= 560:
                fail(location, f"{label} w must be 40-560")
                continue
            if height is None or not 3 <= height <= 40:
                fail(location, f"{label} h must be 3-40")
                continue
            if x - width / 2 < 8 or x + width / 2 > 612 or y - height / 2 < 8 or y + height / 2 > 352:
                fail(location, f"{label} bar leaves the canvas")
            values.append(height)
        elif shape == "ring":
            radius = number(item.get("r"))
            thickness = number(item.get("t"))
            if radius is None or not 10 <= radius <= 55:
                fail(location, f"{label} r must be 10-55")
                continue
            if thickness is None or not 2 <= thickness <= 30:
                fail(location, f"{label} t must be 2-30")
                continue
            outer = radius + thickness / 2
            if x - outer < 8 or x + outer > 612 or y - outer < 8 or y + outer > 352:
                fail(location, f"{label} ring leaves the canvas")
            values.append(thickness)
        else:
            size = number(item.get("size"))
            if size is None or not 20 <= size <= 130:
                fail(location, f"{label} size must be 20-130")
                continue
            image_path = item.get("image", task.get("image"))
            resolve_res_path(image_path, location, f"{label} image")
            if x - size / 2 < 8 or x + size / 2 > 612 or y - size / 2 < 8 or y + size / 2 > 352:
                fail(location, f"{label} image leaves the canvas")
            values.append(size)

        rect = _size_tap_hit_rect(item, shape)
        if rect[0] < 0 or rect[1] < 0 or rect[2] > 620 or rect[3] > 360:
            fail(location, f"{label} hit area leaves the board")
        rects.append(rect)

    answer = str(task.get("answer", "")).strip()
    if answer not in ids:
        fail(location, f"size_tap answer '{answer}' is not an item id")
        return
    if not values or len(values) != len(items):
        return
    extreme = min(values) if target in {"smallest", "thinnest"} else max(values)
    if values.count(extreme) != 1:
        fail(location, "size_tap target value is not unique")
        return
    answer_index = [str(item.get("id", "")).strip() for item in items].index(answer)
    if values[answer_index] != extreme:
        fail(location, "size_tap answer is not the smallest/largest/thinnest/thickest item")
    ordered = sorted(values)
    if len(ordered) > 1:
        if target in {"smallest", "thinnest"} and ordered[1] < ordered[0] * 1.15:
            fail(location, "size_tap target is too close to the next shape")
        if target in {"largest", "thickest"} and ordered[-2] > ordered[-1] / 1.15:
            fail(location, "size_tap target is too close to the next shape")
    for i in range(len(rects)):
        for j in range(i + 1, len(rects)):
            a, b = rects[i], rects[j]
            if a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]:
                fail(location, f"size_tap hit areas {i + 1} and {j + 1} overlap")
    command = task.get("spoken", task.get("prompt"))
    if not isinstance(command, str) or not command.strip():
        fail(location, "size_tap needs spoken/prompt text")


def _size_tap_hit_rect(item: dict[str, Any], shape: str) -> tuple[float, float, float, float]:
    x = float(item.get("x", 0.0))
    y = float(item.get("y", 0.0))
    if shape == "bar":
        width = max(float(item.get("w", 200.0)), 24.0)
        height = max(float(item.get("h", 10.0)), 52.0)
        return (x - width / 2, y - height / 2, x + width / 2, y + height / 2)
    if shape == "ring":
        side = (float(item.get("r", 32.0)) + float(item.get("t", 8.0)) / 2) * 2 + 16
        return (x - side / 2, y - side / 2, x + side / 2, y + side / 2)
    if shape == "image":
        side = max(float(item.get("size", 48.0)), 56.0) + 12
        return (x - side / 2, y - side / 2, x + side / 2, y + side / 2)
    radius = max(float(item.get("size", 12.0)), 28.0) + 6
    return (x - radius, y - radius, x + radius, y + radius)


def validate_scene_tap(task: dict[str, Any], location: str) -> None:
    items = task.get("items")
    ids: set[str] = set()
    if isinstance(items, list) and items:
        if not 2 <= len(items) <= 8:
            fail(location, "scene_tap items must have 2-8 entries")
        for index, item in enumerate(items):
            if not isinstance(item, dict) or not isinstance(item.get("id", item.get("value")), str):
                fail(location, f"scene item {index + 1} needs an id/value")
                continue
            value = str(item.get("id", item.get("value")))
            if value in ids:
                fail(location, f"duplicate scene item id '{value}'")
            ids.add(value)
            if item.get("image") is not None:
                resolve_res_path(item.get("image"), location, f"scene item {index + 1} image")
    else:
        resolve_res_path(task.get("scene_image"), location, "scene_image")
        hotspots = task.get("hotspots")
        if not isinstance(hotspots, list) or not 2 <= len(hotspots) <= 10:
            fail(location, "scene_tap needs 2-8 items or 2-10 hotspots")
            return
        for index, spot in enumerate(hotspots):
            if not isinstance(spot, dict) or not isinstance(spot.get("id"), str):
                fail(location, f"hotspot {index + 1} needs an id")
                continue
            if spot["id"] in ids:
                fail(location, f"duplicate hotspot id '{spot['id']}'")
            ids.add(str(spot["id"]))
            _norm_rect(spot.get("rect"), f"hotspot {spot['id']} rect", location)
    answer = task.get("answer")
    if answer not in ids:
        fail(location, f"scene_tap answer '{answer}' is not a scene id")
    command = task.get("command", task.get("spoken"))
    if not isinstance(command, str) or not command.strip():
        fail(location, "scene_tap needs command/spoken")


def validate_wimmel(task: dict[str, Any], location: str) -> None:
    image_path = task.get("scene_image")
    if not isinstance(image_path, str) or not image_path.strip():
        fail(location, "wimmel needs a scene_image")
    else:
        resolve_res_path(image_path, location, "scene_image")
    image_size = task.get("image_size")
    if not isinstance(image_size, list) or len(image_size) < 2:
        fail(location, "wimmel needs image_size [width, height]")
    items = task.get("items")
    if not isinstance(items, list) or not items:
        fail(location, "wimmel needs items")
        return
    seen = set()
    for index, item in enumerate(items):
        if not isinstance(item, dict):
            fail(location, f"wimmel item {index + 1} must be an object")
            continue
        item_id = item.get("id")
        if not isinstance(item_id, str) or not item_id:
            fail(location, f"wimmel item {index + 1} needs an id")
            continue
        if item_id in seen:
            fail(location, f"duplicate wimmel item id {item_id}")
        seen.add(item_id)
        if not isinstance(item.get("label"), str) or not str(item.get("label", "")).strip():
            fail(location, f"wimmel item {item_id} needs a label")
        fact = item.get("fact", "")
        if fact is not None and (not isinstance(fact, str) or len(fact) > 180):
            fail(location, f"wimmel item {item_id} fact is too long")
        hitbox = item.get("hitbox")
        if not isinstance(hitbox, dict):
            fail(location, f"wimmel item {item_id} needs a hitbox")
            continue
        rect = hitbox.get("rect")
        if not isinstance(rect, list) or len(rect) != 4:
            fail(location, f"wimmel item {item_id} needs a rect [x,y,w,h]")
            continue
        try:
            x, y, w, h = (float(value) for value in rect)
        except (TypeError, ValueError):
            fail(location, f"wimmel item {item_id} rect must be numeric")
            continue
        if min(x, y) < 0 or w <= 0 or h <= 0 or x + w > 1.001 or y + h > 1.001:
            fail(location, f"wimmel item {item_id} rect is outside 0..1")
    missions = task.get("missions")
    if not isinstance(missions, list) or not missions:
        fail(location, "wimmel needs missions")
        return
    for index, mission in enumerate(missions):
        if not isinstance(mission, dict):
            fail(location, f"wimmel mission {index + 1} must be an object")
            continue
        targets = mission.get("targets")
        if not isinstance(targets, list) or not 2 <= len(targets) <= 12:
            fail(location, f"wimmel mission {index + 1} needs 2-12 targets")
            continue
        for target in targets:
            if not isinstance(target, str) or target not in seen:
                fail(location, f"wimmel mission {index + 1} targets unknown item {target}")
        if not isinstance(mission.get("prompt"), str) or not str(mission.get("prompt", "")).strip():
            fail(location, f"wimmel mission {index + 1} needs a prompt")


def validate_story(task: dict[str, Any], location: str) -> None:
    cards = task.get("cards")
    if not isinstance(cards, list) or not 2 <= len(cards) <= 5:
        fail(location, "story needs 2-5 cards")
        return
    order: list[str] = []
    for index, card in enumerate(cards):
        if not isinstance(card, dict):
            fail(location, f"story card {index + 1} must be an object")
            continue
        value = card.get("value", card.get("label"))
        if not isinstance(value, str) or not value:
            fail(location, f"story card {index + 1} needs value/label")
            continue
        order.append(value)
        if card.get("image") is not None:
            resolve_res_path(card.get("image"), location, f"story card {index + 1} image")
    questions = task.get("questions", [])
    if not isinstance(questions, list):
        fail(location, "story questions must be an array")
        return
    q_answers: list[str] = []
    for index, question in enumerate(questions):
        if not isinstance(question, dict):
            fail(location, f"story question {index + 1} must be an object")
            continue
        choices = question.get("choices")
        answer = question.get("answer")
        if not isinstance(choices, list) or not 2 <= len(choices) <= 4:
            fail(location, f"story question {index + 1} needs 2-4 choices")
        elif answer not in [choice_value(c) for c in choices]:
            fail(location, f"story question {index + 1} answer missing from choices")
        else:
            q_answers.append(str(answer))
    expected = "|".join([">".join(order), ">".join(q_answers)])
    if task.get("answer") != expected:
        fail(location, f"story answer must be '{expected}'")


def validate_spot_error(task: dict[str, Any], location: str) -> None:
    tokens = task.get("tokens")
    if not isinstance(tokens, list) or not 2 <= len(tokens) <= 16:
        fail(location, "spot_error tokens must have 2-16 entries")
        return
    if any(not isinstance(token, str) or not token for token in tokens):
        fail(location, "spot_error tokens must be non-empty strings")
        return
    index = as_int(task.get("wrong_index"))
    if index is None or not 0 <= index < len(tokens):
        fail(location, "spot_error wrong_index is invalid")
        return
    fixes = task.get("fix_choices")
    if not isinstance(fixes, list) or not 2 <= len(fixes) <= 4:
        fail(location, "spot_error needs 2-4 fix_choices")
        return
    fix_values = [choice_value(choice) for choice in fixes]
    answer = task.get("answer")
    expected = f"{index}:{tokens[index]}"
    # Answer may use 0-based index plus replacement; allow replacement from choices.
    if not isinstance(answer, str) or ":" not in answer:
        fail(location, "spot_error answer must be 'index:fix'")
        return
    raw_index, fix = answer.split(":", 1)
    if not raw_index.isdigit() or int(raw_index) != index:
        fail(location, f"spot_error answer index must be {index}")
    if fix not in fix_values:
        fail(location, "spot_error fix must be one of fix_choices")


def validate_number_line(task: dict[str, Any], location: str) -> None:
    low = as_int(task.get("min"))
    high = as_int(task.get("max"))
    target = as_int(task.get("target"))
    tolerance = as_int(task.get("tolerance", 0))
    if low is None or high is None or target is None or low >= high:
        fail(location, "number_line needs min < max and numeric target")
        return
    if not low <= target <= high:
        fail(location, "number_line target outside range")
    if tolerance is None or tolerance < 0:
        fail(location, "number_line tolerance must be >= 0")
    if str(task.get("answer")) != str(target):
        fail(location, "number_line answer must equal target")


def validate_balance(task: dict[str, Any], location: str) -> None:
    left = as_int(task.get("left"))
    weights = task.get("weights")
    if left is None or left <= 0:
        fail(location, "balance needs a positive left sum")
        return
    if not isinstance(weights, list) or len(weights) < 2 or any(as_int(w) is None or int(w) <= 0 for w in weights):
        fail(location, "balance weights must be at least two positive numbers")
        return
    if str(task.get("answer")) != str(left):
        fail(location, "balance answer must equal the left sum")


def validate_bar_model(task: dict[str, Any], location: str) -> None:
    parts = task.get("parts")
    if not isinstance(parts, list) or len(parts) < 2 or any(as_int(p) is None or int(p) <= 0 for p in parts):
        fail(location, "bar_model parts must be at least two positive numbers")
        return
    total = as_int(task.get("total"))
    unknown = as_int(task.get("unknown"))
    if total is None or sum(int(p) for p in parts) != total:
        fail(location, "bar_model total must equal the sum of parts")
        return
    if unknown is None or not 0 <= unknown < len(parts):
        fail(location, "bar_model unknown index is invalid")
        return
    answer = task.get("answer")
    if str(answer) != str(parts[unknown]):
        fail(location, f"bar_model answer must be {parts[unknown]}")


def validate_clock_set(task: dict[str, Any], location: str) -> None:
    hour = as_int(task.get("hour"))
    minute = as_int(task.get("minute"))
    if hour is None or not 0 <= hour <= 23:
        fail(location, "clock_set hour must be 0-23")
        return
    if minute is None or not 0 <= minute <= 55 or minute % 5 != 0:
        fail(location, "clock_set minute must be a multiple of 5 (0-55)")
        return
    expected = f"{hour:02d}:{minute:02d}"
    if task.get("answer") != expected:
        fail(location, f"clock_set answer must be '{expected}'")


def validate_money_pay(task: dict[str, Any], location: str) -> None:
    price = as_int(task.get("price_cents"))
    coins = task.get("coins")
    if price is None or price <= 0:
        fail(location, "money_pay needs a positive price_cents")
        return
    if not isinstance(coins, list) or not 2 <= len(coins) <= 8 or any(as_int(c) is None or int(c) <= 0 for c in coins):
        fail(location, "money_pay coins must be 2-8 positive cent values")
        return
    if str(task.get("answer")) != str(price):
        fail(location, "money_pay answer must equal price_cents")
        return
    if "show_paid_total" in task and not isinstance(task.get("show_paid_total"), bool):
        fail(location, "money_pay show_paid_total must be a boolean")


def validate_trace(task: dict[str, Any], location: str) -> None:
    glyph = task.get("glyph")
    if not isinstance(glyph, str) or not glyph.strip():
        fail(location, "trace needs a glyph")
        return
    points = task.get("waypoints")
    if not isinstance(points, list) or not 3 <= len(points) <= 40:
        fail(location, "trace waypoints must have 3-40 points")
        return
    for index, point in enumerate(points):
        if not isinstance(point, list) or len(point) != 2:
            fail(location, f"trace waypoint {index + 1} must be [x,y]")
            continue
        try:
            x, y = float(point[0]), float(point[1])
        except (TypeError, ValueError):
            fail(location, f"trace waypoint {index + 1} is not numeric")
            continue
        if not (0.0 <= x <= 1.0 and 0.0 <= y <= 1.0):
            fail(location, f"trace waypoint {index + 1} must be normalized")
    if task.get("answer") != glyph:
        fail(location, "trace answer must equal glyph")


def validate_tap_rhythm(task: dict[str, Any], location: str) -> None:
    taps = as_int(task.get("taps"))
    if taps is None or not 1 <= taps <= 12:
        fail(location, "tap_rhythm taps must be 1-12")
        return
    if str(task.get("answer")) != str(taps):
        fail(location, f"tap_rhythm answer must be {taps}")


def validate_drag_count(task: dict[str, Any], location: str) -> None:
    resolve_res_path(task.get("item_image"), location, "item_image")
    available = as_int(task.get("available"))
    if available is None or not 1 <= available <= 8:
        fail(location, "drag_count available must be 1-8")
    answer = task.get("answer")
    if not isinstance(answer, str) or not answer.isdigit():
        fail(location, "drag_count answer must be a number")


def validate_puzzle(task: dict[str, Any], location: str) -> None:
    kind = str(task.get("puzzle_kind", "")).strip().lower()
    answer = str(task.get("answer", "")).strip()
    if kind == "number_house":
        roof = as_int(task.get("roof"))
        left = as_int(task.get("left"))
        right = as_int(task.get("right"))
        if roof is None or left is None or right is None:
            fail(location, "number_house needs roof, left and right")
            return
        if roof < 2 or left < 0 or right < 0 or left + right != roof:
            fail(location, "number_house needs roof = left + right (roof >= 2)")
            return
        missing = str(task.get("missing", "right")).strip().lower()
        if missing not in {"left", "right"}:
            fail(location, "number_house missing must be 'left' or 'right'")
            return
        expected = str(left if missing == "left" else right)
        if answer != expected:
            fail(location, f"number_house answer must be '{expected}'")
    elif kind == "missing_number":
        equation = task.get("equation")
        if not isinstance(equation, list) or not 3 <= len(equation) <= 7:
            fail(location, "missing_number needs an equation with 3-7 tokens")
            return
        if "?" not in [str(token) for token in equation]:
            fail(location, "missing_number equation needs exactly one '?'")
        if not re.fullmatch(r"[0-9]{1,4}", answer):
            fail(location, "missing_number answer must be a number")
    elif kind == "clock_read":
        hour = as_int(task.get("clock_hour"))
        minute = as_int(task.get("clock_minute"))
        if hour is None or not 1 <= hour <= 12:
            fail(location, "clock_read hour must be 1-12")
            return
        if minute is None or not 0 <= minute <= 59 or minute % 5 != 0:
            fail(location, "clock_read minute must be a multiple of 5 (0-55)")
            return
        expected = f"{hour:02d}:{minute:02d}"
        if answer != expected:
            fail(location, f"clock_read answer must be '{expected}'")
        validate_choices(task, location, "drag")
    elif kind == "number_trace":
        glyph = task.get("glyph")
        if not isinstance(glyph, str) or not re.fullmatch(r"[0-9]", glyph):
            fail(location, "number_trace glyph must be a single digit")
            return
        points = task.get("waypoints")
        if not isinstance(points, list) or not 3 <= len(points) <= 40:
            fail(location, "number_trace waypoints must have 3-40 points")
        if answer != glyph:
            fail(location, "number_trace answer must equal glyph")
    elif kind == "sound_picture":
        if validate_choices(task, location, "drag"):
            animal = task.get("animal")
            if not isinstance(animal, str) or not re.fullmatch(r"[a-z0-9_]+", animal):
                fail(location, "sound_picture needs a valid sound id")
            elif not SOUND_FILES.get(animal, Path("/nonexistent")).exists():
                fail(location, f"sound_picture sound '{animal}' is unknown")
    else:
        fail(location, "puzzle needs puzzle_kind (number_house, missing_number, clock_read, number_trace, sound_picture)")


def validate_place_parts(task: dict[str, Any], location: str) -> None:
    pieces = task.get("pieces")
    slots = task.get("slots")
    if not isinstance(pieces, list) or not 2 <= len(pieces) <= 8:
        fail(location, "place_parts needs 2-8 pieces")
        return
    if not isinstance(slots, list) or not 2 <= len(slots) <= 8:
        fail(location, "place_parts needs 2-8 slots")
        return
    piece_ids: list[str] = []
    piece_values: list[str] = []
    for index, piece in enumerate(pieces):
        piece_location = f"{location}:piece{index + 1}"
        if not isinstance(piece, dict):
            fail(piece_location, "piece must be an object")
            continue
        piece_id = piece.get("id")
        label = piece.get("label")
        if not isinstance(piece_id, str) or not piece_id.strip():
            fail(piece_location, "piece needs an id")
            continue
        if piece_id in piece_ids:
            fail(piece_location, f"duplicate piece id '{piece_id}'")
            continue
        piece_ids.append(piece_id)
        piece_value = piece.get("value", piece_id)
        if not isinstance(piece_value, str) or not piece_value.strip():
            fail(piece_location, "piece value must be a non-empty string")
            continue
        piece_values.append(piece_value)
        if not isinstance(label, str) or not label.strip():
            fail(piece_location, "piece needs a label")
        resolve_res_path(piece.get("image"), piece_location, "piece image")

    slot_ids: list[str] = []
    used_values: list[str] = []
    expected: dict[str, str] = {}
    for index, slot in enumerate(slots):
        slot_location = f"{location}:slot{index + 1}"
        if not isinstance(slot, dict):
            fail(slot_location, "slot must be an object")
            continue
        slot_id = slot.get("id")
        expected_value = slot.get("piece")
        label = slot.get("label")
        if not isinstance(slot_id, str) or not slot_id.strip():
            fail(slot_location, "slot needs an id")
            continue
        if slot_id in slot_ids:
            fail(slot_location, f"duplicate slot id '{slot_id}'")
            continue
        slot_ids.append(slot_id)
        if not isinstance(label, str) or not label.strip():
            fail(slot_location, "slot needs a label")
        if not isinstance(expected_value, str) or expected_value not in piece_values:
            fail(slot_location, f"slot piece value '{expected_value}' is not a known piece value")
            continue
        used_values.append(expected_value)
        expected[slot_id] = expected_value
        if not _norm_rect(slot.get("rect"), f"slot {slot_id} rect", location):
            continue

    if sorted(used_values) != sorted(piece_values):
        fail(location, "the number of pieces and slots per value must match")

    prefilled = task.get("prefilled", [])
    if prefilled is not None:
        if not isinstance(prefilled, list):
            fail(location, "prefilled must be an array of slot ids")
        else:
            for raw_slot_id in prefilled:
                if not isinstance(raw_slot_id, str) or raw_slot_id not in slot_ids:
                    fail(location, f"prefilled slot '{raw_slot_id}' is unknown")

    expected_answer = "|".join(f"{slot_id}:{expected[slot_id]}" for slot_id in sorted(expected))
    answer = task.get("answer")
    if not isinstance(answer, str) or answer != expected_answer:
        fail(location, f"place_parts answer must be '{expected_answer}'")

    board_image = task.get("board_image")
    if board_image is not None:
        resolve_res_path(board_image, location, "board_image")
    board_color = task.get("board_color")
    if board_color is not None:
        if not isinstance(board_color, str) or not COLOR_RE.fullmatch(board_color):
            fail(location, f"invalid board_color '{board_color}'")
    show_ghosts = task.get("show_ghosts")
    if show_ghosts is not None and not isinstance(show_ghosts, bool):
        fail(location, "show_ghosts must be a boolean")
    board_aspect = task.get("board_aspect")
    if board_aspect is not None:
        try:
            aspect = float(board_aspect)
        except (TypeError, ValueError):
            fail(location, "board_aspect must be a number")
        else:
            if not 1.0 <= aspect <= 2.5:
                fail(location, "board_aspect must be between 1.0 and 2.5")
    explanation = task.get("explanation")
    if explanation is not None:
        if not isinstance(explanation, str):
            fail(location, "explanation must be a string")
        elif len(explanation) > 280:
            warn(location, "explanation is longer than 280 characters")


def validate_experiment(task: dict[str, Any], location: str) -> None:
    predict = task.get("predict_choices")
    explain = task.get("explain_choices")
    if not isinstance(predict, list) or not 2 <= len(predict) <= 4:
        fail(location, "experiment needs 2-4 predict_choices")
        return
    if not isinstance(explain, list) or not 2 <= len(explain) <= 4:
        fail(location, "experiment needs 2-4 explain_choices")
        return
    p_answer = str(task.get("predict_answer", ""))
    e_answer = str(task.get("explain_answer", ""))
    if p_answer not in [choice_value(c) for c in predict]:
        fail(location, "experiment predict_answer missing from choices")
    if e_answer not in [choice_value(c) for c in explain]:
        fail(location, "experiment explain_answer missing from choices")
    expected = f"{p_answer}|{e_answer}"
    if task.get("answer") != expected:
        fail(location, f"experiment answer must be '{expected}'")
    if not isinstance(task.get("observation"), str) or not task.get("observation").strip():
        fail(location, "experiment needs observation")


def validate_scenario(task: dict[str, Any], location: str) -> None:
    steps = task.get("steps")
    if not isinstance(steps, list) or not 2 <= len(steps) <= 4:
        fail(location, "scenario needs 2-4 steps")
        return
    answers: list[str] = []
    for index, step in enumerate(steps):
        if not isinstance(step, dict):
            fail(location, f"scenario step {index + 1} must be an object")
            continue
        if not isinstance(step.get("prompt"), str) or not step.get("prompt", "").strip():
            fail(location, f"scenario step {index + 1} needs a prompt")
        choices = step.get("choices")
        answer = step.get("answer")
        if not isinstance(choices, list) or not 2 <= len(choices) <= 3:
            fail(location, f"scenario step {index + 1} needs 2-3 choices")
            continue
        values = [choice_value(c) for c in choices]
        if str(answer) not in values:
            fail(location, f"scenario step {index + 1} answer missing from choices")
        answers.append(str(answer))
    expected = "|".join(answers)
    if task.get("answer") != expected:
        fail(location, f"scenario answer must be '{expected}'")


def validate_learn_quiz(task: dict[str, Any], location: str) -> None:
    info = task.get("info")
    info_text = info.strip() if isinstance(info, str) else ""
    raw_items = task.get("info_items")
    facts = [item.strip() for item in raw_items if isinstance(item, str) and item.strip()] if isinstance(raw_items, list) else []
    if not info_text and not facts:
        fail(location, "learn_quiz needs info or info_items")
    elif len(info_text) > 280:
        warn(location, "learn_quiz info is longer than 280 characters")
    if raw_items is not None and not isinstance(raw_items, list):
        fail(location, "learn_quiz info_items must be a list")
    validate_choices(task, location, "choice")


def validate_source_check(task: dict[str, Any], location: str) -> None:
    if not isinstance(task.get("claim"), str) or not task.get("claim").strip():
        fail(location, "source_check needs a claim")
    if not isinstance(task.get("source"), str) or not task.get("source").strip():
        fail(location, "source_check needs a source")
    criteria = task.get("criteria")
    if not isinstance(criteria, list) or not 2 <= len(criteria) <= 6:
        fail(location, "source_check needs 2-6 criteria")
        return
    ids: list[str] = []
    for index, criterion in enumerate(criteria):
        if not isinstance(criterion, dict) or not isinstance(criterion.get("id"), str) or not isinstance(criterion.get("label"), str):
            fail(location, f"source_check criterion {index + 1} needs id and label")
            continue
        ids.append(str(criterion["id"]))
    answer = str(task.get("answer", ""))
    parts = [part for part in answer.split("|") if part]
    if not parts:
        fail(location, "source_check answer is empty")
    for part in parts:
        if part not in ids:
            fail(location, f"source_check answer id '{part}' is invalid")
    if parts != sorted(parts):
        fail(location, "source_check answer ids must be sorted")
    marked = sorted(str(c["id"]) for c in criteria if isinstance(c, dict) and c.get("correct") is True)
    if marked and sorted(set(parts)) != marked:
        fail(location, f"source_check answer must list exactly the criteria marked correct ({'|'.join(marked)})")
    if len(set(parts)) != len(parts):
        fail(location, "source_check answer has duplicate ids")


def validate_order(task: dict[str, Any], location: str) -> None:
    tiles = task.get("tiles")
    if not isinstance(tiles, list) or not 2 <= len(tiles) <= 6:
        fail(location, "order tiles must be an array with 2-6 entries")
        return
    if any(not isinstance(tile, str) or not tile for tile in tiles):
        fail(location, "order tiles must be non-empty strings")
        return
    joiner = task.get("joiner")
    if not isinstance(joiner, str):
        fail(location, "order joiner must be a string")
        return
    answer = task.get("answer")
    if not isinstance(answer, str) or not answer:
        fail(location, "order without answer")
        return
    valid_answers = {joiner.join(permutation) for permutation in permutations(tiles)}
    if answer not in valid_answers:
        fail(location, "order answer is not formed by the tiles and joiner")


def validate_numpad(task: dict[str, Any], location: str, task_type: str) -> None:
    answer = task.get("answer")
    if not isinstance(answer, (str, int)) or not NUMERIC_RE.fullmatch(str(answer)):
        fail(location, "numpad answer must be a whole number with 1-6 digits")
        return
    if task_type != "visual_numpad":
        return
    icon = task.get("icon")
    if icon is not None:
        resolve_res_path(icon, location, "visual_numpad icon")
    left = as_int(task.get("left"))
    right = as_int(task.get("right", 0))
    operator = task.get("operator", "+")
    if left is None or left < 0:
        warn(location, "visual_numpad without a valid left group")
        return
    if right is None or right < 0:
        warn(location, "visual_numpad without a valid right group")
        return
    if not isinstance(operator, str) or operator not in {"+", "-", ""}:
        fail(location, f"visual_numpad has invalid operator {operator!r}")
        return
    expected = left
    if operator == "+":
        expected = left + right
    elif operator == "-":
        expected = left - right
    elif right != 0:
        fail(location, "visual_numpad with empty operator must have right=0")
        return
    if expected < 0:
        fail(location, "visual_numpad produces a negative result")
    elif int(answer) != expected:
        fail(location, f"visual_numpad answer {answer} does not match {expected}")


def parse_cell(value: Any, location: str, label: str) -> tuple[int, int] | None:
    if isinstance(value, dict):
        x = as_int(value.get("x"))
        y = as_int(value.get("y"))
    elif isinstance(value, list) and len(value) >= 2:
        x = as_int(value[0])
        y = as_int(value[1])
    else:
        fail(location, f"{label} is not a cell")
        return None
    if x is None or y is None:
        fail(location, f"{label} has non-integer coordinates")
        return None
    if not (0 <= x < GRID_SIZE and 0 <= y < GRID_SIZE):
        fail(location, f"{label} is outside the 5x5 grid: ({x},{y})")
        return None
    return x, y


def simulate_commands(
    start: tuple[int, int],
    facing: int,
    walls: set[tuple[int, int]],
    collectibles: set[tuple[int, int]],
    commands: list[dict[str, Any]],
) -> tuple[tuple[int, int], int, set[tuple[int, int]], bool]:
    cell = start
    collected: set[tuple[int, int]] = set()
    if cell in collectibles:
        collected.add(cell)
    for command in commands:
        kind = str(command.get("kind", ""))
        repeat = as_int(command.get("repeat", 1))
        if repeat is None or not 1 <= repeat <= 4:
            repeat = 1
        for _step in range(repeat):
            if kind == "forward":
                next_cell = (cell[0] + DIRECTIONS[facing][0], cell[1] + DIRECTIONS[facing][1])
                if not (0 <= next_cell[0] < GRID_SIZE and 0 <= next_cell[1] < GRID_SIZE):
                    return cell, facing, collected, False
                if next_cell in walls:
                    return cell, facing, collected, False
                cell = next_cell
                if cell in collectibles:
                    collected.add(cell)
            elif kind == "left":
                facing = (facing - 1) % 4
            elif kind == "right":
                facing = (facing + 1) % 4
            else:
                return cell, facing, collected, False
    return cell, facing, collected, True


def solve_code(
    start: tuple[int, int],
    facing: int,
    goal: tuple[int, int],
    walls: set[tuple[int, int]],
    collectibles: list[tuple[int, int]],
    limit: int,
    allow_repeats: bool,
) -> int | None:
    collectible_index = {cell: index for index, cell in enumerate(collectibles)}
    required = (1 << len(collectibles)) - 1
    start_mask = 0
    if start in collectible_index:
        start_mask |= 1 << collectible_index[start]
    start_state = (start[0], start[1], facing, start_mask)
    queue: deque[tuple[tuple[int, int, int, int], int]] = deque([(start_state, 0)])
    visited = {start_state}
    repeat_values = range(1, 5) if allow_repeats else range(1, 2)
    while queue:
        (x, y, current_facing, mask), cost = queue.popleft()
        if cost > limit:
            continue
        if (x, y) == goal and mask == required:
            return cost
        # Turn commands
        for next_facing in ((current_facing - 1) % 4, (current_facing + 1) % 4):
            state = (x, y, next_facing, mask)
            if state not in visited:
                visited.add(state)
                queue.append((state, cost + 1))
        # Forward commands (one command, up to four steps)
        for repeat in repeat_values:
            cx, cy, next_mask = x, y, mask
            valid = True
            for _step in range(repeat):
                nx = cx + DIRECTIONS[current_facing][0]
                ny = cy + DIRECTIONS[current_facing][1]
                if not (0 <= nx < GRID_SIZE and 0 <= ny < GRID_SIZE) or (nx, ny) in walls:
                    valid = False
                    break
                cx, cy = nx, ny
                if (cx, cy) in collectible_index:
                    next_mask |= 1 << collectible_index[(cx, cy)]
            if not valid:
                break
            state = (cx, cy, current_facing, next_mask)
            if state not in visited:
                visited.add(state)
                queue.append((state, cost + 1))
    return None


def code_reachable(start: tuple[int, int], goal: tuple[int, int], walls: set[tuple[int, int]]) -> bool:
    queue: deque[tuple[int, int]] = deque([start])
    seen: set[tuple[int, int]] = {start}
    while queue:
        x, y = queue.popleft()
        if (x, y) == goal:
            return True
        for dx, dy in DIRECTIONS:
            next_cell = (x + dx, y + dy)
            if not (0 <= next_cell[0] < GRID_SIZE and 0 <= next_cell[1] < GRID_SIZE):
                continue
            if next_cell in walls or next_cell in seen:
                continue
            seen.add(next_cell)
            queue.append(next_cell)
    return False


def validate_code_conditions(task: dict[str, Any], section: dict[str, Any], location: str, limit: int, mode: str, absolute: bool) -> None:
    """Aufgaben mit `until_goal`, `if` oder mehreren Gärten (`starts`)."""
    if mode not in {"move", "collect", "loop"}:
        fail(location, f"condition tasks must use move/collect/loop, not {mode}")
        return
    until_allowed = bool(task.get("until_goal", section.get("until_goal", False)))
    raw_conditions = task.get("conditions", section.get("conditions", []))
    conditions: list[str] = []
    if raw_conditions is not None and not isinstance(raw_conditions, list):
        fail(location, "conditions must be an array")
    elif isinstance(raw_conditions, list):
        for cond in raw_conditions:
            if str(cond) not in cm.CONDITIONS:
                fail(location, f"unknown condition '{cond}'")
            else:
                conditions.append(str(cond))
    raw_starts = task.get("starts")
    if raw_starts is not None:
        if not isinstance(raw_starts, list) or not 2 <= len(raw_starts) <= 4:
            fail(location, "starts must list 2-4 gardens")
            return
        for entry_index, entry in enumerate(raw_starts):
            entry_location = f"{location}:starts{entry_index + 1}"
            if not isinstance(entry, dict):
                fail(entry_location, "garden must be an object")
                return
            x, y = as_int(entry.get("x")), as_int(entry.get("y"))
            if x is None or y is None or not (0 <= x < cm.GRID_SIZE and 0 <= y < cm.GRID_SIZE):
                fail(entry_location, "garden start must be x/y inside the 5x5 grid")
                return
            if "facing" in entry and str(entry["facing"]).lower() not in cm.FACING_NAMES:
                fail(entry_location, f"invalid facing '{entry['facing']}'")
            goal_cell = parse_cell(entry.get("goal", task.get("goal")), entry_location, "goal")
            walls_value = entry.get("walls", task.get("walls", []))
            wall_cells = {parse_cell(cell, entry_location, "wall") for cell in walls_value} if isinstance(walls_value, list) else set()
            if (x, y) == goal_cell:
                fail(entry_location, "garden start equals goal")
            if (x, y) in wall_cells or goal_cell in wall_cells:
                fail(entry_location, "wall on start or goal")
        first = raw_starts[0]
        if isinstance(first, dict) and (as_int(first.get("x")), as_int(first.get("y"))) != (as_int((task.get("start") or {}).get("x")), as_int((task.get("start") or {}).get("y"))):
            fail(location, "start must equal the first garden")
    raw_solution = task.get("solution")
    if not isinstance(raw_solution, list) or not raw_solution:
        fail(location, "condition task needs a non-empty solution")
        return

    def check(raw_command: Any, command_location: str, in_loop: bool, in_branch: bool) -> bool:
        if not isinstance(raw_command, dict):
            fail(command_location, "command is not an object")
            return False
        kind = str(raw_command.get("kind", "")).lower()
        if kind == "until_goal":
            if in_loop or in_branch:
                fail(command_location, "until_goal cannot be nested")
                return False
            if not until_allowed:
                fail(command_location, "until_goal is not enabled for this task (until_goal: true)")
                return False
            body = raw_command.get("body")
            if not isinstance(body, list) or not body:
                fail(command_location, "until_goal needs a non-empty body")
                return False
            return all([check(inner, f"{command_location}.{index + 1}", True, False) for index, inner in enumerate(body)])
        if kind == "if":
            if in_branch:
                fail(command_location, "if cannot be nested in a branch")
                return False
            cond = str(raw_command.get("cond", "")).lower()
            if cond not in cm.CONDITIONS or (conditions and cond not in conditions):
                fail(command_location, f"condition '{cond}' is not allowed here")
                return False
            ok = True
            filled = 0
            for branch in ("then", "else"):
                branch_value = raw_command.get(branch, [])
                if not isinstance(branch_value, list) or len(branch_value) > 1:
                    fail(command_location, f"if/{branch} needs at most one command")
                    ok = False
                    continue
                filled += len(branch_value)
                for inner in branch_value:
                    ok = check(inner, f"{command_location}.{branch}", False, True) and ok
            if filled == 0:
                fail(command_location, "if needs a command in then or else")
                ok = False
            return ok
        if kind in cm.BASIC_KINDS:
            return True
        if kind == "go" and str(raw_command.get("dir", "")).lower() in cm.FACING_NAMES:
            return True
        fail(command_location, f"invalid command kind '{kind}' in a condition task")
        return False

    valid = all([check(command, f"{location}:solution{index + 1}", False, False) for index, command in enumerate(raw_solution)])
    if not valid:
        return
    solution = cm.normalize_program(raw_solution)
    if not cm.contains_condition(solution):
        fail(location, "condition task solution uses neither until_goal nor if")
    if cm.count_commands(solution) > limit:
        fail(location, f"solution has {cm.count_commands(solution)} commands, limit is {limit}")
    for garden_index, outcome in enumerate(cm.run_all(task, solution), 1):
        if not outcome["success"]:
            fail(location, f"solution does not reach the goal in garden {garden_index} ({outcome['reason'] or outcome['outcome']})")
    par = as_int(task.get("par"))
    if par is None or par != cm.count_commands(solution):
        fail(location, f"par must equal the solution size {cm.count_commands(solution)}, got {task.get('par')!r}")
    # Ohne Bedingungen darf es im Limit keine Lösung für alle Gärten geben.
    loops_value = task.get("loops", section.get("loops", True))
    if cm.solve_all(task, limit, bool(loops_value), absolute) is not None:
        fail(location, f"solvable without conditions within {limit} commands")
    if not isinstance(task.get("spoken"), str) or not task.get("spoken", "").strip():
        warn(location, "code task without spoken text")
    if not isinstance(task.get("hint"), str) or not task.get("hint", "").strip():
        warn(location, "code task without hint")


WINTER_KEYS = ("keys", "doors", "switches", "bridges", "fox_path")


def validate_code_winter(task: dict[str, Any], section: dict[str, Any], location: str, limit: int, mode: str,
                         start: tuple[int, int], goal: tuple[int, int], walls: set[tuple[int, int]],
                         water: set[tuple[int, int]], collectibles: list[tuple[int, int]]) -> None:
    """Aufgaben der Winter-Welt: Schlüssel/Tür, Schalter/Brücke, Eisfuchs, Warten."""
    if mode not in {"move", "collect"}:
        fail(location, f"winter tasks must use move/collect, not {mode}")
        return
    if str(task.get("world", section.get("world", "garden"))) != "winter":
        fail(location, "winter mechanics need world: winter")
    occupied: dict[tuple[int, int], str] = {start: "start", goal: "goal"}
    for cell in walls:
        occupied.setdefault(cell, "wall")
    for cell in water:
        occupied.setdefault(cell, "water")
    for cell in collectibles:
        occupied.setdefault(cell, "collectible")
    groups: dict[str, set[tuple[int, int]]] = {}
    for key in ("keys", "doors", "switches", "bridges"):
        raw_cells = task.get(key, [])
        cells: set[tuple[int, int]] = set()
        if not isinstance(raw_cells, list):
            fail(location, f"{key} must be an array")
            raw_cells = []
        for index, raw_cell in enumerate(raw_cells):
            cell = parse_cell(raw_cell, f"{location}:{key}{index + 1}", key)
            if cell is None:
                continue
            if cell in occupied:
                fail(location, f"{key} cell {cell} is already used by {occupied[cell]}")
            if cell in cells:
                fail(location, f"duplicate {key} cell {cell}")
            occupied[cell] = key
            cells.add(cell)
        groups[key] = cells
    if groups["doors"] and not groups["keys"]:
        fail(location, "doors need at least one key")
    if groups["keys"] and not groups["doors"]:
        fail(location, "keys need at least one door")
    if groups["bridges"] and not groups["switches"]:
        fail(location, "bridges need at least one switch")
    if groups["switches"] and not groups["bridges"]:
        fail(location, "switches need at least one bridge")
    fox_path: list[tuple[int, int]] = []
    raw_fox = task.get("fox_path", [])
    if raw_fox:
        if not isinstance(raw_fox, list) or len(raw_fox) < 2:
            fail(location, "fox_path needs at least two cells")
            raw_fox = []
        for index, raw_cell in enumerate(raw_fox):
            cell = parse_cell(raw_cell, f"{location}:fox{index + 1}", "fox")
            if cell is None:
                continue
            if cell in occupied and occupied[cell] not in ("key", "keys", "switches", "collectible"):
                fail(location, f"fox cell {cell} is blocked by {occupied[cell]}")
            fox_path.append(cell)
        for index, cell in enumerate(fox_path):
            following = fox_path[(index + 1) % len(fox_path)]
            if abs(cell[0] - following[0]) + abs(cell[1] - following[1]) != 1:
                fail(location, f"fox_path cells {cell} and {following} are not adjacent")
        if fox_path and fox_path[0] in (start, goal):
            fail(location, "the fox starts on Fill's start or goal")
    raw_solution = task.get("solution")
    if not isinstance(raw_solution, list) or not raw_solution:
        fail(location, "winter task needs a non-empty solution")
        return
    wait_allowed = bool(task.get("wait", section.get("wait", False)))
    allowed_kinds = set(cm.BASIC_KINDS) | ({cm.WAIT_KIND} if fox_path else set())

    def check(raw_command: Any, command_location: str, inside_block: bool) -> bool:
        if not isinstance(raw_command, dict):
            fail(command_location, "command is not an object")
            return False
        kind = str(raw_command.get("kind", "")).lower()
        if kind == "repeat":
            if inside_block:
                fail(command_location, "repeat blocks cannot be nested")
                return False
            body = raw_command.get("body")
            if not isinstance(body, list) or not body:
                fail(command_location, "repeat block needs a non-empty body")
                return False
            return all([check(inner, f"{command_location}.{index + 1}", True) for index, inner in enumerate(body)])
        if kind == cm.WAIT_KIND:
            if not fox_path:
                fail(command_location, "wait needs a fox_path in the task")
                return False
            if not wait_allowed:
                fail(command_location, "wait is not enabled for this section (wait: true)")
                return False
            return True
        if kind not in allowed_kinds:
            fail(command_location, f"invalid command kind '{kind}' in a winter task")
            return False
        return True

    if not all([check(command, f"{location}:solution{index + 1}", False) for index, command in enumerate(raw_solution)]):
        return
    solution = cm.normalize_program(raw_solution)
    code_task = cm.task_from_json(task)
    outcome = cm.run_program(code_task, solution)
    if not outcome["success"]:
        fail(location, f"solution does not reach the goal ({outcome['reason'] or outcome['outcome']})")
    total = cm.count_commands(solution)
    if total > limit:
        fail(location, f"solution has {total} commands, limit is {limit}")
    par = as_int(task.get("par"))
    if par is None or par != total:
        fail(location, f"par must equal the solution size {total}, got {task.get('par')!r}")
    elif not cm.contains_repeat(solution) and total > 1:
        shorter = cm.solve_winter(code_task, total - 1)
        if shorter is not None:
            fail(location, f"par {total} is not minimal: found {len(shorter)}")
    if fox_path and not any(command.get("kind") == cm.WAIT_KIND for command in solution):
        warn(location, "fox task whose solution never waits")
    if not isinstance(task.get("spoken"), str) or not task.get("spoken", "").strip():
        warn(location, "code task without spoken text")
    if not isinstance(task.get("hint"), str) or not task.get("hint", "").strip():
        warn(location, "code task without hint")


def validate_code(task: dict[str, Any], section: dict[str, Any], location: str) -> None:
    start = parse_cell(task.get("start"), location, "start")
    goal = parse_cell(task.get("goal"), location, "goal")
    if start is None or goal is None:
        return
    if start == goal:
        fail(location, "start and goal are identical")
        return
    facing_name = str(task.get("facing", "east")).lower()
    if facing_name not in FACINGS:
        fail(location, f"invalid facing '{facing_name}'")
        return
    facing = FACINGS[facing_name]
    walls: set[tuple[int, int]] = set()
    raw_walls = task.get("walls", [])
    if not isinstance(raw_walls, list):
        fail(location, "walls must be an array")
        raw_walls = []
    for wall_index, raw_wall in enumerate(raw_walls):
        cell = parse_cell(raw_wall, f"{location}:wall{wall_index + 1}", "wall")
        if cell is None:
            continue
        if cell in {start, goal}:
            fail(location, f"wall on start or goal: {cell}")
        if cell in walls:
            fail(location, f"duplicate wall: {cell}")
        walls.add(cell)
    collectibles: list[tuple[int, int]] = []
    raw_collectibles = task.get("collectibles", [])
    if not isinstance(raw_collectibles, list):
        fail(location, "collectibles must be an array")
        raw_collectibles = []
    for collectible_index, raw_collectible in enumerate(raw_collectibles):
        cell = parse_cell(raw_collectible, f"{location}:collectible{collectible_index + 1}", "collectible")
        if cell is None:
            continue
        if cell in {start, goal}:
            fail(location, f"collectible on start or goal: {cell}")
        if cell in walls:
            fail(location, f"collectible on a wall: {cell}")
        if cell in collectibles:
            fail(location, f"duplicate collectible: {cell}")
        collectibles.append(cell)
    mode = str(task.get("mode", section.get("mode", "move"))).lower()
    if mode not in CODE_MODES:
        fail(location, f"invalid code mode '{mode}'")
        mode = "move"
    if mode == "modify":
        mode = "debug"
    level = as_int(task.get("level", section.get("level", 1)))
    if level is None or not 1 <= level <= 5:
        fail(location, f"code level must be 1-5, got {task.get('level')!r}")
    max_commands = as_int(task.get("max_commands", 8))
    if max_commands is None or max_commands < 1:
        fail(location, "max_commands must be a positive integer")
        return
    limit = max_commands
    if max_commands > 20:
        warn(location, f"max_commands is {max_commands}; CodeRunner caps at 20")
        limit = 20

    def parse_special(raw_value: Any, label: str) -> set[tuple[int, int]]:
        result: set[tuple[int, int]] = set()
        if raw_value is None:
            return result
        if not isinstance(raw_value, list):
            fail(location, f"{label} must be an array")
            return result
        for special_index, raw_cell in enumerate(raw_value):
            special_cell = parse_cell(raw_cell, f"{location}:{label}{special_index + 1}", label)
            if special_cell is None:
                continue
            if special_cell in {start, goal}:
                fail(location, f"{label} on start or goal: {special_cell}")
            if special_cell in walls:
                fail(location, f"{label} on a wall: {special_cell}")
            if special_cell in collectibles:
                fail(location, f"{label} on a collectible: {special_cell}")
            if special_cell in result:
                fail(location, f"duplicate {label}: {special_cell}")
            result.add(special_cell)
        return result

    water = parse_special(task.get("water", []), "water")
    ice = parse_special(task.get("ice", []), "ice")
    jump_tiles = parse_special(task.get("jump", []), "jump")
    if water & ice:
        fail(location, f"water and ice overlap: {sorted(water & ice)}")
    if water & jump_tiles:
        fail(location, f"water and jump overlap: {sorted(water & jump_tiles)}")
    if ice & jump_tiles:
        fail(location, f"ice and jump overlap: {sorted(ice & jump_tiles)}")
    inventory_value = task.get("inventory", {})
    inventory: dict[str, int] = {"jump": 0, "ice": 0}
    if inventory_value is not None:
        if not isinstance(inventory_value, dict):
            fail(location, "inventory must be an object")
        else:
            for key in ("jump", "ice"):
                count = as_int(inventory_value.get(key, 0))
                if count is None or not 0 <= count <= 9:
                    fail(location, f"inventory.{key} must be 0-9")
                    count = 0
                inventory[key] = count
    has_specials = bool(water or ice or jump_tiles or inventory["jump"] or inventory["ice"])

    controls = str(task.get("controls", section.get("controls", "turn"))).lower()
    if controls not in ("turn", "absolute"):
        fail(location, f"controls must be 'turn' or 'absolute', got {controls!r}")
        controls = "turn"
    loops_value = task.get("loops", section.get("loops", True))
    if not isinstance(loops_value, bool):
        fail(location, "loops must be true or false")
        loops_value = True
    function_limit = as_int(task.get("function_limit", section.get("function_limit", 0)))
    if function_limit is None or not 0 <= function_limit <= 6:
        fail(location, "function_limit must be 0-6")
        function_limit = 0
    absolute = controls == "absolute"
    if any(task.get(key) for key in WINTER_KEYS):
        validate_code_winter(task, section, location, limit, mode, start, goal, walls, water, collectibles)
        return
    uses_conditions = bool(task.get("until_goal", section.get("until_goal", False))) or bool(task.get("conditions", section.get("conditions"))) or bool(task.get("starts"))
    if uses_conditions:
        if has_specials:
            fail(location, "condition tasks cannot use water/ice/jump stones")
            return
        validate_code_conditions(task, section, location, limit, mode, absolute)
        return

    def parse_program(raw_value: Any, label: str, allow_place: bool = False, allow_call: bool = False) -> list[dict[str, Any]]:
        """Prüft ein Programm streng und gibt die normalisierte Form zurück."""
        if not isinstance(raw_value, list):
            fail(location, f"{label} must be an array")
            return []

        def check(raw_command: Any, command_location: str, inside_block: bool) -> bool:
            if not isinstance(raw_command, dict):
                fail(command_location, "command is not an object")
                return False
            kind = str(raw_command.get("kind", "")).lower()
            if kind == "repeat":
                if inside_block:
                    fail(command_location, "repeat blocks cannot be nested")
                    return False
                times = as_int(raw_command.get("times", 2))
                if times is None or not cm.MIN_TIMES <= times <= cm.MAX_TIMES:
                    fail(command_location, f"repeat times must be {cm.MIN_TIMES}-{cm.MAX_TIMES}")
                body = raw_command.get("body")
                if not isinstance(body, list) or not body:
                    fail(command_location, "repeat block needs a non-empty body")
                    return False
                if len(body) > cm.MAX_BODY:
                    warn(command_location, f"repeat body has {len(body)} commands (editor supports any, solver {cm.MAX_BODY})")
                ok_inner = True
                for inner_index, inner in enumerate(body):
                    ok_inner = check(inner, f"{command_location}.{inner_index + 1}", True) and ok_inner
                return ok_inner
            if kind == "go":
                if str(raw_command.get("dir", "")).lower() not in cm.FACING_NAMES:
                    fail(command_location, "go needs dir east/south/west/north")
                    return False
            elif kind in cm.PLACE_KINDS:
                if not allow_place:
                    fail(command_location, f"{kind} needs a task with water/ice/jump stones")
                    return False
            elif kind == "call":
                if not allow_call or inside_block:
                    fail(command_location, "call is only allowed in the main program of function tasks")
                    return False
            elif kind not in cm.BASIC_KINDS:
                fail(command_location, f"invalid command kind '{kind}'")
                return False
            repeat = as_int(raw_command.get("repeat", 1))
            if repeat is None or not 1 <= repeat <= 4:
                fail(command_location, "command repeat must be 1-4")
                return False
            return True

        valid = True
        for command_index, raw_command in enumerate(raw_value):
            valid = check(raw_command, f"{location}:{label}{command_index + 1}", False) and valid
        return cm.normalize_program(raw_value) if valid else []

    function_body: list[dict[str, Any]] = []
    raw_function = task.get("function", section.get("function", []))
    if raw_function:
        function_body = parse_program(raw_function, "function")
    is_function_task = function_limit > 0 or bool(function_body)
    code_task = None
    try:
        code_task = cm.task_from_json(task)
        code_task.function = function_body
    except (KeyError, TypeError, ValueError, IndexError):
        fail(location, "could not build a code task for validation")
        return

    def run_ok(program: list[dict[str, Any]], function: list[dict[str, Any]] | None = None) -> dict[str, Any]:
        runner_task = cm.CodeTask(
            start=code_task.start, goal=code_task.goal, facing=code_task.facing, walls=code_task.walls,
            water=code_task.water, ice=code_task.ice, jump=code_task.jump, collectibles=code_task.collectibles,
            inventory=code_task.inventory, function=function if function is not None else code_task.function,
        )
        return cm.run_program(runner_task, program)

    raw_solution = task.get("solution")
    solution: list[dict[str, Any]] = []
    solution_function: list[dict[str, Any]] = []
    if has_specials:
        if mode not in {"move", "tap_path"}:
            fail(location, f"specials are only supported in move/tap_path, not {mode}")
        if not isinstance(raw_solution, list) or not raw_solution:
            fail(location, "special task needs a non-empty solution")
        elif mode == "tap_path":
            actions: list[dict[str, Any]] = []
            for action_index, raw_action in enumerate(raw_solution):
                action_location = f"{location}:solution{action_index + 1}"
                if not isinstance(raw_action, dict):
                    fail(action_location, "solution action must be an object")
                    continue
                action_kind = str(raw_action.get("action", "")).lower()
                if action_kind == "move":
                    target = parse_cell(raw_action.get("to"), action_location, "move target")
                    if target is not None:
                        actions.append({"action": "move", "to": target})
                elif action_kind in {"place_ice", "place_jump"}:
                    target = parse_cell(raw_action.get("at"), action_location, "place target")
                    if target is not None:
                        actions.append({"action": action_kind, "at": target})
                else:
                    fail(action_location, f"unknown special action '{action_kind}'")
            ok_solution, reason = special_tap_solution(
                start, goal, str(task.get("facing", "east")).lower(),
                walls, water, ice, jump_tiles, inventory, set(collectibles), actions,
            )
            if not ok_solution:
                fail(location, f"special solution does not reach the goal: {reason}")
        else:
            solution = parse_program(raw_solution, "solution", allow_place=True)
            if cm.count_commands(solution) > limit:
                fail(location, f"special solution has {cm.count_commands(solution)} commands, limit is {limit}")
            if solution and not run_ok(solution)["success"]:
                fail(location, f"special solution does not reach the goal: {run_ok(solution)['reason'] or run_ok(solution)['outcome']}")
    elif isinstance(raw_solution, list) and raw_solution and mode in {"move", "collect", "loop", "debug"}:
        solution = parse_program(raw_solution, "solution", allow_call=is_function_task)
        raw_solution_function = task.get("solution_function")
        if is_function_task:
            solution_function = parse_program(raw_solution_function, "solution_function")
        if solution:
            effective_function = solution_function if solution_function else code_task.function
            outcome = run_ok(solution, effective_function)
            if not outcome["success"]:
                fail(location, f"solution does not reach the goal ({outcome['reason'] or outcome['outcome']})")
            if cm.count_commands(solution) > limit:
                fail(location, f"solution has {cm.count_commands(solution)} commands, limit is {limit}")
            if is_function_task and cm.count_commands(solution_function) > max(function_limit, 1):
                fail(location, f"solution_function has {cm.count_commands(solution_function)} commands, function_limit is {function_limit}")
            if not loops_value and cm.contains_repeat(solution):
                fail(location, "solution uses a repeat block although loops are disabled")
            if absolute and any(command.get("kind") in cm.BASIC_KINDS for command in solution):
                fail(location, "solution uses forward/left/right in an absolute-controls task")
    if is_function_task and mode in {"move", "collect", "loop", "debug"} and not has_specials and not solution:
        fail(location, "function task needs a solution and solution_function")

    par = task.get("par")
    if par is not None:
        par_value = as_int(par)
        if par_value is None or par_value < 1:
            fail(location, "par must be a positive integer")
        elif not solution:
            fail(location, "par needs a solution")
        else:
            total = cm.count_commands(solution) + (cm.count_commands(solution_function) if is_function_task else 0)
            if par_value != total:
                fail(location, f"par {par_value} does not match solution size {total}")
            elif not has_specials and not is_function_task:
                # Es darf kein kürzeres Programm derselben Art geben.
                allow = cm.contains_repeat(solution) and loops_value
                shorter = cm.solve(code_task, par_value - 1, allow, absolute) if par_value > 1 else None
                if shorter is not None:
                    fail(location, f"par {par_value} is not minimal: found {cm.count_commands(shorter)}")

    initial_commands: list[dict[str, Any]] = []
    raw_initial = task.get("initial_commands", [])
    if raw_initial:
        initial_commands = parse_program(raw_initial, "initial", allow_place=has_specials, allow_call=is_function_task)

    if mode == "debug":
        if not initial_commands:
            fail(location, "debug task without initial_commands")
        elif cm.count_commands(initial_commands) > limit:
            fail(location, f"debug initial program has {cm.count_commands(initial_commands)} commands, limit is {limit}")
        elif run_ok(initial_commands)["success"]:
            fail(location, "debug initial_commands already solve the task")
    elif mode == "predict":
        if not initial_commands:
            fail(location, "predict task without initial_commands")
        elif cm.count_commands(initial_commands) > limit:
            fail(location, f"predict program has {cm.count_commands(initial_commands)} commands, limit is {limit}")
        choices = task.get("choices", [])
        if not isinstance(choices, list) or not 3 <= len(choices) <= 4:
            fail(location, "predict needs 3-4 choices")
        outcome = run_ok(initial_commands)["outcome"] if initial_commands else "Nicht am Ziel"
        values = [choice_value(choice) for choice in choices] if isinstance(choices, list) else []
        if str(task.get("answer")) != outcome:
            fail(location, f"predict answer must be '{outcome}'")
        if outcome not in values:
            fail(location, f"predict outcome '{outcome}' is not a choice")
    elif mode == "parsons":
        chips = parse_program(task.get("chips", []), "chip")
        program = parse_program(task.get("program", []), "program")
        if not chips or not program:
            fail(location, "parsons needs chips and program")
        if len(chips) > limit:
            fail(location, f"parsons has {len(chips)} chips, limit is {limit}")
        if program and (not run_ok(program)["success"]):
            fail(location, "parsons program does not solve the task")
        if cm.count_commands(program) > limit:
            fail(location, f"parsons program has {cm.count_commands(program)} commands, limit is {limit}")
        if sorted(cm.canonical([chip]) for chip in chips) != sorted(cm.canonical([command]) for command in program):
            fail(location, "parsons chips and program must contain the same commands")
    elif mode == "trace_path":
        path = task.get("path", [])
        if not isinstance(path, list) or len(path) < 2:
            fail(location, "trace_path needs at least two cells")
        else:
            cells = [parse_cell(cell, location, "path") for cell in path]
            cells = [cell for cell in cells if cell is not None]
            if not cells or tuple(cells[0]) != (start[0], start[1]):
                fail(location, "trace_path must start at start")
            if not cells or tuple(cells[-1]) != (goal[0], goal[1]):
                fail(location, "trace_path must end at goal")
            for previous, current in zip(cells, cells[1:]):
                if abs(previous[0] - current[0]) + abs(previous[1] - current[1]) != 1:
                    fail(location, "trace_path cells must be adjacent")
                if current in walls:
                    fail(location, "trace_path crosses a wall")
            if not set(collectibles).issubset(set(cells)):
                fail(location, "trace_path must visit every collectible")
    elif mode == "tap_path":
        if not code_reachable(start, goal, walls):
            fail(location, "tap_path goal is not reachable from start")
    elif initial_commands:
        warn(location, "initial_commands outside debug/predict mode are ignored by CodeRunner")

    if not has_specials and not is_function_task and mode in {"move", "collect", "loop", "debug"}:
        minimum = cm.solve(code_task, limit, loops_value, absolute)
        if minimum is None:
            fail(location, f"not solvable within {limit} commands")
    if not has_specials and not is_function_task and mode == "loop" and loops_value:
        no_loop = cm.solve(code_task, limit, False, absolute)
        if no_loop is not None:
            warn(location, f"loop task is solvable without loops ({cm.count_commands(no_loop)} <= {limit})")
    if is_function_task and mode in {"move", "collect", "loop"} and not has_specials:
        plain = cm.solve(code_task, limit, loops_value, absolute)
        if plain is not None:
            warn(location, "function task is solvable without the function")
    if not isinstance(task.get("spoken"), str) or not task.get("spoken", "").strip():
        warn(location, "code task without spoken text")
    if not isinstance(task.get("hint"), str) or not task.get("hint", "").strip():
        warn(location, "code task without hint")


def validate_code_map(location: str, tasks: list[Any]) -> None:
    """Jeder eingebaute Code-Abschnitt hat genau 10 feste Level (`map` 1–10, eindeutig)."""
    numbers: list[int] = []
    for task in tasks:
        if not isinstance(task, dict) or "map" not in task:
            continue
        number = as_int(task.get("map"))
        if number is None or not 1 <= number <= 10:
            fail(location, f"{task.get('id', '?')}: map must be 1-10, got {task.get('map')!r}")
            continue
        numbers.append(number)
    if sorted(numbers) != list(range(1, 11)):
        fail(location, f"code section needs exactly 10 levels numbered map 1-10, found {sorted(numbers)}")
        return
    # Die Level stehen in der Datei in aufsteigender Reihenfolge.
    ordered = [as_int(task.get("map")) for task in tasks if isinstance(task, dict) and "map" in task]
    if ordered != sorted(ordered):
        fail(location, "map numbers must ascend in file order")


def validate_picture_index() -> None:
    if not PICTURE_INDEX.is_file():
        return
    try:
        data = json.loads(PICTURE_INDEX.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        fail(display_path(PICTURE_INDEX), f"invalid JSON: {exc}")
        return
    seen: set[str] = set()

    def walk(value: Any, location: str) -> None:
        if isinstance(value, dict):
            if "article" in value and value.get("article") not in ("der", "die", "das"):
                fail(f"{location}.article", "picture article must be der/die/das")
            for key in ("de", "plural"):
                if isinstance(value.get(key), str) and value[key] and not value[key][0].isupper():
                    warn(f"{location}.{key}", "German noun should be capitalized")
            for key, child in value.items():
                walk(child, f"{location}.{key}")
        elif isinstance(value, list):
            for index, child in enumerate(value):
                walk(child, f"{location}[{index}]")
        elif isinstance(value, str) and value.startswith("res://"):
            if value in seen:
                return
            seen.add(value)
            resolve_res_path(value, location, "picture path")

    walk(data, display_path(PICTURE_INDEX))


def validate_duplicates() -> None:
    signature_seen: dict[tuple[str, str], str] = {}
    for path in sorted(LESSONS_DIR.glob("*.json")):
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        if not isinstance(data, dict):
            continue
        for section in data.get("sections", []):
            if not isinstance(section, dict):
                continue
            section_id = str(section.get("id", ""))
            for task in section.get("tasks", []):
                if not isinstance(task, dict):
                    continue
                if task.get("type") != "code":
                    signature = json.dumps(
                        {key: value for key, value in task.items() if key != "id"},
                        sort_keys=True,
                        ensure_ascii=False,
                    )
                    signature_key = (section_id, signature)
                    if signature_key in signature_seen:
                        stats["duplicate_signatures"] += 1
                    else:
                        signature_seen[signature_key] = str(task.get("id", "?"))
                answer = task.get("answer")
                prompt = task.get("prompt")
                if not isinstance(answer, str) or not isinstance(prompt, str):
                    continue
                key = (section_id, prompt.strip().lower(), answer.strip().lower())
                if task.get("type") == "source_check":
                    key += (str(task.get("claim", "")).strip().lower(), str(task.get("source", "")).strip().lower())
                location = f"{display_path(path)}:{section_id}:{task.get('id', '?')}"
                if key in duplicate_keys:
                    warn(location, f"duplicate prompt+answer (also {duplicate_keys[key]})")
                else:
                    duplicate_keys[key] = location


def effective_type_count(counter: Counter[str]) -> float:
    total = sum(counter.values())
    if total <= 0:
        return 0.0
    return 1.0 / sum((value / total) ** 2 for value in counter.values())


def print_type_report() -> None:
    total = sum(type_counts.values())
    print("\n=== Aufgabentyp-Report ===")
    for task_type, count in type_counts.most_common():
        print(f"{task_type:16s}{count:5d}  {count / total * 100:5.1f}%")
    unused = sorted(task_type for task_type in KNOWN_TASK_TYPES if type_counts[task_type] == 0)
    print("Statisch ungenutzt: " + (", ".join(unused) if unused else "keine"))
    print("Hinweis: FillMath erzeugt visual_numpad, visual_choice, drag_count, number_line,")
    print("         balance, bar_model, clock_set und money_pay zur Laufzeit.")
    print(f"Doppelte Task-Signaturen (ohne id): {stats['duplicate_signatures']}")
    print()
    for subject_id in sorted(type_by_subject):
        counter = type_by_subject[subject_id]
        subject_total = sum(counter.values())
        top3 = sum(value for _, value in counter.most_common(3))
        sections = [entry for entry in section_diversity if entry[0] == subject_id]
        mono = sum(1 for entry in sections if len(entry[3]) == 1)
        print(
            f"{subject_id:18s} Aufgaben={subject_total:4d}  Typen={len(counter):2d}  "
            f"effektiv={effective_type_count(counter):4.1f}  "
            f"Top3={top3 / subject_total * 100:5.1f}%  "
            f"mono={mono}/{len(sections)}"
        )


def main() -> int:
    if not LESSONS_DIR.is_dir():
        fail("data/lessons", "lesson directory missing")
    for path in sorted(LESSONS_DIR.glob("*.json")):
        stats["files"] += 1
        validate_file(path)
    validate_duplicates()
    validate_picture_index()
    for warning in choice_position_warnings:
        warnings.append(warning)
    for message in errors:
        print(f"ERROR {message}")
    for message in warnings:
        print(f"WARN  {message}")
    print(f"Checked {stats['files']} files, {stats['sections']} sections, {stats['tasks']} tasks "
          f"({stats['code']} code, {stats['choice']} choice/drag/audio, {stats['dictation']} dictation, "
          f"{stats['numpad']} numpad/visual, {stats['order']} order, {stats['size_tap']} size_tap).")
    print(f"{len(errors)} errors, {len(warnings)} warnings")
    if "--report" in sys.argv[1:]:
        print_type_report()
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
