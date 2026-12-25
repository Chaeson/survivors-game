extends Node2D
## Falling star weapon: a marked circle, then one heavy blow to everything inside it.
const Art = preload("res://scripts/fx_art.gd")
signal landed

const DELAY := 0.55
const GLOW := 0.3
const MARK := Color("ffd98a")
const STAR_SIZE := 120.0
const STAR_HEAD := Vector2(42, -30)

var enemies: Node2D
var radius := 72.0
var damage := 40
var age := 0.0
var struck := false


func setup(targets: Node2D, at: Vector2, reach: float, power: int) -> void:
	enemies = targets
	global_position = at
	radius = reach
	damage = power


func _process(delta: float) -> void:
	age += delta
	if not struck and age >= DELAY:
		struck = true
		_strike()
	if age >= DELAY + GLOW:
		queue_free()
	queue_redraw()


func _strike() -> void:
	for enemy in enemies.get_children():
		if enemy.dead or enemy.is_queued_for_deletion():
			continue
		if global_position.distance_squared_to(enemy.global_position) <= radius * radius:
			enemy.take_damage(damage)
	landed.emit()


func _draw() -> void:
	if not struck:
		var closing := age / DELAY
		Art.stamp(self, Art.RUNE, Vector2.ZERO, radius * 2.0, Color(MARK, 0.35 + 0.5 * closing))
		Art.stamp(self, Art.RING, Vector2.ZERO, radius * 2.0 * closing, Color(MARK, 0.5))
		# The star itself, dropping in from the upper right. Its head sits at the
		# lower left of the picture, so the picture is drawn up and to the right of it.
		var star := Vector2(170, -430) * (1.0 - closing)
		Art.stamp(self, Art.METEOR, star + STAR_HEAD, STAR_SIZE)
		return
	var fade := 1.0 - (age - DELAY) / GLOW
	Art.stamp(self, Art.BLAST, Vector2.ZERO, radius * (2.9 - 0.5 * fade), Color(1, 1, 1, fade))
