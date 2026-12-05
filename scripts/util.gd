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


## Soft elliptical drop shadow, drawn in the node's local space (call from _draw, before the sprite).
static func shadow(node: CanvasItem, center: Vector2, rx: float, ry: float, alpha: float = 0.3) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * float(i) / 20.0
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	node.draw_colored_polygon(pts, Color(0, 0, 0, alpha))
