extends Node2D
## The player's jeep, twin-stick style.
##   Move: left stick / WASD / D-pad       (the body turns to face the way it drives)
##   Aim:  right stick / arrow keys / mouse (the gun turret rotates to follow)
##   Fire: right trigger / Space / left click    Grenade: left trigger / X / right click
## Bullets and grenades both leave the muzzle in the direction the turret is pointing.

signal fired(pos: Vector2, dir: Vector2)
signal grenade_launched(pos: Vector2, dir: Vector2)

const SHEET := preload("res://assets/sprites/jeep.png")      # 8 body frames of 24x24: N NE E SE S SW W NW
const GUN := preload("res://assets/sprites/jeep_gun.png")    # 24x12 turret, barrel points right
const GUN_PIVOT := Vector2(6, 6)                              # centre of the round hatch in GUN
const TURRET_OFFSET := Vector2(0, 1)                          # hatch sits slightly behind the jeep's centre
const MUZZLE_DIST := 17.0
const TURRET_SPEED := 12.0                                    # radians per second

const SPEED := 95.0
const ACCEL := 10.0
const RADIUS := 7.0
const FIRE_DELAY := 0.11
const GRENADE_DELAY := 0.7

var game
var velocity := Vector2.ZERO
var alive := true
var invulnerable := 0.0
var aim_dir := Vector2.UP                  # where the player wants to shoot
var turret_angle := -PI / 2.0              # where the turret actually points (it turns toward aim_dir)
var _idx := 0                              # which of the 8 body frames we show
var _fire_cd := 0.0
var _grenade_cd := 0.0
var _side := 1.0                           # alternate muzzle offset so the stream looks fuller
var _use_mouse := false


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_use_mouse = true


func _process(delta: float) -> void:
	if not alive:
		return

	# --- driving
	var move := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down"))
	if move != Vector2.ZERO:
		_idx = posmod(int(round(atan2(move.x, -move.y) / (PI / 4.0))), 8)

	velocity = velocity.lerp(move.normalized() * SPEED, clampf(ACCEL * delta, 0.0, 1.0))
	position += velocity * delta
	position = game.level.push_out(position, RADIUS)
	position.x = clampf(position.x, 10.0, game.level.W - 10.0)
	position.y = clampf(position.y, game.cam_y - 168.0, game.cam_y + 168.0)

	# --- aiming: right stick / arrow keys win; otherwise follow the mouse once it has moved
	var stick := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	if stick.length() > 0.3:
		_use_mouse = false
		aim_dir = stick.normalized()
	elif _use_mouse:
		var to_mouse := get_global_mouse_position() - (position + TURRET_OFFSET)
		if to_mouse.length() > 4.0:
			aim_dir = to_mouse.normalized()
	turret_angle += clampf(angle_difference(turret_angle, aim_dir.angle()),
			-TURRET_SPEED * delta, TURRET_SPEED * delta)

	var dir := Vector2.from_angle(turret_angle)
	var muzzle := position + TURRET_OFFSET + dir * MUZZLE_DIST

	# --- firing
	_fire_cd -= delta
	if Input.is_action_pressed("shoot") and _fire_cd <= 0.0:
		_fire_cd = FIRE_DELAY
		_side = -_side
		fired.emit(muzzle + dir.orthogonal() * _side * 1.5, dir)

	_grenade_cd -= delta
	if Input.is_action_just_pressed("grenade") and _grenade_cd <= 0.0:
		_grenade_cd = GRENADE_DELAY
		grenade_launched.emit(muzzle, dir)

	if invulnerable > 0.0:
		invulnerable -= delta
		visible = int(invulnerable * 12.0) % 2 == 0
	else:
		visible = true

	queue_redraw()


func respawn(pos: Vector2) -> void:
	position = pos
	velocity = Vector2.ZERO
	_idx = 0
	aim_dir = Vector2.UP
	turret_angle = -PI / 2.0
	alive = true
	visible = true
	invulnerable = 2.5


func die() -> void:
	alive = false
	visible = false


func _draw() -> void:
	# body
	draw_texture_rect_region(SHEET, Rect2(-12, -12, 24, 24), Rect2(_idx * 24, 0, 24, 24))
	# turret
	draw_set_transform(TURRET_OFFSET, turret_angle, Vector2.ONE)
	draw_texture(GUN, -GUN_PIVOT)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# aiming reticle
	var r := TURRET_OFFSET + aim_dir * 56.0
	if _use_mouse:
		r = to_local(get_global_mouse_position())
	var c := Color(1, 1, 1, 0.85)
	draw_rect(Rect2(r - Vector2(1, 1), Vector2(2, 2)), c)
	draw_line(r + Vector2(-6, 0), r + Vector2(-3, 0), c, 1.0)
	draw_line(r + Vector2(3, 0), r + Vector2(6, 0), c, 1.0)
	draw_line(r + Vector2(0, -6), r + Vector2(0, -3), c, 1.0)
	draw_line(r + Vector2(0, 3), r + Vector2(0, 6), c, 1.0)
