extends Node2D
## The player's ship. Rotation 0 means the nose points UP.
## Sizes and speeds are tuned for a 640x360 playfield.

signal fired(pos: Vector2, angle: float)

const Util = preload("res://scripts/util.gd")

const SHIP_TEX := preload("res://assets/sprites/ship.png")
const FLAME_TEX := [
	preload("res://assets/sprites/flame_0.png"),
	preload("res://assets/sprites/flame_1.png"),
]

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
	# Engine flame first, so the ship is drawn on top of it
	if thrusting:
		var frame := int(Time.get_ticks_msec() / 60) % 2
		var flame: Texture2D = FLAME_TEX[frame]
		draw_texture(flame, Vector2(-flame.get_width() / 2.0, 6.0))
	draw_texture(SHIP_TEX, -SHIP_TEX.get_size() / 2.0)
