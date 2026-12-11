extends RefCounted
class_name GameSession

const BOARD_STATE_SCRIPT = preload("res://scripts/game/board_state.gd")
const PROGRESS_STATE_SCRIPT = preload("res://scripts/game/progress_state.gd")
const BOARD_RULES_SCRIPT = preload("res://scripts/game/board_rules.gd")
const SNAPSHOT_SCRIPT = preload("res://scripts/persistence/save_snapshot.gd")
const PROGRESSION_SCRIPT = preload("res://scripts/game/progression.gd")

const MAX_PENDING_SNAPSHOTS: int = 32

var _catalog: ItemCatalog
var _save_store: SaveStore
var _board: BoardState = BOARD_STATE_SCRIPT.new()
var _progress: ProgressState = PROGRESS_STATE_SCRIPT.new()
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


func configure(item_catalog: ItemCatalog, store: SaveStore) -> void:
	_catalog = item_catalog
	_save_store = store


func load_game() -> Dictionary:
	if _writer_busy or not _pending.is_empty():
		return {
			"status": "pending_saves",
			"error": "Pending snapshots must be confirmed or explicitly abandoned before loading.",
			"candidates": []
		}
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
	var snapshot_result: Dictionary = _snapshot_service.create(
		initial_generation,
		fresh_board.call("to_data"),
		fresh_progress.call("to_data"),
		_catalog
	)
	if not bool(snapshot_result.get("ok", false)):
		return _action_result("invalid", str(snapshot_result.get("error", "")))

	var reservation: bool = _reserve_capacity()
	if not reservation:
		return _action_result("queue_full", "Saving in progress; wait for capacity before starting.")
	_board = fresh_board
	_progress = fresh_progress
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
	return _perform_action("generate", {})


func drop(source: Vector2i, target: Vector2i) -> Dictionary:
	return _perform_action("drop", {"source": source, "target": target})


func discard(position: Vector2i, confirmed: bool = false) -> Dictionary:
	if not confirmed:
		return _action_result("cancelled", "Discard was not confirmed.")
	return _perform_action("discard", {"position": position})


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
	return _board.to_data()


func progress_data() -> Dictionary:
	return _progress.to_data()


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
	var staged_board: Variant = BOARD_STATE_SCRIPT.new()
	if not bool(staged_board.call("load_data", _board.to_data(), _catalog)):
		_reserved_slots -= 1
		return _action_result("invalid", str(staged_board.get("error_message")))
	var staged_progress: Variant = PROGRESS_STATE_SCRIPT.new()
	if not bool(staged_progress.call("load_data", _progress.to_data())):
		_reserved_slots -= 1
		return _action_result("invalid", str(staged_progress.get("error_message")))
	var rules: Variant = BOARD_RULES_SCRIPT.new(_catalog, staged_board)
	var action_result: Dictionary
	match action:
		"generate":
			action_result = rules.call("generate_seed")
		"drop":
			action_result = rules.call("drop", arguments["source"], arguments["target"])
		"discard":
			action_result = rules.call("discard", arguments["position"])
		_:
			_reserved_slots -= 1
			return _action_result("invalid", "Unsupported board action.")
	if str(action_result.get("status", "")) not in ["generated", "moved", "merged", "discarded"]:
		_reserved_slots -= 1
		return action_result

	var progression_result: Dictionary = _progression.apply_action(staged_progress, action_result)
	if not bool(progression_result.get("ok", false)):
		_reserved_slots -= 1
		return _action_result("invalid", str(progression_result.get("error", "Progression failed.")))
	action_result["milestones_completed"] = progression_result["completed"]
	action_result["badge_awarded"] = progression_result["badge_awarded"]
	var snapshot_result: Dictionary = _snapshot_service.create(
		_next_generation,
		staged_board.call("to_data"),
		staged_progress.call("to_data"),
		_catalog
	)
	if not bool(snapshot_result.get("ok", false)):
		_reserved_slots -= 1
		return _action_result("invalid", str(snapshot_result.get("error", "Snapshot creation failed.")))
	_board = staged_board
	_progress = staged_progress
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
	var candidate_board: Variant = BOARD_STATE_SCRIPT.new()
	var candidate_progress: Variant = PROGRESS_STATE_SCRIPT.new()
	if (
		not bool(candidate_board.call("load_data", normalized["board"], _catalog))
		or not bool(candidate_progress.call("load_data", normalized["progress"]))
	):
		return false
	_board = candidate_board
	_progress = candidate_progress
	_observed_max_generation = maxi(
		_observed_max_generation,
		int(normalized["generation"])
	)
	_next_generation = maxi(
		_next_generation,
		_observed_max_generation + 1
	)
	return true


func _has_capacity() -> bool:
	return _pending.size() + _reserved_slots < MAX_PENDING_SNAPSHOTS


func _reserve_capacity() -> bool:
	if not _has_capacity():
		return false
	_reserved_slots += 1
	return true


func _action_result(status: String, message: String) -> Dictionary:
	return {"status": status, "message": message, "pending": save_pending}
