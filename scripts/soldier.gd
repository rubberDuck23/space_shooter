extends Node2D
## An enemy foot soldier: runs at the jeep, keeps his distance and takes pot shots.

const FRAMES := [
	preload("res://assets/sprites/soldier_0.png"),
	preload("res://assets/sprites/soldier_1.png"),
]

const SPEED := 30.0

var game
var kind := "soldier"
var hp := 1
var radius := 4.0
var score_value := 100
var active := false
var dead := false
var _fire_timer := randf_range(0.8, 2.0)
var _strafe := 1.0 if randf() < 0.5 else -1.0
var _anim := randf() * 2.0
var _flash := 0.0


func _ready() -> void:
	add_to_group("enemies")


func _process(delta: float) -> void:
	active = game.is_near_screen(position, 8.0)
	if not active or dead:
		return

	_anim += delta
	if _flash > 0.0:
		_flash -= delta
		modulate = Color(2, 2, 2) if _flash > 0.0 else Color.WHITE

	if game.jeep.alive:
		var to_jeep: Vector2 = game.jeep.position - position
		var dist := to_jeep.length()
		var vel := Vector2.ZERO
		if dist > 110.0:
			vel = to_jeep / dist * SPEED
		elif dist < 60.0:
			vel = -to_jeep / dist * SPEED * 0.8
		else:
			vel = to_jeep.orthogonal() / dist * SPEED * 0.6 * _strafe
		position += vel * delta
		position = game.level.push_out(position, radius)

		_fire_timer -= delta
		if _fire_timer <= 0.0 and dist < 240.0:
			_fire_timer = randf_range(1.4, 2.6)
			game.spawn_bullet(position, to_jeep, 95.0, "enemy", 3.0)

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
	var tex: Texture2D = FRAMES[int(_anim * 5.0) % 2]
	draw_texture(tex, Vector2(-4, -4))
