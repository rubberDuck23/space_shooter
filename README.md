# Space Shooter

A bare-bones Asteroids-style game for Godot 4 (4.2 or newer; 4.3+ recommended for integer scaling).

## Run it
Open Godot, click **Import**, pick `project.godot` in this folder, then press **F5**.

## Controls
| Action | Keys |
| --- | --- |
| Rotate | Left / Right  or  A / D |
| Thrust | Up  or  W |
| Shoot | Space |
| Restart (after game over) | Enter  or  R |
| Toggle fullscreen | F11 |
| Toggle music | M |

## Display
- Base resolution: **640x360** (16:9), ready for pixel art.
- Scales by whole numbers: 2x = 720p, 3x = 1080p, 4x = 1440p, 6x = 4K.
- Stretch mode `viewport`, aspect `keep`, scale mode `integer`, nearest-neighbour texture filtering.
- While developing, the window opens at 1280x720 (`window_*_override` in `project.godot`).

## Layout
- `main.tscn` - the only scene; just holds the main script.
- `scripts/main.gd` - game controller: input, spawning, collisions, score, lives, waves, HUD.
- `scripts/player.gd` - ship movement, shooting, respawn.
- `scripts/asteroid.gd` - asteroid shape, drift, sizes (large -> medium -> small).
- `scripts/bullet.gd` - projectile.
- `scripts/explosion.gd` - plays an explosion sprite-sheet animation when an asteroid is destroyed.
- `scripts/audio.gd` - plays music, looping engine sound and one-shot sound effects.
- `scripts/util.gd` - screen wrap helper.
- `assets/sprites/` - pixel-art ship, engine flame and asteroid sprites.
- `assets/audio/` - chiptune music loop and sound effects (WAV).

Everything is drawn with code (no art assets) and collisions are simple circle checks,
so it is easy to swap in sprites, sounds and Area2D collisions later.
