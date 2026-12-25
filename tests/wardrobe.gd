extends SceneTree
## Run with -- --screenshots for a contact sheet using the actual game textures.
const Wardrobe = preload("res://scripts/wardrobe.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const Lodge = preload("res://scripts/moon_lodge.gd")
const UI = preload("res://scripts/game_theme.gd")
const Player = preload("res://scenes/player.tscn")
const Shot = preload("res://scenes/projectile.tscn")
const Roster = preload("res://scripts/roster.gd")
const SAMPLE := 64
## Costumes keep the survivor's poses; a sheet that overlaps this much is a plain recolour.
const RECOLOUR := 0.97

var failed := 0
var checked := 0
var paths := {}
var closest := 0.0
var chart: Control
var portraits: Array[TextureRect] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(valid: bool, description: String) -> void:
	checked += 1
	if not valid:
		failed += 1
		push_error(description)


func _mask(part: AtlasTexture) -> PackedByteArray:
	var pixels := part.atlas.get_image()
	var mask := PackedByteArray()
	for y in SAMPLE:
		for x in SAMPLE:
			var pos := part.region.position + (Vector2(x, y) + Vector2.ONE * 0.5) * part.region.size / SAMPLE
			mask.append(1 if pixels.get_pixelv(Vector2i(pos)).a > 0.5 else 0)
	return mask


func _overlap(a: PackedByteArray, b: PackedByteArray) -> float:
	var both := 0
	var either := 0
	for i in a.size():
		both += a[i] & b[i]
		either += a[i] | b[i]
	return float(both) / maxi(1, either)


func _run() -> void:
	var player = Player.instantiate()
	root.add_child(player)
	player.set_physics_process(false)
	var collider: Shape2D = player.get_node("CollisionShape2D").shape
	for hero in Roster.SURVIVORS.size():
		var outlines := []
		var weapon: int = Roster.SURVIVORS[hero].weapon
		for skin in 4:
			player.configure_loadout(weapon, "", skin, hero)
			var actor: AnimatedSprite2D = player.visual
			var label := "%s / %s" % [Lodge.HEROES[hero], Profile.SKINS[skin]]
			var expected: String = Wardrobe.ROOT + Wardrobe.PREFIXES[skin] + Wardrobe.HEROES[hero] + ".png"
			_check(actor.sheet_path == expected and not paths.has(expected), "Unique artwork " + label)
			paths[actor.sheet_path] = true
			var frames := actor.sprite_frames
			var idle := frames.get_frame_texture(&"idle_down", 0) as AtlasTexture
			var outline := _mask(idle)
			_check(outline.count(1) > 350 and outline.count(0) > 500, "Transparent character " + label)
			for other in outlines:
				var similarity := _overlap(outline, other)
				closest = maxf(closest, similarity)
				_check(similarity < RECOLOUR, "Silhouette matches another costume " + label)
			outlines.append(outline)
			var regions := {}
			for action in ["idle_down", "walk_down", String(player.WEAPON_ACTIONS[weapon]) + "_down", "death_down"]:
				for index in 4:
					var frame := frames.get_frame_texture(action, index) as AtlasTexture
					if frame.atlas.resource_path == expected and Rect2(Vector2.ZERO, frame.atlas.get_size()).encloses(frame.region):
						regions[frame.region] = true
			_check(regions.size() == 16, "All 16 frames match " + label)
			actor.play_move(Vector2.LEFT)
			_check(actor.flip_h, "Left facing " + label)
			actor.play_action(player.WEAPON_ACTIONS[weapon], Vector2.RIGHT)
			_check(not actor.flip_h and player.get_node("CollisionShape2D").shape == collider, "Facing and hitbox " + label)
			var shot = Shot.instantiate()
			root.add_child(shot)
			shot.setup(Vector2.ZERO, Vector2.RIGHT, 13, 1, player.weapon_projectile_style(), skin)
			_check(shot.damage == 13 and shot.costume == skin and shot.pierce == [5, 1, 1, 8][weapon], "Cosmetic weapon only " + label)
			shot.queue_free()
	_check(paths.size() == Roster.SURVIVORS.size() * 4, "All costumes included")
	player.queue_free()
	await process_frame
	if "--screenshots" in OS.get_cmdline_user_args():
		await _capture()
	print("WARDROBE: %d checks, %d failures, %d sheets, maximum silhouette overlap %.3f" % [checked, failed, paths.size(), closest])
	quit(1 if failed else 0)


func _label(title: String, rect: Rect2, font: int, tint: Color, centered := false) -> Label:
	var label := UI.label(title, font, tint)
	chart.add_child(label)
	label.position = rect.position
	label.size = rect.size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if centered:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


func _capture() -> void:
	var extent := Vector2i(1544, 1176)
	root.content_scale_size = extent
	root.size = extent
	chart = Control.new()
	chart.theme = UI.make_theme()
	root.add_child(chart)
	chart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := TextureRect.new()
	bg.texture = preload("res://assets/backgrounds/forest_title.png")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color("33434d")
	chart.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label("밤의 숲", Rect2(46, 26, 250, 54), 28, UI.GOLD)
	var title := _label("생존자 의상 도감", Rect2(44, 72, 790, 70), 51, UI.INK)
	for hero in Lodge.HEROES.size():
		_label(Lodge.HEROES[hero], Rect2(228 + hero * 212, 158, 212, 48), 23, UI.INK, true)
	var flat := ShaderMaterial.new()
	flat.shader = Shader.new()
	flat.shader.code = "shader_type canvas_item; void fragment() {COLOR.rgb = vec3(0.92,0.95,0.9);}"
	for skin in 4:
		var y := 219 + skin * 233
		var line := Panel.new()
		chart.add_child(line)
		line.position = Vector2(36, y)
		line.size = Vector2(1472, 218)
		var hue: Color = Wardrobe.ACCENTS[skin]
		line.add_theme_stylebox_override("panel", UI.panel(Color("0c1d26ea").lerp(hue, 0.047), Color(hue, 0.30)))
		_label(Profile.SKINS[skin], Rect2(58, y + 78, 183, 62), 24, hue)
		for hero in Lodge.HEROES.size():
			var view := TextureRect.new()
			view.texture = Wardrobe.frame(load(Wardrobe.sheet_path(hero, skin)), 0, 0)
			view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			view.position = Vector2(234 + hero * 212, y + 9)
			view.size = Vector2(200, 200)
			chart.add_child(view)
			portraits.append(view)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/screenshots"))
	for variant in ["costumes", "silhouettes"]:
		if variant == "silhouettes":
			title.text = "의상별 실루엣"
			for view in portraits:
				view.material = flat
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		_check(root.get_texture().get_image().save_png("res://build/screenshots/" + variant + ".png") == OK, "Capture " + variant)
