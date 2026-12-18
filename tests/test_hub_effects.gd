extends RefCounted

const FX: Script = preload("res://tests/support/world_fixtures.gd")

func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_effects_are_derived_from_installed_upgrades(failures)
	tests_run += 1
	_test_tray_uses_derived_capacity(failures)
	tests_run += 1
	_test_generator_produces_installed_bonus(failures)
	tests_run += 1
	_test_session_effect_boundaries(failures)
	return {"tests_run": tests_run, "failures": failures}


func _test_effects_are_derived_from_installed_upgrades(failures: Array[String]) -> void:
	var catalog: NurseryCatalog = _catalog()
	var none: Array[String] = []
	var installed: Array[String] = ["generator_upgrade", "tray_upgrade", "reception_upgrade"]
	if (
		HubEffects.tray_capacity(none, catalog) != 4
		or HubEffects.generator_extra_output("moonflower_generator", none, catalog) != 0
		or not HubEffects.released_order_chains(none, catalog).is_empty()
	):
		failures.append("hub effects: absent upgrades must not contribute effects.")
	if (
		HubEffects.tray_capacity(installed, catalog) != 6
		or HubEffects.generator_extra_output("moonflower_generator", installed, catalog) != 2
		or HubEffects.released_order_chains(installed, catalog) != ["reception_chain"]
	):
		failures.append("hub effects: installed upgrades must derive their declared effects.")


func _test_tray_uses_derived_capacity(failures: Array[String]) -> void:
	var capacity: int = HubEffects.tray_capacity(["tray_upgrade"], _catalog())
	var slots: Array[Dictionary] = []
	for _index: int in range(capacity):
		slots.append({"item_id": "moonflower_bloom", "origin_dimension_id": "nursery"})
	var tray: NurseryTrayState = NurseryTrayState.new()
	if not tray.load_data({"slots": slots}, capacity) or tray.slot_count != 6 or not tray.is_full():
		failures.append("hub effects: the derived six-slot tray should load and report full.")
		return
	if tray.add_item("moonflower_bloom", "nursery") or tray.slot_count != 6:
		failures.append("hub effects: the tray must reject a seventh item without mutation.")
	var base_capacity_tray: NurseryTrayState = NurseryTrayState.new()
	if base_capacity_tray.load_data({"slots": slots}, NurseryTrayState.TRAY_CAPACITY):
		failures.append("hub effects: a state beyond base capacity must not load without its upgrade.")


func _test_generator_produces_installed_bonus(failures: Array[String]) -> void:
	var items: ItemCatalog = ItemCatalog.new()
	var generators: GeneratorCatalog = GeneratorCatalog.new()
	if not items.load_from_file() or not generators.load_from_file(items):
		failures.append("hub effects: generator fixture catalogs could not load.")
		return
	var board: BoardState = BoardState.new()
	var state: GeneratorState = GeneratorState.new()
	if not state.initialize(generators):
		failures.append("hub effects: generator fixture could not initialize.")
		return
	if not bool(state.place_on_board(board, items, generators).get("ok", false)):
		failures.append("hub effects: generator fixture could not be placed.")
		return
	var rules: BoardRules = BoardRules.new(items, board)
	var economy: EconomyState = EconomyState.new()
	var extra: int = HubEffects.generator_extra_output(
		state.generator_id, ["generator_upgrade"], _catalog()
	)
	var result: Dictionary = state.activate(generators, rules, economy, Vector2i(-1, -1), extra)
	if (
		result.get("status") != "generated"
		or board.find_item_positions("moonflower_seed").size() != 3
		or (result.get("additional_positions", []) as Array).size() != 2
	):
		failures.append("hub effects: a level-two generator bonus should add two outputs per activation.")


func _test_session_effect_boundaries(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_effect_boundaries", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		if session.tray_capacity() != 4:
			errors.append("base tray capacity must be 4")
		var nursery: NurseryState = session.get("_nursery") as NurseryState
		var data: Dictionary = nursery.to_data()
		data["installed_upgrade_ids"] = ["sort_the_seed_storage", "expand_the_seed_storage"]
		data["completed_upgrade_ids"] = ["sort_the_seed_storage", "expand_the_seed_storage"]
		if not nursery.load_data(data):
			errors.append("could not stage tray upgrades")
		elif session.tray_capacity() != 8:
			errors.append("two tray upgrades must produce the 8-slot boundary")
		var greenhouse: Dictionary = session.area_sheet("nursery", "greenhouse")
		if greenhouse.get("state") != "neglected" or greenhouse.get("next_upgrade_id") != "mend_the_greenhouse":
			errors.append("greenhouse level one must be the next feature level")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub effect boundaries: " + "; ".join(errors))


func _catalog() -> NurseryCatalog:
	var catalog: NurseryCatalog = NurseryCatalog.new()
	catalog.load_definitions([
		_upgrade("generator_upgrade", [
			{"type": "generator_extra_output", "generator_id": "moonflower_generator", "extra": 2}
		]),
		_upgrade("tray_upgrade", [{"type": "tray_capacity", "slots": 2}]),
		_upgrade("reception_upgrade", [{"type": "unlock_orders", "chain_id": "reception_chain"}])
	])
	return catalog


func _upgrade(id: String, effects: Array) -> Dictionary:
	return {
		"id": id,
		"display_name": id.capitalize(),
		"mark_requirements": {},
		"visual_asset_state_id": "courtyard_neglected",
		"hub_id": "nursery",
		"area_id": id,
		"feature_id": id,
		"feature_level": 1,
		"piece_state_id": "restored",
		"effect_text": "The feature changes how the nursery works.",
		"effects": effects
	}
