extends RefCounted
class_name WorldActions

# Staged world-level gameplay actions: travel, nursery upgrades, story scenes, and the outbound
# crate. Every method changes only the state objects it is handed, so GameSession passes cloned
# staging copies and discards them unless the returned status is accepted.

const INVALID_CELL: Vector2i = Vector2i(-1, -1)
const NO_SCENE: String = ""

var _content: ContentRegistry
var _items: ItemCatalog
var _generators: GeneratorCatalog
var _orders: OrderCatalog


func configure(
	content: ContentRegistry, items: ItemCatalog, generators: GeneratorCatalog, orders: OrderCatalog
) -> void:
	_content = content
	_items = items
	_generators = generators
	_orders = orders


# A new board, generator, and order chain for a dimension that has not been entered. The
# generator and (when the item catalog has one) the outbound crate are placed on the board.
func fresh_slice(dimension_id: String) -> Dictionary:
	if dimension_id == WorldState.DEFAULT_HUB_ID:
		var nursery_board: BoardState = BoardState.new()
		if not nursery_board.configure(6, 7): return _slice_failure(nursery_board.error_message)
		var nursery_generator: GeneratorState = GeneratorState.new()
		if not nursery_generator.load_data({
			"generator_id": "moonflower_generator", "level": 1,
			"remaining_cooldown_seconds": 0, "active": false
		}, _generators):
			return _slice_failure(nursery_generator.error_message)
		var nursery_placement: Dictionary = nursery_generator.place_on_board(nursery_board, _items, _generators)
		if not bool(nursery_placement.get("ok", false)):
			return _slice_failure(str(nursery_placement.get("error", "")))
		var nursery_crate_id: String = _items.crate_item_id()
		if not nursery_crate_id.is_empty():
			var crate_position: Vector2i = nursery_board.first_empty_position()
			if crate_position == INVALID_CELL or not nursery_board.set_item_at(crate_position.x, crate_position.y, nursery_crate_id, _items):
				return _slice_failure("The outbound crate could not be placed on the Nursery board.")
		var nursery_order_id: String = _orders.initial_order_id(WorldState.DEFAULT_HUB_ID)
		if nursery_order_id.is_empty():
			return _slice_failure("The Nursery has no initial order.")
		var nursery_orders: OrderState = OrderState.new()
		if not nursery_orders.load_data({
			"active_order_id": nursery_order_id, "completed_order_ids": []
		}, _orders):
			return _slice_failure(nursery_orders.error_message)
		return {"ok": true, "board": nursery_board, "generator": nursery_generator, "orders": nursery_orders, "error": ""}
	var definition: Dictionary = _content.dimensions.get_definition(dimension_id)
	if definition.is_empty():
		return _slice_failure("Dimension '%s' is not defined." % dimension_id)
	var board: BoardState = BoardState.new()
	if not board.configure(int(definition["board_width"]), int(definition["board_height"])):
		return _slice_failure(board.error_message)
	var generator_id: String = _generator_id_for(dimension_id, definition)
	var generator_definition: Dictionary = _generators.get_definition(generator_id)
	if generator_definition.is_empty():
		return _slice_failure("Dimension '%s' has no usable generator." % dimension_id)
	if not _content.exclusivity.allows_on_board(str(generator_definition["board_item_id"]), dimension_id):
		return _slice_failure("Dimension '%s' has no generator native to it." % dimension_id)
	var generator: GeneratorState = GeneratorState.new()
	if not generator.load_data({
		"generator_id": generator_id, "level": int(generator_definition["level"]),
		"remaining_cooldown_seconds": 0, "active": false
	}, _generators):
		return _slice_failure(generator.error_message)
	var placement: Dictionary = generator.place_on_board(board, _items, _generators)
	if not bool(placement.get("ok", false)):
		return _slice_failure(str(placement.get("error", "")))
	var crate_id: String = _items.crate_item_id()
	if not crate_id.is_empty():
		var crate_position: Vector2i = board.first_empty_position()
		if crate_position == INVALID_CELL or not board.set_item_at(crate_position.x, crate_position.y, crate_id, _items):
			return _slice_failure("The outbound crate could not be placed on the '%s' board." % dimension_id)
	var order_id: String = _orders.initial_order_id(dimension_id)
	var orders: OrderState = OrderState.new()
	if not orders.load_data({
		"active_order_id": null if order_id.is_empty() else order_id, "completed_order_ids": []
	}, _orders):
		return _slice_failure(orders.error_message)
	return {"ok": true, "board": board, "generator": generator, "orders": orders, "error": ""}


# Travel to an unlocked dimension. A first visit creates the slice; later visits only change which
# slice is active, so the saved board comes back exactly as it was left.
func switch_dimension(world: WorldState, dimension_id: String) -> Dictionary:
	if dimension_id == WorldState.DEFAULT_HUB_ID:
		if dimension_id == world.active_dimension_id:
			return _result("cancelled", "You are already in the Nursery.")
		if not world.is_unlocked(dimension_id):
			return _result("locked", "The Nursery is still locked.")
		var nursery_first_visit: bool = not world.has_dimension(dimension_id)
		if nursery_first_visit:
			var slice: Dictionary = fresh_slice(dimension_id)
			if not bool(slice["ok"]):
				return _result("invalid", str(slice["error"]))
			if not world.enter_dimension(dimension_id, slice["board"], slice["generator"], slice["orders"]):
				return _result("invalid", world.error_message)
		elif not world.activate_dimension(dimension_id):
			return _result("invalid", world.error_message)
		var nursery_result: Dictionary = _result("switched", "Returned to the Nursery.")
		nursery_result["dimension_id"] = dimension_id
		nursery_result["first_visit"] = nursery_first_visit
		return nursery_result
	if not _content.dimensions.has_dimension(dimension_id):
		return _result("rejected", "That dimension does not exist: '%s'." % dimension_id)
	var name: String = str(_content.dimensions.get_definition(dimension_id)["display_name"])
	if dimension_id == world.active_dimension_id:
		return _result("cancelled", "You are already in %s." % name)
	if not world.is_unlocked(dimension_id):
		return _result("locked", "%s is still locked." % name)
	var first_visit: bool = not world.has_dimension(dimension_id)
	if first_visit:
		var slice: Dictionary = fresh_slice(dimension_id)
		if not bool(slice["ok"]):
			return _result("invalid", str(slice["error"]))
		if not world.enter_dimension(dimension_id, slice["board"], slice["generator"], slice["orders"]):
			return _result("invalid", world.error_message)
	elif not world.activate_dimension(dimension_id):
		return _result("invalid", world.error_message)
	var result: Dictionary = _result("switched", "Travelled to %s." % name)
	result["dimension_id"] = dimension_id
	result["first_visit"] = first_visit
	return result


# {"ok", "reason_code", "reason", "missing_marks", "missing_prerequisites"}; state is a
# WorldProgress state Dictionary.
func check_install(upgrade_id: String, state: Dictionary) -> Dictionary:
	var definition: Dictionary = _content.nursery.get_definition(upgrade_id)
	if definition.is_empty():
		return _install_check(false, "unknown_upgrade", "That upgrade does not exist: '%s'." % upgrade_id)
	var name: String = str(definition["display_name"])
	if (state["nursery"]["installed_upgrade_ids"] as Array).has(upgrade_id):
		return _install_check(false, "already_installed", "%s is already installed." % name)
	var missing_prerequisites: Array[String] = WorldProgress.missing_prerequisites(
		_content, definition["prerequisites"], state
	)
	if not missing_prerequisites.is_empty():
		var locked: Dictionary = _install_check(false, "locked", "; ".join(missing_prerequisites))
		locked["missing_prerequisites"] = missing_prerequisites
		return locked
	var missing_marks: Dictionary = {}
	var requirements: Dictionary = definition["mark_requirements"]
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		var shortfall: int = int(requirements.get(currency_id, 0)) - int((state["balances"] as Dictionary).get(currency_id, 0))
		if shortfall > 0:
			missing_marks[currency_id] = shortfall
	if not missing_marks.is_empty():
		var parts: Array[String] = []
		for currency_id: String in missing_marks:
			parts.append("%d more %s" % [int(missing_marks[currency_id]), EconomyState.display_name(currency_id)])
		var short: Dictionary = _install_check(false, "insufficient_marks", "Needs %s." % ", ".join(parts))
		short["missing_marks"] = missing_marks
		return short
	return _install_check(true, "", "")


# Spends exactly the upgrade's mark_requirements and records it. advance_stage effects raise
# the nursery stage (never lower it) within the NurseryState range.
func install_upgrade(upgrade_id: String, state: Dictionary, nursery: NurseryState, economy: EconomyState) -> Dictionary:
	var check: Dictionary = check_install(upgrade_id, state)
	if not bool(check["ok"]):
		var status: String = "rejected" if check["reason_code"] in ["unknown_upgrade", "already_installed"] else str(check["reason_code"])
		return _result(status, str(check["reason"]))
	var definition: Dictionary = _content.nursery.get_definition(upgrade_id)
	var spent: Dictionary = {}
	var requirements: Dictionary = definition["mark_requirements"]
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		var amount: int = int(requirements.get(currency_id, 0))
		if amount > 0:
			if not economy.spend(currency_id, amount):
				return _result("invalid", economy.error_message)
			spent[currency_id] = amount
	var data: Dictionary = nursery.to_data()
	(data["installed_upgrade_ids"] as Array).append(upgrade_id)
	(data["completed_upgrade_ids"] as Array).append(upgrade_id)
	for effect: Dictionary in definition["effects"]:
		if effect.get("type") == "advance_stage":
			data["nursery_stage"] = clampi(maxi(int(data["nursery_stage"]), int(effect.get("stage", 0))), 0, NurseryState.MAX_STAGE)
	if not nursery.load_data(data):
		return _result("invalid", nursery.error_message)
	var result: Dictionary = _result("installed", "Installed %s." % str(definition["display_name"]))
	result["upgrade_id"] = upgrade_id
	result["spent"] = spent
	result["nursery_stage"] = int(data["nursery_stage"])
	return result


# Starts a scene whose chapter prerequisites hold. The chapter's pending trigger is consumed.
func begin_scene(scene_id: String, story: StoryState, world: WorldState, state: Dictionary) -> Dictionary:
	var scene: Dictionary = _content.dialogue.get_scene(scene_id)
	if scene.is_empty():
		return _result("rejected", "That scene does not exist: '%s'." % scene_id)
	if not story.active_scene_id.is_empty():
		return _result("rejected", "Finish the current scene first.")
	if story.is_scene_completed(scene_id):
		return _result("rejected", "That scene is already complete.")
	var chapter_id: String = str(scene["chapter_id"])
	var missing: Array[String] = WorldProgress.missing_prerequisites(
		_content, _content.dialogue.get_chapter(chapter_id)["prerequisites"], state
	)
	if not missing.is_empty():
		return _result("locked", "; ".join(missing))
	var failure: String = _enter_scene(scene_id, chapter_id, story, world)
	if not failure.is_empty():
		return _result("invalid", failure)
	var result: Dictionary = _result("scene_started", "Scene started.")
	result["scene_id"] = scene_id
	result["chapter_id"] = chapter_id
	return result


# Shows the next line; after the last line the scene completes, the next linked scene (if any)
# becomes active, and the chapter completes when all of its scenes are done.
func advance_story(story: StoryState, world: WorldState) -> Dictionary:
	var scene_id: String = story.active_scene_id
	if scene_id.is_empty():
		return _result("rejected", "No scene is active.")
	var scene: Dictionary = _content.dialogue.get_scene(scene_id)
	var data: Dictionary = story.to_data()
	var next_line: int = story.active_line_index + 1
	if next_line < (scene.get("dialogue_lines", []) as Array).size():
		data["active_line_index"] = next_line
		if not story.load_data(data):
			return _result("invalid", story.error_message)
		var advanced: Dictionary = _result("story_advanced", "Next line.")
		advanced["scene_id"] = scene_id
		advanced["line_index"] = next_line
		return advanced

	var chapter_id: String = str(scene["chapter_id"])
	(data["completed_scene_ids"] as Array).append(scene_id)
	data["active_scene_id"] = NO_SCENE
	data["active_line_index"] = 0
	var chapter_completed: String = ""
	var completed_scenes: Array = data["completed_scene_ids"]
	var chapter_scenes: Array = _content.dialogue.get_chapter(chapter_id)["scene_ids"]
	var all_done: bool = true
	for chapter_scene_id: Variant in chapter_scenes:
		all_done = all_done and completed_scenes.has(chapter_scene_id)
	if all_done and not (data["completed_chapter_ids"] as Array).has(chapter_id):
		(data["completed_chapter_ids"] as Array).append(chapter_id)
		chapter_completed = chapter_id
	if not story.load_data(data):
		return _result("invalid", story.error_message)
	var next_scene_id: String = _next_scene_id(scene)
	if not next_scene_id.is_empty() and not story.is_scene_completed(next_scene_id):
		var failure: String = _enter_scene(next_scene_id, str(_content.dialogue.get_scene(next_scene_id)["chapter_id"]), story, world)
		if not failure.is_empty():
			return _result("invalid", failure)
	elif not world.set_current_story_chapter(""):
		return _result("invalid", world.error_message)
	var result: Dictionary = _result("scene_completed", "Scene complete.")
	result["completed_scene_id"] = scene_id
	result["next_scene_id"] = story.active_scene_id
	result["completed_chapter_id"] = chapter_completed
	return result


# Removes a finished item from the active board and appends it to the nursery tray. Nothing
# changes unless the status is "sent_to_tray"; an item never returns to a board.
static func send_to_tray(world: WorldState, items: ItemCatalog, source: Vector2i) -> Dictionary:
	var board: BoardState = world.active_board()
	if not board.contains_position(source.x, source.y):
		return _static_result("rejected", "The item is outside the board.")
	var item_id: String = board.get_item_at(source.x, source.y)
	if item_id.is_empty():
		return _static_result("rejected", "There is no item to send.")
	if items.is_fixture(item_id) or not items.is_finished(item_id):
		return _static_result("not_finished", "Only a finished item can go in the crate. Keep merging.")
	if board.find_item_positions(items.crate_item_id()).is_empty():
		return _static_result("no_crate", "This board has no outbound crate.")
	if world.tray().is_full():
		return _static_result("tray_full", "The nursery tray is full.")
	if board.remove_item_at(source.x, source.y) != item_id:
		return _static_result("invalid", "The item could not be removed from the board.")
	if not world.tray().add_item(item_id, world.active_dimension_id):
		return _static_result("invalid", world.tray().error_message)
	var result: Dictionary = _static_result("sent_to_tray", "Sent %s to the nursery tray." % str(items.get_definition(item_id)["display_name"]))
	result["position"] = source
	result["item_id"] = item_id
	return result


func _enter_scene(scene_id: String, chapter_id: String, story: StoryState, world: WorldState) -> String:
	var data: Dictionary = story.to_data()
	data["active_scene_id"] = scene_id
	data["active_line_index"] = 0
	(data["pending_trigger_ids"] as Array).erase(chapter_id)
	if not story.load_data(data):
		return story.error_message
	if not world.set_current_story_chapter(chapter_id):
		return world.error_message
	return ""


func _generator_id_for(dimension_id: String, definition: Dictionary) -> String:
	for generator_id: Variant in definition.get("generator_ids", []):
		if _generators.has_generator(str(generator_id)):
			return str(generator_id)
	var tagged: Array[String] = _generators.generators_for_dimension(dimension_id)
	return tagged[0] if not tagged.is_empty() else _generators.default_generator_id()


func _next_scene_id(scene: Dictionary) -> String:
	var value: Variant = scene.get("next_scene_id")
	return "" if value == null else str(value)


func _install_check(ok: bool, reason_code: String, reason: String) -> Dictionary:
	return {
		"ok": ok, "reason_code": reason_code, "reason": reason,
		"missing_marks": {}, "missing_prerequisites": []
	}


func _slice_failure(message: String) -> Dictionary:
	return {"ok": false, "error": message}


func _result(status: String, message: String) -> Dictionary:
	return _static_result(status, message)


static func _static_result(status: String, message: String) -> Dictionary:
	return {"status": status, "message": message, "position": INVALID_CELL, "item_id": ""}
