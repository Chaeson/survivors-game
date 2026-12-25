extends Node2D
## Run-only weapons and reactive powers. The World pauses their cooldowns and animations together.
## Levels and numbers come from weapon_book.gd through the run's upgrades.

const RunUpgrades = preload("res://scripts/run_upgrades.gd")
const Patch = preload("res://scripts/weapons/thorn_patch.gd")
const Meteor = preload("res://scripts/weapons/meteor.gd")
const Wisp = preload("res://scripts/weapons/wisp.gd")
const Lance = preload("res://scripts/weapons/lance.gd")
## Weapons that fire on their own cooldown, in casting order.
const TIMED := ["aura", "chain", "bramble", "meteor", "wisp", "lance"]
## Wait this long before trying again when a weapon found nothing to hit.
const RETRY := 0.25
const BRAMBLE_RANGE := 340.0
const METEOR_RANGE := 430.0
const AURA := Color("a9d1ad")
const ICE := Color("87ddff")
const BOLT := Color("b6a0ff")
const THORNS := Color("ff9d80")

signal cast(id: StringName)

@onready var player = %Player
@onready var enemies: Node2D = %Enemies

var timers := {}
## Multiplier on every weapon cooldown; the mage's trait lowers it.
var haste := 1.0
var frost_time := 0.0
var feast_kills := 0
var collected_gems := 0
var xp_remainder := 0
var upgrades: RunUpgrades


func _ready() -> void:
	player.hurt.connect(_on_hurt)


func tick(delta: float) -> void:
	for id in TIMED:
		if upgrades.rank(id) == 0:
			continue
		timers[id] = float(timers.get(id, 0.0)) - delta
		if timers[id] <= 0.0:
			var fired: bool = call("_cast_" + id)
			timers[id] = float(upgrades.weapon_stat(id, "cooldown")) * haste if fired else RETRY
	if upgrades.rank("frost"):
		frost_time -= delta
		if frost_time <= 0:
			frost_time = 5.0
			pulse(210, 0, ICE)
			cast.emit(&"frost")


func _on_hurt() -> void:
	if upgrades.rank("thorns"):
		pulse(135, 32, THORNS)
		cast.emit(&"thorns")


func on_kill() -> void:
	if not upgrades.rank("feast") or player.dying:
		return
	feast_kills += 1
	if feast_kills == 10:
		feast_kills = 0
		if player.health < player.max_health:
			player.heal(5)
			cast.emit(&"heal")
			ring(45, Color("75f5a4"))


func collect_xp(value: int) -> int:
	if upgrades.rank("burst"):
		collected_gems += 1
	if not upgrades.rank("wisdom"):
		return value
	xp_remainder += value
	var bonus := floori(xp_remainder / 4.0)
	xp_remainder %= 4
	return value + bonus


func pulse(radius: float, power: int, color: Color) -> void:
	for enemy in enemies.get_children():
		if enemy.dead or enemy.is_queued_for_deletion():
			continue
		if player.global_position.distance_squared_to(enemy.global_position) <= radius * radius:
			if power > 0:
				enemy.take_damage(power)
			else:
				enemy.chill()
	ring(radius, color)


func ring(radius: float, color: Color) -> void:
	var arc := Line2D.new()
	arc.position = player.position
	arc.width = 3.0
	arc.default_color = color
	for i in 49:
		arc.add_point(Vector2.RIGHT.rotated(i * TAU / 48.0) * radius)
	add_child(arc)
	arc.scale = Vector2.ONE * 0.68
	var animation := arc.create_tween()
	animation.tween_property(arc, "scale", Vector2.ONE, 0.23).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	animation.parallel().tween_property(arc, "modulate:a", 0.0, 0.4)
	animation.tween_callback(arc.queue_free)


func _living(reach: float) -> Array[Node2D]:
	var found: Array[Node2D] = []
	for enemy in enemies.get_children():
		if enemy.dead or enemy.is_queued_for_deletion():
			continue
		if player.global_position.distance_squared_to(enemy.global_position) <= reach * reach:
			found.append(enemy)
	return found


func _cast_aura() -> bool:
	pulse(upgrades.weapon_stat("aura", "radius"), upgrades.weapon_stat("aura", "damage"), AURA)
	return true


func _cast_chain() -> bool:
	return chain_lightning()


func _cast_bramble() -> bool:
	var targets := _living(BRAMBLE_RANGE)
	targets.shuffle()
	var count: int = mini(upgrades.weapon_stat("bramble", "count"), targets.size())
	for i in count:
		var patch := Patch.new()
		add_child(patch)
		patch.setup(enemies, targets[i].global_position, upgrades.weapon_stat("bramble", "radius"),
			upgrades.weapon_stat("bramble", "damage"), upgrades.weapon_stat("bramble", "chill") > 0)
	if count > 0:
		cast.emit(&"bramble")
	return count > 0


func _cast_meteor() -> bool:
	var targets := _living(METEOR_RANGE)
	targets.shuffle()
	var count: int = mini(upgrades.weapon_stat("meteor", "count"), targets.size())
	for i in count:
		var star := Meteor.new()
		add_child(star)
		star.setup(enemies, targets[i].global_position, upgrades.weapon_stat("meteor", "radius"),
			upgrades.weapon_stat("meteor", "damage"))
		if i == 0:
			star.landed.connect(func(): cast.emit(&"meteor"))
	return count > 0


func _cast_wisp() -> bool:
	if _living(INF).is_empty():
		return false
	var count: int = upgrades.weapon_stat("wisp", "count")
	var start := randf() * TAU
	for i in count:
		var light := Wisp.new()
		add_child(light)
		light.setup(enemies, player.global_position, upgrades.weapon_stat("wisp", "damage"),
			Vector2.RIGHT.rotated(start + i * TAU / count))
	cast.emit(&"wisp")
	return true


func _cast_lance() -> bool:
	var nearest: Node2D
	var best := INF
	for enemy in _living(INF):
		var distance: float = player.global_position.distance_squared_to(enemy.global_position)
		if distance < best:
			nearest = enemy
			best = distance
	if nearest == null:
		return false
	var aim: Vector2 = player.global_position.direction_to(nearest.global_position)
	if aim.is_zero_approx():
		aim = Vector2.RIGHT
	for i in int(upgrades.weapon_stat("lance", "count")):
		var spear := Lance.new()
		add_child(spear)
		spear.setup(enemies, player.global_position, aim * (1 if i == 0 else -1),
			upgrades.weapon_stat("lance", "damage"), upgrades.weapon_stat("lance", "width"))
	cast.emit(&"lance")
	return true


## True once enough gems are banked for a volley of stars. The game fires them,
## because projectiles must be added outside the gem's collision callback.
func take_burst() -> bool:
	if upgrades.rank("burst") == 0:
		return false
	var cost: int = upgrades.weapon_stat("burst", "gems")
	if collected_gems < cost:
		return false
	collected_gems -= cost
	return true


func chain_lightning() -> bool:
	var point: Vector2 = player.global_position
	var struck: Array[Node2D] = []
	var targets := enemies.get_children()
	var power: int = upgrades.weapon_stat("chain", "damage")
	for jump in int(upgrades.weapon_stat("chain", "jumps")):
		var best := 360.0 if jump == 0 else 185.0
		var nearest: Node2D
		for enemy in targets:
			if enemy.dead or enemy.is_queued_for_deletion() or enemy in struck:
				continue
			var distance := point.distance_to(enemy.global_position)
			if distance <= best:
				best = distance
				nearest = enemy
		if nearest == null:
			break
		struck.append(nearest)
		_bolt(point, nearest.global_position)
		point = nearest.global_position
		nearest.take_damage(power)
	if not struck.is_empty():
		cast.emit(&"chain")
	return not struck.is_empty()


func _bolt(start: Vector2, finish: Vector2) -> void:
	var outer := Line2D.new()
	var side := start.direction_to(finish).orthogonal()
	outer.add_point(to_local(start))
	for i in range(1, 6):
		outer.add_point(to_local(start.lerp(finish, i / 6.0)) + side * (7 if i % 2 else -5))
	outer.add_point(to_local(finish))
	outer.width = 8
	outer.default_color = Color(BOLT, 0.52)
	var core := Line2D.new()
	core.points = outer.points
	core.width = 2.5
	core.default_color = Color("f2edff")
	outer.add_child(core)
	add_child(outer)
	var flash := outer.create_tween()
	flash.tween_property(outer, "modulate:a", 0.0, 0.32)
	flash.tween_callback(outer.queue_free)
