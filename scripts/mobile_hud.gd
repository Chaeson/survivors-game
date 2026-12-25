extends Control

signal character_selected(weapon: int)
signal pause_requested
signal resume_requested
signal restart_requested

const UI = preload("res://scripts/game_theme.gd")
const Bestiary = preload("res://scripts/forest_bestiary.gd")
const SAFE = preload("res://scripts/safe_area.gd")
const Roster = preload("res://scripts/roster.gd")
const RunUpgrades = preload("res://scripts/run_upgrades.gd")
const COACH_SIZE := 20
const Emblem = preload("res://scripts/upgrade_emblem.gd")
const VOLUME_STEP := 0.1
var profile
var sound
var settings
var pause_summary := ""
var settings_back: Callable
var settings_info: Callable
var lodge := preload("res://scripts/moon_lodge.gd").new()
var health_label: Label
var health_bar: ProgressBar
var xp_bar: ProgressBar
var level_label: Label
var timer_label: Label
var kill_label: Label
var wave_label: Label
var banner_label: Label
var hint: Label
var moon_icon: Control
var game_ui: MarginContainer
var overlay: Control
var overlay_box: VBoxContainer
var overlay_shade: ColorRect
var best_time := 0.0
var blood_moon := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UI.make_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_hud()


func _safe_parent(parent: Node) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.set_script(SAFE)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return margin


func _build_hud() -> void:
	game_ui = _safe_parent(self)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 10)
	game_ui.add_child(column)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	column.add_child(row)
	var status := VBoxContainer.new()
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(status)
	wave_label = UI.label("WAVE 01   /   " + Bestiary.WAVE_NAMES[0], 17, UI.GOLD)
	status.add_child(wave_label)
	var stats := HBoxContainer.new()
	status.add_child(stats)
	timer_label = UI.label("00:00", 32)
	timer_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(timer_label)
	moon_icon = Control.new()
	moon_icon.custom_minimum_size = Vector2(64, 40)
	moon_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moon_icon.draw.connect(_draw_moon)
	moon_icon.hide()
	stats.add_child(moon_icon)
	kill_label = UI.label("0 처치", 18, UI.MUTED)
	stats.add_child(kill_label)
	var pause := UI.button("Ⅱ", func(): pause_requested.emit(), 64)
	pause.name = "PauseButton"
	pause.custom_minimum_size.x = 64
	pause.tooltip_text = "일시정지"
	row.add_child(pause)
	health_label = UI.label("체력 100 / 100", 16, UI.MUTED)
	column.add_child(health_label)
	health_bar = _bar(10)
	var health_fill := UI.panel(Color("b97570"), Color("b97570"))
	health_fill.set_content_margin_all(0)
	health_bar.add_theme_stylebox_override("fill", health_fill)
	column.add_child(health_bar)
	level_label = UI.label("LV. 1  ·  푸른 결정을 모아 성장하세요", 16, UI.MUTED)
	column.add_child(level_label)
	xp_bar = _bar(6)
	column.add_child(xp_bar)
	banner_label = UI.label("", 21, UI.GOLD)
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(banner_label)
	var space := Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(space)
	hint = UI.label("화면을 드래그해 이동  ·  공격은 자동", 17, UI.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(hint)
	game_ui.hide()


func _bar(height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size.y = height
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bar


func _new_overlay() -> VBoxContainer:
	close_overlay()
	overlay = Control.new()
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_shade = ColorRect.new()
	overlay_shade.color = Color(0.013, 0.042, 0.064, 0.83)
	overlay.add_child(overlay_shade)
	overlay_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var safe := _safe_parent(overlay)
	var center := CenterContainer.new()
	safe.add_child(center)
	overlay_box = VBoxContainer.new()
	overlay_box.add_theme_constant_override("separation", 16)
	overlay_box.custom_minimum_size.x = 460
	center.add_child(overlay_box)
	return overlay_box


func _heading(kicker: String, title: String, subtitle: String) -> void:
	var overline := UI.label(kicker, 16, UI.GOLD)
	overlay_box.add_child(overline)
	var heading := UI.label(title, 42)
	overlay_box.add_child(heading)
	var body := UI.label(subtitle, 19, UI.MUTED)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	overlay_box.add_child(body)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 12
	overlay_box.add_child(spacer)


func show_start(record: float) -> void:
	best_time = record
	lodge.attach(self)
	lodge.lobby()


func _choose(index: int) -> void:
	if index < 0 or index >= Roster.SURVIVORS.size():
		return
	var key: String = Roster.of(index).key
	if not key.is_empty() and not profile.owned[key]:
		lodge.open(1)
		return
	lodge.page = -2
	close_overlay()
	game_ui.show()
	character_selected.emit(index)


func close_overlay() -> void:
	if is_instance_valid(overlay):
		remove_child(overlay)
		overlay.queue_free()
	overlay = null


func cue(id: StringName) -> void:
	if sound != null:
		sound.play(id)


## `info` adds a link to the privacy policy. The pause screen leaves it out.
func show_settings(back: Callable, info := Callable()) -> void:
	settings_back = back
	settings_info = info
	_render_settings()


func _render_settings() -> void:
	_new_overlay()
	_heading("SETTINGS", "설정", "소리와 진동, 화면 효과를 조절합니다.")
	_volume_row("배경음악", "Music", settings.music, settings.set_music)
	_volume_row("효과음", "Sfx", settings.sfx, settings.set_sfx)
	var buzz := UI.button("진동     /     " + ("켜짐" if settings.haptics else "꺼짐"), func():
		settings.set_haptics(not settings.haptics)
		settings.buzz(40)
		_render_settings(), 70)
	buzz.name = "Haptics"
	overlay_box.add_child(buzz)
	var shaking := UI.button("화면 흔들림     /     " + ("켜짐" if settings.shake else "꺼짐"), func():
		settings.set_shake(not settings.shake)
		_render_settings(), 70)
	shaking.name = "Shake"
	overlay_box.add_child(shaking)
	var speech := UI.button("Language     /     " + settings.Lang.CHOICE_NAMES[settings.language], func():
		settings.next_language()
		_render_settings(), 70)
	speech.name = "Language"
	overlay_box.add_child(speech)
	if settings_info.is_valid():
		var policy := UI.button("개인정보 처리방침", settings_info, 62)
		policy.name = "Privacy"
		overlay_box.add_child(policy)
	var done := UI.button("돌아가기", settings_back, 70)
	done.name = "SettingsBack"
	overlay_box.add_child(done)


func _volume_row(title: String, id: String, level: float, change: Callable) -> void:
	overlay_box.add_child(UI.label("%s   %d%%" % [title, roundi(level * 100.0)], 19))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	overlay_box.add_child(row)
	for step in [-VOLUME_STEP, VOLUME_STEP]:
		var quieter: bool = step < 0.0
		var button := UI.button("−" if quieter else "+", func():
			change.call(level + step)
			_render_settings(), 62)
		button.name = id + ("Down" if quieter else "Up")
		button.custom_minimum_size.x = 78
		button.disabled = level <= 0.0 if quieter else level >= 1.0
		button.accessibility_name = "%s %s" % [title, "줄이기" if quieter else "키우기"]
		row.add_child(button)
		if quieter:
			var bar := _bar(14)
			bar.name = id + "Level"
			bar.max_value = 1.0
			bar.value = level
			bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(bar)


func show_pause(upgrade_summary := "") -> void:
	pause_summary = upgrade_summary
	_new_overlay()
	_heading("TAKE A BREATH", "잠시 쉬어가기", "숲은 기다려 줍니다." if upgrade_summary.is_empty() else "이번 전투에서 얻은 능력")
	if not upgrade_summary.is_empty():
		var powers := UI.label(upgrade_summary, 18)
		powers.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		overlay_box.add_child(powers)
	overlay_box.add_child(UI.button("계속하기", func(): resume_requested.emit()))
	var options := UI.button("설정", func(): show_settings(show_pause.bind(pause_summary)))
	options.name = "Settings"
	overlay_box.add_child(options)
	overlay_box.add_child(UI.button("처음부터 다시", func(): restart_requested.emit()))


## Boss chest contents. `rewards` are card ids already applied to the run.
func show_chest(rewards: Array[String], done: Callable) -> void:
	_new_overlay()
	_heading("TREASURE", "보물 상자", "보스가 남긴 상자를 열었습니다." if not rewards.is_empty() else "더 강해질 능력이 없어 체력을 모두 회복했습니다.")
	for id in rewards:
		var card: Dictionary = RunUpgrades.CARDS[id]
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 14)
		var icon := Emblem.new()
		icon.id = id
		icon.tint = RunUpgrades.COLORS[card.kind]
		icon.custom_minimum_size = Vector2(60, 60)
		row.add_child(icon)
		var reward := UI.label("%s   ·   %s" % [card.kind, card.title], 22, RunUpgrades.COLORS[card.kind])
		reward.name = "Reward"
		row.add_child(reward)
		overlay_box.add_child(row)
	var take := UI.button("받기", done)
	take.name = "TakeChest"
	overlay_box.add_child(take)


func show_result(won: bool, seconds: float, kills: int, level: int, record: float, gain: int, prizes := PackedStringArray()) -> void:
	game_ui.hide()
	_new_overlay()
	_heading("DAWN BREAKS" if won else "THE FOREST REMEMBERS", "새벽을 맞이했습니다" if won else "밤에 남긴 발자취", "다음 여정에서는 더 멀리 나아갈 수 있습니다." if not won else "어둠을 이겨냈습니다. 또 다른 생존자로 도전해 보세요.")
	overlay_box.add_child(UI.label("%02d:%02d" % [int(seconds) / 60, int(seconds) % 60], 64, UI.GOLD))
	overlay_box.add_child(UI.label("%d 처치    /    레벨 %d" % [kills, level], 24))
	overlay_box.add_child(UI.label("%s   ·   최고 생존  %02d:%02d" % [profile.mode().title, int(record) / 60, int(record) % 60], 18, UI.MUTED))
	if profile.error.is_empty():
		overlay_box.add_child(UI.label("달 조각   +%d개" % gain, 30, Color("9ce4d1")))
		overlay_box.add_child(UI.label("보유 달 조각   %d개" % profile.shards, 18))
		for prize in prizes:
			overlay_box.add_child(UI.label("첫 생존 보상  ·  %s 획득" % prize, 18, UI.GOLD))
		for feat in profile.fresh:
			overlay_box.add_child(UI.label("업적 달성  ·  %s" % feat.title, 18, UI.GOLD))
		if not profile.fresh.is_empty():
			overlay_box.add_child(UI.label("기록실에서 보상을 받을 수 있습니다.", 16, UI.MUTED))
	else:
		overlay_box.add_child(UI.label(profile.error, 17, UI.GOLD))
	var back := UI.button("로비로 돌아가기", func(): restart_requested.emit(), 76)
	back.name = "ReturnToLobby"
	overlay_box.add_child(back)


func update_health(current: int, maximum: int) -> void:
	health_label.text = "체력 %d / %d" % [current, maximum]
	health_bar.max_value = maximum
	health_bar.value = current


func update_xp(current: int, required: int, level: int) -> void:
	level_label.text = "LV. %d   ·   경험치 %d / %d" % [level, current, required]
	xp_bar.max_value = required
	xp_bar.value = current


func _draw_moon() -> void:
	var center := moon_icon.size * 0.5
	for i in [26, 22, 18]:
		moon_icon.draw_circle(center, i, Color("ff553316"))
	moon_icon.draw_circle(center, 15, Color("ffac73"))
	moon_icon.draw_circle(center + Vector2(-1, 1), 14, Color("e44b36"))
	moon_icon.draw_arc(center, 17, -2.4, 0.4, 22, Color("ffbe8b"), 1)
	for spot in [Vector2(-6, -2), Vector2(4, 5), Vector2(-2, 6), Vector2(-2, -8)]:
		moon_icon.draw_rect(Rect2(center + spot, Vector2(4, 3)), Color("ae3040"))
	for streak in [Vector2(-24, 3), Vector2(6, -5), Vector2(-18, 7)]:
		moon_icon.draw_rect(Rect2(center + streak, Vector2(18, 2)), Color("5a2738"))


func show_blood_moon() -> void:
	blood_moon = true
	moon_icon.show()
	wave_label.add_theme_color_override("font_color", Color("ff9a78"))
	timer_label.add_theme_color_override("font_color", Color("ffbaa1"))
	banner_label.add_theme_color_override("font_color", Color("ffccb2"))
	banner_label.add_theme_color_override("font_outline_color", Color("2a0e1a"))
	banner_label.add_theme_constant_override("outline_size", 6)
	banner_label.text = "붉은 달이 떠오릅니다"


func update_hint(seconds: float, warning: String, coaching := "") -> void:
	var message := warning
	if message.is_empty():
		if not coaching.is_empty():
			message = coaching
		elif blood_moon:
			message = "붉은 달  ·  적 이동 속도 10% 증가"
		elif seconds >= 60.0:
			message = "보라색 정예 몬스터  ·  경험치 3배"
		else:
			message = "화면을 드래그해 이동  ·  공격은 자동"
	if hint.text != message:
		hint.text = message
		var plain := warning.is_empty() and coaching.is_empty()
		hint.add_theme_color_override("font_color", UI.MUTED if plain else Color("ffda99"))
		hint.add_theme_font_size_override("font_size", 17 if coaching.is_empty() or not warning.is_empty() else COACH_SIZE)


func update_run(seconds: float, kills: int, wave: int) -> void:
	timer_label.text = "%02d:%02d" % [int(seconds) / 60, int(seconds) % 60]
	kill_label.text = "%d 처치" % kills
	wave_label.text = "WAVE %02d   /   %s" % [wave, Bestiary.wave_name(wave, profile.stage)]
	if blood_moon:
		wave_label.text += "   ·   붉은 달"
