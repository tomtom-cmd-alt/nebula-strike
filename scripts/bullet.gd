class_name Bullet
extends Area2D
# Shared projectile: player bolts (angled up) and enemy plasma orbs.

var from_player := true
var dir := Vector2.UP
var speed := 640.0
var damage := 1
var life := 3.0

static func make(fp: bool, pos: Vector2, angle_deg := 0.0, dir_override := Vector2.UP) -> Bullet:
	var b := Bullet.new()
	b.from_player = fp
	b.position = pos
	if fp:
		b.dir = Vector2.UP.rotated(deg_to_rad(angle_deg))
		b.rotation = deg_to_rad(angle_deg)
		b.speed = 640.0
	else:
		b.dir = dir_override.normalized()
		b.speed = 330.0
	return b

func _ready() -> void:
	var spr := Sprite2D.new()
	if from_player:
		spr.texture = load("res://assets/sprites/bullet_player.png")
	else:
		spr.texture = load("res://assets/sprites/bullet_enemy.png")
		spr.scale = Vector2(0.85, 0.85)
	add_child(spr)
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 10.0
	col.shape = shape
	add_child(col)
	collision_layer = 4 if from_player else 8
	collision_mask = 2 if from_player else 1
	area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	position += dir * speed * delta
	life -= delta
	if life <= 0.0 or position.y < -50 or position.y > 790 or position.x < -50 or position.x > 1330:
		queue_free()

func _on_area_entered(a: Area2D) -> void:
	if from_player and (a is Asteroid or a is Fighter):
		a.take_hit(damage)
		queue_free()
	elif not from_player and a is PlayerShip:
		a.take_damage(damage)
		queue_free()
