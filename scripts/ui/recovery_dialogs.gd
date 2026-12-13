extends Node
class_name RecoveryDialogs

signal action_requested(action: String, value: String)

var message: String = ""
var current_dialog: AcceptDialog
var body_label: Label
var option_buttons: Array[Button] = []


func show_candidates(candidates: Array, details: String = "") -> void:
	var lines: Array[String] = [
		"Choose a player state. Neither state is identified as the last saved state."
	]
	if not details.is_empty():
		lines.append("Save metadata: %s" % details)
	var options: Array[Dictionary] = []
	for candidate: Dictionary in candidates:
		var id: String = str(candidate.get("id", ""))
		options.append({
			"label": "%s\n%s" % [str(candidate.get("label", id)), str(candidate.get("summary", ""))],
			"action": "candidate:" + id,
			"height": 192,
			"font_size": 42
		})
	options.append({"label": "Quit", "action": "quit"})
	_present("Choose a player state", "\n\n".join(lines), options)


func show_save_error(details: String) -> void:
	_present("Saving failed",
		"%s\n\nRecent progress may be lost if you quit." % details,
		[
			{"label": "Retry saving", "action": "retry_save"},
			{"label": "Quit", "action": "quit"}
		]
	)


func show_load_error(details: String) -> void:
	_present("Could not load progress",
		"%s\n\nExisting save data will be preserved before starting a new game." % details,
		[
			{"label": "Retry loading", "action": "retry_load"},
			{"label": "New game", "action": "new_game"},
			{"label": "Quit", "action": "quit"}
		]
	)


func show_new_game_confirmation() -> void:
	_present("Start a new game?",
		"Existing save data will be copied before it is replaced. This cannot be undone in-game.",
		[
			{"label": "Start new game", "action": "confirm_new_game"},
			{"label": "Cancel", "action": "retry_load"}
		]
	)


func show_pending_quit() -> void:
	_present("Saving in progress",
		"Recent progress may be lost if you quit before saving finishes.",
		[
			{"label": "Wait", "action": "wait"},
			{"label": "Quit anyway", "action": "quit"}
		]
	)


func _present(title: String, body: String, options: Array[Dictionary]) -> void:
	if current_dialog != null:
		current_dialog.hide()
		current_dialog.queue_free()
	message = body
	current_dialog = AcceptDialog.new()
	current_dialog.title = title
	current_dialog.exclusive = true
	var dialog_theme: Theme = Theme.new()
	dialog_theme.set_font_size("title_font_size", "Window", 42)
	current_dialog.theme = dialog_theme
	add_child(current_dialog)
	current_dialog.get_ok_button().hide()
	var content: VBoxContainer = VBoxContainer.new()
	content.custom_minimum_size = Vector2(620, 0)
	content.add_theme_constant_override("separation", 12)
	current_dialog.add_child(content)
	body_label = Label.new()
	body_label.text = body
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_font_size_override("font_size", 40)
	body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	scroll.add_child(body_label)
	option_buttons.clear()
	for option: Dictionary in options:
		var button: Button = Button.new()
		button.text = str(option["label"])
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size = Vector2(0, int(option.get("height", 112)))
		button.add_theme_font_size_override("font_size", int(option.get("font_size", 48)))
		button.pressed.connect(_on_action.bind(str(option["action"])))
		content.add_child(button)
		option_buttons.append(button)
	current_dialog.canceled.connect(_on_cancelled)
	current_dialog.popup_centered(Vector2i(680, 0))


func _on_action(action: String) -> void:
	if current_dialog != null:
		current_dialog.hide()
	if action.begins_with("candidate:"):
		action_requested.emit("candidate", action.trim_prefix("candidate:"))
	else:
		action_requested.emit(action, "")


func _on_cancelled() -> void:
	if current_dialog != null:
		current_dialog.call_deferred("popup_centered")
