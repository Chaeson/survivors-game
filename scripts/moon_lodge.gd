extends RefCounted
## Built inside the HUD safe area. Rebuild a page only after a user action or a store response.
const UI = preload("res://scripts/game_theme.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const Wardrobe = preload("res://scripts/wardrobe.gd")
const OutfitPreview = preload("res://scripts/outfit_preview.gd")
const SHARD = preload("res://assets/sprites/moon_shard.svg")
const PAGES := ["성장", "상점", "의상", "전장"]
const TITLES := ["영구 성장", "여행자의 상점", "의상실", "전장 선택"]
const HEROES := ["검의 수호자", "별빛 사냥꾼", "달의 마도사", "황혼의 추적자"]
const DETAILS := [
	["달빛 후드와 장검", "가죽 외투와 수정 지팡이", "초승달 후드와 마법 구슬", "모피 망토와 고리칼"],
	["얼음 투구와 대검", "깃털 모자와 눈꽃 지팡이", "서리꽃 모자와 얼음 결정", "얼음 견갑과 고리칼"],
	["날개 투구와 태양검", "월계관과 태양 지팡이", "광륜과 새벽 날개", "매의 날개와 태양 고리칼"],
	["뿔 투구와 흑철 대검", "깃털 견갑과 낫 지팡이", "악마의 뿔과 박쥐 날개", "가시 견갑과 핏빛 고리칼"],
]
const SKILLS := ["검 휘두르기  ·  높은 체력", "빠른 마법탄  ·  균형 잡힌 전투", "세 갈래 마법  ·  넓은 공격 범위", "돌아오는 칼날  ·  연속 관통"]
const NAMES := {"warden": "황혼의 추적자", "ice": "서리꽃 의상", "orbit": "쌍월의 칼날", "chapel": "폐허의 성당"}
var hud
var profile
var market
var box: VBoxContainer
var page := -1
var pending := ""
var preview := 0
var preview_hero := 0
var note := ""
var allow_test_costumes := OS.is_debug_build()


func attach(owner_hud) -> void:
	hud = owner_hud
	profile = hud.profile
	market = hud.market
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
		var policy := _button(row, "Privacy", "개인정보 처리방침", _privacy, 52)
		policy.add_theme_font_size_override("font_size", 16)
		policy.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		policy.flat = true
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
		var portrait := _portrait(index, skin, 80)
		choice.add_child(portrait)
		portrait.set_anchors_preset(Control.PRESET_CENTER)
		portrait.position = (choice.size - portrait.custom_minimum_size) * 0.5
		portrait.size = portrait.custom_minimum_size


func _tabs() -> void:
	var row := _row(box, 8)
	for i in range(PAGES.size()):
		_button(row, "Tab%d" % i, PAGES[i], open.bind(i), 64, page == i)


func lobby() -> void:
	page = -1
	pending = ""
	note = ""
	_screen(false)
	_title("N I G H T F A L L")
	box.add_child(UI.label("폐허의 성당" if profile.chapel else "밤의 숲", 44))
	box.add_child(UI.label("강화된 적  ·  달 조각 +25%" if profile.chapel else "새벽까지 5분을 버티세요", 19))
	var gap := Control.new()
	gap.custom_minimum_size.y = 70
	box.add_child(gap)
	var stats := _row(box)
	var section := UI.label("생존자 선택", 17, UI.GOLD)
	section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(section)
	var best := UI.label("최고 생존   %02d:%02d" % [int(profile.best) / 60, int(profile.best) % 60], 16)
	best.add_theme_color_override("font_outline_color", Color("061320"))
	best.add_theme_constant_override("outline_size", 5)
	stats.add_child(best)
	for index in range(4):
		var locked: bool = index == 3 and not profile.owned.warden
		var action: Callable = open.bind(1) if locked else hud._choose.bind(index)
		var hero := _button(box, "Character%d" % index, "", action, 85)
		var content := _row(hero, 14)
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		content.offset_left = 12
		content.offset_right = -18
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(_portrait(index, profile.equipped_skin(), 70))
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.add_child(copy)
		copy.add_child(UI.label(HEROES[index], 21, UI.GOLD if locked else UI.INK))
		copy.add_child(UI.label("달 조각 85개로 해금" if locked else SKILLS[index], 16, UI.MUTED))
		var arrow := UI.label("상점" if locked else "›", 17 if locked else 28, UI.GOLD)
		arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		content.add_child(arrow)
	_tabs()
	var status: String = "%s   ·   %s" % [Profile.SKINS[profile.equipped_skin()], "쌍월의 칼날 장착" if profile.orbit else "기본 무기"]
	box.add_child(UI.label(profile.error if not profile.error.is_empty() else status, 16, UI.MUTED))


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
		if market.available():
			content.text += "\n\n개발용 결제는 Apple이 처리하며, 앱은 의상 보유 여부를 확인합니다."
		if market.has_ads():
			content.text += "\n\n테스트 광고를 요청하면 Google 광고 서비스에 기기와 네트워크 정보가 전달될 수 있습니다."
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
	elif cost > 0:
		pending = key
	_render()


func _confirm() -> void:
	var key := pending
	pending = ""
	if profile.purchase(key):
		note = "다음 전투부터 적용됩니다."
		if key == "ice":
			preview = 1
		if key == "warden":
			note = "로비에서 황혼의 추적자를 선택할 수 있습니다."
	else:
		note = "구매하지 못했습니다. 잔액을 확인해 주세요."
	_render()


func _growth() -> void:
	box.add_child(UI.label("모든 생존자에게 영구 적용됩니다.", 18, UI.MUTED))
	for key in Profile.UPGRADES:
		var data: Array = Profile.UPGRADES[key]
		var rank: int = profile.ranks[key]
		var cost: int = profile.price(key)
		var price := "%d개" % cost if cost else "최대"
		var offer := _button(box, key, "%s   %d / 5      ·      %s\n%s" % [data[0], rank, price, data[1]], _offer.bind(key), 84, key == pending)
		offer.alignment = HORIZONTAL_ALIGNMENT_LEFT
		offer.disabled = cost == 0


func _toggle(key: String) -> void:
	pending = ""
	if profile.equip(key, preview):
		note = "선택을 저장했습니다."
	_render()


func _gear() -> void:
	var row := _row(box)
	row.add_child(_portrait(3, profile.equipped_skin(), 111))
	var text := UI.label("황혼의 추적자\n되돌아오는 원형 칼날로\n적을 두 번 공격합니다.", 18)
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(text)
	if profile.owned.warden:
		_button(box, "SelectWarden", "추적자로 전투 시작", hud._choose.bind(3), 70, true)
	else:
		_button(box, "warden", "추적자 해금   ·   85개", _offer.bind("warden"), 70)
	box.add_child(UI.label("보조 무기", 18, UI.GOLD))
	box.add_child(UI.label("쌍월의 칼날이 주위를 돌며 적을 공격합니다.", 18))
	if profile.owned.orbit:
		_button(box, "ToggleOrbit", "쌍월의 칼날 해제" if profile.orbit else "쌍월의 칼날 장착", _toggle.bind("orbit"), 70, profile.orbit)
	else:
		_button(box, "orbit", "쌍월의 칼날 해금   ·   75개", _offer.bind("orbit"), 70)


func _show_skin(index: int) -> void:
	preview = index
	pending = ""
	note = ""
	if index == 3 and market.available() and not profile.has_pack and not market.queried:
		market.request("catalog")
	_render()


func _skins() -> void:
	_preview_row(preview)
	var show_pack: bool = allow_test_costumes or market.available()
	for pair in [[0, 1], [2, 3] if show_pack else [2]]:
		var row := _row(box)
		for index in pair:
			_button(row, "Skin%d" % index, Profile.SKINS[index], _show_skin.bind(index), 62, index == preview)
	box.add_child(UI.label("생존자 4명 공용  ·  전투 능력은 그대로 유지됩니다.", 17, UI.MUTED))
	if profile.can_wear(preview):
		var wearing: bool = profile.equipped_skin() == preview
		_button(box, "Wear", "착용 중" if wearing else "착용하기", _toggle.bind("skin"), 68, true).disabled = wearing
	elif preview == 1:
		_button(box, "ice", "서리꽃 해금   ·   60개", _offer.bind("ice"))
	elif preview == 2:
		box.add_child(UI.label("처음으로 5분을 생존하면 획득합니다.", 18, UI.GOLD))
	elif market.available():
		if not market.action.is_empty():
			box.add_child(UI.label("App Store 확인 중…", 18, UI.GOLD))
		elif not market.price.is_empty():
			_button(box, "Buy", "붉은 달 의상 세트   ·   " + market.price, _native.bind("buy"))
		else:
			_button(box, "ReloadPrice", "상품 정보 다시 확인", _native.bind("catalog"))
		if market.action.is_empty():
			_button(box, "Restore", "구매 복원", _native.bind("restore"), 60)
	else:
		box.add_child(UI.label("붉은 달 의상 세트  ·  미리보기", 18, UI.GOLD))


func _native(command: String) -> void:
	if market.request(command):
		note = ""
		_render()


func store_result(outcome: String) -> void:
	if page == 2:
		note = {"pending": "구매 승인을 기다리는 중입니다.", "failed": "스토어 연결을 확인해 주세요.",
			"unavailable": "현재 판매 중인 상품이 없습니다.", "cancelled": "구매를 취소했습니다.",
			"restored": "구매 내역을 확인했습니다.", "purchased": "구매 내역을 확인했습니다."}.get(outcome, "")
		_render()
	elif page == -1 and hud.overlay != null and not hud.game_ui.visible:
		lobby()


func _stages() -> void:
	for i in range(2):
		var selected: bool = profile.chapel == (i == 1)
		var art := TextureRect.new()
		art.custom_minimum_size.y = 96
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.texture = preload("res://assets/backgrounds/moonlit_forest.png") if i == 0 else preload("res://assets/backgrounds/cathedral.png")
		box.add_child(art)
		var title := "밤의 숲" if i == 0 else "폐허의 성당"
		var suffix := "선택 중" if selected else "전장 선택"
		var callback := _toggle.bind("chapel")
		if i == 1 and not profile.owned.chapel:
			suffix = "해금   ·   110개"
			callback = _offer.bind("chapel")
		_button(box, "Stage%d" % i, title + "     /     " + suffix, callback, 64, selected).disabled = selected
	box.add_child(UI.label("성당은 적이 더 강하며 달 조각을 25% 더 줍니다.", 17, UI.MUTED))
