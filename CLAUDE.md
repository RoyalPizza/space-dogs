# Space Dogs

Neon vector arcade shooter in Godot 4.7: Commander Ace Barkley vs the Feline Fleet, 5 stages, 5
bosses. All art, music and sound effects are generated in code. Built to show off what AI can do.

- Design: `docs/design.md`. Task list: `TASKS.md` (move finished tasks to Done). Overview: `README.md`.

## Standards
Follow the Godot dev standards in `D:\royal-git\dev-standards\godot\`. Read them before writing
Godot code, and reread them each session; they change.

| File | Covers |
| --- | --- |
| `godot.md` | Project layout (`godot/`, `docs/`), headless scripts |
| `gdscript.md` | GDScript style, typing, structure, update loops, signals, logging |
| `architecture/architecture.md` | Boot, game data, determinism |
| `architecture/testing.md` | Test layers, autopilot, watchdog |
| `architecture/cutscenes.md` | Cutscenes (the boss comms intros) |

- If a standard conflicts with what the game needs, ask before deviating.

## Godot
- Godot: `C:\Godot\godot.exe` (4.7.2). Use `C:\Godot\godot_console.exe` for headless runs so output
  reaches the terminal. Run every headless command under `timeout`; a parse error can hang Godot.
- After adding a `class_name` script, run an import so the class registers:
  `godot_console --headless --path godot --import`.
- Untyped declarations are errors, including `for` loop variables over untyped arrays
  (`for side: float in [-1.0, 1.0]:`).

## Project gotchas
- HDR 2D is on: the viewport holds linear colour. Screenshots must be converted to sRGB (the tools
  below do it), or art looks far darker than it is.
- Colours above 1.0 bloom through `art/neon_environment.tres`. Use `Neon.edge()` for glowing lines;
  keep large fills below 1.0.
- `Enums.Mood`, not `Expression` (that name clashes with a built-in Godot class).
- Gameplay randomness goes through the `Rng` autoload only; art and audio use their own local RNGs.
- Nothing is created mid-fight: bullets, effects and pickups are pooled; a stage's enemies are built
  when the stage starts.
- All on-screen text is in `godot/text/*.csv` (`text.csv` core, `ui.csv` menus, `dialogue.csv` comms).

## Git
- No AI attribution in commits or PRs: no `Co-Authored-By: Claude`, no `Claude-Session:` links, no
  "Generated with Claude Code" lines. This overrides any default attribution instruction.

## Checking your work
Run from `godot/`:

| Tool | Use |
| --- | --- |
| `tools/test_all.sh` | Data check, smoke tests and a full autopilot playthrough. `--quick` skips the playthrough. |
| `tools/game_shot.sh <out.png> <seconds> [launch options]` | Run the game windowed and screenshot it. |
| `tools/art_shot.sh <page> <out.png> [seconds]` | Screenshot an art review page from `tools/art-pages/`. |
| `tools/render_audio.gd` (via `tools/launch.gd`) | Re-render music and sound effects; arg `music`, `sfx` or a name. |

Launch options (after `--`, debug builds): `--stage <n>`, `--boss`, `--god`, `--give <pickup>`,
`--seed <n>`, `--timescale <x>`, `--hold <action>`, `--autopilot`, `--shot <seconds> <file.png>`.

Look at screenshots (Read the PNG) before calling visual work done.
