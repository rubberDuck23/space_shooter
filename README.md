# Jeep Raid

A top-down jeep shooter in the spirit of the NES classic *Jackal*, for Godot 4.3+ (made with 4.5).
Fight your way up a scrolling stage, rescue prisoners of war and destroy the fortress boss.

## Run it
Open Godot, click **Import**, pick `project.godot` in this folder, then press **F5**.

## Controls
| Action | Keyboard | Xbox controller |
| --- | --- | --- |
| Drive (8 directions) | Arrow keys or WASD | Left stick or D-pad |
| Machine gun (always fires straight up the screen) | Space or Z | A, right trigger or right bumper |
| Grenade (lobbed the way the jeep is pointing; blast hurts enemies and buildings) | X or C | X, B, left trigger or left bumper |
| Restart after game over / stage clear | Enter or R | Start |
| Toggle fullscreen | F11 | Back (View) |
| Toggle music | M | Y |

Any gamepad Godot recognises as a standard controller should work the same way. Plug it in before starting the game, or just press a button.

## How to play
- You have 5 lives. One enemy bullet destroys the jeep; you respawn with a short spell of protection.
- Grenades blow up buildings (two hits each). Some buildings hide prisoners: drive close to a POW and he runs to your jeep.
- Soldiers can be shot or run over. Turrets take 3 hits (or one grenade). Trucks charge down the road: do not ram them.
- Each rescued POW is worth 500 points, plus 1000 more per POW when the stage is cleared. Beat the boss at the top of the map to win.

## Display
Base resolution 640x360 (16:9), integer-scaled for pixel art: 3x = 1080p, 4x = 1440p, 6x = 4K.

## Layout
- `main.tscn` - the only scene; it just holds `scripts/main.gd`.
- `scripts/main.gd` - game controller: input, camera scroll, collisions, score, lives, HUD, win/lose.
- `scripts/level.gd` - the stage: terrain drawing, buildings/walls/water, and where every enemy and POW starts. Edit the lists in `_build()` to change the map.
- `scripts/jeep.gd` - the player's jeep.
- `scripts/soldier.gd`, `turret.gd` (also the boss), `truck.gd`, `pow.gd` - the actors.
- `scripts/bullet.gd`, `grenade.gd`, `explosion.gd` - projectiles and effects.
- `scripts/audio.gd` - music and sound effects.
- `assets/sprites/`, `assets/audio/` - generated pixel art, tiles, music and sound effects.

## Leftovers from the old Asteroids version
`scripts/player.gd`, `scripts/asteroid.gd` and the `ship`, `flame_*` and `asteroid_*` sprites are no longer used
and can be deleted. The Asteroids-era sound effects `sfx_thrust.wav` and `music_main.wav` are unused too.
