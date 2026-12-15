extends RefCounted

const BOARD_RULES_PATH: String = "res://scripts/game/board_rules.gd"
const BOARD_STATE_PATH: String = "res://scripts/game/board_state.gd"
const CATALOG_PATH: String = "res://scripts/game/item_catalog.gd"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	var rules_script: Script = load(BOARD_RULES_PATH) as Script if ResourceLoader.exists(BOARD_RULES_PATH) else null
	var board_script: Script = load(BOARD_STATE_PATH) as Script if ResourceLoader.exists(BOARD_STATE_PATH) else null
	var catalog_script: Script = load(CATALOG_PATH) as Script if ResourceLoader.exists(CATALOG_PATH) else null

	tests_run += 1
	_test_generation_is_row_major(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_full_board_generation_is_non_mutating(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_move_preserves_single_occupancy(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_seed_pair_merges_at_target(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_sprout_pair_merges_at_target(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_mismatched_drop_is_rejected_without_mutation(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_terminal_pair_is_rejected_without_mutation(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_same_cell_drop_is_cancelled_without_mutation(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_supported_dimensions(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_unsupported_dimensions_are_rejected(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_four_seeds_complete_the_merge_chain(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_out_of_board_targets_are_rejected_without_mutation(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_one_hundred_valid_merges_advance_exactly_one_tier(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_one_hundred_invalid_merges_change_nothing(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_generator_moves_but_never_merges_or_discards(rules_script, board_script, catalog_script, failures)
	tests_run += 1
	_test_produce_item_rejects_unknown_and_generator_items(rules_script, board_script, catalog_script, failures)

	return {
		"tests_run": tests_run,
		"failures": failures
	}


func _test_out_of_board_targets_are_rejected_without_mutation(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "out-of-board drop")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	_place(board, "moonflower_seed", Vector2i(0, 0), failures, "out-of-board drop")
	var before: Dictionary = board.call("to_data")
	for target: Vector2i in [Vector2i(-1, 0), Vector2i(5, 0), Vector2i(0, 6), Vector2i(0, -1)]:
		var result: Dictionary = rules.call("drop", Vector2i(0, 0), target)
		if result.get("status") != "rejected" or board.call("to_data") != before:
			failures.append("out-of-board drop: target %s must be rejected without mutation." % str(target))
	var empty_source: Dictionary = rules.call("drop", Vector2i(2, 2), Vector2i(3, 3))
	if empty_source.get("status") != "rejected" or board.call("to_data") != before:
		failures.append("out-of-board drop: an empty source must be rejected without mutation.")


func _test_one_hundred_valid_merges_advance_exactly_one_tier(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var chain: Array[String] = ["moonflower_seed", "moonflower_sprout"]
	var next_ids: Array[String] = ["moonflower_sprout", "moonflower_bloom"]
	for case_index: int in range(100):
		var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "100 valid merges")
		if rules == null:
			return
		var board: Variant = rules.get("board")
		var tier: int = case_index % 2
		var source: Vector2i = Vector2i(case_index % 5, 1 + (case_index / 5) % 5)
		var target: Vector2i = Vector2i((case_index + 1) % 5, source.y)
		if source == target:
			target = Vector2i(source.x, source.y - 1)
		_place(board, chain[tier], source, failures, "100 valid merges")
		_place(board, chain[tier], target, failures, "100 valid merges")
		var result: Dictionary = rules.call("drop", source, target)
		var cells: Array = board.call("to_data").get("cells", [])
		if (
			result.get("status") != "merged"
			or cells.size() != 1
			or board.call("get_item_at", target.x, target.y) != next_ids[tier]
			or board.call("get_item_at", source.x, source.y) != ""
		):
			failures.append("100 valid merges: case %d did not yield exactly one next-tier item." % case_index)
			return


func _test_one_hundred_invalid_merges_change_nothing(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var item_ids: Array[String] = [
		"moonflower_seed", "moonflower_sprout", "moonflower_bloom", "moonflower_generator"
	]
	for case_index: int in range(100):
		var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "100 invalid merges")
		if rules == null:
			return
		var board: Variant = rules.get("board")
		var source_id: String = item_ids[case_index % 4]
		var target_id: String = item_ids[(case_index + 1 + (case_index / 4) % 3) % 4]
		if case_index % 8 == 0:
			target_id = source_id
			if source_id == "moonflower_seed" or source_id == "moonflower_sprout":
				source_id = "moonflower_bloom"
				target_id = "moonflower_bloom"
		_place(board, source_id, Vector2i(0, 0), failures, "100 invalid merges")
		_place(board, target_id, Vector2i(1, 0), failures, "100 invalid merges")
		var before: Dictionary = board.call("to_data")
		var result: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(1, 0))
		if result.get("status") != "rejected" or board.call("to_data") != before:
			failures.append(
				"100 invalid merges: case %d (%s onto %s) mutated the board or was accepted."
				% [case_index, source_id, target_id]
			)
			return


func _test_generator_moves_but_never_merges_or_discards(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "generator rules")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	_place(board, "moonflower_generator", Vector2i(0, 0), failures, "generator rules")
	var moved: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(2, 2))
	if moved.get("status") != "moved" or board.call("get_item_at", 2, 2) != "moonflower_generator":
		failures.append("generator rules: the generator must be movable like any board item.")
	var discarded: Dictionary = rules.call("discard", Vector2i(2, 2))
	if discarded.get("status") != "rejected" or board.call("get_item_at", 2, 2) != "moonflower_generator":
		failures.append("generator rules: the generator must not be discardable.")
	_place(board, "moonflower_seed", Vector2i(0, 0), failures, "generator rules")
	var before: Dictionary = board.call("to_data")
	var onto_generator: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(2, 2))
	if onto_generator.get("status") != "rejected" or board.call("to_data") != before:
		failures.append("generator rules: dropping an item onto the generator must be rejected.")


func _test_produce_item_rejects_unknown_and_generator_items(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "produce item")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	var before: Dictionary = board.call("to_data")
	for item_id: String in ["moonflower_unknown", "moonflower_generator", ""]:
		var result: Dictionary = rules.call("produce_item", item_id)
		if result.get("status") != "rejected" or board.call("to_data") != before:
			failures.append("produce item: '%s' must be rejected without mutation." % item_id)


func _test_generation_is_row_major(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "row-major generation")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	_place(board, "moonflower_sprout", Vector2i(0, 0), failures, "row-major generation")
	_place(board, "moonflower_bloom", Vector2i(1, 0), failures, "row-major generation")
	var result: Dictionary = rules.call("produce_item", "moonflower_seed")
	if result.get("status") != "generated" or result.get("position") != Vector2i(2, 0):
		failures.append("row-major generation: expected first seed at the first row-major empty cell.")
	if board.call("get_item_at", 2, 0) != "moonflower_seed":
		failures.append("row-major generation: generated item was not a Moonflower seed.")


func _test_full_board_generation_is_non_mutating(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "full-board generation")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	for y: int in range(board.get("height")):
		for x: int in range(board.get("width")):
			_place(board, "moonflower_seed", Vector2i(x, y), failures, "full-board generation")
	var before: Dictionary = board.call("to_data")
	var result: Dictionary = rules.call("produce_item", "moonflower_seed")
	if result.get("status") != "board_full" or board.call("to_data") != before:
		failures.append("full-board generation: a full board must report full without changing cells.")


func _test_move_preserves_single_occupancy(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "movement")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	_place(board, "moonflower_seed", Vector2i(0, 0), failures, "movement")
	var result: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(1, 0))
	if result.get("status") != "moved":
		failures.append("movement: expected an occupied source to move into an empty target.")
	if board.call("get_item_at", 0, 0) != "" or board.call("get_item_at", 1, 0) != "moonflower_seed":
		failures.append("movement: move did not clear the source and occupy exactly the target.")


func _test_seed_pair_merges_at_target(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "seed merge")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	_place(board, "moonflower_seed", Vector2i(0, 0), failures, "seed merge")
	_place(board, "moonflower_seed", Vector2i(1, 0), failures, "seed merge")
	var result: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(1, 0))
	if result.get("status") != "merged":
		failures.append("seed merge: matching seeds should merge successfully.")
	if board.call("get_item_at", 0, 0) != "" or board.call("get_item_at", 1, 0) != "moonflower_sprout":
		failures.append("seed merge: expected one sprout at the target and an empty source.")


func _test_sprout_pair_merges_at_target(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "sprout merge")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	_place(board, "moonflower_sprout", Vector2i(0, 0), failures, "sprout merge")
	_place(board, "moonflower_sprout", Vector2i(1, 0), failures, "sprout merge")
	var result: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(1, 0))
	if result.get("status") != "merged":
		failures.append("sprout merge: matching sprouts should merge successfully.")
	if board.call("get_item_at", 1, 0) != "moonflower_bloom" or board.call("get_item_at", 0, 0) != "":
		failures.append("sprout merge: expected one bloom at the target and an empty source.")


func _test_mismatched_drop_is_rejected_without_mutation(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "mismatched drop")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	_place(board, "moonflower_seed", Vector2i(0, 0), failures, "mismatched drop")
	_place(board, "moonflower_sprout", Vector2i(1, 0), failures, "mismatched drop")
	var before: Dictionary = board.call("to_data")
	var result: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(1, 0))
	if result.get("status") != "rejected" or board.call("to_data") != before:
		failures.append("mismatched drop: different tiers must be rejected without mutation.")


func _test_terminal_pair_is_rejected_without_mutation(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "terminal merge")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	_place(board, "moonflower_bloom", Vector2i(0, 0), failures, "terminal merge")
	_place(board, "moonflower_bloom", Vector2i(1, 0), failures, "terminal merge")
	var before: Dictionary = board.call("to_data")
	var result: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(1, 0))
	if result.get("status") != "rejected" or board.call("to_data") != before:
		failures.append("terminal merge: final-tier items must not merge or mutate.")


func _test_same_cell_drop_is_cancelled_without_mutation(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "same-cell drop")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	_place(board, "moonflower_seed", Vector2i(0, 0), failures, "same-cell drop")
	var before: Dictionary = board.call("to_data")
	var result: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(0, 0))
	if result.get("status") != "cancelled" or board.call("to_data") != before:
		failures.append("same-cell drop: release on the source must cancel without mutation.")


func _test_supported_dimensions(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "supported dimensions")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	for dimensions: Vector2i in [Vector2i(3, 3), Vector2i(6, 7)]:
		if not bool(board.call("configure", dimensions.x, dimensions.y)):
			failures.append("supported dimensions: rejected %d by %d." % [dimensions.x, dimensions.y])
			return
		if board.get("width") != dimensions.x or board.get("height") != dimensions.y:
			failures.append("supported dimensions: configured size was not retained.")
			return


func _test_unsupported_dimensions_are_rejected(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "unsupported dimensions")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	for dimensions: Vector2i in [Vector2i(2, 3), Vector2i(7, 3), Vector2i(3, 2), Vector2i(3, 8)]:
		if bool(board.call("configure", dimensions.x, dimensions.y)):
			failures.append("unsupported dimensions: accepted %d by %d." % [dimensions.x, dimensions.y])
			return
		if board.get("width") != 5 or board.get("height") != 6:
			failures.append("unsupported dimensions: rejected configuration changed the board.")
			return


func _test_four_seeds_complete_the_merge_chain(
	rules_script: Script, board_script: Script, catalog_script: Script, failures: Array[String]
) -> void:
	var rules: Variant = _new_rules(rules_script, board_script, catalog_script, failures, "four-seed merge loop")
	if rules == null:
		return
	var board: Variant = rules.get("board")
	for expected_x: int in range(4):
		var generated: Dictionary = rules.call("produce_item", "moonflower_seed")
		if generated.get("status") != "generated" or generated.get("position") != Vector2i(expected_x, 0):
			failures.append("four-seed merge loop: generator did not fill row-major seed cells.")
			return
	var first_merge: Dictionary = rules.call("drop", Vector2i(0, 0), Vector2i(1, 0))
	var second_merge: Dictionary = rules.call("drop", Vector2i(2, 0), Vector2i(3, 0))
	var final_merge: Dictionary = rules.call("drop", Vector2i(1, 0), Vector2i(3, 0))
	if (
		first_merge.get("status") != "merged"
		or second_merge.get("status") != "merged"
		or final_merge.get("status") != "merged"
		or board.call("get_item_at", 3, 0) != "moonflower_bloom"
	):
		failures.append("four-seed merge loop: four seeds should produce two sprouts and one bloom.")


func _new_rules(
	rules_script: Script,
	board_script: Script,
	catalog_script: Script,
	failures: Array[String],
	test_name: String
) -> Variant:
	if rules_script == null:
		failures.append("%s: BoardRules implementation is not present yet." % test_name)
		return null
	if board_script == null or catalog_script == null:
		failures.append("%s: BoardState and ItemCatalog dependencies are required." % test_name)
		return null
	var catalog: Variant = catalog_script.new()
	if not bool(catalog.call("load_from_file")):
		failures.append("%s: could not load catalog: %s" % [test_name, str(catalog.get("error_message"))])
		return null
	var board: Variant = board_script.new()
	var rules: Variant = rules_script.new(catalog, board)
	if rules.get("board") == null:
		failures.append("%s: BoardRules must expose its board state." % test_name)
		return null
	return rules


func _place(board: Variant, item_id: String, position: Vector2i, failures: Array[String], test_name: String) -> void:
	if not bool(board.call("set_item_at", position.x, position.y, item_id, _load_catalog())):
		failures.append("%s: could not place fixture item at %s." % [test_name, str(position)])


func _load_catalog() -> Variant:
	var catalog: Variant = (load(CATALOG_PATH) as Script).new()
	catalog.call("load_from_file")
	return catalog
