extends Node2D
## Game controller: input setup, spawning, collisions, score, lives, waves, HUD.

const PlayerScript = preload("res://scripts/player.gd")
const AsteroidScript = preload("res://scripts/asteroid.gd")
const BulletScript = preload("res://scripts/bullet.gd")
const AudioScript = preload("res://scripts/audio.gd")
const ExplosionScript = preload("res://scripts/explosion.gd")

const EXPLODE_SFX := {3: "explode_l", 2: "explode_m", 1: "explode_s"}

const START_LIVES := 3
const RESPAWN_DELAY := 1.5

var player
var audio
var asteroids: Array = []
var bullets: Array = []

var score := 0
var lives := START_LIVES
var wave := 0
var game_over := false
var _respawn_timer := 0.0

var _hud_label: Label
var _message_label: Label


func _ready() -> void:
	randomize()
	_setup_input()
	_build_hud()

	audio = AudioScript.new()
	add_child(audio)

	player = PlayerScript.new()
	add_child(player)
	player.fired.connect(_on_player_fired)

	_new_game()


# ---------------------------------------------------------------- setup

func _setup_input() -> void:
	_add_action("turn_left", [KEY_LEFT, KEY_A])
	_add_action("turn_right", [KEY_RIGHT, KEY_D])
	_add_action("thrust", [KEY_UP, KEY_W])
	_add_action("shoot", [KEY_SPACE])
	_add_action("restart", [KEY_ENTER, KEY_R])
	_add_action("toggle_fullscreen", [KEY_F11])
	_add_action("toggle_music", [KEY_M])


func _add_action(action_name: String, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action_name, ev)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_hud_label = Label.new()
	_hud_label.position = Vector2(8, 4)
	_hud_label.add_theme_font_size_override("font_size", 12)
	layer.add_child(_hud_label)

	_message_label = Label.new()
	_message_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_message_label.add_theme_font_size_override("font_size", 20)
	layer.add_child(_message_label)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_music"):
		audio.toggle_music()
	if event.is_action_pressed("toggle_fullscreen"):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


# ---------------------------------------------------------------- game flow

func _new_game() -> void:
	for a in asteroids:
		if is_instance_valid(a):
			a.queue_free()
	for b in bullets:
		if is_instance_valid(b):
			b.queue_free()
	asteroids.clear()
	bullets.clear()

	score = 0
	lives = START_LIVES
	wave = 0
	game_over = false
	_message_label.text = ""
	player.respawn(get_viewport_rect().size / 2.0)
	_next_wave()
	audio.start_music()


func _next_wave() -> void:
	wave += 1
	if wave > 1:
		audio.play_sfx("wave")
	var count := 3 + wave
	for i in count:
		_spawn_asteroid(3, _random_spawn_position())


func _random_spawn_position() -> Vector2:
	var size := get_viewport_rect().size
	var pos := Vector2.ZERO
	for attempt in 20:
		pos = Vector2(randf() * size.x, randf() * size.y)
		if pos.distance_to(player.position) > 110.0:
			break
	return pos


func _spawn_asteroid(level: int, pos: Vector2) -> void:
	var a = AsteroidScript.new()
	a.setup(level, pos)
	add_child(a)
	asteroids.append(a)


func _spawn_explosion(level: int, pos: Vector2) -> void:
	var e = ExplosionScript.new()
	e.setup(level, pos)
	add_child(e)


func _on_player_fired(pos: Vector2, angle: float) -> void:
	var b = BulletScript.new()
	b.launch(pos, angle)
	add_child(b)
	bullets.append(b)
	audio.play_sfx("shoot", 0.06)


# ---------------------------------------------------------------- per-frame

func _process(delta: float) -> void:
	audio.set_thrust(not game_over and player.alive and player.thrusting)

	if game_over:
		if Input.is_action_just_pressed("restart"):
			_new_game()
		_update_hud()
		return

	_prune()

	if not player.alive:
		_respawn_timer -= delta
		if _respawn_timer <= 0.0:
			player.respawn(get_viewport_rect().size / 2.0)
			audio.play_sfx("respawn")

	_check_bullet_hits()
	_check_player_hit()

	if asteroids.is_empty():
		_next_wave()

	_update_hud()


func _prune() -> void:
	bullets = bullets.filter(func(b): return is_instance_valid(b) and not b.is_queued_for_deletion())
	asteroids = asteroids.filter(func(a): return is_instance_valid(a) and not a.is_queued_for_deletion())


func _check_bullet_hits() -> void:
	for b in bullets.duplicate():
		for a in asteroids.duplicate():
			if b.is_queued_for_deletion() or a.is_queued_for_deletion():
				continue
			var dist: float = b.position.distance_to(a.position)
			if dist < a.radius + b.RADIUS:
				b.queue_free()
				_destroy_asteroid(a)
				break


func _destroy_asteroid(a) -> void:
	score += a.score_value()
	audio.play_sfx(EXPLODE_SFX[a.size_level], 0.08)
	_spawn_explosion(a.size_level, a.position)
	if a.size_level > 1:
		for i in 2:
			_spawn_asteroid(a.size_level - 1, a.position)
	a.queue_free()


func _check_player_hit() -> void:
	if not player.alive or player.invulnerable > 0.0:
		return
	for a in asteroids:
		if a.is_queued_for_deletion():
			continue
		var dist: float = player.position.distance_to(a.position)
		if dist < a.radius + player.RADIUS:
			_lose_life()
			return


func _lose_life() -> void:
	player.die()
	audio.play_sfx("player_die")
	lives -= 1
	if lives <= 0:
		game_over = true
		audio.stop_music()
		get_tree().create_timer(0.9).timeout.connect(func():
			if game_over:
				audio.play_sfx("game_over"))
		_message_label.text = "GAME OVER\nScore: %d\n\nPress Enter or R to restart" % score
	else:
		_respawn_timer = RESPAWN_DELAY


func _update_hud() -> void:
	_hud_label.text = "Score: %d     Lives: %d     Wave: %d" % [score, maxi(lives, 0), wave]
