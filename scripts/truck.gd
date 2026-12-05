extends Node2D
## An armoured truck that barrels down the road toward you. Ramming it is fatal, so move aside.

const TEX := preload("res://assets/sprites/truck.png")   # 56x56 px, drawn at 28x28 units
const Util = preload("res://scripts/util.gd")

const SPEED := 55.0

var game
var kind := "truck"
var hp := 4
var radius := 10.0
var score_value := 400
var active := false
var dead := false
var _fire_timer := 1.0
var _flash := 0.0


func _ready() -> void:
	add_to_group("enemies")


func _process(delta: float) -> void:
	if not active:
		active = game.is_near_screen(position, 50.0) and position.y < game.cam_y - 150.0 + 60.0
		if not active:
			return

	position.y += SPEED * delta
	if position.y > game.cam_y + 230.0:
		queue_free()      # drove off the bottom of the screen
		return

	if _flash > 0.0:
		_flash -= delta
		modulate = Color(2, 2, 2) if _flash > 0.0 else Color.WHITE

	_fire_timer -= delta
	if _fire_timer <= 0.0 and game.jeep.alive:
		var to_jeep: Vector2 = game.jeep.position - position
		if to_jeep.y > 20.0 and to_jeep.length() < 260.0:
			_fire_timer = 1.7
			game.spawn_bullet(position + Vector2(0, 12), to_jeep, 105.0, "enemy", 3.0)
	queue_redraw()


func hit(dmg: int) -> void:
	if dead:
		return
	hp -= dmg
	if hp <= 0:
		dead = true
		game.enemy_died(self)
		queue_free()
	else:
		_flash = 0.07


func _draw() -> void:
	Util.shadow(self, Vector2(2, 3), 12.0, 13.0, 0.3)
	draw_texture_rect(TEX, Rect2(-14, -14, 28, 28), false)
