extends RefCounted
## Built inside the HUD safe area. Rebuild a page only after a user action.
const UI = preload("res://scripts/game_theme.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const Modes = preload("res://scripts/run_modes.gd")
const Stages = preload("res://scripts/stages.gd")
const Phases = preload("res://scripts/moon_phases.gd")
const Vows = preload("res://scripts/vows.gd")
const Roster = preload("res://scripts/roster.gd")
const Wardrobe = preload("res://scripts/wardrobe.gd")
const OutfitPreview = preload("res://scripts/outfit_preview.gd")
const SHARD = preload("res://assets/sprites/moon_shard.svg")
const PAGES := ["성장", "상점", "의상", "전장", "기록"]
const TITLES := ["영구 성장", "여행자의 상점", "의상실", "전장 선택", "기록실"]
const RECORDS := 4
const GROWTH_COLUMNS := 2
const HEROES := ["검의 수호자", "별빛 사냥꾼", "달의 마도사", "황혼의 추적자", "잿빛 순례자", "그믐 무희"]
const DETAILS := [
	["달빛 후드와 장검", "가죽 외투와 수정 지팡이", "초승달 후드와 마법 구슬", "모피 망토와 고리칼", "잿빛 수도복과 불씨 철퇴", "반가면과 강철 부채"],
	["빙하 갑주와 얼음 검", "흰 가죽 외투와 서리 지팡이", "눈꽃 로브와 얼음 구슬", "늑대 모피와 얼음 고리칼", "서리 수도복과 얼음 철퇴", "흰 무복과 은빛 부채"],
	["태양 갑주와 황금 검", "크림색 외투와 호박 지팡이", "새벽 로브와 빛의 구슬", "황금 비늘 갑옷과 태양 고리칼", "아마포 수도복과 황금 철퇴", "상아색 무복과 황금 부채"],
	["흑철 갑주와 핏빛 검", "검은 가죽 외투와 붉은 지팡이", "월식 로브와 붉은 구슬", "검은 비늘 갑옷과 핏빛 고리칼", "검붉은 수도복과 흑철 철퇴", "검은 무복과 붉은 부채"],
]
const Traits = preload("res://scripts/hero_traits.gd")
const NAMES := {"warden": "황혼의 추적자", "pilgrim": "잿빛 순례자", "dancer": "그믐 무희", "ice": "서리꽃 의상", "orbit": "쌍월의 칼날", "chapel": "폐허의 성당",
	"frost": "서리 내린 숲", "ember": "붉은 폐허"}
const HERO_ROW := 80
const STAGE_ART := 30
var hud
var profile
var box: VBoxContainer
var page := -1
var pending := ""
var preview := 0
var preview_hero := 0
var note := ""
var records := preload("res://scripts/moon_records.gd").new()


func attach(owner_hud) -> void:
	hud = owner_hud
	profile = hud.profile
	preview = profile.equipped_skin()


func _screen(dark: bool) -> void:
	box = hud._new_overlay()
	box.add_theme_constant_override("separation", 12)
	var art := TextureRect.new()
	art.texture = preload("res://assets/backgrounds/forest_title.png")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.overlay.add_child(art)
	hud.overlay.move_child(art, 0)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.overlay_shade.color.a = 0.74 if dark else 0.23


func _row(parent: Control, gap := 10) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", gap)
	parent.add_child(row)
	return row


func _title(text: String) -> void:
	var row := _row(box)
	var title := UI.label(text, 17, UI.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(title)
	if page == -1:
		var options := _button(row, "Settings", "설정", hud.show_settings.bind(lobby, _privacy), 52)
		options.add_theme_font_size_override("font_size", 16)
		options.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		options.flat = true
	var wallet := PanelContainer.new()
	var frame := UI.panel(Color("0e202bf2"), Color("447075"))
	frame.set_content_margin_all(6)
	frame.content_margin_left = 10
	frame.content_margin_right = 13
	wallet.add_theme_stylebox_override("panel", frame)
	row.add_child(wallet)
	var purse := _row(wallet, 5)
	var gem := TextureRect.new()
	gem.texture = SHARD
	gem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gem.custom_minimum_size = Vector2(26, 28)
	purse.add_child(gem)
	var label := UI.label("달 조각  %d" % profile.shards, 18, Color("b5f8ef"))
	purse.add_child(label)


func _button(parent: Control, id: String, title: String, callback: Callable, height := 64, active := false) -> Button:
	var button := UI.button(title, callback, height)
	button.name = id
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 19)
	button.add_theme_stylebox_override("disabled", UI.panel(Color("102424"), Color("46655d")))
	button.add_theme_color_override("font_disabled_color", Color("a1ccbe"))
	if active:
		button.add_theme_stylebox_override("normal", UI.panel(Color("29463d"), UI.GOLD))
		button.add_theme_color_override("font_color", Color("ffe4a6"))
	parent.add_child(button)
	return button


func _portrait(index: int, skin: int, size: int) -> TextureRect:
	var texture: Texture2D = load(Wardrobe.sheet_path(index, skin))
	var view := TextureRect.new()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.custom_minimum_size = Vector2(size, size)
	view.texture = Wardrobe.frame(texture, 0, 0)
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return view


func _focus_hero(index: int) -> void:
	preview_hero = index
	pending = ""
	note = ""
	_render()


func _preview_row(skin: int) -> void:
	var panel := PanelContainer.new()
	var frame := UI.panel(Color("0d2028eb"), Color("415458"))
	frame.set_content_margin_all(9)
	panel.add_theme_stylebox_override("panel", frame)
	box.add_child(panel)
	var stage := _row(panel, 14)
	var display := OutfitPreview.new()
	display.name = "OutfitPreview"
	display.setup(preview_hero, skin, 164)
	stage.add_child(display)
	var caption := VBoxContainer.new()
	caption.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caption.add_theme_constant_override("separation", 6)
	stage.add_child(caption)
	caption.add_child(UI.label(Profile.SKINS[skin], 17, Wardrobe.ACCENTS[skin]))
	caption.add_child(UI.label(HEROES[preview_hero], 24))
	caption.add_child(UI.label(DETAILS[skin][preview_hero], 17, UI.MUTED))
	_button(caption, "Demo", "동작 보기", display.demonstrate, 54)
	var row := _row(box, 8)
	for index in HEROES.size():
		var choice := _button(row, "PreviewHero%d" % index, "", _focus_hero.bind(index), 86, index == preview_hero)
		choice.accessibility_name = HEROES[index]
		var portrait := _portrait(index, skin, 60)
		choice.add_child(portrait)
		portrait.set_anchors_preset(Control.PRESET_CENTER)
		portrait.position = (choice.size - portrait.custom_minimum_size) * 0.5
		portrait.size = portrait.custom_minimum_size


func _tabs() -> void:
	var row := _row(box, 8)
	var waiting: int = profile.chronicle.ready().size()
	for i in range(PAGES.size()):
		# The records tab counts the feats whose reward is waiting.
		var title: String = PAGES[i] + (" %d" % waiting if i == RECORDS and waiting > 0 else "")
		_button(row, "Tab%d" % i, title, open.bind(i), 64, page == i).add_theme_font_size_override("font_size", 17)


func lobby() -> void:
	page = -1
	pending = ""
	note = ""
	_screen(false)
	_title("N I G H T F A L L")
	var field: Dictionary = Stages.of(profile.stage)
	var phase: Dictionary = Phases.of(profile.tier)
	box.add_child(UI.label(field.title, 40))
	var night: Dictionary = profile.mode()
	var brief: String = "새벽까지 %d분을 버티세요" % Modes.minutes(night) if profile.stage == Stages.FOREST else field.note
	if profile.tier > 0:
		brief = "%s  ·  %s" % [phase.title, phase.note]
	var vow: Dictionary = Vows.of(profile.vow)
	if profile.vow > 0:
		brief = vow.note
	box.add_child(UI.label(brief, 18))
	var lengths := _row(box, 8)
	for i in Modes.MODES.size():
		var chosen: bool = profile.long == (i == Modes.LONG)
		_button(lengths, "Mode%d" % i, Modes.label(Modes.MODES[i]), _set_long.bind(i == Modes.LONG), 52, chosen).add_theme_font_size_override("font_size", 17)
	var moon := _button(lengths, "Tier", phase.title + "  ›", _next_tier, 52, profile.tier > 0)
	moon.add_theme_font_size_override("font_size", 17)
	moon.accessibility_name = "난이도 " + phase.title
	var oath := _button(lengths, "Vow", vow.short + "  ›", _next_vow, 52, profile.vow > 0)
	oath.add_theme_font_size_override("font_size", 17)
	oath.accessibility_name = "맹세 " + vow.title
	var stats := _row(box)
	var section := UI.label("생존자 선택", 17, UI.GOLD)
	section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(section)
	var best := UI.label("최고 생존   " + Modes.clock(profile.record()), 16)
	best.add_theme_color_override("font_outline_color", Color("061320"))
	best.add_theme_constant_override("outline_size", 5)
	stats.add_child(best)
	for index in Roster.SURVIVORS.size():
		var survivor: Dictionary = Roster.SURVIVORS[index]
		var locked: bool = not survivor.key.is_empty() and not profile.owned[survivor.key]
		var action: Callable = open.bind(1) if locked else hud._choose.bind(index)
		var hero := _button(box, "Character%d" % index, "", action, HERO_ROW)
		var content := _row(hero, 14)
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.offset_left = 12
		content.offset_right = -18
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var face := _portrait(survivor.sheet, profile.equipped_skin(), HERO_ROW - 8)
		face.modulate = survivor.tint
		content.add_child(face)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(copy)
		copy.add_theme_constant_override("separation", 0)
		copy.add_child(UI.label(survivor.name, 19, UI.GOLD if locked else UI.INK))
		copy.add_child(UI.label("달 조각 %d개로 해금" % Profile.UNLOCKS[survivor.key] if locked else "%s  ·  %s" % [survivor.attack, Traits.body(index)], 15, UI.MUTED))
		var arrow := UI.label("상점" if locked else "›", 17 if locked else 28, UI.GOLD)
		arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		content.add_child(arrow)
	_tabs()
	var status: String = "%s   ·   %s" % [Profile.SKINS[profile.equipped_skin()], "쌍월의 칼날 장착" if profile.orbit else "기본 무기"]
	box.add_child(UI.label(profile.error if not profile.error.is_empty() else status, 16, UI.MUTED))


func _next_vow() -> void:
	if profile.equip("vow", (profile.vow + 1) % (Vows.LAST + 1)):
		hud.cue(&"confirm")
	lobby()


## Cycles through the difficulties opened so far.
func _next_tier() -> void:
	if profile.tiers_open == 0:
		hud.cue(&"error")
		lobby()
		note = "새벽까지 생존하면 다음 난이도 '%s'이 열립니다." % Phases.of(1).title
		box.add_child(UI.label(note, 16, UI.GOLD))
		return
	if profile.equip("tier", (profile.tier + 1) % (profile.tiers_open + 1)):
		hud.cue(&"confirm")
	lobby()


func _set_long(long: bool) -> void:
	if profile.long != long and profile.equip("long"):
		hud.cue(&"confirm")
	lobby()


func _privacy(licenses := false) -> void:
	page = -2
	_screen(true)
	_title("밤의 숲   ·   " + str(ProjectSettings.get_setting("application/config/version")))
	box.add_child(UI.label("오픈소스 라이선스" if licenses else "개인정보 처리방침", 32))
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 470)
	box.add_child(panel)
	var content := RichTextLabel.new()
	content.name = "Information"
	content.add_theme_font_size_override("normal_font_size", 17)
	content.add_theme_color_override("default_color", UI.INK)
	content.add_theme_constant_override("line_separation", 5)
	content.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(content)
	if licenses:
		content.text = "Godot Engine\n" + Engine.get_license_text()
		content.text += "\n\nNoto Sans KR\n" + FileAccess.get_file_as_string("res://assets/fonts/OFL.txt")
		_button(box, "Policy", "개인정보 처리방침", _privacy)
	else:
		content.text = "밤의 숲은 회원가입 없이 플레이할 수 있습니다. 개발자는 게임에서 개인정보를 수집하거나 사용자를 추적하지 않습니다.\n\n"
		content.text += "기기에 저장되는 정보\n최고 기록, 달 조각, 강화 내역, 해금한 장비와 의상, 선택한 전장을 기기에 저장합니다. 다음 플레이에 이어 쓰기 위한 정보이며 개발자 서버로 전송하지 않습니다.\n\n"
		content.text += "기록 삭제\n앱을 삭제하면 기기에 저장된 게임 기록도 삭제됩니다. 기기를 바꾸거나 앱을 다시 설치하면 기록을 복원하지 못할 수 있습니다."
		_button(box, "Licenses", "오픈소스 라이선스", _privacy.bind(true))
	_button(box, "Lobby", "로비로 돌아가기", lobby, 66)


func open(index: int) -> void:
	page = index
	pending = ""
	note = ""
	preview = profile.equipped_skin()
	_render()


func _render() -> void:
	_screen(true)
	_title("달빛의 안식처")
	box.add_child(UI.label(TITLES[page], 36))
	_tabs()
	match page:
		0: _growth()
		1: _gear()
		2: _skins()
		3: _stages()
		RECORDS: records.build(self)
	if not profile.error.is_empty():
		note = profile.error
	if not pending.is_empty():
		var name_text: String = Profile.UPGRADES[pending][0] if pending in Profile.UPGRADES else NAMES[pending]
		box.add_child(UI.label("%s  ·  달 조각 %d개 사용" % [name_text, profile.price(pending)], 18, UI.GOLD))
		var row := _row(box)
		_button(row, "Cancel", "취소", open.bind(page))
		_button(row, "Confirm", "구매 확정", _confirm, 64, true)
	elif not note.is_empty():
		var info := UI.label(note, 17, UI.GOLD)
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(info)
	_button(box, "Lobby", "로비로 돌아가기", lobby, 66)


func _offer(key: String) -> void:
	pending = ""
	var cost: int = profile.price(key)
	if cost > profile.shards:
		note = "달 조각 %d개가 더 필요합니다." % (cost - profile.shards)
		hud.cue(&"error")
	elif cost > 0:
		pending = key
	_render()


func _confirm() -> void:
	var key := pending
	pending = ""
	if profile.purchase(key):
		note = "다음 전투부터 적용됩니다."
		hud.cue(&"purchase")
		if key == "ice":
			preview = 1
		if Roster.by_key(key) >= 0:
			note = "로비에서 %s를 선택할 수 있습니다." % NAMES[key]
	else:
		note = "구매하지 못했습니다. 잔액을 확인해 주세요."
		hud.cue(&"error")
	_render()


func _growth() -> void:
	box.add_child(UI.label("모든 생존자에게 영구 적용됩니다.", 18, UI.MUTED))
	var grid := GridContainer.new()
	grid.columns = GROWTH_COLUMNS
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grid)
	for key in Profile.UPGRADES:
		var data: Array = Profile.UPGRADES[key]
		var cost: int = profile.price(key)
		var price := "%d개" % cost if cost else "최대"
		var title := "%s\n%s\n%d / %d   ·   %s" % [data[0], data[1], profile.ranks[key], Profile.MAX_RANK, price]
		var offer := _button(grid, key, title, _offer.bind(key), 96, key == pending)
		offer.add_theme_font_size_override("font_size", 16)
		offer.disabled = cost == 0


func _toggle(key: String) -> void:
	pending = ""
	if profile.equip(key, preview):
		note = "선택을 저장했습니다."
		hud.cue(&"confirm")
	_render()


func _gear() -> void:
	box.add_child(UI.label("생존자", 18, UI.GOLD))
	for index in Roster.SURVIVORS.size():
		var survivor: Dictionary = Roster.SURVIVORS[index]
		var key: String = survivor.key
		if key.is_empty():
			continue
		var detail := "%s  ·  %s" % [survivor.attack, Traits.body(index)]
		var offer: Button
		if profile.owned[key]:
			offer = _button(box, "Select" + key.capitalize(), "%s로 전투 시작\n%s" % [survivor.name, detail], hud._choose.bind(index), 74, true)
		else:
			offer = _button(box, key, "%s 해금   ·   %d개\n%s" % [survivor.name, Profile.UNLOCKS[key], detail], _offer.bind(key), 74, key == pending)
		offer.add_theme_font_size_override("font_size", 17)
	box.add_child(UI.label("보조 무기", 18, UI.GOLD))
	box.add_child(UI.label("쌍월의 칼날이 주위를 돌며 적을 공격합니다.", 17))
	if profile.owned.orbit:
		_button(box, "ToggleOrbit", "쌍월의 칼날 해제" if profile.orbit else "쌍월의 칼날 장착", _toggle.bind("orbit"), 66, profile.orbit)
	else:
		_button(box, "orbit", "쌍월의 칼날 해금   ·   75개", _offer.bind("orbit"), 66)


func _show_skin(index: int) -> void:
	preview = index
	pending = ""
	note = ""
	_render()


func _skins() -> void:
	_preview_row(preview)
	for pair in [[0, 1], [2, 3]]:
		var row := _row(box)
		for index in pair:
			_button(row, "Skin%d" % index, Profile.SKINS[index], _show_skin.bind(index), 62, index == preview)
	box.add_child(UI.label("생존자 %d명 공용  ·  전투 능력은 그대로 유지됩니다." % HEROES.size(), 17, UI.MUTED))
	if profile.can_wear(preview):
		var wearing: bool = profile.equipped_skin() == preview
		_button(box, "Wear", "착용 중" if wearing else "착용하기", _toggle.bind("skin"), 68, true).disabled = wearing
	elif preview == 1:
		_button(box, "ice", "서리꽃 해금   ·   60개", _offer.bind("ice"))
	elif preview == 2:
		box.add_child(UI.label("처음으로 새벽까지 생존하면 획득합니다.", 18, UI.GOLD))
	else:
		box.add_child(UI.label("폐허의 성당에서 새벽까지 생존하면 획득합니다.", 18, UI.GOLD))


func _stages() -> void:
	var arts := {"forest": preload("res://assets/backgrounds/moonlit_forest.png"), "cathedral": preload("res://assets/backgrounds/cathedral.png"),
		"frost": preload("res://assets/backgrounds/frost_floor.png"), "ember": preload("res://assets/backgrounds/ember_floor.png")}
	for i in Stages.STAGES.size():
		var field: Dictionary = Stages.STAGES[i]
		var selected: bool = profile.stage == i
		var art := TextureRect.new()
		art.custom_minimum_size.y = STAGE_ART
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.texture = arts[field.ground]
		art.modulate = field.tint
		box.add_child(art)
		var suffix := "선택 중" if selected else "전장 선택"
		var callback := _pick_stage.bind(i)
		if not profile.stage_open(i):
			suffix = "해금   ·   %d개" % Profile.UNLOCKS[field.key]
			callback = _offer.bind(field.key)
		var choice := _button(box, "Stage%d" % i, "%s     /     %s\n%s" % [field.title, suffix, field.note], callback, 62, selected)
		choice.add_theme_font_size_override("font_size", 16)
		choice.disabled = selected


func _pick_stage(index: int) -> void:
	preview = index
	_toggle("stage")
	preview = profile.equipped_skin()
