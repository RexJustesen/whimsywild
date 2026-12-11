extends RefCounted
class_name BoardLayout

const DESIGN_SIZE: Vector2 = Vector2(720.0, 1280.0)
const TILE_GAP: float = 8.0
const MAX_TILE_SIZE: float = 96.0


func calculate(viewport_size: Vector2, columns: int, rows: int) -> Dictionary:
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = DESIGN_SIZE
	var scale: float = minf(viewport_size.x / DESIGN_SIZE.x, viewport_size.y / DESIGN_SIZE.y)
	var left: float = (viewport_size.x - DESIGN_SIZE.x * scale) * 0.5
	var cell_size: float = MAX_TILE_SIZE * scale
	var grid_width: float = float(columns) * cell_size + float(columns - 1) * TILE_GAP * scale
	var grid_height: float = float(rows) * cell_size + float(rows - 1) * TILE_GAP * scale
	var grid_top: float = 328.0 * scale + (720.0 * scale - grid_height) * 0.5
	return {
		"title": Rect2(left + 32.0 * scale, 16.0 * scale, 656.0 * scale, 64.0 * scale),
		"status": Rect2(left + 28.0 * scale, 86.0 * scale, 664.0 * scale, 62.0 * scale),
		"goal": Rect2(left + 28.0 * scale, 156.0 * scale, 664.0 * scale, 54.0 * scale),
		"generator": Rect2(left + 56.0 * scale, 220.0 * scale, 608.0 * scale, 96.0 * scale),
		"grid": Rect2((viewport_size.x - grid_width) * 0.5, grid_top, grid_width, grid_height),
		"discard": Rect2(left + 56.0 * scale, 1050.0 * scale, 608.0 * scale, 96.0 * scale),
		"feedback": Rect2(left + 32.0 * scale, 1154.0 * scale, 656.0 * scale, 122.0 * scale),
		"cell_size": cell_size,
		"cell_gap": TILE_GAP * scale
	}
