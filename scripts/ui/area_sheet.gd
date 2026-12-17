extends Control
class_name AreaSheet

const UiKitScript = preload("res://scripts/ui/ui_kit.gd")

signal install_confirmed(area_id: String)
signal cancelled

var session: GameSession
var title_label: Label
var effect_label: Label
var cost_label: Label
var confirm_button: Button
var cancel_button: Button
var _upgrade_id: String = ""
var _area_id: String = ""


func _init() -> void:
	name = "AreaSheet"
	var background: Panel = UiKitScript.panel()
	background.position = Vector2(32, 320)
	background.size = Vector2(656, 620)
	add_child(background)
	title_label = UiKitScript.label("Area", UiKitScript.FONT_TITLE, UiKitScript.PLUM, HORIZONTAL_ALIGNMENT_CENTER)
	title_label.position = Vector2(40, 360)
	title_label.size = Vector2(640, 96)
	add_child(title_label)
	effect_label = UiKitScript.label("This area is ready to restore.", UiKitScript.FONT_BODY)
	effect_label.position = Vector2(60, 480)
	effect_label.size = Vector2(600, 160)
	effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(effect_label)
	cost_label = UiKitScript.label("", UiKitScript.FONT_SMALL)
	cost_label.position = Vector2(60, 660)
	cost_label.size = Vector2(600, 120)
	add_child(cost_label)
	confirm_button = UiKitScript.button("Install", UiKitScript.FONT_BUTTON, UiKitScript.GOLD)
	confirm_button.position = Vector2(60, 820)
	confirm_button.size = Vector2(280, 96)
	confirm_button.pressed.connect(_confirm)
	add_child(confirm_button)
	cancel_button = UiKitScript.button("Cancel", UiKitScript.FONT_BUTTON, UiKitScript.SAGE_LIGHT)
	cancel_button.position = Vector2(380, 820)
	cancel_button.size = Vector2(280, 96)
	cancel_button.pressed.connect(func() -> void: cancelled.emit())
	add_child(cancel_button)


func configure(hub_id: String, area_id: String, game_session: GameSession, world_content: ContentRegistry) -> void:
	session = game_session
	_area_id = area_id
	title_label.text = area_id.capitalize()
	effect_label.text = "This area is ready to restore."
	cost_label.text = ""
	_upgrade_id = ""
	confirm_button.disabled = true
	if session != null:
		var data: Dictionary = session.area_sheet(hub_id, area_id)
		if not data.is_empty():
			title_label.text = str(data.get("title", area_id.capitalize()))
			effect_label.text = str(data.get("effect_text", "This area is ready to restore."))
			_upgrade_id = str(data.get("next_upgrade_id", ""))
			var cost: Dictionary = data.get("cost", {})
			var parts: Array[String] = []
			for currency_id: String in EconomyState.KNOWN_CURRENCIES:
				var amount: int = int(cost.get(currency_id, 0))
				if amount > 0:
					parts.append("%d %s" % [amount, EconomyState.short_name(currency_id)])
			if _upgrade_id.is_empty():
				cost_label.text = "No upgrade available"
			else:
				cost_label.text = "Cost: " + ", ".join(parts) if not parts.is_empty() else "No Marks cost"
			var missing_prerequisites: Array = data.get("missing_prerequisites", [])
			if not missing_prerequisites.is_empty():
				cost_label.text += "\n" + "; ".join(missing_prerequisites)
			var missing_marks: Dictionary = data.get("missing_marks", {})
			for currency_id: String in EconomyState.KNOWN_CURRENCIES:
				if int(missing_marks.get(currency_id, 0)) > 0:
					cost_label.text += "\nNeeds %d more %s" % [
						int(missing_marks[currency_id]), EconomyState.display_name(currency_id)
					]
			confirm_button.disabled = not bool(data.get("installable", false))


func _confirm() -> void:
	if session == null or _upgrade_id.is_empty() or confirm_button.disabled:
		return
	var result: Dictionary = session.install_upgrade(_upgrade_id)
	if str(result.get("status", "")) == "saving":
		confirm_button.disabled = true
		install_confirmed.emit(_area_id)
	else:
		cost_label.text = str(result.get("message", "The upgrade could not be installed."))
