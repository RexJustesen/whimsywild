extends Control
class_name DialogueView

# Shows the active story scene one line at a time. The session owns the story position
# (session.story_data()); every Next or tap calls session.advance_story(), and the view re-reads
# the position, so a saved game resumes on the same line. All text comes from the dialogue and
# character catalogs.

const ItemArtScript = preload("res://scripts/ui/item_art.gd")

const PANEL_RECT: Rect2 = Rect2(28.0, 740.0, 664.0, 460.0)
const CHIP_TOP: float = 678.0
const CHIP_HEIGHT: float = 58.0
const CHIP_MIN_WIDTH: float = 240.0
const TEXT_RECT: Rect2 = Rect2(48.0, 756.0, 624.0, 336.0)
const HINT_RECT: Rect2 = Rect2(48.0, 1100.0, 430.0, 88.0)
const NEXT_RECT: Rect2 = Rect2(492.0, 1096.0, 180.0, 96.0)
const PORTRAIT_TOP: float = 360.0
const PORTRAIT_SIZE: Vector2 = Vector2(320.0, 392.0)
const PORTRAIT_LEFT: float = 40.0
const PORTRAIT_CENTER: float = 200.0
const PORTRAIT_RIGHT: float = 360.0
const DIM_COLOR: Color = Color(0.286, 0.196, 0.267, 0.6)
const CHIP_COLORS: Array[Color] = [
	Color("#c5d1b4"), Color("#b4d8d5"), Color("#f0cdbd"), Color("#f6e0a8"), Color("#eec2cf")
]

signal scene_completed(scene_id: String)
signal closed

var session: GameSession
var content: ContentRegistry
var stage: Control
var speaker_chip: Panel
var speaker_label: Label
var line_label: Label
var hint_label: Label
var next_button: Button
var portrait_rect: TextureRect
var notice_text: String = ""
var _open: bool = false
var _shown_scene_id: String = ""
var _shown_line_index: int = -1


func _init() -> void:
	name = "DialogueView"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.name = "Dim"
	dim.color = DIM_COLOR
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	stage = UiKit.make_stage()
	add_child(stage)

	portrait_rect = UiKit.icon(null, PORTRAIT_SIZE.x)
	portrait_rect.name = "Portrait"
	portrait_rect.size = PORTRAIT_SIZE
	portrait_rect.visible = false
	stage.add_child(portrait_rect)

	var panel: Panel = UiKit.panel(UiKit.CREAM, UiKit.PLUM, 4)
	panel.name = "DialoguePanel"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.place(panel, PANEL_RECT)
	stage.add_child(panel)

	speaker_chip = UiKit.panel(CHIP_COLORS[0], UiKit.PLUM, 3)
	speaker_chip.name = "SpeakerChip"
	speaker_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speaker_label = UiKit.label("", UiKit.FONT_BUTTON, UiKit.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
	speaker_label.name = "SpeakerName"
	speaker_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	speaker_chip.add_child(speaker_label)
	speaker_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.add_child(speaker_chip)

	line_label = UiKit.label("", UiKit.FONT_DIALOGUE)
	line_label.name = "LineText"
	line_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	UiKit.place(line_label, TEXT_RECT)
	stage.add_child(line_label)

	hint_label = UiKit.label("", UiKit.FONT_SMALL, UiKit.MUTED_INK)
	hint_label.name = "Hint"
	UiKit.place(hint_label, HINT_RECT)
	stage.add_child(hint_label)

	next_button = UiKit.button("Next", UiKit.FONT_BUTTON, UiKit.GOLD)
	next_button.name = "NextButton"
	UiKit.place(next_button, NEXT_RECT)
	next_button.pressed.connect(advance)
	stage.add_child(next_button)
	resized.connect(_fit)
	gui_input.connect(_on_gui_input)


func _ready() -> void:
	_fit()


func setup(game_session: GameSession, world_content: ContentRegistry) -> void:
	session = game_session
	content = world_content


func is_open() -> bool:
	return _open


# Shows the scene the session says is active, on its saved line. False when none is active.
func open_active_scene() -> bool:
	if session == null or content == null:
		return false
	var story: Dictionary = session.story_data()
	if str(story["active_scene_id"]).is_empty():
		return false
	_open = true
	visible = true
	_render()
	return true


# Starts a scene through the session (for example from a pending trigger) and shows it. Returns
# the session result so the caller can explain a refusal.
func begin_scene(scene_id: String) -> Dictionary:
	if session == null or content == null:
		return {"status": "not_configured", "message": "Story is unavailable."}
	var result: Dictionary = session.begin_scene(scene_id)
	if str(result.get("status", "")) == "saving":
		open_active_scene()
	return result


# Moves to the next line; after the last line the scene completes and the next linked scene (if
# any) starts, otherwise the overlay closes.
func advance() -> Dictionary:
	if not _open or session == null:
		return {"status": "rejected", "message": "No scene is open."}
	var result: Dictionary = session.advance_story()
	if str(result.get("status", "")) != "saving":
		notice_text = str(result.get("message", ""))
		hint_label.text = notice_text
		return result
	notice_text = ""
	var action: Dictionary = result.get("action", {})
	if str(action.get("status", "")) == "scene_completed":
		scene_completed.emit(str(action.get("completed_scene_id", "")))
	if str(session.story_data()["active_scene_id"]).is_empty():
		close()
	else:
		_render()
	return result


func close() -> void:
	if not _open:
		return
	_open = false
	visible = false
	_shown_scene_id = ""
	_shown_line_index = -1
	portrait_rect.texture = null
	closed.emit()


# The line currently shown: {"scene_id", "line_index", "line_count", "speaker_id", "speaker_name", "text"}.
func current_line() -> Dictionary:
	var story: Dictionary = session.story_data()
	var scene: Dictionary = content.dialogue.get_scene(str(story["active_scene_id"]))
	var lines: Array = scene.get("dialogue_lines", [])
	var index: int = int(story["active_line_index"])
	if scene.is_empty() or index >= lines.size():
		return {}
	var line: Dictionary = lines[index]
	var speaker_id: String = str(line["speaker_id"])
	return {
		"scene_id": str(story["active_scene_id"]), "line_index": index, "line_count": lines.size(),
		"speaker_id": speaker_id,
		"speaker_name": str(content.characters.get_definition(speaker_id).get("full_name", speaker_id)),
		"text": str(line["text"]), "expression_id": str(line.get("expression_id", "")),
		"position": str(line.get("position", "center"))
	}


func _render() -> void:
	var line: Dictionary = current_line()
	if line.is_empty():
		close()
		return
	_shown_scene_id = str(line["scene_id"])
	_shown_line_index = int(line["line_index"])
	speaker_label.text = str(line["speaker_name"])
	line_label.text = str(line["text"])
	var last_line: bool = int(line["line_index"]) + 1 >= int(line["line_count"])
	next_button.text = "Done" if last_line else "Next"
	hint_label.text = "Tap to continue  %d/%d" % [int(line["line_index"]) + 1, int(line["line_count"])]
	var chip_color: Color = CHIP_COLORS[absi(str(line["speaker_id"]).hash()) % CHIP_COLORS.size()]
	speaker_chip.add_theme_stylebox_override("panel", UiKit.panel_style(chip_color, UiKit.PLUM, 3, 28))
	var chip_font: Font = speaker_label.get_theme_font("font")
	var chip_width: float = chip_font.get_string_size(
		speaker_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, UiKit.FONT_BUTTON
	).x + 48.0
	chip_width = clampf(chip_width, CHIP_MIN_WIDTH, PANEL_RECT.size.x)
	UiKit.place(speaker_chip, Rect2(PANEL_RECT.position.x, CHIP_TOP, chip_width, CHIP_HEIGHT))
	var portrait: Texture2D = ItemArtScript.portrait_texture(str(line["speaker_id"]), str(line["expression_id"]))
	portrait_rect.texture = portrait
	portrait_rect.visible = portrait != null
	if portrait != null:
		var x: float = {"left": PORTRAIT_LEFT, "right": PORTRAIT_RIGHT}.get(str(line["position"]), PORTRAIT_CENTER)
		portrait_rect.position = Vector2(x, PORTRAIT_TOP)


func _fit() -> void:
	UiKit.fit_stage(self, stage)


# A tap or click anywhere advances. Pointer events synthesized from touch are skipped because the
# touch itself is handled, so one press never advances twice.
func _on_gui_input(event: InputEvent) -> void:
	if handle_pointer(event):
		accept_event()


func handle_pointer(event: InputEvent) -> bool:
	if not _open or event.device == InputEvent.DEVICE_ID_EMULATION:
		return false
	var pressed: bool = false
	if event is InputEventScreenTouch:
		pressed = (event as InputEventScreenTouch).pressed and not (event as InputEventScreenTouch).canceled
	elif event is InputEventMouseButton:
		pressed = (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT
	if not pressed:
		return false
	advance()
	return true
