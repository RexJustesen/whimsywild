extends RefCounted

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const CATALOG: Script = preload("res://scripts/game/item_catalog.gd")
const STORE: Script = preload("res://scripts/persistence/save_store.gd")
const SESSION: Script = preload("res://scripts/game/session.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var storage: Variant = FIXTURES.create_isolated_storage("progression")
	var catalog: ItemCatalog = CATALOG.new()
	if not catalog.load_from_file():
		return {"tests_run": 1, "failures": ["progression: catalog failed to load."]}
	var store: SaveStore = STORE.new()
	store.configure(storage, catalog)
	var session: GameSession = SESSION.new()
	session.configure(catalog, store)
	var progress: ProgressState = ProgressState.new()
	if progress.load_data({"milestone_completion": [false, true, false], "badge_awarded": false}):
		failures.append("progression: malformed out-of-order milestones were accepted.")
	session.start_new_game()
	if not _drain(session):
		failures.append("progression: initial state did not save.")
	else:
		session.generate_seed()
		_expect_progress(session, [true, false, false], false, failures)
		var repeated_seed: Dictionary = session.generate_seed()
		if not repeated_seed.get("action", {}).get("milestones_completed", []).is_empty():
			failures.append("progression: generating another seed repeated the first milestone.")
		session.drop(Vector2i(1, 0), Vector2i(2, 0))
		_expect_progress(session, [true, true, false], false, failures)
		session.generate_seed()
		session.generate_seed()
		var repeated_merge: Dictionary = session.drop(Vector2i(1, 0), Vector2i(3, 0))
		if not repeated_merge.get("action", {}).get("milestones_completed", []).is_empty():
			failures.append("progression: another seed merge repeated its milestone.")
		var bloom: Dictionary = session.drop(Vector2i(2, 0), Vector2i(3, 0))
		if not bool(bloom.get("action", {}).get("badge_awarded", false)):
			failures.append("progression: final merge did not signal the badge award.")
		_expect_progress(session, [true, true, true], true, failures)
		session.discard(Vector2i(3, 0), true)
		_expect_progress(session, [true, true, true], true, failures)
		if not _drain(session):
			failures.append("progression: action snapshots did not save.")
		else:
			var reopened: GameSession = SESSION.new()
			reopened.configure(catalog, store)
			var loaded: Dictionary = reopened.load_game()
			if loaded.get("status") == "recovery_choice":
				for candidate: Dictionary in reopened.candidates:
					var cells: Array = SaveSnapshot.active_slice(candidate["snapshot"])["board"]["cells"]
					if candidate["snapshot"]["progress"]["badge_awarded"] and cells.size() == 1:
						reopened.choose_candidate(str(candidate["id"]))
						break
			if reopened.state != "ready" or reopened.progress_data().get("badge_awarded") != true:
				failures.append("progression: completed badge did not survive discard and reopen.")
	session.finish_writer()
	FIXTURES.cleanup_created_storages()
	return {"tests_run": 9, "failures": failures}


func _expect_progress(session: GameSession, milestones: Array, badge: bool, failures: Array[String]) -> void:
	var progress: Dictionary = session.progress_data()
	if progress.get("milestone_completion") != milestones or progress.get("badge_awarded") != badge:
		failures.append("progression: expected %s and badge %s; got %s." % [milestones, badge, progress])


func _drain(session: GameSession) -> bool:
	for _attempt: int in range(5000):
		if session.state == "save_failed":
			return false
		if not session.save_pending:
			return session.state == "ready"
		session.process_next_save()
		OS.delay_msec(1)
	return false
