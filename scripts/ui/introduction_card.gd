extends Control
class_name IntroductionCard

const UiKitScript = preload("res://scripts/ui/ui_kit.gd")

signal acknowledged(introduction_id: String)

var session: GameSession
var introduction_id: String = ""
var title_label: Label
var text_label: Label
var got_it_button: Button


func _init() -> void:
	name = "IntroductionCard"
	var panel: Panel = UiKitScript.panel(UiKitScript.CREAM, UiKitScript.PLUM, 4)
	panel.position = Vector2(60, 420)
	panel.size = Vector2(600, 440)
	add_child(panel)
	title_label = UiKitScript.label("", UiKitScript.FONT_TITLE, UiKitScript.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
	title_label.position = Vector2(80, 440)
	title_label.size = Vector2(560, 96)
	add_child(title_label)
	text_label = UiKitScript.label("", UiKitScript.FONT_BODY)
	text_label.position = Vector2(100, 560)
	text_label.size = Vector2(520, 180)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(text_label)
	got_it_button = UiKitScript.button("Got it", UiKitScript.FONT_BUTTON, UiKitScript.GOLD)
	got_it_button.position = Vector2(220, 748)
	got_it_button.size = Vector2(280, 96)
	got_it_button.pressed.connect(_acknowledge)
	add_child(got_it_button)
	visible = false


func setup(game_session: GameSession) -> void:
	session = game_session


func show_pending() -> bool:
	if session == null:
		return false
	var pending: Dictionary = session.pending_introduction()
	if pending.is_empty():
		visible = false
		introduction_id = ""
		return false
	introduction_id = str(pending["id"])
	title_label.text = str(pending["title"])
	text_label.text = str(pending["text"])
	visible = true
	return true


func _acknowledge() -> void:
	if session == null or introduction_id.is_empty():
		return
	var result: Dictionary = session.mark_introduction_seen(introduction_id)
	if str(result.get("status", "")) == "seen":
		acknowledged.emit(introduction_id)
		visible = false
