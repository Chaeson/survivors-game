extends Node2D
## Ground items and boss chests: when they drop and what touching them does.
## Lives in the World, so it pauses with the fight.
signal used(kind: StringName)
signal chest_found

const Drop = preload("res://scripts/drop.gd")
const ITEMS: Array[StringName] = [&"heal", &"magnet", &"bomb"]
## Chance for an ordinary enemy to leave an item. Elites always leave one.
const COMMON_CHANCE := 0.015
## Items lying around at once; chests are never refused.
const MAX_ITEMS := 10
const HEAL_AMOUNT := 30
const BOMB_RANGE := 430.0
const BOMB_BASE := 45
const BOMB_PER_LEVEL := 12
const BOMB_COLOR := Color("ffb35c")

var player
var enemies: Node2D
var pickups: Node2D
var spells
## The stalker's trait doubles this.
var luck := 1.0


func attach(hero, foes: Node2D, gems: Node2D, magic) -> void:
	player = hero
	enemies = foes
	pickups = gems
	spells = magic


## Called for every kill. Returns the kind dropped, or &"" for nothing.
func roll(at: Vector2, boss: bool, elite: bool) -> StringName:
	if boss:
		return place(&"chest", at)
	if not elite and randf() >= COMMON_CHANCE * luck:
		return &""
	if items() >= MAX_ITEMS:
		return &""
	return place(ITEMS[randi() % ITEMS.size()], at)


func place(kind: StringName, at: Vector2) -> StringName:
	var drop := Drop.new()
	drop.setup(kind, at)
	drop.collected.connect(_on_collected)
	# Kills are reported outside physics callbacks, so the area can be added right away
	# and the cap below counts it within the same frame.
	add_child(drop)
	return kind


func items() -> int:
	var count := 0
	for drop in get_children():
		count += int(drop.kind != &"chest")
	return count


func _on_collected(kind: StringName) -> void:
	apply(kind)


func apply(kind: StringName) -> void:
	match kind:
		&"heal":
			player.heal(HEAL_AMOUNT)
		&"magnet":
			for gem in pickups.get_children():
				gem.summoned = true
		&"bomb":
			_explode()
		&"chest":
			chest_found.emit()
	used.emit(kind)


func _explode() -> void:
	spells.ring(BOMB_RANGE, BOMB_COLOR)
	for enemy in enemies.get_children():
		if enemy.dead or enemy.is_queued_for_deletion():
			continue
		if player.global_position.distance_to(enemy.global_position) <= BOMB_RANGE:
			enemy.take_damage(BOMB_BASE + BOMB_PER_LEVEL * enemy.enemy_level)
