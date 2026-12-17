class_name Asteroid
extends Area2D
# Destructible rock: splits into smaller tiers when destroyed.

signal died(tier: int, pos: Vector2, vel: Vector2)

const TEX_PATHS := {
	3: "res://assets/sprites/asteroid_big.png",
	2: "res://assets/sprites/asteroid_med.png",
	1: "res://assets/sprites/asteroid_small.png",
}
const TIER_HP := {3: 3, 2: 2, 1: 1}
const TIER_RADIUS := {3: 54.0, 2: 38.0, 1: 26.0}

var tier := 2
var vel := Vector2(0, 120)
var spin := 1.0
var hp := 2
var sprite: Sprite2D
var game: Node

static func make(g: Node, t: int, pos: Vector2, velocity: Vector2) -> Asteroid:
	var a := Asteroid.new()
	a.game = g
	a.tier = t
	a.position = pos
	a.vel = velocity
	return a

func _ready() -> void:
	hp = TIER_HP[tier]
	sprite = Sprite2D.new()
	sprite.texture = load(TEX_PATHS[tier])
	add_child(sprite)
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = TIER_RADIUS[tier]
	col.shape = shape
	add_child(col)
	collision_layer = 2
	collision_mask = 0
	spin = randf_range(-1.6, 1.6)
	rotation = randf_range(0.0, TAU)

func _process(delta: float) -> void:
	position += vel * delta
	rotation += spin * delta
	if position.y > 800 or position.y < -140 or position.x < -120 or position.x > 1400:
		queue_free()

func take_hit(dmg: int) -> void:
	if hp <= 0:
		return
	hp -= dmg
	if hp <= 0:
		died.emit(tier, global_position, vel)
		queue_free()
		return
	sprite.modulate = Color(1.0, 0.35, 0.35)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color(1, 1, 1), 0.15)
