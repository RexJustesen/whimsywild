extends RefCounted

# Shared screen audit for the world screens: touch targets, bounds, overlap, font size, text fit, and
# contrast, measured on the rendered rectangles. A view at 360 x 640 uses a half-scale stage, so the
# reference thresholds scale with the view width: 48 logical px is 96 design px at 720 x 1280.

const MIN_TARGET_LOGICAL: float = 48.0
const MIN_FONT_DESIGN: int = 32
const REFERENCE_WIDTH: float = 360.0
const CONTRAST_MINIMUM: float = 4.5
const CREAM: Color = Color("#fff3dd")


# Every visible Control under `root`, except the ones named in `skip` (and their children).
static func visible_controls(root: Node, skip: Array = []) -> Array[Control]:
	var found: Array[Control] = []
	for child: Node in root.get_children():
		if child is Control and (child as Control).visible and not skip.has(child.name):
			found.append(child as Control)
			found.append_array(visible_controls(child, skip))
	return found


static func rendered_rect(control: Control) -> Rect2:
	return control.get_global_transform() * Rect2(Vector2.ZERO, control.size)


# Layout of anchored children is deferred to the next frame, which these synchronous tests never
# reach, so a child anchored to fill its parent is measured as the rectangle the parent gives it.
static func _settled_rect(control: Control) -> Rect2:
	var parent: Control = control.get_parent() as Control
	if (
		parent != null and control.anchor_left == 0.0 and control.anchor_top == 0.0
		and control.anchor_right == 1.0 and control.anchor_bottom == 1.0
	):
		var origin: Vector2 = Vector2(control.offset_left, control.offset_top)
		var extent: Vector2 = parent.size - origin + Vector2(control.offset_right, control.offset_bottom)
		return parent.get_global_transform() * Rect2(origin, extent)
	return rendered_rect(control)


static func audit(root: Control, screen: String, view_size: Vector2, failures: Array[String], skip: Array = ["Backdrop", "Dim"]) -> void:
	var bounds: Rect2 = Rect2(Vector2.ZERO, view_size).grow(0.5)
	var minimum: float = MIN_TARGET_LOGICAL * view_size.x / REFERENCE_WIDTH - 0.5
	var minimum_font: float = float(MIN_FONT_DESIGN) * view_size.x / 720.0
	var buttons: Array[Button] = []
	for control: Control in visible_controls(root, skip):
		var rect: Rect2 = rendered_rect(control)
		var scrolled: bool = _inside_scroll(control)
		if control is Button:
			var button: Button = control
			buttons.append(button)
			if rect.size.x < minimum or rect.size.y < minimum:
				failures.append("%s: button '%s' is %.0fx%.0f; it must be at least %.0f px." % [screen, button.text, rect.size.x, rect.size.y, minimum + 0.5])
			if not scrolled and not bounds.encloses(rect):
				failures.append("%s: button '%s' leaves the view (%s)." % [screen, button.text, str(rect)])
			_check_button_text(button, screen, failures)
		elif control is Label and not (control as Label).text.is_empty():
			var label: Label = control
			var label_rect: Rect2 = _settled_rect(label)
			if not scrolled and not bounds.encloses(label_rect):
				failures.append("%s: label '%s' leaves the view (%s)." % [screen, label.text.left(24), str(label_rect)])
			_check_label(label, screen, failures)
		if (control is Button or control is Label) and _font_size(control) * rect.size.x / maxf(control.size.x, 1.0) < minimum_font - 0.01:
			failures.append("%s: '%s' is smaller than %d design px." % [screen, _text_of(control).left(24), MIN_FONT_DESIGN])
		if control is ScrollContainer and not bounds.encloses(rect):
			failures.append("%s: a scroll area leaves the view." % screen)
	for index: int in range(buttons.size()):
		for other: int in range(index + 1, buttons.size()):
			if (
				not _inside_scroll(buttons[index]) and not _inside_scroll(buttons[other])
				and rendered_rect(buttons[index]).intersects(rendered_rect(buttons[other]))
			):
				failures.append("%s: buttons '%s' and '%s' overlap." % [screen, buttons[index].text, buttons[other].text])


static func _check_button_text(button: Button, screen: String, failures: Array[String]) -> void:
	var font: Font = button.get_theme_font("font")
	var size: int = button.get_theme_font_size("font_size")
	var width: float = font.get_string_size(button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var style: StyleBox = button.get_theme_stylebox("normal")
	var available: float = button.size.x - style.get_content_margin(SIDE_LEFT) - style.get_content_margin(SIDE_RIGHT)
	if width > available:
		failures.append("%s: button '%s' needs %.0f px of text width but has %.0f." % [screen, button.text, width, available])
	var normal: StyleBoxFlat = button.get_theme_stylebox("normal") as StyleBoxFlat
	var disabled: StyleBoxFlat = button.get_theme_stylebox("disabled") as StyleBoxFlat
	var ratio: float = contrast(button.get_theme_color("font_color"), normal.bg_color)
	if button.disabled:
		ratio = contrast(button.get_theme_color("font_disabled_color"), disabled.bg_color)
	if ratio < CONTRAST_MINIMUM:
		failures.append("%s: button '%s' contrast %.2f:1 is below %.1f:1." % [screen, button.text, ratio, CONTRAST_MINIMUM])


static func _check_label(label: Label, screen: String, failures: Array[String]) -> void:
	var font: Font = label.get_theme_font("font")
	var size: int = label.get_theme_font_size("font_size")
	var box: Vector2 = _settled_rect(label).size / maxf(label.get_global_transform().get_scale().x, 0.001)
	var needed: Vector2 = font.get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, box.x if label.autowrap_mode != TextServer.AUTOWRAP_OFF else -1.0, size)
	if needed.x > box.x + 1.0 or needed.y > box.y + 1.0:
		failures.append("%s: label '%s' needs %.0fx%.0f but has %.0fx%.0f." % [screen, label.text.left(24), needed.x, needed.y, box.x, box.y])
	var ratio: float = contrast(label.get_theme_color("font_color"), _background_behind(label))
	if ratio < CONTRAST_MINIMUM:
		failures.append("%s: label '%s' contrast %.2f:1 is below %.1f:1." % [screen, label.text.left(24), ratio, CONTRAST_MINIMUM])


static func _background_behind(control: Control) -> Color:
	var node: Node = control.get_parent()
	while node != null:
		if node is Panel:
			var style: StyleBox = (node as Panel).get_theme_stylebox("panel")
			if style is StyleBoxFlat:
				return (style as StyleBoxFlat).bg_color
		node = node.get_parent()
	return CREAM


static func _inside_scroll(control: Control) -> bool:
	var node: Node = control.get_parent()
	while node != null:
		if node is ScrollContainer:
			return true
		node = node.get_parent()
	return false


static func _font_size(control: Control) -> float:
	return float(control.get_theme_font_size("font_size"))


static func _text_of(control: Control) -> String:
	return (control as Label).text if control is Label else (control as Button).text


static func contrast(foreground: Color, background: Color) -> float:
	var lighter: float = maxf(_luminance(foreground), _luminance(background))
	var darker: float = minf(_luminance(foreground), _luminance(background))
	return (lighter + 0.05) / (darker + 0.05)


static func _luminance(color: Color) -> float:
	var channels: Array[float] = []
	for value: float in [color.r, color.g, color.b]:
		channels.append(value / 12.92 if value <= 0.03928 else pow((value + 0.055) / 1.055, 2.4))
	return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]
