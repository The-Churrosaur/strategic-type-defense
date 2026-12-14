# Game architecture

Strategic Type Defense is a single-player typing game. The pawn stays in place while enemies descend with a word above them. Type a word into the HUD and press Space or Enter to fire. Target selection happens when you submit the word, so you can edit it freely as enemies move.

## Scenes and ownership

| Scene or resource | Responsibility |
| --- | --- |
| [Main Menu](../menu/main_menu.tscn) | Project entry point. Start loads a fresh Game scene. |
| [Game](../game/game.tscn) | Composes the level and HUD, routes submitted words, plays shot sounds, and handles Back to Menu. |
| [Starter Level](../levels/starter_level.tscn) | Owns the playfield, defense line, enemy container, and breach total. Resolves shots against active enemies. |
| [Wave Runner](../levels/wave_runner.gd) | Plays wave-relative spawn cues, waits for active enemies to resolve, and starts the next authored or generated wave. |
| [Wave Spawner](../levels/wave_spawner.tscn) | Instantiates enemies at the requested lane and assigns words. The level supplies the enemy scene, enemy container, and word bank. |
| [Wave Definition](../levels/wave_definition.gd) and [Spawn Cue](../levels/spawn_cue.gd) | Shared data for authored and generated waves. A wave is a list of timed cues. |
| [Wave Generator](../levels/wave_generator.gd) | Builds follow-up wave definitions with gradually larger groups and longer words, within the spawner's active enemy cap. |
| [Enemy](../enemies/enemy.tscn) | Displays its assigned word, moves down toward the defense line, and resolves on a hit or breach. |
| [Player Controller](../player/player_controller.tscn) and [Player Pawn](../player/player_pawn.tscn) | The controller chooses the beam endpoint after the level resolves the shot. The stationary pawn draws and fades the beam. |
| [HUD](../ui/hud.tscn) | Owns the typing field and displays shot feedback and the breach count. |
| [Event Bus](../autoload/event_bus.gd) | Autoload that publishes `run_started` and `run_left` for listeners outside the Game scene. |

## Firing and breaches

1. The HUD routes Enter and Space to the same submit handler. An empty submission does nothing. A nonempty submission clears the field and emits `word_submitted` with the lowercased word.
2. Game plays the firing sound and forwards the word to the level. The level matches the entire word against active enemies. A hit draws a beam to the enemy and makes it inactive immediately. The enemy then fades out. A miss draws a beam straight up. Game plays the destruction or miss sound and sends the result to the HUD, which briefly shows `HIT` beside the typing field or a large `MISS` at screen center.
3. An enemy that reaches the defense line emits `breached` and is removed. The spawner forwards the signal to the level, which increments its total and emits `breaches_changed`. The Game scene wires that signal directly to the HUD. The count is currently informational, so spawning continues after a breach.

## Authoring and playing waves

In the level scene, select **WaveRunner** and add a `WaveDefinition` resource to **Authored Waves**. Add `SpawnCue` entries under **Cues**. The [starter wave](../levels/starter_wave.tres) opens with `sky` in the center, adds a short word on the left at 2 seconds, then spawns three more enemies starting at 4 seconds.

| Cue field | What it controls |
| --- | --- |
| **At Seconds** | Start time relative to the beginning of this wave. Cues with the same timestamp run in Inspector order. |
| **Count** and **Spacing Seconds** | Number of enemies and time between attempts in this cue. Groups can overlap other cues. |
| **Lane** | Left, Center, or Right uses a fixed position. Random picks any horizontal position within the spawner's bounds. |
| **Exact Word** | Optional single word for every enemy in the cue. Leave it blank for most cues. |
| **Min Word Length** and **Max Word Length** | Inclusive word-bank length range used when **Exact Word** is blank. |

The level supplies the defense line to the spawner, then starts the runner. The runner attempts each scheduled spawn once. A full cap, an exact word already on screen, or no available word in the draw pile skips the attempt. Space authored cues so their intended overlap fits within the cap. Once the schedule is exhausted and all spawned enemies have been hit or breached, the runner waits for **Intermission Seconds** before starting the next wave. Hit enemies count as resolved as soon as their fade starts.

Enable **Generate Procedurally** on a wave resource to put a generated wave anywhere in the list, including before an authored finale. With **Generate Followup Waves** enabled, the runner keeps generating after the list ends. Leave the list empty for a fully generated run, or turn off follow-ups for a finite sequence. The starter level uses a 1.5-second intermission and generates follow-up waves indefinitely. Setting a nonzero **Generation Seed** repeats the generated cue timings across runs. Word draws and random spawn positions vary independently.

The [starter word bank](../words/starter_word_bank.tres) contains separate pools for word lengths three through nine. The spawner keeps a shuffled draw pile for each requested length range and replenishes it when exhausted. Words that are already active stay in the pile for later cues, so every live enemy remains an unambiguous typing target.
