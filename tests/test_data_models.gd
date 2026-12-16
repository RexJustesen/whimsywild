extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_shipped_data_forms_the_moonflower_content(failures)
	tests_run += 1
	_test_item_catalog_supports_additional_chains(failures)
	tests_run += 1
	_test_item_catalog_rejects_broken_chains_and_generators(failures)
	tests_run += 1
	_test_generator_catalog_validation(failures)
	tests_run += 1
	_test_order_catalog_validation(failures)
	return {"tests_run": tests_run, "failures": failures}


func _item_catalog(failures: Array[String], name: String) -> ItemCatalog:
	var catalog: ItemCatalog = ItemCatalog.new()
	if not catalog.load_from_file():
		failures.append("%s: shipped item catalog failed to load: %s" % [name, catalog.error_message])
	return catalog


func _test_shipped_data_forms_the_moonflower_content(failures: Array[String]) -> void:
	var items: ItemCatalog = _item_catalog(failures, "shipped data")
	for item_id: String in ["moonflower_seed", "moonflower_sprout", "moonflower_bloom", "moonflower_generator"]:
		if not items.has_item(item_id):
			failures.append("shipped data: item '%s' is missing." % item_id)
	if (
		items.next_item_id("moonflower_seed") != "moonflower_sprout"
		or items.next_item_id("moonflower_sprout") != "moonflower_bloom"
		or items.next_item_id("moonflower_bloom") != ""
		or not items.is_generator("moonflower_generator")
		or items.can_merge("moonflower_generator")
		or items.can_merge("moonflower_bloom")
		or not items.can_merge("moonflower_seed")
	):
		failures.append("shipped data: the Moonflower chain and generator rules are wrong.")
	var generators: GeneratorCatalog = GeneratorCatalog.new()
	if not generators.load_from_file(items):
		failures.append("shipped data: generators.json failed: %s" % generators.error_message)
	else:
		var definition: Dictionary = generators.get_definition("moonflower_generator")
		if (
			definition.get("output_item_id") != "moonflower_seed"
			or definition.get("board_item_id") != "moonflower_generator"
			or definition.get("activation_cost") != 0
			or definition.get("cooldown_seconds") != 0
			or definition.get("level") != 1
		):
			failures.append("shipped data: the first generator must be free, have no cooldown, and output seeds.")
	var orders: OrderCatalog = OrderCatalog.new()
	if not orders.load_from_file(items):
		failures.append("shipped data: orders.json failed: %s" % orders.error_message)
	else:
		var order: Dictionary = orders.get_definition(orders.initial_order_id())
		if (
			order.get("required_items") != {"moonflower_bloom": 1}
			or order.get("reward_currency_id") != "bronze_marks"
			or order.get("reward_amount") != 4
		):
			failures.append("shipped data: the first request must be one bloom for 4 bronze marks.")
		var expected_chain: Array[Dictionary] = [
			{"id": "moonflower_first_request", "items": {"moonflower_bloom": 1}, "currency": "bronze_marks", "amount": 4, "next": "moonflower_second_request"},
			{"id": "moonflower_second_request", "items": {"moonflower_sprout": 2, "moonflower_bloom": 1}, "currency": "silver_marks", "amount": 3, "next": "moonflower_third_request"},
			{"id": "moonflower_third_request", "items": {"moonflower_bloom": 3}, "currency": "gold_marks", "amount": 1, "next": null}
		]
		for expected: Dictionary in expected_chain:
			var request: Dictionary = orders.get_definition(str(expected["id"]))
			if (
				request.get("required_items") != expected["items"]
				or request.get("reward_currency_id") != expected["currency"]
				or request.get("reward_amount") != expected["amount"]
				or request.get("replacement_order_id") != expected["next"]
				or request.get("requester_role") != "Visitor"
			):
				failures.append("shipped data: request '%s' does not match the bronze, silver, gold chain." % expected["id"])
		var nursery_first: Dictionary = orders.get_definition("nursery_first_request")
		if (
			orders.initial_order_id("nursery") != "nursery_first_request"
			or nursery_first.get("dimension_id") != "nursery"
			or nursery_first.get("requester_character_id") != "hortense_mossop"
			or nursery_first.get("required_items") != {"moonflower_bloom": 1}
			or nursery_first.get("reward_currency_id") != "bronze_marks"
			or nursery_first.get("reward_amount") != 4
			or nursery_first.get("replacement_order_id") != "nursery_second_request"
		):
			failures.append("shipped data: the Nursery must have its own first Hortense request and order chain.")


func _test_item_catalog_supports_additional_chains(failures: Array[String]) -> void:
	var definitions: Array[Dictionary] = FIXTURES.moonflower_definitions()
	definitions.append({"id": "pearl_1", "display_name": "Pearl", "tier": 1, "next_id": "pearl_2"})
	definitions.append({"id": "pearl_2", "display_name": "Polished Pearl", "tier": 2, "next_id": "pearl_3"})
	definitions.append({"id": "pearl_3", "display_name": "Pearl Crown", "tier": 3, "next_id": null})
	definitions.append({"id": "lantern_maker", "display_name": "Lantern Maker", "tier": 1, "next_id": null, "kind": "generator"})
	var catalog: ItemCatalog = ItemCatalog.new()
	if not catalog.load_definitions(definitions):
		failures.append("extra chains: a second chain and generator were rejected: %s" % catalog.error_message)
		return
	if catalog.next_item_id("pearl_1") != "pearl_2" or not catalog.is_generator("lantern_maker"):
		failures.append("extra chains: the second chain was not registered.")
	if catalog.get_all_definitions().size() != 7:
		failures.append("extra chains: every definition must be listed.")


func _test_item_catalog_rejects_broken_chains_and_generators(failures: Array[String]) -> void:
	var cases: Array[Dictionary] = [
		{"name": "two items advance into one", "extra": [{"id": "twin", "display_name": "Twin", "tier": 1, "next_id": "moonflower_sprout"}]},
		{"name": "generator with a next item", "extra": [{"id": "bad_gen", "display_name": "Bad", "tier": 1, "next_id": "moonflower_seed", "kind": "generator"}]},
		{"name": "item advancing into a generator", "extra": [
			{"id": "gen", "display_name": "Gen", "tier": 1, "next_id": null, "kind": "generator"},
			{"id": "to_gen", "display_name": "To Gen", "tier": 1, "next_id": "gen"}
		]},
		{"name": "chain not starting at tier 1", "extra": [{"id": "late", "display_name": "Late", "tier": 2, "next_id": null}]},
		{"name": "unsupported kind", "extra": [{"id": "odd", "display_name": "Odd", "tier": 1, "next_id": null, "kind": "weapon"}]},
		{"name": "self reference", "extra": [{"id": "loop", "display_name": "Loop", "tier": 1, "next_id": "loop"}]}
	]
	for scenario: Dictionary in cases:
		var definitions: Array[Dictionary] = FIXTURES.moonflower_definitions()
		for extra: Dictionary in scenario["extra"]:
			definitions.append(extra)
		var catalog: ItemCatalog = ItemCatalog.new()
		if catalog.load_definitions(definitions) or catalog.error_message.is_empty():
			failures.append("item catalog: '%s' must be rejected with an error." % scenario["name"])
		if not catalog.get_all_definitions().is_empty():
			failures.append("item catalog: a rejected load ('%s') must leave no partial definitions." % scenario["name"])
	var empty: ItemCatalog = ItemCatalog.new()
	if empty.load_definitions([]) or empty.load_definitions({}):
		failures.append("item catalog: empty or non-array definitions must be rejected.")


func _generator_definition() -> Dictionary:
	return {
		"id": "g1", "display_name": "G1", "level": 1,
		"board_item_id": "moonflower_generator", "output_item_id": "moonflower_seed",
		"activation_cost": 0, "cooldown_seconds": 0
	}


func _test_generator_catalog_validation(failures: Array[String]) -> void:
	var items: ItemCatalog = _item_catalog(failures, "generator catalog")
	var accepted: GeneratorCatalog = GeneratorCatalog.new()
	if not accepted.load_definitions([_generator_definition()], items) or accepted.default_generator_id() != "g1":
		failures.append("generator catalog: a valid definition was rejected: %s" % accepted.error_message)
	if accepted.generator_for_board_item("moonflower_generator") != "g1":
		failures.append("generator catalog: the board item must resolve to its generator.")
	var mutations: Array[Dictionary] = [
		{"name": "missing output", "erase": "output_item_id"},
		{"name": "unknown output", "set": {"output_item_id": "nope"}},
		{"name": "generator as output", "set": {"output_item_id": "moonflower_generator"}},
		{"name": "board item is not a generator", "set": {"board_item_id": "moonflower_seed"}},
		{"name": "unknown board item", "set": {"board_item_id": "nope"}},
		{"name": "zero level", "set": {"level": 0}},
		{"name": "fractional level", "set": {"level": 1.5}},
		{"name": "negative cost", "set": {"activation_cost": -1}},
		{"name": "negative cooldown", "set": {"cooldown_seconds": -1}},
		{"name": "huge cooldown", "set": {"cooldown_seconds": 1.0e100}},
		{"name": "blank name", "set": {"display_name": "  "}}
	]
	for mutation: Dictionary in mutations:
		var definition: Dictionary = _generator_definition()
		if mutation.has("erase"):
			definition.erase(str(mutation["erase"]))
		for key: String in mutation.get("set", {}):
			definition[key] = mutation["set"][key]
		var catalog: GeneratorCatalog = GeneratorCatalog.new()
		if catalog.load_definitions([definition], items) or catalog.error_message.is_empty():
			failures.append("generator catalog: '%s' must be rejected with an error." % mutation["name"])
	var duplicate: GeneratorCatalog = GeneratorCatalog.new()
	if duplicate.load_definitions([_generator_definition(), _generator_definition()], items):
		failures.append("generator catalog: duplicate IDs must be rejected.")
	var no_items: GeneratorCatalog = GeneratorCatalog.new()
	if no_items.load_definitions([_generator_definition()], null) or no_items.load_definitions([], items):
		failures.append("generator catalog: a missing item catalog or empty list must be rejected.")


func _order_definition() -> Dictionary:
	return {
		"id": "o1", "requester_role": "Visitor",
		"required_items": {"moonflower_bloom": 2},
		"reward_currency_id": "bronze_marks", "reward_amount": 7,
		"replacement_order_id": null
	}


func _test_order_catalog_validation(failures: Array[String]) -> void:
	var items: ItemCatalog = _item_catalog(failures, "order catalog")
	var accepted: OrderCatalog = OrderCatalog.new()
	if not accepted.load_definitions([_order_definition()], items) or accepted.initial_order_id() != "o1":
		failures.append("order catalog: a valid definition was rejected: %s" % accepted.error_message)
	var chained: OrderCatalog = OrderCatalog.new()
	var second: Dictionary = _order_definition()
	second["id"] = "o2"
	var first: Dictionary = _order_definition()
	first["replacement_order_id"] = "o2"
	if not chained.load_definitions([first, second], items):
		failures.append("order catalog: a replacement chain was rejected: %s" % chained.error_message)
	var loop_a: Dictionary = _order_definition()
	loop_a["replacement_order_id"] = "o2"
	var loop_b: Dictionary = _order_definition()
	loop_b["id"] = "o2"
	loop_b["replacement_order_id"] = "o1"
	if OrderCatalog.new().load_definitions([loop_a, loop_b], items):
		failures.append("order catalog: a replacement cycle must be rejected.")
	var mutations: Array[Dictionary] = [
		{"name": "missing reward", "erase": "reward_amount"},
		{"name": "zero reward", "set": {"reward_amount": 0}},
		{"name": "negative reward", "set": {"reward_amount": -4}},
		{"name": "fractional reward", "set": {"reward_amount": 2.5}},
		{"name": "unknown currency", "set": {"reward_currency_id": "premium_gems"}},
		{"name": "no required items", "set": {"required_items": {}}},
		{"name": "required items not an object", "set": {"required_items": ["moonflower_bloom"]}},
		{"name": "unknown required item", "set": {"required_items": {"nope": 1}}},
		{"name": "generator required", "set": {"required_items": {"moonflower_generator": 1}}},
		{"name": "zero quantity", "set": {"required_items": {"moonflower_bloom": 0}}},
		{"name": "fractional quantity", "set": {"required_items": {"moonflower_bloom": 1.5}}},
		{"name": "huge quantity", "set": {"required_items": {"moonflower_bloom": 1.0e100}}},
		{"name": "unknown replacement", "set": {"replacement_order_id": "nope"}},
		{"name": "self replacement", "set": {"replacement_order_id": "o1"}},
		{"name": "blank role", "set": {"requester_role": ""}}
	]
	for mutation: Dictionary in mutations:
		var definition: Dictionary = _order_definition()
		if mutation.has("erase"):
			definition.erase(str(mutation["erase"]))
		for key: String in mutation.get("set", {}):
			definition[key] = mutation["set"][key]
		var catalog: OrderCatalog = OrderCatalog.new()
		if catalog.load_definitions([definition], items) or catalog.error_message.is_empty():
			failures.append("order catalog: '%s' must be rejected with an error." % mutation["name"])
	if OrderCatalog.new().load_definitions([_order_definition(), _order_definition()], items):
		failures.append("order catalog: duplicate IDs must be rejected.")
