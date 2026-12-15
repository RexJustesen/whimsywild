extends Panel
class_name MarksBar

# The bronze, silver, and gold Mark counts with their icons, shared by the world screens. Without an
# icon file the tier name is shown instead, so a tier is never colour-only.

const ItemArtScript = preload("res://scripts/ui/item_art.gd")

const ICON_SIDE: float = 50.0
const COUNT_FONT_SIZE: int = 38

var count_labels: Dictionary = {}
var _shown: Dictionary = {}


func _init() -> void:
	name = "MarksBar"
	add_theme_stylebox_override("panel", UiKit.panel_style(UiKit.CREAM, UiKit.GOLD, 3))
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "MarksRow"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 36)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		var slot: HBoxContainer = HBoxContainer.new()
		slot.add_theme_constant_override("separation", 10)
		slot.alignment = BoxContainer.ALIGNMENT_CENTER
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var texture: Texture2D = ItemArtScript.mark_icon(currency_id)
		var icon: TextureRect = UiKit.icon(texture, ICON_SIDE)
		icon.visible = texture != null
		icon.tooltip_text = EconomyState.display_name(currency_id)
		slot.add_child(icon)
		var count: Label = UiKit.label("0", COUNT_FONT_SIZE)
		count.autowrap_mode = TextServer.AUTOWRAP_OFF
		slot.add_child(count)
		row.add_child(slot)
		count_labels[currency_id] = count
	refresh_counts({})


# balances maps currency id to amount; missing tiers read 0.
func refresh_counts(balances: Dictionary) -> void:
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		var amount: int = int(balances.get(currency_id, 0))
		if _shown.get(currency_id, -1) == amount:
			continue
		_shown[currency_id] = amount
		var prefix: String = "" if ItemArtScript.mark_icon(currency_id) != null else EconomyState.short_name(currency_id) + " "
		(count_labels[currency_id] as Label).text = "%s%s" % [prefix, EconomyState.compact(amount)]


func refresh_from(session: GameSession) -> void:
	var balances: Dictionary = {}
	for currency_id: String in EconomyState.KNOWN_CURRENCIES:
		balances[currency_id] = session.balance(currency_id)
	refresh_counts(balances)
