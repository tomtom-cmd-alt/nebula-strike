class_name PlayerShip
extends Area2D
# Player: keyboard + pointer-drag movement, auto-fire, spread power-up, HP/invulnerability.

signal died
signal hp_changed(hp: int)
signal spread_changed(t_left: float, t_max: float)

const SPEED := 430.0
const FIRE_DELAY := 0.18
const SPREAD_MAX := 15.0
const BOUNDS := Rect2(40, 90, 1200, 590)

var game: Node
var hp := 3
var invuln := 0.0
var fire_t := 0.6
var spread_t := 0.0
var sprite: Sprite2D

static func create(g: Node) -> PlayerShip:
	var p := PlayerShip.new()
	p.game = g
	return p

func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/sprites/player_ship.png")
	add_child(sprite)
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 24.0
	col.shape = shape
	add_child(col)
	collision_layer = 1
	collision_mask = 2 | 8 | 16
	area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	if hp <= 0:
		return
	var mv := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A):
		mv.x -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D):
		mv.x += 1.0
	if Input.is_key_pressed(KEY_UP) or Input.is_physical_key_pressed(KEY_W):
		mv.y -= 1.0
	if Input.is_key_pressed(KEY_DOWN) or Input.is_physical_key_pressed(KEY_S):
		mv.y += 1.0
	if mv != Vector2.ZERO:
		position += mv.normalized() * SPEED * delta
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var target := get_global_mouse_position()
		position = position.move_toward(target, SPEED * 1.25 * delta)
	position.x = clampf(position.x, BOUNDS.position.x, BOUNDS.end.x)
	position.y = clampf(position.y, BOUNDS.position.y, BOUNDS.end.y)
	sprite.rotation = lerp_angle(sprite.rotation, mv.x * 0.12, 10.0 * delta)

	fire_t -= delta
	if fire_t <= 0.0:
		fire_t = FIRE_DELAY
		var muzzle: Vector2 = global_position + Vector2(0, -52)
		if spread_t > 0.0:
			game.spawn_player_bullet(muzzle, -14.0)
			game.spawn_player_bullet(muzzle, 0.0)
			game.spawn_player_bullet(muzzle, 14.0)
		else:
			game.spawn_player_bullet(muzzle, 0.0)

	if invuln > 0.0:
		invuln -= delta
		sprite.modulate.a = 0.35 + 0.65 * absf(sin(invuln * 20.0))
		if invuln <= 0.0:
			sprite.modulate.a = 1.0

	if spread_t > 0.0:
		spread_t -= delta
		if spread_t <= 0.0:
			spread_t = 0.0
	spread_changed.emit(spread_t, SPREAD_MAX)

func activate_spread(t: float) -> void:
	spread_t = t

func has_spread() -> bool:
	return spread_t > 0.0

func take_damage(dmg: int) -> void:
	if hp <= 0 or invuln > 0.0:
		return
	hp -= dmg
	hp_changed.emit(hp)
	if hp <= 0:
		ExplosionFX.spawn(game.fx_layer, global_position, 1.6)
		died.emit()
		queue_free()
	else:
		invuln = 1.6

func _on_area_entered(a: Area2D) -> void:
	if hp <= 0 or invuln > 0.0:
		return
	if a is Asteroid:
		a.take_hit(999)
		take_damage(1)
	elif a is Fighter:
		a.take_hit(999)
		take_damage(2)
	elif a is Bullet and not a.from_player:
		a.queue_free()
		take_damage(1)
	elif a is Pickup:
		a.collect()
