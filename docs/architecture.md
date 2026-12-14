# Game architecture

Strategic Type Defense is a single-player typing game. The pawn stays in place while enemies descend with a word above them. Type a word into the HUD and press Space or Enter to fire. Target selection happens when you submit the word, so you can edit it freely as enemies move.

## Scenes and ownership

| Scene or resource | Responsibility |
| --- | --- |
| [Main Menu](../menu/main_menu.tscn) | Project entry point with a scrolling starfield. **Endless** opens the scored survival run. The **Start** button for the starter level is hidden. |
| [Game](../game/game.tscn) | Composes the level, HUD, and pause menu. Routes submitted words, plays shot sounds, and owns recovery charges, bullet time, and run transitions. |
| [Endless Game](../game/endless_game.tscn) | Configures the shared Game scene with the Endless level, scoring rules, and breach limit. |
| [Starter Level](../levels/starter_level.tscn) and [Endless Level](../levels/endless_level.tscn) | Share the playfield and shot resolution. Endless inherits the starter layout and supplies its own wave generator. |
| [Starfield](../levels/starfield.gd) | Draws a fixed pool of dots at two scroll speeds in the title screen and during a run. Dots wrap outside the viewport, and the pool is freed with its scene. |
| [Wave Runner](../levels/wave_runner.gd) | Plays wave-relative spawn cues, waits for active enemies to resolve, and starts the next authored or generated wave. |
| [Wave Spawner](../levels/wave_spawner.tscn) | Instantiates enemies at the requested lane and assigns words. The level supplies the enemy scene, enemy container, and word bank. |
| [Wave Definition](../levels/wave_definition.gd) and [Spawn Cue](../levels/spawn_cue.gd) | Shared data for authored and generated waves. A wave is a list of timed cues. |
| [Wave Generator](../levels/wave_generator.gd) | Builds follow-up wave definitions with gradually larger groups and longer words, within the spawner's active enemy cap. |
| [Enemy](../enemies/enemy.tscn) and [Enemy Explosion](../enemies/EnemyExplosion.tscn) | The enemy owns its word, movement, and base score. The explosion plays the flash and debris when a hit destroys the enemy. |
| [Score Tracker](../game/score_tracker.gd) | Owns points, kills, streaks, and recent hit history for one scored run. |
| [Player Controller](../player/player_controller.tscn) and [Player Pawn](../player/player_pawn.tscn) | The controller chooses the beam endpoint after the level resolves the shot. The stationary pawn draws and fades the beam. |
| [HUD](../ui/hud.tscn) | Owns the typing field and displays recovery charges, shot feedback, breaches, and the Endless score and summary. |
| [Pause Menu](../ui/pause_menu.tscn) | Listens for the `pause` input action while the run is paused and offers Resume and Back to Menu. |
| [Event Bus](../autoload/event_bus.gd) | Autoload that publishes `run_started` and `run_left` for listeners outside the Game scene. |

## Firing and breaches

1. The HUD routes Enter and Space to the same submit handler. An empty submission does nothing. A nonempty submission clears the field and emits `word_submitted` with the lowercased word.
2. Game plays the firing sound and forwards the word to the level. The level matches the entire word against active enemies. A hit draws a beam to the enemy and makes it inactive immediately. The ship and word fade while the explosion animation and debris play. The enemy is freed when both effects finish. A miss draws a beam straight up. Game plays the destruction or miss sound and sends the result to the HUD, which briefly shows `HIT` beside the typing field or a large `MISS` at screen center.
3. An enemy that reaches the defense line emits `breached` and is removed. The spawner forwards the signal to the level, which increments its total and emits `breaches_changed`. Game updates the HUD. The starter level continues after breaches. Endless stops the level and disables typing at its breach limit, then shows a summary with **Retry** and **Back to Menu**. Neither button starts focused, so firing input cannot activate it as the summary appears.

## Pausing a run

Escape and the **Pause (Esc)** button both open the pause menu. Game pauses the scene tree so enemy movement, wave timing, score timing, and the starfield stop together. Escape or **Resume** restores typing focus and keeps the word in progress. **Back to Menu** leaves the run and clears the tree pause before the title screen opens.

## Bullet time

Press **Tab** during a run to spend a recovery charge. Game starts with one charge and can hold two. Each use slows the simulation to 40% for three real seconds and lowers gameplay SFX playback speed. Further presses during the effect leave the timer and charge count unchanged. The countdown freezes while paused. Shot feedback and the active-target WPM clock use real seconds. Game restores normal speed when the countdown expires, the run ends, or the scene exits. The Game scene exposes these tuning values in the Inspector.

Each generated wave schedules one [recovery pickup](../enemies/recovery_pickup.tscn) alongside a random spawn cue. The cyan diamond falls faster than ordinary enemies and uses one unique three-letter word. Hitting it grants one charge if there is room. At full charges, a hit starts bullet time without spending a charge if the effect is idle. During an active effect, hitting a pickup at full charges leaves the current countdown unchanged and queues nothing. Pickups leave score, kills, streak, and WPM unchanged. They use a separate slot from the ordinary enemy cap, disappear at the defense line without causing a breach, and are cleared when the next wave begins. Authored waves keep their scripted spawn list.

A successful activation plays Kenney's descending `phaserDown1.ogg` cue at its original playback speed. The clip is CC0. [Kenney Digital Audio](https://kenney.nl/assets/digital-audio)

## Authoring and playing waves

In the level scene, select **WaveRunner** and add a `WaveDefinition` resource to **Authored Waves**. Add `SpawnCue` entries under **Cues**. The [starter wave](../levels/starter_wave.tres) opens with `sky` in the center, adds a short word on the left at 2 seconds, then spawns three more enemies starting at 4 seconds.

| Cue field | What it controls |
| --- | --- |
| **At Seconds** | Start time relative to the beginning of this wave. Cues with the same timestamp run in Inspector order. |
| **Count** and **Spacing Seconds** | Number of enemies and time between attempts in this cue. Groups can overlap other cues. |
| **Lane** | Left, Center, or Right uses a fixed position. Random picks any horizontal position within the spawner's bounds. |
| **Exact Word** | Optional single word for every enemy in the cue. Leave it blank for most cues. |
| **Min Word Length** and **Max Word Length** | Inclusive word-bank length range used when **Exact Word** is blank. |
| **Fall Speed Multiplier** | Scales the enemy scene's own fall speed for this cue. |

The level supplies the defense line to the spawner, then starts the runner. The runner attempts each scheduled spawn once. A full cap, an exact word already on screen, or no available word in the draw pile skips the attempt. Space authored cues so their intended overlap fits within the cap. Once the schedule is exhausted and all ordinary enemies have been hit or breached, the runner waits for **Intermission Seconds** before starting the next wave. Hit enemies count as resolved as soon as their fade starts.

Enable **Generate Procedurally** on a wave resource to put a generated wave anywhere in the list, including before an authored finale. With **Generate Followup Waves** enabled, the runner keeps generating after the list ends. Leave the list empty for a fully generated run, or turn off follow-ups for a finite sequence. The starter level uses a 1.5-second intermission and generates follow-up waves indefinitely. Setting a nonzero **Generation Seed** repeats the generated cue timings across runs. Word draws and random spawn positions vary independently.

The [starter word bank](../words/starter_word_bank.tres) contains separate pools for word lengths three through nine. The spawner keeps a shuffled draw pile for each requested length range and replenishes it when exhausted. Words that are already active stay in the pile for later cues, so every live enemy remains an unambiguous typing target.

## Endless difficulty and scoring

The [Endless generator](../levels/endless_wave_generator.gd) schedules more enemies per wave, reduces spawn gaps, introduces longer words, and raises fall speed in later waves. Its schedule can exceed six enemies across the whole wave. The spawner still caps simultaneous enemies and skips blocked cues. The runner reports each wave number through the level to Game.

Edit **Scoring Rules** on the [Endless Game](../game/endless_game.tscn) root or open [endless_scoring.tres](../game/endless_scoring.tres). The resource exposes streak points per prior hit, the streak bonus cap, the WPM window and minimum hit count, characters per word, and the thresholds and multipliers for combo tiers. Set **Base Score** on each enemy scene. **Breach Limit** is exported separately on the game scene and defaults to three in Endless.

A hit awards the enemy's base score plus the bonus for the preceding streak, multiplied by the combo and rounded to an integer. The successful word contributes to the combo before awarding points. WPM uses successful characters in a fixed window of active target time. The clock holds while the board is empty and older hits expire while a target is available. A submitted miss resets the accuracy streak. Breaches and misses award zero points, and the pace history changes only when hits arrive or expire. Retry reloads the run scene and creates a fresh score tracker.
