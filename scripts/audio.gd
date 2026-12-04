extends Node
## Plays the music and sound effects. Created by main.gd.
##   play_sfx("shoot")   - one-shot effect (up to 8 can overlap)
##   set_thrust(true)    - engine rumble loop
##   start_music() / stop_music() / toggle_music()

const MUSIC := preload("res://assets/audio/music_main.wav")
const THRUST := preload("res://assets/audio/sfx_thrust.wav")

const SFX := {
	"shoot": preload("res://assets/audio/sfx_shoot.wav"),
	"explode_l": preload("res://assets/audio/sfx_explode_l.wav"),
	"explode_m": preload("res://assets/audio/sfx_explode_m.wav"),
	"explode_s": preload("res://assets/audio/sfx_explode_s.wav"),
	"player_die": preload("res://assets/audio/sfx_player_die.wav"),
	"respawn": preload("res://assets/audio/sfx_respawn.wav"),
	"wave": preload("res://assets/audio/sfx_wave.wav"),
	"game_over": preload("res://assets/audio/sfx_game_over.wav"),
}

# Per-effect volume in dB (0 = full volume)
const SFX_VOLUME_DB := {
	"shoot": -12.0,
	"explode_l": -5.0,
	"explode_m": -6.0,
	"explode_s": -8.0,
	"player_die": -3.0,
	"respawn": -9.0,
	"wave": -8.0,
	"game_over": -4.0,
}

const MUSIC_VOLUME_DB := -10.0
const THRUST_VOLUME_DB := -18.0
const POOL_SIZE := 8

var _music: AudioStreamPlayer
var _thrust: AudioStreamPlayer
var _pool: Array = []
var _next := 0
var _music_enabled := true


func _ready() -> void:
	_music = _make_loop_player(MUSIC, MUSIC_VOLUME_DB)
	_thrust = _make_loop_player(THRUST, THRUST_VOLUME_DB)
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)


func _make_loop_player(stream: AudioStream, volume_db: float) -> AudioStreamPlayer:
	var looped = stream.duplicate()
	if looped is AudioStreamWAV:
		var bytes_per_frame := 2 * (2 if looped.stereo else 1)   # 16-bit samples
		looped.loop_mode = AudioStreamWAV.LOOP_FORWARD
		looped.loop_begin = 0
		looped.loop_end = looped.data.size() / bytes_per_frame
	var player := AudioStreamPlayer.new()
	player.stream = looped
	player.volume_db = volume_db
	add_child(player)
	return player


func play_sfx(sfx_name: String, pitch_jitter: float = 0.0) -> void:
	var p: AudioStreamPlayer = _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = SFX[sfx_name]
	p.volume_db = SFX_VOLUME_DB.get(sfx_name, -6.0)
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()


func set_thrust(on: bool) -> void:
	if on and not _thrust.playing:
		_thrust.play()
	elif not on and _thrust.playing:
		_thrust.stop()


func start_music() -> void:
	if _music_enabled:
		_music.play()


func stop_music() -> void:
	_music.stop()


func toggle_music() -> void:
	_music_enabled = not _music_enabled
	if _music_enabled:
		_music.play()
	else:
		_music.stop()
