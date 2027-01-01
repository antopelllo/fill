class_name LessonTaskRegistry
extends RefCounted

## Zentrale Zuordnung von Aufgabentypen und Handler-Methoden zu den Familien.

const TYPE_FAMILY := {
	"audio": "choice",
	"balance": "math_tools",
	"bar_model": "math_tools",
	"choice": "choice",
	"clock_set": "math_tools",
	"color_choice": "choice",
	"dictation": "input",
	"drag": "drag_order",
	"drag_count": "drag_order",
	"experiment": "math_tools",
	"keyboard": "input",
	"learn_quiz": "choice",
	"match_pairs": "match_sort",
	"memory": "match_sort",
	"money_pay": "math_tools",
	"number_line": "drag_order",
	"numpad": "input",
	"order": "drag_order",
	"place_parts": "wimmel_place",
	"puzzle": "puzzle",
	"scenario": "math_tools",
	"scene_tap": "match_sort",
	"size_tap": "match_sort",
	"sort_bins": "match_sort",
	"source_check": "math_tools",
	"spot_error": "story_spot",
	"story": "story_spot",
	"tap_rhythm": "math_tools",
	"teach_fill": "choice",
	"trace": "math_tools",
	"visual_choice": "choice",
	"visual_numpad": "input",
	"wimmel": "wimmel_place"
}

const METHOD_FAMILY := {
	"_add_match_card": "match_sort",
	"_build_balance": "math_tools",
	"_build_bar_model": "math_tools",
	"_build_choice": "choice",
	"_build_clock_read": "puzzle",
	"_build_clock_set": "math_tools",
	"_build_color_choice": "choice",
	"_build_drag": "drag_order",
	"_build_drag_count": "drag_order",
	"_build_experiment": "math_tools",
	"_build_keyboard": "input",
	"_build_learn_quiz": "choice",
	"_build_match_pairs": "match_sort",
	"_build_missing_number": "puzzle",
	"_build_money_pay": "math_tools",
	"_build_number_house": "puzzle",
	"_build_number_line": "drag_order",
	"_build_numpad": "input",
	"_build_order": "drag_order",
	"_build_place_parts": "wimmel_place",
	"_build_puzzle": "puzzle",
	"_build_scenario": "math_tools",
	"_build_scene_tap": "match_sort",
	"_build_size_tap": "match_sort",
	"_build_sort_bins": "match_sort",
	"_build_sound_picture": "puzzle",
	"_build_source_check": "math_tools",
	"_build_spot_error": "story_spot",
	"_build_story": "story_spot",
	"_build_tap_rhythm": "math_tools",
	"_build_trace": "math_tools",
	"_build_visual_choice": "choice",
	"_build_visual_numpad": "input",
	"_build_wimmel": "wimmel_place",
	"_choice_color": "choice",
	"_choice_image": "choice",
	"_choice_label": "choice",
	"_choice_value": "choice",
	"_color_choice_color": "choice",
	"_contrast_text_color": "choice",
	"_find_unused_order_tile": "drag_order",
	"_finish_rhythm": "math_tools",
	"_first_empty_order_slot": "drag_order",
	"_format_cents": "math_tools",
	"_has_color_choices": "choice",
	"_has_image_choices": "choice",
	"_hide_match_card": "match_sort",
	"_make_choice_box": "choice",
	"_make_drag_box": "drag_order",
	"_make_icon_group": "choice",
	"_make_image_button": "choice",
	"_make_puzzle_blank_card": "puzzle",
	"_make_puzzle_numpad": "puzzle",
	"_make_swatch_button": "choice",
	"_make_visual_equation": "choice",
	"_on_balance_chip_pressed": "math_tools",
	"_on_balance_submit": "math_tools",
	"_on_balance_weight_pressed": "math_tools",
	"_on_bar_choice_pressed": "math_tools",
	"_on_color_choice_pressed": "choice",
	"_on_experiment_explain": "math_tools",
	"_on_experiment_predict": "math_tools",
	"_on_experiment_submit": "math_tools",
	"_on_match_card_pressed": "match_sort",
	"_on_money_chip_pressed": "math_tools",
	"_on_money_coin_pressed": "math_tools",
	"_on_number_line_changed": "drag_order",
	"_on_order_preview": "drag_order",
	"_on_order_slot_activated": "drag_order",
	"_on_order_slot_dropped": "drag_order",
	"_on_order_tile_pressed": "drag_order",
	"_on_placement_answer_changed": "wimmel_place",
	"_on_placement_piece_drag_finished": "wimmel_place",
	"_on_placement_piece_drag_started": "wimmel_place",
	"_on_placement_piece_freed": "wimmel_place",
	"_on_placement_piece_pressed": "wimmel_place",
	"_on_placement_piece_preview": "wimmel_place",
	"_on_placement_piece_used": "wimmel_place",
	"_on_placement_selection_changed": "wimmel_place",
	"_on_rhythm_tap": "math_tools",
	"_on_scenario_choice": "math_tools",
	"_on_scenario_continue": "math_tools",
	"_on_scene_item_pressed": "match_sort",
	"_on_size_tap_item": "match_sort",
	"_on_sort_bin_pressed": "match_sort",
	"_on_sort_placed_pressed": "match_sort",
	"_on_sort_tile_pressed": "match_sort",
	"_on_source_toggle": "math_tools",
	"_on_spot_fix_pressed": "story_spot",
	"_on_spot_token_pressed": "story_spot",
	"_on_story_card_pressed": "story_spot",
	"_on_story_choice": "story_spot",
	"_on_story_submit": "story_spot",
	"_on_trace_clear": "math_tools",
	"_on_trace_done": "math_tools",
	"_on_wimmel_back_requested": "wimmel_place",
	"_on_wimmel_completed": "wimmel_place",
	"_place_order_tile": "drag_order",
	"_refresh_story_choices": "story_spot",
	"_reset_money_paid": "math_tools",
	"_reveal_match_card": "match_sort",
	"_set_match_card_selected": "match_sort",
	"_show_scenario_step": "math_tools",
	"_size_tap_hit_rect": "match_sort",
	"_story_show_questions": "story_spot",
	"_update_balance_confirm": "math_tools",
	"_update_clock_face": "math_tools",
	"_update_experiment_ready": "math_tools",
	"_update_money_confirm": "math_tools",
	"_update_money_label": "math_tools",
	"_update_order_answer": "drag_order",
	"_update_sort_answer": "match_sort",
	"_update_spot_ready": "story_spot",
	"_update_story_cards": "story_spot"
}


static func create_handler(family: String, shell: Variant) -> LessonTaskHandler:
	var handler: LessonTaskHandler = null
	match family:
		"choice":
			handler = ChoiceFamilyHandler.new()
		"input":
			handler = InputFamilyHandler.new()
		"drag_order":
			handler = DragOrderFamilyHandler.new()
		"match_sort":
			handler = MatchSortFamilyHandler.new()
		"story_spot":
			handler = StorySpotFamilyHandler.new()
		"math_tools":
			handler = MathToolsFamilyHandler.new()
		"puzzle":
			handler = PuzzleFamilyHandler.new()
		"wimmel_place":
			handler = WimmelPlacementFamilyHandler.new()
	if handler != null:
		handler.setup(shell)
	return handler


static func handler_for_type(type_id: String, shell: Variant) -> LessonTaskHandler:
	var family := str(TYPE_FAMILY.get(type_id.to_lower(), "choice"))
	return create_handler(family, shell)


static func handler_for_method(method_name: String, cache: Dictionary, shell: Variant) -> LessonTaskHandler:
	var family := str(METHOD_FAMILY.get(method_name, ""))
	if family.is_empty():
		return null
	if not cache.has(family):
		cache[family] = create_handler(family, shell)
	return cache[family] as LessonTaskHandler
