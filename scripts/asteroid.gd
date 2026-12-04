extends Node2D
## A drifting, spinning rock. size_level 3 = large, 2 = medium, 1 = small.
## Sizes and speeds are tuned for a 640x360 playfield.

const Util = preload("res://scripts/util.gd")

# Three look-alike variants per size (sprites are 48x48, 28x28 and 16x16).
const TEXTURES := {
	3: [
		preload("res://assets/sprites/asteroid_L_0.png"),
		preload("res://assets/sprites/asteroid_L_1.png"),
		preload("res://assets/sprites/asteroid_L_2.png"),
	],
	2: [
		preload("res://assets/sprites/asteroid_M_0.png"),
		preload("res://assets/sprites/asteroid_M_1.png"),
		preload("res://assets/sprites/asteroid_M_2.png"),
	],
	1: [
		preload("res://assets/sprites/asteroid_S_0.png"),
		preload("res://assets/sprites/asteroid_S_1.png"),
		preload("res://assets/sprites/asteroid_S_2.png"),
	],
}

const RADII := {3: 22.0, 2: 12.0, 1: 7.0}   # collision radii
const SPEEDS := {3: Vector2(17, 39), 2: Vector2(28, 61), 1: Vector2(44, 89)}
const SCORES := {3: 20, 2: 50, 1: 100}

var size_level := 3
var radius := 22.0
var velocity := Vector2.ZERO
var _spin := 0.0
var _texture: Texture2D


## Call this before add_child().
func setup(level: int, pos: Vector2) -> void:
	size_level = level
	radius = RADII[level]
	position = pos
	_texture = TEXTURES[level].pick_random()

	var speed_range: Vector2 = SPEEDS[level]
	velocity = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(speed_range.x, speed_range.y)
	_spin = randf_range(-1.5, 1.5)


func score_value() -> int:
	return SCORES[size_level]


func _process(delta: float) -> void:
	position += velocity * delta
	rotation += _spin * delta
	position = Util.wrap(position, get_viewport_rect().size, radius)


func _draw() -> void:
	draw_texture(_texture, -_texture.get_size() / 2.0)
