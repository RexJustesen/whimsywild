extends RefCounted

const INVALID: Vector2i = Vector2i(-1, -1)


class Context extends RefCounted:
	var items: ItemCatalog = ItemCatalog.new()
	var generators: GeneratorCatalog = GeneratorCatalog.new()
	var board: BoardState = BoardState.new()
	var rules: BoardRules
	var economy: EconomyState = EconomyState.new()
	var state: GeneratorState = GeneratorState.new()
	var ok: bool = false
	var error: String = ""

	func _init(cost: int = 0, cooldown: int = 0, placed: bool = true) -> void:
		if not items.load_from_file():
			error = items.error_message
			return
		var definition: Dictionary = {
			"id": "moonflower_generator", "display_name": "Moonflower Generator", "level": 1,
			"board_item_id": "moonflower_generator", "output_item_id": "moonflower_seed",
			"activation_cost": cost, "cooldown_seconds": cooldown
		}
		if not generators.load_definitions([definition], items):
			error = generators.error_message
			return
		rules = BoardRules.new(items, board)
		if not state.initialize(generators):
			error = state.error_message
			return
		if placed and not bool(state.place_on_board(board, items, generators).get("ok", false)):
			error = "could not place the generator"
			return
		ok = true


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_activation_adds_one_seed_and_keeps_the_generator(failures)
	tests_run += 1
	_test_full_board_blocks_without_mutation(failures)
	tests_run += 1
	_test_wrong_cell_inactive_and_unknown_generators_are_rejected(failures)
	tests_run += 1
	_test_cost_is_spent_exactly_once_and_only_on_success(failures)
	tests_run += 1
	_test_cooldown_blocks_until_it_elapses(failures)
	tests_run += 1
	_test_moved_generator_activates_from_its_new_cell(failures)
	tests_run += 1
	_test_placement_never_overwrites_an_item(failures)
	tests_run += 1
	_test_state_validation_and_round_trip(failures)
	tests_run += 1
	_test_check_board_detects_loss_and_duplication(failures)
	tests_run += 1
	_test_generators_for_dimension(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_generators_for_dimension(failures: Array[String]) -> void:
	var items: ItemCatalog = ItemCatalog.new()
	if not items.load_from_file():
		failures.append("generator dimensions: could not load items.")
		return
	var base: Dictionary = {
		"id": "moonflower_generator", "display_name": "Moonflower Generator", "level": 1,
		"board_item_id": "moonflower_generator", "output_item_id": "moonflower_seed"
	}
	var tagged: Dictionary = {
		"id": "lanternshroom_generator", "display_name": "Toadstool Ring", "level": 1, "dimension_id": "verdant_hollow",
		"board_item_id": "lanternshroom_generator", "output_item_id": "lanternshroom_spore"
	}
	var catalog: GeneratorCatalog = GeneratorCatalog.new()
	if not catalog.load_definitions([base, tagged], items):
		failures.append("generator dimensions: valid definitions were rejected: %s" % catalog.error_message)
		return
	if (
		catalog.generators_for_dimension("verdant_hollow") != ["lanternshroom_generator"]
		or not catalog.generators_for_dimension("cloudmere_isles").is_empty()
		or catalog.get_definition("moonflower_generator").get("dimension_id") != ""
		or catalog.get_definition("lanternshroom_generator").get("dimension_id") != "verdant_hollow"
		or catalog.default_generator_id() != "moonflower_generator"
	):
		failures.append("generator dimensions: generators_for_dimension must list only generators declaring that dimension.")
	var bad: Dictionary = base.duplicate(true)
	bad["dimension_id"] = "Not An Id"
	if catalog.load_definitions([bad], items):
		failures.append("generator dimensions: an invalid dimension_id was accepted.")


func _context(failures: Array[String], name: String, cost: int = 0, cooldown: int = 0, placed: bool = true) -> Context:
	var context: Context = Context.new(cost, cooldown, placed)
	if not context.ok:
		failures.append("%s: fixture failed: %s" % [name, context.error])
	return context


func _test_activation_adds_one_seed_and_keeps_the_generator(failures: Array[String]) -> void:
	var context: Context = _context(failures, "activation")
	if not context.ok:
		return
	if context.board.get_item_at(0, 0) != "moonflower_generator" or not context.state.active:
		failures.append("activation: the generator must start on the board in the first empty cell.")
	for expected_x: int in range(1, 5):
		var result: Dictionary = context.state.activate(context.generators, context.rules, context.economy)
		if (
			result.get("status") != "generated"
			or result.get("item_id") != "moonflower_seed"
			or result.get("position") != Vector2i(expected_x, 0)
			or result.get("generator_position") != Vector2i(0, 0)
		):
			failures.append("activation: activation %d did not add one seed at the next empty cell: %s" % [expected_x, str(result)])
			return
	if context.board.get_item_at(0, 0) != "moonflower_generator" or context.board.find_item_positions("moonflower_seed").size() != 4:
		failures.append("activation: four activations must leave the generator and exactly four seeds.")
	if context.economy.get_balance("bronze_marks") != 0 or context.state.remaining_cooldown_seconds != 0:
		failures.append("activation: the free generator must not spend marks or start a cooldown.")


func _test_full_board_blocks_without_mutation(failures: Array[String]) -> void:
	var context: Context = _context(failures, "full board")
	if not context.ok:
		return
	while context.rules.has_empty_cell():
		context.rules.produce_item("moonflower_seed")
	var before: Dictionary = context.board.to_data()
	var state_before: Dictionary = context.state.to_data()
	for _attempt: int in range(3):
		var result: Dictionary = context.state.activate(context.generators, context.rules, context.economy)
		if result.get("status") != "board_full":
			failures.append("full board: activation must report board_full, got %s." % str(result))
			return
	if context.board.to_data() != before or context.state.to_data() != state_before:
		failures.append("full board: a blocked activation must not change the board or generator state.")


func _test_wrong_cell_inactive_and_unknown_generators_are_rejected(failures: Array[String]) -> void:
	var context: Context = _context(failures, "rejections")
	if not context.ok:
		return
	context.rules.produce_item("moonflower_seed")
	var before: Dictionary = context.board.to_data()
	var wrong: Dictionary = context.state.activate(context.generators, context.rules, context.economy, Vector2i(1, 0))
	var empty_cell: Dictionary = context.state.activate(context.generators, context.rules, context.economy, Vector2i(4, 4))
	if wrong.get("status") != "rejected" or empty_cell.get("status") != "rejected" or context.board.to_data() != before:
		failures.append("rejections: tapping a non-generator cell must be rejected without mutation.")
	var unplaced: Context = _context(failures, "inactive", 0, 0, false)
	if unplaced.ok:
		var inactive: Dictionary = unplaced.state.activate(unplaced.generators, unplaced.rules, unplaced.economy)
		if inactive.get("status") != "rejected" or not unplaced.board.to_data().get("cells", []).is_empty():
			failures.append("rejections: an unplaced generator must not produce items.")
	var other_catalog: GeneratorCatalog = GeneratorCatalog.new()
	var other_definition: Dictionary = {
		"id": "different", "display_name": "Different", "level": 1,
		"board_item_id": "moonflower_generator", "output_item_id": "moonflower_seed"
	}
	other_catalog.load_definitions([other_definition], context.items)
	var unknown: Dictionary = context.state.activate(other_catalog, context.rules, context.economy)
	if unknown.get("status") != "rejected" or context.board.to_data() != before:
		failures.append("rejections: a generator missing from the catalog must be rejected without mutation.")


func _test_cost_is_spent_exactly_once_and_only_on_success(failures: Array[String]) -> void:
	var context: Context = _context(failures, "cost", 3)
	if not context.ok:
		return
	var before: Dictionary = context.board.to_data()
	var poor: Dictionary = context.state.activate(context.generators, context.rules, context.economy)
	if poor.get("status") != "rejected" or context.board.to_data() != before or context.economy.get_balance("bronze_marks") != 0:
		failures.append("cost: without funds the activation must be rejected and spend nothing.")
	context.economy.grant("bronze_marks", 7)
	var paid: Dictionary = context.state.activate(context.generators, context.rules, context.economy)
	if paid.get("status") != "generated" or context.economy.get_balance("bronze_marks") != 4:
		failures.append("cost: a funded activation must spend exactly the configured cost once.")
	while context.rules.has_empty_cell():
		context.rules.produce_item("moonflower_seed")
	var full_balance: int = context.economy.get_balance("bronze_marks")
	var blocked: Dictionary = context.state.activate(context.generators, context.rules, context.economy)
	if blocked.get("status") != "board_full" or context.economy.get_balance("bronze_marks") != full_balance:
		failures.append("cost: a full board must not spend the cost.")


func _test_cooldown_blocks_until_it_elapses(failures: Array[String]) -> void:
	var context: Context = _context(failures, "cooldown", 0, 10)
	if not context.ok:
		return
	var first: Dictionary = context.state.activate(context.generators, context.rules, context.economy)
	if first.get("status") != "generated" or context.state.remaining_cooldown_seconds != 10:
		failures.append("cooldown: activation must start the configured cooldown.")
	var before: Dictionary = context.board.to_data()
	var repeat: Dictionary = context.state.activate(context.generators, context.rules, context.economy)
	if repeat.get("status") != "rejected" or context.board.to_data() != before:
		failures.append("cooldown: a repeated tap during the cooldown must not produce an item.")
	context.state.advance_time(4.5)
	if context.state.remaining_cooldown_seconds != 6:
		failures.append("cooldown: 4.5 s must remove 4 whole seconds (got %d left)." % context.state.remaining_cooldown_seconds)
	context.state.advance_time(0.5)
	if context.state.remaining_cooldown_seconds != 5:
		failures.append("cooldown: leftover fractions must accumulate into whole seconds.")
	context.state.advance_time(60.0)
	if context.state.remaining_cooldown_seconds != 0:
		failures.append("cooldown: the countdown must stop at zero.")
	var again: Dictionary = context.state.activate(context.generators, context.rules, context.economy)
	if again.get("status") != "generated":
		failures.append("cooldown: the generator must work again after the cooldown elapses.")


func _test_moved_generator_activates_from_its_new_cell(failures: Array[String]) -> void:
	var context: Context = _context(failures, "moved generator")
	if not context.ok:
		return
	var moved: Dictionary = context.rules.drop(Vector2i(0, 0), Vector2i(3, 3))
	if moved.get("status") != "moved" or context.state.find_position(context.board, context.generators) != Vector2i(3, 3):
		failures.append("moved generator: the generator must be movable and found at its new cell.")
	var old_cell: Dictionary = context.state.activate(context.generators, context.rules, context.economy, Vector2i(0, 0))
	if old_cell.get("status") != "rejected":
		failures.append("moved generator: its old cell must no longer activate it.")
	var new_cell: Dictionary = context.state.activate(context.generators, context.rules, context.economy, Vector2i(3, 3))
	if new_cell.get("status") != "generated" or context.board.get_item_at(3, 3) != "moonflower_generator":
		failures.append("moved generator: the new cell must activate it and keep it in place.")


func _test_placement_never_overwrites_an_item(failures: Array[String]) -> void:
	var context: Context = _context(failures, "placement", 0, 0, false)
	if not context.ok:
		return
	while context.rules.has_empty_cell():
		context.rules.produce_item("moonflower_bloom")
	var before: Dictionary = context.board.to_data()
	var result: Dictionary = context.state.place_on_board(context.board, context.items, context.generators)
	if bool(result.get("ok", true)) or context.board.to_data() != before or context.state.active:
		failures.append("placement: a full board must reject placement without overwriting or activating.")
	var roomy: Context = _context(failures, "placement twice")
	if roomy.ok and bool(roomy.state.place_on_board(roomy.board, roomy.items, roomy.generators).get("ok", true)):
		failures.append("placement: placing an already active generator must be rejected.")


func _test_state_validation_and_round_trip(failures: Array[String]) -> void:
	var context: Context = _context(failures, "state data")
	if not context.ok:
		return
	var data: Dictionary = context.state.to_data()
	var copy: GeneratorState = GeneratorState.new()
	if not copy.load_data(JSON.parse_string(JSON.stringify(data)), context.generators) or copy.to_data() != data:
		failures.append("state data: generator state must survive a JSON round trip.")
	var invalid: Array = [
		null, [], {},
		{"generator_id": "moonflower_generator", "level": 1, "remaining_cooldown_seconds": 0},
		{"generator_id": "", "level": 1, "remaining_cooldown_seconds": 0, "active": true},
		{"generator_id": "nope", "level": 1, "remaining_cooldown_seconds": 0, "active": true},
		{"generator_id": "moonflower_generator", "level": 0, "remaining_cooldown_seconds": 0, "active": true},
		{"generator_id": "moonflower_generator", "level": 1.5, "remaining_cooldown_seconds": 0, "active": true},
		{"generator_id": "moonflower_generator", "level": 1, "remaining_cooldown_seconds": -1, "active": true},
		{"generator_id": "moonflower_generator", "level": 1, "remaining_cooldown_seconds": 0, "active": "yes"},
		{"generator_id": "moonflower_generator", "level": 1, "remaining_cooldown_seconds": 0, "active": true, "extra": 1}
	]
	for candidate: Variant in invalid:
		var probe: GeneratorState = GeneratorState.new()
		probe.load_data(data, context.generators)
		if probe.load_data(candidate, context.generators):
			failures.append("state data: load_data accepted %s." % str(candidate))
		elif probe.to_data() != data:
			failures.append("state data: a rejected load must not change the state (%s)." % str(candidate))


func _test_check_board_detects_loss_and_duplication(failures: Array[String]) -> void:
	var context: Context = _context(failures, "check board")
	if not context.ok:
		return
	if not context.state.check_board(context.board, context.items, context.generators).is_empty():
		failures.append("check board: a consistent board was reported as inconsistent.")
	context.board.remove_item_at(0, 0)
	if context.state.check_board(context.board, context.items, context.generators).is_empty():
		failures.append("check board: a missing generator must be detected.")
	context.board.set_item_at(0, 0, "moonflower_generator", context.items)
	context.board.set_item_at(1, 0, "moonflower_generator", context.items)
	if context.state.check_board(context.board, context.items, context.generators).is_empty():
		failures.append("check board: a duplicated generator must be detected.")
