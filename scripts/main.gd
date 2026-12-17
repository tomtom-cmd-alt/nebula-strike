extends Node2D
# Main: state machine (MENU / PLAYING / GAME_OVER), scrolling background, all UI.

enum State { MENU, PLAYING, GAME_OVER }

const SAVE_PATH := "user://save.cfg"

var state: int = State.MENU
var best := 0
var game: Game
var hud: HUD
var ui: CanvasLayer
var menu_root: Control
var over_root: Control
var pause_root: Control
var blink_l: Label
var record_l: Label
var blink_tw: Tween
var font: FontFile
var bg_a: TextureRect
var bg_b: TextureRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	font = load("res://assets/fonts/PressStart2P-Regular.ttf")
	_load_save()
	_build_background()
	ui = CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	hud = HUD.new()
	hud.setup(font)
	ui.add_child(hud)
	hud.visible = false
	_build_menu()
	_build_gameover()
	_build_pause()
	_show_menu()

func _process(delta: float) -> void:
	bg_a.position.y += 24.0 * delta
	bg_b.position.y += 24.0 * delta
	if bg_a.position.y >= 720.0:
		bg_a.position.y -= 1440.0
	if bg_b.position.y >= 720.0:
		bg_b.position.y -= 1440.0

# ---------- input ----------

func _unhandled_input(e: InputEvent) -> void:
	if state == State.MENU:
		if _is_press(e):
			start_game()
	elif state == State.PLAYING:
		if e is InputEventKey and e.pressed and not e.echo:
			if e.keycode == KEY_ESCAPE:
				toggle_pause()
			elif e.keycode == KEY_R:
				start_game()
		elif get_tree().paused and _is_press(e):
			toggle_pause()
	elif state == State.GAME_OVER:
		if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
			_show_menu()
		elif _is_press(e):
			start_game()

func _is_press(e: InputEvent) -> bool:
	if e is InputEventMouseButton and e.pressed:
		return true
	if e is InputEventKey and e.pressed and not e.echo:
		return e.keycode in [KEY_SPACE, KEY_ENTER]
	return false

# ---------- state transitions ----------

func start_game() -> void:
	get_tree().paused = false
	menu_root.visible = false
	over_root.visible = false
	pause_root.visible = false
	if blink_tw:
		blink_tw.kill()
	if is_instance_valid(game):
		game.queue_free()
	game = Game.new()
	add_child(game)
	game.setup(hud)
	game.game_over.connect(_on_game_over)
	hud.reset()
	hud.set_best(best)
	hud.visible = true
	state = State.PLAYING
	AudioManager.sfx("ui")
	AudioManager.music("gameplay")

func _on_game_over(score: int) -> void:
	state = State.GAME_OVER
	var new_record := score > best
	if new_record:
		best = score
		_save()
	get_tree().create_timer(1.1).timeout.connect(func() -> void:
		if state != State.GAME_OVER:
			return
		_line(over_root, "SCORE  %06d" % score, 22, Color(1, 1, 1), 330)
		_line(over_root, "BEST   %06d" % best, 22, Color(1, 0.85, 0.3), 385)
		record_l.visible = new_record
		hud.visible = false
		over_root.visible = true
		_start_blink(record_l)
		AudioManager.music("menu"))

func _show_menu() -> void:
	get_tree().paused = false
	state = State.MENU
	if blink_tw:
		blink_tw.kill()
	if is_instance_valid(game):
		game.queue_free()
	game = null
	hud.visible = false
	over_root.visible = false
	pause_root.visible = false
	_line(menu_root, "BEST SCORE  %06d" % best, 14, Color(1, 0.85, 0.3), 366)
	menu_root.visible = true
	_start_blink(blink_l)
	AudioManager.music("menu")

func toggle_pause() -> void:
	var t := get_tree()
	t.paused = not t.paused
	pause_root.visible = t.paused
	AudioManager.sfx("ui")

func _start_blink(l: Label) -> void:
	if blink_tw:
		blink_tw.kill()
	l.modulate.a = 1.0
	blink_tw = create_tween().set_loops()
	blink_tw.tween_property(l, "modulate:a", 0.15, 0.65)
	blink_tw.tween_property(l, "modulate:a", 1.0, 0.65)

# ---------- save ----------

func _load_save() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) == OK:
		best = int(cf.get_value("hs", "best", 0))

func _save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("hs", "best", best)
	cf.save(SAVE_PATH)

# ---------- UI builders (absolute layout, deterministic) ----------

func _build_background() -> void:
	var layer := CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	var tex: Texture2D = load("res://assets/sprites/background.png")
	bg_a = TextureRect.new()
	bg_a.texture = tex
	bg_a.size = Vector2(1280, 720)
	bg_a.position = Vector2(0, 0)
	layer.add_child(bg_a)
	bg_b = TextureRect.new()
	bg_b.texture = tex
	bg_b.flip_v = true
	bg_b.size = Vector2(1280, 720)
	bg_b.position = Vector2(0, -720)
	layer.add_child(bg_b)

func _line(parent: Node, txt: String, sz: int, col: Color, y: float) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.65))
	l.add_theme_constant_override("shadow_offset_x", 3)
	l.add_theme_constant_override("shadow_offset_y", 3)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, y)
	l.size = Vector2(1280, ceilf(sz * 1.6))
	parent.add_child(l)
	return l

func _dim_panel() -> Control:
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.position = Vector2.ZERO
	root.size = Vector2(1280, 720)
	ui.add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.position = Vector2.ZERO
	dim.size = Vector2(1280, 720)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dim)
	return root

func _build_menu() -> void:
	menu_root = Control.new()
	menu_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.position = Vector2.ZERO
	menu_root.size = Vector2(1280, 720)
	ui.add_child(menu_root)
	_line(menu_root, "NEBULA  STRIKE", 54, Color(0.35, 0.95, 1.0), 150)
	_line(menu_root, "ARCADE SPACE SHOOTER", 16, Color(0.8, 0.85, 1.0, 0.9), 246)
	blink_l = _line(menu_root, "PRESS SPACE OR CLICK TO START", 18, Color(1, 1, 1), 306)
	_line(menu_root, "BEST SCORE  000000", 14, Color(1, 0.85, 0.3), 366)
	_line(menu_root, "MOVE  WASD / ARROWS / DRAG", 12, Color(0.65, 0.7, 0.85), 452)
	_line(menu_root, "AUTO-FIRE ENGAGED      ESC PAUSE", 12, Color(0.65, 0.7, 0.85), 486)
	_line(menu_root, "ART: AI-GENERATED      FONT: PRESS START 2P (OFL)", 9, Color(0.45, 0.5, 0.62), 640)
	_line(menu_root, "SFX + MUSIC: RUBBERDUCK AND JUHANI JUNKALA (CC0)", 9, Color(0.45, 0.5, 0.62), 664)

func _build_gameover() -> void:
	over_root = _dim_panel()
	_line(over_root, "GAME  OVER", 52, Color(1, 0.3, 0.35), 190)
	record_l = _line(over_root, "NEW RECORD !", 22, Color(1, 0.85, 0.2), 285)
	record_l.visible = false
	_line(over_root, "SCORE  000000", 22, Color(1, 1, 1), 330)
	_line(over_root, "BEST   000000", 22, Color(1, 0.85, 0.3), 385)
	_line(over_root, "SPACE / CLICK  RETRY      ESC  MENU", 15, Color(0.8, 0.85, 1.0), 470)

func _build_pause() -> void:
	pause_root = _dim_panel()
	_line(pause_root, "PAUSED", 44, Color(0.9, 0.95, 1.0), 290)
	_line(pause_root, "ESC  RESUME      R  RESTART", 15, Color(0.8, 0.85, 1.0), 380)
	pause_root.visible = false
