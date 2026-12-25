extends RefCounted

const ROOT := "res://assets/sprites/player/survivors/"
const HEROES := ["guardian", "hunter", "mage", "warden", "pilgrim", "dancer"]
const PREFIXES := ["", "costumes/frost_", "costumes/dawn_", "costumes/blood_"]
const ACCENTS := [Color.WHITE, Color("78e4ff"), Color("ffcf66"), Color("ff4566")]
## Sheets come out of tools/pack_sheet.gd: a regular 4x4 grid with the feet this
## far above the bottom of every cell.
const FOOT_MARGIN := 10.0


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
	return part
