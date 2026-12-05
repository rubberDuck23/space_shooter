extends Node2D
## Game controller for the jeep-raid stage: input, camera, spawning, collisions, score, lives, HUD.

const LevelScript = preload("res://scripts/level.gd")
const JeepScript = preload("res://scripts/jeep.gd")
const SoldierScript = preload("res://scripts/soldier.gd")
const TruckScript = preload("res://scripts/truck.gd")
const TurretScript = preload("res://scripts/turret.gd")
const PowScript = preload("res://scripts/pow.gd")
const BulletScript = preload("res://scripts/bullet.gd")
const GrenadeScript = preload("res://scripts/grenade.gd")
const ExplosionScript = preload("res://scripts/explosion.gd")
const AudioScript = preload("res://scripts/audio.gd")

const START_LIVES := 5
const HALF_H := 180.0          # half the visible height in world units (1280x720 screen at camera zoom 2)
const RESPAWN_DELAY := 1.6

const EXPLODE_SFX := {3: "explode_l", 2: "explode_m", 1: "explode_s"}

var level
var jeep
var audio
var boss
var cam: Camera2D
var cam_y := 0.0               # world y of the screen centre; it only ever scrolls up

var score := 0
var lives := START_LIVES
var pows_rescued := 0
var pows_total := 0
var state := "playing"         # "playing", "winning", "clear", "game_over"

var bullets: Array = []
var grenades: Array = []

var _respawn_timer := 0.0
var _state_timer := 0.0
var _last_enemy_sfx := 0

var _hud_label: Label
var _message_label: Label
var _boss_bg: ColorRect
var _boss_fill: ColorRect


func _ready() -> void:
	randomize()
	_setup_input()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN     # the game draws its own aiming reticle

	level = LevelScript.new()
	add_child(level)

	audio = AudioScript.new()
	add_child(audio)

	jeep = JeepScript.new()
	jeep.game = self
	jeep.fired.connect(_on_jeep_fired)
	jeep.grenade_launched.connect(_on_grenade_launched)
	_populate()
	add_child(jeep)                    # added last so it is drawn above the enemies
	jeep.position = Vector2(level.W / 2.0, level.H - 50.0)

	cam = Camera2D.new()
	cam.zoom = Vector2(2, 2)           # 720p screen, but the world keeps its 640x360-unit scale
	add_child(cam)
	cam_y = level.H - HALF_H
	cam.position = Vector2(level.W / 2.0, cam_y)
	cam.make_current()

	_build_hud()
	audio.start_music()


# ---------------------------------------------------------------- setup

func _setup_input() -> void:
	# Twin-stick layout.
	#   Xbox controller: left stick (or D-pad) drives, right stick aims, RT fires, LT throws grenades.
	#   Keyboard + mouse: WASD drives, arrow keys or the mouse aim, Space / left click fires,
	#   X / right click throws grenades.
	# Sticks use a small dead zone so they feel responsive; triggers register after a light pull.
	_add_action("move_left", [KEY_A], [[JOY_BUTTON_DPAD_LEFT]], [[JOY_AXIS_LEFT_X, -1.0]], 0.25)
	_add_action("move_right", [KEY_D], [[JOY_BUTTON_DPAD_RIGHT]], [[JOY_AXIS_LEFT_X, 1.0]], 0.25)
	_add_action("move_up", [KEY_W], [[JOY_BUTTON_DPAD_UP]], [[JOY_AXIS_LEFT_Y, -1.0]], 0.25)
	_add_action("move_down", [KEY_S], [[JOY_BUTTON_DPAD_DOWN]], [[JOY_AXIS_LEFT_Y, 1.0]], 0.25)

	_add_action("aim_left", [KEY_LEFT], [], [[JOY_AXIS_RIGHT_X, -1.0]], 0.25)
	_add_action("aim_right", [KEY_RIGHT], [], [[JOY_AXIS_RIGHT_X, 1.0]], 0.25)
	_add_action("aim_up", [KEY_UP], [], [[JOY_AXIS_RIGHT_Y, -1.0]], 0.25)
	_add_action("aim_down", [KEY_DOWN], [], [[JOY_AXIS_RIGHT_Y, 1.0]], 0.25)

	_add_action("shoot", [KEY_SPACE], [[JOY_BUTTON_RIGHT_SHOULDER]], [[JOY_AXIS_TRIGGER_RIGHT, 1.0]],
			0.3, [MOUSE_BUTTON_LEFT])
	_add_action("grenade", [KEY_X], [[JOY_BUTTON_LEFT_SHOULDER]], [[JOY_AXIS_TRIGGER_LEFT, 1.0]],
			0.3, [MOUSE_BUTTON_RIGHT])

	_add_action("restart", [KEY_ENTER, KEY_R], [[JOY_BUTTON_START]])
	_add_action("toggle_fullscreen", [KEY_F11], [[JOY_BUTTON_BACK]])
	_add_action("toggle_music", [KEY_M], [[JOY_BUTTON_Y]])


## keys: keyboard keys. buttons: [[joy_button], ...]. axes: [[joy_axis, direction], ...] (direction -1 or 1).
## mouse_buttons: mouse button indices.
func _add_action(action_name: String, keys: Array, buttons: Array = [], axes: Array = [],
		deadzone: float = 0.5, mouse_buttons: Array = []) -> void:
	if InputMap.has_action(action_name):
		InputMap.action_erase_events(action_name)
		InputMap.action_set_deadzone(action_name, deadzone)
	else:
		InputMap.add_action(action_name, deadzone)
	for key in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		InputMap.action_add_event(action_name, ev)
	for b in buttons:
		var bev := InputEventJoypadButton.new()
		bev.button_index = b[0]
		InputMap.action_add_event(action_name, bev)
	for a in axes:
		var aev := InputEventJoypadMotion.new()
		aev.axis = a[0]
		aev.axis_value = a[1]
		InputMap.action_add_event(action_name, aev)
	for m in mouse_buttons:
		var mev := InputEventMouseButton.new()
		mev.button_index = m
		InputMap.action_add_event(action_name, mev)


func _populate() -> void:
	for p in level.turret_spawns:
		var t = TurretScript.new()
		t.game = self
		t.setup("turret")
		t.position = p
		add_child(t)
	boss = TurretScript.new()
	boss.game = self
	boss.setup("boss")
	boss.position = level.boss_spawn
	add_child(boss)

	for p in level.truck_spawns:
		var tr = TruckScript.new()
		tr.game = self
		tr.position = p
		add_child(tr)
	for p in level.soldier_spawns:
		var s = SoldierScript.new()
		s.game = self
		s.position = p
		add_child(s)
	for p in level.pow_spawns:
		_spawn_pow(p)
		pows_total += 1
	for s in level.solids:
		if s.kind == "building":
			pows_total += s.pows


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_hud_label = Label.new()
	_hud_label.position = Vector2(18, 10)
	_hud_label.add_theme_font_size_override("font_size", 26)
	_hud_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_hud_label.add_theme_constant_override("outline_size", 7)
	layer.add_child(_hud_label)

	_message_label = Label.new()
	_message_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_message_label.add_theme_font_size_override("font_size", 44)
	_message_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_message_label.add_theme_constant_override("outline_size", 10)
	layer.add_child(_message_label)

	_boss_bg = ColorRect.new()
	_boss_bg.color = Color(0, 0, 0, 0.6)
	_boss_bg.position = Vector2(440, 676)
	_boss_bg.size = Vector2(400, 16)
	_boss_bg.visible = false
	layer.add_child(_boss_bg)
	_boss_fill = ColorRect.new()
	_boss_fill.color = Color(0.85, 0.2, 0.2)
	_boss_fill.position = Vector2(2, 2)
	_boss_fill.size = Vector2(396, 12)
	_boss_bg.add_child(_boss_fill)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_music"):
		audio.toggle_music()
	if event.is_action_pressed("toggle_fullscreen"):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


# ---------------------------------------------------------------- helpers used by the actors

## True when a world position is on (or within `margin` pixels of) the screen. Enemies only act when it is.
func is_near_screen(p: Vector2, margin: float = 0.0) -> bool:
	if state != "playing":
		return false
	return absf(p.y - cam_y) <= HALF_H + margin


func spawn_bullet(pos: Vector2, dir: Vector2, speed: float, faction: String, life: float = 1.0) -> void:
	var b = BulletScript.new()
	b.launch(pos, dir, speed, faction, life)
	add_child(b)
	bullets.append(b)
	if faction == "enemy":
		var now := Time.get_ticks_msec()
		if now - _last_enemy_sfx > 140:
			_last_enemy_sfx = now
			audio.play_sfx("enemy_shoot", 0.06)


func _spawn_explosion(level_size: int, pos: Vector2) -> void:
	var e = ExplosionScript.new()
	e.setup(level_size, pos)
	add_child(e)


func _spawn_pow(pos: Vector2) -> void:
	var p = PowScript.new()
	p.game = self
	p.position = pos
	add_child(p)


func enemy_died(e) -> void:
	score += e.score_value
	if e.kind == "boss":
		for i in 6:
			var offset := Vector2(randf_range(-18, 18), randf_range(-18, 18))
			get_tree().create_timer(i * 0.12).timeout.connect(
				_spawn_explosion.bind(3, e.position + offset))
		audio.play_sfx("explode_l")
		_begin_win()
		return
	var size_level := 1
	if e.kind == "truck":
		size_level = 2
	elif e.kind == "turret":
		size_level = 3
	_spawn_explosion(size_level, e.position)
	audio.play_sfx(EXPLODE_SFX[size_level], 0.08)


func pow_rescued(_p) -> void:
	pows_rescued += 1
	score += 500
	audio.play_sfx("pickup")


# ---------------------------------------------------------------- per-frame

func _process(delta: float) -> void:
	_prune()

	if state == "winning":
		_state_timer -= delta
		if _state_timer <= 0.0:
			_show_clear()
	elif state == "clear" or state == "game_over":
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
			return

	if state == "playing":
		if not jeep.alive:
			_respawn_timer -= delta
			if _respawn_timer <= 0.0:
				jeep.respawn(Vector2(level.W / 2.0, cam_y + 120.0))
				audio.play_sfx("respawn")

		_collide_bullets()
		_collide_grenades()
		_collide_jeep()

	_update_camera()
	_update_hud()


func _prune() -> void:
	bullets = bullets.filter(func(b): return is_instance_valid(b) and not b.dead)
	grenades = grenades.filter(func(g): return is_instance_valid(g) and not g.dead)


func _update_camera() -> void:
	cam_y = minf(cam_y, jeep.position.y - 40.0)
	cam_y = clampf(cam_y, HALF_H, level.H - HALF_H)
	cam.position = Vector2(level.W / 2.0, roundf(cam_y))


func _collide_bullets() -> void:
	var enemies := get_tree().get_nodes_in_group("enemies")
	for b in bullets:
		if b.dead:
			continue
		if absf(b.position.y - cam_y) > HALF_H + 40.0:
			b.kill()
			continue
		if level.blocks_point(b.position):
			b.kill()
			continue
		if b.faction == "player":
			for e in enemies:
				if not is_instance_valid(e) or e.dead or not e.active:
					continue
				var d: float = b.position.distance_to(e.position)
				if d < e.radius + b.radius:
					b.kill()
					e.hit(b.damage)
					if not e.dead:
						audio.play_sfx("hit", 0.1)
					break
		elif jeep.alive and jeep.invulnerable <= 0.0:
			if b.position.distance_to(jeep.position) < jeep.RADIUS + b.radius:
				b.kill()
				_jeep_hit()


func _collide_grenades() -> void:
	var enemies := get_tree().get_nodes_in_group("enemies")
	for g in grenades:
		if g.dead:
			continue
		if level.blocks_point(g.position):
			g.detonate()
			continue
		for e in enemies:
			if is_instance_valid(e) and not e.dead and e.active \
					and g.position.distance_to(e.position) < e.radius + 3.0:
				g.detonate()
				break


func _collide_jeep() -> void:
	if not jeep.alive:
		return
	for e in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(e) or e.dead or not e.active:
			continue
		var d: float = jeep.position.distance_to(e.position)
		if e.kind == "soldier":
			if d < jeep.RADIUS + e.radius:
				e.hit(99)                      # run him over
		elif e.kind == "truck":
			if d < jeep.RADIUS + e.radius:
				_jeep_hit()
		else:
			# turrets and the boss are solid: push the jeep out of them
			var min_d: float = jeep.RADIUS + e.radius
			if d < min_d and d > 0.01:
				jeep.position += (jeep.position - e.position) / d * (min_d - d)


func _jeep_hit() -> void:
	if not jeep.alive or jeep.invulnerable > 0.0 or state != "playing":
		return
	jeep.die()
	_spawn_explosion(3, jeep.position)
	audio.play_sfx("player_die")
	lives -= 1
	if lives <= 0:
		state = "game_over"
		audio.stop_music()
		_message_label.text = "GAME OVER\nScore: %d\nPOWs rescued: %d / %d\n\nPress Enter, R or Start to try again" % [
			score, pows_rescued, pows_total]
		get_tree().create_timer(0.9).timeout.connect(func():
			if state == "game_over":
				audio.play_sfx("game_over"))
	else:
		_respawn_timer = RESPAWN_DELAY


func _on_jeep_fired(pos: Vector2, dir: Vector2) -> void:
	spawn_bullet(pos, dir, 290.0, "player", 0.65)
	audio.play_sfx("shoot", 0.06)


func _on_grenade_launched(pos: Vector2, dir: Vector2) -> void:
	var g = GrenadeScript.new()
	g.launch(pos, dir)
	g.exploded.connect(_on_grenade_exploded)
	add_child(g)
	grenades.append(g)
	audio.play_sfx("grenade", 0.05)


func _on_grenade_exploded(pos: Vector2) -> void:
	const BLAST_RADIUS := 30.0
	_spawn_explosion(3, pos)
	audio.play_sfx("explode_l", 0.05)
	for e in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(e) and not e.dead and e.active \
				and pos.distance_to(e.position) <= BLAST_RADIUS + e.radius:
			e.hit(3)
	for s in level.damage_buildings(pos, BLAST_RADIUS, 2):
		var rect: Rect2 = s.rect
		score += 200
		_spawn_explosion(3, rect.get_center())
		audio.play_sfx("explode_l", 0.05)
		for i in int(s.pows):
			var x := rect.get_center().x + (float(i) - float(int(s.pows) - 1) / 2.0) * 10.0
			_spawn_pow(Vector2(x, rect.end.y + 8.0))


# ---------------------------------------------------------------- win / HUD

func _begin_win() -> void:
	state = "winning"
	_state_timer = 2.2
	audio.stop_music()
	for b in bullets:
		if is_instance_valid(b):
			b.kill()


func _show_clear() -> void:
	state = "clear"
	var bonus := pows_rescued * 1000
	score += bonus
	audio.play_sfx("stage_clear")
	_message_label.text = "STAGE CLEAR!\nPOWs rescued: %d / %d  (+%d)\nScore: %d\n\nPress Enter, R or Start to play again" % [
		pows_rescued, pows_total, bonus, score]


func _update_hud() -> void:
	_hud_label.text = "SCORE %06d    LIVES %d    POW %d/%d" % [score, maxi(lives, 0), pows_rescued, pows_total]
	var show_boss: bool = state == "playing" and is_instance_valid(boss) and not boss.dead \
			and boss.active
	_boss_bg.visible = show_boss
	if show_boss:
		_boss_fill.size.x = 396.0 * float(boss.hp) / float(boss.max_hp)
