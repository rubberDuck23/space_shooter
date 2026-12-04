extends Node2D
## A drifting, spinning rock. size_level 3 = large, 2 = medium, 1 = small.
## Sizes and speeds are tuned for a 640x360 playfield.

const Util = preload("res://scripts/util.gd")

const RADII := {3: 23.0, 2: 13.0, 1: 7.0}
const SPEEDS := {3: Vector2(17, 39), 2: Vector2(28, 61), 1: Vector2(44, 89)}
const SCORES := {3: 20, 2: 50, 1: 100}

var size_level := 3
var radius := 23.0
var velocity := Vector2.ZERO
var _spin := 0.0
var _points := PackedVector2Array()


## Call this before add_child().
func setup(level: int, pos: Vector2) -> void:
	size_level = level
	radius = RADII[level]
	position = pos

	var speed_range: Vector2 = SPEEDS[level]
	velocity = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(speed_range.x, speed_range.y)
	_spin = randf_range(-1.5, 1.5)

	# Lumpy outline
	var count := 12
	_points.clear()
	for i in count:
		var angle := TAU * float(i) / float(count)
		_points.append(Vector2.RIGHT.rotated(angle) * radius * randf_range(0.75, 1.1))
	_points.append(_points[0])  # close the shape


func score_value() -> int:
	return SCORES[size_level]


func _process(delta: float) -> void:
	position += velocity * delta
	rotation += _spin * delta
	position = Util.wrap(position, get_viewport_rect().size, radius)


func _draw() -> void:
	draw_polyline(_points, Color(0.8, 0.8, 0.85), 1.0)
