extends Node2D
## The player's jeep. Drives in 8 directions. The machine gun always fires up the screen;
## grenades are lobbed in the direction the jeep is pointing.

signal fired(pos: Vector2, dir: Vector2)
signal grenade_launched(pos: Vector2, dir: Vector2)

const SHEET := preload("res://assets/sprites/jeep.png")   # 8 frames of 24x24: N NE E SE S SW W NW

const SPEED := 95.0
const ACCEL := 10.0
const RADIUS := 7.0
const FIRE_DELAY := 0.11
const GRENADE_DELAY := 0.7

const DIRS := [
	Vector2(0, -1), Vector2(1, -1), Vector2(1, 0), Vector2(1, 1),
	Vector2(0, 1), Vector2(-1, 1), Vector2(-1, 0), Vector2(-1, -1),
]

var game
var velocity := Vector2.ZERO
var alive := true
var invulnerable := 0.0
var _idx := 0                 # which of the 8 directions we face
var _fire_cd := 0.0
var _grenade_cd := 0.0
var _side := 1.0              # alternate muzzle offset so the stream looks fuller


func _process(delta: float) -> void:
	if not alive:
		return

	var input := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down"))
	if input != Vector2.ZERO:
		_idx = posmod(int(round(atan2(input.x, -input.y) / (PI / 4.0))), 8)

	velocity = velocity.lerp(input.normalized() * SPEED, clampf(ACCEL * delta, 0.0, 1.0))
	position += velocity * delta
	position = game.level.push_out(position, RADIUS)
	position.x = clampf(position.x, 10.0, game.level.W - 10.0)
	position.y = clampf(position.y, game.cam_y - 168.0, game.cam_y + 168.0)

	var dir: Vector2 = (DIRS[_idx] as Vector2).normalized()

	_fire_cd -= delta
	if Input.is_action_pressed("shoot") and _fire_cd <= 0.0:
		_fire_cd = FIRE_DELAY
		_side = -_side
		# The machine gun always fires straight up the screen, whichever way the jeep is pointing.
		fired.emit(position + Vector2(_side * 1.5, -11.0), Vector2.UP)

	_grenade_cd -= delta
	if Input.is_action_just_pressed("grenade") and _grenade_cd <= 0.0:
		_grenade_cd = GRENADE_DELAY
		grenade_launched.emit(position + dir * 8.0, dir)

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
	alive = true
	visible = true
	invulnerable = 2.5


func die() -> void:
	alive = false
	visible = false


func _draw() -> void:
	draw_texture_rect_region(SHEET, Rect2(-12, -12, 24, 24), Rect2(_idx * 24, 0, 24, 24))
