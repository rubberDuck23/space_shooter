extends Node2D
## The stage: terrain drawing, solid obstacles (buildings, walls, water) and where everything is placed.
## World coordinates: x 0..640, y 0 (top, the boss) .. 3400 (bottom, where you start).

const W := 640.0
const H := 3400.0
const ROAD_X := 288.0
const ROAD_W := 64.0

const T_GRASS := preload("res://assets/sprites/tile_grass.png")
const T_DIRT := preload("res://assets/sprites/tile_dirt.png")
const T_SAND := preload("res://assets/sprites/tile_sand.png")
const T_WATER := preload("res://assets/sprites/tile_water.png")
const T_ROOF := preload("res://assets/sprites/tile_roof.png")
const T_WALL := preload("res://assets/sprites/tile_wall.png")
const T_RUBBLE := preload("res://assets/sprites/tile_rubble.png")
const T_PLANK := preload("res://assets/sprites/tile_plank.png")
const BUSH := preload("res://assets/sprites/bush.png")

# Each solid: {rect: Rect2, kind: "building" | "wall", hp: int, pows: int, alive: bool}
var solids: Array = []
var roads: Array = []
var sands: Array = []
var waters: Array = []
var bridges: Array = []
var bushes: Array = []

var turret_spawns: Array = []
var boss_spawn := Vector2(320, 150)
var soldier_spawns: Array = []
var truck_spawns: Array = []
var pow_spawns: Array = []


func _init() -> void:
	_build()


func _ready() -> void:
	queue_redraw()


# ---------------------------------------------------------------- layout

func _building(x: float, y: float, w: float, h: float, pows: int = 0) -> void:
	solids.append({"rect": Rect2(x, y, w, h), "kind": "building", "hp": 3, "pows": pows, "alive": true})


func _wall(x: float, y: float, w: float, h: float) -> void:
	solids.append({"rect": Rect2(x, y, w, h), "kind": "wall", "hp": 0, "pows": 0, "alive": true})


func _build() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20240607

	# Roads: one long road up the middle plus three crossing roads
	roads.append(Rect2(ROAD_X, 0, ROAD_W, H))
	for y in [2900.0, 2000.0, 1300.0]:
		roads.append(Rect2(0, y, W, 36))

	sands = [
		Rect2(0, 3150, 150, 120), Rect2(500, 3100, 140, 150),
		Rect2(30, 1650, 200, 130), Rect2(420, 1600, 210, 120),
		Rect2(0, 700, 160, 150), Rect2(480, 640, 160, 130),
	]

	# River crossed by a bridge on the main road
	waters.append(Rect2(0, 2320, ROAD_X, 80))
	waters.append(Rect2(ROAD_X + ROAD_W, 2320, W - ROAD_X - ROAD_W, 80))
	bridges.append(Rect2(ROAD_X, 2320, ROAD_W, 80))

	# --- Section A: outpost (y 2450..3150)
	_building(60, 3050, 48, 32, 1)
	_building(500, 3000, 48, 32, 0)
	_building(80, 2790, 64, 40, 1)
	_building(480, 2770, 64, 40, 1)
	_building(120, 2600, 48, 32, 0)
	_building(460, 2560, 48, 32, 1)
	_wall(150, 2900 - 30, 90, 10)
	_wall(400, 2900 - 30, 90, 10)
	_wall(0, 2480, 120, 10)
	_wall(520, 2480, 120, 10)

	# --- Section B: beyond the river (y 1700..2300)
	_building(60, 2120, 48, 32, 1)
	_building(530, 2060, 48, 32, 1)
	_building(40, 1800, 64, 40, 0)
	_building(540, 1780, 64, 40, 1)
	_wall(200, 2100, 60, 10)
	_wall(380, 2100, 60, 10)
	_wall(150, 1900, 10, 60)
	_wall(480, 1900, 10, 60)

	# --- Section C: the fortress compound (y 900..1500), gate on the road
	_wall(0, 1500, ROAD_X, 12)
	_wall(ROAD_X + ROAD_W, 1500, W - ROAD_X - ROAD_W, 12)
	_wall(0, 900, ROAD_X, 12)
	_wall(ROAD_X + ROAD_W, 900, W - ROAD_X - ROAD_W, 12)
	_building(60, 1200, 64, 40, 1)
	_building(500, 1200, 64, 40, 2)
	_building(140, 1010, 48, 32, 1)
	_building(450, 1030, 48, 32, 0)
	_building(60, 1370, 48, 32, 1)
	_building(540, 1390, 48, 32, 0)

	# --- Boss yard (y 100..500)
	_wall(0, 500, ROAD_X, 12)
	_wall(ROAD_X + ROAD_W, 500, W - ROAD_X - ROAD_W, 12)
	_building(60, 330, 64, 40, 1)
	_building(520, 330, 64, 40, 1)

	turret_spawns = [
		Vector2(120, 2200), Vector2(520, 2190), Vector2(210, 1960), Vector2(430, 1950),
		Vector2(100, 1110), Vector2(540, 1110), Vector2(210, 1300), Vector2(430, 1290),
		Vector2(140, 210), Vector2(500, 210), Vector2(220, 420), Vector2(420, 420),
	]
	boss_spawn = Vector2(320, 140)

	truck_spawns = [
		Vector2(304, 2850), Vector2(336, 2640), Vector2(304, 2180), Vector2(336, 1760),
		Vector2(304, 1620), Vector2(336, 1180), Vector2(304, 780),
	]

	pow_spawns = [
		Vector2(200, 3200), Vector2(450, 2950), Vector2(150, 2250), Vector2(500, 1900),
		Vector2(120, 1700), Vector2(560, 1450),
	]

	# Foot soldiers scattered along the stage
	var y := 3250.0
	while y > 560.0:
		var n := 1 if rng.randf() < 0.6 else 2
		for i in n:
			var p := Vector2(rng.randf_range(24.0, W - 24.0), y + rng.randf_range(-20.0, 20.0))
			if is_free(p, 12.0):
				soldier_spawns.append(p)
		y -= rng.randf_range(60.0, 95.0)

	# Decorative bushes (not solid)
	for i in 70:
		var p := Vector2(rng.randf_range(12.0, W - 12.0), rng.randf_range(40.0, H - 40.0))
		if is_free(p, 10.0) and not Rect2(ROAD_X - 10, 0, ROAD_W + 20, H).has_point(p):
			bushes.append(p)


# ---------------------------------------------------------------- queries

## True when p is not inside any obstacle (grown by margin).
func is_free(p: Vector2, margin: float = 0.0) -> bool:
	for s in solids:
		if (s.rect as Rect2).grow(margin).has_point(p):
			return false
	for w in waters:
		if (w as Rect2).grow(margin).has_point(p):
			return false
	return true


## Pushes a circle (pos, r) out of every solid thing: buildings, walls and water.
func push_out(pos: Vector2, r: float) -> Vector2:
	var p := pos
	for iteration in 2:
		for s in solids:
			if s.alive:
				p = _push_from_rect(p, r, s.rect)
		for w in waters:
			p = _push_from_rect(p, r, w)
	return p


func _push_from_rect(p: Vector2, r: float, rect: Rect2) -> Vector2:
	if p.y < rect.position.y - r or p.y > rect.end.y + r:
		return p
	if p.x < rect.position.x - r or p.x > rect.end.x + r:
		return p
	var closest := Vector2(clampf(p.x, rect.position.x, rect.end.x), clampf(p.y, rect.position.y, rect.end.y))
	var d := p - closest
	var dist := d.length()
	if dist >= r:
		return p
	if dist > 0.001:
		return p + d / dist * (r - dist)
	# centre is inside the rect: leave through the nearest side
	var left := p.x - rect.position.x
	var right := rect.end.x - p.x
	var up := p.y - rect.position.y
	var down := rect.end.y - p.y
	var m := minf(minf(left, right), minf(up, down))
	if m == left:
		return Vector2(rect.position.x - r, p.y)
	if m == right:
		return Vector2(rect.end.x + r, p.y)
	if m == up:
		return Vector2(p.x, rect.position.y - r)
	return Vector2(p.x, rect.end.y + r)


## Bullets stop at buildings and walls (but fly over water).
func blocks_point(p: Vector2) -> bool:
	for s in solids:
		if s.alive and (s.rect as Rect2).has_point(p):
			return true
	return false


## Explosion damage to buildings. Returns the solids that were destroyed.
func damage_buildings(pos: Vector2, radius: float, dmg: int) -> Array:
	var destroyed: Array = []
	for s in solids:
		if s.kind != "building" or not s.alive:
			continue
		var rect: Rect2 = s.rect
		var closest := Vector2(clampf(pos.x, rect.position.x, rect.end.x), clampf(pos.y, rect.position.y, rect.end.y))
		if pos.distance_to(closest) <= radius:
			s.hp -= dmg
			if s.hp <= 0:
				s.alive = false
				destroyed.append(s)
	if not destroyed.is_empty():
		queue_redraw()
	return destroyed


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	draw_texture_rect(T_GRASS, Rect2(0, 0, W, H), true)
	for r in sands:
		draw_texture_rect(T_SAND, r, true)
	for r in roads:
		draw_texture_rect(T_DIRT, r, true)
	for r in waters:
		draw_texture_rect(T_WATER, r, true)
		draw_rect(r, Color(0, 0, 0, 0.25), false, 1.0)
	for r in bridges:
		draw_texture_rect(T_PLANK, r, true)
		draw_rect(r, Color(0.2, 0.12, 0.05), false, 1.0)
	for b in bushes:
		draw_texture(BUSH, b - Vector2(6, 6))
	for s in solids:
		var rect: Rect2 = s.rect
		if s.kind == "wall":
			draw_texture_rect(T_WALL, rect, true)
			draw_rect(rect, Color(0.1, 0.09, 0.08), false, 1.0)
		elif s.alive:
			draw_texture_rect(T_ROOF, rect, true)
			draw_rect(Rect2(rect.position.x, rect.end.y - 3, rect.size.x, 3), Color(0, 0, 0, 0.25))
			draw_rect(rect, Color(0.2, 0.1, 0.08), false, 1.0)
		else:
			draw_texture_rect(T_RUBBLE, rect, true)
