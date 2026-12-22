extends RefCounted

const ROOT := "res://assets/sprites/player/survivors/"
const HEROES := ["guardian", "hunter", "mage", "warden"]
const PREFIXES := ["", "costumes/frost_", "costumes/dawn_", "costumes/blood_"]
const ACCENTS := [Color.WHITE, Color("78e4ff"), Color("ffcf66"), Color("ff4566")]
# Some capes and weapon arcs extend past the regular grid. Separators are in
# source pixels. Each override applies only to the row containing that pose.
const COLUMN_CUTS := {
	"mage": {3: [0, 314, 626, 930, 1254]},
	"warden": {3: [0, 314, 627, 936, 1254]},
	"frost_guardian": {2: [0, 305, 626, 947, 1254], 3: [0, 307, 613, 930, 1254]},
	"frost_hunter": {2: [0, 289, 591, 934, 1254], 3: [0, 307, 608, 917, 1254]},
	"frost_mage": {2: [0, 314, 621, 941, 1254], 3: [0, 314, 614, 924, 1254]},
	"frost_warden": {2: [0, 313, 627, 941, 1254], 3: [0, 314, 627, 924, 1254]},
	"dawn_guardian": {2: [0, 314, 623, 941, 1254], 3: [0, 314, 615, 935, 1254]},
	"dawn_hunter": {2: [0, 313, 616, 938, 1254], 3: [0, 314, 607, 925, 1254]},
	"dawn_mage": {3: [0, 314, 605, 906, 1254]},
	"dawn_warden": {2: [0, 307, 616, 939, 1254], 3: [0, 300, 605, 906, 1254]},
	"blood_guardian": {2: [0, 297, 620, 941, 1254], 3: [0, 310, 608, 923, 1254]},
	"blood_hunter": {3: [0, 312, 607, 924, 1254]},
	"blood_mage": {2: [0, 314, 625, 941, 1254], 3: [0, 314, 600, 912, 1254]},
	"blood_warden": {2: [0, 314, 626, 941, 1254], 3: [0, 314, 622, 914, 1254]},
}


static func sheet_path(hero: int, skin: int) -> String:
	var name: String = HEROES[clampi(hero, 0, HEROES.size() - 1)] + ".png"
	if skin > 0 and skin < PREFIXES.size():
		var path: String = ROOT + PREFIXES[skin] + name
		if ResourceLoader.exists(path):
			return path
	return ROOT + name


static func frame(sheet: Texture2D, row: int, column: int) -> AtlasTexture:
	var part := AtlasTexture.new()
	part.atlas = sheet
	part.filter_clip = true
	var cell := sheet.get_size() / 4.0
	part.region = Rect2(Vector2(column, row) * cell, cell)
	var key := sheet.resource_path.get_file().get_basename()
	if sheet.get_size() == Vector2(1254, 1254):
		var split: Array = COLUMN_CUTS.get(key, {}).get(row, [])
		if not split.is_empty():
			part.region.position.x = split[column]
			part.region.size.x = split[column + 1] - split[column]
		if key in ["guardian", "frost_guardian", "blood_guardian"]:
			if row == 1:
				part.region.size.y = 624.0 - cell.y
			elif row == 2:
				part.region.position.y = 624.0
				part.region.size.y = cell.y * 3.0 - 624.0
	return part
