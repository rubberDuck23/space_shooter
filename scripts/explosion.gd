extends Node2D
## A one-shot explosion animation. Plays through its sprite sheet and then frees itself.
## size_level matches the asteroid that was destroyed (3 = large, 2 = medium, 1 = small).

const SHEETS := {
	3: preload("res://assets/sprites/explosion_L.png"),
	2: preload("res://assets/sprites/explosion_M.png"),
	1: preload("res://assets/sprites/explosion_S.png"),
}
const FRAME_SIZE := {3: 96, 2: 64, 1: 40}   # width/height of one frame in the sheet (pixels)
const FRAME_COUNT := 10
const FRAME_TIME := 0.04                    # seconds per frame (0.4s in total)

var _sheet: Texture2D
var _size := 96
var _time := 0.0
var _frame := 0


## Call this before add_child().
func setup(level: int, pos: Vector2) -> void:
	position = pos
	_sheet = SHEETS[level]
	_size = FRAME_SIZE[level]
	scale.x = 1.0 if randf() < 0.5 else -1.0   # random mirror for a bit of variety


func _process(delta: float) -> void:
	_time += delta
	var f := int(_time / FRAME_TIME)
	if f >= FRAME_COUNT:
		queue_free()
		return
	if f != _frame:
		_frame = f
		queue_redraw()


func _draw() -> void:
	if _sheet == null:
		return
	var half := _size / 4.0                   # the sheet is 2x resolution: draw it at half size
	draw_texture_rect_region(
		_sheet,
		Rect2(-half, -half, half * 2.0, half * 2.0),
		Rect2(_frame * _size, 0, _size, _size)
	)
