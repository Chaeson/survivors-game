extends Control

signal upgrade_selected(upgrade_id: String)

const UPGRADES := {
	"damage": {
		"title": "날카로운 힘",
		"body": "모든 기본 공격의 피해량 +6"
	},
	"fire_rate": {
		"title": "빠른 주문",
		"body": "공격 간격 감소"
	},
	"speed": {
		"title": "민첩한 발걸음",
		"body": "이동 속도 증가"
	},
	"magnet": {
		"title": "흡혈 자석",
		"body": "경험치 수집 범위 증가"
	},
	"pierce": {
		"title": "관통 사격",
		"body": "투사체 관통 +1"
	},
	"health": {
		"title": "붉은 심장",
		"body": "최대 체력 +20 및 회복"
	},
	"aura": {
		"title": "달빛 결계",
		"body": "주변의 적에게 주기적으로 피해"
	}
}

@onready var title_label: Label = %Title
@onready var button_box: VBoxContainer = %ButtonBox


func _ready() -> void:
	theme = preload("res://scripts/game_theme.gd").make_theme()
	hide()


func show_choices(level: int) -> void:
	get_tree().paused = true
	title_label.text = "레벨 %d 달성" % level

	for child in button_box.get_children():
		button_box.remove_child(child)
		child.queue_free()

	var ids := UPGRADES.keys()
	ids.shuffle()
	for id in ids.slice(0, 3):
		var button := Button.new()
		button.custom_minimum_size = Vector2(380, 94)
		button.text = "%s\n%s" % [UPGRADES[id]["title"], UPGRADES[id]["body"]]
		button.pressed.connect(_select.bind(id))
		button_box.add_child(button)

	show()


func _select(upgrade_id: String) -> void:
	if not visible:
		return
	hide()
	upgrade_selected.emit(upgrade_id)
