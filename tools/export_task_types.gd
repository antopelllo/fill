extends SceneTree

## Exportiert die Typdefinitionen aus TaskGenerator als gemeinsame JSON-Datei.
##
## Aufruf:
##   godot --headless --path . --script res://tools/export_task_types.gd
##
## Die JSON-Datei ist die Quelle für den HTML-Creator
## (creator/task_types.js) und wird von tools/check_task_types.py geprüft.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var script: Script = load("res://src/parent_zone/TaskGenerator.gd") as Script
	if script == null:
		printerr("export_task_types: TaskGenerator.gd lädt nicht.")
		quit(1)
		return
	var constants := script.get_script_constant_map()
	var types_value: Variant = constants.get("TASK_TYPES", {})
	var order_value: Variant = constants.get("TYPE_ORDER", [])
	if not (types_value is Dictionary) or not (order_value is Array):
		printerr("export_task_types: TASK_TYPES/TYPE_ORDER fehlen.")
		quit(1)
		return
	var content_script: Script = load("res://src/autoload/ContentPacks.gd") as Script
	if content_script != null:
		var content_constants := content_script.get_script_constant_map()
		var supported_value: Variant = content_constants.get("SUPPORTED_TASK_TYPES", [])
		if supported_value is Array:
			var supported: Array = supported_value as Array
			for type_id in (types_value as Dictionary).keys():
				if not supported.has(str(type_id)):
					printerr("export_task_types: ContentPacks.SUPPORTED_TASK_TYPES fehlt der Typ " + str(type_id))
					quit(1)
					return
	var payload := {
		"format": "fill.tasktypes",
		"format_version": 1,
		"order": order_value,
		"types": types_value
	}
	var path := "res://data/task_types.json"
	var serialized := JSON.stringify(payload, "\t", false) + "\n"
	var check_only := OS.get_cmdline_user_args().has("--check")
	if check_only:
		var existing := FileAccess.get_file_as_string(path)
		if existing != serialized:
			printerr("export_task_types: data/task_types.json ist nicht aktuell. Bitte tools/export_task_types.gd ausführen.")
			quit(1)
			return
		print("export_task_types: %d Typen aktuell." % (types_value as Dictionary).size())
		quit(0)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		printerr("export_task_types: Datei kann nicht geschrieben werden: " + path)
		quit(1)
		return
	file.store_string(serialized)
	file.flush()
	file.close()
	print("export_task_types: %d Typen -> %s" % [(types_value as Dictionary).size(), path])
	quit(0)
