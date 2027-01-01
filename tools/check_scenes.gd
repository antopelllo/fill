extends SceneTree

# Szenen-Rauchtest: lädt und instanziiert alle Hauptszenen einmal. Fängt
# fehlende Szenen, kaputte Skripte und Abstürze in _ready() ab.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-scenes godot --headless --path . \
#     --script res://tools/check_scenes.gd

const SCENES := [
	"res://main.tscn",
	"res://src/core_ui/HomeView.tscn",
	"res://src/core_ui/MainMenu.tscn",
	"res://src/core_ui/FuehrerscheinView.tscn",
	"res://src/core_ui/CertificateView.tscn",
	"res://src/core_ui/GradeSelector.tscn",
	"res://src/core_ui/ProfileSetup.tscn",
	"res://src/core_ui/MinigameCabinet.tscn",
	"res://src/core_ui/CreditsView.tscn",
	"res://src/core_ui/StickerAlbum.tscn",
	"res://src/core_ui/StickerUnlockView.tscn",
	"res://src/core_ui/ReviewRunner.tscn",
	"res://src/core_ui/LessonShell.tscn",
	"res://src/core_ui/MinigameHub.tscn",
	"res://src/core_ui/MinigameHubScreen.tscn",
	"res://src/core_ui/MyLessonsView.tscn",
	"res://src/core_ui/TaskPreviewOverlay.tscn",
	"res://src/parent_zone/ParentDashboard.tscn",
	"res://src/parent_zone/LearningReport.tscn",
	"res://src/parent_zone/PinDialog.tscn",
	"res://src/parent_zone/PinSetup.tscn",
	"res://src/parent_zone/ContentPacksView.tscn",
	"res://src/parent_zone/TaskGenerator.tscn",
	"res://src/parent_zone/PackEditorView.tscn",
	"res://src/subjects/fill_math/MathRunner.tscn",
	"res://src/subjects/fill_deutsch/DeutschRunner.tscn",
	"res://src/subjects/fill_english/EnglishRunner.tscn",
	"res://src/subjects/fill_code/CodeRunner.tscn",
	"res://src/subjects/fill_sachunterricht/SachunterrichtRunner.tscn",
	"res://src/subjects/fill_medienkompetenz/MedienkompetenzRunner.tscn",
	"res://src/minigames/fill_flight/FillFlight.tscn",
	"res://src/minigames/lemon_jump/LemonJump.tscn",
	"res://src/minigames/fill_catcher/FillCatcher.tscn",
]


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var checked := 0
	for path in SCENES:
		if not ResourceLoader.exists(path):
			errors.append("Szene fehlt: %s" % path)
			continue
		var packed := load(path) as PackedScene
		if packed == null:
			errors.append("Szene lädt nicht: %s" % path)
			continue
		var node := packed.instantiate()
		if node == null:
			errors.append("Szene instanziiert nicht: %s" % path)
			continue
		root.add_child(node)
		await process_frame
		if not node.is_inside_tree():
			errors.append("Szene hängt nicht im Baum: %s" % path)
		if path == "res://src/core_ui/HomeView.tscn":
			var stage := node.get("_stage") as Control
			if stage == null or stage.clip_contents:
				errors.append("HomeView: Die Bühne darf Falz und Spirale nicht clippen.")
			# „Mein Heft“: Karopapier, Doppelseite, Gartenfoto, Karteikarten.
			if not (node.get_node_or_null("Background") is HubDecor):
				errors.append("HomeView: Das Karopapier (Background, HubDecor) fehlt.")
			var notebook := stage.find_child("Notebook", true, false) if stage != null else null
			if not (notebook is HomeNotebook):
				errors.append("HomeView: Die Heft-Doppelseite (Notebook) fehlt.")
			var photo := stage.find_child("GardenPhoto", true, false) if stage != null else null
			if not (photo is HomeGardenPhoto):
				errors.append("HomeView: Das Gartenfoto (GardenPhoto) fehlt.")
			elif photo.texture == null or not photo.texture.resource_path.ends_with("home_bg_hand.webp"):
				errors.append("HomeView: Das Gartenfoto nutzt nicht den handgezeichneten Garten (home_bg_hand.webp).")
			for card_name in ["Continue", "Mathe", "Deutsch", "Englisch", "Code", "Sachunterricht", "Medien", "Wimmelwelt"]:
				# Die Karten dürfen im Editor auch umgehängt werden.
				if stage == null or not (stage.find_child("CardArt_" + card_name, true, false) is HomeCard):
					errors.append("HomeView: Karte CardArt_%s fehlt." % card_name)
			if node.get("_lessons_button") == null:
				errors.append("HomeView: Der Lektionen-Button in der oberen Leiste fehlt.")
			if node.get("_wimmel_button") == null:
				errors.append("HomeView: Die Wimmelwelt-Tür fehlt.")
			var tags: Dictionary = node.get("_name_tags")
			if tags == null or tags.size() < 6:
				errors.append("HomeView: Namensschilder an den Fächern fehlen.")
		node.queue_free()
		await process_frame
		checked += 1
	print("check_scenes: %d/%d Szenen geladen" % [checked, SCENES.size()])
	if errors.is_empty():
		print("check_scenes: OK")
		quit(0)
	else:
		for error in errors:
			printerr("check_scenes: " + error)
		quit(1)
