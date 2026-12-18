extends Control
class_name NurseryView

# The Nursery screen: the restored-stage backdrop, the Marks, the gateway and upgrade buttons, and the
# order tray that the outbound crates fill. Every number and name comes from the session and the
# content catalogs; the view only presents them and forwards button presses.

const ItemArtScript = preload("res://scripts/ui/item_art.gd")
const MergeFeedbackScript = preload("res://scripts/ui/merge_feedback.gd")

const MARKS_RECT: Rect2 = Rect2(14.0, 8.0, 692.0, 78.0)
const TITLE_RECT: Rect2 = Rect2(28.0, 96.0, 664.0, 60.0)
const MESSAGE_RECT: Rect2 = Rect2(28.0, 626.0, 664.0, 84.0)
const STORY_RECT: Rect2 = Rect2(28.0, 716.0, 664.0, 96.0)
const GATEWAY_RECT: Rect2 = Rect2(28.0, 820.0, 324.0, 96.0)
const UPGRADES_RECT: Rect2 = Rect2(368.0, 820.0, 324.0, 96.0)
const TRAY_RECT: Rect2 = Rect2(28.0, 924.0, 664.0, 204.0)
const BACK_RECT: Rect2 = Rect2(28.0, 1134.0, 664.0, 96.0)
const PAGE_RECT: Rect2 = Rect2(28.0, 96.0, 664.0, 1120.0)
const PAGE_CLOSE_RECT: Rect2 = Rect2(448.0, 8.0, 196.0, 96.0)
const PAGE_SCROLL_RECT: Rect2 = Rect2(12.0, 112.0, 640.0, 996.0)
const OFFER_RECT: Rect2 = Rect2(60.0, 400.0, 600.0, 396.0)
const ROW_SIZE: Vector2 = Vector2(620.0, 120.0)
const REASON_TOP: float = 104.0
const REASON_WIDTH: float = 592.0
const ROW_GAP: float = 8.0
const ACTION_SIZE: Vector2 = Vector2(190.0, 96.0)
const SLOT_SIZE: float = 140.0
const SLOT_GAP: float = 18.0
const SLOT_TOP: float = 56.0
const SLOT_PICTURE: float = 88.0
const BACKDROP_VEIL_ALPHA: float = 0.12

signal gateway_requested
signal board_requested
signal scene_requested(scene_id: String)

var session: GameSession
var content: ContentRegistry
var stage: Control
var marks_bar: MarksBar
var title_label: Label
var restored_label: Label
var message_panel: Panel
var message_label: Label
var story_button: Button
var gateway_button: Button
var upgrades_button: Button
var back_button: Button
var tray_title: Label
var tray_panel: Panel
var tray_slots: Array[Panel] = []
var upgrades_page: Panel
var upgrade_scroll: ScrollContainer
var upgrade_list: VBoxContainer
var upgrade_buttons: Dictionary = {}
var upgrade_close_button: Button
var offer_panel: Panel
var offer_label: Label
var offer_watch_button: Button
var offer_later_button: Button
var feedback: MergeFeedback
var offered_scene_id: String = ""
var _backdrop: Control
var _backdrop_asset_id: String = ""
var _offer_scene_id: String = ""


func _init() -> void:
	name = "NurseryView"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop = UiKit.backdrop(null, BACKDROP_VEIL_ALPHA)
	add_child(_backdrop)
	stage = UiKit.make_stage()
	add_child(stage)
	feedback = MergeFeedbackScript.new()
	feedback.feedback_changed.connect(_on_feedback_changed)
	add_child(feedback)
	_build_main_page()
	_build_upgrades_page()
	_build_offer_panel()
	resized.connect(_fit)
	visibility_changed.connect(_on_visibility_changed)


func _ready() -> void:
	_fit()


func setup(game_session: GameSession, world_content: ContentRegistry) -> void:
	session = game_session
	content = world_content
	refresh()


# Re-reads the session: Marks, stage art, tray, upgrade states, and the story offer.
func refresh() -> void:
	if session == null or content == null or not is_node_ready():
		return
	marks_bar.refresh_from(session)
	var nursery: Dictionary = session.nursery_data()
	restored_label.text = "Restored %d/%d" % [int(nursery["nursery_stage"]), NurseryState.MAX_STAGE]
	_refresh_backdrop(int(nursery["nursery_stage"]))
	_refresh_tray()
	_refresh_upgrades(nursery)
	story_button.visible = not offered_scene_id.is_empty()


func show_message(text: String) -> void:
	message_label.text = text
	message_panel.visible = not text.is_empty()


func set_upgrades_open(open: bool) -> void:
	upgrades_page.visible = open
	if open:
		offer_panel.visible = false


func show_story_offer(scene_id: String, text: String) -> void:
	_offer_scene_id = scene_id
	offer_label.text = text
	offer_panel.visible = true
	upgrades_page.visible = false


# Releases the held environment image, e.g. while another screen is in front.
func release_art() -> void:
	if not _backdrop_asset_id.is_empty():
		ItemArtScript.release_background(_backdrop_asset_id)
	_backdrop_asset_id = ""
	_set_backdrop(null)


func install(upgrade_id: String) -> Dictionary:
	var result: Dictionary = session.install_upgrade(upgrade_id)
	if str(result.get("status", "")) != "saving":
		show_message(str(result.get("message", "That upgrade cannot be installed yet.")))
		refresh()
		return result
	var definition: Dictionary = content.nursery.get_definition(upgrade_id)
	feedback.report_installed("%s is ready." % str(definition.get("display_name", upgrade_id)))
	refresh()
	var scene_id: String = str(definition.get("narrative_scene_id", ""))
	if not scene_id.is_empty() and not session.story_data()["completed_scene_ids"].has(scene_id):
		show_story_offer(scene_id, "%s is done. A new scene is ready to watch." % str(definition.get("display_name", upgrade_id)))
	return result


func _build_main_page() -> void:
	marks_bar = MarksBar.new()
	UiKit.place(marks_bar, MARKS_RECT)
	stage.add_child(marks_bar)

	var title_panel: Panel = UiKit.panel(UiKit.CREAM, UiKit.TEAL, 3)
	UiKit.place(title_panel, TITLE_RECT)
	title_label = UiKit.label("The Nursery", UiKit.FONT_TITLE)
	title_panel.add_child(title_label)
	title_label.position = Vector2(16.0, 0.0)
	title_label.size = Vector2(380.0, TITLE_RECT.size.y)
	title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	restored_label = UiKit.label("", UiKit.FONT_SMALL, UiKit.MUTED_INK, HORIZONTAL_ALIGNMENT_RIGHT)
	title_panel.add_child(restored_label)
	restored_label.position = Vector2(400.0, 0.0)
	restored_label.size = Vector2(250.0, TITLE_RECT.size.y)
	restored_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	stage.add_child(title_panel)

	message_panel = UiKit.panel(UiKit.PARCHMENT, UiKit.PLUM, 3)
	message_panel.name = "MessagePanel"
	UiKit.place(message_panel, MESSAGE_RECT)
	message_label = UiKit.label("", UiKit.FONT_SMALL, UiKit.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
	message_panel.add_child(message_label)
	message_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	message_label.offset_left = 10.0
	message_label.offset_right = -10.0
	message_panel.visible = false
	stage.add_child(message_panel)

	story_button = UiKit.button("Continue story", UiKit.FONT_BUTTON, UiKit.GOLD)
	story_button.name = "StoryButton"
	UiKit.place(story_button, STORY_RECT)
	story_button.visible = false
	story_button.pressed.connect(func() -> void: scene_requested.emit(offered_scene_id))
	stage.add_child(story_button)

	gateway_button = UiKit.button("Gateway", UiKit.FONT_BUTTON, UiKit.SAGE_LIGHT)
	gateway_button.name = "GatewayButton"
	UiKit.place(gateway_button, GATEWAY_RECT)
	gateway_button.pressed.connect(func() -> void: gateway_requested.emit())
	stage.add_child(gateway_button)

	upgrades_button = UiKit.button("Upgrades", UiKit.FONT_BUTTON, UiKit.SAGE_LIGHT)
	upgrades_button.name = "UpgradesButton"
	UiKit.place(upgrades_button, UPGRADES_RECT)
	upgrades_button.pressed.connect(func() -> void: set_upgrades_open(true))
	stage.add_child(upgrades_button)

	tray_panel = UiKit.panel(UiKit.CREAM, UiKit.TERRACOTTA, 3)
	tray_panel.name = "TrayPanel"
	UiKit.place(tray_panel, TRAY_RECT)
	tray_title = UiKit.label("Order tray", UiKit.FONT_BUTTON)
	tray_panel.add_child(tray_title)
	tray_title.position = Vector2(16.0, 6.0)
	tray_title.size = Vector2(630.0, 48.0)
	tray_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	var slot_count: int = session.tray_capacity() if session != null else NurseryTrayState.TRAY_CAPACITY
	var row_width: float = float(slot_count) * SLOT_SIZE + float(slot_count - 1) * SLOT_GAP
	for index: int in range(slot_count):
		var slot: Panel = UiKit.panel(UiKit.PARCHMENT, UiKit.SAGE, 3)
		slot.name = "TraySlot%d" % index
		slot.position = Vector2((TRAY_RECT.size.x - row_width) * 0.5 + float(index) * (SLOT_SIZE + SLOT_GAP), SLOT_TOP)
		slot.size = Vector2(SLOT_SIZE, SLOT_SIZE)
		var picture: TextureRect = UiKit.icon(null, SLOT_PICTURE)
		picture.name = "Picture"
		picture.position = Vector2((SLOT_SIZE - SLOT_PICTURE) * 0.5, 4.0)
		slot.add_child(picture)
		var caption: Label = UiKit.label("", UiKit.FONT_SMALL, UiKit.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
		caption.name = "Caption"
		caption.autowrap_mode = TextServer.AUTOWRAP_OFF
		caption.clip_text = true
		caption.position = Vector2(4.0, 94.0)
		caption.size = Vector2(SLOT_SIZE - 8.0, 42.0)
		slot.add_child(caption)
		tray_panel.add_child(slot)
		tray_slots.append(slot)
	stage.add_child(tray_panel)

	back_button = UiKit.button("Back to board", UiKit.FONT_BUTTON, UiKit.GOLD)
	back_button.name = "BackButton"
	UiKit.place(back_button, BACK_RECT)
	back_button.pressed.connect(func() -> void: board_requested.emit())
	stage.add_child(back_button)


func _build_upgrades_page() -> void:
	upgrades_page = UiKit.panel(UiKit.CREAM, UiKit.PLUM, 4)
	upgrades_page.name = "UpgradesPage"
	UiKit.place(upgrades_page, PAGE_RECT)
	upgrades_page.visible = false
	var heading: Label = UiKit.label("Upgrades", UiKit.FONT_TITLE)
	heading.position = Vector2(20.0, 8.0)
	heading.size = Vector2(400.0, 96.0)
	heading.autowrap_mode = TextServer.AUTOWRAP_OFF
	upgrades_page.add_child(heading)
	upgrade_close_button = UiKit.button("Close", UiKit.FONT_BUTTON, UiKit.GOLD)
	upgrade_close_button.name = "CloseUpgradesButton"
	UiKit.place(upgrade_close_button, PAGE_CLOSE_RECT)
	upgrade_close_button.pressed.connect(func() -> void: set_upgrades_open(false))
	upgrades_page.add_child(upgrade_close_button)
	upgrade_scroll = ScrollContainer.new()
	upgrade_scroll.name = "UpgradeScroll"
	upgrade_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiKit.place(upgrade_scroll, PAGE_SCROLL_RECT)
	upgrade_list = VBoxContainer.new()
	upgrade_list.add_theme_constant_override("separation", int(ROW_GAP))
	upgrade_scroll.add_child(upgrade_list)
	upgrades_page.add_child(upgrade_scroll)
	stage.add_child(upgrades_page)


func _build_offer_panel() -> void:
	offer_panel = UiKit.panel(UiKit.CREAM, UiKit.PLUM, 4)
	offer_panel.name = "StoryOffer"
	UiKit.place(offer_panel, OFFER_RECT)
	offer_panel.visible = false
	var heading: Label = UiKit.label("Story ready", UiKit.FONT_TITLE, UiKit.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
	heading.position = Vector2(20.0, 16.0)
	heading.size = Vector2(560.0, 64.0)
	offer_panel.add_child(heading)
	offer_label = UiKit.label("", UiKit.FONT_BODY, UiKit.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
	offer_label.position = Vector2(24.0, 90.0)
	offer_label.size = Vector2(552.0, 170.0)
	offer_panel.add_child(offer_label)
	offer_watch_button = UiKit.button("Watch now", UiKit.FONT_BUTTON, UiKit.GOLD)
	offer_watch_button.name = "WatchButton"
	UiKit.place(offer_watch_button, Rect2(24.0, 276.0, 272.0, 96.0))
	offer_watch_button.pressed.connect(_on_offer_watch)
	offer_panel.add_child(offer_watch_button)
	offer_later_button = UiKit.button("Later", UiKit.FONT_BUTTON, UiKit.SAGE_LIGHT)
	offer_later_button.name = "LaterButton"
	UiKit.place(offer_later_button, Rect2(304.0, 276.0, 272.0, 96.0))
	offer_later_button.pressed.connect(func() -> void: offer_panel.visible = false)
	offer_panel.add_child(offer_later_button)
	stage.add_child(offer_panel)


func _refresh_backdrop(nursery_stage: int) -> void:
	if not visible:
		return
	var asset_id: String = ItemArtScript.nursery_asset_id(nursery_stage)
	if asset_id == _backdrop_asset_id and _backdrop.has_node("Picture") == not asset_id.is_empty():
		return
	if not _backdrop_asset_id.is_empty() and _backdrop_asset_id != asset_id:
		ItemArtScript.release_background(_backdrop_asset_id)
	_backdrop_asset_id = asset_id
	_set_backdrop(ItemArtScript.background_texture(asset_id) if not asset_id.is_empty() else null)


func _set_backdrop(texture: Texture2D) -> void:
	remove_child(_backdrop)
	_backdrop.queue_free()
	_backdrop = UiKit.backdrop(texture, BACKDROP_VEIL_ALPHA)
	add_child(_backdrop)
	move_child(_backdrop, 0)


func _refresh_tray() -> void:
	var slots: Array = session.world_data().get("nursery_tray", {}).get("slots", [])
	var capacity: int = session.tray_capacity()
	if tray_slots.size() != capacity:
		for old_slot: Panel in tray_slots:
			old_slot.queue_free()
		tray_slots.clear()
		var row_width: float = float(capacity) * SLOT_SIZE + float(capacity - 1) * SLOT_GAP
		for index: int in range(capacity):
			var slot: Panel = UiKit.panel(UiKit.PARCHMENT, UiKit.SAGE, 3)
			slot.name = "TraySlot%d" % index
			slot.position = Vector2((TRAY_RECT.size.x - row_width) * 0.5 + float(index) * (SLOT_SIZE + SLOT_GAP), SLOT_TOP)
			slot.size = Vector2(SLOT_SIZE, SLOT_SIZE)
			var picture: TextureRect = UiKit.icon(null, SLOT_PICTURE)
			picture.name = "Picture"
			picture.position = Vector2((SLOT_SIZE - SLOT_PICTURE) * 0.5, 4.0)
			slot.add_child(picture)
			var caption: Label = UiKit.label("", UiKit.FONT_SMALL, UiKit.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
			caption.name = "Caption"
			caption.autowrap_mode = TextServer.AUTOWRAP_OFF
			caption.position = Vector2(4.0, 96.0)
			caption.size = Vector2(SLOT_SIZE - 8.0, 36.0)
			slot.add_child(caption)
			tray_panel.add_child(slot)
			tray_slots.append(slot)
	tray_title.text = "Order tray  %d/%d" % [slots.size(), tray_slots.size()]
	for index: int in range(tray_slots.size()):
		var slot: Panel = tray_slots[index]
		var picture: TextureRect = slot.get_node("Picture")
		var caption: Label = slot.get_node("Caption")
		if index >= slots.size():
			picture.texture = null
			caption.text = "Empty"
			caption.add_theme_color_override("font_color", UiKit.MUTED_INK)
			slot.tooltip_text = ""
			continue
		var item_id: String = str(slots[index]["item_id"])
		var item_name: String = str(content.items.get_definition(item_id).get("display_name", item_id))
		picture.texture = ItemArtScript.item_texture(item_id)
		caption.text = item_name.split(" ", false)[-1]
		caption.add_theme_color_override("font_color", UiKit.PLUM)
		slot.tooltip_text = "%s from %s" % [item_name, str(content.dimensions.get_definition(str(slots[index]["origin_dimension_id"])).get("display_name", ""))]


func _refresh_upgrades(nursery: Dictionary) -> void:
	for child: Node in upgrade_list.get_children():
		upgrade_list.remove_child(child)
		child.queue_free()
	upgrade_buttons.clear()
	var installed: Array = nursery["installed_upgrade_ids"]
	for upgrade_id: String in content.nursery.upgrade_ids():
		upgrade_list.add_child(_build_upgrade_row(upgrade_id, installed.has(upgrade_id)))


func _build_upgrade_row(upgrade_id: String, installed: bool) -> Control:
	var definition: Dictionary = content.nursery.get_definition(upgrade_id)
	var check: Dictionary = session.can_install_upgrade(upgrade_id)
	var available: bool = bool(check["ok"]) and not installed
	var outline: Color = UiKit.SAGE if installed else (UiKit.GOLD if available else Color("#9a8f94"))
	var row: Panel = UiKit.panel(UiKit.SAGE_LIGHT if installed else UiKit.PARCHMENT, outline, 4 if available else 3)
	row.name = "Upgrade_%s" % upgrade_id
	var name_label: Label = UiKit.label(str(definition["display_name"]), UiKit.FONT_BODY)
	name_label.name = "Name"
	name_label.position = Vector2(14.0, 6.0)
	name_label.size = Vector2(396.0, 46.0)
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.clip_text = true
	row.add_child(name_label)
	var cost_row: HBoxContainer = HBoxContainer.new()
	cost_row.name = "Cost"
	cost_row.position = Vector2(14.0, 54.0)
	cost_row.size = Vector2(396.0, 44.0)
	cost_row.add_theme_constant_override("separation", 8)
	cost_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var requirements: Dictionary = definition["mark_requirements"]
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		var amount: int = int(requirements.get(currency_id, 0))
		if amount <= 0:
			continue
		var texture: Texture2D = ItemArtScript.mark_icon(currency_id)
		if texture != null:
			cost_row.add_child(UiKit.icon(texture, 36.0))
		var amount_label: Label = UiKit.label(("x%d" % amount) if texture != null else "%d %s" % [amount, EconomyState.short_name(currency_id)], UiKit.FONT_BODY)
		amount_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		cost_row.add_child(amount_label)
	row.add_child(cost_row)
	var reason: String = "Installed" if installed else ("Ready to install" if available else str(check["reason"]))
	var reason_height: float = ceilf(ThemeDB.fallback_font.get_multiline_string_size(reason, HORIZONTAL_ALIGNMENT_LEFT, REASON_WIDTH, UiKit.FONT_SMALL).y)
	var reason_label: Label = UiKit.label(reason, UiKit.FONT_SMALL, UiKit.PLUM if available or installed else UiKit.MUTED_INK)
	reason_label.name = "Reason"
	reason_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	reason_label.position = Vector2(14.0, REASON_TOP)
	reason_label.size = Vector2(REASON_WIDTH, reason_height)
	row.add_child(reason_label)
	row.custom_minimum_size = Vector2(ROW_SIZE.x, maxf(ROW_SIZE.y, REASON_TOP + reason_height + 10.0))
	var action: Button = UiKit.button("Installed" if installed else ("Install" if available else "Locked"), UiKit.FONT_BODY, UiKit.GOLD if available else UiKit.SAGE_LIGHT)
	action.name = "Action"
	action.disabled = not available
	action.position = Vector2(416.0, 8.0)
	action.size = ACTION_SIZE
	action.pressed.connect(install.bind(upgrade_id))
	row.add_child(action)
	upgrade_buttons[upgrade_id] = action
	return row


func _on_offer_watch() -> void:
	offer_panel.visible = false
	scene_requested.emit(_offer_scene_id)


func _on_feedback_changed(_kind: String, message: String, _revision: int) -> void:
	show_message(message)
	message_panel.pivot_offset = message_panel.size * 0.5
	var tween: Tween = create_tween()
	tween.tween_property(message_panel, "scale", Vector2(1.035, 1.035), 0.09)
	tween.tween_property(message_panel, "scale", Vector2.ONE, 0.12)


func _on_visibility_changed() -> void:
	if visible:
		refresh()
	else:
		release_art()


func _fit() -> void:
	UiKit.fit_stage(self, stage)
