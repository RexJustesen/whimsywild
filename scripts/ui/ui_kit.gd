extends RefCounted
class_name UiKit

# Shared layout constants and widget builders for the world screens (nursery, gateway, dialogue).
# All screens lay out in the 720 x 1280 design space and are scaled to fit as a whole by
# fit_stage(). Palette values are the ones in docs/ART_BIBLE.md.

const DESIGN_SIZE: Vector2 = Vector2(720.0, 1280.0)
# 48 logical px at the 360 x 640 reference view is 96 px in the 720 x 1280 design space.
const MIN_TARGET: float = 96.0
const MARGIN: float = 28.0
const CONTENT_WIDTH: float = 664.0
const BUTTON_HEIGHT: float = 96.0
const GAP: float = 12.0

const FONT_TITLE: int = 44
const FONT_BUTTON: int = 36
const FONT_BODY: int = 32
const FONT_SMALL: int = 32
const FONT_DIALOGUE: int = 36

const CREAM: Color = Color("#fff3dd")
const PLUM: Color = Color("#493244")
const SAGE: Color = Color("#82956c")
const TEAL: Color = Color("#5d9c98")
const TERRACOTTA: Color = Color("#c97858")
const GOLD: Color = Color("#e9ba5c")
const ROSE: Color = Color("#b85f78")
const PARCHMENT: Color = Color("#fffaf0")
const SAGE_LIGHT: Color = Color("#dce5cf")
const MUTED_INK: Color = Color("#5a4a55")


static func fit_stage(view: Control, stage: Control) -> void:
	var viewport_size: Vector2 = view.size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = DESIGN_SIZE
	var scale: float = minf(viewport_size.x / DESIGN_SIZE.x, viewport_size.y / DESIGN_SIZE.y)
	stage.scale = Vector2(scale, scale)
	stage.position = (viewport_size - DESIGN_SIZE * scale) * 0.5


# A design-space container (720 x 1280) that passes pointer events to its children only.
static func make_stage() -> Control:
	var stage: Control = Control.new()
	stage.name = "Stage"
	stage.custom_minimum_size = DESIGN_SIZE
	stage.size = DESIGN_SIZE
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return stage


static func place(control: Control, rect: Rect2) -> void:
	control.position = rect.position
	control.size = rect.size


static func label(
	text_value: String, font_size: int = FONT_BODY, font_color: Color = PLUM,
	alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT
) -> Label:
	var result: Label = Label.new()
	result.text = text_value
	result.horizontal_alignment = alignment
	result.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", font_color)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


static func button(text_value: String, font_size: int = FONT_BUTTON, fill: Color = SAGE_LIGHT) -> Button:
	var result: Button = Button.new()
	result.text = text_value
	result.focus_mode = Control.FOCUS_NONE
	result.clip_text = true
	result.add_theme_font_size_override("font_size", font_size)
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		result.add_theme_color_override(color_name, PLUM)
	result.add_theme_color_override("font_disabled_color", MUTED_INK)
	result.add_theme_stylebox_override("normal", panel_style(fill, PLUM, 3))
	result.add_theme_stylebox_override("hover", panel_style(fill.lightened(0.1), PLUM, 4))
	result.add_theme_stylebox_override("pressed", panel_style(fill.darkened(0.1), PLUM, 4))
	result.add_theme_stylebox_override("disabled", panel_style(Color("#e4e0d6"), Color("#9a8f94"), 2))
	return result


static func panel(fill: Color = CREAM, outline: Color = TERRACOTTA, outline_width: int = 3) -> Panel:
	var result: Panel = Panel.new()
	result.add_theme_stylebox_override("panel", panel_style(fill, outline, outline_width))
	return result


static func panel_style(fill: Color, outline: Color, outline_width: int, radius: int = 14) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = outline
	style.set_border_width_all(outline_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 10.0
	style.content_margin_right = 10.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style


static func icon(texture: Texture2D, side: float) -> TextureRect:
	var result: TextureRect = TextureRect.new()
	result.texture = texture
	result.custom_minimum_size = Vector2(side, side)
	result.size = Vector2(side, side)
	result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


# A cover-scaled background image with a cream veil so foreground text stays readable.
static func backdrop(texture: Texture2D, veil_alpha: float) -> Control:
	var holder: Control = Control.new()
	holder.name = "Backdrop"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var base: ColorRect = ColorRect.new()
	base.color = CREAM
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_child(base)
	if texture != null:
		var picture: TextureRect = TextureRect.new()
		picture.name = "Picture"
		picture.texture = texture
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.add_child(picture)
		var veil: ColorRect = ColorRect.new()
		veil.name = "Veil"
		veil.color = Color(CREAM.r, CREAM.g, CREAM.b, veil_alpha)
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		holder.add_child(veil)
	return holder
