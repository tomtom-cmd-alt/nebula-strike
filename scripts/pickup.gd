class_name Pickup
extends Area2D
# Spread-shot power-up capsule drifting down the screen.

var game: Node
var t := 0.0
var vel := Vector2(0, 120)

static func create(g: Node) -> Pickup:
	var p := Pickup.new()
	p.game = g
	return p

func _ready() -> void:
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/powerup_spread.png")
	add_child(spr)
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 26.0
	col.shape = shape
	add_child(col)
	collision_layer = 16
	collision_mask = 0

func _process(delta: float) -> void:
	t += delta
	position += vel * delta
	position.x += sin(t * 3.0) * 22.0 * delta
	spr_rot()
	if position.y > 790.0:
		queue_free()

func spr_rot() -> void:
	rotation = sin(t * 2.0) * 0.2

func collect() -> void:
	game.on_pickup_collected()
	queue_free()
