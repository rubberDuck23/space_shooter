extends Node2D
## The stage: terrain drawing, solid obstacles (buildings, walls, water) and where everything is placed.
## World coordinates: x 0..640, y 0 (top, the boss) .. 3400 (bottom, where you start).

const W := 640.0
const H := 3400.0
const ROAD_X := 288.0
const ROAD_W := 64.0

const SP := "res://assets/sprites/"
const GRASS := preload("res://assets/sprites/ground_grass.png")
const ROAD_MAIN := preload("res://assets/sprites/road_main.png")
const ROAD_CROSS := preload("res://assets/sprites/road_cross.png")
const WATER := preload("res://assets/sprites/water.png")
const BANK := preload("res://assets/sprites/bank.png")
const BRIDGE := preload("res://assets/sprites/bridge.png")
const WALL_H := preload("res://assets/sprites/wall_h.png")
const WALL_V := preload("res://assets/sprites/wall_v.png")
const FLAG := preload("res://assets/sprites/flag.png")

# All art is drawn at 2x resolution (2 px per world unit) and scaled by 0.5 when drawn.
const PATCHES := [
	preload("res://assets/sprites/patch_dark.png"),
	preload("res://assets/sprites/patch_dry.png"),
	preload("res://assets/sprites/patch_mud.png"),
]
const SAND_TEX := [
	preload("res://assets/sprites/sand_0.png"),
	preload("res://assets/sprites/sand_1.png"),
	preload("res://assets/sprites/sand_2.png"),
]
const CRATERS := [
	preload("res://assets/sprites/crater_0.png"),
	preload("res://assets/sprites/crater_1.png"),
	preload("res://assets/sprites/crater_2.png"),
]
const ROCKS := [
	preload("res://assets/sprites/rock_0.png"), preload("res://assets/sprites/rock_1.png"),
	preload("res://assets/sprites/rock_2.png"), preload("res://assets/sprites/rock_3.png"),
]
const TUFTS := [
	preload("res://assets/sprites/tuft_0.png"), preload("res://assets/sprites/tuft_1.png"),
	preload("res://assets/sprites/tuft_2.png"),
]
const BUSH_TEX := [
	preload("res://assets/sprites/bush_0.png"), preload("res://assets/sprites/bush_1.png"),
	preload("res://assets/sprites/bush_2.png"),
]
const TREE_TEX := [
	preload("res://assets/sprites/tree_0.png"), preload("res://assets/sprites/tree_1.png"),
	preload("res://assets/sprites/tree_2.png"),
]
# Buildings: [variant][state] with state 0 = intact, 1 = damaged, 2 = rubble
const BUILDINGS := {
	"s": [
		[preload("res://assets/sprites/building_s_0_intact.png"), preload("res://assets/sprites/building_s_0_damaged.png"), preload("res://assets/sprites/building_s_0_rubble.png")],
		[preload("res://assets/sprites/building_s_1_intact.png"), preload("res://assets/sprites/building_s_1_damaged.png"), preload("res://assets/sprites/building_s_1_rubble.png")],
	],
	"l": [
		[preload("res://assets/sprites/building_l_0_intact.png"), preload("res://assets/sprites/building_l_0_damaged.png"), preload("res://assets/sprites/building_l_0_rubble.png")],
		[preload("res://assets/sprites/building_l_1_intact.png"), preload("res://assets/sprites/building_l_1_damaged.png"), preload("res://assets/sprites/building_l_1_rubble.png")],
	],
}

# Each solid: {rect: Rect2, kind: "building" | "wall", hp: int, pows: int, alive: bool}
var solids: Array = []
var roads: Array = []
var sands: Array = []
var waters: Array = []
var bridges: Array = []
var bushes: Array = []               # {tex, pos}
var ground_decor: Array = []         # {tex, pos} drawn on the ground, under everything
var props: Array = []                # {tex, pos} rocks, tufts and bushes
var trees: Array = []                # {tex, pos} canopies drawn above units
var canopy: Node2D

var turret_spawns: Array = []
var boss_spawn := Vector2(320, 150)
var soldier_spawns: Array = []
var truck_spawns: Array = []
var pow_spawns: Array = []


func _init() -> void:
	_build()
	canopy = Node2D.new()
	canopy.z_index = 5
	canopy.modulate = Color(1, 1, 1, 0.93)
	canopy.draw.connect(_draw_canopy)
	add_child(canopy)


func _ready() -> void:
	queue_redraw()
	canopy.queue_redraw()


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
	_wall(150, 2900 - 32, 90, 12)
	_wall(400, 2900 - 32, 90, 12)
	_wall(0, 2480, 120, 12)
	_wall(520, 2480, 120, 12)

	# --- Section B: beyond the river (y 1700..2300)
	_building(60, 2120, 48, 32, 1)
	_building(530, 2060, 48, 32, 1)
	_building(40, 1800, 64, 40, 0)
	_building(540, 1780, 64, 40, 1)
	_wall(200, 2100, 60, 12)
	_wall(380, 2100, 60, 12)
	_wall(150, 1900, 12, 60)
	_wall(480, 1900, 12, 60)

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

	_scatter(rng)


func _near_road(p: Vector2, margin: float) -> bool:
	if Rect2(ROAD_X - margin, 0, ROAD_W + margin * 2.0, H).has_point(p):
		return true
	for r in roads:
		if (r as Rect2).grow(margin).has_point(p):
			return true
	return false


func _near_spawn(p: Vector2, dist: float) -> bool:
	for list in [turret_spawns, truck_spawns, pow_spawns, soldier_spawns]:
		for v in list:
			if p.distance_to(v) < dist:
				return true
	return p.distance_to(boss_spawn) < dist + 20.0


## Purely visual scenery (none of it is solid). Uses its own RNG so gameplay placement never changes.
func _scatter(_unused: RandomNumberGenerator) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in 46:
		var p := Vector2(rng.randf_range(0, W), rng.randf_range(0, H))
		ground_decor.append({"tex": PATCHES[rng.randi() % PATCHES.size()], "pos": p})
	for i in 26:
		var p := Vector2(ROAD_X + rng.randf_range(-70.0, ROAD_W + 70.0), rng.randf_range(80.0, H - 80.0))
		if is_free(p, 14.0) and not (p.x > ROAD_X + 6 and p.x < ROAD_X + ROAD_W - 6 and rng.randf() < 0.5):
			ground_decor.append({"tex": CRATERS[rng.randi() % CRATERS.size()], "pos": p})
	for i in 150:
		var p := Vector2(rng.randf_range(6.0, W - 6.0), rng.randf_range(20.0, H - 20.0))
		if is_free(p, 4.0):
			props.append({"tex": TUFTS[rng.randi() % TUFTS.size()], "pos": p})
	for i in 70:
		var p := Vector2(rng.randf_range(10.0, W - 10.0), rng.randf_range(30.0, H - 30.0))
		if is_free(p, 8.0) and not _near_road(p, 8.0):
			props.append({"tex": ROCKS[rng.randi() % ROCKS.size()], "pos": p})
	for i in 90:
		var p := Vector2(rng.randf_range(12.0, W - 12.0), rng.randf_range(40.0, H - 40.0))
		if is_free(p, 12.0) and not _near_road(p, 12.0):
			bushes.append({"tex": BUSH_TEX[rng.randi() % BUSH_TEX.size()], "pos": p})
	var tries := 0
	while trees.size() < 44 and tries < 600:
		tries += 1
		var p := Vector2(rng.randf_range(16.0, W - 16.0), rng.randf_range(60.0, H - 60.0))
		if is_free(p, 26.0) and not _near_road(p, 30.0) and not _near_spawn(p, 40.0):
			trees.append({"tex": TREE_TEX[rng.randi() % TREE_TEX.size()], "pos": p})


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
	var hurt := false
	for s in solids:
		if s.kind != "building" or not s.alive:
			continue
		var rect: Rect2 = s.rect
		var closest := Vector2(clampf(pos.x, rect.position.x, rect.end.x), clampf(pos.y, rect.position.y, rect.end.y))
		if pos.distance_to(closest) <= radius:
			hurt = true
			s.hp -= dmg
			if s.hp <= 0:
				s.alive = false
				destroyed.append(s)
	if hurt:
		queue_redraw()
	return destroyed


# ---------------------------------------------------------------- drawing

func _building_tex(s: Dictionary) -> Texture2D:
	var r: Rect2 = s.rect
	var key := "l" if r.size.x > 56.0 else "s"
	var variant := int(r.position.x / 16.0 + r.position.y / 8.0) % 2
	var state := 2 if not s.alive else (0 if s.hp >= 3 else 1)
	return BUILDINGS[key][variant][state]


func _draw() -> void:
	# Everything below is authored at 2 px per unit, so draw it at half scale.
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.5, 0.5))
	draw_texture_rect(GRASS, Rect2(0, 0, W * 2.0, H * 2.0), true)
	for d in ground_decor:
		var t: Texture2D = d.tex
		draw_texture(t, (d.pos as Vector2) * 2.0 - t.get_size() / 2.0)
	for r in sands:
		var rr: Rect2 = r
		draw_texture_rect(SAND_TEX[int(rr.position.x + rr.position.y) % 3], Rect2(rr.position * 2.0 - Vector2(24, 24), rr.size * 2.0 + Vector2(48, 48)), false)
	# roads (the first one is the long main road, the rest cross it)
	for i in roads.size():
		var rr: Rect2 = roads[i]
		draw_texture_rect(ROAD_MAIN if i == 0 else ROAD_CROSS, Rect2(rr.position * 2.0, rr.size * 2.0), true)
	for r in waters:
		var rr: Rect2 = r
		draw_texture_rect(WATER, Rect2(rr.position * 2.0, rr.size * 2.0), true)
	for r in waters:
		var rr: Rect2 = r
		draw_texture_rect(BANK, Rect2(rr.position.x * 2.0, rr.position.y * 2.0 - 12.0, rr.size.x * 2.0, 24.0), true)
	for r in waters:      # south bank: same strip, flipped
		var rr: Rect2 = r
		draw_set_transform(Vector2(0, rr.end.y), 0.0, Vector2(0.5, -0.5))
		draw_texture_rect(BANK, Rect2(rr.position.x * 2.0, -12.0, rr.size.x * 2.0, 24.0), true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.5, 0.5))
	for r in bridges:
		var rr: Rect2 = r
		draw_texture(BRIDGE, rr.position * 2.0)
	for p in props:
		var t: Texture2D = p.tex
		draw_texture(t, (p.pos as Vector2) * 2.0 - t.get_size() / 2.0)
	for b in bushes:
		var t: Texture2D = b.tex
		draw_texture(t, (b.pos as Vector2) * 2.0 - t.get_size() / 2.0)
	for s in solids:
		var rect: Rect2 = s.rect
		if s.kind == "wall":
			var horizontal := rect.size.x >= rect.size.y
			draw_rect(Rect2(rect.position * 2.0 + Vector2(5, 5), rect.size * 2.0), Color(0, 0, 0, 0.30))
			draw_texture_rect(WALL_H if horizontal else WALL_V, Rect2(rect.position * 2.0, rect.size * 2.0), true)
		else:
			draw_texture(_building_tex(s), rect.position * 2.0)
			if s.alive and s.pows > 0:
				draw_texture(FLAG, Vector2(rect.end.x * 2.0 - 16.0, rect.position.y * 2.0 + 6.0) - Vector2(4, 29))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_canopy() -> void:
	canopy.draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.5, 0.5))
	for t in trees:
		var tex: Texture2D = t.tex
		canopy.draw_texture(tex, (t.pos as Vector2) * 2.0 - Vector2(38, 38))
