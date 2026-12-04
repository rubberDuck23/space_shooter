extends Node2D
## The player's ship. Rotation 0 means the nose points UP.
## Sizes and speeds are tuned for a 640x360 playfield.

signal fired(pos: Vector2, angle: float)

const Util = preload("res://scripts/util.gd")

const TURN_SPEED := 4.5      # radians / second
const THRUST := 178.0        # acceleration while thrusting
const MAX_SPEED := 250.0
const DRAG := 0.35           # slowdown per second (0 = pure inertia)
const FIRE_DELAY := 0.2      # seconds between shots
const RADIUS := 7.0          # collision radius

var velocity := Vector2.ZERO
var alive := true
var invulnerable := 0.0
var thrusting := false
var _cooldown := 0.0


func _process(delta: float) -> void:
	if not alive:
		return

	# Steering
	rotation += Input.get_axis("turn_left", "turn_right") * TURN_SPEED * delta

	# Thrust
	thrusting = Input.is_action_pressed("thrust")
	if thrusting:
		velocity += Vector2.UP.rotated(rotation) * THRUST * delta
	velocity = velocity.limit_length(MAX_SPEED)
	velocity *= maxf(0.0, 1.0 - DRAG * delta)

	# Movement + screen wrap
	position += velocity * delta
	position = Util.wrap(position, get_viewport_rect().size, RADIUS)

	# Shooting
	_cooldown -= delta
	if Input.is_action_pressed("shoot") and _cooldown <= 0.0:
		_cooldown = FIRE_DELAY
		fired.emit(position + Vector2.UP.rotated(rotation) * 9.0, rotation)

	# Spawn protection (blinks)
	if invulnerable > 0.0:
		invulnerable -= delta
		visible = int(invulnerable * 10.0) % 2 == 0
	else:
		visible = true

	queue_redraw()


func respawn(pos: Vector2) -> void:
	position = pos
	rotation = 0.0
	velocity = Vector2.ZERO
	alive = true
	visible = true
	invulnerable = 2.0
	_cooldown = 0.0


func die() -> void:
	alive = false
	visible = false


func _draw() -> void:
	var hull := PackedVector2Array([
		Vector2(0, -8), Vector2(6, 6), Vector2(0, 3), Vector2(-6, 6), Vector2(0, -8)
	])
	draw_polyline(hull, Color.WHITE, 1.0)
	if thrusting and randf() > 0.3:
		var flame := PackedVector2Array([Vector2(-3, 5), Vector2(0, 11), Vector2(3, 5)])
		draw_polyline(flame, Color(1.0, 0.6, 0.2), 1.0)
