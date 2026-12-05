# Jeep Raid

A top-down jeep shooter in the spirit of the NES classic *Jackal*, for Godot 4.3+ (made with 4.5).
Fight your way up a scrolling stage, rescue prisoners of war and destroy the fortress boss.

## Run it
Open Godot, click **Import**, pick `project.godot` in this folder, then press **F5**.

## Controls
This is a twin-stick shooter: you drive with one hand and aim a rotating gun turret with the other.

| Action | Xbox controller | Keyboard + mouse |
| --- | --- | --- |
| Drive (8 directions) | Left stick or D-pad | WASD |
| Aim the turret (any angle) | Right stick | Arrow keys, or move the mouse |
| Machine gun | Right trigger (or right bumper) | Space or left click |
| Grenade (thrown where the turret points) | Left trigger (or left bumper) | X or right click |
| Restart after game over / stage clear | Start | Enter or R |
| Toggle fullscreen | Back (View) | F11 |
| Toggle music | Y | M |

The turret keeps pointing where you last aimed, and a small crosshair shows where you are aiming.
Any gamepad Godot recognises as a standard controller should work the same way.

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
- `scripts/jeep.gd` - the player's jeep: driving, turret aiming (stick, keys or mouse), firing.
- `scripts/soldier.gd`, `turret.gd` (also the boss), `truck.gd`, `pow.gd` - the actors.
- `scripts/bullet.gd`, `grenade.gd`, `explosion.gd` - projectiles and effects.
- `scripts/audio.gd` - music and sound effects.
- `assets/sprites/`, `assets/audio/` - generated pixel art, tiles, music and sound effects.

## Leftovers from the old Asteroids version
`scripts/player.gd`, `scripts/asteroid.gd` and the `ship`, `flame_*` and `asteroid_*` sprites are no longer used
and can be deleted. The Asteroids-era sound effects `sfx_thrust.wav` and `music_main.wav` are unused too.
