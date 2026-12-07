# Space Dogs: Design Document

Status: Draft 2 (2026-12-06)

## Pitch
A neon vector arcade shooter. You fly a scrappy dog pilot's starfighter against the **Feline Fleet**,
an armada of cat warships that has stolen every bone in the galaxy. Enemies fly in, form up, then
break off and dive at you. Fight through 5 stages, each ending in a boss, and get the bones back.

Feel: fast, loud, juicy. Every shot, hit and explosion gets particles, flashes and sound. Screen shake
and hit-stop on big moments.

## Core loop
1. A stage starts and shows a title banner.
2. Waves of enemies fly in along curved paths and lock into a formation at the top of the screen.
3. Enemies leave the formation in ones and twos to dive, shoot, and loop back.
4. Clear 4 waves, get a "WARNING" alert, and fight the boss.
5. On the stage-clear tally you score bonuses, then the next stage starts.
6. Beat the stage 5 boss for the victory screen. Lose all 3 lives for game over.

## Controls
| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move | WASD / arrow keys | Left stick / D-pad |
| Fire (hold) | Space / J | A / right trigger |
| Bark Bomb | Shift / K | B / left trigger |
| Pause | Esc / P | Start |
| Menu confirm / back | Enter / Esc | A / B |

- The ship moves freely in the bottom 40% of the screen.
- Holding fire auto-fires. There is no penalty for holding it.

## The hero: Commander Ace Barkley
The dog commander who pilots the ship, and the face of the game.

- **Look:** a square-jawed German Shepherd in a sleek space-hero flight suit: navy and silver armour
  plates, glowing cyan seams, a high collar, and a Space Dogs bone emblem on the chest. One ear stands
  up and one is notched from an old battle, and there's a small scar over his left eye.
- **Gear:** a glass bubble helmet tucked under one arm, a gold-trimmed visor pushed up on his forehead,
  a red scarf streaming behind him, and a blaster on his hip.
- **Pose:** standing tall with his chest out and a confident half-grin showing one fang. Lit from
  behind with a rim light so he stands out against the stars.
- **Drawn in code** in the same neon vector style as the rest of the game, at portrait size.
- **Animated:** the scarf ripples, he breathes, blinks and twitches an ear, and a light glints across
  his visor every few seconds.
- **Where he appears:**
  - Main menu: full figure, beside the title.
  - Stage banners: a portrait comms window with a one-liner ("Those cats took our bones. Let's get them
    back!").
  - HUD: a small portrait that reacts, grinning on a Hot Dog Cannon pickup, wincing when hit, and
    shouting on a boss warning.
  - Game over: he salutes. Victory: he holds up the Golden Bone.

## The player ship: the Good Boy
- **Health bar:** 100 HP. Bullets do 10 to 15 damage, and a diving enemy that rams you does 25.
- **Invulnerability:** 1 s of flashing after each hit.
- **3 lives, each with a full health bar.** When the bar empties you lose a life: the ship explodes and
  respawns with a full bar and 3 s of invulnerability. Lose all 3 lives and it's game over.
- Health comes back from Bone pickups and +30 HP after each boss. Extra lives at 50,000 and 150,000
  points (max 5).
- Losing a life keeps your upgrades but resets the combo multiplier.
- **Bark Bomb:** You start with 1 bomb (max 3). It clears enemy bullets and hits every enemy on screen for
  heavy damage.
- **Base weapon:** a twin blaster, 2 parallel shots, 6 per second.

## Upgrades
When an enemy is destroyed it has a chance to drop a pickup (base 8%, higher for tougher enemies).
Bosses always drop 2. Pickups drift down slowly, so you have to fly to them.

| Upgrade | Effect | Duration |
| --- | --- | --- |
| **Hot Dog Cannon** | You fire **hot dogs**: big spinning sausages in buns that **pierce** through every enemy in their path and burst into a **mustard splash** on the last hit, damaging enemies nearby. Each one does 3× damage and leaves a trail of steam and mustard drops. Good for punching through a formation. | 15 s |
| **Spread Shot** | 5-way fan. | 15 s |
| **Rapid Fire** | Double fire rate. | 15 s |
| **Pup Wingman** | A small drone pup that flies beside you and copies your shots. | 20 s |
| **Shield** | Bubble that absorbs one hit. | Until hit |
| **Bone** | Restore 25 HP. | Instant |
| **Bark Bomb** | +1 bomb. | Instant |

- Weapon upgrades stack: Hot Dog Cannon plus Spread Shot fires a fan of 5 hot dogs. Picking up the
  same upgrade again refreshes its timer.
- The HUD shows each active upgrade as an icon with a shrinking timer ring.

## Enemies: the Feline Fleet
| Enemy | Behaviour | HP | Points (formation / diving) |
| --- | --- | --- | --- |
| **Kitten Drone** | Basic. Dives in a swoop and fires 1 shot. | 1 | 50 / 100 |
| **Tabby Striker** | Dives in a loop and fires 3-shot bursts. | 2 | 80 / 160 |
| **Yarn Bomber** | Slow. Drops yarn balls that burst into 6 bullets. | 4 | 150 / 300 |
| **Laser Lynx** | Stops, charges a beam (with a visible warning line), and fires straight down. | 3 | 200 / 400 |
| **Sphynx Guard** | Has a front shield, so you hit it from the side or when it turns. Appears in stage 3 onward. | 5 | 300 / 600 |
| **Hairball Mine** | Drifts down and pops into a ring of bullets when shot or after 4 s. | 1 | 30 |

- Enemies are worth double points while they are diving.
- New enemy types appear stage by stage, and each stage makes enemies dive more often and shoot faster.

## Stages and bosses
Each stage has 4 waves and a boss, takes roughly 3 to 4 minutes, and has its own background colours.

| # | Stage | Look | New enemy | Boss |
| --- | --- | --- | --- | --- |
| 1 | **Moon Park** | Blue and white, cratered moon below | Kitten Drone, Tabby Striker | **Big Tom**: a giant cat-head warship. Paw swipes across the screen, spread shots. |
| 2 | **Asteroid Yard** | Purple and orange, drifting rocks | Yarn Bomber | **The Yarn Queen**: spins out yarn-ball spirals; her arms can be shot off. |
| 3 | **Litter Nebula** | Green and teal haze | Laser Lynx, Sphynx Guard | **Scratch Post Fortress**: a rotating tower with 4 turrets that you destroy one by one. |
| 4 | **Catnip Storm** | Magenta, lightning flashes | Hairball Mine | **Twin Siamese**: two mirrored ships. Kill one and the other goes berserk. |
| 5 | **The Mothership** | Red and black, inside the fleet flagship | All | **Emperor Whiskers**: 3 phases, with a pattern change and new attack at each health third. |

- Every boss has a big health bar along the top with its name.
- **Boss intro:** music cuts, "WARNING" flashes, the boss enters, its name card appears, then the
  pre-fight comms conversation plays (see below) and the boss music kicks in.
- **Boss death:** slow motion, a chain of explosions, a screen flash, and a shower of points.

## Boss comms: pre-fight conversation
Before every boss fight, the two pilots trade words over an incoming comms channel.

- **Layout:** comms panels slide in at the bottom of the screen. **Ace's portrait is on the left** in
  a cyan frame, and **the boss's portrait is on the right** in a red frame. The boss portrait shows the
  cat pilot inside the boss ship, with the ship's silhouette behind them.
- **Speaker:** whoever is talking has a lit-up portrait with a bit of bounce (the mouth flaps and the
  eyes move). The other portrait dims. The speaker's name is shown above the text.
- **Text:** types out letter by letter with a short synth "voice" blip per letter. Each speaker's blip
  has its own pitch: low and gruff for Ace, high and sneering for the cats. The panels have a little
  static and scan-line flicker.
- **Flow:** the boss holds position and nothing fires during the talk. Fire advances to the next line
  (or finishes the current one instantly), and Pause skips the whole conversation. The panels close,
  the boss roars, and the fight starts.
- **Mid-fight barks:** short one-liners in a single small panel, with no pause. They happen when the
  boss changes phase, when it's nearly dead, and when Ace loses a life ("I'm not done yet!").
- **Boss portraits** (drawn in code like everything else):

| Boss | Pilot | Look |
| --- | --- | --- |
| Big Tom | **Big Tom** | Huge orange tomcat, eye patch, chewed ear |
| The Yarn Queen | **Queen Purrcilla** | White Persian, jewelled crown, yarn tangled in her fur |
| Scratch Post Fortress | **Sergeant Clawson** | Grey tabby, buzz cut, cigar-shaped catnip stick |
| Twin Siamese | **Pix and Purr** | Two Siamese cats sharing one split portrait, finishing each other's sentences |
| Emperor Whiskers | **Emperor Whiskers** | Black cat on a throne, enormous white whiskers, cape and monocle |

### Scripts (first draft)
**Stage 1: Big Tom**
> **BIG TOM:** Well, well. A little puppy, a long way from his kennel.
> **ACE:** Big Tom. Hand over the bones and nobody gets a bath.
> **BIG TOM:** Ha! These bones belong to the Feline Fleet now. Come and fetch them!
> **ACE:** Fetch? Oh, I'm GREAT at fetch.

**Stage 2: The Yarn Queen**
> **PURRCILLA:** You dare enter my royal space? Uncivilised mutt.
> **ACE:** Your Majesty. You've got something stuck in your fur.
> **PURRCILLA:** That is DESIGNER YARN! Guards, shred him!
> **ACE:** Guess I struck a nerve.

**Stage 3: Scratch Post Fortress**
> **CLAWSON:** Attention, dog! This fortress has never fallen. NEVER!
> **ACE:** Sergeant, it's a scratching post with guns.
> **CLAWSON:** A scratching post with VERY BIG guns! All turrets, open fire!

**Stage 4: Twin Siamese**
> **PIX:** Look, Purr, it's the dog...
> **PURR:** ...the one who beat Clawson.
> **PIX & PURR:** We'll do this together.
> **ACE:** Two cats, one dog. Sounds fair to me.

**Stage 5: Emperor Whiskers**
> **WHISKERS:** So, Commander Barkley. You chewed through my entire fleet.
> **ACE:** It's over, Whiskers. Every bone goes home.
> **WHISKERS:** You will find, dog, that I have nine lives. And I have used NONE of them.
> **ACE:** Then I'll just have to be nine times better. Good Boy, full power!

**Mid-fight barks (examples):** "You'll pay for that, mutt!" / "Impossible! A DOG?!" / "Hot dogs?
HOT DOGS?!" (the boss is hit by the Hot Dog Cannon) / "That all you've got, kitty?" (Ace).

## Scoring
- Enemy points as in the table above (doubled while diving).
- **Combo multiplier:** kills in quick succession build a multiplier from x1 to x8. It resets 2 s after
  the last kill, or when you get hit.
- **Stage clear tally:** accuracy bonus, no-damage bonus (10,000), and a time bonus on the boss.
- **Boss kill:** 5,000 × stage number.
- **High scores:** the top 10, saved locally, with 3-letter initials entered arcade-style.

## Screens and UI
- **Boot:** a short "Space Dogs" logo animation that you can skip.
- **Main menu:** Commander Ace Barkley stands tall on the left third, scarf blowing, beside a big
  neon "SPACE DOGS" title. Behind them is a scrolling starfield, with his ship parked on a launch pad
  and enemies doing demo dives in the distance. The menu sits under the title.
  - Start Game
  - High Scores
  - Options: music volume, SFX volume, screen shake on/off, fullscreen
  - Quit
- **HUD:** health bar (bottom left, flashes red when low), lives as little dog-head icons, score and
  multiplier (top), stage and wave number, bomb count, Ace's reaction portrait, and active upgrade
  icons with timers.
- **Stage banner:** "STAGE 2: ASTEROID YARD" slides in and out.
- **Pause:** Resume / Options / Quit to Menu. The game dims behind it.
- **Stage clear:** the bonus tally counts up with sound ticks.
- **Game over:** the ship explodes, slow motion, "GAME OVER" slams in, then the final score, initials
  entry if it's a high score, and Retry / Main Menu.
- **Victory:** the cats flee, the bones rain down, credits roll, then the final score and initials entry.

## Art direction: neon vector
- Everything is drawn in code from polygons and lines with `_draw()`, so there are no image files.
  The result is crisp at any resolution.
- Bright outlines on dark space, with Godot's 2D glow (HDR plus `WorldEnvironment` glow) for the neon
  bloom.
- Each stage has its own palette (see Stages). Player shots are cyan, enemy shots magenta/red, and hot
  dogs are drawn in warm tan and red with a yellow mustard squiggle.
- Three-layer parallax starfield, plus background shapes for each stage.
- Juice: hit flash (the enemy turns white for 1 frame), particle bursts, debris shards, floating score
  numbers, screen shake, hit-stop on boss hits, and a chromatic flash on bombs.
- **Resolution:** 1920×1080 landscape base, scaled to fit. The window opens at 1600×900 and can be
  resized or made fullscreen.

## Audio: original, made in code
- A small synthesizer script (square, saw, triangle and noise waves, envelopes, simple echo) renders
  the music and sound effects to `.wav` files with a headless tool. The songs are written as note data
  in GDScript. Everything is original.
- **Music:**
  - Title theme (catchy and heroic)
  - Stage theme A (stages 1 and 2) and stage theme B (stages 3 and 4)
  - Final stage theme
  - Boss theme
  - Stage-clear jingle, game over jingle, victory theme
- **Sound effects:** shoot, hot dog launch (a cartoony "thwomp") and mustard splat, hit, small and big
  explosions, pickup, power-up, player hit, low-health beep, bomb, boss warning siren, comms voice
  blips, menu move and confirm, and score tick.
- Music crossfades between screens, and the music ducks briefly on bombs and boss death.

## Technical plan (follows `D:\royal-git\dev-standards\godot`)
```
space-dogs/
    godot/                  project.godot
        boot/               master scene: boots everything, owns screen changes
        data/               .tres game data + Resource classes
            enemies/        one EnemyData .tres per enemy
            upgrades/       one UpgradeData .tres per upgrade
            stages/         one StageData .tres per stage (waves, palette, boss)
            enums/enums.gd
        entities/           player, one script + scene per enemy, per boss, bullets, pickups
        ui/                 menus, HUD, screens
        audio/              synth, song scripts, rendered .wav
        tools/              launch.gd, audio render tool, cheats
        tests/              headless checks and scenarios
    docs/                   this document
```
- **Logger:** `yotes_log.gd`. No `print()`.
- **Code style:** fully typed. No `await`, no `Timer` nodes. State lives in enums plus `match` in the
  update loops. Input is polled.
- **Data:** `EnemyData` (hp, points, speed, drop chance), `UpgradeData` (duration, values) and
  `StageData` (waves, palette, music, boss) are `.tres` files loaded by a `GameData` autoload. Behaviour
  stays in each entity's script.
- **Boss comms:** each conversation is a cutscene script (`extends Cutscene`, an `enum Step` driven
  from `_process`), as in `architecture/cutscenes.md`. Dialogue text lives in the translation CSV by
  id (`boss.big_tom.intro.1`), never inline. The cutscene sweep test plays every boss intro at high
  timescale.
- **Determinism:** one seeded `Rng` autoload drives spawns, drops and dives, so any run can be replayed
  from its seed.
- **Cheats** (debug builds only): `stage <n>`, `boss`, `god`, `give <upgrade>`, `seed <n>`,
  `timescale <x>`, plus launch flags such as `-- --stage 3 --boss`.
- **Tests (headless, exit non-zero on failure):**
  - Data check: every id and reference resolves.
  - Smoke tests: each enemy and boss spawns, takes damage and dies cleanly.
  - Autopilot: a bot that dodges and fires by pressing the real input actions plays every stage in god
    mode at high timescale. It fails on errors, soft-locks, or a stage that never ends.
  - Shots: a windowed screenshot of each stage and boss, for review.

## Build milestones
The build order and every task are tracked in [`../TASKS.md`](../TASKS.md).

## Decisions
- Hot dog bullets (Hot Dog Cannon upgrade).
- Dogs vs cats.
- 3 lives, each with a health bar.
- Landscape.
- Commander Ace Barkley, the dog pilot, is shown on the main menu.
- Each boss fight opens with a comms conversation between Ace and the boss's cat pilot, with both
  portraits on screen.
