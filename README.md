# Space Shooter

A bare-bones Asteroids-style game for Godot 4 (4.2 or newer).

## Run it
Open Godot, click **Import**, pick `project.godot` in this folder, then press **F5**.

## Controls
| Action | Keys |
| --- | --- |
| Rotate | Left / Right  or  A / D |
| Thrust | Up  or  W |
| Shoot | Space |
| Restart (after game over) | Enter  or  R |

## Layout
- `main.tscn` – the only scene; just holds the main script.
- `scripts/main.gd` – game controller: input, spawning, collisions, score, lives, waves, HUD.
- `scripts/player.gd` – ship movement, shooting, respawn.
- `scripts/asteroid.gd` – asteroid shape, drift, sizes (large -> medium -> small).
- `scripts/bullet.gd` – projectile.
- `scripts/util.gd` – screen wrap helper.

Everything is drawn with code (no art assets) and collisions are simple circle checks,
so it is easy to swap in sprites, sounds and Area2D collisions later.
