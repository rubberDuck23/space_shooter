extends Node2D
## A prisoner of war. Drive close and he runs to your jeep; touch him to rescue him.

const FRAMES := [
	preload("res://assets/sprites/pow_0.png"),
	preload("res://assets/sprites/pow_1.png"),
]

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
	var tex: Texture2D = FRAMES[int(_t * 2.5) % 2]
	draw_texture(tex, Vector2(-4, -4))
