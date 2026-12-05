extends Node2D
## A prisoner of war. Drive close and he runs to your jeep; touch him to rescue him.

const Util = preload("res://scripts/util.gd")
const SHEET := preload("res://assets/sprites/pow.png")   # 2 frames of 24x24 px

const RUN_SPEED := 40.0

var game
var active := false
var _t := randf() * 2.0


func _ready() -> void:
	add_to_group("pows")


func _process(delta: float) -> void:
	active = game.is_near_screen(position, 8.0)
	if not active:
		return
	_t += delta
	if game.jeep.alive:
		var to_jeep: Vector2 = game.jeep.position - position
		var dist := to_jeep.length()
		if dist < 13.0:
			game.pow_rescued(self)
			queue_free()
			return
		if dist < 75.0:
			position += to_jeep / dist * RUN_SPEED * delta
			position = game.level.push_out(position, 3.0)
	queue_redraw()


func _draw() -> void:
	Util.shadow(self, Vector2(1, 2), 4.5, 3.2, 0.3)
	draw_texture_rect_region(SHEET, Rect2(-6, -6, 12, 12), Rect2((int(_t * 2.5) % 2) * 24, 0, 24, 24))
