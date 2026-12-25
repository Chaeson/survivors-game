extends SceneTree
## Repacks a generated sprite sheet into a regular grid the game can cut blindly.
## Generated sheets place poses loosely: rows drift, weapon arcs cross into the
## neighbouring cell. This finds every pose by connected pixels and redraws it
## into its own cell without resampling.
##
##   godot --headless -s tools/pack_sheet.gd -- <in.png> <out.png> <kind>
##
## kind: hero   4x4, rows share a foot line, attack row keeps the drawn spacing
##       enemy  4x4, rows share a foot line
##       props  3x3, each object centred in its cell

const KINDS := {
	"hero": {"grid": 4, "cell": 320, "feet": true},
	"enemy": {"grid": 4, "cell": 336, "feet": true},
	"props": {"grid": 3, "cell": 384, "feet": false},
}
## Pixels fainter than this are glow residue and do not join poses together.
const ALPHA_MIN := 28
## Specks smaller than this are dropped.
const DUST := 8
const FOOT_MARGIN := 10
const EDGE := 2
const ATTACK_ROW := 2

var _width := 0
var _height := 0
var _labels := PackedInt32Array()
var _blobs: Array[Dictionary] = []


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 3 or not KINDS.has(args[2]):
		printerr("usage: pack_sheet.gd -- <in.png> <out.png> hero|enemy|props")
		quit(2)
		return
	quit(_pack(args[0], args[1], args[2]))


func _pack(source_path: String, target_path: String, kind: String) -> int:
	var source := Image.load_from_file(source_path)
	if source == null:
		printerr("cannot read ", source_path)
		return 1
	source.convert(Image.FORMAT_RGBA8)
	_width = source.get_width()
	_height = source.get_height()
	_label(source.get_data())
	var spec: Dictionary = KINDS[kind]
	var grid: int = spec.grid
	var cells := _by_position(grid) if kind == "props" else _by_body(grid)
	if cells.is_empty():
		return 1
	var cell: int = spec.cell
	var sheet := Image.create(cell * grid, cell * grid, false, Image.FORMAT_RGBA8)
	var failed := false
	for row in grid:
		var foot := 0
		for column in grid:
			foot = maxi(foot, cells[row * grid + column].rect.end.y)
		var heights := PackedInt32Array()
		for column in grid:
			var pose: Dictionary = cells[row * grid + column]
			var rect: Rect2i = pose.rect
			heights.append(pose.body.size.y)
			if rect.size.x > cell - EDGE * 2 or rect.size.y > cell - EDGE * 2:
				printerr("pose %d,%d is %s, larger than the cell" % [row, column, rect.size])
				failed = true
				continue
			var shift := Vector2i(cell / 2, cell / 2) - rect.get_center()
			if spec.feet:
				var anchor: float = pose.centre_x
				if kind == "hero" and row == ATTACK_ROW:
					anchor = (column + 0.5) * _width / grid
				shift = Vector2i(roundi(cell / 2.0 - anchor), cell - FOOT_MARGIN - foot)
			shift.x = clampi(shift.x, EDGE - rect.position.x, cell - EDGE - rect.end.x)
			shift.y = clampi(shift.y, EDGE - rect.position.y, cell - EDGE - rect.end.y)
			_copy(source, sheet, pose.ids, rect, shift + Vector2i(column, row) * cell)
		print("row %d body heights %s" % [row, heights])
	if failed:
		return 1
	var error := sheet.save_png(target_path)
	if error != OK:
		printerr("cannot write ", target_path)
		return 1
	return 0


## Flood-fills every group of touching pixels into `_blobs`.
func _label(data: PackedByteArray) -> void:
	_labels.resize(_width * _height)
	_labels.fill(0)
	var stack := PackedInt32Array()
	for start in _width * _height:
		if _labels[start] != 0 or data[start * 4 + 3] < ALPHA_MIN:
			continue
		var id := _blobs.size() + 1
		var low := Vector2i(_width, _height)
		var high := Vector2i.ZERO
		var area := 0
		var sum_x := 0
		_labels[start] = id
		stack.push_back(start)
		while not stack.is_empty():
			var at := stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			var x := at % _width
			var y := at / _width
			area += 1
			sum_x += x
			low = Vector2i(mini(low.x, x), mini(low.y, y))
			high = Vector2i(maxi(high.x, x), maxi(high.y, y))
			for ny in range(maxi(y - 1, 0), mini(y + 2, _height)):
				for nx in range(maxi(x - 1, 0), mini(x + 2, _width)):
					var next := ny * _width + nx
					if _labels[next] == 0 and data[next * 4 + 3] >= ALPHA_MIN:
						_labels[next] = id
						stack.push_back(next)
		_blobs.append({"id": id, "area": area, "centre_x": float(sum_x) / area,
			"rect": Rect2i(low, high - low + Vector2i.ONE)})


## Characters: the grid*grid largest blobs are the bodies; loose sparks and
## dropped weapons join the nearest body.
func _by_body(grid: int) -> Array[Dictionary]:
	var count := grid * grid
	var ranked := _blobs.duplicate()
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.area > b.area)
	if ranked.size() < count:
		printerr("found %d poses, expected %d" % [ranked.size(), count])
		return []
	var bodies := ranked.slice(0, count)
	if ranked.size() > count:
		print("smallest body %d px, largest loose piece %d px" % [bodies[-1].area, ranked[count].area])
	bodies.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rect.get_center().y < b.rect.get_center().y)
	var cells: Array[Dictionary] = []
	for row in grid:
		var line := bodies.slice(row * grid, (row + 1) * grid)
		line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.centre_x < b.centre_x)
		for body in line:
			cells.append({"ids": [body.id], "rect": body.rect, "body": body.rect, "centre_x": body.centre_x})
	for piece in ranked.slice(count):
		if piece.area < DUST:
			continue
		var nearest := 0
		var best := INF
		for index in count:
			var gap := _gap(cells[index].body, piece.rect)
			if gap < best:
				best = gap
				nearest = index
		cells[nearest].ids.append(piece.id)
		cells[nearest].rect = cells[nearest].rect.merge(piece.rect)
	return cells


## Props: an object may be several loose pieces, so sort by where they sit.
func _by_position(grid: int) -> Array[Dictionary]:
	var cells: Array[Dictionary] = []
	for index in grid * grid:
		cells.append({"ids": [], "rect": Rect2i(), "body": Rect2i(), "centre_x": 0.0})
	for piece in _blobs:
		if piece.area < DUST:
			continue
		var centre: Vector2i = piece.rect.get_center()
		var index := mini(centre.y * grid / _height, grid - 1) * grid + mini(centre.x * grid / _width, grid - 1)
		cells[index].rect = piece.rect if cells[index].ids.is_empty() else cells[index].rect.merge(piece.rect)
		cells[index].ids.append(piece.id)
		cells[index].body = cells[index].rect
	for index in cells.size():
		if cells[index].ids.is_empty():
			printerr("cell %d is empty" % index)
			return []
	return cells


func _gap(a: Rect2i, b: Rect2i) -> float:
	var dx := maxi(maxi(a.position.x - b.end.x, b.position.x - a.end.x), 0)
	var dy := maxi(maxi(a.position.y - b.end.y, b.position.y - a.end.y), 0)
	return Vector2(dx, dy).length()


func _copy(source: Image, sheet: Image, ids: Array, rect: Rect2i, shift: Vector2i) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			if _labels[y * _width + x] in ids:
				sheet.set_pixel(x + shift.x, y + shift.y, source.get_pixel(x, y))
