extends RefCounted
class_name BoardLayout

const DESIGN_SIZE: Vector2 = Vector2(720.0, 1280.0)
const TILE_GAP: float = 8.0
const MAX_TILE_SIZE: float = 96.0
# With the world layer on, a 96 px navigation row is added under the Marks bar, the header rows are
# tightened, and the board is fitted between these two lines (a 6-row board keeps 96 px cells).
const WORLD_GRID_TOP: float = 390.0
const WORLD_GRID_BOTTOM: float = 1012.0


func calculate(viewport_size: Vector2, columns: int, rows: int, world_mode: bool = false) -> Dictionary:
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = DESIGN_SIZE
	var scale: float = minf(viewport_size.x / DESIGN_SIZE.x, viewport_size.y / DESIGN_SIZE.y)
	var left: float = (viewport_size.x - DESIGN_SIZE.x * scale) * 0.5
	var cell_size: float = MAX_TILE_SIZE * scale
	var grid_top: float
	if world_mode:
		var span: float = (WORLD_GRID_BOTTOM - WORLD_GRID_TOP) * scale
		cell_size = minf(cell_size, (span - float(rows - 1) * TILE_GAP * scale) / float(rows))
		grid_top = WORLD_GRID_TOP * scale + (span - (float(rows) * cell_size + float(rows - 1) * TILE_GAP * scale)) * 0.5
	var grid_width: float = float(columns) * cell_size + float(columns - 1) * TILE_GAP * scale
	var grid_height: float = float(rows) * cell_size + float(rows - 1) * TILE_GAP * scale
	if not world_mode:
		grid_top = 328.0 * scale + (720.0 * scale - grid_height) * 0.5
	var geometry: Dictionary = {
		"marks": Rect2(left + 14.0 * scale, 6.0 * scale, 692.0 * scale, 66.0 * scale),
		"status": Rect2(left + 28.0 * scale, 78.0 * scale, 664.0 * scale, 60.0 * scale),
		"goal": Rect2(left + 28.0 * scale, 140.0 * scale, 664.0 * scale, 62.0 * scale),
		"order": Rect2(left + 28.0 * scale, 206.0 * scale, 664.0 * scale, 120.0 * scale),
		"grid": Rect2((viewport_size.x - grid_width) * 0.5, grid_top, grid_width, grid_height),
		"discard": Rect2(left + 28.0 * scale, 1050.0 * scale, 324.0 * scale, 96.0 * scale),
		"fulfill": Rect2(left + 368.0 * scale, 1050.0 * scale, 324.0 * scale, 96.0 * scale),
		"feedback": Rect2(left + 32.0 * scale, 1154.0 * scale, 656.0 * scale, 122.0 * scale),
		"cell_size": cell_size,
		"cell_gap": TILE_GAP * scale
	}
	if world_mode:
		geometry["marks"] = Rect2(left + 14.0 * scale, 4.0 * scale, 692.0 * scale, 60.0 * scale)
		geometry["nav"] = Rect2(left + 28.0 * scale, 68.0 * scale, 664.0 * scale, 96.0 * scale)
		geometry["status"] = Rect2(left + 28.0 * scale, 168.0 * scale, 664.0 * scale, 52.0 * scale)
		geometry["goal"] = Rect2(left + 28.0 * scale, 222.0 * scale, 664.0 * scale, 56.0 * scale)
		geometry["order"] = Rect2(left + 28.0 * scale, 282.0 * scale, 664.0 * scale, 100.0 * scale)
		geometry["discard"] = Rect2(left + 28.0 * scale, 1016.0 * scale, 324.0 * scale, 96.0 * scale)
		geometry["fulfill"] = Rect2(left + 368.0 * scale, 1016.0 * scale, 324.0 * scale, 96.0 * scale)
		geometry["feedback"] = Rect2(left + 32.0 * scale, 1122.0 * scale, 656.0 * scale, 150.0 * scale)
	return geometry
