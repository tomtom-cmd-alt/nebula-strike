class_name Fighter
extends Area2D
# Enemy fighter: descends, sways side to side, fires aimed plasma orbs, then leaves.

signal died(pos: Vector2)

enum Phase { ENTER, HOLD, LEAVE }

var game: Node
var hp := 3
var t := 0.0
var base_x := 0.0
var target_y := 180.0
var fire_t := 1.2
var life := 13.0
var phase: int = Phase.ENTER
var sprite: Sprite2D

static func create(g: Node) -> Fighter:
	var f := Fighter.new()
	f.game = g
	return f

func _ready() -> void:
	base_x = position.x
	target_y = randf_range(150.0, 250.0)
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/enemy_fighter.png")
	add_child(sprite)
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 30.0
	col.shape = shape
	add_child(col)
	collision_layer = 2
	collision_mask = 0
	fire_t = randf_range(0.9, 1.6)

func _process(delta: float) -> void:
	t += delta
	match phase:
		Phase.ENTER:
			position.y = move_toward(position.y, target_y, 150.0 * delta)
			if position.y >= target_y:
				phase = Phase.HOLD
		Phase.HOLD:
			position.x = clampf(base_x + sin(t * 2.0) * 110.0, 70.0, 1210.0)
			fire_t -= delta
			if fire_t <= 0.0 and game.player_alive():
				fire_t = randf_range(1.5, 2.3)
				var dirv: Vector2 = game.player_pos() - global_position
				game.spawn_enemy_bullet(global_position + dirv.normalized() * 36.0, dirv)
			life -= delta
			if life <= 0.0:
				phase = Phase.LEAVE
		Phase.LEAVE:
			position.y += 320.0 * delta
			if position.y > 820.0:
				queue_free()
	sprite.rotation = cos(t * 2.0) * 0.12

func take_hit(dmg: int) -> void:
	if hp <= 0:
		return
	hp -= dmg
	if hp <= 0:
		died.emit(global_position)
		queue_free()
		return
	sprite.modulate = Color(1.0, 0.4, 0.4)
	var tw := create_tween()
	tw.tween_property(sprite, "modulate", Color(1, 1, 1), 0.15)
