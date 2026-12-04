extends Node2D
## A lobbed grenade: flies straight for a fixed distance, then explodes (main.gd handles the blast).

signal exploded(pos: Vector2)

const SPEED := 150.0
const RANGE := 120.0

var velocity := Vector2.ZERO
var dead := false
var _left := RANGE
var _t := 0.0


func launch(pos: Vector2, dir: Vector2) -> void:
	position = pos
	velocity = dir.normalized() * SPEED


func _process(delta: float) -> void:
	var step := velocity * delta
	position += step
	_left -= step.length()
	_t += delta
	queue_redraw()
	if _left <= 0.0:
		detonate()


func detonate() -> void:
	if dead:
		return
	dead = true
	exploded.emit(position)
	queue_free()


func _draw() -> void:
	# It "hops": the shadow stays put while the shell rises and falls.
	var lift := sin(clampf(1.0 - _left / RANGE, 0.0, 1.0) * PI) * 6.0
	draw_circle(Vector2(1, 2), 2.5, Color(0, 0, 0, 0.35))
	draw_circle(Vector2(0, -lift), 3.0, Color(0.32, 0.4, 0.2))
	draw_circle(Vector2(-1, -lift - 1), 1.0, Color(0.7, 0.8, 0.5))
