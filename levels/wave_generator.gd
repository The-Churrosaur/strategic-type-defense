class_name WaveGenerator
extends RefCounted
## Builds follow-up waves using the same cues as authored waves.


func generate(index: int, enemy_cap: int, rng: RandomNumberGenerator) -> WaveDefinition:
	var wave := WaveDefinition.new()
	var enemy_count: int = mini(enemy_cap, 3 + index)
	var max_word_length: int = 4 + mini(index, 2)
	var next_spawn_time: float = 0.0
	for enemy_index in range(enemy_count):
		var cue := SpawnCue.new()
		cue.at_seconds = next_spawn_time
		cue.min_word_length = 3 if index == 0 else 4
		cue.max_word_length = max_word_length
		wave.cues.append(cue)
		next_spawn_time += rng.randf_range(1.6, 2.6)
	return wave
