extends Control
class_name HubView

const UiKitScript = preload("res://scripts/ui/ui_kit.gd")
const ItemArtScript = preload("res://scripts/ui/item_art.gd")
const MergeFeedbackScript = preload("res://scripts/ui/merge_feedback.gd")
const AreaSheetScript = preload("res://scripts/ui/area_sheet.gd")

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
	refresh()


func refresh() -> void:
	_clear_area_controls()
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
	if area_buttons.is_empty() and hub.get("placeholder", false):
		pass
	if board_icon == null:
		board_icon = UiKitScript.button("", UiKitScript.FONT_BUTTON, UiKitScript.GOLD)
		board_icon.name = "BoardIcon"
		board_icon.tooltip_text = "Board"
		stage.add_child(board_icon)
		board_icon.pressed.connect(func() -> void: board_requested.emit())
	UiKitScript.place(board_icon, board_icon_rect)
	board_ready = bool(view_data.get("board_ready", false))
	if story_button != null:
		story_button.visible = not offered_scene_id.is_empty()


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
	area_sheet.visible = open
	for area_id: String in area_buttons:
		area_buttons[area_id].visible = not open


func show_message(text: String) -> void:
	feedback.report_rejection(text)


func show_story_offer(_scene_id: String, _text: String) -> void:
	area_sheet.visible = false
	offered_scene_id = _scene_id
	story_button.visible = true


func _on_area_requested(requested_hub_id: String, area_id: String) -> void:
	area_sheet.configure(requested_hub_id, area_id, session, content)
	area_sheet.visible = true


func _on_install_confirmed(upgrade_id: String) -> void:
	if session == null or upgrade_id.is_empty():
		return
	var result: Dictionary = session.install_upgrade(upgrade_id)
	if str(result.get("status", "")) == "saving":
		area_sheet.visible = false
		show_celebration(str(result.get("action", {}).get("upgrade_id", "")))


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
		UiKitScript.SAGE_LIGHT if state == "neglected" else UiKitScript.GOLD
	)
	button.tooltip_text = "PLACEHOLDER — %s" % state.capitalize()
	button.name = "Area_%s" % area_id
	button.clip_text = true
	UiKitScript.place(button, rect)
	button.pressed.connect(func() -> void: area_requested.emit(hub_id, area_id))
	stage.add_child(button)
	area_buttons[area_id] = button
	var piece_asset_id: String = str(area.get("piece_asset_id", ""))
	var piece_texture: Texture2D = ItemArtScript.hub_piece_texture(hub_id, area_id, state)
	if piece_texture != null:
		var icon: TextureRect = UiKitScript.icon(piece_texture, minf(rect.size.x, rect.size.y))
		icon.position = rect.position
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(icon)
		stage.move_child(icon, stage.get_child_count() - 1)


func _refresh_backdrop(asset_id: String) -> void:
	if asset_id.is_empty():
		return
	if not visible:
		return
	if asset_id == _backdrop_asset_id:
		return
	if not _backdrop_asset_id.is_empty():
		ItemArtScript.release_background(_backdrop_asset_id)
	_backdrop_asset_id = asset_id
	var texture: Texture2D = ItemArtScript.background_texture(asset_id)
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
