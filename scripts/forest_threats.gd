extends Node2D
## One warning at a time keeps a safe route readable even in a dense wave.
signal summon_requested(points: PackedVector2Array)

enum Attack { NONE, POUNCE, THORNS, SUMMON, VOLLEY, CHARGE }

const Bestiary = preload("res://scripts/forest_bestiary.gd")
const THORN_RADIUS := 68.0
const ORB_SPEED := 165.0
const ORB_LIFETIME := 2.6
const ORB_HIT_RADIUS := 21.0
const FIRE := Color("ff795a")
const GOLD := Color("ffdd9a")
const MAGIC := Color("ff6683")
const LEAF := Color("d6df74")
const WARNINGS := {
	Attack.NONE: "",
	Attack.POUNCE: "늑대 돌진  ·  옆으로 피하세요",
	Attack.THORNS: "가시가 솟기 전에 원을 벗어나세요",
	Attack.SUMMON: "가시나무 정령이 깨어납니다",
	Attack.VOLLEY: "방사형 마법탄  ·  빛줄기 사이로 이동하세요",
	Attack.CHARGE: "월식의 군주 돌진  ·  옆으로 피하세요",
}

@onready var player = %Player
@onready var enemies: Node2D = %Enemies
var caster
var attack := Attack.NONE
var origin := Vector2.ZERO
var aim := Vector2.ZERO
var marks := PackedVector2Array()
var windup := 0.0
var remaining := 0.0
var rest := 0.0
var eruption := 0.0
var orb_time := 0.0
var orb_directions := PackedVector2Array()
var orb_origin := Vector2.ZERO
var orb_damage := 0


func warning() -> String:
	if is_instance_valid(caster) and caster.form == Bestiary.BELL_KEEPER:
		return "종소리가 울리기 전에 원을 벗어나세요" if attack == Attack.THORNS else "가고일이 깨어납니다"
	if is_instance_valid(caster) and caster.form == Bestiary.FALLEN_ANGEL and attack == Attack.CHARGE:
		return "대천사 돌진  ·  옆으로 피하세요"
	return WARNINGS[attack]


func _physics_process(delta: float) -> void:
	if eruption > 0.0:
		eruption = maxf(0.0, eruption - delta)
		queue_redraw()
	if orb_time > 0.0:
		_move_orbs(delta)
		queue_redraw()
	if attack != Attack.NONE:
		if not is_instance_valid(caster) or not caster.is_inside_tree() or caster.dead:
			attack = Attack.NONE
			caster = null
			rest = 0.6
		else:
			remaining -= delta
			if remaining <= 0.0:
				_release()
		queue_redraw()
		return
	rest -= delta
	if rest <= 0.0:
		rest = 0.2
		_find_attacker()


func _find_attacker() -> void:
	var choice
	var nearest := INF
	for enemy in get_tree().get_nodes_in_group("special_attackers"):
		if enemy.get_parent() != enemies or enemy.dead or enemy.is_queued_for_deletion():
			continue
		if enemy.special_cooldown > 0.0 or enemy.dash_left > 0.0 or enemy.recovery > 0.0:
			continue
		var distance: float = enemy.global_position.distance_to(player.global_position)
		if distance > (260.0 if enemy.is_boss else 210.0) or (not enemy.is_boss and distance < 95.0):
			continue
		var priority: float = distance - (300.0 if enemy.is_boss else 0.0)
		if priority < nearest:
			choice = enemy
			nearest = priority
	if choice != null:
		_begin(choice)


func _begin(enemy) -> void:
	caster = enemy
	caster.casting = true
	origin = caster.global_position
	aim = player.global_position
	var direction := origin.direction_to(aim)
	if direction.is_zero_approx():
		direction = Vector2.DOWN
	caster.sprite.flip_h = direction.x < 0.0
	marks.clear()
	var alternate: bool = caster.special_count % 2 == 1
	match caster.form:
		Bestiary.THORN_LORD, Bestiary.BELL_KEEPER:
			attack = Attack.SUMMON if alternate else Attack.THORNS
			windup = 1.05
			if attack == Attack.SUMMON:
				for side in [-1, 1]:
					marks.append(origin + direction.orthogonal() * side * 102.0 - direction * 42.0)
		Bestiary.ECLIPSE_LORD, Bestiary.FALLEN_ANGEL:
			attack = Attack.CHARGE if alternate else Attack.VOLLEY
			windup = 0.78 if caster.enraged else 1.0
			if attack == Attack.VOLLEY:
				var count := 12 if caster.enraged else 8
				if caster.form == Bestiary.FALLEN_ANGEL:
					count += 2
					direction = direction.rotated(PI / count)
				for i in range(count):
					marks.append(direction.rotated(i * TAU / count))
			else:
				aim = origin + direction * clampf(origin.distance_to(aim) + 72.0, 170.0, 315.0)
		_:
			attack = Attack.POUNCE
			aim = origin + direction * minf(origin.distance_to(aim) + 40.0, 245.0)
			windup = 0.75
	remaining = windup
	queue_redraw()


func _release() -> void:
	caster.casting = false
	caster.special_count += 1
	caster.special_cooldown = 3.6 if caster.enraged else 5.5
	rest = 1.8 if caster.is_boss else 2.5
	match attack:
		Attack.POUNCE, Attack.CHARGE:
			caster.start_dash(aim - origin, 0.36 if attack == Attack.POUNCE else 0.49)
		Attack.THORNS:
			eruption = 0.46
			if aim.distance_to(player.global_position) <= THORN_RADIUS:
				player.take_damage(8 + caster.enemy_level)
		Attack.SUMMON:
			summon_requested.emit(marks)
		Attack.VOLLEY:
			orb_origin = origin
			orb_directions = marks.duplicate()
			orb_damage = 13 if caster.enraged else 10
			orb_time = ORB_LIFETIME
			rest = orb_time
	attack = Attack.NONE
	caster = null
	queue_redraw()


func _move_orbs(delta: float) -> void:
	orb_time = maxf(0.0, orb_time - delta)
	var radius := _orb_radius()
	for i in range(orb_directions.size() - 1, -1, -1):
		var point := orb_origin + orb_directions[i] * radius
		if point.distance_squared_to(player.global_position) <= ORB_HIT_RADIUS * ORB_HIT_RADIUS:
			orb_directions.remove_at(i)
			player.take_damage(orb_damage)
	if orb_time == 0.0:
		orb_directions.clear()


func _orb_radius() -> float:
	return 42.0 + (ORB_LIFETIME - orb_time) * ORB_SPEED


func _draw() -> void:
	if eruption > 0.0:
		_draw_thorns()
	if orb_time > 0.0:
		for direction in orb_directions:
			var point := orb_origin + direction * _orb_radius()
			draw_line(point - direction * 22, point, Color(MAGIC, 0.45), 6.0)
			draw_circle(point, 15, Color(MAGIC, 0.22))
			draw_circle(point, 9, Color("751741"))
			draw_circle(point, 7, MAGIC)
			draw_circle(point, 4, Color("fff0be"))
	if attack == Attack.NONE or not is_instance_valid(caster):
		return
	var progress := clampf(1.0 - remaining / windup, 0.0, 1.0)
	match attack:
		Attack.POUNCE, Attack.CHARGE:
			_draw_lane(progress)
		Attack.THORNS:
			_draw_rune(aim, THORN_RADIUS, FIRE, progress)
		Attack.SUMMON:
			for point in marks:
				_draw_rune(point, 32, LEAF, progress)
		Attack.VOLLEY:
			for direction in marks:
				draw_line(origin + direction * 46, origin + direction * 255, Color(MAGIC, 0.48), 2)
				draw_circle(origin + direction * 52, 3 + 6 * progress, MAGIC)
			_draw_rune(origin, 51, MAGIC, progress)


func _draw_lane(progress: float) -> void:
	var direction := origin.direction_to(aim)
	var across := direction.orthogonal()
	var radius: float = caster._contact_range()
	draw_line(origin, aim, Color(FIRE, 0.13 + progress * 0.12), radius * 2.0)
	for side in [-1, 1]:
		var offset: Vector2 = across * radius * side
		draw_line(origin + offset, aim + offset, Color(FIRE, 0.8), 2.0)
	draw_arc(aim, radius, direction.angle() - PI / 2, direction.angle() + PI / 2, 20, FIRE, 2)
	for step in [0.32, 0.60, 0.88]:
		var tip := origin.lerp(aim, step)
		for side in [-1, 1]:
			draw_line(tip - direction * 11 + across * side * 10, tip, GOLD if progress >= step else FIRE, 3)


func _draw_rune(point: Vector2, radius: float, color: Color, progress: float) -> void:
	draw_circle(point, radius, Color(color, 0.14 + progress * 0.13))
	draw_arc(point, radius, 0, TAU, 48, color, 2.5)
	draw_arc(point, radius * (1.0 - progress), 0, TAU, 48, GOLD, 1.6)
	for i in range(8):
		var direction := Vector2.RIGHT.rotated(i * TAU / 8.0)
		draw_line(point + direction * (radius - 6), point + direction * (radius + 3), GOLD, 2.5)


func _draw_thorns() -> void:
	var growth := sin(PI * pow(1.0 - eruption / 0.46, 0.65))
	if growth < 0.04:
		return
	draw_circle(aim, THORN_RADIUS, Color(FIRE, growth * 0.21))
	for i in range(9):
		var direction := Vector2.RIGHT.rotated(i * 2.4)
		var base := aim + direction * (17.0 * sqrt(i))
		var tip := base + Vector2(17 * direction.x, -56 + direction.y * 18) * growth
		# Keep the bend between the tip and root throughout the emergence.
		var elbow := base.lerp(tip, 0.48) - Vector2(direction.x * 9 * growth, 0)
		draw_colored_polygon(PackedVector2Array([
			base + Vector2(-9, 4), elbow + Vector2(-6, 0), tip,
			elbow + Vector2(5, 0), base + Vector2(9, 4),
		]), Color("511d36"))
		draw_line(elbow + Vector2(4, 0), tip, GOLD, 3.0)
		draw_line(base + Vector2(6, 1), elbow + Vector2(4, 0), FIRE, 4.0)
