# Handoff (2026-12-07)

State of Space Dogs at the end of the first build session, for whoever picks it up next.
Read `CLAUDE.md` first (project rules and tools), then `TASKS.md`.

## Where it stands
- The whole game is built and playable from splash screen to victory credits: 5 stages, 20 waves,
  6 enemy types, 5 boss fights with comms intros and barks, 7 upgrades, HUD, menus, options, pause,
  game over with high-score initials, and victory credits.
- All art and audio are generated in code. Music and sound effects are rendered to WAV by
  `godot/tools/render_audio.gd`; the WAVs are committed.
- Tests pass (`godot/tools/test_all.sh`): data check (241 checks), smoke tests (60), and a full
  autopilot playthrough of all 5 stages to victory.
- Repo: https://github.com/RoyalPizza/space-dogs (`main`). It was moved here from
  `D:\local-git\tim\space-dogs`; nothing refers to the old path.

## Fixed in the last session (from the user's playtest)
- Ace's left boot on the title screen was drawn backwards; both boots redrawn.
- Enemies barely shot in Moon Park; formation enemies now take aimed potshots
  (`StageData.formation_fire_interval`, 1.1 s in stage 1 down to 0.6 s in stage 5).
- Boss comms box: removed the scan lines and static over the text, made the panel opaque, and kept
  the hologram effect on the portraits only.
- Pause didn't freeze the game: the boot scene runs always (for fades) and the screens inherited
  it. The `Screens` holder in `boot/boot.tscn` is now pausable.
- Scratch Post Fortress turrets were nearly unhittable; the tower no longer absorbs shots.
- The boss warning now cuts the music and plays the siren.

## Unverified or open
- **Pause:** fixed in code and the game runs cleanly, but nobody has watched a real pause yet
  (tests can't press pause). Check that Esc mid-wave freezes everything and Esc/Resume unpauses.
- **Possible crash:** the user asked whether the game crashed. Two runs both ended with exit
  code 0 and no errors or crash report, which looks like a normal close. Unconfirmed. If it
  happens again, run it with `godot_console --path godot > run.log 2>&1` to capture the output.
- **Balance:** tuned by the autopilot only (god mode). Needs a human pass on stage length, fire
  rates, boss HP and drop rates.
- The biggest bosses (Emperor Whiskers, Twin Siamese, Fortress bunker) poke past the top of the
  screen. Probably fine, not decided.
- Menu buttons play the move sound when a screen first focuses its first button.
- Not done yet: a 60 fps check in the busiest moments, and a Windows export build so the game runs
  without Godot installed.

## Working notes
- The user reviews visuals from screenshots, so look at your own shots before calling anything
  done: `godot/tools/game_shot.sh <out.png> <seconds> [launch options]` and
  `godot/tools/art_shot.sh <page> <out.png>`.
- HDR 2D is on. Screenshots must be converted from linear colour; both tools do this.
- Untyped declarations are errors, including `for` loop variables over untyped arrays.
- After adding a `class_name` script, run `godot_console --headless --path godot --import`.
- Shared files touched by many systems: `game/game.gd`, `game/stage_director.gd`,
  `entities/enemies/enemy.gd`, `entities/bosses/boss.gd`, `data/enums/enums.gd`.
