# LPC player sprite slot

Export your generated character from the Universal LPC Spritesheet Character Generator and place the files here.

Recommended files:

- `player_sheet.png`: the generated spritesheet.
- `player_sheet.json`: the generator JSON export, so the character can be recreated later.
- `credits.txt` or `credits.csv`: the credits/license export for the exact selected parts.

Save the generated PNG as `player_sheet.png` in this folder. The `Visual` node in `scenes/player.tscn` loads that file automatically when it exists. If the file is missing or not a standard LPC sheet, the game shows the built-in fallback player instead of leaving the player invisible.

The runtime animation node expects the standard Universal LPC sheet layout:

- 13 columns
- 21 rows
- 64x64 cells
- rows for spellcast, thrust, walk, slash, shoot, and hurt

The project now builds Godot `SpriteFrames` at runtime from this sheet, similar in spirit to the Godot LPCAnimatedSprite2D addon linked from the generator repository.

Weapon behavior is configured on the root `Player` node:

- `weapon_type = SWORD`: slash animation with short melee hitbox.
- `weapon_type = STAFF`: spellcast animation with magic projectile.
- `weapon_type = MAGIC`: spellcast animation with magic projectile.
