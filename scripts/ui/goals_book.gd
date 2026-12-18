extends Control
class_name GoalsBook

const UiKitScript = preload("res://scripts/ui/ui_kit.gd")

signal closed

var session: GameSession
var hub_id: String = "nursery"
var panel: Panel
var title_label: Label
var current_label: Label
var progress_label: Label
var reward_label: Label
var list_label: Label
var tips_label: Label
var close_button: Button


func _init() -> void:
	name = "GoalsBook"
	panel = UiKitScript.panel(UiKitScript.CREAM, UiKitScript.PLUM, 4)
	panel.position = Vector2(28, 180)
	panel.size = Vector2(664, 920)
	add_child(panel)
	title_label = UiKitScript.label("Goals", UiKitScript.FONT_TITLE, UiKitScript.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
	title_label.position = Vector2(56, 202)
	title_label.size = Vector2(608, 72)
	add_child(title_label)
	current_label = UiKitScript.label("", UiKitScript.FONT_BODY)
	current_label.position = Vector2(60, 300)
	current_label.size = Vector2(600, 180)
	add_child(current_label)
	progress_label = UiKitScript.label("", UiKitScript.FONT_SMALL)
	progress_label.position = Vector2(60, 500)
	progress_label.size = Vector2(600, 72)
	add_child(progress_label)
	reward_label = UiKitScript.label("", UiKitScript.FONT_SMALL)
	reward_label.position = Vector2(60, 584)
	reward_label.size = Vector2(600, 72)
	add_child(reward_label)
	list_label = UiKitScript.label("", UiKitScript.FONT_SMALL)
	list_label.position = Vector2(60, 680)
	list_label.size = Vector2(600, 220)
	list_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(list_label)
	tips_label = UiKitScript.label("", UiKitScript.FONT_SMALL)
	tips_label.position = Vector2(60, 920)
	tips_label.size = Vector2(600, 120)
	tips_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(tips_label)
	close_button = UiKitScript.button("Close", UiKitScript.FONT_BUTTON, UiKitScript.GOLD)
	close_button.position = Vector2(220, 1040)
	close_button.size = Vector2(280, 96)
	close_button.pressed.connect(func() -> void:
		visible = false
		closed.emit()
	)
	add_child(close_button)
	visible = false


func configure(game_session: GameSession, active_hub_id: String) -> void:
	session = game_session
	hub_id = active_hub_id
	refresh()


func refresh() -> void:
	if session == null:
		return
	var current: Dictionary = session.current_goal(hub_id)
	if current.is_empty():
		current_label.text = "All revealed goals are complete."
		progress_label.text = ""
		reward_label.text = ""
	else:
		current_label.text = "%s\n%s" % [str(current["title"]), str(current["description"])]
		progress_label.text = str(current["progress_text"])
		reward_label.text = "Reward: %s" % str(current["reward_text"])
	var lines: Array[String] = []
	for goal: Dictionary in session.goal_list(hub_id):
		lines.append(("[x] " if bool(goal.get("done", false)) else "[ ] ") + str(goal["title"]))
	list_label.text = "Goals\n" + "\n".join(lines)
	var tips: Array[String] = []
	for introduction_id: String in session.tips():
		var definition: Dictionary = session._world_content.introductions.get_definition(introduction_id)
		if not definition.is_empty():
			tips.append(str(definition["title"]))
	tips_label.text = "Tips\n" + ("; ".join(tips) if not tips.is_empty() else "No tips seen yet.")
