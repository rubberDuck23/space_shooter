extends RefCounted
## Small shared helpers. Use via: const Util = preload("res://scripts/util.gd")


## Wraps a position around the screen edges (the classic Asteroids "torus" world).
static func wrap(pos: Vector2, size: Vector2, margin: float = 0.0) -> Vector2:
	var p := pos
	if p.x < -margin:
		p.x = size.x + margin
	elif p.x > size.x + margin:
		p.x = -margin
	if p.y < -margin:
		p.y = size.y + margin
	elif p.y > size.y + margin:
		p.y = -margin
	return p
