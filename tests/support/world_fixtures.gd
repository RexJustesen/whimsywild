extends RefCounted

# Shared setup for the world-progression suites: a ready GameSession over the real authored
# content, isolated storage, and helpers to drain saves and reopen the stored game.

const FIXTURES: Script = preload("res://tests/support/test_fixtures.gd")
const SESSION_PATH: String = "res://scripts/game/session.gd"
const STORE_PATH: String = "res://scripts/persistence/save_store.gd"


# {"storage", "store", "content", "session"}; empty after recording a failure.
static func ready_context(label: String, failures: Array[String]) -> Dictionary:
	var content: ContentRegistry = ContentRegistry.new()
	if not content.load_from_file():
		failures.append("%s: could not load the authored content: %s" % [label, content.error_message])
		return {}
	var storage: Variant = FIXTURES.create_isolated_storage(label)
	var store: Variant = (load(STORE_PATH) as Script).new()
	store.call("configure", storage, content.items)
	var session: GameSession = _new_session(content, store)
	var started: Dictionary = session.start_new_game(false, 5, 6)
	if started.get("status") != "saving" or not drain(session) or session.state != "ready":
		failures.append("%s: the new game was not confirmed: %s" % [label, str(started)])
		return {}
	return {"storage": storage, "store": store, "content": content, "session": session}


static func reopen(context: Dictionary) -> GameSession:
	var session: GameSession = _new_session(context["content"], context["store"])
	var loaded: Dictionary = session.load_game()
	if loaded.get("status") == "recovery_choice":
		var best_id: String = ""
		var best_generation: int = -1
		for candidate: Dictionary in session.candidates:
			if int(candidate["snapshot"]["generation"]) > best_generation:
				best_generation = int(candidate["snapshot"]["generation"])
				best_id = str(candidate["id"])
		session.choose_candidate(best_id)
	return session if session.state == "ready" else null


# Writes every queued snapshot; false when a write failed or timed out.
static func drain(session: GameSession) -> bool:
	for _step: int in range(64):
		if session.pending_count == 0:
			session.finish_writer()
			return true
		var result: Dictionary = session.process_next_save()
		for _attempt: int in range(5000):
			if result.get("status") != "writing":
				break
			OS.delay_msec(1)
			result = session.poll_writer()
		if not bool(result.get("ok", false)):
			return false
	return false


static func everything(session: GameSession) -> Dictionary:
	return {
		"world": session.world_data(), "progress": session.progress_data(), "economy": session.economy_data(),
		"story": session.story_data(), "quests": session.quest_data(), "nursery": session.nursery_data(),
		"collections": session.collection_data()
	}


static func _new_session(content: ContentRegistry, store: Variant) -> GameSession:
	var session: GameSession = (load(SESSION_PATH) as Script).new()
	session.configure(content.items, store, content.generators, content.orders)
	session.configure_world_content(content)
	return session
