extends RefCounted

const SESSION_PATH: String = "res://scripts/game/session.gd"
const STORE_PATH: String = "res://scripts/persistence/save_store.gd"
const SNAPSHOT_PATH: String = "res://scripts/persistence/save_snapshot.gd"
const FIXTURES_PATH: String = "res://tests/support/test_fixtures.gd"
const FIXTURES_SCRIPT: Script = preload("res://tests/support/test_fixtures.gd")
const CATALOG_PATH: String = "res://scripts/game/item_catalog.gd"


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	for path: String in [SESSION_PATH, STORE_PATH, SNAPSHOT_PATH, FIXTURES_PATH, CATALOG_PATH]:
		if not ResourceLoader.exists(path):
			return {
				"tests_run": 1,
				"failures": ["session: persistence implementation is not present yet: %s" % path]
			}
	tests_run += 1
	_test_failed_initial_save_blocks_play_until_retry(failures)
	tests_run += 1
	_test_overlapping_actions_persist_in_fifo_order(failures)
	tests_run += 1
	_test_failed_head_retains_later_snapshots_and_blocks_mutation(failures)
	tests_run += 1
	_test_capacity_includes_in_flight_and_rejects_before_mutation(failures)
	tests_run += 1
	_test_pending_and_failed_quit_warnings(failures)
	tests_run += 1
	_test_recovery_selection_preserves_before_ready(failures)
	tests_run += 1
	_test_fresh_start_is_explicit_and_never_uses_real_storage(failures)
	FIXTURES_SCRIPT.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _test_failed_initial_save_blocks_play_until_retry(failures: Array[String]) -> void:
	var context: Dictionary = _context("initial_failure", failures)
	if context.is_empty():
		return
	context["storage"].call("fail_next", "write")
	var started: Dictionary = context["session"].call("start_new_game", false, 5, 6)
	if started.get("status") != "saving":
		failures.append("session: initial state was not queued before play.")
		return
	var initial_write: Dictionary = _complete_started_writer(context["session"])
	if initial_write.get("status") != "save_failed" or str(initial_write.get("error", "")).is_empty():
		failures.append("session: initial save failure was not surfaced.")
		return
	var blocked: Dictionary = context["session"].call("generate_seed")
	if blocked.get("status") != "save_failed":
		failures.append("session: gameplay was enabled before the initial state was confirmed.")
		return
	if not bool(context["session"].call("retry_save")):
		failures.append("session: failed initial snapshot could not be retried.")
		return
	var blocked_during_retry: Dictionary = context["session"].call("generate_seed")
	if blocked_during_retry.get("status") != "save_failed":
		failures.append("session: mutation was enabled before the retried head was confirmed.")
		return
	var retry_start: Dictionary = context["session"].call("process_next_save")
	var retry: Dictionary = _complete_started_writer(context["session"], retry_start)
	if not bool(retry.get("ok", false)) or context["session"].get("state") != "ready":
		failures.append("session: successful initial retry did not enable play.")


func _test_overlapping_actions_persist_in_fifo_order(failures: Array[String]) -> void:
	var context: Dictionary = _ready_context("fifo", failures)
	if context.is_empty():
		return
	var first: Dictionary = context["session"].call("generate_seed")
	var second: Dictionary = context["session"].call("generate_seed")
	if first.get("status") != "saving" or second.get("status") != "saving":
		failures.append("session: valid overlapping actions were not accepted while saves were pending.")
		return
	if context["session"].get("pending_count") != 2:
		failures.append("session: pending indicator did not include both queued snapshots.")
		return
	if not bool(context["session"].get("save_pending")):
		failures.append("session: save-pending indicator was false while snapshots were queued.")
		return
	var first_generation: int = int(context["session"].call("pending_generation_at", 0))
	var second_generation: int = int(context["session"].call("pending_generation_at", 1))
	if second_generation <= first_generation:
		failures.append("session: snapshots were not assigned increasing FIFO generations.")
		return
	var first_write: Dictionary = _process_and_wait(context["session"])
	var second_write: Dictionary = _process_and_wait(context["session"])
	if not bool(first_write.get("ok", false)) or not bool(second_write.get("ok", false)):
		failures.append("session: FIFO writer failed to persist queued snapshots.")
		return
	var inspected: Dictionary = context["store"].call("inspect")
	if inspected.get("status") != "recovery_choice":
		failures.append("session: two successive valid player states were not recoverable.")
		return
	if (
		first_write.get("generation") != first_generation
		or second_write.get("generation") != second_generation
	):
		failures.append("session: writer did not persist snapshots in FIFO order.")
		return


func _test_failed_head_retains_later_snapshots_and_blocks_mutation(failures: Array[String]) -> void:
	var context: Dictionary = _ready_context("failed_head", failures)
	if context.is_empty():
		return
	context["session"].call("generate_seed")
	context["session"].call("generate_seed")
	context["storage"].call("fail_next", "write")
	var failed: Dictionary = _process_and_wait(context["session"])
	if bool(failed.get("ok", true)) or context["session"].get("state") != "save_failed":
		failures.append("session: failed head write did not pause the session.")
		return
	if context["session"].get("pending_count") != 2:
		failures.append("session: failure discarded the failed or later snapshots.")
		return
	var blocked: Dictionary = context["session"].call("generate_seed")
	if blocked.get("status") != "save_failed":
		failures.append("session: mutation was accepted after persistence failure.")
		return
	if not bool(context["session"].call("retry_save")):
		failures.append("session: failed queue head could not be retried.")
	for _index: int in range(2):
		var result: Dictionary = _process_and_wait(context["session"])
		if not bool(result.get("ok", false)):
			failures.append("session: retry did not preserve FIFO progress.")
			return
	if context["session"].get("pending_count") != 0:
		failures.append("session: successful retries did not drain the queue.")


func _test_capacity_includes_in_flight_and_rejects_before_mutation(failures: Array[String]) -> void:
	var context: Dictionary = _ready_context("capacity", failures, 6, 7)
	if context.is_empty():
		return
	for index: int in range(15):
		var generated: Dictionary = context["session"].call("generate_seed")
		if generated.get("status") != "saving":
			failures.append("session capacity: could not enqueue the first fifteen generations.")
			return
		var source: Vector2i = generated.get("position", Vector2i(-1, -1))
		var target: Vector2i = Vector2i(index % 6, 6 - int(index / 6))
		var moved: Dictionary = context["session"].call("drop", source, target)
		if moved.get("status") != "saving":
			failures.append("session capacity: could not enqueue the paired move.")
			return
	if context["session"].get("pending_count") != 30:
		failures.append("session capacity: expected thirty pending snapshots before in-flight boundary.")
		return
	var last_generation: Dictionary = context["session"].call("generate_seed")
	if last_generation.get("status") != "saving" or context["session"].get("pending_count") != 31:
		failures.append("session capacity: could not queue the 31st snapshot before starting an in-flight write.")
		return
	var before: Dictionary = context["session"].call("board_data")
	var callback_results: Array[Dictionary] = []
	var callback_queue_counts: Array[int] = []
	var board_after_accepted_action: Array[Dictionary] = []
	context["storage"].call("delay_on", "write", 100)
	var write: Dictionary = context["session"].call("process_next_save")
	if write.get("status") != "writing":
		failures.append("session capacity: writer did not enter its nonblocking in-flight state.")
		return
	callback_results.append(context["session"].call("generate_seed"))
	callback_queue_counts.append(int(context["session"].get("pending_count")))
	board_after_accepted_action.append(context["session"].call("board_data"))
	callback_results.append(context["session"].call("generate_seed"))
	write = _complete_started_writer(context["session"], write)
	if not bool(write.get("ok", false)):
		failures.append("session capacity: writer did not finish its in-flight snapshot.")
		return
	if callback_results.size() != 2 or callback_results[0].get("status") != "saving":
		failures.append("session capacity: action during in-flight write did not reserve capacity.")
		return
	if callback_results[1].get("status") != "queue_full":
		failures.append(
			"session capacity: in-flight snapshot was not counted toward the 32-item limit: %s counts=%s"
			% [str(callback_results), str(callback_queue_counts)]
		)
		return
	if not str(callback_results[1].get("message", "")).to_lower().contains("saving"):
		failures.append("session capacity: saturation omitted saving-in-progress feedback.")
		return
	if callback_queue_counts != [32]:
		failures.append("session capacity: the in-flight snapshot was not included in the reserved capacity.")
		return
	if context["session"].get("pending_count") != 31:
		failures.append("session capacity: completed in-flight write released the wrong number of slots.")
		return
	var at_capacity: Dictionary = context["session"].call("board_data")
	if before == at_capacity:
		failures.append("session capacity: injected action was not accepted during the in-flight write.")
	if board_after_accepted_action.is_empty() or at_capacity != board_after_accepted_action[0]:
		failures.append(
			"session capacity: rejected saturated action changed the live board: before=%s after=%s"
			% [str(board_after_accepted_action), str(at_capacity)]
		)


func _test_pending_and_failed_quit_warnings(failures: Array[String]) -> void:
	var context: Dictionary = _ready_context("quit_warning", failures)
	if context.is_empty():
		return
	var no_pending: Dictionary = context["session"].call("quit_warning")
	if bool(no_pending.get("warn", true)):
		failures.append("session: quiet session unexpectedly warned about pending saves.")
		return
	context["session"].call("generate_seed")
	var pending: Dictionary = context["session"].call("quit_warning")
	if not bool(pending.get("warn", false)) or not bool(pending.get("wait_available", false)):
		failures.append("session: pending saves did not offer wait-or-quit warning.")
		return
	context["storage"].call("fail_next", "write")
	_process_and_wait(context["session"])
	var failed: Dictionary = context["session"].call("quit_warning")
	if not bool(failed.get("warn", false)) or not str(failed.get("message", "")).to_lower().contains("lost"):
		failures.append("session: failed-save quit warning omitted possible recent progress loss.")


func _test_recovery_selection_preserves_before_ready(failures: Array[String]) -> void:
	var context: Dictionary = _context("resume_preservation", failures)
	if context.is_empty():
		return
	context["session"].call("start_new_game", false, 5, 6)
	_complete_started_writer(context["session"])
	context["session"].call("generate_seed")
	_process_and_wait(context["session"])
	var restarted: Dictionary = context["session"].call("load_game")
	if restarted.get("status") != "recovery_choice":
		failures.append("session: restart with two distinct states did not request conservative recovery.")
		return
	var candidates: Array = restarted.get("candidates", [])
	if candidates.size() != 2:
		failures.append("session: recovery choice did not expose both candidates.")
		return
	var selected: Dictionary = context["session"].call(
		"choose_candidate", str(candidates[0].get("id", ""))
	)
	if not bool(selected.get("ok", false)) or context["session"].get("state") != "ready":
		failures.append("session: recovery did not verify preservation before resuming.")
		return
	var resumed_action: Dictionary = context["session"].call("generate_seed")
	if (
		resumed_action.get("status") != "saving"
		or int(resumed_action.get("generation", -1)) <= 1
	):
		failures.append("session: recovery from a lower candidate did not advance beyond all observed generations.")
		return
	if not bool(_process_and_wait(context["session"]).get("ok", false)):
		failures.append("session: resumed recovery snapshot did not persist.")


func _test_fresh_start_is_explicit_and_never_uses_real_storage(failures: Array[String]) -> void:
	var context: Dictionary = _context("fresh_start", failures)
	if context.is_empty():
		return
	var started: Dictionary = context["session"].call("start_new_game", false, 5, 6)
	if started.get("status") != "saving":
		failures.append("session: fresh initial state did not enter the writer queue.")
		return
	var initial_write: Dictionary = _complete_started_writer(context["session"])
	if not bool(initial_write.get("ok", false)):
		failures.append("session: initial state was not confirmed before play.")
		return
	var before: Dictionary = context["storage"].call("artifact_bytes")
	var denied: Dictionary = context["session"].call("start_new_game", false, 5, 6)
	if denied.get("status") != "confirmation_required":
		failures.append("session: existing data allowed a fresh start without explicit confirmation.")
		return
	if before != context["storage"].call("artifact_bytes"):
		failures.append("session: declined fresh start changed isolated save artifacts.")


func _ready_context(label: String, failures: Array[String], width: int = 5, height: int = 6) -> Dictionary:
	var context: Dictionary = _context(label, failures)
	if context.is_empty():
		return {}
	var started: Dictionary = context["session"].call("start_new_game", false, width, height)
	if started.get("status") != "saving":
		failures.append("session setup: initial state was not queued.")
		return {}
	var initial_write: Dictionary = _complete_started_writer(context["session"])
	if not bool(initial_write.get("ok", false)) or context["session"].get("state") != "ready":
		failures.append("session setup: initial state was not confirmed before play.")
		return {}
	return context


func _process_and_wait(session: Variant) -> Dictionary:
	var started: Dictionary = session.call("process_next_save")
	return _complete_started_writer(session, started)


func _complete_started_writer(session: Variant, initial: Dictionary = {}) -> Dictionary:
	var result: Dictionary = initial
	if result.is_empty():
		result = session.call("poll_writer")
	for _attempt: int in range(5000):
		if result.get("status") != "writing":
			return result
		OS.delay_msec(1)
		result = session.call("poll_writer")
	return {"ok": false, "status": "timeout", "error": "Save writer did not finish in time."}


func _context(label: String, failures: Array[String]) -> Dictionary:
	for path: String in [SESSION_PATH, STORE_PATH, SNAPSHOT_PATH, FIXTURES_PATH, CATALOG_PATH]:
		if not ResourceLoader.exists(path):
			failures.append("session: required persistence dependency is not present: %s" % path)
			return {}
	var fixtures: Variant = (load(FIXTURES_PATH) as Script).new()
	var storage: Variant = fixtures.call("create_isolated_storage", label)
	var catalog: Variant = (load(CATALOG_PATH) as Script).new()
	if not bool(catalog.call("load_from_file")):
		failures.append("session: could not load test catalog.")
		return {}
	var store: Variant = (load(STORE_PATH) as Script).new()
	store.call("configure", storage, catalog)
	var session: Variant = (load(SESSION_PATH) as Script).new()
	session.call("configure", catalog, store)
	return {"storage": storage, "catalog": catalog, "store": store, "session": session}
