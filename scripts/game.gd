class_name Game
extends Node2D
# Gameplay controller: spawns enemies, tracks score/difficulty, handles FX and shake.

signal game_over(score: int)

const TIER_SCORE := {3: 20, 2: 15, 1: 10}
const TIER_FX_SCALE := {3: 1.0, 2: 0.75, 1: 0.55}

var player: PlayerShip
var score := 0
var elapsed := 0.0
var running := false
var ast_t := 1.0
var fig_t := 20.0
var pu_t := 16.0
var enemy_layer: Node2D
var bullet_layer: Node2D
var pickup_layer: Node2D
var fx_layer: Node2D
var hud: HUD
var shake_t := 0.0

func setup(h: HUD) -> void:
	hud = h

func _ready() -> void:
	enemy_layer = Node2D.new()
	bullet_layer = Node2D.new()
	pickup_layer = Node2D.new()
	fx_layer = Node2D.new()
	add_child(enemy_layer)
	add_child(bullet_layer)
	add_child(pickup_layer)
	add_child(fx_layer)
	player = PlayerShip.create(self)
	player.position = Vector2(640, 560)
	player.died.connect(_on_player_died)
	player.hp_changed.connect(_on_player_hp_changed)
	player.spread_changed.connect(func(t_left: float, t_max: float) -> void:
		hud.set_spread(t_left, t_max))
	add_child(player)
	running = true
	hud.set_hp(3)

func _process(delta: float) -> void:
	if not running:
		return
	elapsed += delta
	if shake_t > 0.0:
		shake_t -= delta
		if shake_t > 0.0:
			position = Vector2(randf_range(-10, 10), randf_range(-10, 10)) * (shake_t / 0.7)
		else:
			position = Vector2.ZERO
	var diff := 1.0 + elapsed / 40.0
	ast_t -= delta
	fig_t -= delta
	pu_t -= delta
	if ast_t <= 0.0:
		ast_t = clampf(2.1 / diff, 0.7, 2.1)
		var roll := randf()
		var tier := 3
		if roll < 0.2:
			tier = 1
		elif roll < 0.55:
			tier = 2
		spawn_asteroid(tier)
	if fig_t <= 0.0 and elapsed > 18.0:
		fig_t = clampf(6.0 / diff, 2.4, 6.0)
		spawn_fighter()
	if pu_t <= 0.0:
		pu_t = 24.0
		if is_instance_valid(player) and not player.has_spread():
			drop_pickup(Vector2(randf_range(150, 1130), -60))

# ---------- spawning ----------

func spawn_asteroid(tier: int, pos := Vector2(-1, -1), vel := Vector2.ZERO) -> void:
	if tier == 3 and enemy_layer.get_child_count() > 15:
		return
	var p := pos if pos.x >= 0 else Vector2(randf_range(60, 1220), -90)
	var v := vel if vel != Vector2.ZERO else Vector2(randf_range(-60, 60), randf_range(70, 150))
	var a := Asteroid.make(self, tier, p, v)
	a.died.connect(_on_asteroid_died)
	enemy_layer.add_child(a)

func spawn_fighter() -> void:
	var f := Fighter.create(self)
	f.position = Vector2(randf_range(180, 1100), -80)
	f.died.connect(_on_fighter_died)
	enemy_layer.add_child(f)

func drop_pickup(pos: Vector2) -> void:
	var pu := Pickup.create(self)
	pu.position = pos
	pickup_layer.add_child(pu)

func spawn_player_bullet(pos: Vector2, angle_deg: float) -> void:
	var b := Bullet.make(true, pos, angle_deg)
	bullet_layer.add_child(b)

func spawn_enemy_bullet(pos: Vector2, dir: Vector2) -> void:
	var b := Bullet.make(false, pos, 0.0, dir)
	bullet_layer.add_child(b)

# ---------- events ----------

func _on_asteroid_died(tier: int, pos: Vector2, vel: Vector2) -> void:
	add_score(TIER_SCORE[tier])
	ExplosionFX.spawn(fx_layer, pos, TIER_FX_SCALE[tier])
	AudioManager.sfx("asteroid", -2.0 + tier * 2.0)
	if tier > 1:
		for s in [-1, 1]:
			spawn_asteroid(tier - 1, pos, vel.rotated(s * deg_to_rad(randf_range(18.0, 38.0))) * 1.05)
	elif randf() < 0.06:
		drop_pickup(pos)

func _on_fighter_died(pos: Vector2) -> void:
	add_score(50)
	ExplosionFX.spawn(fx_layer, pos, 1.15)
	AudioManager.sfx("fighter")
	if randf() < 0.35:
		drop_pickup(pos)

func _on_player_hp_changed(hp: int) -> void:
	hud.set_hp(hp)
	shake(0.3)
	AudioManager.sfx("hit")

func _on_player_died() -> void:
	running = false
	shake(0.7)
	AudioManager.sfx("fighter")
	game_over.emit(score)

func add_score(v: int) -> void:
	score += v
	hud.set_score(score)

func on_pickup_collected() -> void:
	if is_instance_valid(player):
		player.activate_spread(15.0)
		AudioManager.sfx("powerup")

func shake(s: float) -> void:
	shake_t = maxf(shake_t, s)

# ---------- helpers for entities ----------

func player_pos() -> Vector2:
	if is_instance_valid(player):
		return player.global_position
	return Vector2(640, 400)

func player_alive() -> bool:
	return is_instance_valid(player)
