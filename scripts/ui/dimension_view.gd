extends Control
class_name DimensionView

# The gateway: every dimension with its state. Unlocked ones can be travelled to; locked ones show
# the plain-text requirements from the session and the Marks those requirements need. Only the
# current dimension's picture is ever loaded.

const ItemArtScript = preload("res://scripts/ui/item_art.gd")
const MergeFeedbackScript = preload("res://scripts/ui/merge_feedback.gd")

const MARKS_RECT: Rect2 = Rect2(14.0, 8.0, 692.0, 78.0)
const TITLE_RECT: Rect2 = Rect2(28.0, 96.0, 664.0, 60.0)
const LIST_RECT: Rect2 = Rect2(28.0, 164.0, 664.0, 880.0)
const MESSAGE_RECT: Rect2 = Rect2(28.0, 1050.0, 664.0, 78.0)
const NURSERY_RECT: Rect2 = Rect2(28.0, 1134.0, 324.0, 96.0)
const BACK_RECT: Rect2 = Rect2(368.0, 1134.0, 324.0, 96.0)
const CARD_WIDTH: float = 640.0
const CARD_MIN_HEIGHT: float = 150.0
const CARD_GAP: float = 10.0
const SWATCH_RECT: Rect2 = Rect2(12.0, 12.0, 96.0, 126.0)
const TEXT_LEFT: float = 124.0
const TEXT_WIDTH: float = 504.0
const NAME_RECT: Rect2 = Rect2(124.0, 8.0, 336.0, 48.0)
const STATE_RECT: Rect2 = Rect2(124.0, 56.0, 336.0, 44.0)
const DETAIL_TOP: float = 108.0
const TRAVEL_RECT: Rect2 = Rect2(466.0, 8.0, 166.0, 96.0)
const MARKS_ROW_HEIGHT: float = 44.0
const CARD_PADDING: float = 14.0

signal nursery_requested
signal board_requested
signal dimension_chosen(dimension_id: String)

var session: GameSession
var content: ContentRegistry
var stage: Control
var marks_bar: MarksBar
var list_scroll: ScrollContainer
var card_list: VBoxContainer
var message_panel: Panel
var message_label: Label
var nursery_button: Button
var back_button: Button
var travel_buttons: Dictionary = {}
var cards: Dictionary = {}
var _thumbnail_asset_id: String = ""


func _init() -> void:
	name = "DimensionView"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(UiKit.backdrop(null, 1.0))
	stage = UiKit.make_stage()
	add_child(stage)
	marks_bar = MarksBar.new()
	UiKit.place(marks_bar, MARKS_RECT)
	stage.add_child(marks_bar)
	var title_panel: Panel = UiKit.panel(UiKit.CREAM, UiKit.TEAL, 3)
	UiKit.place(title_panel, TITLE_RECT)
	var title: Label = UiKit.label("Gateway", UiKit.FONT_TITLE)
	title_panel.add_child(title)
	title.position = Vector2(16.0, 0.0)
	title.size = Vector2(620.0, TITLE_RECT.size.y)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	stage.add_child(title_panel)

	list_scroll = ScrollContainer.new()
	list_scroll.name = "DimensionScroll"
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiKit.place(list_scroll, LIST_RECT)
	card_list = VBoxContainer.new()
	card_list.add_theme_constant_override("separation", int(CARD_GAP))
	list_scroll.add_child(card_list)
	stage.add_child(list_scroll)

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

	nursery_button = UiKit.button("Hub", UiKit.FONT_BUTTON, UiKit.SAGE_LIGHT)
	nursery_button.name = "NurseryButton"
	UiKit.place(nursery_button, NURSERY_RECT)
	nursery_button.pressed.connect(func() -> void: nursery_requested.emit())
	stage.add_child(nursery_button)
	back_button = UiKit.button("Back to board", UiKit.FONT_BUTTON, UiKit.GOLD)
	back_button.name = "BackButton"
	UiKit.place(back_button, BACK_RECT)
	back_button.pressed.connect(func() -> void: board_requested.emit())
	stage.add_child(back_button)
	resized.connect(_fit)
	visibility_changed.connect(_on_visibility_changed)


func _ready() -> void:
	_fit()


func setup(game_session: GameSession, world_content: ContentRegistry) -> void:
	session = game_session
	content = world_content
	refresh()


func refresh() -> void:
	if session == null or content == null or not is_node_ready():
		return
	marks_bar.refresh_from(session)
	_release_thumbnail()
	for child: Node in card_list.get_children():
		card_list.remove_child(child)
		child.queue_free()
	travel_buttons.clear()
	cards.clear()
	var active_id: String = session.active_dimension_id()
	var nursery_card: Control = _build_nursery_card(active_id == "nursery")
	card_list.add_child(nursery_card)
	cards["nursery"] = nursery_card
	for dimension_id: String in content.dimensions.dimension_ids():
		var card: Control = _build_card(dimension_id, dimension_id == active_id)
		card_list.add_child(card)
		cards[dimension_id] = card


func show_message(text: String) -> void:
	message_label.text = text
	message_panel.visible = not text.is_empty()


# Travels to an unlocked dimension. The rejection reason is shown for anything else.
func travel_to(dimension_id: String) -> Dictionary:
	var result: Dictionary = session.switch_dimension(dimension_id)
	if str(result.get("status", "")) == "saving":
		show_message("")
		dimension_chosen.emit(dimension_id)
	else:
		show_message(str(result.get("message", "Could not travel there.")))
	return result


func release_art() -> void:
	_release_thumbnail()


func _build_nursery_card(is_current: bool) -> Control:
	var card: Panel = UiKit.panel(UiKit.PARCHMENT, UiKit.TEAL if is_current else UiKit.SAGE, 4 if is_current else 3)
	card.name = "Dimension_nursery"
	var swatch: Panel = UiKit.panel(UiKit.CREAM, UiKit.PLUM, 3)
	swatch.name = "Swatch"
	UiKit.place(swatch, SWATCH_RECT)
	if is_current and visible:
		_thumbnail_asset_id = "environment_nursery_neglected"
		var texture: Texture2D = ItemArtScript.background_texture("environment_nursery_neglected")
		if texture != null:
			var thumbnail: TextureRect = UiKit.icon(texture, SWATCH_RECT.size.x)
			thumbnail.name = "Thumbnail"
			thumbnail.size = SWATCH_RECT.size
			thumbnail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumbnail.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			swatch.add_child(thumbnail)
	card.add_child(swatch)
	var name_label: Label = UiKit.label("The Nursery", UiKit.FONT_BODY)
	name_label.name = "Name"
	UiKit.place(name_label, NAME_RECT)
	card.add_child(name_label)
	var state_label: Label = UiKit.label("You are here" if is_current else "Unlocked", UiKit.FONT_SMALL)
	state_label.name = "State"
	UiKit.place(state_label, STATE_RECT)
	card.add_child(state_label)
	var action: Button = UiKit.button("Here" if is_current else "Enter", UiKit.FONT_BUTTON, UiKit.GOLD if is_current else UiKit.SAGE_LIGHT)
	action.name = "Travel"
	action.disabled = is_current
	UiKit.place(action, TRAVEL_RECT)
	action.pressed.connect(func() -> void: travel_to("nursery"))
	card.add_child(action)
	travel_buttons["nursery"] = action
	card.custom_minimum_size = Vector2(CARD_WIDTH, CARD_MIN_HEIGHT)
	return card


func _build_card(dimension_id: String, is_current: bool) -> Control:
	var definition: Dictionary = content.dimensions.get_definition(dimension_id)
	var status: Dictionary = session.dimension_unlock_status(dimension_id)
	var unlocked: bool = bool(status["unlocked"])
	var card: Panel = UiKit.panel(UiKit.PARCHMENT if unlocked else Color("#ece4d4"), UiKit.TEAL if is_current else (UiKit.SAGE if unlocked else Color("#9a8f94")), 4 if is_current else 3)
	card.name = "Dimension_%s" % dimension_id

	var swatch: Panel = UiKit.panel(Color(str((definition["palette"] as Array)[0])), UiKit.PLUM, 3)
	swatch.name = "Swatch"
	swatch.clip_contents = true
	UiKit.place(swatch, SWATCH_RECT)
	if is_current and visible:
		_thumbnail_asset_id = str(definition.get("environment_asset_id", ""))
		var texture: Texture2D = ItemArtScript.background_texture(_thumbnail_asset_id)
		if texture != null:
			var thumbnail: TextureRect = UiKit.icon(texture, SWATCH_RECT.size.x)
			thumbnail.name = "Thumbnail"
			thumbnail.size = SWATCH_RECT.size
			thumbnail.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumbnail.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			swatch.add_child(thumbnail)
	card.add_child(swatch)

	var name_label: Label = UiKit.label(str(definition["display_name"]), UiKit.FONT_BODY)
	name_label.name = "Name"
	UiKit.place(name_label, NAME_RECT)
	name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	name_label.clip_text = true
	card.add_child(name_label)
	var state_label: Label = UiKit.label("You are here" if is_current else ("Unlocked" if unlocked else "Locked"), UiKit.FONT_SMALL, UiKit.PLUM if unlocked else UiKit.MUTED_INK)
	state_label.name = "State"
	UiKit.place(state_label, STATE_RECT)
	state_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	card.add_child(state_label)

	var detail_text: String = str(definition.get("subtitle", "")) if unlocked else "\n".join(status["missing"])
	var detail_height: float = ceilf(_text_height(detail_text, UiKit.FONT_SMALL, TEXT_WIDTH))
	var detail: Label = UiKit.label(detail_text, UiKit.FONT_SMALL, UiKit.PLUM if unlocked else UiKit.MUTED_INK)
	detail.name = "Detail"
	detail.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	UiKit.place(detail, Rect2(TEXT_LEFT, DETAIL_TOP, TEXT_WIDTH, detail_height))
	card.add_child(detail)

	var height: float = maxf(CARD_MIN_HEIGHT, DETAIL_TOP + detail_height + CARD_PADDING)
	var needed: Dictionary = {} if unlocked else _marks_needed(definition)
	if not needed.is_empty():
		var marks_row: Control = _build_marks_row(needed)
		marks_row.position = Vector2(TEXT_LEFT, DETAIL_TOP + detail_height + 6.0)
		card.add_child(marks_row)
		height += MARKS_ROW_HEIGHT + 6.0
	card.custom_minimum_size = Vector2(CARD_WIDTH, height)
	swatch.size.y = minf(SWATCH_RECT.size.y, height - 2.0 * SWATCH_RECT.position.y)
	if not unlocked:
		swatch.modulate = Color(1.0, 1.0, 1.0, 0.55)

	var travel: Button = UiKit.button("Here" if is_current else ("Travel" if unlocked else "Locked"), UiKit.FONT_BODY, UiKit.GOLD if unlocked and not is_current else UiKit.SAGE_LIGHT)
	travel.name = "Travel"
	UiKit.place(travel, TRAVEL_RECT)
	travel.disabled = is_current or not unlocked
	travel.pressed.connect(travel_to.bind(dimension_id))
	card.add_child(travel)
	travel_buttons[dimension_id] = travel
	return card


# The Marks a locked dimension still asks for: the cost of each missing upgrade and any balance goal.
func _marks_needed(definition: Dictionary) -> Dictionary:
	var needed: Dictionary = {}
	var installed: Array = session.nursery_data()["installed_upgrade_ids"]
	var prerequisites: Array = WorldProgress.dimension_prerequisites(
		content, str(definition["id"]), {"unlocked_dimension_ids": session.unlocked_dimension_ids()}
	)
	for record: Dictionary in prerequisites:
		match str(record["type"]):
			Prerequisite.TYPE_INSTALLED_UPGRADE:
				if installed.has(str(record["target_id"])):
					continue
				var requirements: Dictionary = content.nursery.get_definition(str(record["target_id"])).get("mark_requirements", {})
				for currency_id: String in requirements:
					if int(requirements[currency_id]) > 0:
						needed[currency_id] = int(needed.get(currency_id, 0)) + int(requirements[currency_id])
			Prerequisite.TYPE_BALANCE_AT_LEAST:
				var currency_id: String = str(record["currency_id"])
				if session.balance(currency_id) < int(record["amount"]):
					needed[currency_id] = maxi(int(needed.get(currency_id, 0)), int(record["amount"]))
	return needed


func _build_marks_row(needed: Dictionary) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "MarksNeeded"
	row.size = Vector2(TEXT_WIDTH, MARKS_ROW_HEIGHT)
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var heading: Label = UiKit.label("Marks needed:", UiKit.FONT_SMALL, UiKit.MUTED_INK)
	heading.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(heading)
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		if not needed.has(currency_id):
			continue
		var texture: Texture2D = ItemArtScript.mark_icon(currency_id)
		if texture != null:
			row.add_child(UiKit.icon(texture, 34.0))
		var amount: Label = UiKit.label(("x%d" % int(needed[currency_id])) if texture != null else "%d %s" % [int(needed[currency_id]), EconomyState.short_name(currency_id)], UiKit.FONT_SMALL)
		amount.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(amount)
	return row


func _text_height(text: String, font_size: int, width: float) -> float:
	var font: Font = ThemeDB.fallback_font
	return font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, font_size).y


func _release_thumbnail() -> void:
	if not _thumbnail_asset_id.is_empty():
		ItemArtScript.release_background(_thumbnail_asset_id)
	_thumbnail_asset_id = ""


func _on_visibility_changed() -> void:
	if visible:
		refresh()
	else:
		_release_thumbnail()


func _fit() -> void:
	UiKit.fit_stage(self, stage)
