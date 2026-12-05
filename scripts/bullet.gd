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
	draw_set_transform(Vector2.ZERO, velocity.angle(), Vector2.ONE)
	if faction == "player":
		draw_line(Vector2(-7, 0), Vector2(1, 0), Color(1.0, 0.7, 0.2, 0.35), 3.2)
		draw_line(Vector2(-5, 0), Vector2(1.5, 0), Color(1.0, 0.95, 0.6), 1.5)
		draw_circle(Vector2(1.2, 0), 1.2, Color.WHITE)
	else:
		draw_circle(Vector2.ZERO, 3.6, Color(1.0, 0.15, 0.1, 0.30))
		draw_circle(Vector2.ZERO, 2.3, Color(0.95, 0.2, 0.15))
		draw_circle(Vector2.ZERO, 1.1, Color(1.0, 0.92, 0.82))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
