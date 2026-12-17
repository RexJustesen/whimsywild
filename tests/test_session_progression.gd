extends RefCounted

# World actions on a GameSession over the real authored content: upgrades, quests, rewards,
# dimension unlocks, travel, and the story, each queued as exactly one snapshot.

const FX: Script = preload("res://tests/support/world_fixtures.gd")


func run() -> Dictionary:
	var failures: Array[String] = []
	var tests_run: int = 0
	tests_run += 1
	_test_opening_state(failures)
	tests_run += 1
	_test_install_spends_exactly_the_requirement(failures)
	tests_run += 1
	_test_failed_save_changes_nothing_and_retry_spends_once(failures)
	tests_run += 1
	_test_fulfilled_order_completes_quest_and_rewards_once(failures)
	tests_run += 1
	_test_cloudmere_gate_travel_and_round_trip(failures)
	tests_run += 1
	_test_story_scenes_chain_and_gate(failures)
	tests_run += 1
	_test_session_without_world_content_is_unchanged(failures)
	FX.FIXTURES.cleanup_created_storages()
	return {"tests_run": tests_run, "failures": failures}


func _grant(session: GameSession, currency_id: String, amount: int) -> void:
	(session.get("_economy") as EconomyState).grant(currency_id, amount)


func _story_with(session: GameSession, scene_ids: Array, active_scene: String = "") -> bool:
	var data: Dictionary = session.story_data()
	data["completed_scene_ids"] = scene_ids
	data["active_scene_id"] = active_scene
	return (session.get("_story") as StoryState).load_data(data)


func _test_opening_state(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("prog_opening", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var quests: Array[Dictionary] = session.active_quests()
	if (
		not quests.is_empty()
		or session.pending_triggers() != ["verdant_ch1_last_open_door"]
		or session.unlocked_dimension_ids() != ["nursery"]
		or session.active_dimension_id() != "nursery"
		or session.balance() != 0
	):
		failures.append("opening: a new game must start the first quest and trigger the first chapter: %s" % str(quests))
	var status: Dictionary = session.dimension_unlock_status("cloudmere_isles")
	if status["unlocked"] or status["missing"] != ["Needs upgrade: Wake the Wayroot Heart", "Needs story scene: Verdant Finale"]:
		failures.append("opening: Cloudmere must report what is missing in plain text: %s" % str(status))
	if session.dimension_unlock_status("verdant_hollow")["unlocked"]:
		failures.append("opening: Verdant Hollow must remain locked until the gateway upgrade.")
	if session.generate_seed().get("status") != "saving" or session.dimension_unlock_status("verdant_hollow")["unlocked"]:
		failures.append("opening: playing on the Nursery board must not unlock Verdant before the gateway.")
	FX.drain(session)
	session.finish_writer()


func _test_install_spends_exactly_the_requirement(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("prog_install", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var locked: Dictionary = session.can_install_upgrade("clear_the_courtyard")
	if locked["ok"] or locked["reason_code"] != "locked" or locked["reason"] != "Needs story scene: Nursery Order 06":
		failures.append("install: the courtyard needs the scene first: %s" % str(locked))
	var before: Dictionary = FX.everything(session)
	var refused: Dictionary = session.install_upgrade("clear_the_courtyard")
	if refused.get("status") != "locked" or session.pending_count != 0 or FX.everything(session) != before:
		failures.append("install: a locked upgrade must change nothing: %s" % str(refused))
	_story_with(session, ["nursery_order_06"])
	_grant(session, "bronze_marks", 3)
	var short: Dictionary = session.can_install_upgrade("clear_the_courtyard")
	before = FX.everything(session)
	var poor: Dictionary = session.install_upgrade("clear_the_courtyard")
	if (
		short["ok"] or short["reason_code"] != "insufficient_marks" or short["missing_marks"] != {"bronze_marks": 1}
		or poor.get("status") != "insufficient_marks" or session.pending_count != 0 or FX.everything(session) != before
	):
		failures.append("install: 3 of 4 bronze must be refused without spending: %s / %s" % [str(short), str(poor)])
	_grant(session, "bronze_marks", 3)
	var installed: Dictionary = session.install_upgrade("clear_the_courtyard")
	var nursery: Dictionary = session.nursery_data()
	if (
		installed.get("status") != "saving" or installed["action"]["status"] != "installed"
		or session.pending_count != 1
		or session.balance() != 2
		or installed["action"]["spent"] != {"bronze_marks": 4}
		or nursery["installed_upgrade_ids"] != ["clear_the_courtyard"]
		or nursery["completed_upgrade_ids"] != ["clear_the_courtyard"]
		or nursery["nursery_stage"] != 1
	):
		failures.append("install: it must spend exactly 4 bronze, record the upgrade, and advance to stage 1: %s %s" % [str(installed), str(nursery)])
	var repeat: Dictionary = session.install_upgrade("clear_the_courtyard")
	if repeat.get("status") == "saving" or session.balance() != 2 or session.pending_count != 1:
		failures.append("install: installing twice must not spend or save again: %s" % str(repeat))
	if session.install_upgrade("not_an_upgrade").get("status") == "saving":
		failures.append("install: an unknown upgrade must be rejected.")
	if not FX.drain(session):
		failures.append("install: the snapshot was not written.")
		return
	var reopened: GameSession = FX.reopen(context)
	if reopened == null or FX.everything(reopened) != FX.everything(session):
		failures.append("install: the installed upgrade must survive reopening.")
	elif reopened.balance() != 2:
		failures.append("install: reopening must keep the remaining marks.")


func _test_failed_save_changes_nothing_and_retry_spends_once(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("prog_failed_save", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	_story_with(session, ["nursery_order_06"])
	_grant(session, "bronze_marks", 6)
	if session.install_upgrade("clear_the_courtyard").get("status") != "saving":
		failures.append("failed save: the install was not queued.")
		return
	context["storage"].call("fail_on", "write")
	if FX.drain(session) or session.state != "save_failed" or session.pending_count != 1:
		failures.append("failed save: the injected write failure must leave the snapshot pending.")
		return
	var frozen: Dictionary = FX.everything(session)
	for refused: Dictionary in [
		session.install_upgrade("mend_the_greenhouse"), session.switch_dimension("cloudmere_isles"),
		session.begin_scene("nursery_opening_01"), session.advance_story(), session.generate_seed()
	]:
		if refused.get("status") != "save_failed":
			failures.append("failed save: actions must be refused until the save is retried: %s" % str(refused))
	if FX.everything(session) != frozen or session.pending_count != 1:
		failures.append("failed save: refused actions must change no state and queue nothing.")
	context["storage"].call("clear_failure", "write")
	if not session.retry_save() or not FX.drain(session):
		failures.append("failed save: the retry did not write the pending snapshot.")
		return
	var reopened: GameSession = FX.reopen(context)
	if (
		reopened == null or reopened.balance() != 2
		or reopened.nursery_data()["installed_upgrade_ids"] != ["clear_the_courtyard"]
		or FX.everything(reopened) != frozen
	):
		failures.append("failed save: after the retry the 4 bronze must have been spent exactly once.")


func _test_fulfilled_order_completes_quest_and_rewards_once(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("prog_quest", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	(session.get("_world") as WorldState).active_board().set_item_at(2, 2, "moonflower_bloom", content.items)
	var result: Dictionary = session.fulfill_order("nursery_first_request", true)
	if (
		result.get("status") != "saving" or session.pending_count != 1
		or session.balance("bronze_marks") != 4
		or session.order_data()["completed_order_ids"] != ["nursery_first_request"]
		or session.order_data()["active_order_id"] != "nursery_second_request"
	):
		failures.append("quest: fulfilling the Nursery first request must pay 4 bronze and advance once: %s" % str(result))
	var again: Dictionary = session.fulfill_order("nursery_first_request", true)
	if again.get("status") == "saving" or session.balance("bronze_marks") != 4 or session.pending_count != 1:
		failures.append("quest: a repeated fulfillment must not reward again: %s" % str(again))
	if not FX.drain(session):
		failures.append("quest: the snapshot was not written.")
		return
	var reopened: GameSession = FX.reopen(context)
	if reopened == null or FX.everything(reopened) != FX.everything(session):
		failures.append("quest: completed quest, collectible, and triggers must survive reopening.")
		return


func _test_cloudmere_gate_travel_and_round_trip(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("prog_cloudmere", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var content: ContentRegistry = context["content"]
	var nursery: Dictionary = {
		"installed_upgrade_ids": ["clear_the_courtyard", "mend_the_greenhouse"], "nursery_stage": 2,
		"completed_upgrade_ids": ["clear_the_courtyard", "mend_the_greenhouse"], "decor_slot_states": {}
	}
	var quests: Dictionary = {
		"active_quest_ids": [], "completed_quest_ids": ["verdant_first_bloom", "verdant_dawn_patrol"],
		"progress_by_quest_id": {}
	}
	if not (session.get("_nursery") as NurseryState).load_data(nursery) or not (session.get("_quests") as QuestState).load_data(quests):
		failures.append("cloudmere: could not stage the nursery and quest state.")
		return
	_grant(session, "bronze_marks", 4)
	_grant(session, "silver_marks", 3)
	var nursery_world: WorldState = session.get("_world") as WorldState
	if nursery_world.orders_for("nursery").load_data({
		"active_order_id": "nursery_second_request",
		"completed_order_ids": ["nursery_first_request"]
	}, session._order_catalog):
		pass
	else:
		failures.append("cloudmere: could not stage the completed Nursery order.")
		return
	var gate: Dictionary = session.dimension_unlock_status("cloudmere_isles")
	if gate["missing"] != ["Needs upgrade: Wake the Wayroot Heart", "Needs story scene: Verdant Finale"]:
		failures.append("cloudmere: gateway requirements must be listed before the upgrade: %s" % str(gate))
	var mend: Dictionary = session.install_upgrade("mend_the_gateway")
	gate = session.dimension_unlock_status("cloudmere_isles")
	if mend.get("status") != "saving" or gate["missing"] != ["Needs upgrade: Wake the Wayroot Heart", "Needs story scene: Verdant Finale"]:
		failures.append("cloudmere: Mend the Gateway must open the gateway stage before the Wayroot: %s %s" % [str(mend), str(gate)])
	var wake: Dictionary = session.install_upgrade("wake_the_wayroot_heart")
	gate = session.dimension_unlock_status("cloudmere_isles")
	if (
		wake.get("status") != "saving" or session.balance("silver_marks") != 0
		or session.nursery_data()["nursery_stage"] != 3
		or gate["unlocked"] or gate["missing"] != ["Needs story scene: Verdant Finale"]
	):
		failures.append("cloudmere: Wake the Wayroot must not bypass the finale prerequisite: %s %s" % [str(wake), str(gate)])
	var queued: int = session.pending_count
	if session.switch_dimension("cloudmere_isles").get("status") != "locked" or session.pending_count != queued:
		failures.append("cloudmere: travel must remain locked until the finale.")
	var verdant_before_finale: Dictionary = session.switch_dimension("verdant_hollow")
	if verdant_before_finale.get("status") != "saving":
		failures.append("cloudmere: Verdant Hollow must be enterable before the finale.")
		return
	(session.get("_story") as StoryState).load_data({
		"active_scene_id": "", "active_line_index": 0,
		"completed_scene_ids": [], "completed_chapter_ids": [],
		"seen_character_ids": [], "pending_trigger_ids": []
	})
	if session.begin_scene("verdant_finale").get("status") != "saving":
		failures.append("cloudmere: the finale scene could not start.")
		return
	var advances: int = 0
	var finished: Dictionary = {}
	while advances < 10 and finished.is_empty():
		var advanced: Dictionary = session.advance_story()
		advances += 1
		if advanced.get("status") != "saving":
			failures.append("cloudmere: advancing the finale was refused: %s" % str(advanced))
			return
		if advanced["action"]["status"] == "scene_completed":
			finished = advanced
	if (
		advances != 4 or finished.is_empty()
		or not session.story_data()["completed_scene_ids"].has("verdant_finale")
		or not session.pending_triggers().has("cloudmere_ch1_windward")
		or session.pending_count < queued + 5
		or not session.dimension_unlock_status("cloudmere_isles")["unlocked"]
	):
		failures.append("cloudmere: completing the finale in four advances must unlock Cloudmere in that one snapshot: %s" % str(finished))
	if session.active_dimension_id() != "verdant_hollow":
		var verdant_entry: Dictionary = session.switch_dimension("verdant_hollow")
		if verdant_entry.get("status") != "saving":
			failures.append("cloudmere: Verdant Hollow must be enterable after Mend the Gateway.")
			return
	if session.generate_seed().get("status") != "saving":
		failures.append("cloudmere: could not change the Verdant board before leaving.")
		return
	var hollow_before: Dictionary = session.world_data()["dimensions"]["verdant_hollow"]
	var arrived: Dictionary = session.switch_dimension("cloudmere_isles")
	var world: Dictionary = session.world_data()
	var definition: Dictionary = content.dimensions.get_definition("cloudmere_isles")
	var slice: Dictionary = world["dimensions"].get("cloudmere_isles", {})
	var kinds: Array = []
	for cell: Dictionary in slice.get("board", {}).get("cells", []):
		kinds.append(cell["item_id"])
	kinds.sort()
	if (
		arrived.get("status") != "saving"
		or session.active_dimension_id() != "cloudmere_isles"
		or world["dimensions"]["verdant_hollow"] != hollow_before
		or slice["board"]["width"] != definition["board_width"] or slice["board"]["height"] != definition["board_height"]
		or kinds != ["moonflower_generator", "outbound_crate"]
		or slice["generator"]["active"] != true
		or slice["orders"] != {"active_order_id": null, "completed_order_ids": []}
	):
		failures.append("cloudmere: the first visit must create a fresh slice and leave Verdant untouched: %s" % str(slice))
	if session.generate_seed().get("status") != "saving":
		failures.append("cloudmere: could not play on the Cloudmere board.")
		return
	var cloud_before: Dictionary = session.world_data()["dimensions"]["cloudmere_isles"]
	var back: Dictionary = session.switch_dimension("verdant_hollow")
	if (
		back.get("status") != "saving" or back["action"]["first_visit"] != false
		or session.board_data() != hollow_before["board"]
		or session.world_data()["dimensions"]["cloudmere_isles"] != cloud_before
	):
		failures.append("cloudmere: returning to Verdant must restore its board exactly: %s" % str(back))
	var return_trip: Dictionary = session.switch_dimension("cloudmere_isles")
	if (
		return_trip.get("status") != "saving" or session.board_data() != cloud_before["board"]
		or session.world_data()["dimensions"]["verdant_hollow"] != hollow_before
	):
		failures.append("cloudmere: a later visit must restore the saved slice exactly: %s" % str(return_trip))
	var queued_before_noop: int = session.pending_count
	if session.switch_dimension("cloudmere_isles").get("status") == "saving" or session.pending_count != queued_before_noop:
		failures.append("cloudmere: switching to the active dimension must not save.")
	if session.switch_dimension("luminara_deep").get("status") != "locked" or session.switch_dimension("no_such_place").get("status") == "saving":
		failures.append("cloudmere: other locked or unknown dimensions must be refused.")
	if not FX.drain(session):
		failures.append("cloudmere: the queued snapshots were not written.")
		return
	var reopened: GameSession = FX.reopen(context)
	if reopened == null or FX.everything(reopened) != FX.everything(session):
		failures.append("cloudmere: a full reopen must restore every part of the state.")
		return
	if reopened.active_dimension_id() != "cloudmere_isles" or not reopened.unlocked_dimension_ids().has("cloudmere_isles") or not reopened.unlocked_dimension_ids().has("nursery"):
		failures.append("cloudmere: the reopened session must be in Cloudmere with both dimensions unlocked.")


func _test_story_scenes_chain_and_gate(failures: Array[String]) -> void:
	var context: Dictionary = FX.ready_context("prog_story", failures)
	if context.is_empty():
		return
	var session: GameSession = context["session"]
	var story_reset: Dictionary = {
		"active_scene_id": "", "active_line_index": 0,
		"completed_scene_ids": [], "completed_chapter_ids": [],
		"seen_character_ids": [], "pending_trigger_ids": ["verdant_ch1_last_open_door"]
	}
	(session.get("_story") as StoryState).load_data(story_reset)
	for refused: Dictionary in [
		session.begin_scene("not_a_scene"), session.advance_story(), session.begin_scene("nursery_fitch_arrives")
	]:
		if refused.get("status") == "saving":
			failures.append("story: an unknown scene, no active scene, or a locked chapter must be refused: %s" % str(refused))
	if session.pending_count != 0 or session.begin_scene("nursery_fitch_arrives").get("status") != "locked":
		failures.append("story: refused story actions must not queue snapshots.")
	var started: Dictionary = session.begin_scene("nursery_opening_01")
	if (
		started.get("status") != "saving" or session.story_data()["active_scene_id"] != "nursery_opening_01"
		or session.pending_triggers() != []
		or session.world_data()["current_story_chapter_id"] != "verdant_ch1_last_open_door"
		or session.begin_scene("nursery_opening_01").get("status") == "saving"
	):
		failures.append("story: beginning a scene must activate it, consume the chapter trigger, and block a second scene: %s" % str(session.story_data()))
	session.advance_story()
	session.advance_story()
	var chained: Dictionary = session.advance_story()
	var story: Dictionary = session.story_data()
	if (
		chained.get("status") != "saving" or chained["action"]["status"] != "scene_completed"
		or chained["action"]["next_scene_id"] != "nursery_arrival_02"
		or story["active_scene_id"] != "nursery_arrival_02" or story["active_line_index"] != 0
		or story["completed_scene_ids"] != ["nursery_opening_01"]
		or not story["completed_chapter_ids"].is_empty()
		or session.pending_triggers() != []
	):
		failures.append("story: finishing a scene must follow next_scene_id without completing the chapter: %s" % str(chained))
	if not FX.drain(session):
		failures.append("story: snapshots were not written.")
		return
	var reopened: GameSession = FX.reopen(context)
	if reopened == null or reopened.story_data() != story:
		failures.append("story: the active scene must survive reopening.")


func _test_session_without_world_content_is_unchanged(failures: Array[String]) -> void:
	var content: ContentRegistry = ContentRegistry.new()
	content.load_from_file()
	var storage: Variant = FX.FIXTURES.create_isolated_storage("prog_plain")
	var store: SaveStore = SaveStore.new()
	store.configure(storage, content.items)
	var session: GameSession = GameSession.new()
	session.configure(content.items, store, content.generators, content.orders)
	session.start_new_game(false, 5, 6)
	FX.drain(session)
	var world: Dictionary = session.world_data()
	if (
		session.has_world_content() or world["dimensions"]["verdant_hollow"]["board"]["cells"].size() != 1
		or not session.active_quests().is_empty() or session.pending_triggers() != []
		or session.quest_data()["active_quest_ids"] != []
	):
		failures.append("plain session: without world content a new game must hold one generator and no quests: %s" % str(world))
	for refused: Dictionary in [
		session.switch_dimension("cloudmere_isles"), session.install_upgrade("clear_the_courtyard"),
		session.begin_scene("nursery_opening_01"), session.advance_story()
	]:
		if refused.get("status") != "not_configured":
			failures.append("plain session: world actions must report not_configured: %s" % str(refused))
	var seed: Dictionary = session.generate_seed()
	if seed.get("status") != "saving" or session.quest_data()["active_quest_ids"] != [] or session.pending_triggers() != []:
		failures.append("plain session: gameplay must not run world rules without content.")
	FX.drain(session)
