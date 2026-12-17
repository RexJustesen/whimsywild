extends Control
class_name GameShell

# The application shell: owns the screens (board, nursery, gateway) and the dialogue overlay, loads the
# world content, and wires them to the one GameSession that the BoardView creates. The board is used
# unchanged as a child; every other screen reads and acts through that session.

const BoardViewScript = preload("res://scripts/ui/board_view.gd")
const DialogueViewScript = preload("res://scripts/ui/dialogue_view.gd")
const HubViewScript = preload("res://scripts/ui/hub_view.gd")
const DimensionViewScript = preload("res://scripts/ui/dimension_view.gd")

# The scene offered after the player's first completed order.
const FIRST_ORDER_SCENE_ID: String = "nursery_order_06"
const STORY_MARK: String = " !"

enum Screen { BOARD, NURSERY, DIMENSIONS }

var save_storage: Object
var initial_board_width: int = BoardState.DEFAULT_WIDTH
var initial_board_height: int = BoardState.DEFAULT_HEIGHT
var content_path: String = ContentRegistry.DEFAULT_MANIFEST_PATH
var content: ContentRegistry
var content_error: String = ""
var board_view: BoardView
var nursery_view: HubView
var dimension_view: DimensionView
var dialogue_view: DialogueView
var current_screen: Screen = Screen.BOARD
var session: GameSession
var _declined_scene_ids: Array[String] = []
var _initial_hub_shown: bool = false


func _ready() -> void:
	var loaded: ContentRegistry = ContentRegistry.new()
	if loaded.load_from_file(content_path):
		content = loaded
	else:
		content_error = loaded.error_message
	board_view = BoardViewScript.new()
	board_view.name = "BoardView"
	board_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_view.save_storage = save_storage
	board_view.initial_board_width = initial_board_width
	board_view.initial_board_height = initial_board_height
	if content != null:
		board_view.attach_world_content(content)
	add_child(board_view)
	session = board_view.session
	if content == null or session == null:
		if not content_error.is_empty():
			board_view.feedback.report_rejection("World content could not be loaded: %s" % content_error)
		return
	board_view.nursery_requested.connect(show_screen.bind(Screen.NURSERY))
	board_view.gateway_requested.connect(show_screen.bind(Screen.DIMENSIONS))
	nursery_view = HubViewScript.new()
	nursery_view.gateway_requested.connect(show_screen.bind(Screen.DIMENSIONS))
	nursery_view.board_requested.connect(show_screen.bind(Screen.BOARD))
	nursery_view.scene_requested.connect(begin_scene)
	add_child(nursery_view)
	dimension_view = DimensionViewScript.new()
	dimension_view.nursery_requested.connect(show_screen.bind(Screen.NURSERY))
	dimension_view.board_requested.connect(show_screen.bind(Screen.BOARD))
	dimension_view.dimension_chosen.connect(_on_dimension_chosen)
	add_child(dimension_view)
	dialogue_view = DialogueViewScript.new()
	dialogue_view.closed.connect(_on_dialogue_closed)
	add_child(dialogue_view)
	nursery_view.setup(session, content)
	dimension_view.setup(session, content)
	dialogue_view.setup(session, content)


func _process(_delta: float) -> void:
	if dialogue_view == null or session == null:
		return
	if session.state == "ready" and not _initial_hub_shown:
		_initial_hub_shown = true
		show_screen(Screen.NURSERY)
	_sync_input()
	if session.state != "ready" or dialogue_view.is_open():
		return
	if dialogue_view.open_active_scene():
		if str(session.story_data()["active_scene_id"]).begins_with("nursery_"):
			show_screen(Screen.NURSERY)
		_sync_input()
		return
	var scene_id: String = _automatic_scene_id()
	if not scene_id.is_empty() and not _declined_scene_ids.has(scene_id):
		if (session.story_data()["completed_scene_ids"] as Array).is_empty():
			show_screen(Screen.NURSERY)
		var result: Dictionary = begin_scene(scene_id)
		if str(result.get("status", "")) not in ["saving", "queue_full", "not_ready"]:
			_declined_scene_ids.append(scene_id)
	_update_story_marks()


func show_screen(screen: Screen) -> void:
	if content == null:
		return
	current_screen = screen
	board_view.visible = screen == Screen.BOARD
	nursery_view.offered_scene_id = offered_scene_id()
	nursery_view.visible = screen == Screen.NURSERY
	dimension_view.visible = screen == Screen.DIMENSIONS
	if screen == Screen.NURSERY:
		nursery_view.hub_id = session.active_dimension_id()
		nursery_view.set_upgrades_open(false)
		nursery_view.refresh()
	elif screen == Screen.DIMENSIONS:
		dimension_view.refresh()
	_sync_input()


# Starts a scene through the session and shows the dialogue overlay. Returns the session result;
# a refusal (for example locked prerequisites) is explained in the nursery.
func begin_scene(scene_id: String) -> Dictionary:
	var result: Dictionary = dialogue_view.begin_scene(scene_id)
	_sync_input()
	if str(result.get("status", "")) != "saving" and nursery_view != null:
		nursery_view.show_message(str(result.get("message", "That scene is not ready yet.")))
	return result


# The first scene of the first chapter whose trigger is pending, or "" when nothing is waiting.
func offered_scene_id() -> String:
	if session == null or content == null:
		return ""
	var completed: Array = session.story_data()["completed_scene_ids"]
	for chapter_id: String in session.pending_triggers():
		for scene_id: Variant in content.dialogue.get_chapter(chapter_id).get("scene_ids", []):
			if not completed.has(str(scene_id)):
				return str(scene_id)
	return ""


# Scenes that start by themselves: the opening of a brand-new game, and the scene that follows the
# first completed order.
func _automatic_scene_id() -> String:
	var story: Dictionary = session.story_data()
	var completed: Array = story["completed_scene_ids"]
	if completed.is_empty():
		return offered_scene_id()
	if (
		not (session.order_data()["completed_order_ids"] as Array).is_empty()
		and not completed.has(FIRST_ORDER_SCENE_ID) and content.dialogue.has_scene(FIRST_ORDER_SCENE_ID)
	):
		return FIRST_ORDER_SCENE_ID
	return ""


func _update_story_marks() -> void:
	var waiting: bool = not offered_scene_id().is_empty()
	var label: String = "Hub" + (STORY_MARK if waiting else "")
	if board_view.nursery_button != null and board_view.nursery_button.text != label:
		board_view.nursery_button.text = label


func _on_dimension_chosen(_dimension_id: String) -> void:
	board_view.refresh_world()
	show_screen(Screen.NURSERY)


func _on_dialogue_closed() -> void:
	board_view.refresh_world()
	nursery_view.offered_scene_id = offered_scene_id()
	nursery_view.refresh()
	_sync_input()


func _sync_input() -> void:
	board_view.input_enabled = current_screen == Screen.BOARD and not dialogue_view.is_open()
