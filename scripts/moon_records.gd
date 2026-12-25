extends RefCounted
## The records room of the lodge: feats, the monster codex and lifetime totals.
const UI = preload("res://scripts/game_theme.gd")
const Chronicle = preload("res://scripts/chronicle.gd")
const Bestiary = preload("res://scripts/forest_bestiary.gd")
const Roster = preload("res://scripts/roster.gd")
const Modes = preload("res://scripts/run_modes.gd")
const VIEWS := ["업적", "도감", "통계"]
const LIST_HEIGHT := 500
const CODEX_COLUMNS := 4
const CODEX_ART := 92
const DONE := Color("9ce4d1")
var lodge
var view := 0


func build(owner) -> void:
	lodge = owner
	var book: Chronicle = lodge.profile.chronicle
	var row: HBoxContainer = lodge._row(lodge.box, 8)
	for i in VIEWS.size():
		var waiting: int = book.ready().size() if i == 0 else 0
		var title: String = VIEWS[i] + ("  %d" % waiting if waiting > 0 else "")
		lodge._button(row, "View%d" % i, title, _show.bind(i), 52, view == i).add_theme_font_size_override("font_size", 17)
	var scroll := ScrollContainer.new()
	scroll.name = "Records"
	scroll.custom_minimum_size.y = LIST_HEIGHT
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lodge.box.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	match view:
		0: _feats(list, book)
		1: _codex(list, book)
		2: _totals(list, book)


func _show(index: int) -> void:
	view = index
	lodge.note = ""
	lodge._render()


func _claim(key: String) -> void:
	var reward: int = lodge.profile.claim(key)
	if reward > 0:
		lodge.note = "달 조각 %d개를 받았습니다." % reward
		lodge.hud.cue(&"purchase")
	else:
		lodge.note = "보상을 받지 못했습니다."
		lodge.hud.cue(&"error")
	lodge._render()


func _panel(parent: Control, lit: bool) -> HBoxContainer:
	var panel := PanelContainer.new()
	var frame := UI.panel(Color("0d2028eb"), UI.GOLD if lit else Color("415458"))
	frame.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", frame)
	parent.add_child(panel)
	return lodge._row(panel, 10)


## Claimable feats first, then the ones in progress, then the ones already paid.
func _feats(list: VBoxContainer, book: Chronicle) -> void:
	var order := Chronicle.FEATS.duplicate()
	order.sort_custom(func(a, b): return _rank(book, a) < _rank(book, b))
	list.add_child(UI.label("달성 %d / %d" % [book.claimed.size() + book.ready().size(), Chronicle.FEATS.size()], 16, UI.MUTED))
	for entry in order:
		var finished: bool = book.done(entry)
		var paid: bool = book.claimed.has(entry.key)
		var row := _panel(list, finished and not paid)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_theme_constant_override("separation", 0)
		row.add_child(copy)
		copy.add_child(UI.label(entry.title, 18, UI.MUTED if paid else UI.INK))
		var progress: int = mini(book.value(entry.stat), entry.goal)
		copy.add_child(UI.label("%s   ·   %d / %d" % [entry.body, progress, entry.goal], 15, UI.MUTED))
		if finished and not paid:
			var take: Button = lodge._button(row, "Claim_" + entry.key, "받기  +%d" % entry.reward, _claim.bind(entry.key), 52, true)
			take.size_flags_horizontal = Control.SIZE_SHRINK_END
			take.custom_minimum_size.x = 118
			take.add_theme_font_size_override("font_size", 17)
		else:
			var state := UI.label("받음" if paid else "달 조각 %d" % entry.reward, 16, DONE if paid else UI.GOLD)
			state.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			row.add_child(state)


static func _rank(book: Chronicle, entry: Dictionary) -> int:
	if book.claimed.has(entry.key):
		return 2
	return 0 if book.done(entry) else 1


func _codex(list: VBoxContainer, book: Chronicle) -> void:
	list.add_child(UI.label("조우한 몬스터 %d / %d" % [book.seen.size(), Bestiary.NAMES.size()], 16, UI.MUTED))
	var grid := GridContainer.new()
	grid.columns = CODEX_COLUMNS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 10)
	list.add_child(grid)
	for form in Bestiary.NAMES.size():
		var met: bool = book.seen.has(form)
		var cell := VBoxContainer.new()
		cell.name = "Monster%d" % form
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("separation", 2)
		grid.add_child(cell)
		var art := TextureRect.new()
		art.texture = Bestiary.portrait(form)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size = Vector2(CODEX_ART, CODEX_ART)
		# An unmet monster is only a shadow.
		art.modulate = Color.WHITE if met else Color(0.02, 0.05, 0.06, 0.85)
		cell.add_child(art)
		var boss: bool = form in Bestiary.BOSS_FORMS
		var name_label := UI.label(Bestiary.form_name(form) if met else "？？？", 13, UI.GOLD if boss and met else (UI.INK if met else UI.MUTED))
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(name_label)


func _totals(list: VBoxContainer, book: Chronicle) -> void:
	var hours := int(book.totals.seconds) / 3600
	var minutes := int(book.totals.seconds) % 3600 / 60
	var lines := [
		["도전한 밤", "%d번" % book.totals.runs],
		["맞이한 새벽", "%d번" % book.totals.wins],
		["누적 생존 시간", "%d시간 %d분" % [hours, minutes]],
		["처치한 적", "%d마리" % book.totals.kills],
		["처치한 보스", "%d마리" % book.totals.bosses],
		["연 보물 상자", "%d개" % book.totals.chests],
		["한 판 최고 레벨", "%d" % book.totals.top_level],
		["한 판 최다 처치", "%d마리" % book.totals.top_kills],
		["짧은 밤 최고 생존", Modes.clock(lodge.profile.best)],
		["긴 밤 최고 생존", Modes.clock(lodge.profile.long_best)],
	]
	for line in lines:
		_line(list, line[0], line[1], UI.INK)
	list.add_child(UI.label("생존자별 기록", 17, UI.GOLD))
	for index in Roster.SURVIVORS.size():
		_line(list, Roster.SURVIVORS[index].name, "%d번 도전  ·  새벽 %d번" % [book.hero_runs[index], book.hero_wins[index]], UI.MUTED)


func _line(list: VBoxContainer, title: String, amount: String, tint: Color) -> void:
	var row: HBoxContainer = lodge._row(list)
	var left := UI.label(title, 17, tint)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	row.add_child(UI.label(amount, 17))
