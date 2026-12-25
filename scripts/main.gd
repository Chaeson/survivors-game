extends Node2D

const Bestiary = preload("res://scripts/forest_bestiary.gd")
const Profile = preload("res://scripts/moon_profile.gd")
const Vows = preload("res://scripts/vows.gd")
const FirstNight = preload("res://scripts/first_night.gd")
const Orbit = preload("res://scripts/orbit_blades.gd")
const FootTrail = preload("res://scripts/foot_trail.gd")
const RunUpgrades = preload("res://scripts/run_upgrades.gd")
const Settings = preload("res://scripts/game_settings.gd")
const HURT_BUZZ_MS := 35
const DEATH_BUZZ_MS := 120
const BIG_KILL_XP := 10
const SHAKE_HURT := 0.55
const SHAKE_BIG_KILL := 0.45
const SHAKE_BOSS := 0.7
const SHAKE_MOON := 0.85
const Modes = preload("res://scripts/run_modes.gd")
const Stages = preload("res://scripts/stages.gd")
const Phases = preload("res://scripts/moon_phases.gd")
const Roster = preload("res://scripts/roster.gd")
const Traits = preload("res://scripts/hero_traits.gd")
const FieldDrops = preload("res://scripts/field_drops.gd")
## Every third chest holds three rewards instead of one.
const RICH_CHEST_EVERY := 3
const RICH_CHEST_REWARDS := 3
const FATE_BANNER := 2.0
const MOON_SPEED := 1.1
const MAX_ENEMIES := 140
const MIN_NEW_WAVE_ENEMIES := 3
const MAX_PICKUPS := 180
const GENERATED_SHEET_PATH := "res://assets/sprites/player/lpc/player_sheet.png"

@export var enemy_scene: PackedScene = preload("res://scenes/enemy.tscn")
@export var projectile_scene: PackedScene = preload("res://scenes/projectile.tscn")
@export var xp_gem_scene: PackedScene = preload("res://scenes/xp_gem.tscn")
@export var save_records := true
@onready var player = %Player
@onready var enemies: Node2D = %Enemies
@onready var projectiles: Node2D = %Projectiles
@onready var pickups: Node2D = %Pickups
@onready var hud = %HUD
@onready var joystick = %TouchJoystick
@onready var upgrade_panel = %UpgradePanel
@onready var world: Node2D = $World
@onready var threats = $World/Threats
@onready var spells = $World/Spells
@onready var sound = $Sound
@onready var fx = $World/Fx

var upgrades := RunUpgrades.new()
var surge_count := 0
var elapsed := 0.0
var spawn_timer := 0.0
var shoot_timer := 0.0
var damage := 12
var fire_interval := 0.65
var pierce := 0
var shot_count := 1
var kills := 0
var game_over := false
var character_selected := false
## Length and pacing of this night; fixed when the run starts.
var mode: Dictionary = Modes.MODES[Modes.SHORT]
var next_boss_time := 45.0
## Enemy multipliers for this run, from the stage, the difficulty and the night length.
var rules := {}
var stage: Dictionary = Stages.STAGES[Stages.FOREST]
var best_time := 0.0
var pending_levels: Array[int] = []
var state := "menu"
var banner_time := 0.0
var blood_moon := false
var profile := Profile.new()
var settings := Settings.new()
var drops := FieldDrops.new()
var hero := 0
var chests_opened := 0
## Coaching lines for a first night; null once the player has seen them.
var coach: FirstNight
var boss_kills := 0
## Monster forms that appeared this run, for the codex.
var forms_met := {}
## Fractions of experience left over from the permanent bonus.
var xp_change := 0.0
var pending_chests := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Engine.max_fps = 60
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	spells.upgrades = upgrades
	spells.cast.connect(sound.play)
	drops.name = "Drops"
	world.add_child(drops)
	world.move_child(drops, pickups.get_index() + 1)
	drops.attach(player, enemies, pickups, spells)
	drops.used.connect(_on_drop_used)
	drops.chest_found.connect(_on_chest_found)
	upgrade_panel.upgrades = upgrades
	upgrade_panel.rerolled.connect(sound.play.bind(&"reroll"))
	settings.load_settings(Settings.PATH if save_records else "")
	sound.attach(settings)
	hud.sound = sound
	fx.attach(settings, $World/Player/Camera2D, $CanvasLayer, $CanvasLayer/ForestShade)
	hud.settings = settings
	threats.summon_requested.connect(_summon_spirits)
	player.mobile_input = joystick
	player.hide()
	player.health_changed.connect(hud.update_health)
	player.xp_changed.connect(hud.update_xp)
	player.leveled_up.connect(_on_player_leveled_up)
	player.died.connect(_on_player_died)
	player.hurt.connect(_on_player_hurt)
	player.blocked.connect(sound.play.bind(&"ward"))
	upgrade_panel.upgrade_selected.connect(_on_upgrade_selected)
	hud.character_selected.connect(_select_character)
	hud.pause_requested.connect(pause_game)
	hud.resume_requested.connect(resume_game)
	hud.restart_requested.connect(restart_game)
	profile.load_profile(Profile.PATH if save_records else "")
	hud.profile = profile
	best_time = profile.record()
	get_tree().paused = true
	hud.show_start(best_time)
	sound.music(&"lobby")
	hud.update_health(player.health, player.max_health)
	hud.update_xp(player.xp, player.xp_required, player.level)

func _process(delta: float) -> void:
	if state != "playing" or get_tree().paused:
		return
	elapsed = minf(elapsed + delta, mode.duration)
	if elapsed >= mode.duration:
		_finish_run(true)
		return
	spawn_timer -= delta
	shoot_timer -= delta
	banner_time -= delta
	if banner_time <= 0.0:
		hud.banner_label.text = ""
	if elapsed >= _blood_moon_start():
		_update_blood_moon()
	if elapsed >= next_boss_time and enemies.get_child_count() < MAX_ENEMIES:
		var boss_level := _enemy_level() + 1
		_spawn_enemy(boss_level, true)
		next_boss_time += mode.boss_interval
		hud.banner_label.text = "%s 출현" % Bestiary.boss_name(boss_level, profile.stage)
		sound.play(&"boss")
		fx.shake(SHAKE_BOSS)
		banner_time = 4.0
	if spawn_timer <= 0.0:
		_spawn_wave()
		spawn_timer = maxf(0.38, 1.10 - float(_swarm_level() - 1) * 0.075)
	if shoot_timer <= 0.0:
		_fire_at_nearest_enemy()
		shoot_timer = fire_interval
	spells.tick(delta)
	# Add projectile physics bodies outside gem collision callbacks.
	if spells.take_burst():
		_fire_burst()
	hud.update_run(elapsed, kills, _enemy_level())
	if coach != null and coach.tick(delta, player.global_position, kills, player.level):
		profile.tutored = true
		coach = null
	hud.update_hint(Modes.pace(mode, elapsed), threats.warning(), "" if coach == null else coach.line())

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if state == "playing":
			pause_game()
		elif state == "paused":
			resume_game()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if is_instance_valid(joystick):
			joystick.reset()
		if state == "playing":
			pause_game()

func _select_character(selected_weapon_type: int) -> void:
	coach = null if profile.tutored else FirstNight.new()
	if state != "menu" or selected_weapon_type < 0 or selected_weapon_type >= Roster.SURVIVORS.size():
		return
	var survivor: Dictionary = Roster.of(selected_weapon_type)
	if not survivor.key.is_empty() and not profile.owned[survivor.key]:
		return
	character_selected = true
	hero = selected_weapon_type
	_apply_trait()
	var costume: int = profile.equipped_skin()
	player.configure_loadout(survivor.weapon, GENERATED_SHEET_PATH, costume, survivor.sheet)
	player.visual.modulate = survivor.tint
	if costume > 0:
		var trail := FootTrail.new()
		trail.skin = costume
		player.add_child(trail)
	damage = survivor.damage
	fire_interval = survivor.interval
	shot_count = survivor.shots
	player.max_health += survivor.health
	player.health = player.max_health
	damage += profile.ranks.power
	fire_interval *= 1.0 - Profile.HASTE * profile.ranks.haste
	drops.luck *= 1.0 + Profile.LUCK * profile.ranks.luck
	player.max_health += 8 * profile.ranks.heart
	player.health = player.max_health
	player.move_speed += 6 * profile.ranks.stride
	player.magnet_radius += 12 * profile.ranks.pull
	if profile.orbit:
		player.add_child(Orbit.new())
	stage = Stages.of(profile.stage)
	$World/ForestFloor.enter(stage)
	mode = profile.mode()
	var phase: Dictionary = Phases.of(profile.tier)
	rules = {"health": stage.health * phase.health, "speed": stage.speed * phase.speed,
		"damage": phase.damage, "toughness": mode.toughness}
	player.xp_growth = mode.xp_growth
	next_boss_time = mode.boss_first
	player.show()
	hud.update_health(player.health, player.max_health)
	state = "playing"
	joystick.enabled = true
	get_tree().paused = false
	sound.music(stage.music)

func _update_blood_moon() -> void:
	if not blood_moon:
		blood_moon = true
		hud.show_blood_moon()
		sound.play(&"blood_moon")
		fx.shake(SHAKE_MOON)
		sound.music(&"finale")
		banner_time = 4.0
		for enemy in enemies.get_children():
			enemy.moon_speed = MOON_SPEED
	var light := smoothstep(_blood_moon_start(), _blood_moon_start() + 3.0, elapsed)
	$World/ForestFloor.modulate = Color.WHITE.lerp(Color(1.32, 0.62, 0.66), light)
	$World/Player/Fireflies.modulate = Color.WHITE.lerp(Color(1.6, 0.42, 0.22), light)
	$CanvasLayer/ForestShade.material.set_shader_parameter("moonlight", light)

func _wave_limit() -> int:
	# Even a completely surrounded player should see each new wave and every boss.
	var remaining_bosses := maxi(0, ceili((mode.duration - next_boss_time) / mode.boss_interval))
	var remaining_waves := maxi(0, Bestiary.WAVE_NAMES.size() - _enemy_level())
	return MAX_ENEMIES - remaining_bosses - remaining_waves * MIN_NEW_WAVE_ENEMIES

func _spawn_wave() -> void:
	var level := _enemy_level()
	var limit := _wave_limit()
	var count := 2 + int((_swarm_level() - 1) * 0.5)
	var shortage := enemies.get_child_count() + count - limit
	if shortage > 0:
		_retire_offscreen_enemies(level, shortage)
	count = mini(count, limit - enemies.get_child_count())
	var start_angle := randf() * TAU
	for i in range(count):
		var angle := start_angle + i * TAU / count if blood_moon else randf() * TAU
		_spawn_enemy(level, false, angle)

func _summon_spirits(points: PackedVector2Array) -> void:
	var shortage := enemies.get_child_count() + points.size() - _wave_limit()
	if shortage > 0:
		_retire_offscreen_enemies(_enemy_level(), shortage)
	for point in points:
		if enemies.get_child_count() >= _wave_limit():
			break
		if point.distance_to(player.global_position) > 85.0:
			_add_enemy(1, false, false, point)

func _retire_offscreen_enemies(level: int, count: int) -> void:
	var camera: Camera2D = $World/Player/Camera2D
	var size := get_viewport_rect().size / camera.zoom
	var visible_area := Rect2(camera.get_screen_center_position() - size * 0.5, size).grow(80.0)
	for enemy in enemies.get_children():
		if enemy.is_boss or enemy.enemy_level >= level or visible_area.has_point(enemy.global_position):
			continue
		enemies.remove_child(enemy)
		enemy.queue_free()
		count -= 1
		if count <= 0:
			break

func _spawn_enemy(level: int, boss: bool, angle := -1.0) -> void:
	if enemies.get_child_count() >= MAX_ENEMIES:
		return
	if angle < 0.0:
		angle = randf() * TAU
	# Spawn outside the viewport, including tall phone aspect ratios.
	var view_size: Vector2 = get_viewport_rect().size / $World/Player/Camera2D.zoom
	var direction := Vector2.RIGHT.rotated(angle)
	var edge := minf(view_size.x / maxf(absf(direction.x), 0.01), view_size.y / maxf(absf(direction.y), 0.01)) * 0.5
	var point: Vector2 = player.position + direction * (edge + randf_range(85, 140))
	var elite := not boss and randf() < Bestiary.elite_chance(Modes.pace(mode, elapsed)) * float(stage.elite)
	_add_enemy(level, boss, elite, point)

func _add_enemy(level: int, boss: bool, elite: bool, point: Vector2) -> void:
	var enemy = enemy_scene.instantiate()
	enemy.position = point
	enemy.died.connect(_on_enemy_died.bind(boss, elite and not boss), CONNECT_DEFERRED)
	enemy.struck.connect(_on_enemy_struck.bind(enemy))
	enemies.add_child(enemy)
	enemy.setup(player, level, boss, elite, profile.stage, rules)
	forms_met[enemy.form] = true
	if blood_moon:
		enemy.moon_speed = MOON_SPEED

func _fire_at_nearest_enemy() -> void:
	var nearest: Node2D
	var nearest_distance := INF
	for enemy in enemies.get_children():
		if enemy.is_queued_for_deletion() or enemy.dead:
			continue
		var distance: float = player.global_position.distance_squared_to(enemy.global_position)
		if distance < nearest_distance:
			nearest = enemy
			nearest_distance = distance
	if nearest == null:
		return
	var direction: Vector2 = player.global_position.direction_to(nearest.global_position)
	if direction.is_zero_approx():
		direction = Vector2.RIGHT
	player.play_attack(direction)
	var style: StringName = player.weapon_projectile_style()
	sound.play(style)
	if upgrades.rank("surge"):
		surge_count = (surge_count + 1) % 4
	var charged := upgrades.rank("surge") > 0 and surge_count == 0
	var power := damage * (2 if charged else 1)
	if hero == Traits.PILGRIM:
		power = roundi(power * Traits.zeal(player.health, player.max_health))
	for index in range(shot_count):
		var aim := direction.rotated((index - (shot_count - 1) * 0.5) * 0.22)
		_basic_shot(aim, style, power, charged)
	if upgrades.rank("echo"):
		_basic_shot(-direction, style, roundi(power * 0.75), charged)

func _basic_shot(aim: Vector2, style: StringName, power: int, charged: bool) -> void:
	if hero == Traits.HUNTER and randf() < Traits.CRIT_CHANCE:
		power *= Traits.CRIT_SCALE
	var projectile = _shoot(aim, style, power, pierce, Roster.of(hero).fx)
	projectile.hunter = upgrades.rank("hunter") > 0
	if charged:
		projectile.modulate = Color(2.8, 1.7, 0.7)

func _shoot(aim: Vector2, style: StringName, power: int, through: int, picture: StringName = &""):
	var projectile = projectile_scene.instantiate()
	projectiles.add_child(projectile)
	var reach := 42.0 if style == &"sword" else 22.0
	projectile.setup(player.global_position + aim * reach, aim, power, through, style, profile.equipped_skin(), picture)
	projectile.returning_to = player
	return projectile

func _fire_burst() -> void:
	sound.play(&"burst")
	var count: int = upgrades.weapon_stat("burst", "count")
	for i in count:
		var star = _shoot(Vector2.RIGHT.rotated(i * TAU / count), &"magic",
			upgrades.weapon_stat("burst", "damage"), upgrades.weapon_stat("burst", "pierce"))
		star.modulate = Color("98faff")

func _on_enemy_struck(_amount: int, enemy: Node2D) -> void:
	if not enemy.dead:
		sound.play(&"hit")

func _on_enemy_died(enemy_position: Vector2, xp_value: int, boss := false, elite := false) -> void:
	if game_over:
		return
	drops.roll(enemy_position, boss, elite)
	kills += 1
	boss_kills += int(boss)
	spells.on_kill()
	var big := xp_value >= BIG_KILL_XP
	sound.play(&"slay" if big else &"kill")
	fx.burst(enemy_position, big)
	if big:
		fx.shake(SHAKE_BIG_KILL)
	# Merge at the cap so dropped experience is retained.
	if pickups.get_child_count() >= MAX_PICKUPS:
		for pickup in pickups.get_children():
			if not pickup.is_queued_for_deletion():
				pickup.value += xp_value
				return
	var gem = xp_gem_scene.instantiate()
	gem.position = enemy_position
	gem.setup(xp_value, player)
	gem.collected.connect(_on_xp_collected)
	pickups.add_child(gem)

func _on_xp_collected(value: int) -> void:
	if not game_over:
		sound.gem()
		var earned: float = spells.collect_xp(value) * (1.0 + Profile.WISDOM * profile.ranks.wisdom) + xp_change
		xp_change = earned - floorf(earned)
		player.add_xp(int(earned))

func _on_player_hurt() -> void:
	sound.play(&"hurt")
	settings.buzz(HURT_BUZZ_MS)
	fx.flash()
	fx.shake(SHAKE_HURT)

func _on_player_leveled_up(level: int) -> void:
	sound.play(&"level_up")
	match profile.vow:
		Vows.BARE:
			return
		Vows.FATE:
			_take_random_upgrade()
			return
	pending_levels.append(level)
	if state == "playing":
		_show_next_upgrade()


## The night of fate: a level-up hands over one of the cards it would have offered.
func _take_random_upgrade() -> void:
	upgrades.draw()
	if upgrades.choices.is_empty():
		return
	var id: String = upgrades.choices.pick_random()
	if not upgrades.acquire(id):
		return
	hud.banner_label.text = "%s 획득" % RunUpgrades.CARDS[id].title
	banner_time = FATE_BANNER
	_apply_upgrade(id)

func _show_next_upgrade() -> void:
	state = "upgrade"
	joystick.reset()
	joystick.enabled = false
	get_tree().paused = true
	upgrade_panel.show_choices(pending_levels.pop_front())

func _on_upgrade_selected(upgrade_id: String) -> void:
	if state != "upgrade" or not upgrades.acquire(upgrade_id):
		return
	_apply_upgrade(upgrade_id)
	_after_choice()


## Effects of a card the run has just acquired, from a level-up or a chest.
func _apply_upgrade(upgrade_id: String) -> void:
	var evolving: bool = RunUpgrades.CARDS[upgrade_id].kind == RunUpgrades.EVOLVE
	sound.play(&"evolve" if evolving else &"card")
	if evolving:
		fx.shake(SHAKE_BIG_KILL)
		hud.banner_label.text = "%s 진화" % RunUpgrades.CARDS[upgrade_id].title
		banner_time = 3.0
	match upgrade_id:
		"damage": damage += 6
		"fire_rate": fire_interval = maxf(0.18, fire_interval * 0.84)
		"pierce": pierce += 1
		_: player.apply_upgrade(upgrade_id)


## Queued level-ups first, then queued chests, then back to the fight.
func _after_choice() -> void:
	if not pending_levels.is_empty():
		_show_next_upgrade()
	elif pending_chests > 0:
		_open_chest()
	else:
		state = "playing"
		joystick.enabled = true
		get_tree().paused = false


func _apply_trait() -> void:
	match hero:
		Traits.GUARDIAN: player.damage_scale = Traits.GUARD_SCALE
		Traits.MAGE: spells.haste = Traits.HASTE
		Traits.STALKER: drops.luck = Traits.LUCK
		Traits.DANCER: player.move_speed *= Traits.SWIFT


func _on_drop_used(kind: StringName) -> void:
	sound.play(kind)
	if kind == &"bomb":
		fx.shake(SHAKE_BOSS)


func _on_chest_found() -> void:
	if game_over:
		return
	pending_chests += 1
	if state == "playing":
		_open_chest()


func _open_chest() -> void:
	pending_chests -= 1
	chests_opened += 1
	state = "chest"
	joystick.reset()
	joystick.enabled = false
	get_tree().paused = true
	var count := RICH_CHEST_REWARDS if chests_opened % RICH_CHEST_EVERY == 0 else 1
	count = maxi(count, int(Vows.of(profile.vow).chest_cards))
	var rewards := upgrades.open_chest(count)
	for id in rewards:
		_apply_upgrade(id)
	if rewards.is_empty():
		player.heal(player.max_health)
	hud.show_chest(rewards, _close_chest)


func _close_chest() -> void:
	if state != "chest":
		return
	hud.close_overlay()
	_after_choice()

func pause_game() -> void:
	if state != "playing":
		return
	state = "paused"
	get_tree().paused = true
	joystick.reset()
	joystick.enabled = false
	sound.play(&"pause")
	hud.show_pause(upgrades.summary())

func resume_game() -> void:
	if state != "paused":
		return
	hud.close_overlay()
	sound.play(&"resume")
	state = "playing"
	joystick.enabled = true
	get_tree().paused = false

func restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_player_died() -> void:
	if not game_over:
		game_over = true
		state = "dying"
		joystick.reset()
		joystick.enabled = false
		get_tree().paused = true
		player.visual.process_mode = Node.PROCESS_MODE_ALWAYS
		sound.music(&"")
		sound.play(&"defeat")
		settings.buzz(DEATH_BUZZ_MS)
		fx.flash()
		fx.stop()
		player.play_death()
		await player.death_animation_finished
		_finish_run(false)

func _finish_run(won: bool) -> void:
	if state == "result":
		return
	game_over = true
	state = "result"
	joystick.reset()
	joystick.enabled = false
	get_tree().paused = true
	best_time = maxf(profile.record(), elapsed)
	var prizes: PackedStringArray = profile.prizes(won)
	var gain := profile.settle(elapsed, kills, won, {"hero": hero, "level": player.level, "bosses": boss_kills,
		"chests": chests_opened, "forms": forms_met.keys()})
	sound.music(&"")
	sound.play(&"victory" if won else &"coins")
	hud.show_result(won, elapsed, kills, player.level, best_time, gain, prizes)

func _blood_moon_start() -> float:
	return mode.duration - mode.blood_moon


## How dense the waves are. Separate from the enemy level so a long night fills up
## as fast as a short one while its monsters change more slowly.
func _swarm_level() -> int:
	return mini(Modes.MAX_SWARM_LEVEL, 1 + int(elapsed / mode.swarm_step))


func _enemy_level() -> int:
	return 1 + int(elapsed / mode.wave_step)
