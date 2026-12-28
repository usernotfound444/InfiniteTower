# Architecture

main.gd owns the run state, UI, profile, active chunks, score and mist. TowerPlayer is a CharacterBody2D driven at 60 physics ticks per second. TowerMotion stores per-character parameters. TowerGenerator produces deterministic routes. TowerPlatform owns collision and timed behavior. TowerEncounter implements hazards, enemies and guardians. wall.gd supplies solid climbable columns.

World coordinates are rebased in 2400-pixel increments. The integer chunk index preserves absolute height and the seed. Only the nearby chunk window is retained. Drawing uses nearest-neighbor viewport scaling and original pixel primitives.

The local JSON profile is versioned. Writes use a temporary file and retain a backup. The game validates the version and falls back to the backup when parsing fails. Active runs are not saved.
