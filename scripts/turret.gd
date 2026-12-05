extends Node2D
## A fixed gun emplacement that tracks the jeep and fires bursts. kind "boss" makes the big fortress gun.

const Util = preload("res://scripts/util.gd")
const TURRET_TEX := preload("res://assets/sprites/turret.png")       # 40x40 px -> 20x20 units
const BOSS_TEX := preload("res://assets/sprites/boss.png")           # 80x80 px -> 40x40 units
const TURRET_GUN := preload("res://assets/sprites/turret_gun.png")   # 44x16 px, pivot (10,8)
const BOSS_GUN := preload("res://assets/sprites/boss_gun.png")       # 84x28 px, pivot (20,14)

var game
var kind := "turret"
var hp := 3
var max_hp := 3
var radius := 8.0
var score_value := 300
var active := false
var dead := false

var _tex: Texture2D
var _barrel_len := 16.0
var _barrel_width := 3.0
var _interval := 2.0
var _burst_count := 3
var _burst_gap := 0.14
var _bullet_speed := 100.0
var _range := 280.0
var _fan := 1                 # bullets per shot (boss fires a fan)

var _aim := PI / 2.0
var _cooldown := 1.0
var _burst_left := 0
var _burst_timer := 0.0
var _flash := 0.0


## Call before add_child().
func setup(turret_kind: String) -> void:
	kind = turret_kind
	if kind == "boss":
		hp = 40
		max_hp = 40
		radius = 19.0
		score_value = 5000
		_tex = BOSS_TEX
		_barrel_len = 31.0
		_barrel_width = 6.0
		_interval = 1.6
		_burst_count = 2
		_burst_gap = 0.35
		_bullet_speed = 95.0
		_range = 400.0
		_fan = 5
	else:
		_tex = TURRET_TEX


func _ready() -> void:
	add_to_group("enemies")


func _process(delta: float) -> void:
	active = game.is_near_screen(position, 10.0)
	if not active or dead:
		return

	if _flash > 0.0:
		_flash -= delta
		modulate = Color(2, 2, 2) if _flash > 0.0 else Color.WHITE

	if game.jeep.alive:
		var to_jeep: Vector2 = game.jeep.position - position
		var want := to_jeep.angle()
		_aim += clampf(angle_difference(_aim, want), -3.0 * delta, 3.0 * delta)

		var enraged := kind == "boss" and hp <= max_hp / 2
		if _burst_left > 0:
			_burst_timer -= delta
			if _burst_timer <= 0.0:
				_fire()
				_burst_left -= 1
				_burst_timer = _burst_gap
		else:
			_cooldown -= delta
			if _cooldown <= 0.0 and to_jeep.length() < _range:
				_burst_left = _burst_count
				_burst_timer = 0.0
				_cooldown = _interval * (0.65 if enraged else 1.0)
	queue_redraw()


func _fire() -> void:
	var fan := _fan + (2 if kind == "boss" and hp <= max_hp / 2 else 0)
	for i in fan:
		var a := _aim + (float(i) - float(fan - 1) / 2.0) * 0.24
		var dir := Vector2.from_angle(a)
		game.spawn_bullet(position + dir * _barrel_len, dir, _bullet_speed, "enemy", 4.0)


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
	var boss_kind := kind == "boss"
	var half := 20.0 if boss_kind else 10.0
	Util.shadow(self, Vector2(3, 4), half * 1.05, half * 0.95, 0.32)
	draw_texture_rect(_tex, Rect2(-half, -half, half * 2.0, half * 2.0), false)
	draw_set_transform(Vector2.ZERO, _aim, Vector2.ONE)
	if boss_kind:
		draw_texture_rect(BOSS_GUN, Rect2(-10, -7, 42, 14), false)
	else:
		draw_texture_rect(TURRET_GUN, Rect2(-5, -4, 22, 8), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
