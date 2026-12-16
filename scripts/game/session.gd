extends RefCounted
class_name GameSession

const BOARD_STATE_SCRIPT = preload("res://scripts/game/board_state.gd")
const PROGRESS_STATE_SCRIPT = preload("res://scripts/game/progress_state.gd")
const BOARD_RULES_SCRIPT = preload("res://scripts/game/board_rules.gd")
const SNAPSHOT_SCRIPT = preload("res://scripts/persistence/save_snapshot.gd")
const PROGRESSION_SCRIPT = preload("res://scripts/game/progression.gd")
const GENERATOR_STATE_SCRIPT = preload("res://scripts/game/generator_state.gd")
const ORDER_STATE_SCRIPT = preload("res://scripts/game/order_state.gd")
const ECONOMY_STATE_SCRIPT = preload("res://scripts/game/economy_state.gd")
const GENERATOR_CATALOG_SCRIPT = preload("res://scripts/game/generator_catalog.gd")
const ORDER_CATALOG_SCRIPT = preload("res://scripts/game/order_catalog.gd")
const WORLD_STATE_SCRIPT = preload("res://scripts/game/world_state.gd")
const STORY_STATE_SCRIPT = preload("res://scripts/game/story_state.gd")
const QUEST_STATE_SCRIPT = preload("res://scripts/game/quest_state.gd")
const NURSERY_STATE_SCRIPT = preload("res://scripts/game/nursery_state.gd")
const WORLD_ACTIONS_SCRIPT = preload("res://scripts/game/world_actions.gd")
const COLLECTIBLE_STATE_SCRIPT = preload("res://scripts/game/collectible_state.gd")
const MAX_PENDING_SNAPSHOTS: int = 32
const INVALID_CELL: Vector2i = Vector2i(-1, -1)
const ACCEPTED_STATUSES: Array[String] = [
	"generated", "moved", "merged", "discarded", "fulfilled",
	"sent_to_tray", "switched", "installed", "scene_started", "story_advanced", "scene_completed"
]

var _catalog: ItemCatalog
var _generator_catalog: GeneratorCatalog
var _order_catalog: OrderCatalog
var _world_content: ContentRegistry = null
var _content_error: String = ""
var _save_store: SaveStore
var _world: WorldState = WORLD_STATE_SCRIPT.new()
var _progress: ProgressState = PROGRESS_STATE_SCRIPT.new()
var _economy: EconomyState = ECONOMY_STATE_SCRIPT.new()
var _story: StoryState = STORY_STATE_SCRIPT.new()
var _quests: QuestState = QUEST_STATE_SCRIPT.new()
var _nursery: NurseryState = NURSERY_STATE_SCRIPT.new()
var _collections: CollectibleState = COLLECTIBLE_STATE_SCRIPT.new()
var _state: String = "no_save"
var _candidates: Array[Dictionary] = []
var _pending: Array[Dictionary] = []
var _next_generation: int = 0
var _observed_max_generation: int = -1
var _writer_busy: bool = false
var _writer_thread: Thread = Thread.new()
var _reserved_slots: int = 0
var _snapshot_service: SaveSnapshot = SNAPSHOT_SCRIPT.new()
var _progression: Progression = PROGRESSION_SCRIPT.new()
var last_save_error: String = ""

var pending_count: int:
	get:
		return _pending.size()

var save_pending: bool:
	get:
		return not _pending.is_empty()

var state: String:
	get:
		return _state

var candidates: Array[Dictionary]:
	get:
		return _candidates.duplicate(true)


# Before a game starts the default dimension holds empty placeholder state, exactly like the
# single-board session did.
func _init() -> void:
	_world.start(
		WORLD_STATE_SCRIPT.DEFAULT_DIMENSION_ID,
		BOARD_STATE_SCRIPT.new(),
		GENERATOR_STATE_SCRIPT.new(),
		ORDER_STATE_SCRIPT.new()
	)


func configure(
	item_catalog: ItemCatalog,
	store: SaveStore,
	generator_catalog: GeneratorCatalog = null,
	order_catalog: OrderCatalog = null
) -> void:
	_catalog = item_catalog
	_save_store = store
	_generator_catalog = generator_catalog
	_order_catalog = order_catalog
	_content_error = ""
	if item_catalog != null:
		if _generator_catalog == null:
			var generators: GeneratorCatalog = GENERATOR_CATALOG_SCRIPT.new()
			if generators.load_from_file(item_catalog):
				_generator_catalog = generators
			else:
				_content_error = "Generator definitions are unavailable: %s" % generators.error_message
		if _order_catalog == null and _content_error.is_empty():
			var orders: OrderCatalog = ORDER_CATALOG_SCRIPT.new()
			if orders.load_from_file(item_catalog):
				_order_catalog = orders
			else:
				_content_error = "Order definitions are unavailable: %s" % orders.error_message
	if _content_error.is_empty() and _generator_catalog != null and _order_catalog != null:
		_snapshot_service.set_content(_generator_catalog, _order_catalog)
		if store != null and store.snapshot_service != null:
			store.snapshot_service.set_content(_generator_catalog, _order_catalog)


func load_game() -> Dictionary:
	if _writer_busy or not _pending.is_empty():
		return {
			"status": "pending_saves",
			"error": "Pending snapshots must be confirmed or explicitly abandoned before loading.",
			"candidates": []
		}
	if not _content_error.is_empty():
		_state = "load_failed"
		return {"status": _state, "error": _content_error, "candidates": []}
	if _save_store == null:
		_state = "load_failed"
		return {"status": _state, "error": "Save storage is unavailable.", "candidates": []}
	var result: Dictionary = _save_store.call("inspect")
	_candidates = result.get("candidates", [])
	_observed_max_generation = int(result.get("max_generation", -1))
	match str(result.get("status", "load_failed")):
		"empty":
			_state = "no_save"
		"ready":
			var candidate: Dictionary = result.get("candidate", {})
			if not _apply_snapshot(candidate.get("snapshot", {})):
				_state = "load_failed"
				return {
					"status": _state,
					"error": "Validated save could not be loaded into game state.",
					"candidates": candidates
				}
			_state = "ready"
		"recovery_choice":
			_state = "recovery_choice"
		_:
			_state = "load_failed"
	return {
		"status": _state,
		"message": str(result.get("message", "")),
		"error": "; ".join(result.get("errors", [])),
		"candidates": candidates
	}


func start_new_game(
	confirmed: bool = false,
	board_width: int = BoardState.DEFAULT_WIDTH,
	board_height: int = BoardState.DEFAULT_HEIGHT
) -> Dictionary:
	if state == "save_failed" or _writer_busy:
		return _action_result("save_failed", "Retry the failed save before starting another game.")
	if _save_store == null or _catalog == null:
		return _action_result("load_failed", "Save storage and item catalog must be configured first.")
	if not _content_error.is_empty():
		return _action_result("load_failed", _content_error)
	if not _pending.is_empty():
		return _action_result(
			"pending_saves",
			"Wait for pending saves to finish before starting a new game."
		)
	if not _has_capacity():
		return _action_result("queue_full", "Saving in progress; wait for capacity before starting.")
	var existing_state: Dictionary = _save_store.call("inspect")
	if existing_state.get("status") != "empty" and not confirmed:
		return {
			"status": "confirmation_required",
			"ok": false,
			"error": "Existing save artifacts require explicit fresh-start confirmation."
		}
	var fresh_board: Variant = BOARD_STATE_SCRIPT.new()
	if not bool(fresh_board.call("configure", board_width, board_height)):
		return _action_result("invalid", str(fresh_board.get("error_message")))
	var fresh_progress: Variant = PROGRESS_STATE_SCRIPT.new()
	if not bool(fresh_progress.call(
		"load_data",
		{"milestone_completion": [false, false, false], "badge_awarded": false}
	)):
		return _action_result("invalid", str(fresh_progress.get("error_message")))
	var initial_generation: int = maxi(
		0,
		int(existing_state.get("max_generation", -1)) + 1
	)
	var fresh_generator: GeneratorState = GENERATOR_STATE_SCRIPT.new()
	if not fresh_generator.initialize(_generator_catalog):
		return _action_result("invalid", fresh_generator.error_message)
	var placement: Dictionary = fresh_generator.place_on_board(fresh_board, _catalog, _generator_catalog)
	if not bool(placement.get("ok", false)):
		return _action_result("invalid", str(placement.get("error", "")))
	var fresh_orders: OrderState = ORDER_STATE_SCRIPT.new()
	if not fresh_orders.initialize(_order_catalog):
		return _action_result("invalid", fresh_orders.error_message)
	var fresh_economy: EconomyState = ECONOMY_STATE_SCRIPT.new()
	var fresh_world: WorldState = WORLD_STATE_SCRIPT.new()
	if not fresh_world.start(
		WORLD_STATE_SCRIPT.DEFAULT_DIMENSION_ID, fresh_board, fresh_generator, fresh_orders
	):
		return _action_result("invalid", fresh_world.error_message)
	var fresh_story: StoryState = STORY_STATE_SCRIPT.new()
	var fresh_quests: QuestState = QUEST_STATE_SCRIPT.new()
	var fresh_nursery: NurseryState = NURSERY_STATE_SCRIPT.new()
	var fresh_collections: CollectibleState = COLLECTIBLE_STATE_SCRIPT.new()
	if _world_content != null:
		var start_id: String = _world_content.dimensions.starting_dimension_id()
		var slice: Dictionary = _world_actions().fresh_slice(start_id)
		if not bool(slice["ok"]) or not fresh_world.start(
			start_id, slice["board"], slice["generator"], slice["orders"]
		):
			return _action_result("invalid", str(slice.get("error", fresh_world.error_message)))
		var opening_problem: String = _apply_world_progress({}, {
			"world": fresh_world, "progress": fresh_progress, "economy": fresh_economy,
			"story": fresh_story, "quests": fresh_quests, "nursery": fresh_nursery,
			"collections": fresh_collections
		})
		if not opening_problem.is_empty():
			return _action_result("invalid", opening_problem)
	var snapshot_result: Dictionary = _snapshot_service.create_world(
		initial_generation,
		fresh_world.to_data(),
		fresh_progress.call("to_data"),
		fresh_economy.to_data(),
		_narratives_data(fresh_story, fresh_quests),
		fresh_nursery.to_data(),
		fresh_collections.to_data(),
		_catalog
	)
	if not bool(snapshot_result.get("ok", false)):
		return _action_result("invalid", str(snapshot_result.get("error", "")))

	var reservation: bool = _reserve_capacity()
	if not reservation:
		return _action_result("queue_full", "Saving in progress; wait for capacity before starting.")
	_world = fresh_world
	_progress = fresh_progress
	_economy = fresh_economy
	_story = fresh_story
	_quests = fresh_quests
	_nursery = fresh_nursery
	_collections = fresh_collections
	_pending.append({
		"snapshot": snapshot_result["snapshot"],
		"initial": true,
		"confirmed": confirmed
	})
	_reserved_slots -= 1
	_next_generation = initial_generation + 1
	_observed_max_generation = initial_generation
	_state = "initial_save_pending"
	var write_result: Dictionary = process_next_save()
	if write_result.get("status") == "writing":
		return {
			"status": "saving",
			"ok": true,
			"message": "Saving the initial state before enabling board actions.",
			"pending": true
		}
	if bool(write_result.get("ok", false)):
		return {"status": "ready", "ok": true, "message": "", "pending": false}
	return {
		"status": "save_failed",
		"ok": false,
		"error": str(write_result.get("error", "Initial state could not be confirmed.")),
		"pending": true
	}


func generate_seed() -> Dictionary:
	return activate_generator()


# Taps the board's generator. With no position, the generator is found on the board.
func activate_generator(position: Vector2i = INVALID_CELL) -> Dictionary:
	return _perform_action("activate", {"position": position})


func drop(source: Vector2i, target: Vector2i) -> Dictionary:
	return _perform_action("drop", {"source": source, "target": target})


func discard(position: Vector2i, confirmed: bool = false) -> Dictionary:
	if not confirmed:
		return _action_result("cancelled", "Discard was not confirmed.")
	return _perform_action("discard", {"position": position})


func fulfill_order(order_id: String, confirmed: bool = false) -> Dictionary:
	if not confirmed:
		return _action_result("cancelled", "Fulfillment was not confirmed.")
	return _perform_action("fulfill", {"order_id": order_id})


# Enables the world layer (dimensions, upgrades, story, quests, collectibles, the outbound crate).
# Without it the session behaves as a single-dimension board game.
func configure_world_content(content: ContentRegistry) -> void:
	_world_content = content


func has_world_content() -> bool:
	return _world_content != null


# Dimension ownership of board items; null (no check) until world content is configured.
func _exclusivity() -> DimensionExclusivity:
	return null if _world_content == null else _world_content.exclusivity


func switch_dimension(dimension_id: String) -> Dictionary:
	return _perform_world_action("switch_dimension", {"dimension_id": dimension_id})


func install_upgrade(upgrade_id: String) -> Dictionary:
	return _perform_world_action("install_upgrade", {"upgrade_id": upgrade_id})


func begin_scene(scene_id: String) -> Dictionary:
	return _perform_world_action("begin_scene", {"scene_id": scene_id})


func advance_story() -> Dictionary:
	return _perform_world_action("advance_story", {})


# Sends a finished item from the active board to the nursery tray.
func send_to_tray(source: Vector2i) -> Dictionary:
	return _perform_action("send_to_tray", {"source": source})


func unlocked_dimension_ids() -> Array[String]:
	return _world.unlocked_dimension_ids


func active_dimension_id() -> String:
	return _world.active_dimension_id


func pending_triggers() -> Array[String]:
	return _story.pending_trigger_ids


# Each active quest with its title, description, reward, and per-objective progress.
func active_quests() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if _world_content == null:
		return result
	var progress: Dictionary = _quests.progress_by_quest_id
	for quest_id: String in _quests.active_quest_ids:
		var definition: Dictionary = _world_content.quests.get_definition(quest_id)
		if definition.is_empty():
			continue
		var counts: Array = progress.get(quest_id, [])
		var objectives: Array[Dictionary] = []
		for index: int in range(definition["objectives"].size()):
			var objective: Dictionary = (definition["objectives"][index] as Dictionary).duplicate()
			objective["progress"] = int(counts[index]) if index < counts.size() else 0
			objectives.append(objective)
		result.append({
			"id": quest_id, "title": definition["title"], "description": definition.get("description", ""),
			"objectives": objectives, "reward_data": definition["reward_data"]
		})
	return result


# {"ok", "reason_code", "reason", "missing_marks", "missing_prerequisites"}; reason is player-readable.
func can_install_upgrade(upgrade_id: String) -> Dictionary:
	if _world_content == null:
		return {
			"ok": false, "reason_code": "no_world", "reason": "Upgrades are unavailable.",
			"missing_marks": {}, "missing_prerequisites": []
		}
	return _world_actions().check_install(upgrade_id, _progress_state())


# {"unlocked": bool, "missing": Array of player-readable lines such as "Needs upgrade: Wake the Wayroot Heart"}.
func dimension_unlock_status(dimension_id: String) -> Dictionary:
	var status: Dictionary = {"dimension_id": dimension_id, "unlocked": false, "missing": []}
	if _world_content == null or not _world_content.dimensions.has_dimension(dimension_id):
		return status
	status["unlocked"] = _world.is_unlocked(dimension_id)
	if not status["unlocked"]:
		var prerequisites: Array = _world_content.dimensions.get_definition(dimension_id)["unlock"]["prerequisites"]
		status["missing"] = WorldProgress.missing_prerequisites(_world_content, prerequisites, _progress_state())
	return status


func process_next_save() -> Dictionary:
	if _writer_busy:
		return poll_writer()
	if _pending.is_empty():
		return {"ok": true, "status": "idle", "error": ""}
	if state == "save_failed":
		return {"ok": false, "status": state, "error": "Retry is required before writing the failed snapshot."}
	_writer_busy = true
	var pending_entry: Dictionary = _pending[0]
	var snapshot: Dictionary = pending_entry["snapshot"]
	var is_initial_write: bool = (
		bool(pending_entry.get("initial", false))
		and not bool(pending_entry.get("attempted", false))
	)
	var confirmed_fresh_retry: bool = (
		bool(pending_entry.get("initial", false))
		and bool(pending_entry.get("confirmed", false))
		and bool(pending_entry.get("attempted", false))
	)
	if is_initial_write:
		pending_entry["attempted"] = true
	var thread_error: Error = _writer_thread.start(
		Callable(self, "_write_snapshot_on_worker").bind(
			snapshot.duplicate(true),
			is_initial_write,
			bool(pending_entry.get("confirmed", false)),
			confirmed_fresh_retry
		)
	)
	if thread_error != OK:
		_writer_busy = false
		_state = "save_failed"
		last_save_error = "Could not start the single save writer: %s" % error_string(thread_error)
		return {
			"ok": false,
			"status": "save_failed",
			"error": last_save_error,
			"uncertain": false
		}
	return {
		"ok": true,
		"status": "writing",
		"generation": int(snapshot.get("generation", -1)),
		"pending": true,
		"error": ""
	}


func poll_writer() -> Dictionary:
	if not _writer_busy:
		return {"ok": true, "status": "idle", "error": ""}
	if _writer_thread.is_alive():
		return {"ok": true, "status": "writing", "pending": true, "error": ""}
	var result_value: Variant = _writer_thread.wait_to_finish()
	_writer_busy = false
	if typeof(result_value) != TYPE_DICTIONARY:
		result_value = {
			"ok": false,
			"error": "The save writer returned an invalid result.",
			"uncertain": true
		}
	var result: Dictionary = result_value
	var pending_entry: Dictionary = _pending[0]
	var snapshot: Dictionary = pending_entry["snapshot"]
	if bool(result.get("ok", false)):
		last_save_error = ""
		_pending.pop_front()
		if state in ["initial_save_pending", "save_retrying"]:
			_state = "ready"
		_observed_max_generation = maxi(
			_observed_max_generation,
			int(snapshot.get("generation", -1))
		)
		if _pending.is_empty():
			return {
				"ok": true,
				"status": "saved",
				"generation": int(snapshot.get("generation", -1)),
				"backup_path": str(result.get("backup_path", "")),
				"error": ""
			}
		return {
			"ok": true,
			"status": "saved",
			"generation": int(snapshot.get("generation", -1)),
			"backup_path": str(result.get("backup_path", "")),
			"error": ""
		}

	_state = "save_failed"
	last_save_error = str(result.get("error", "Save failed."))
	return {
		"ok": false,
		"status": "save_failed",
		"error": last_save_error,
		"uncertain": bool(result.get("uncertain", false)),
		"backup_path": str(result.get("backup_path", ""))
	}


func _write_snapshot_on_worker(
	snapshot: Dictionary,
	initial_write: bool,
	confirmed: bool,
	confirmed_fresh_retry: bool
) -> Dictionary:
	if initial_write:
		return _save_store.call("start_new_game", snapshot, confirmed)
	if confirmed_fresh_retry:
		return _save_store.call("start_new_game", snapshot, true)
	return _save_store.call("save", snapshot)


func retry_save() -> bool:
	if state != "save_failed" or _pending.is_empty():
		return false
	_state = "save_retrying"
	return true


func choose_candidate(candidate_id: String) -> Dictionary:
	if _save_store == null or state not in ["recovery_choice", "load_failed"]:
		return {"ok": false, "error": "There is no recoverable candidate choice to apply."}
	var result: Dictionary = _save_store.call("select_candidate", candidate_id)
	if not bool(result.get("ok", false)):
		return {"ok": false, "error": str(result.get("error", "Candidate preservation failed."))}
	if not _apply_snapshot(result.get("snapshot", {})):
		_state = "load_failed"
		return {"ok": false, "error": "Selected candidate failed state validation after preservation."}
	_state = "ready"
	_next_generation = maxi(_next_generation, _observed_max_generation + 1)
	_candidates.clear()
	return {
		"ok": true,
		"status": "ready",
		"backup_path": str(result.get("backup_path", "")),
		"error": ""
	}


func pending_generation_at(index: int) -> int:
	if index < 0 or index >= _pending.size():
		return -1
	return int(_pending[index].get("snapshot", {}).get("generation", -1))


func board_data() -> Dictionary:
	return _world.active_board().to_data()


func progress_data() -> Dictionary:
	return _progress.to_data()


func generator_data() -> Dictionary:
	return _world.active_generator().to_data()


func order_data() -> Dictionary:
	return _world.active_orders().to_data()


func economy_data() -> Dictionary:
	return _economy.to_data()


func world_data() -> Dictionary:
	return _world.to_data()


func story_data() -> Dictionary:
	return _story.to_data()


func quest_data() -> Dictionary:
	return _quests.to_data()


func nursery_data() -> Dictionary:
	return _nursery.to_data()


func collection_data() -> Dictionary:
	return _collections.to_data()


func balance(currency_id: String = EconomyState.DEFAULT_CURRENCY) -> int:
	return _economy.get_balance(currency_id)


# Empty when no request is active.
func active_order_id() -> String:
	return _world.active_orders().active_order_id


# Cooldown is a transient countdown; it is not a meaningful change to snapshot.
func advance_time(seconds: float) -> void:
	_world.active_generator().advance_time(seconds)


func quit_warning() -> Dictionary:
	if _pending.is_empty() and state != "save_failed":
		return {"warn": false, "wait_available": false, "quit_anyway_available": false, "message": ""}
	return {
		"warn": true,
		"wait_available": not _pending.is_empty() and state != "save_failed",
		"quit_anyway_available": true,
		"message": "Recent progress may be lost if the pending or failed save is not confirmed."
	}


func finish_writer() -> void:
	if _writer_busy:
		_writer_thread.wait_to_finish()
		_writer_busy = false


func _perform_action(action: String, arguments: Dictionary) -> Dictionary:
	if _writer_busy and not _writer_thread.is_alive():
		poll_writer()
	if state in ["save_failed", "save_retrying"]:
		return _action_result("save_failed", "Saving failed. Retry or quit before changing the board.")
	if state != "ready":
		return _action_result("not_ready", "The initial state must be confirmed before board actions.")
	if not _has_capacity():
		return _action_result("queue_full", "Saving in progress; wait for a pending save to finish.")

	var reserved: bool = _reserve_capacity()
	if not reserved:
		return _action_result("queue_full", "Saving in progress; wait for a pending save to finish.")
	var staged_world: WorldState = WORLD_STATE_SCRIPT.new()
	if not staged_world.load_data(_world.to_data(), _catalog, _generator_catalog, _order_catalog, _exclusivity()):
		_reserved_slots -= 1
		return _action_result("invalid", staged_world.error_message)
	var staged_progress: ProgressState = PROGRESS_STATE_SCRIPT.new()
	if not staged_progress.load_data(_progress.to_data()):
		_reserved_slots -= 1
		return _action_result("invalid", staged_progress.error_message)
	var staged_economy: EconomyState = ECONOMY_STATE_SCRIPT.new()
	if not staged_economy.load_data(_economy.to_data()):
		_reserved_slots -= 1
		return _action_result("invalid", staged_economy.error_message)
	var staged_story: StoryState = STORY_STATE_SCRIPT.new()
	if not staged_story.load_data(_story.to_data()):
		_reserved_slots -= 1
		return _action_result("invalid", staged_story.error_message)
	var staged_quests: QuestState = QUEST_STATE_SCRIPT.new()
	if not staged_quests.load_data(_quests.to_data()):
		_reserved_slots -= 1
		return _action_result("invalid", staged_quests.error_message)
	var staged_nursery: NurseryState = NURSERY_STATE_SCRIPT.new()
	if not staged_nursery.load_data(_nursery.to_data()):
		_reserved_slots -= 1
		return _action_result("invalid", staged_nursery.error_message)
	var staged_collections: CollectibleState = COLLECTIBLE_STATE_SCRIPT.new()
	if not staged_collections.load_data(_collections.to_data()):
		_reserved_slots -= 1
		return _action_result("invalid", staged_collections.error_message)
	var stage: Dictionary = {
		"world": staged_world, "progress": staged_progress, "economy": staged_economy,
		"story": staged_story, "quests": staged_quests, "nursery": staged_nursery,
		"collections": staged_collections
	}
	var staged_board: BoardState = staged_world.active_board()
	var staged_generator: GeneratorState = staged_world.active_generator()
	var staged_orders: OrderState = staged_world.active_orders()
	var rules: BoardRules = BOARD_RULES_SCRIPT.new(_catalog, staged_board)
	var action_result: Dictionary
	match action:
		"activate":
			action_result = staged_generator.activate(
				_generator_catalog, rules, staged_economy, arguments.get("position", INVALID_CELL)
			)
		"drop":
			if _is_crate_drop(staged_board, arguments["source"], arguments["target"]):
				action_result = WORLD_ACTIONS_SCRIPT.send_to_tray(staged_world, _catalog, arguments["source"])
			else:
				action_result = rules.drop(arguments["source"], arguments["target"])
		"discard":
			action_result = rules.discard(arguments["position"])
		"fulfill":
			action_result = staged_orders.fulfill(
				str(arguments["order_id"]), _order_catalog, staged_board, staged_economy
			)
		"send_to_tray":
			action_result = WORLD_ACTIONS_SCRIPT.send_to_tray(staged_world, _catalog, arguments["source"])
		"switch_dimension":
			action_result = _world_actions().switch_dimension(staged_world, str(arguments["dimension_id"]))
		"install_upgrade":
			action_result = _world_actions().install_upgrade(
				str(arguments["upgrade_id"]), _stage_progress_state(stage), staged_nursery, staged_economy
			)
		"begin_scene":
			action_result = _world_actions().begin_scene(
				str(arguments["scene_id"]), staged_story, staged_world, _stage_progress_state(stage)
			)
		"advance_story":
			action_result = _world_actions().advance_story(staged_story, staged_world)
		_:
			_reserved_slots -= 1
			return _action_result("invalid", "Unsupported board action.")
	if str(action_result.get("status", "")) not in ACCEPTED_STATUSES:
		_reserved_slots -= 1
		return action_result

	if _world_content != null:
		var world_problem: String = _apply_world_progress(action_result, stage)
		if not world_problem.is_empty():
			_reserved_slots -= 1
			return _action_result("invalid", world_problem)

	var progression_result: Dictionary = _progression.apply_action(staged_progress, action_result)
	if not bool(progression_result.get("ok", false)):
		_reserved_slots -= 1
		return _action_result("invalid", str(progression_result.get("error", "Progression failed.")))
	action_result["milestones_completed"] = progression_result["completed"]
	action_result["badge_awarded"] = progression_result["badge_awarded"]
	var snapshot_result: Dictionary = _snapshot_service.create_world(
		_next_generation,
		staged_world.to_data(),
		staged_progress.to_data(),
		staged_economy.to_data(),
		_narratives_data(staged_story, staged_quests),
		staged_nursery.to_data(),
		staged_collections.to_data(),
		_catalog
	)
	if not bool(snapshot_result.get("ok", false)):
		_reserved_slots -= 1
		return _action_result("invalid", str(snapshot_result.get("error", "Snapshot creation failed.")))
	_world = staged_world
	_progress = staged_progress
	_economy = staged_economy
	_story = staged_story
	_quests = staged_quests
	_nursery = staged_nursery
	_collections = staged_collections
	_pending.append({
		"snapshot": snapshot_result["snapshot"],
		"initial": false,
		"confirmed": false,
		"action": action_result.duplicate(true)
	})
	_next_generation += 1
	_observed_max_generation = int(snapshot_result["snapshot"]["generation"])
	_reserved_slots -= 1
	return {
		"status": "saving",
		"message": str(action_result.get("message", "Action accepted; save pending.")),
		"action": action_result,
		"position": action_result.get("position", Vector2i(-1, -1)),
		"item_id": str(action_result.get("item_id", "")),
		"pending": true,
		"generation": int(snapshot_result["snapshot"]["generation"])
	}


func _apply_snapshot(snapshot: Variant) -> bool:
	var validated: Dictionary = _snapshot_service.validate(snapshot, _catalog)
	if not bool(validated.get("ok", false)):
		return false
	var normalized: Dictionary = validated["snapshot"]
	var candidate_world: WorldState = WORLD_STATE_SCRIPT.new()
	var candidate_progress: ProgressState = PROGRESS_STATE_SCRIPT.new()
	var candidate_economy: EconomyState = ECONOMY_STATE_SCRIPT.new()
	var candidate_story: StoryState = STORY_STATE_SCRIPT.new()
	var candidate_quests: QuestState = QUEST_STATE_SCRIPT.new()
	var candidate_nursery: NurseryState = NURSERY_STATE_SCRIPT.new()
	var candidate_collections: CollectibleState = COLLECTIBLE_STATE_SCRIPT.new()
	if (
		not candidate_world.load_data(normalized["world"], _catalog, _generator_catalog, _order_catalog, _exclusivity())
		or not candidate_progress.load_data(normalized["progress"])
		or not candidate_economy.load_data(normalized["economy"])
		or not candidate_story.load_data(normalized["narratives"]["story"])
		or not candidate_quests.load_data(normalized["narratives"]["quests"])
		or not candidate_nursery.load_data(normalized["nursery"])
		or not candidate_collections.load_data(normalized["collections"])
	):
		return false
	_world = candidate_world
	_progress = candidate_progress
	_economy = candidate_economy
	_story = candidate_story
	_quests = candidate_quests
	_nursery = candidate_nursery
	_collections = candidate_collections
	_observed_max_generation = maxi(
		_observed_max_generation,
		int(normalized["generation"])
	)
	_next_generation = maxi(
		_next_generation,
		_observed_max_generation + 1
	)
	return true


func _narratives_data(story: StoryState, quests: QuestState) -> Dictionary:
	return {"story": story.to_data(), "quests": quests.to_data()}


func _perform_world_action(action: String, arguments: Dictionary) -> Dictionary:
	if _world_content == null:
		return _action_result("not_configured", "World content is not available.")
	return _perform_action(action, arguments)


func _world_actions() -> WorldActions:
	var actions: WorldActions = WORLD_ACTIONS_SCRIPT.new()
	actions.configure(_world_content, _catalog, _generator_catalog, _order_catalog)
	return actions


func _is_crate_drop(board: BoardState, source: Vector2i, target: Vector2i) -> bool:
	return (
		source != target
		and board.contains_position(source.x, source.y)
		and board.contains_position(target.x, target.y)
		and _catalog.is_crate(board.get_item_at(target.x, target.y))
		and not _catalog.is_crate(board.get_item_at(source.x, source.y))
	)


func _progress_state() -> Dictionary:
	return _stage_progress_state({
		"world": _world, "progress": _progress, "economy": _economy, "story": _story,
		"quests": _quests, "nursery": _nursery, "collections": _collections
	})


func _stage_progress_state(stage: Dictionary) -> Dictionary:
	return WorldProgress.make_state(
		(stage["world"] as WorldState).unlocked_dimension_ids,
		(stage["story"] as StoryState).to_data(),
		(stage["quests"] as QuestState).to_data(),
		(stage["nursery"] as NurseryState).to_data(),
		(stage["collections"] as CollectibleState).to_data(),
		(stage["economy"] as EconomyState).to_data()["balances"],
		(stage["progress"] as ProgressState).to_data()["milestone_completion"]
	)


# Runs the world rules for one accepted action on the staged state, so unlocks, quest progress,
# rewards, collectibles, and chapter triggers land in the same snapshot. Returns an error text.
func _apply_world_progress(action_result: Dictionary, stage: Dictionary) -> String:
	var events: Array[Dictionary] = WorldProgress.events_from_action(action_result)
	if action_result.has("completed_scene_id"):
		events.append(WorldProgress.scene_completed_event(str(action_result["completed_scene_id"])))
	var evaluated: Dictionary = WorldProgress.evaluate(_world_content, _stage_progress_state(stage), events)
	var updated: Dictionary = evaluated["state"]
	var report: Dictionary = evaluated["report"]
	var world: WorldState = stage["world"]
	var economy: EconomyState = stage["economy"]
	for dimension_id: String in report["unlocked_dimension_ids"]:
		if not world.unlock_dimension(dimension_id):
			return world.error_message
	for reward: Dictionary in report["rewards"]:
		if not economy.grant(str(reward["currency_id"]), int(reward["amount"])):
			return economy.error_message
	var story: StoryState = stage["story"]
	var quests: QuestState = stage["quests"]
	var collections: CollectibleState = stage["collections"]
	if not story.load_data(updated["story"]):
		return story.error_message
	if not quests.load_data(updated["quests"]):
		return quests.error_message
	if not collections.load_data(updated["collections"]):
		return collections.error_message
	action_result["world_progress"] = report
	return ""


func _has_capacity() -> bool:
	return _pending.size() + _reserved_slots < MAX_PENDING_SNAPSHOTS


func _reserve_capacity() -> bool:
	if not _has_capacity():
		return false
	_reserved_slots += 1
	return true


func _action_result(status: String, message: String) -> Dictionary:
	return {"status": status, "message": message, "pending": save_pending}
