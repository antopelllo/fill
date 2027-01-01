# Neuen Aufgabentyp hinzufügen

Kurze Checkliste, damit Generator, LessonShell, Content-Packs, Creator und
Prüfungen konsistent bleiben.

1. **Typ-Konfiguration:** Eintrag in `src/domain/tasks/TaskTypeConfig.gd`
   (`TASK_TYPES`, ggf. `TYPE_ORDER`) mit Label, Beschreibung, `default_prompt`,
   `fields` und `extras` ergänzen.
2. **Defaults/Validierung/Antwort:** Falls nötig `TaskDefaults.default_task`,
   `TaskValidator.validate` und `TaskAnswerCalculator.compute_answer` um den
   neuen Typ bzw. Sonderfälle erweitern. Fehlermeldungen bleiben deutsch und
   werden von `tools/check_task_domain.gd` (Golden) abgesichert.
3. **Lesson-UI:** Neue Handler-Klasse in `src/core_ui/lesson/handlers/`
   (Basis: `LessonTaskHandler`) anlegen oder eine bestehende Familie
   erweitern. Zuordnung in `src/core_ui/lesson/LessonTaskRegistry.gd`
   (`TYPE_FAMILY` und `METHOD_FAMILY`) eintragen. Handler greifen über
   `shell.` auf die LessonShell zu; die zugehörigen Fassadenmethoden in
   `LessonShell.gd` bleiben für Tools/Tests erhalten.
4. **Content-Packs/Creator:** `ContentPacks.SUPPORTED_TASK_TYPES` ergänzen
   (wird von `tools/export_task_types.gd` geprüft), danach
   `tools/export_task_types.gd` und `tools/generate_creator_task_types.py`
   ausführen. Bei Bedarf `tools/validate_lessons.py` und
   `tools/build_content_pack.py` nachziehen.
5. **Vorschau:** Darstellung in `src/parent_zone/task_generator/TaskPreviewPanel.gd`
   ergänzen (der Editor baut Felder automatisch aus der Typ-Konfiguration).
6. **Tests:** Golden-Snapshots nur nach bewusster Prüfung mit
   `-- --write-golden` aktualisieren (`check_task_domain.gd`,
   `check_lesson_logic.gd`). Danach `tools/run_checks.sh` vollständig laufen
   lassen; `check_internal_contract.py` schützt die Tool-Fassade.
