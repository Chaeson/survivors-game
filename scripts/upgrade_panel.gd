extends Control

signal upgrade_selected(upgrade_id: String)
signal rerolled

const UI = preload("res://scripts/game_theme.gd")
const RunUpgrades = preload("res://scripts/run_upgrades.gd")
const Emblem = preload("res://scripts/upgrade_emblem.gd")

@onready var title_label: Label = %Title
@onready var button_box: VBoxContainer = %ButtonBox
@onready var reroll_button: Button = %Reroll

var upgrades: RunUpgrades


func _ready() -> void:
	theme = UI.make_theme()
	$Panel.add_theme_stylebox_override("panel", UI.panel(Color("0d201ff7"), Color("647461")))
	%Crest.draw.connect(_draw_crest)
	reroll_button.pressed.connect(_reroll)
	reroll_button.add_theme_stylebox_override("normal", UI.panel(Color("202f29"), Color("938153")))
	reroll_button.add_theme_color_override("font_color", UI.GOLD.lightened(0.28))
	reroll_button.add_theme_color_override("font_disabled_color", UI.MUTED)
	hide()


func _draw_crest() -> void:
	var center := Vector2(%Crest.size.x / 2, 19)
	%Crest.draw_circle(center, 15, UI.GOLD, true, -1, true)
	%Crest.draw_circle(center + Vector2(6, -5), 13.5, Color("0d201f"), true, -1, true)
	for side in [-1, 1]:
		var axis := Vector2(side, 0)
		%Crest.draw_line(center + axis * 36, center + axis * 101, Color("867448"), 1.2, true)
		var point := center + axis * 28
		%Crest.draw_colored_polygon(PackedVector2Array([point + Vector2.UP * 5, point + Vector2.RIGHT * 3,
			point + Vector2.DOWN * 5, point + Vector2.LEFT * 3]), UI.GOLD)


func show_choices(level: int) -> void:
	get_tree().paused = true
	title_label.text = "레벨 %d 달성" % level
	upgrades.draw()
	_refresh()
	show()


func _refresh() -> void:
	for child in button_box.get_children():
		button_box.remove_child(child)
		child.queue_free()
	for id in upgrades.choices:
		button_box.add_child(_make_card(id))
	reroll_button.disabled = not upgrades.can_reroll()
	reroll_button.text = "다시 뽑기   ·   한 판에 1회" if not reroll_button.disabled else "다시 뽑기 소진"
	if not OS.has_feature("mobile"):
		button_box.get_child(0).grab_focus()


func _make_card(id: String) -> Button:
	var data: Dictionary = RunUpgrades.CARDS[id]
	var tint: Color = RunUpgrades.COLORS[data.kind]
	var card := Button.new()
	card.name = id
	card.custom_minimum_size.y = 110
	var base := Color("142a27").lerp(tint, 0.04)
	card.add_theme_stylebox_override("normal", UI.panel(base, base.lerp(tint, 0.30)))
	card.add_theme_stylebox_override("hover", UI.panel(base.lerp(tint, 0.10), tint))
	card.add_theme_stylebox_override("pressed", UI.panel(base.lerp(tint, 0.18), tint))
	var icon := Emblem.new()
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.position = Vector2(14, 25)
	icon.id = id
	icon.tint = tint
	card.add_child(icon)
	var copy := VBoxContainer.new()
	copy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	copy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	copy.offset_left = 88
	copy.offset_right = -12
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 1)
	card.add_child(copy)
	var badge: String = data.kind
	if data.get("limit", 1) == 1:
		badge += "   ·   고유"
	else:
		badge += "   ·   Lv. %d" % (upgrades.rank(id) + 1)
	copy.add_child(UI.label(badge, 15, tint))
	copy.add_child(UI.label(data.title, 23))
	var body := UI.label(upgrades.description(id), 17, Color("c2d3ca"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.add_child(body)
	card.accessibility_name = "%s, %s, %s" % [data.title, badge, body.text]
	card.pressed.connect(_choose_card.bind(card, id))
	return card


func _choose_card(card: Button, id: String) -> void:
	if card.get_parent() == button_box:
		_select(id)


func _reroll() -> void:
	if visible and upgrades.reroll():
		rerolled.emit()
		_refresh()


func _select(upgrade_id: String) -> void:
	if not visible or not upgrades.available(upgrade_id):
		return
	hide()
	upgrade_selected.emit(upgrade_id)
