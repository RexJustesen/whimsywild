extends RefCounted

const FX: Script = preload("res://tests/support/world_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	_test_waiting_order_released_by_install(failures)
	_test_upgrade_installed_before_order(failures)
	_test_hub_view_derived_state(failures)
	_test_queue_full_install_is_atomic(failures)
	_test_area_details_follow_installed_state(failures)
	_test_locked_hub_explains_requirements(failures)
	_test_fresh_game_clears_seen_introductions(failures)
	_test_tray_capacity_after_reopen(failures)
	_test_hub_entry_preserves_other_hub(failures)
	_test_saved_introduction_ids_validate_against_content(failures)
	_test_triggered_introductions_survive_reopen(failures)
	_test_action_introduction_triggers_and_rejections(failures)
	_test_ready_order_not_lost_on_fulfillment(failures)
	FX.FIXTURES.cleanup_created_storages()
	return {"tests_run": 13, "failures": failures}


func _gated_context(label: String, errors: Array[String]) -> Dictionary:
	var context: Dictionary = FX.ready_context(label, errors)
	if context.is_empty():
		return {}
	var content: ContentRegistry = context["content"]
	var loaded: Dictionary = ContentRegistry.read_json_file("res://data/orders.json", "test orders")
	if not bool(loaded["ok"]):
		errors.append(str(loaded["error"]))
		return {}
	var definitions: Array = loaded["data"]
	for order: Dictionary in definitions:
		if order["id"] == "nursery_second_request":
			order["requires_upgrade_id"] = "clear_the_courtyard"
	if not content.orders.load_definitions(definitions, content.items):
		errors.append("could not load gated orders: " + content.orders.error_message)
		return {}
	var session: GameSession = context["session"]
	var story: Dictionary = session.story_data()
	story["completed_scene_ids"] = ["nursery_order_06"]
	if not (session.get("_story") as StoryState).load_data(story):
		errors.append("could not set the courtyard prerequisite")
		return {}
	var board: BoardState = (session.get("_world") as WorldState).active_board()
	if not board.set_item_at(2, 2, "moonflower_bloom", content.items):
		errors.append("could not place the requested item")
		return {}
	return context


func _test_waiting_order_released_by_install(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = _gated_context("hub_waiting_install", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		if session.waiting_orders("nursery")["waiting"]:
			errors.append("an active first order is not waiting")
		if session.fulfill_order("nursery_first_request", true).get("status") != "saving":
			errors.append("first order could not be fulfilled")
		var waiting: Dictionary = session.waiting_orders("nursery")
		if not waiting["waiting"] or waiting["requires_upgrade_id"] != "clear_the_courtyard":
			errors.append("replacement did not wait for the missing upgrade")
		var pending_before: int = session.pending_count
		if session.install_upgrade("clear_the_courtyard").get("status") != "saving" \
				or session.pending_count != pending_before + 1 \
				or session.active_order_id() != "nursery_second_request":
			errors.append("install did not release the order in one queued transaction")
		if session.waiting_orders("nursery")["waiting"]:
			errors.append("released active order is still reported as waiting")
		if session.install_upgrade("clear_the_courtyard").get("status") == "saving":
			errors.append("the upgrade was installed twice")
		if not FX.drain(session):
			errors.append("could not persist the released order")
		else:
			var reopened: GameSession = FX.reopen(context)
			if reopened == null or reopened.active_order_id() != "nursery_second_request" \
					or reopened.waiting_orders("nursery")["waiting"]:
				errors.append("released order did not survive reopening")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub waiting order: " + "; ".join(errors))


func _test_upgrade_installed_before_order(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = _gated_context("hub_early_install", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		(session.get("_economy") as EconomyState).grant("bronze_marks", 4)
		if session.install_upgrade("clear_the_courtyard").get("status") != "saving":
			errors.append("could not install before fulfilling")
		if session.fulfill_order("nursery_first_request", true).get("status") != "saving" \
				or session.active_order_id() != "nursery_second_request" \
				or session.waiting_orders("nursery")["waiting"]:
			errors.append("an already-installed upgrade did not release the replacement immediately")
		if not FX.drain(session):
			errors.append("could not persist the early-install scenario")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub early install: " + "; ".join(errors))


func _test_hub_view_derived_state(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_view_contract", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		var goal: Dictionary = {
			"id": "restore_courtyard", "hub_id": "nursery", "order": 1,
			"title": "Restore", "description": "Restore the courtyard.", "reward_text": "A courtyard.",
			"completed_when": {"type": "installed_upgrade", "target_id": "clear_the_courtyard"},
			"highlight_area_id": "courtyard"
		}
		if not content.goals.load_definitions([goal]):
			errors.append("could not load goal fixture")
		(session.get("_economy") as EconomyState).grant("bronze_marks", 4)
		var first: Dictionary = session.hub_view("nursery")
		var courtyard: Dictionary = first["areas"][0]
		if not courtyard["can_afford"] or not courtyard["highlighted"] \
				or first != session.hub_view("nursery"):
			errors.append("affordability, goal highlight or pure reads are incorrect")
		if session.generate_seed().get("status") != "saving" or not FX.drain(session):
			errors.append("could not save the view state")
		else:
			var saved_view: Dictionary = session.hub_view("nursery")
			var reopened: GameSession = FX.reopen(context)
			if reopened == null or reopened.hub_view("nursery") != saved_view:
				errors.append("hub view changed after reopening")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub view contract: " + "; ".join(errors))


func _test_queue_full_install_is_atomic(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_queue_full", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var story: Dictionary = session.story_data()
		story["completed_scene_ids"] = ["nursery_order_06"]
		(session.get("_story") as StoryState).load_data(story)
		(session.get("_economy") as EconomyState).grant("bronze_marks", 4)
		var source: Vector2i = Vector2i(0, 0)
		var target: Vector2i = Vector2i(0, 1)
		for _index: int in range(GameSession.MAX_PENDING_SNAPSHOTS):
			if session.drop(source, target).get("status") != "saving":
				errors.append("could not fill the save queue")
				break
			var previous: Vector2i = source
			source = target
			target = previous
		if session.pending_count == GameSession.MAX_PENDING_SNAPSHOTS:
			var before: Dictionary = FX.everything(session)
			if session.install_upgrade("clear_the_courtyard").get("status") != "queue_full" \
					or FX.everything(session) != before \
					or session.pending_count != GameSession.MAX_PENDING_SNAPSHOTS:
				errors.append("queue-full install changed state or queued a snapshot")
		if not FX.drain(session):
			errors.append("could not drain the full queue")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub queue-full install: " + "; ".join(errors))


func _test_area_details_follow_installed_state(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_area_details", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		var definitions: Array = ContentRegistry.read_json_file("res://data/nursery_upgrades.json", "test upgrades")["data"]
		definitions.reverse()
		if not content.nursery.load_definitions(definitions):
			errors.append("could not load reordered upgrade definitions")
		if session.area_sheet("nursery", "gateway_room").get("next_upgrade_id") != "mend_the_gateway":
			errors.append("upgrade levels must be offered in level order rather than file order")
		var story: Dictionary = session.story_data()
		story["completed_scene_ids"] = ["nursery_order_06"]
		(session.get("_story") as StoryState).load_data(story)
		(session.get("_economy") as EconomyState).grant("bronze_marks", 8)
		var orders: OrderState = (session.get("_world") as WorldState).active_orders()
		if not orders.load_data({
			"active_order_id": "nursery_second_request",
			"completed_order_ids": ["nursery_first_request"]
		}, content.orders):
			errors.append("could not stage the completed first order")
		if session.install_upgrade("clear_the_courtyard").get("status") != "saving" \
				or session.install_upgrade("mend_the_gateway").get("status") != "saving":
			errors.append("could not install the staged upgrades")
		var courtyard: Dictionary = session.area_sheet("nursery", "courtyard")
		if courtyard.get("state") != "restored" or courtyard.get("next_upgrade_id") != "" \
				or bool(courtyard.get("installable", true)) or str(courtyard.get("effect_text", "")).is_empty():
			errors.append("the completed courtyard must retain its state and effect without offering another upgrade")
		var gateway: Dictionary = session.area_sheet("nursery", "gateway_room")
		if gateway.get("state") != "restored" or gateway.get("next_upgrade_id") != "wake_the_wayroot_heart":
			errors.append("the restored gateway must offer its next level")
		var reception: Dictionary = session.area_sheet("nursery", "reception")
		if reception.get("state") != "neglected" or reception.get("next_upgrade_id") != "open_the_reception":
				errors.append("the reception feature must offer its first level rather than an unrelated upgrade")
		if not FX.drain(session):
			errors.append("could not persist staged upgrades")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub area details: " + "; ".join(errors))


func _test_locked_hub_explains_requirements(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_locked_reason", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var before: Dictionary = FX.everything(session)
		var result: Dictionary = session.enter_hub("cloudmere_isles")
		if result.get("status") != "locked" \
				or not str(result.get("message", "")).contains("Wake the Wayroot Heart") \
				or not str(result.get("message", "")).contains("Verdant Finale"):
			errors.append("locked travel did not name its missing upgrade and story requirements")
		if session.pending_count != 0 or FX.everything(session) != before:
			errors.append("locked travel changed state or queued a save")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub locked requirements: " + "; ".join(errors))


func _test_fresh_game_clears_seen_introductions(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_fresh_introductions", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		if not content.introductions.load_definitions([
			{"id": "welcome", "trigger": "first_launch_hub", "title": "Welcome", "text": "Welcome."},
			{"id": "intro_launch_hub", "trigger": "first_launch_hub", "title": "Welcome", "text": "Welcome."}
		]):
			errors.append("could not load the introduction fixture")
		(session.get("_hubs") as HubState).reset()
		(session.get("_hubs") as HubState).queue_introduction("welcome")
		var mark_result: Dictionary = session.mark_introduction_seen("welcome")
		if mark_result.get("status") != "saving" or not FX.drain(session):
			errors.append("could not persist the seen introduction: %s | pending=%s | state=%s | error=%s" % [str(mark_result), str(session.hubs_data()), session.state, session.last_save_error])
		else:
			if (context["store"] as SaveStore).inspect().get("status") != "recovery_choice":
				errors.append("snapshots with different seen introductions must remain distinct recovery candidates")
			var seen_reopen: GameSession = FX.reopen(context)
			if seen_reopen == null or seen_reopen.hubs_data()["seen_introduction_ids"] != ["welcome"]:
				errors.append("the known seen introduction did not survive reopening: %s" % (
					"reopen failed" if seen_reopen == null else str(seen_reopen.hubs_data())
				))
		if session.start_new_game(true).get("status") != "saving" or not FX.drain(session):
			errors.append("could not start a fresh game")
		elif not session.tips().is_empty():
			errors.append("the previous game's seen introductions carried into the fresh game")
		else:
			var reopened: GameSession = FX.reopen(context)
			if reopened == null or not reopened.tips().is_empty():
				errors.append("the fresh game's empty introduction state did not survive reopening")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub fresh game: " + "; ".join(errors))


func _test_tray_capacity_after_reopen(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_tray_reopen", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		var definitions: Array = ContentRegistry.read_json_file("res://data/nursery_upgrades.json", "test upgrades")["data"]
		for definition: Dictionary in definitions:
			if definition["id"] == "clear_the_courtyard":
				definition["effects"] = definition["unlock_effects"].duplicate(true)
				definition["effects"].append({"type": "tray_capacity", "slots": 2})
		if not content.nursery.load_definitions(definitions):
			errors.append("could not load tray-capacity upgrade: " + content.nursery.error_message)
		var story: Dictionary = session.story_data()
		story["completed_scene_ids"] = ["nursery_order_06"]
		(session.get("_story") as StoryState).load_data(story)
		(session.get("_economy") as EconomyState).grant("bronze_marks", 4)
		if session.install_upgrade("clear_the_courtyard").get("status") != "saving" or session.tray_capacity() != 6:
			errors.append("could not install the six-slot tray")
		for _index: int in range(6):
			var board: BoardState = (session.get("_world") as WorldState).active_board()
			if not board.set_item_at(2, 2, "moonflower_bloom", content.items) \
					or session.send_to_tray(Vector2i(2, 2)).get("status") != "saving":
				errors.append("could not fill the upgraded tray")
				break
		if not FX.drain(session):
			errors.append("could not save the upgraded tray")
		else:
			var reopened: GameSession = FX.reopen(context)
			if reopened == null or reopened.tray_capacity() != 6 \
					or (reopened.world_data()["nursery_tray"]["slots"] as Array).size() != 6:
				errors.append("the six-slot tray did not survive reopening")
			else:
				var nursery: Dictionary = reopened.nursery_data()
				nursery["installed_upgrade_ids"] = []
				nursery["completed_upgrade_ids"] = []
				var snapshot: SaveSnapshot = reopened.get("_snapshot_service") as SaveSnapshot
				var result: Dictionary = snapshot.create_world_with_hubs(
					100, reopened.world_data(), reopened.progress_data(), reopened.economy_data(),
					{"story": reopened.story_data(), "quests": reopened.quest_data()},
					nursery, reopened.collection_data(), content.items, reopened.hubs_data()
				)
				if bool(result.get("ok", false)):
					errors.append("a six-item tray was accepted without its capacity upgrade")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub tray persistence: " + "; ".join(errors))


func _test_hub_entry_preserves_other_hub(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_independence", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		var goal: Dictionary = {
			"id": "restore_courtyard", "hub_id": "nursery", "order": 1,
			"title": "Restore", "description": "Restore the courtyard.", "reward_text": "A courtyard.",
			"completed_when": {"type": "installed_upgrade", "target_id": "clear_the_courtyard"},
			"highlight_area_id": "courtyard"
		}
		if not content.goals.load_definitions([goal]):
			errors.append("could not load an independence goal fixture")
		var world: WorldState = session.get("_world") as WorldState
		world.unlock_dimension("cloudmere_isles")
		if session.generate_seed().get("status") != "saving":
			errors.append("could not prepare the Nursery board")
		var nursery_slice: Dictionary = session.world_data()["dimensions"]["nursery"].duplicate(true)
		var nursery_view: Dictionary = session.hub_view("nursery")
		var nursery_goals: Array[Dictionary] = session.goal_list("nursery")
		if nursery_goals.is_empty() or nursery_view["current_goal_id"] != "restore_courtyard":
			errors.append("the Nursery goal fixture is not active")
		if session.enter_hub("cloudmere_isles").get("status") != "saving" \
				or session.generate_seed().get("status") != "saving":
			errors.append("could not travel and play in the other hub")
		var cloudmere_slice: Dictionary = session.world_data()["dimensions"]["cloudmere_isles"].duplicate(true)
		if session.enter_hub("nursery").get("status") != "saving":
			errors.append("could not return to the Nursery")
		if session.world_data()["dimensions"]["nursery"] != nursery_slice \
				or session.world_data()["dimensions"]["cloudmere_isles"] != cloudmere_slice \
				or session.hub_view("nursery") != nursery_view or session.goal_list("nursery") != nursery_goals:
			errors.append("travel or board play changed the other hub")
		if not FX.drain(session):
			errors.append("could not persist the two hubs")
		else:
			var reopened: GameSession = FX.reopen(context)
			if reopened == null or reopened.world_data()["dimensions"]["nursery"] != nursery_slice \
					or reopened.world_data()["dimensions"]["cloudmere_isles"] != cloudmere_slice \
					or reopened.hub_view("nursery") != nursery_view or reopened.goal_list("nursery") != nursery_goals:
				errors.append("the other hub changed after reopening")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("hub independence: " + "; ".join(errors))


func _test_saved_introduction_ids_validate_against_content(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_unknown_introduction", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		var writer: SaveSnapshot = SaveSnapshot.new()
		writer.set_content(content.generators, content.orders)
		writer.set_hub_content(content.nursery)
		var made: Dictionary = writer.create_world_with_hubs(
			1, session.world_data(), session.progress_data(), session.economy_data(),
			{"story": session.story_data(), "quests": session.quest_data()},
			session.nursery_data(), session.collection_data(), content.items,
			{"seen_introduction_ids": ["unknown_introduction"], "pending_introduction_ids": []}
		)
		if not bool(made.get("ok", false)):
			errors.append("a snapshot without introduction content rejected a valid ID")
		else:
			var configured: SaveSnapshot = session.get("_snapshot_service") as SaveSnapshot
			var rejected: Dictionary = configured.validate(made["snapshot"], content.items)
			if bool(rejected.get("ok", false)) \
					or not str(rejected.get("error", "")).contains("unknown_introduction"):
				errors.append("the session snapshot validator accepted an unknown introduction ID")
			var create_result: Dictionary = configured.create_world_with_hubs(
				1, session.world_data(), session.progress_data(), session.economy_data(),
				{"story": session.story_data(), "quests": session.quest_data()},
				session.nursery_data(), session.collection_data(), content.items,
				{"seen_introduction_ids": ["unknown_introduction"], "pending_introduction_ids": []}
			)
			if bool(create_result.get("ok", false)):
				errors.append("snapshot creation accepted an unknown introduction ID with content configured")
			var pending_result: Dictionary = configured.create_world_with_hubs(
				1, session.world_data(), session.progress_data(), session.economy_data(),
				{"story": session.story_data(), "quests": session.quest_data()},
				session.nursery_data(), session.collection_data(), content.items,
				{"seen_introduction_ids": [], "pending_introduction_ids": ["unknown_introduction"]}
			)
			if bool(pending_result.get("ok", false)):
				errors.append("snapshot creation accepted an unknown pending introduction")
			var storage: Object = FX.FIXTURES.create_isolated_storage("hub_unknown_introduction_save")
			var store: SaveStore = SaveStore.new()
			store.configure(storage, content.items)
			store.snapshot_service.set_content(content.generators, content.orders)
			store.snapshot_service.set_hub_content(content.nursery)
			if not bool(store.save(made["snapshot"]).get("ok", false)):
				errors.append("could not write the isolated unknown-introduction fixture")
			else:
				var loaded: GameSession = GameSession.new()
				loaded.configure(content.items, store, content.generators, content.orders)
				loaded.configure_world_content(content)
				var result: Dictionary = loaded.load_game()
				if result.get("status") != "load_failed" \
						or not str(result.get("error", "")).contains("unknown_introduction"):
					errors.append("loading with content must reject and explain an unknown introduction ID")
				var unchecked: SaveStore = SaveStore.new()
				unchecked.configure(storage, content.items)
				unchecked.snapshot_service.set_content(content.generators, content.orders)
				unchecked.snapshot_service.set_hub_content(content.nursery)
				if unchecked.inspect().get("status") != "ready":
					errors.append("rejecting the unknown introduction changed the original save")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("saved introduction validation: " + "; ".join(errors))


func _test_triggered_introductions_survive_reopen(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_introduction_triggers", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		if not content.introductions.load_definitions([
			{"id": "generator_tip", "trigger": "first_generator_tap", "title": "Generator", "text": "Tap it."},
			{"id": "intro_launch_hub", "trigger": "first_launch_hub", "title": "Welcome", "text": "Welcome."}
		]):
			errors.append("could not load introduction fixtures")
		if session.start_new_game(true).get("status") != "saving" or not FX.drain(session):
			errors.append("could not start a fresh game")
		elif session.pending_introduction().get("id") != "intro_launch_hub":
			errors.append("fresh launch did not queue the welcome introduction")
		elif session.activate_generator().get("status") != "saving" or not FX.drain(session):
			errors.append("could not trigger the generator introduction")
		else:
			var reopened: GameSession = FX.reopen(context)
			if reopened == null or reopened.pending_introduction().get("id") != "intro_launch_hub" \
					or reopened.hubs_data()["pending_introduction_ids"] != ["intro_launch_hub", "generator_tip"]:
				errors.append("fired introductions did not survive reopening in trigger order")
			elif reopened.mark_introduction_seen("intro_launch_hub").get("status") != "saving" or not FX.drain(reopened):
				errors.append("could not acknowledge the pending introduction")
			else:
				var again: GameSession = FX.reopen(context)
				if again == null or again.pending_introduction().get("id") != "generator_tip" \
						or again.tips() != ["intro_launch_hub"]:
					errors.append("acknowledgement did not survive reopening")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("introduction triggers: " + "; ".join(errors))


func _test_action_introduction_triggers_and_rejections(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_action_introductions", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		var definitions: Array[Dictionary] = []
		for trigger: String in [
			"first_order_ready", "first_marks_earned", "first_crate_use",
			"first_tray_item", "first_upgrade_installed"
		]:
			definitions.append({"id": trigger, "trigger": trigger, "title": "Tip", "text": "A tip."})
		definitions.append({"id": "intro_launch_hub", "trigger": "first_launch_hub", "title": "Welcome", "text": "Welcome."})
		if not content.introductions.load_definitions(definitions):
			errors.append("could not load trigger fixtures")
		(session.get("_hubs") as HubState).reset()
		if not session.pending_introduction().is_empty() \
				or session.mark_introduction_seen("first_marks_earned").get("status") != "rejected" \
				or session.send_to_tray(Vector2i(99, 99)).get("status") == "saving" \
				or not session.pending_introduction().is_empty():
			errors.append("unfired or rejected events produced an introduction")
		var board: BoardState = (session.get("_world") as WorldState).active_board()
		if not board.set_item_at(2, 2, "moonflower_bloom", content.items):
			errors.append("could not stage the order item")
		elif session.activate_generator().get("status") != "saving" \
				or session.pending_introduction().get("id") != "first_order_ready":
			errors.append("a ready order did not fire its introduction")
		elif session.fulfill_order("nursery_first_request", true).get("status") != "saving":
			errors.append("could not fulfill the order")
		else:
			board = (session.get("_world") as WorldState).active_board()
			if not board.set_item_at(2, 2, "moonflower_bloom", content.items) \
					or session.send_to_tray(Vector2i(2, 2)).get("status") != "saving":
				errors.append("could not use the outbound crate")
			var story: Dictionary = session.story_data()
			story["completed_scene_ids"] = ["nursery_order_06"]
			(session.get("_story") as StoryState).load_data(story)
			if session.install_upgrade("clear_the_courtyard").get("status") != "saving":
				errors.append("could not install the upgrade")
			var expected: Array = [
				"first_order_ready", "first_marks_earned", "first_crate_use",
				"first_tray_item", "first_upgrade_installed"
			]
			if session.hubs_data()["pending_introduction_ids"] != expected:
				errors.append("accepted actions did not queue each introduction in event order")
			if not FX.drain(session):
				errors.append("could not persist triggered introductions")
			else:
				var reopened: GameSession = FX.reopen(context)
				if reopened == null or reopened.hubs_data()["pending_introduction_ids"] != expected:
					errors.append("action-triggered introductions did not survive reopening")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("action introduction triggers: " + "; ".join(errors))


func _test_ready_order_not_lost_on_fulfillment(failures: Array[String]) -> void:
	var errors: Array[String] = []
	var context: Dictionary = FX.ready_context("hub_ready_order_introduction", errors)
	if not context.is_empty():
		var session: GameSession = context["session"]
		var content: ContentRegistry = context["content"]
		if not content.introductions.load_definitions([
			{"id": "ready", "trigger": "first_order_ready", "title": "Ready", "text": "Ready."},
			{"id": "marks", "trigger": "first_marks_earned", "title": "Marks", "text": "Marks."},
			{"id": "intro_launch_hub", "trigger": "first_launch_hub", "title": "Welcome", "text": "Welcome."}
		]):
			errors.append("could not load order introduction fixtures")
		(session.get("_hubs") as HubState).reset()
		var board: BoardState = (session.get("_world") as WorldState).active_board()
		if not board.set_item_at(2, 2, "moonflower_bloom", content.items) \
				or session.fulfill_order("nursery_first_request", true).get("status") != "saving":
			errors.append("could not fulfill the ready order")
		elif session.hubs_data()["pending_introduction_ids"] != ["ready", "marks"]:
			errors.append("fulfillment lost the pre-existing ready-order trigger or its event order")
		if not FX.drain(session):
			errors.append("could not persist the fulfilled order")
		session.finish_writer()
	if not errors.is_empty():
		failures.append("ready-order introduction: " + "; ".join(errors))
