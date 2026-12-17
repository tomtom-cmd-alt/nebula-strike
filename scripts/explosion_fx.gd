class_name ExplosionFX
extends Node2D
# One-shot explosion sprite effect: grows, rotates slightly, fades, frees itself.

static func spawn(parent: Node, pos: Vector2, size_scale: float) -> void:
	var e := ExplosionFX.new()
	e.position = pos
	e.scale = Vector2.ONE * size_scale * 0.55
	parent.add_child(e)

func _ready() -> void:
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/explosion.png")
	spr.rotation = randf_range(0.0, TAU)
	add_child(spr)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "scale", scale * 2.1, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "rotation", rotation + randf_range(-0.4, 0.4), 0.42)
	tw.tween_property(self, "modulate:a", 0.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(queue_free)
