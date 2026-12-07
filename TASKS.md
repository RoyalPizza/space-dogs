# Space Dogs Tasks
Design: [docs/design.md](docs/design.md). Standards: `D:\royal-git\dev-standards\godot`.
oyal-git\dev-standards\godot`.
oyal-gitdev-standardsgodot`.
When a task is done, move it to the Done section at the bottom.

## Next
- human playtest and balance pass: stage length, enemy fire rates, boss HP, drop rates
- performance check: steady 60 fps with full formations and Hot Dog Cannon + Spread Shot
- Windows export build so the friend can run it without Godot
- big bosses (Emperor Whiskers, Twin Siamese, Fortress bunker) poke past the top of the screen; decide if that's fine
- menu buttons play the move sound when a screen first focuses its first button

## Done
- design document (`docs/design.md`)
- Godot project skeleton: folders, `project.godot`, launch.gd, logger, enums, glow environment
- art tools: `Neon` drawing helpers, `tools/art_shot.sh` screenshot renderer, review pages in `tools/art-pages/`
- art: player ship, all 6 enemies, all bullets and effects, 7 pickups, Pup Wingman, HUD icons
- art: all 5 bosses with damage, flash and per-boss states
- art: Commander Ace (full figure in 3 poses, portrait with 5 moods), logo
- art: 5 cat pilot portraits with all 7 moods
- art: starfield and 5 stage backdrops
- audio: synth (`audio/synth/`), render tool (`tools/render_audio.gd`)
- audio: 8 music tracks (`audio/music/`), 23 sound effects (`audio/sfx/`)
- game: boot/screens, input map, autoloads (Rng, GameData, Save, Audio, Cheats), data for all enemies/upgrades/stages/bosses
- game: player (movement, twin blaster, health, 3 lives, Bark Bomb), all 7 upgrades incl. Hot Dog Cannon with mustard splash
- game: formation, entry paths, dives, formation potshots, 6 enemy behaviours, 4 waves per stage for 5 stages
- game: 5 boss fights with phases, parts and barks
- game: boss comms cutscenes and mid-fight barks
- game: HUD, splash, main menu with Ace, options, pause, high scores, game over with initials, victory and credits
- game: scoring, combo multiplier, extra lives, stage tally, hit-stop, slow motion, screen shake
- tests: data check, smoke tests, autopilot playthrough (`godot/tools/test_all.sh`)
