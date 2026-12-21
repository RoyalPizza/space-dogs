# Space Dogs

![Space Dogs title screen](docs/images/title_screen.jpg)

A neon vector arcade shooter made with Godot 4.7. The Feline Fleet has stolen every bone in the
galaxy. Commander Ace Barkley and his starfighter, the Good Boy, are going to get them back.

Enemies swoop in, lock into formation, then break off and dive at you. Fight through 5 stages, each
ending in a boss with its own cat pilot, who trades insults with Ace over comms before the fight.

Every piece of art, every music track and every sound effect is generated in code: there are no
image or audio files made by hand. The game was designed and built with AI (Claude Code).

## Screenshots

| | |
| --- | --- |
| ![Litter Nebula, stage 3](docs/images/litter_nebula.jpg) | ![Hot Dog Cannon with Spread Shot](docs/images/hot_dog_cannon.jpg) |
| Stage 3, Litter Nebula | The Hot Dog Cannon, with Spread Shot and a Pup Wingman |
| ![Boss comms with Big Tom](docs/images/boss_comms.jpg) | ![Emperor Whiskers, the final boss](docs/images/emperor_whiskers.jpg) |
| Boss comms: Big Tom picks a fight | Emperor Whiskers, the final boss |

## Playing

You need [Godot 4.7](https://godotengine.org/download). The launchers expect it at
`C:\Godot\godot.exe`; edit the `GODOT` line in them if yours is elsewhere.

- **Windows:** double-click `play.bat`. The first launch builds Godot's import cache, which takes a
  few seconds.
- **Anywhere:** open `godot/project.godot` in the Godot editor and press F5. Or from a terminal:
  `godot --headless --path godot --import` once, then `godot --path godot`.

`sound-test.bat` opens a jukebox with a button for every music track and sound effect.

### Controls

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move | WASD or arrow keys | Left stick or D-pad |
| Fire (hold) | Space or J | A or right trigger |
| Bark Bomb | Shift or K | B or left trigger |
| Pause, or skip a boss conversation | Esc or P | Start |

## The game

- **5 stages, 4 waves each, then a boss.** Enemies fly in, form up, dive, and take potshots from
  the formation. Each stage is faster and meaner than the last.
- **3 lives, each with a health bar.** Extra lives at 50,000 and 150,000 points.
- **Combo multiplier** up to x8 for quick kills; enemies are worth double while diving.
- **Bark Bomb:** clears every enemy bullet and blasts everything on screen.
- **Stage tally** with accuracy, boss time and no-damage bonuses, and a top-10 high score table
  with arcade initials.

| Stage | Look | New enemies | Boss |
| --- | --- | --- | --- |
| 1. Moon Park | A cratered moon with a dog park on it | Kitten Drone, Tabby Striker | Big Tom |
| 2. Asteroid Yard | Purple and orange rocks | Yarn Bomber | The Yarn Queen (Queen Purrcilla) |
| 3. Litter Nebula | Green and teal haze | Laser Lynx, Sphynx Guard | Scratch Post Fortress (Sergeant Clawson) |
| 4. Catnip Storm | Magenta clouds and lightning | Hairball Mine | Twin Siamese (Pix and Purr) |
| 5. The Mothership | Inside the Feline Fleet flagship | All of them | Emperor Whiskers |

### Upgrades

Enemies sometimes drop upgrades. Fly into them to collect them.

| Upgrade | Effect |
| --- | --- |
| Hot Dog Cannon | Fire spinning hot dogs that pierce enemies and burst into a mustard splash |
| Spread Shot | 5-way fan |
| Rapid Fire | Double fire rate |
| Pup Wingman | A drone pup that flies beside you and fires with you |
| Shield | Absorbs one hit |
| Bone | Restores health |
| Bark Bomb | One more bomb |

Weapon upgrades stack: Hot Dog Cannon plus Spread Shot fires a fan of 5 hot dogs.

## Status

The whole game is playable from the splash screen to the victory credits, and the tests pass.
Balance has only been tuned by the autopilot so far, and there is no export build yet: you need
Godot installed to play. Open issues are in [docs/handoff.md](docs/handoff.md) and
[TASKS.md](TASKS.md).

## Development

The design is in [docs/design.md](docs/design.md) and the task list in [TASKS.md](TASKS.md).
The code follows a set of Godot coding standards described in [CLAUDE.md](CLAUDE.md).

### Launch options

Debug builds take options after `--`, for example `godot --path godot -- --stage 3 --boss --god`.

| Option | Does |
| --- | --- |
| `--stage <n>` | Start on stage n, skipping the menu |
| `--skip-menu` | Skip the menus and start stage 1 |
| `--boss` | Skip straight to the stage's boss |
| `--god` | Can't take damage |
| `--give <pickup>` | Start with an upgrade (`hot_dog_cannon`, `spread_shot`, `rapid_fire`, `pup_wingman`, `shield`) |
| `--seed <n>` | Fix the random seed so a run repeats exactly |
| `--timescale <x>` | Speed the game up or slow it down |
| `--autopilot` | A bot plays the game through real input |
| `--hold <action>` | Hold an input action down (e.g. `fire`) |
| `--mute-music` | Mute the music, keep sound effects (for video capture) |
| `--shot <seconds> <file.png>` | Save a screenshot after some seconds, then quit |

### Tests

From `godot/`, run `tools/test_all.sh` (Git Bash or any POSIX shell). It runs:

- **Data check:** every enemy, upgrade, stage and boss resource loads, and every path and text key
  it names exists.
- **Smoke tests:** every enemy and boss spawns, fights, takes damage and dies cleanly; the player
  fires, gets hit, respawns and bombs; every upgrade applies and expires.
- **Autopilot playthrough:** a bot plays all 5 stages at high speed and must reach the victory
  screen without errors or soft-locks.

Results go to `build/test_results/`. `--quick` skips the playthrough.

### Art and audio

- **Art** is drawn in GDScript with polygons and lines (`godot/art/`, helpers in `neon.gd`), with
  Godot's 2D glow for the neon bloom. Review pages in `godot/tools/art-pages/` lay pieces out for
  screenshots: `tools/art_shot.sh <page> <out.png>`.
- **Music and sound effects** come from a small synthesizer written in GDScript
  (`godot/audio/synth/`). Songs are note data in `godot/audio/songs/`. After changing one, re-render
  with `godot --headless --path godot -s res://tools/launch.gd -- res://tools/render_audio.gd`.

### Layout

```
docs/                design document and README images
godot/               the Godot project
    art/             all art, drawn in code
    audio/           synth, song scripts, rendered music and sound effects
    boot/            master scene: switches screens with fades
    core/            autoloads (Rng, GameData, Save, Audio, Cheats) and shared classes
    cutscenes/       boss comms conversations
    data/            game data as .tres: enemies, upgrades, stages, bosses
    entities/        player, enemies, bosses
    game/            the game screen: stage director, formation, bullets, effects, pickups
    tests/           data check, smoke tests, autopilot
    text/            all on-screen text, as translation CSVs
    tools/           launch, render, screenshot and sound test tools
    ui/              menus, HUD, comms panels and screens
play.bat             start the game
sound-test.bat       open the jukebox
```
