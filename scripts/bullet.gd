extends Node2D
## A simple projectile that flies straight, wraps around the screen, and expires.

const Util = preload("res://scripts/util.gd")

const SPEED := 345.0
const LIFETIME := 1.1
const RADIUS := 1.0

var velocity := Vector2.ZERO
var _life := LIFETIME


func launch(pos: Vector2, angle: float) -> void:
	position = pos
	velocity = Vector2.UP.rotated(angle) * SPEED


func _process(delta: float) -> void:
	position += velocity * delta
	position = Util.wrap(position, get_viewport_rect().size)
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _draw() -> void:
	# A crisp 2x2 pixel
	draw_rect(Rect2(-1, -1, 2, 2), Color(1.0, 0.95, 0.6))
