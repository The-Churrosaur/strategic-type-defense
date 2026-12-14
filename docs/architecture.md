# Game architecture

Strategic Type Defense is a single-player typing game. The pawn stays in place while enemies descend with a word above them. Type a word into the HUD and press Space or Enter to fire. Target selection happens when you submit the word, so you can edit it freely as enemies move.

## Scenes and ownership

| Scene or resource | Responsibility |
| --- | --- |
| [Main Menu](../menu/main_menu.tscn) | Project entry point. Start loads a fresh Game scene. |
| [Game](../game/game.tscn) | Composes the level and HUD, routes submitted words, and handles Back to Menu. |
| [Starter Level](../levels/starter_level.tscn) | Owns the playfield, defense line, enemy container, and breach total. Resolves shots against active enemies. |
| [Wave Spawner](../levels/wave_spawner.tscn) | Owns the spawn timer and word draw order. The level supplies the enemy scene, enemy container, and word bank through exported fields. |
| [Enemy](../enemies/enemy.tscn) | Displays its assigned word, moves down toward the defense line, and resolves on a hit or breach. |
| [Player Controller](../player/player_controller.tscn) and [Player Pawn](../player/player_pawn.tscn) | The controller chooses the beam endpoint after the level resolves the shot. The stationary pawn draws and fades the beam. |
| [HUD](../ui/hud.tscn) | Owns the typing field and displays shot feedback and the breach count. |
| [Event Bus](../autoload/event_bus.gd) | Autoload that publishes `run_started` and `run_left` for listeners outside the Game scene. |

## Firing and breaches

1. The HUD routes Enter and Space to the same submit handler. An empty submission does nothing. A nonempty submission clears the field and emits `word_submitted` with the lowercased word.
2. Game forwards the word to the level. The level matches the entire word against active enemies. A hit draws a beam to the enemy and resolves it immediately, then fades out its sprite. A miss draws a beam straight up. Game sends the result back to the HUD for brief `HIT` or `MISS` feedback.
3. An enemy that reaches the defense line emits `breached` and is removed. The spawner forwards the signal to the level, which increments its total and emits `breaches_changed`. The Game scene wires that signal directly to the HUD. The count is currently informational, so spawning continues after a breach.

## Spawning and word data

The level starts the spawner with the defense line’s Y position. The spawner creates the first enemy immediately, then tries one spawn every 2.4 seconds, up to six active enemies. Each enemy gets a random horizontal spawn position. Hit enemies stop counting toward the cap while their fade finishes.

The [starter word bank](../words/starter_word_bank.tres) is a `WordBank` resource with separate pools for lengths three through nine. The current spawner combines the three-, four-, and five-letter pools into a shuffled draw pile. It removes a word on spawn and reshuffles when the pile runs out. If every remaining word is already active, it waits for the next spawn tick. The longer pools are available in the resource for future levels.
