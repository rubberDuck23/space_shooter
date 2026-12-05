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
	draw_circle(Vector2(1, 2), 3.0, Color(0, 0, 0, 0.35))
	draw_circle(Vector2(0, -lift), 3.4, Color(0.13, 0.16, 0.08))
	draw_circle(Vector2(0, -lift), 3.0, Color(0.34, 0.42, 0.22))
	draw_arc(Vector2(0, -lift), 2.0, 0.5, 2.6, 8, Color(0.2, 0.26, 0.12), 0.8)
	draw_circle(Vector2(-1.0, -lift - 1.0), 1.1, Color(0.75, 0.85, 0.55))
	draw_rect(Rect2(-1, -lift - 4.8, 2, 1.8), Color(0.55, 0.55, 0.55))
	draw_circle(Vector2(1.6, -lift - 4.6), 0.8, Color(1.0, 0.7, 0.2) if int(_t * 20.0) % 2 == 0 else Color(1.0, 0.95, 0.6))
