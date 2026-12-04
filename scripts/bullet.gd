extends Node2D
## A bullet. faction is "player" or "enemy". It dies on its own after `life` seconds.

var velocity := Vector2.ZERO
var faction := "player"
var damage := 1
var radius := 2.0
var dead := false
var _life := 1.0


func launch(pos: Vector2, dir: Vector2, speed: float, fac: String, life: float = 1.0) -> void:
	position = pos
	velocity = dir.normalized() * speed
	faction = fac
	_life = life


func _process(delta: float) -> void:
	position += velocity * delta
	_life -= delta
	if _life <= 0.0:
		kill()


func kill() -> void:
	if dead:
		return
	dead = true
	queue_free()


func _draw() -> void:
	if faction == "player":
		draw_rect(Rect2(-1, -1, 2, 2), Color(1.0, 0.95, 0.55))
	else:
		draw_rect(Rect2(-2, -2, 4, 4), Color(0.9, 0.2, 0.18))
		draw_rect(Rect2(-1, -1, 2, 2), Color(1.0, 0.9, 0.8))
