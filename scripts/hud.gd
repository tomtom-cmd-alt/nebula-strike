class_name HUD
extends CanvasLayer
# In-game HUD: score, best, lives, spread power-up bar, hint line.

var score_l: Label
var best_l: Label
var hearts: Array[TextureRect] = []
var spread_box: Control
var spread_fill: ColorRect
var spread_l: Label
var font: FontFile

func setup(f: FontFile) -> void:
	font = f

func _mk_label(sz: int, col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l

func _ready() -> void:
	score_l = _mk_label(22, Color(1, 1, 1))
	score_l.position = Vector2(24, 16)
	score_l.text = "SCORE 000000"
	add_child(score_l)

	best_l = _mk_label(22, Color(1, 0.85, 0.3))
	best_l.position = Vector2(640, 16)
	best_l.size = Vector2(616, 40)
	best_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	best_l.text = "BEST 000000"
	add_child(best_l)

	var ship_tex: Texture2D = load("res://assets/sprites/player_ship.png")
	for i in 3:
		var h := TextureRect.new()
		h.texture = ship_tex
		h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.size = Vector2(38, 38)
		h.position = Vector2(24 + i * 46, 62)
		add_child(h)
		hearts.append(h)

	spread_box = Control.new()
	spread_box.position = Vector2(440, 682)
	spread_box.size = Vector2(400, 26)
	add_child(spread_box)
	var spread_bg := ColorRect.new()
	spread_bg.color = Color(0, 0, 0, 0.45)
	spread_bg.size = Vector2(400, 26)
	spread_box.add_child(spread_bg)
	spread_fill = ColorRect.new()
	spread_fill.color = Color(0.25, 1.0, 0.45, 0.85)
	spread_fill.position = Vector2(2, 2)
	spread_fill.size = Vector2(396, 22)
	spread_box.add_child(spread_fill)
	spread_l = _mk_label(13, Color(1, 1, 1))
	spread_l.text = "SPREAD"
	spread_l.set_anchors_preset(Control.PRESET_FULL_RECT)
	spread_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	spread_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	spread_box.add_child(spread_l)
	spread_box.visible = false

func reset() -> void:
	set_score(0)
	set_hp(3)
	spread_box.visible = false

func set_score(v: int) -> void:
	score_l.text = "SCORE %06d" % v

func set_best(v: int) -> void:
	best_l.text = "BEST %06d" % v

func set_hp(hp: int) -> void:
	for i in hearts.size():
		hearts[i].modulate = Color(1, 1, 1, 1) if i < hp else Color(0.2, 0.2, 0.25, 0.5)

func set_spread(t_left: float, t_max: float) -> void:
	if t_left <= 0.0:
		spread_box.visible = false
		return
	spread_box.visible = true
	spread_fill.size.x = 396.0 * clampf(t_left / t_max, 0.0, 1.0)
