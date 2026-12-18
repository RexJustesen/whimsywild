extends Control
class_name HubView

const UiKitScript = preload("res://scripts/ui/ui_kit.gd")
const ItemArtScript = preload("res://scripts/ui/item_art.gd")
const MergeFeedbackScript = preload("res://scripts/ui/merge_feedback.gd")
const AreaSheetScript = preload("res://scripts/ui/area_sheet.gd")
const GoalsBookScript = preload("res://scripts/ui/goals_book.gd")
const IntroductionCardScript = preload("res://scripts/ui/introduction_card.gd")

signal area_requested(hub_id: String, area_id: String)
signal board_requested
signal gateway_requested
signal resident_requested(character_id: String)
signal scene_requested(scene_id: String)

var session: GameSession
var content: ContentRegistry
var hub_id: String = "nursery"
var area_buttons: Dictionary = {}
var board_icon_rect: Rect2 = Rect2(600, 1168, 96, 96)
var board_ready: bool = false
var stage: Control
var feedback: MergeFeedback
var board_icon: Button
var ready_badge: Label
var _backdrop: Control
var _backdrop_asset_id: String = ""
var _celebration: Dictionary = {}
var offered_scene_id: String = ""
var area_sheet: AreaSheet
var gateway_button: Button
var upgrades_page: Panel
var offer_panel: Control
var story_button: Button
var back_button: Button
var placeholder_label: Label
var goals_book: GoalsBook
var introduction_card: IntroductionCard
var goals_button: Button
var _highlighted_area_id: String = ""
var resident_buttons: Dictionary = {}


func _init() -> void:
	name = "HubView"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop = UiKitScript.backdrop(null, 0.08)
	add_child(_backdrop)
	stage = UiKitScript.make_stage()
	add_child(stage)
	feedback = MergeFeedbackScript.new()
	add_child(feedback)
	area_sheet = AreaSheetScript.new()
	area_sheet.visible = false
	area_sheet.size = Vector2(720, 1280)
	area_sheet.position = Vector2.ZERO
	area_sheet.cancelled.connect(func() -> void: area_sheet.visible = false)
	area_sheet.install_confirmed.connect(_on_install_confirmed)
	stage.add_child(area_sheet)
	goals_book = GoalsBookScript.new()
	goals_book.size = Vector2(720, 1280)
	goals_book.visible = false
	stage.add_child(goals_book)
	introduction_card = IntroductionCardScript.new()
	introduction_card.size = Vector2(720, 1280)
	introduction_card.visible = false
	stage.add_child(introduction_card)
	goals_button = UiKitScript.button("Goals", UiKitScript.FONT_BUTTON, UiKitScript.SAGE_LIGHT)
	goals_button.name = "GoalsButton"
	goals_button.position = Vector2(28, 110)
	goals_button.size = Vector2(664, 96)
	goals_button.pressed.connect(_open_goals)
	stage.add_child(goals_button)
	offer_panel = area_sheet
	upgrades_page = UiKitScript.panel(UiKitScript.CREAM, UiKitScript.PLUM, 4)
	upgrades_page.visible = false
	add_child(upgrades_page)
	gateway_button = UiKitScript.button("Gateway", UiKitScript.FONT_BUTTON, UiKitScript.SAGE_LIGHT)
	gateway_button.name = "GatewayButton"
	gateway_button.position = Vector2(28, 820)
	gateway_button.size = Vector2(324, 96)
	gateway_button.pressed.connect(func() -> void: gateway_requested.emit())
	gateway_button.visible = false
	stage.add_child(gateway_button)
	placeholder_label = UiKitScript.label("", UiKitScript.FONT_BODY, UiKitScript.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
	placeholder_label.name = "PlaceholderLabel"
	placeholder_label.position = Vector2(40, 350)
	placeholder_label.size = Vector2(640, 200)
	placeholder_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	placeholder_label.visible = false
	stage.add_child(placeholder_label)
	back_button = UiKitScript.button("Back to board", UiKitScript.FONT_BUTTON, UiKitScript.GOLD)
	back_button.name = "BackButton"
	back_button.position = Vector2(28, 1134)
	back_button.size = Vector2(664, 96)
	back_button.pressed.connect(func() -> void: board_requested.emit())
	back_button.visible = false
	stage.add_child(back_button)
	story_button = UiKitScript.button("Continue story", UiKitScript.FONT_BUTTON, UiKitScript.GOLD)
	story_button.visible = false
	story_button.position = Vector2(28, 110)
	story_button.size = Vector2(664, 96)
	story_button.pressed.connect(func() -> void: scene_requested.emit(offered_scene_id))
	story_button.visible = false
	stage.add_child(story_button)
	resized.connect(_fit)
	visibility_changed.connect(_on_visibility_changed)


func setup(game_session: GameSession, world_content: ContentRegistry, active_hub_id: String = "nursery") -> void:
	session = game_session
	content = world_content
	hub_id = active_hub_id
	area_requested.connect(_on_area_requested)
	goals_book.configure(game_session, active_hub_id)
	introduction_card.setup(game_session)
	introduction_card.acknowledged.connect(func(_introduction_id: String) -> void: refresh())
	refresh()


func refresh() -> void:
	_clear_area_controls()
	_clear_resident_controls()
	var view_data: Dictionary = {}
	if session != null:
		view_data = session.hub_view(hub_id)
	var hub: Dictionary = {}
	if content != null:
		hub = content.hubs.get_definition(hub_id)
		if hub.is_empty():
			hub = content.hubs.placeholder_hub(hub_id)
	if hub.is_empty():
		hub = _fallback_hub()
	var rect_array: Array = hub.get("board_icon_rect", [600, 1168, 96, 96])
	board_icon_rect = Rect2(
		float(rect_array[0]), float(rect_array[1]), float(rect_array[2]), float(rect_array[3])
	)
	_refresh_backdrop(str(hub.get("backdrop_asset_id", "")))
	var areas: Array = view_data.get("areas", hub.get("areas", []))
	for area: Dictionary in areas:
		_add_area(area)
	for resident: Dictionary in view_data.get("residents", []):
		_add_resident(resident)
	if session != null:
		var goal: Dictionary = session.current_goal(hub_id)
		_highlighted_area_id = str(goal.get("highlight_area_id", ""))
		if area_buttons.has(_highlighted_area_id):
			var highlight_button: Button = area_buttons[_highlighted_area_id]
			highlight_button.tooltip_text = "Current goal: %s" % str(goal.get("title", ""))
			highlight_button.modulate = Color(1.12, 1.12, 0.92)
	if goals_book != null:
		goals_book.configure(session, hub_id)
	if introduction_card != null:
		introduction_card.setup(session)
		introduction_card.show_pending()
		if introduction_card.visible:
			area_sheet.visible = false
			for area_id: String in area_buttons:
				area_buttons[area_id].visible = false
			for character_id: String in resident_buttons:
				resident_buttons[character_id].visible = false
			goals_button.visible = false
			story_button.visible = false
			if board_icon != null:
				board_icon.visible = false
			gateway_button.visible = false
	var is_placeholder: bool = bool(hub.get("placeholder", false))
	placeholder_label.visible = is_placeholder
	placeholder_label.text = str(hub.get("goal_text", "")) if is_placeholder else ""
	gateway_button.visible = is_placeholder
	if board_icon == null:
		board_icon = UiKitScript.button("", UiKitScript.FONT_BUTTON, UiKitScript.GOLD)
		board_icon.name = "BoardIcon"
		board_icon.tooltip_text = "Board"
		board_icon.icon = ItemArtScript.item_texture("outbound_crate")
		board_icon.expand_icon = true
		if board_icon.icon == null:
			board_icon.text = "Board"
		ready_badge = UiKitScript.label("!", UiKitScript.FONT_BUTTON, UiKitScript.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
		ready_badge.name = "ReadyBadge"
		ready_badge.position = Vector2(60, 0)
		ready_badge.size = Vector2(36, 40)
		board_icon.add_child(ready_badge)
		stage.add_child(board_icon)
		board_icon.pressed.connect(func() -> void: board_requested.emit())
	UiKitScript.place(board_icon, board_icon_rect)
	board_ready = bool(view_data.get("board_ready", false))
	ready_badge.visible = board_ready
	if story_button != null:
		story_button.visible = not offered_scene_id.is_empty()
	if introduction_card != null and introduction_card.visible:
		goals_button.visible = false
		story_button.visible = false
		gateway_button.visible = false
		board_icon.visible = false
		for area_id: String in area_buttons:
			area_buttons[area_id].visible = false
	else:
		goals_button.visible = not offered_scene_id.is_empty() == false


func show_celebration(area_id: String) -> void:
	_celebration[area_id] = Time.get_ticks_msec()
	if area_buttons.has(area_id):
		var button: Button = area_buttons[area_id]
		var tween: Tween = create_tween()
		tween.tween_property(button, "scale", Vector2(1.08, 1.08), 0.10)
		tween.tween_property(button, "scale", Vector2.ONE, 0.14)
	feedback.report_installed("The %s is restored." % area_id.replace("_", " ").capitalize())


func release_art() -> void:
	if not _backdrop_asset_id.is_empty():
		ItemArtScript.release_background(_backdrop_asset_id)
	_backdrop_asset_id = ""


func set_upgrades_open(open: bool) -> void:
	area_sheet.visible = open and (introduction_card == null or not introduction_card.visible)
	for area_id: String in area_buttons:
		area_buttons[area_id].visible = not open


func show_message(text: String) -> void:
	feedback.report_rejection(text)


func _open_goals() -> void:
	if goals_book == null:
		return
	goals_book.configure(session, hub_id)
	goals_book.visible = true


func show_story_offer(_scene_id: String, _text: String) -> void:
	area_sheet.visible = false
	offered_scene_id = _scene_id
	story_button.visible = true


func _on_area_requested(requested_hub_id: String, area_id: String) -> void:
	if area_id == "gateway_room" and session != null:
		var nursery: NurseryState = session.get("_nursery") as NurseryState
		if nursery != null and nursery.installed_upgrade_ids.has("mend_the_gateway"):
			gateway_requested.emit()
			return
	area_sheet.configure(requested_hub_id, area_id, session, content)
	stage.move_child(area_sheet, stage.get_child_count() - 1)
	area_sheet.visible = true


func _on_install_confirmed(area_id: String) -> void:
	area_sheet.visible = false
	refresh()
	show_celebration(area_id)


func _clear_resident_controls() -> void:
	for character_id: String in resident_buttons:
		var button: Button = resident_buttons[character_id]
		if button.get_parent() != null:
			button.get_parent().remove_child(button)
		button.free()
	resident_buttons.clear()


func _add_resident(resident: Dictionary) -> void:
	var character_id: String = str(resident.get("character_id", ""))
	var anchor: Array = resident.get("anchor", [360, 640])
	var scene_id: String = str(resident.get("scene_id", ""))
	var button: Button = UiKitScript.button(
		character_id.replace("_", " ").capitalize(),
		UiKitScript.FONT_SMALL,
		UiKitScript.SAGE_LIGHT
	)
	button.name = "Resident_%s" % character_id
	button.tooltip_text = scene_id if not scene_id.is_empty() else "Resident"
	button.position = Vector2(float(anchor[0]) - 96.0, float(anchor[1]) - 48.0)
	button.size = Vector2(192, 96)
	var portrait: Texture2D = ItemArtScript.portrait_texture(character_id)
	if portrait != null:
		button.text = ""
		var icon: TextureRect = UiKitScript.icon(portrait, 96)
		icon.position = Vector2(48, 0)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)
	if not scene_id.is_empty():
		button.pressed.connect(func() -> void: resident_requested.emit(character_id))
		button.pressed.connect(func() -> void: scene_requested.emit(scene_id))
	else:
		button.disabled = true
	stage.add_child(button)
	resident_buttons[character_id] = button


func _clear_area_controls() -> void:
	for area_id: String in area_buttons:
		var button: Button = area_buttons[area_id]
		button.get_parent().remove_child(button)
		button.free()
	area_buttons.clear()


func _add_area(area: Dictionary) -> void:
	var area_id: String = str(area.get("id", ""))
	var rect_array: Array = area.get("anchor_rect", [40, 250, 220, 220])
	var rect: Rect2 = Rect2(
		float(rect_array[0]), float(rect_array[1]), float(rect_array[2]), float(rect_array[3])
	)
	var state: String = str(area.get("state", "neglected"))
	var label_text: String = str(area.get("display_name", area_id.capitalize()))
	match area_id:
		"gateway_room":
			label_text = "Gateway"
		"seed_storage":
			label_text = "Storage"
		"research_loft":
			label_text = "Loft"
	var button: Button = UiKitScript.button(
		label_text,
		UiKitScript.FONT_SMALL,
		UiKitScript.SAGE_LIGHT if state == "neglected" else (
			UiKitScript.GOLD if state == "restored" else UiKitScript.TEAL
		)
	)
	button.tooltip_text = "PLACEHOLDER — %s" % state.capitalize()
	button.name = "Area_%s" % area_id
	button.clip_text = true
	UiKitScript.place(button, rect)
	button.pressed.connect(func() -> void: area_requested.emit(hub_id, area_id))
	stage.add_child(button)
	area_buttons[area_id] = button
	var piece_texture: Texture2D = ItemArtScript.hub_piece_texture(hub_id, area_id, state)
	if piece_texture != null:
		button.text = ""
		var icon: TextureRect = UiKitScript.icon(piece_texture, minf(rect.size.x, rect.size.y))
		icon.position = (rect.size - icon.size) * 0.5
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(icon)
	else:
		var state_label: Label = UiKitScript.label(
			state.capitalize(), UiKitScript.FONT_SMALL, UiKitScript.PLUM, HORIZONTAL_ALIGNMENT_CENTER
		)
		state_label.name = "StateLabel"
		state_label.position = Vector2(0, rect.size.y * 0.65)
		state_label.size = Vector2(rect.size.x, rect.size.y * 0.25)
		button.add_child(state_label)
	if state != "neglected" and str(area.get("feature_id", "")) != "":
		var effect_chip: Label = UiKitScript.label(
			str(area.get("effect_text", "Feature restored")),
			UiKitScript.FONT_SMALL,
			UiKitScript.PLUM,
			HORIZONTAL_ALIGNMENT_CENTER
		)
		effect_chip.name = "FeatureChip"
		effect_chip.position = Vector2(4, 4)
		effect_chip.size = Vector2(rect.size.x - 8, 56)
		effect_chip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.add_child(effect_chip)


func _refresh_backdrop(asset_id: String) -> void:
	if not visible:
		return
	if not asset_id.is_empty() and asset_id == _backdrop_asset_id:
		return
	if not _backdrop_asset_id.is_empty():
		ItemArtScript.release_background(_backdrop_asset_id)
	_backdrop_asset_id = asset_id
	var texture: Texture2D = ItemArtScript.hub_backdrop_texture(hub_id) if not asset_id.is_empty() else null
	remove_child(_backdrop)
	_backdrop.queue_free()
	_backdrop = UiKitScript.backdrop(texture, 0.08)
	add_child(_backdrop)
	move_child(_backdrop, 0)


func _fallback_hub() -> Dictionary:
	return {
		"id": "nursery", "display_name": "The Nursery", "board_owner_id": "nursery",
		"backdrop_asset_id": "environment_nursery_neglected",
		"board_icon_rect": [600, 1168, 96, 96],
		"areas": [
			{"id": "courtyard", "display_name": "Courtyard", "anchor_rect": [40, 250, 220, 220],
			 "pieces": {"neglected": "hub_nursery_courtyard_neglected"}, "feature_id": "courtyard_feature",
			 "state": "neglected"}
		]
	}


func _fit() -> void:
	UiKitScript.fit_stage(self, stage)


func _on_visibility_changed() -> void:
	if visible:
		refresh()
	else:
		release_art()
